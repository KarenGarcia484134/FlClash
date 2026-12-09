package core

import (
	"context"
	"encoding/binary"
	"errors"
	"net"
	"net/netip"
	"sync"
	"testing"
	"time"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outbound"
	"github.com/metacubex/mihomo/constant"
)

type stubUdpMode int

const (
	stubUdpFullCone stubUdpMode = iota
	stubUdpRestrictedCone
	stubUdpPortRestrictedCone
	stubUdpSymmetricADM
	stubUdpSymmetricAPDM
	stubUdpSymmetricTest3Drop
	stubUdpDestinationLocked
	stubUdpNoOtherAddr
	stubUdpChangeReqError
	stubUdpChangeReqIgnored
	stubUdpChangeReqWrongPeer
	stubUdpDropAll
	stubUdpDialError
	stubUdpRewriteDst
)

type stubUdpProxy struct {
	*outbound.Base
	supportUDP bool
	mode       stubUdpMode
}

func newStubUdpProxy(name string, supportUDP bool, mode stubUdpMode) constant.Proxy {
	return adapter.NewProxy(&stubUdpProxy{
		Base: outbound.NewBase(outbound.BaseOption{
			Name: name,
			Type: constant.Shadowsocks,
			UDP:  supportUDP,
		}),
		supportUDP: supportUDP,
		mode:       mode,
	})
}

func (p *stubUdpProxy) SupportUDP() bool { return p.supportUDP }

func (p *stubUdpProxy) DialContext(context.Context, *constant.Metadata) (constant.Conn, error) {
	return nil, errors.New("tcp unused in udp test")
}

func (p *stubUdpProxy) ListenPacketContext(_ context.Context, metadata *constant.Metadata) (constant.PacketConn, error) {
	if p.mode == stubUdpDialError {
		return nil, errors.New("udp associate refused")
	}
	if p.mode == stubUdpRewriteDst {
		metadata.DstIP = netip.MustParseAddr("127.0.0.10")
	}
	otherIP := netip.MustParseAddr("127.0.0.2")
	if metadata.DstIP.Is6() {
		otherIP = netip.MustParseAddr("::1")
	}
	return outbound.NewPacketConn(&stubStunPacketConn{
		mode:         p.mode,
		primaryAddr:  netip.AddrPortFrom(metadata.DstIP, metadata.DstPort),
		otherAddr:    netip.AddrPortFrom(otherIP, metadata.DstPort+1),
		contactedIPs: map[netip.Addr]bool{},
		queue:        make(chan stubDatagram, 8),
		closed:       make(chan struct{}),
	}, p), nil
}

type stubDatagram struct {
	data []byte
	from netip.AddrPort
}

type stubStunPacketConn struct {
	mode         stubUdpMode
	primaryAddr  netip.AddrPort
	otherAddr    netip.AddrPort
	contactedIPs map[netip.Addr]bool
	queue        chan stubDatagram
	closed       chan struct{}
	closeOnce    sync.Once
	mu           sync.Mutex
	deadline     time.Time
}

