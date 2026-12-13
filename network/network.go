package network

import (
	"context"
	"encoding/hex"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"strings"
	"time"

	lp2p "github.com/libp2p/go-libp2p"
	lp2pcore "github.com/libp2p/go-libp2p/core"
	lp2pcrypto "github.com/libp2p/go-libp2p/core/crypto"
	lp2phost "github.com/libp2p/go-libp2p/core/host"
	lp2pmetrics "github.com/libp2p/go-libp2p/core/metrics"
	lp2ppeer "github.com/libp2p/go-libp2p/core/peer"
	lp2pautorelay "github.com/libp2p/go-libp2p/p2p/host/autorelay"
	lp2prcmgr "github.com/libp2p/go-libp2p/p2p/host/resource-manager"
	lp2pconnmgr "github.com/libp2p/go-libp2p/p2p/net/connmgr"
	lp2pproto "github.com/libp2p/go-libp2p/p2p/protocol/circuitv2/proto"
	lp2quic "github.com/libp2p/go-libp2p/p2p/transport/quic"
	lp2ptcp "github.com/libp2p/go-libp2p/p2p/transport/tcp"
	"github.com/multiformats/go-multiaddr"
	"github.com/pactus-project/gopkg/logger"
	"github.com/pactus-project/gopkg/pipeline"
	"github.com/pactus-project/pactus/util"
	"github.com/pactus-project/pactus/version"
	"github.com/prometheus/client_golang/prometheus"
	"golang.org/x/exp/slices"
)

var _ Network = &network{}

type network struct {
	ctx         context.Context
	config      *Config
	host        lp2phost.Host
	mdns        *mdnsService
	dht         *dhtService
	peerMgr     *peerMgr
	connGater   *ConnectionGater
	stream      *streamService
	sender      *orderedSender
	gossip      *gossipService
	notifee     *NotifeeService
	networkPipe pipeline.Pipeline[Event]
	logger      *logger.SubLogger
}

func loadOrCreateKey(path string) (lp2pcrypto.PrivKey, error) {
	if util.PathExists(path) {
		data, err := util.ReadFile(path)
		if err != nil {
			return nil, err
		}
		h := strings.TrimSpace(string(data))
		bs, err := hex.DecodeString(h)
		if err != nil {
			return nil, err
		}
		key, err := lp2pcrypto.UnmarshalPrivateKey(bs)
		if err != nil {
			return nil, err
		}

		return key, nil
	}
	key, _, err := lp2pcrypto.GenerateEd25519Key(nil)
	if err != nil {
		return nil, errors.New("failed to generate private key")
	}
	bs, err := lp2pcrypto.MarshalPrivateKey(key)
	if err != nil {
		return nil, err
	}
	h := hex.EncodeToString(bs)
	err = writeFileAtomic(path, []byte(h))
	if err != nil {
		return nil, err
	}

	return key, nil
}

// writeFileAtomic writes the data to a temporary file in the same directory
// and then renames it to path, so path never contains a partial content.
func writeFileAtomic(path string, data []byte) error {
	if err := util.Mkdir(filepath.Dir(path)); err != nil {
		return err
	}

	tmp, err := os.CreateTemp(filepath.Dir(path), filepath.Base(path)+".tmp-*")
	if err != nil {
		return fmt.Errorf("failed to write to %s: %w", path, err)
	}
	// After a successful rename the temporary file no longer exists.
	defer func() { _ = os.Remove(tmp.Name()) }()

	if _, err := tmp.Write(data); err != nil {
		_ = tmp.Close()

		return fmt.Errorf("failed to write to %s: %w", path, err)
	}
	if err := tmp.Sync(); err != nil {
		_ = tmp.Close()

		return fmt.Errorf("failed to write to %s: %w", path, err)
	}
	if err := tmp.Close(); err != nil {
		return fmt.Errorf("failed to write to %s: %w", path, err)
	}
	if err := os.Rename(tmp.Name(), path); err != nil {
		return fmt.Errorf("failed to write to %s: %w", path, err)
	}

	return nil
}

