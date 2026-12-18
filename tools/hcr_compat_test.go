package hcr

import (
	"bytes"
	"encoding/binary"
	"io"
	"net"
	"testing"
	"time"
)

func TestSessionFormats(t *testing.T) {
	listener, err := net.Listen("tcp", "127.0.0.1:0")
	if err != nil {
		t.Fatal(err)
	}
	defer listener.Close()
	go func() {
		for {
			conn, err := listener.Accept()
			if err != nil {
				return
			}
			go func() { defer conn.Close(); io.Copy(conn, conn) }()
		}
	}()
	srv, err := NewServer(Config{TargetAddress: listener.Addr().String(), Transport: TransportPlain, MaxDownloadFrame: 1024, DownloadPollTimeout: 2 * time.Second})
	if err != nil {
		t.Fatal(err)
	}
	defer func() { srv.Close(); srv.Wait() }()
	send := func(r Request) Response { return srv.process(r, "127.0.0.1") }
	for i, hello := range [][]byte{nil, {1, 0, 0, 64, 0}, {1, 0, 0, 2, 0}} {
		id := SessionID{byte(i + 1)}
		resp := send(Request{Operation: OperationCreate, SessionID: id, Payload: hello})
		size := 32
		frame := 1024
		if i > 0 {
			size = 37
		}
		if i == 2 {
			frame = 512
		}
		if resp.Status != StatusOK || len(resp.Payload) != size || resp.Sequence != 0 {
			t.Fatal("negotiation", i)
		}
		if i > 0 && (resp.Payload[32] != 1 || binary.BigEndian.Uint32(resp.Payload[33:]) != uint32(frame)) {
			t.Fatal("frame", i)
		}
		r := Request{SessionID: id, Operation: OperationUpload, Payload: bytes.Repeat([]byte{42}, 1500)}
		if send(r).Status != StatusError {
			t.Fatal("bad token accepted")
		}
		copy(r.Token[:], resp.Payload[:32])
		ack := uint64(0)
		if i > 0 {
			ack = 1
		}
		for j := 0; j < 2; j++ {
			got := send(r)
			if got.Status != StatusOK || got.Sequence != ack {
				t.Fatal("ack", i, j)
			}
		}
		var data []byte
		var seq uint64
		for len(data) < len(r.Payload) {
			response := send(Request{SessionID: id, Token: r.Token, Operation: OperationDownload, Sequence: seq, Payload: []byte{0, 8}})
			if response.Status != StatusData {
				t.Fatal("download", i)
			}
			frames, err := DecodeDownloadFrames(response.Payload)
			if err != nil || len(frames) == 0 {
				t.Fatal("frames", i)
			}
			for _, f := range frames {
				if len(f) > frame {
					t.Fatal("frame exceeded")
				}
				data = append(data, f...)
				seq++
			}
		}
		if !bytes.Equal(data, r.Payload) {
			t.Fatal("content mismatch")
		}
		r.Sequence = 1
		if got := send(r); got.Status != StatusOK || got.Sequence != ack+1 {
			t.Fatal("next ack")
		}
		send(Request{SessionID: id, Token: r.Token, Operation: OperationClose})
	}
}

func TestInvalidNegotiationAndBounds(t *testing.T) {
	for _, p := range [][]byte{{1}, {2, 0, 0, 64, 0}, {1, 0, 0, 0, 0}, {1, 255, 255, 255, 255}} {
		if validPayloadLength(Request{Operation: OperationCreate, SessionID: SessionID{1}, Payload: p}) {
			t.Fatal("invalid hello accepted")
		}
	}
	s := session{downloadNext: 1, downloadFrames: map[uint64][]byte{0: {1}}, replayBytes: 1}
	s.acknowledge(1)
	if s.downloadBase != 0 || s.replayBytes != 1 {
		t.Fatal("future ack")
	}
	s.acknowledge(0)
	if s.downloadBase != 1 || s.replayBytes != 0 {
		t.Fatal("ack lost")
	}
	if s.upload(257, []byte{1}) == nil {
		t.Fatal("upload window")
	}
}
