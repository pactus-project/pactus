package network

import (
	"context"
	"errors"
	"sync"

	lp2ppeer "github.com/libp2p/go-libp2p/core/peer"
	"github.com/pactus-project/gopkg/logger"
)

// maxPendingMessages is the maximum number of messages that are waiting to be
// sent to a single peer. Messages over the limit are dropped.
const maxPendingMessages = 256

// orderedSender sends the messages of each destination one after another, in
// the order they were queued, without blocking the caller.
// Different destinations are independent: a slow or unreachable peer only delays
// the messages that are queued for it.
type orderedSender struct {
	ctx        context.Context
	send       func(msg []byte, pid lp2ppeer.ID) error
	logger     *logger.SubLogger
	maxPending int

	lk sync.Mutex
	// queues holds the pending messages of every peer that has a running worker.
	// The message that is being sent stays at the head of its queue until it is sent.
	queues map[lp2ppeer.ID][][]byte
	// waiters holds a notification channel per peer that is closed when a slot
	// frees up in that peer's queue or when its worker exits.
	waiters map[lp2ppeer.ID]chan struct{}
}

func newOrderedSender(ctx context.Context, send func(msg []byte, pid lp2ppeer.ID) error,
	log *logger.SubLogger,
) *orderedSender {
	return &orderedSender{
		ctx:        ctx,
		send:       send,
		logger:     log,
		maxPending: maxPendingMessages,
		queues:     make(map[lp2ppeer.ID][][]byte),
		waiters:    make(map[lp2ppeer.ID]chan struct{}),
	}
}

// enqueue queues the message for the peer and returns immediately.
func (s *orderedSender) enqueue(msg []byte, pid lp2ppeer.ID) {
	if err := s.tryEnqueue(msg, pid); errors.Is(err, ErrSendQueueFull) {
		s.logger.Warn("too many pending messages, dropping a message", "pid", pid)
	}
}

// tryEnqueue queues the message for the peer without blocking.
// It returns ErrSendQueueFull if the peer's queue is at capacity, or the
// sender's context error if the sender has stopped.
func (s *orderedSender) tryEnqueue(msg []byte, pid lp2ppeer.ID) error {
	if err := s.ctx.Err(); err != nil {
		return err
	}

	s.lk.Lock()
	defer s.lk.Unlock()

	if err := s.ctx.Err(); err != nil {
		return err
	}

	queue, running := s.queues[pid]
	if len(queue) >= s.maxPending {
		return ErrSendQueueFull
	}
	s.queues[pid] = append(queue, msg)

	if !running {
		go s.run(pid)
	}

	return nil
}

// enqueueContext queues the message for the peer, waiting for queue space when
// the peer's queue is full until either the message is accepted or ctx (or the
// sender's context) is cancelled.
func (s *orderedSender) enqueueContext(ctx context.Context, msg []byte, pid lp2ppeer.ID) error {
	for {
		if err := ctx.Err(); err != nil {
			return err
		}
		if err := s.ctx.Err(); err != nil {
			return err
		}

		s.lk.Lock()
		if err := ctx.Err(); err != nil {
			s.lk.Unlock()

			return err
		}
		if err := s.ctx.Err(); err != nil {
			s.lk.Unlock()

			return err
		}

		queue, running := s.queues[pid]
		if len(queue) < s.maxPending {
			s.queues[pid] = append(queue, msg)
			if !running {
				go s.run(pid)
			}
			s.lk.Unlock()

			return nil
		}

		wait, ok := s.waiters[pid]
		if !ok {
			wait = make(chan struct{})
			s.waiters[pid] = wait
		}
		s.lk.Unlock()

		select {
		case <-wait:
		case <-ctx.Done():
			return ctx.Err()
		case <-s.ctx.Done():
			return s.ctx.Err()
		}
	}
}

func (s *orderedSender) notifySpaceLocked(pid lp2ppeer.ID) {
	if wait, ok := s.waiters[pid]; ok {
		close(wait)
		delete(s.waiters, pid)
	}
}

// run sends the queued messages of the peer and returns once its queue is empty.
func (s *orderedSender) run(pid lp2ppeer.ID) {
	for {
		s.lk.Lock()
		queue := s.queues[pid]
		if len(queue) == 0 || s.ctx.Err() != nil {
			delete(s.queues, pid)
			s.notifySpaceLocked(pid)
			s.lk.Unlock()

			return
		}
		msg := queue[0]
		s.lk.Unlock()

		if err := s.send(msg, pid); err != nil {
			s.logger.Warn("error on sending msg", "pid", pid, "error", err)
		}

		s.lk.Lock()
		queue = s.queues[pid]
		queue[0] = nil
		s.queues[pid] = queue[1:]
		s.notifySpaceLocked(pid)
		s.lk.Unlock()
	}
}