// resourceLimits returns the hard limits of the libp2p resource manager.
// They scale with the memory and file descriptors of the host, and the number of
// inbound connections and streams is never lower than what the connection manager allows.
func resourceLimits(conf *Config) lp2prcmgr.ConcreteLimitConfig {
	limits := lp2prcmgr.DefaultLimits
	lp2p.SetDefaultServiceLimits(&limits)

	highWM := conf.MaxConns + (conf.MaxConns / 4)
	limits.SystemBaseLimit.ConnsInbound = max(limits.SystemBaseLimit.ConnsInbound, highWM)
	limits.SystemBaseLimit.Conns = max(limits.SystemBaseLimit.Conns, 2*highWM)

	return limits.AutoScale()
}

func NewNetwork(ctx context.Context, conf *Config, networkPipe pipeline.Pipeline[Event]) (Network, error) {
	log := logger.NewSubLogger(ctx, "_network", nil)

	return makeNetwork(ctx, conf, log, networkPipe, []lp2p.Option{})
}

func makeNetwork(ctx context.Context, conf *Config,
	log *logger.SubLogger, networkPipe pipeline.Pipeline[Event], opts []lp2p.Option,
) (*network, error) {
	self := new(network)

	networkKey, err := loadOrCreateKey(conf.NetworkKey)
	if err != nil {
		return nil, LibP2PError{Err: err}
	}

	rcMgrOpt := []lp2prcmgr.Option{}
	if conf.EnableMetrics {
		log.Info("metric enabled")
		str, err := lp2prcmgr.NewStatsTraceReporter()
		if err != nil {
			return nil, LibP2PError{Err: err}
		}

		// metrics for rcMgr
		lp2prcmgr.MustRegisterWith(prometheus.DefaultRegisterer)
		rcMgrOpt = append(rcMgrOpt, lp2prcmgr.WithTraceReporter(str))

		// metrics for lp2p
		bandwidthCounter := lp2pmetrics.NewBandwidthCounter()
		opts = append(opts, lp2p.BandwidthReporter(bandwidthCounter))
	} else {
		rcMgrOpt = append(rcMgrOpt, lp2prcmgr.WithMetricsDisabled())
		opts = append(opts, lp2p.DisableMetrics())
	}

	resMgr, err := lp2prcmgr.NewResourceManager(
		lp2prcmgr.NewFixedLimiter(resourceLimits(conf)),
		rcMgrOpt...,
	)
	if err != nil {
		return nil, LibP2PError{Err: err}
	}

	// https://docs.libp2p.io/concepts/security/dos-mitigation/#limit-the-number-of-connections-your-application-needs
	// The ConnManager is in charge of pruning connections to stay below the defined high watermark,
	// in contrast, the Resource Manager represents a hard limit where connections will fail to
	// be created in the first place once we’ve reached our limits.
	//
	lowWM := conf.MaxConns                        // Low  Watermark, ex: 64 (if max_conn = 64)
	highWM := conf.MaxConns + (conf.MaxConns / 4) // High Watermark, ex: 80 (if max_conn = 64)
	connMgr, err := lp2pconnmgr.NewConnManager(
		lowWM, highWM,
		lp2pconnmgr.WithGracePeriod(time.Minute),
	)
	if err != nil {
		return nil, LibP2PError{Err: err}
	}
	log.Info("connection manager created", "lowWM", lowWM, "highWM", highWM)

	opts = append(
		opts,
		lp2p.Identity(networkKey),
		lp2p.ListenAddrs(conf.ListenAddrs()...),
		lp2p.UserAgent(version.NodeAgent.String()),
		lp2p.ResourceManager(resMgr),
		lp2p.ConnectionManager(connMgr),
		lp2p.Ping(true),
		lp2p.Transport(lp2ptcp.NewTCPTransport),
	)

	opts = append(opts, transportAndNATOptions(conf, log)...)

	// networkReady is a channel used to wait until the network is ready.
	// This is primarily to avoid reading while writing.
	networkReady := make(chan struct{})
	defer close(networkReady)

	// constructed is set before networkReady is closed, only if the network is created.
	constructed := false

	networkGetter := func() *network {
		<-networkReady // Closed when newNetwork is finished
		if !constructed {
			return nil
		}
		time.Sleep(1 * time.Second) // Adding a safety delay

		return self
	}

	if conf.EnableRelay {
		log.Info("relay enabled")

		autoRelayOpt := []lp2pautorelay.Option{
			lp2pautorelay.WithMinCandidates(1),
			lp2pautorelay.WithMaxCandidates(4),
			lp2pautorelay.WithMinInterval(1 * time.Minute),
		}

		opts = append(
			opts,
			lp2p.EnableRelay(),
			lp2p.EnableAutoRelayWithPeerSource(findRelayPeers(networkGetter), autoRelayOpt...),
			lp2p.EnableHolePunching(),
		)
	} else {
		log.Info("relay disabled")
		opts = append(
			opts,
			lp2p.DisableRelay(),
		)
	}

	if conf.EnableRelayService {
		log.Info("relay service enabled")
		opts = append(opts, lp2p.EnableRelayService())
	}

	privateSubnets := PrivateSubnets()
	privateFilters := SubnetsToFilters(privateSubnets, multiaddr.ActionDeny)
	publicAddrs := conf.PublicAddr()

	addrFactory := lp2p.AddrsFactory(func(mas []multiaddr.Multiaddr) []multiaddr.Multiaddr {
		addrs := []multiaddr.Multiaddr{}
		for _, addr := range mas {
			if conf.ForcePrivateNetwork || !privateFilters.AddrBlocked(addr) {
				addrs = append(addrs, addr)
			}
		}
		if publicAddrs != nil {
			addrs = append(addrs, publicAddrs)
		}

		return addrs
	})
	opts = append(opts, addrFactory)

	connGater, err := NewConnectionGater(conf, log)
	if err != nil {
		return nil, LibP2PError{Err: err}
	}
	opts = append(opts, lp2p.ConnectionGater(connGater))

	host, err := lp2p.New(opts...)
	if err != nil {
		return nil, LibP2PError{Err: err}
	}

	defer func() {
		if !constructed {
			self.releasePartial(host)
		}
	}()

	self.ctx = ctx
	self.config = conf
	self.logger = log
	self.host = host
	self.connGater = connGater
	self.networkPipe = networkPipe

	log.SetObj(self)

	conf.CheckIsBootstrapper(host.ID())

	kadProtocolID := lp2pcore.ProtocolID(fmt.Sprintf("/%s/gossip/v1", conf.NetworkName)) // TODO: better name?
	streamProtocolID := lp2pcore.ProtocolID(fmt.Sprintf("/%s/stream/v1", conf.NetworkName))

	if conf.EnableMdns {
		if warning := mdnsWarning(conf); warning != "" {
			self.logger.Warn(warning)
		}
		self.mdns = newMdnsService(ctx, self.host, self.logger)
	}

	if err := self.setupServices(host, kadProtocolID, streamProtocolID); err != nil {
		return nil, err
	}

	self.logger.Info("network setup", "id", self.host.ID(),
		"name", conf.NetworkName,
		"address", conf.ListenAddrs(),
		"bootstrapper", conf.IsBootstrapper,
		"maxConns", conf.MaxConns)

	constructed = true

	return self, nil
}