func (c *stubStunPacketConn) WriteTo(b []byte, addr net.Addr) (int, error) {
	if c.mode == stubUdpDropAll {
		return len(b), nil
	}
	ua := addr.(*net.UDPAddr)
	dstIP, _ := netip.AddrFromSlice(ua.IP)
	dst := netip.AddrPortFrom(dstIP.Unmap(), uint16(ua.Port))

	if c.mode == stubUdpRewriteDst && dst.Addr() != c.primaryAddr.Addr() && dst.Addr() != c.otherAddr.Addr() {
		return len(b), nil
	}
	if len(b) < stunHeaderSize {
		return len(b), nil
	}
	var tid [12]byte
	copy(tid[:], b[8:20])
	changeFlags := parseChangeRequest(b)

	c.mu.Lock()
	c.contactedIPs[dst.Addr()] = true
	otherContacted := c.contactedIPs[c.otherAddr.Addr()]
	c.mu.Unlock()

	origin := dst
	if c.mode == stubUdpDestinationLocked {
		origin = c.primaryAddr
	}

	mapped := netip.MustParseAddrPort("203.0.113.10:40001")
	if c.primaryAddr.Addr().Is6() {
		mapped = netip.MustParseAddrPort("[2001:db8::10]:40001")
	}

	if changeFlags != 0 {
		if c.mode == stubUdpChangeReqError {
			pkt := buildStubStunReply(stunBindingError, tid, netip.AddrPort{}, netip.AddrPort{}, origin)
			c.enqueue(pkt, origin)
			return len(b), nil
		}
		if c.mode == stubUdpChangeReqIgnored {
			pkt := buildStubStunReply(stunBindingSuccess, tid, mapped, c.otherAddr, origin)
			c.enqueue(pkt, origin)
			return len(b), nil
		}
		if c.mode == stubUdpChangeReqWrongPeer {
			rogue := netip.MustParseAddrPort("127.0.0.9:9999")
			pkt := buildStubStunReply(stunBindingSuccess, tid, mapped, c.otherAddr, rogue)
			c.enqueue(pkt, rogue)
			return len(b), nil
		}
		wantIP := changeFlags&stunChangeIP != 0
		wantPort := changeFlags&stunChangePort != 0
		respOrigin := origin
		if wantIP && wantPort {
			respOrigin = c.otherAddr
		} else if wantPort {
			respOrigin = netip.AddrPortFrom(origin.Addr(), c.otherAddr.Port())
		}
		switch c.mode {
		case stubUdpFullCone, stubUdpRewriteDst:
			pkt := buildStubStunReply(stunBindingSuccess, tid, mapped, c.otherAddr, respOrigin)
			c.enqueue(pkt, respOrigin)
		case stubUdpRestrictedCone:
			// Stateful address-dependent filter: allows replies from any IP already contacted.
			if !wantIP || otherContacted {
				pkt := buildStubStunReply(stunBindingSuccess, tid, mapped, c.otherAddr, respOrigin)
				c.enqueue(pkt, respOrigin)
			}
		case stubUdpPortRestrictedCone, stubUdpSymmetricADM, stubUdpSymmetricAPDM, stubUdpSymmetricTest3Drop, stubUdpDestinationLocked:
		}
		return len(b), nil
	}

	switch c.mode {
	case stubUdpSymmetricADM:
		if dst.Addr() != c.primaryAddr.Addr() {
			mapped = netip.MustParseAddrPort("203.0.113.10:40002")
		}
	case stubUdpSymmetricAPDM:
		if dst == c.otherAddr {
			mapped = netip.MustParseAddrPort("203.0.113.10:40003")
		} else if dst.Addr() != c.primaryAddr.Addr() {
			mapped = netip.MustParseAddrPort("203.0.113.10:40002")
		}
	case stubUdpSymmetricTest3Drop:
		if dst == c.otherAddr {
			return len(b), nil
		}
		if dst.Addr() != c.primaryAddr.Addr() {
			mapped = netip.MustParseAddrPort("203.0.113.10:40002")
		}
	}

	other := c.otherAddr
	if c.mode == stubUdpNoOtherAddr || c.primaryAddr.Addr().Is6() {
		other = netip.AddrPort{}
	}
	pkt := buildStubStunReply(stunBindingSuccess, tid, mapped, other, origin)
	c.enqueue(pkt, origin)
	return len(b), nil
}

func (c *stubStunPacketConn) enqueue(data []byte, from netip.AddrPort) {
	select {
	case c.queue <- stubDatagram{data: data, from: from}:
	default:
	}
}

func (c *stubStunPacketConn) ReadFrom(b []byte) (int, net.Addr, error) {
	c.mu.Lock()
	dl := c.deadline
	c.mu.Unlock()

	var timer <-chan time.Time
	if !dl.IsZero() {
		d := time.Until(dl)
		if d <= 0 {
			return 0, nil, context.DeadlineExceeded
		}
		t := time.NewTimer(d)
		defer t.Stop()
		timer = t.C
	}
	select {
	case msg := <-c.queue:
		n := copy(b, msg.data)
		return n, net.UDPAddrFromAddrPort(msg.from), nil
	case <-timer:
		return 0, nil, context.DeadlineExceeded
	case <-c.closed:
		return 0, nil, net.ErrClosed
	}
}

