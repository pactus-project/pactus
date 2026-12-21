package html

import (
	"cmp"
	"fmt"
	"net/http"
	"slices"
	"time"

	lp2pnetwork "github.com/libp2p/go-libp2p/core/network"
	"github.com/pactus-project/pactus/crypto/bls"
	"github.com/pactus-project/pactus/sync/bundle/message"
	"github.com/pactus-project/pactus/sync/peerset/peer/service"
	"github.com/pactus-project/pactus/sync/peerset/peer/status"
	"github.com/pactus-project/pactus/util"
	pactus "github.com/pactus-project/pactus/www/grpc/gen/go"
)

func (s *Server) NetworkHandler(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()

	info, err := s.network.GetNetworkInfo(ctx,
		&pactus.GetNetworkInfoRequest{})
	if err != nil {
		s.writeError(w, err)

		return
	}

	tmk := newTableMaker()
	tmk.addRowString("Network Name", info.NetworkName)
	tmk.addRowInt("Connected Peers Count", int(info.ConnectedPeersCount))
	tmk.addRowString("Peers", "/network/peers")
	metricToTable(tmk, info.MetricInfo)

	s.writeHTML(w, tmk.html())
}

func (s *Server) PeerListHandler(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()

	includeDisconnected := r.URL.Query().Get("includeDisconnected") == "true"

	res, err := s.network.ListPeers(ctx,
		&pactus.ListPeersRequest{
			IncludeDisconnected: includeDisconnected,
		})
	if err != nil {
		s.writeError(w, err)

		return
	}

	tmk := newTableMaker()
	tmk.addRowString("Peers", "---")

	peers := res.Peers
	slices.SortFunc(peers, func(a, b *pactus.PeerInfo) int {
		return cmp.Compare(
			b.MetricInfo.TotalReceived.Bundles,
			a.MetricInfo.TotalReceived.Bundles,
		)
	})

	for index, peer := range peers {
		tmk.addRowInt("-- Peer #", index+1)
		tmk.addRowString("Status", status.Status(peer.Status).String())
		tmk.addRowString("PeerID", peer.PeerId)
		tmk.addRowString("Services", service.Services(peer.Services).String())
		tmk.addRowString("Agent", peer.Agent)
		tmk.addRowMoniker(peer.Moniker)
		tmk.addRowString("Remote Address", peer.Address)
		tmk.addRowString("Direction", lp2pnetwork.Direction(peer.Direction).String())
		tmk.addRowBool("OutboundHelloSent", peer.OutboundHelloSent)
		tmk.addRowStrings("Protocols", peer.Protocols)
		tmk.addRowString("LastSent", time.Unix(peer.LastSent, 0).String())
		tmk.addRowString("LastReceived", time.Unix(peer.LastReceived, 0).String())
		tmk.addRowBlockHash("Last block Hash", peer.LastBlockHash)
		tmk.addRowInt("Height", int(peer.Height))
		tmk.addRowInt("TotalSessions", int(peer.TotalSessions))
		tmk.addRowInt("CompletedSessions", int(peer.CompletedSessions))

		metricToTable(tmk, peer.MetricInfo)

		for _, key := range peer.ConsensusKeys {
			pub, _ := bls.PublicKeyFromString(key)
			tmk.addRowString("-- PublicKey", pub.String())
			tmk.addRowValAddress("-- Address", pub.ValidatorAddress().String())
		}
	}
	s.writeHTML(w, tmk.html())
}

func (s *Server) NodeHandler(w http.ResponseWriter, r *http.Request) {
	ctx := r.Context()

	res, err := s.network.GetNodeInfo(ctx,
		&pactus.GetNodeInfoRequest{})
	if err != nil {
		s.writeError(w, err)

		return
	}

	tmk := newTableMaker()
	tmk.addRowString("Peer ID", res.PeerId)
	tmk.addRowString("Agent", res.Agent)
	tmk.addRowMoniker(res.Moniker)
	tmk.addRowTime("Started at", int64(res.StartedAt))
	tmk.addRowTime("Current time", int64(res.CurrentTime))
	tmk.addRowString("Reachability", res.Reachability)
	tmk.addRowFloat64("Clock Offset", res.ClockOffset)
	tmk.addRowInt("Services", int(res.Services))
	tmk.addRowString("Services Names", res.ServicesNames)

	tmk.addRowString("Connection Info", "---")
	tmk.addRowInt("-- Total connections", int(res.ConnectionInfo.Connections))
	tmk.addRowInt("-- Inbound connections", int(res.ConnectionInfo.InboundConnections))
	tmk.addRowInt("-- Outbound connections", int(res.ConnectionInfo.OutboundConnections))

	tmk.addRowString("Protocols", "---")
	for i, p := range res.Protocols {
		tmk.addRowString(fmt.Sprint(i), p)
	}

	tmk.addRowString("ZeroMQ Publishers", "---")
	for i, p := range res.ZmqPublishers {
		tmk.addRowString(fmt.Sprint(i), fmt.Sprintf("%s, %s, %d", p.Topic, p.Address, p.Hwm))
	}

	tmk.addRowString("Local Addresses", "---")
	for i, la := range res.LocalAddrs {
		tmk.addRowString(fmt.Sprint(i), la)
	}

	tmk.addRowString("Validator Addresses", "---")
	for i, va := range res.ValidatorAddresses {
		tmk.addRowString(fmt.Sprint(i), va)
	}

	s.writeHTML(w, tmk.html())
}

func metricToTable(tmk *tableMaker, metricInfo *pactus.MetricInfo) {
	printCounter := func(tmk *tableMaker, name string, counterInfo *pactus.CounterInfo) {
		tmk.addRowString(name,
			fmt.Sprintf("[%d, %s]", counterInfo.Bundles, util.FormatBytesToHumanReadable(counterInfo.Bytes)))
	}

	printSortedMap := func(tmk *tableMaker, msgCounter map[int32]*pactus.CounterInfo) {
		keys := make([]int32, 0, len(msgCounter))
		for k := range msgCounter {
			keys = append(keys, k)
		}

		slices.SortFunc(keys, func(a, b int32) int {
			return cmp.Compare(msgCounter[b].Bundles, msgCounter[a].Bundles)
		})

		for _, key := range keys {
			printCounter(tmk, message.Type(key).String(), msgCounter[key])
		}
	}

	printCounter(tmk, "Total Invalid", metricInfo.TotalInvalid)

	tmk.addRowString("Sent Metric", "---")
	printCounter(tmk, "Total Sent", metricInfo.TotalSent)
	printSortedMap(tmk, metricInfo.MessageSent)

	tmk.addRowString("Received Metric", "---")
	printCounter(tmk, "Total Received", metricInfo.TotalReceived)
	printSortedMap(tmk, metricInfo.MessageReceived)
}