// transportAndNATOptions returns the libp2p options for the optional transports and NAT handling.
func transportAndNATOptions(conf *Config, log *logger.SubLogger) []lp2p.Option {
	opts := []lp2p.Option{}

	if conf.EnableUDP {
		log.Info("UDP is enabled")
		opts = append(opts,
			lp2p.Transport(lp2quic.NewTransport))
	}

	if conf.EnableNATService {
		log.Info("Nat service enabled")
		opts = append(
			opts,
			lp2p.EnableNATService(),
		)
	} else {
		log.Info("AutoNATv2 enabled")
		opts = append(
			opts,
			lp2p.EnableAutoNATv2(),
		)
	}

	if conf.EnableUPnP {
		log.Info("UPnP enabled")
		opts = append(
			opts,
			lp2p.NATPortMap(),
		)
	}

	return opts
}

// releasePartial releases what was created if the network can't be fully created.
func (n *network) releasePartial(host lp2phost.Host) {
	if n.notifee != nil {
		n.notifee.Stop()
	}
	if n.dht != nil {
		n.dht.Stop()
	}
	if err := host.Close(); err != nil {
		n.logger.Error("unable to close the host", "error", err)
	}
}

// setupServices creates the services of the network on top of the host.
func (n *network) setupServices(host lp2phost.Host, kadProtocolID, streamProtocolID lp2pcore.ProtocolID) error {
	var err error
	ctx, conf := n.ctx, n.config

	n.peerMgr = newPeerMgr(ctx, host, conf, n.logger)
	n.dht, err = newDHTService(ctx, host, conf, kadProtocolID, n.logger)
	if err != nil {
		return LibP2PError{Err: err}
	}
	n.stream = newStreamService(ctx, host, conf, streamProtocolID, n.networkPipe, n.logger)
	n.sender = newOrderedSender(ctx, n.sendStream, n.logger)
	n.gossip, err = newGossipService(ctx, host, conf, n.networkPipe, n.logger)
	if err != nil {
		return LibP2PError{Err: err}
	}
	n.notifee, err = newNotifeeService(ctx, host, n.networkPipe, n.peerMgr, streamProtocolID, n.logger)
	if err != nil {
		return LibP2PError{Err: err}
	}

	// The host accepts connections as soon as it is created: the peer manager and the
	// notifee must observe them before Start, otherwise those connections are uncounted.
	n.connGater.SetPeerManager(n.peerMgr)
	host.Network().Notify(n.notifee)

	return nil
}