func (c *stubStunPacketConn) Close() error {
	c.closeOnce.Do(func() { close(c.closed) })
	return nil
}

func (c *stubStunPacketConn) LocalAddr() net.Addr {
	return net.UDPAddrFromAddrPort(netip.MustParseAddrPort("127.0.0.1:50000"))
}

func (c *stubStunPacketConn) SetDeadline(t time.Time) error    { return c.SetReadDeadline(t) }
func (c *stubStunPacketConn) SetWriteDeadline(time.Time) error { return nil }
func (c *stubStunPacketConn) SetReadDeadline(t time.Time) error {
	c.mu.Lock()
	c.deadline = t
	c.mu.Unlock()
	return nil
}

func parseChangeRequest(pkt []byte) uint32 {
	if len(pkt) < stunHeaderSize {
		return 0
	}
	end := stunHeaderSize + int(binary.BigEndian.Uint16(pkt[2:4]))
	if end > len(pkt) {
		end = len(pkt)
	}
	for pos := stunHeaderSize; pos+4 <= end; {
		t := binary.BigEndian.Uint16(pkt[pos : pos+2])
		l := int(binary.BigEndian.Uint16(pkt[pos+2 : pos+4]))
		if pos+4+l > end {
			break
		}
		if t == stunAttrChangeRequest && l == 4 {
			return binary.BigEndian.Uint32(pkt[pos+4 : pos+8])
		}
		pos += 4 + ((l + 3) &^ 3)
	}
	return 0
}

func buildStubStunReply(msgType uint16, tid [12]byte, mapped, other, origin netip.AddrPort) []byte {
	var attrs []byte
	appendAddr := func(attrType uint16, ap netip.AddrPort, xor bool) {
		if !ap.IsValid() {
			return
		}
		if ap.Addr().Is6() {
			var b [24]byte
			binary.BigEndian.PutUint16(b[0:2], attrType)
			binary.BigEndian.PutUint16(b[2:4], 20)
			b[5] = 0x02
			port := ap.Port()
			ip := ap.Addr().As16()
			if xor {
				port ^= uint16(stunMagicCookie >> 16)
				var mask [16]byte
				binary.BigEndian.PutUint32(mask[0:4], stunMagicCookie)
				copy(mask[4:16], tid[:])
				for i := range ip {
					ip[i] ^= mask[i]
				}
			}
			binary.BigEndian.PutUint16(b[6:8], port)
			copy(b[8:24], ip[:])
			attrs = append(attrs, b[:]...)
			return
		}
		var b [12]byte
		binary.BigEndian.PutUint16(b[0:2], attrType)
		binary.BigEndian.PutUint16(b[2:4], 8)
		b[5] = 0x01
		port := ap.Port()
		ip := ap.Addr().As4()
		if xor {
			port ^= uint16(stunMagicCookie >> 16)
			var cookie [4]byte
			binary.BigEndian.PutUint32(cookie[:], stunMagicCookie)
			for i := range ip {
				ip[i] ^= cookie[i]
			}
		}
		binary.BigEndian.PutUint16(b[6:8], port)
		copy(b[8:12], ip[:])
		attrs = append(attrs, b[:]...)
	}

	appendAddr(stunAttrXorMappedAddress, mapped, true)
	appendAddr(stunAttrOtherAddress, other, false)
	appendAddr(stunAttrResponseOrigin, origin, false)

	pkt := make([]byte, stunHeaderSize+len(attrs))
	binary.BigEndian.PutUint16(pkt[0:2], msgType)
	binary.BigEndian.PutUint16(pkt[2:4], uint16(len(attrs)))
	binary.BigEndian.PutUint32(pkt[4:8], stunMagicCookie)
	copy(pkt[8:20], tid[:])
	copy(pkt[stunHeaderSize:], attrs)
	return pkt
}

func TestProbeProxyUdpNatTypes(t *testing.T) {
	cases := []struct {
		name      string
		support   bool
		mode      stubUdpMode
		status    string
		natType   string
		mapping   string
		filtering string
	}{
		{"disabled", false, stubUdpFullCone, udpProbeStatusDisabled, "", "", ""},
		{"full-cone", true, stubUdpFullCone, udpProbeStatusSupported, natTypeFullCone, natBehaviorEndpointIndependent, natBehaviorEndpointIndependent},
		{"restricted-cone", true, stubUdpRestrictedCone, udpProbeStatusSupported, natTypeRestrictedCone, natBehaviorEndpointIndependent, natBehaviorAddressDependent},
		{"port-restricted-cone", true, stubUdpPortRestrictedCone, udpProbeStatusSupported, natTypePortRestrictedCone, natBehaviorEndpointIndependent, natBehaviorAddressAndPortDependent},
		{"symmetric-adm", true, stubUdpSymmetricADM, udpProbeStatusSupported, natTypeSymmetric, natBehaviorAddressDependent, natBehaviorAddressAndPortDependent},
		{"symmetric-apdm", true, stubUdpSymmetricAPDM, udpProbeStatusSupported, natTypeSymmetric, natBehaviorAddressAndPortDependent, natBehaviorAddressAndPortDependent},
		{"symmetric-test3-drop", true, stubUdpSymmetricTest3Drop, udpProbeStatusSupported, natTypeSymmetric, natBehaviorUnknown, natBehaviorAddressAndPortDependent},
		{"destination-locked", true, stubUdpDestinationLocked, udpProbeStatusSupported, natTypeUnknown, natBehaviorUnknown, natBehaviorAddressAndPortDependent},
		{"no-other-addr", true, stubUdpNoOtherAddr, udpProbeStatusSupported, natTypeUnknown, natBehaviorUnknown, natBehaviorUnknown},
		{"change-req-error", true, stubUdpChangeReqError, udpProbeStatusSupported, natTypeUnknown, natBehaviorEndpointIndependent, natBehaviorUnknown},
		{"change-req-ignored", true, stubUdpChangeReqIgnored, udpProbeStatusSupported, natTypeUnknown, natBehaviorEndpointIndependent, natBehaviorUnknown},
		{"change-req-wrong-peer", true, stubUdpChangeReqWrongPeer, udpProbeStatusSupported, natTypeUnknown, natBehaviorEndpointIndependent, natBehaviorUnknown},
		{"drop-all", true, stubUdpDropAll, udpProbeStatusTimeout, "", "", ""},
		{"dial-error", true, stubUdpDialError, udpProbeStatusFailed, "", "", ""},
	}

	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			proxy := newStubUdpProxy("node-a", tc.support, tc.mode)
			res := probeProxyUdp(context.Background(), proxy, []string{"127.0.0.1:3478"}, 6*time.Second)
			if res.Status != tc.status {
				t.Fatalf("status = %q, want %q (result=%+v)", res.Status, tc.status, res)
			}
			if res.NatType != tc.natType {
				t.Errorf("natType = %q, want %q", res.NatType, tc.natType)
			}
			if res.Mapping != tc.mapping {
				t.Errorf("mapping = %q, want %q", res.Mapping, tc.mapping)
			}
			if res.Filtering != tc.filtering {
				t.Errorf("filtering = %q, want %q", res.Filtering, tc.filtering)
			}
			if tc.status == udpProbeStatusSupported {
				if res.Delay < 1 {
					t.Errorf("delay = %d, want >= 1", res.Delay)
				}
				if res.ExternalAddr != "203.0.113.10:40001" {
					t.Errorf("externalAddr = %q, want 203.0.113.10:40001", res.ExternalAddr)
				}
			}
		})
	}
}