func findRelayPeers(networkGetter func() *network) func(ctx context.Context,
	num int) <-chan lp2ppeer.AddrInfo {
	return func(ctx context.Context, num int) <-chan lp2ppeer.AddrInfo {
		// make a channel to return, and put items from numPeers on
		// that channel up to numPeers. Then close it.
		r := make(chan lp2ppeer.AddrInfo, num)
		defer close(r)

		// Because the network is initialized after relay, we need to
		// obtain them indirectly this way.
		net := networkGetter()
		if net == nil { // context canceled etc.
			return r
		}

		net.logger.Debug("try to find relay peers", "num", num)

		peerStore := net.host.Peerstore()
		for _, pid := range peerStore.Peers() {
			protos, err := peerStore.GetProtocols(pid)
			if err != nil {
				continue
			}

			if !slices.Contains(protos, lp2pproto.ProtoIDv2Hop) {
				continue
			}

			addr := peerStore.Addrs(pid)
			net.logger.Debug("found relay peer", "addr", addr)
			dhtPeer := lp2ppeer.AddrInfo{ID: pid, Addrs: addr}
			// Attempt to put peers on r if we have space,
			// otherwise return (we reached numPeers)
			select {
			case r <- dhtPeer:
			case <-ctx.Done():
				return r
			default:
				return r
			}
		}

		return r
	}
}

func (n *network) Start() error {
	if err := n.dht.Start(); err != nil {
		n.abortStart()

		return LibP2PError{Err: err}
	}
	if n.mdns != nil {
		if err := n.mdns.Start(); err != nil {
			n.abortStart()

			return LibP2PError{Err: err}
		}
	}
	n.gossip.Start()
	n.stream.Start()
	n.peerMgr.Start()
	n.notifee.Start()

	n.logger.Info("network started", "addr", n.host.Addrs(), "id", n.host.ID())

	return nil
}