func TestProbeProxyUdpTruncatedBudgetDoesNotFabricatePortRestricted(t *testing.T) {
	proxy := newStubUdpProxy("node-a", true, stubUdpPortRestrictedCone)
	// Budget allows Test I and Filtering Test II, but expires during Filtering Test III.
	res := probeProxyUdp(context.Background(), proxy, []string{"127.0.0.1:3478"}, 1500*time.Millisecond)
	if res.Status != udpProbeStatusSupported {
		t.Fatalf("status = %q, want supported", res.Status)
	}
	if res.NatType != natTypeUnknown || res.Filtering != natBehaviorUnknown {
		t.Fatalf("truncated budget produced definitive NAT=%q filtering=%q, want unknown", res.NatType, res.Filtering)
	}
}

func TestProbeProxyUdpIPv6AndAdapterRewrite(t *testing.T) {
	v6Proxy := newStubUdpProxy("v6-node", true, stubUdpFullCone)
	v6Res := probeProxyUdp(context.Background(), v6Proxy, []string{"[::1]:3478"}, 3*time.Second)
	if v6Res.Status != udpProbeStatusSupported || v6Res.ExternalAddr != "[2001:db8::10]:40001" {
		t.Fatalf("ipv6 result = %+v, want supported with v6 external addr", v6Res)
	}

	rwProxy := newStubUdpProxy("rw-node", true, stubUdpRewriteDst)
	rwRes := probeProxyUdp(context.Background(), rwProxy, []string{"127.0.0.1:3478"}, 3*time.Second)
	if rwRes.Status != udpProbeStatusSupported || rwRes.NatType != natTypeFullCone {
		t.Fatalf("rewrite result = %+v, want supported full-cone", rwRes)
	}

	remoteDnsRes := probeProxyUdp(context.Background(), rwProxy, []string{"remote-only.invalid:3478"}, 3*time.Second)
	if remoteDnsRes.Status != udpProbeStatusSupported || remoteDnsRes.NatType != natTypeFullCone {
		t.Fatalf("remote-dns result = %+v, want supported full-cone", remoteDnsRes)
	}
}

func TestParseStunResponseRejectsMalformedAttributes(t *testing.T) {
	tid, _ := buildStunBindingRequest(0)
	valid := buildStubStunReply(stunBindingSuccess, tid, netip.MustParseAddrPort("203.0.113.10:40001"), netip.AddrPort{}, netip.AddrPort{})
	if _, ok := parseStunResponse(valid, tid); !ok {
		t.Fatal("valid STUN reply rejected")
	}

	misaligned := append([]byte(nil), valid...)
	binary.BigEndian.PutUint16(misaligned[2:4], uint16(len(misaligned)-stunHeaderSize-1))
	if _, ok := parseStunResponse(misaligned, tid); ok {
		t.Fatal("misaligned STUN message length must be rejected")
	}

	overrun := append([]byte(nil), valid...)
	overrun = append(overrun, 0x80, 0x22, 0x00, 0x10, 0x01, 0x02, 0x03, 0x04)
	binary.BigEndian.PutUint16(overrun[2:4], uint16(len(overrun)-stunHeaderSize))
	if _, ok := parseStunResponse(overrun, tid); ok {
		t.Fatal("overrunning STUN attribute must be rejected")
	}
}

func TestHandleProbeUdpMissingProxy(t *testing.T) {
	res := handleProbeUdp(&UdpProbeParams{ProxyName: "does-not-exist", Timeout: 1000})
	if res.Status != udpProbeStatusFailed {
		t.Fatalf("status = %q, want %q", res.Status, udpProbeStatusFailed)
	}
}

func TestUsableOtherAddrRejectsPrivateIPs(t *testing.T) {
	primary := netip.MustParseAddrPort("185.125.180.70:3478")
	if usableOtherAddr(primary, primary, netip.MustParseAddrPort("10.10.0.62:3479")) {
		t.Fatal("private RFC1918 other address must be rejected")
	}
	if usableOtherAddr(primary, primary, netip.MustParseAddrPort("185.125.180.70:3479")) {
		t.Fatal("same-IP other address must be rejected")
	}
	if !usableOtherAddr(primary, primary, netip.MustParseAddrPort("185.125.180.71:3479")) {
		t.Fatal("valid dual-IP other address must be accepted")
	}
}