// abortStart releases the resources that are created when the network fails to start.
func (n *network) abortStart() {
	n.dht.Stop()

	if err := n.host.Close(); err != nil {
		n.logger.Error("unable to close the host", "error", err)
	}
}

func (n *network) Stop() {
	if n.mdns != nil {
		n.mdns.Stop()
	}

	n.gossip.Stop()
	n.stream.Stop()
	n.peerMgr.Stop()
	n.notifee.Stop()
	n.dht.Stop()

	if err := n.host.Close(); err != nil {
		n.logger.Error("unable to close the network", "error", err)
	}
}

func (n *network) SelfID() lp2ppeer.ID {
	return n.host.ID()
}

func (n *network) Protect(pid lp2pcore.PeerID, tag string) {
	n.host.ConnManager().Protect(pid, tag)
}

// sendStream sends a message to the peer over a new stream and waits until it is written.
func (n *network) sendStream(msg []byte, pid lp2ppeer.ID) error {
	_, err := n.stream.SendTo(msg, pid)

	return err
}

// SendTo sends a message to a specific peer identified by pid asynchronously.
// The messages for the same peer are sent one after another in the order of the calls,
// so a response that is split into several messages keeps its order. A slow peer only
// delays its own messages, and sending never blocks the caller.
func (n *network) SendTo(msg []byte, pid lp2pcore.PeerID) {
	n.sender.enqueue(msg, pid)
}

// TrySendTo queues a message for a specific peer without blocking.
// It returns ErrSendQueueFull when the peer's outbound queue is full.
func (n *network) TrySendTo(msg []byte, pid lp2pcore.PeerID) error {
	return n.sender.tryEnqueue(msg, pid)
}

// SendToContext queues a message for a specific peer, waiting for queue space
// until the message is accepted or ctx is cancelled.
func (n *network) SendToContext(ctx context.Context, msg []byte, pid lp2pcore.PeerID) error {
	return n.sender.enqueueContext(ctx, msg, pid)
}

func (n *network) MaxStreamMessageSize() int {
	return int(n.stream.maxMessageSize)
}

// Broadcast sends a message to all peers subscribed to a specific topic asynchronously.
// It uses a goroutine to ensure that if broadcasting is blocked, receiving messages won't be blocked.
func (n *network) Broadcast(msg []byte, topicID TopicID) {
	go func() {
		err := n.gossip.Broadcast(msg, topicID)
		if err != nil {
			n.logger.Warn("error on broadcasting msg", "error", err)
		}
	}()
}

func (n *network) JoinTopic(topicID TopicID, evaluator PropagationEvaluator) error {
	return n.gossip.JoinTopic(topicID, evaluator)
}

func (n *network) CloseConnection(pid lp2ppeer.ID) {
	n.logger.Debug("closing connection", "pid", pid)

	if err := n.host.Network().ClosePeer(pid); err != nil {
		n.logger.Warn("unable to close connection", "peer", pid)
	}

	n.logger.Debug("connection closed", "pid", pid)
}

// LogString returns a concise string representation intended for use in logs.
func (n *network) LogString() string {
	return fmt.Sprintf("{%d}", n.NumConnectedPeers())
}

func (n *network) NumConnectedPeers() int {
	return len(n.host.Network().Peers())
}

func (n *network) ReachabilityStatus() string {
	return n.notifee.Reachability().String()
}

func (n *network) HostAddrs() []string {
	addrs := make([]string, 0, len(n.host.Addrs()))
	for _, addr := range n.host.Addrs() {
		addrs = append(addrs, addr.String())
	}

	return addrs
}

func (n *network) Name() string {
	return n.config.NetworkName
}

func (n *network) Protocols() []string {
	protocolIDs := n.host.Mux().Protocols()
	protocols := make([]string, 0, len(protocolIDs))
	for _, p := range protocolIDs {
		protocols = append(protocols, string(p))
	}

	return protocols
}

func (n *network) NumInbound() int {
	return n.peerMgr.NumInbound()
}

func (n *network) NumOutbound() int {
	return n.peerMgr.NumOutbound()
}
