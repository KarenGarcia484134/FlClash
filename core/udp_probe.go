package core

import (
	"bytes"
	"context"
	"crypto/rand"
	"encoding/binary"
	"errors"
	"net"
	"net/netip"
	"strconv"
	"time"

	"github.com/metacubex/mihomo/component/resolver"
	"github.com/metacubex/mihomo/constant"
)

const (
	udpProbeStatusSupported = "supported"
	udpProbeStatusDisabled  = "disabled"
	udpProbeStatusTimeout   = "timeout"
	udpProbeStatusFailed    = "failed"

	natTypeFullCone           = "full-cone"
	natTypeRestrictedCone     = "restricted-cone"
	natTypePortRestrictedCone = "port-restricted-cone"
	natTypeSymmetric          = "symmetric"
	natTypeUnknown            = "unknown"

	natBehaviorEndpointIndependent     = "endpoint-independent"
	natBehaviorAddressDependent        = "address-dependent"
	natBehaviorAddressAndPortDependent = "address-and-port-dependent"
	natBehaviorUnknown                 = "unknown"

	defaultUdpProbeTimeout  = 8 * time.Second
	udpProbeTest1Timeout    = 1800 * time.Millisecond
	udpProbeTest1RetryDelay = 800 * time.Millisecond
	udpProbeStepTimeout     = 1100 * time.Millisecond
	udpProbeStepRetryDelay  = 500 * time.Millisecond

	stunBindingRequest       uint16 = 0x0001
	stunBindingSuccess       uint16 = 0x0101
	stunBindingError         uint16 = 0x0111
	stunMagicCookie          uint32 = 0x2112A442
	stunHeaderSize                  = 20
	stunAttrMappedAddress    uint16 = 0x0001
	stunAttrChangeRequest    uint16 = 0x0003
	stunAttrSourceAddress    uint16 = 0x0004
	stunAttrChangedAddress   uint16 = 0x0005
	stunAttrXorMappedAddress uint16 = 0x0020
	stunAttrResponseOrigin   uint16 = 0x802b
	stunAttrOtherAddress     uint16 = 0x802c

	stunChangePort uint32 = 0x00000002
	stunChangeIP   uint32 = 0x00000004
)

var defaultUdpProbeServers = []string{
	"stun.voipgate.com:3478",
	"stun.sip.us:3478",
	"stun.voipbuster.com:3478",
	"stun.miwifi.com:3478",
	"stun.l.google.com:19302",
}

type UdpProbeParams struct {
	ProxyName string   `json:"proxy-name"`
	Servers   []string `json:"servers,omitempty"`
	Timeout   int64    `json:"timeout"`
}

type UdpProbeResult struct {
	Status       string `json:"status"`
	NatType      string `json:"nat-type,omitempty"`
	Mapping      string `json:"mapping,omitempty"`
	Filtering    string `json:"filtering,omitempty"`
	Delay        int64  `json:"delay"`
	ExternalAddr string `json:"external-addr,omitempty"`
	Server       string `json:"server,omitempty"`
	Error        string `json:"error,omitempty"`
}

type stunResponse struct {
	msgType uint16
	mapped  netip.AddrPort
	other   netip.AddrPort
	origin  netip.AddrPort
	from    netip.AddrPort
	rtt     time.Duration
}

type stunExchangeOutcome int

const (
	stunOutcomeReply stunExchangeOutcome = iota
	stunOutcomeStepTimeout
	stunOutcomeAborted
)

func handleProbeUdp(params *UdpProbeParams) *UdpProbeResult {
	proxy := lookupProxy(params.ProxyName)
	if proxy == nil {
		return &UdpProbeResult{Status: udpProbeStatusFailed, Error: "proxy not found"}
	}
	return probeProxyUdp(context.Background(), proxy, params.Servers, timeoutFromMillis(params.Timeout, defaultUdpProbeTimeout))
}

func probeProxyUdp(parent context.Context, proxy constant.Proxy, servers []string, timeout time.Duration) *UdpProbeResult {
	if !proxy.SupportUDP() {
		return &UdpProbeResult{Status: udpProbeStatusDisabled}
	}
	if !probeSlots.acquireWithin(parent, timeout) {
		return &UdpProbeResult{Status: udpProbeStatusTimeout}
	}
	defer probeSlots.release()

	ctx, cancel := context.WithTimeout(parent, timeout)
	defer cancel()

	candidates := servers
	if len(candidates) == 0 {
		candidates = defaultUdpProbeServers
	}

	var fallback *UdpProbeResult
	var sawTimeout bool
	var lastErr string

	for _, server := range candidates {
		if ctx.Err() != nil {
			sawTimeout = true
			break
		}
		if fallback != nil {
			if deadline, ok := ctx.Deadline(); ok && time.Until(deadline) < 1500*time.Millisecond {
				break
			}
		}
		res, complete, timedOut, errMsg := probeUdpServer(ctx, proxy, server)
		if res != nil {
			if complete {
				return res
			}
			if fallback == nil {
				fallback = res
			}
			continue
		}
		if timedOut {
			sawTimeout = true
		}
		if errMsg != "" {
			lastErr = errMsg
		}
	}

	if fallback != nil {
		return fallback
	}
	if sawTimeout || errors.Is(ctx.Err(), context.DeadlineExceeded) {
		return &UdpProbeResult{Status: udpProbeStatusTimeout, Error: lastErr}
	}
	return &UdpProbeResult{Status: udpProbeStatusFailed, Error: lastErr}
}

func probeUdpServer(ctx context.Context, proxy constant.Proxy, server string) (*UdpProbeResult, bool, bool, string) {
	host, port, err := splitHostPort(server)
	if err != nil {
		return nil, false, false, err.Error()
	}

	candidates, hostForMeta, dnsErr := resolveStunIPs(ctx, host)
	if len(candidates) == 0 {
		// Let the proxy adapter attempt remote/custom DNS when local lookup fails.
		return probeUdpEndpoint(ctx, proxy, server, host, netip.AddrPortFrom(netip.Addr{}, port), dnsErr)
	}

	var fallback *UdpProbeResult
	var sawTimeout bool
	var lastErr string
	for _, ip := range candidates {
		res, complete, timedOut, errMsg := probeUdpEndpoint(ctx, proxy, server, hostForMeta, netip.AddrPortFrom(ip, port), nil)
		if res != nil {
			if complete {
				return res, true, false, ""
			}
			if fallback == nil {
				fallback = res
			}
			continue
		}
		if timedOut {
			sawTimeout = true
		}
		if errMsg != "" {
			lastErr = errMsg
		}
	}
	if fallback != nil {
		return fallback, false, false, ""
	}
	return nil, false, sawTimeout, lastErr
}

func probeUdpEndpoint(
	ctx context.Context,
	proxy constant.Proxy,
	server string,
	hostForMeta string,
	target netip.AddrPort,
	dnsErr error,
) (*UdpProbeResult, bool, bool, string) {
	pc, primaryAddr, err := dialUdpProxy(ctx, proxy, hostForMeta, target)
	if err != nil {
		if !target.Addr().IsValid() && dnsErr != nil {
			return nil, false, isTimeoutError(dnsErr) || isTimeoutError(err), err.Error()
		}
		return nil, false, isTimeoutError(err), err.Error()
	}
	stopClose := context.AfterFunc(ctx, func() { _ = pc.Close() })
	defer func() {
		stopClose()
		_ = pc.Close()
	}()
	if !primaryAddr.Addr().IsValid() {
		return nil, false, isTimeoutError(dnsErr), errorString(dnsErr)
	}

	resp1, outcome1, err := stunExchange(ctx, pc, primaryAddr, 0, udpProbeTest1Timeout, udpProbeTest1RetryDelay)
	if outcome1 != stunOutcomeReply {
		return nil, false, outcome1 == stunOutcomeStepTimeout || isTimeoutError(err), errorString(err)
	}
	if resp1.msgType != stunBindingSuccess || !resp1.mapped.IsValid() {
		return nil, false, false, "invalid STUN response"
	}

	delayMs := resp1.rtt.Milliseconds()
	if delayMs < 1 {
		delayMs = 1
	}

	result := &UdpProbeResult{
		Status:       udpProbeStatusSupported,
		NatType:      natTypeUnknown,
		Mapping:      natBehaviorUnknown,
		Filtering:    natBehaviorUnknown,
		Delay:        delayMs,
		ExternalAddr: resp1.mapped.String(),
		Server:       server,
	}

	origin := resp1.origin
	if !origin.IsValid() {
		origin = primaryAddr
	}
	if !usableOtherAddr(primaryAddr, origin, resp1.other) {
		return result, false, false, ""
	}

	// RFC 5780 §§4.4–4.5: run filtering tests before contacting other.Addr()
	// on this socket, otherwise an outbound packet to other.Addr() punches a hole
	// in an address-dependent filter and makes restricted-cone look like full-cone.
	filtering := probeFilteringBehavior(ctx, pc, origin, resp1.other)
	result.Filtering = filtering

	altIPPrimaryPort := netip.AddrPortFrom(resp1.other.Addr(), origin.Port())
	resp2, outcome2, _ := stunExchange(ctx, pc, altIPPrimaryPort, 0, udpProbeStepTimeout, udpProbeStepRetryDelay)
	if outcome2 != stunOutcomeReply || resp2.msgType != stunBindingSuccess || !resp2.mapped.IsValid() {
		return result, false, false, ""
	}
	if isDestinationLocked(resp2, origin.Addr()) {
		return result, true, false, ""
	}

	if resp2.mapped != resp1.mapped {
		resp3, outcome3, _ := stunExchange(ctx, pc, resp1.other, 0, udpProbeStepTimeout, udpProbeStepRetryDelay)
		if outcome3 == stunOutcomeReply && resp3.msgType == stunBindingSuccess && resp3.mapped.IsValid() {
			if resp3.mapped == resp2.mapped {
				result.Mapping = natBehaviorAddressDependent
			} else {
				result.Mapping = natBehaviorAddressAndPortDependent
			}
		}
		result.NatType = natTypeSymmetric
		return result, true, false, ""
	}

	result.Mapping = natBehaviorEndpointIndependent
	switch filtering {
	case natBehaviorEndpointIndependent:
		result.NatType = natTypeFullCone
	case natBehaviorAddressDependent:
		result.NatType = natTypeRestrictedCone
	case natBehaviorAddressAndPortDependent:
		result.NatType = natTypePortRestrictedCone
	default:
		result.NatType = natTypeUnknown
	}
	return result, true, false, ""
}

func probeFilteringBehavior(ctx context.Context, pc constant.PacketConn, origin netip.AddrPort, other netip.AddrPort) string {
	filt2, outcome2, _ := stunExchange(ctx, pc, origin, stunChangeIP|stunChangePort, udpProbeStepTimeout, udpProbeStepRetryDelay)
	switch outcome2 {
	case stunOutcomeReply:
		if filt2.msgType == stunBindingSuccess && matchesFilterOrigin(filt2, other, origin, true) {
			return natBehaviorEndpointIndependent
		}
		return natBehaviorUnknown
	case stunOutcomeAborted:
		return natBehaviorUnknown
	}

	expectedPortOnly := netip.AddrPortFrom(origin.Addr(), other.Port())
	filt3, outcome3, _ := stunExchange(ctx, pc, origin, stunChangePort, udpProbeStepTimeout, udpProbeStepRetryDelay)
	switch outcome3 {
	case stunOutcomeReply:
		if filt3.msgType == stunBindingSuccess && matchesFilterOrigin(filt3, expectedPortOnly, origin, false) {
			return natBehaviorAddressDependent
		}
		return natBehaviorUnknown
	case stunOutcomeStepTimeout:
		return natBehaviorAddressAndPortDependent
	default:
		return natBehaviorUnknown
	}
}

func matchesFilterOrigin(resp *stunResponse, expected netip.AddrPort, primary netip.AddrPort, requireDiffIP bool) bool {
	src := responseSource(resp)
	if !src.IsValid() || src != expected {
		return false
	}
	if resp.from.IsValid() {
		if requireDiffIP && resp.from.Addr() == primary.Addr() {
			return false
		}
		if resp.from == primary {
			return false
		}
	}
	return true
}

func responseSource(resp *stunResponse) netip.AddrPort {
	if resp.origin.IsValid() {
		return resp.origin
	}
	return resp.from
}

func isDestinationLocked(resp *stunResponse, primaryIP netip.Addr) bool {
	src := responseSource(resp)
	return src.IsValid() && src.Addr() == primaryIP
}

func usableOtherAddr(primary netip.AddrPort, origin netip.AddrPort, other netip.AddrPort) bool {
	if !other.IsValid() || other.Port() == 0 {
		return false
	}
	if other.Addr().Is4() != primary.Addr().Is4() {
		return false
	}
	if other.Addr() == origin.Addr() || other.Port() == origin.Port() {
		return false
	}
	if primary.Addr().IsLoopback() {
		return other.Addr().IsLoopback()
	}
	return isGlobalUnicast(other.Addr())
}

func isGlobalUnicast(ip netip.Addr) bool {
	if !ip.IsValid() || ip.IsPrivate() || ip.IsLoopback() || ip.IsUnspecified() || ip.IsLinkLocalUnicast() || ip.IsMulticast() {
		return false
	}
	if ip.Is4() && sharedAddressSpace.Contains(ip) {
		return false
	}
	return true
}

func dialUdpProxy(ctx context.Context, proxy constant.Proxy, host string, dst netip.AddrPort) (constant.PacketConn, netip.AddrPort, error) {
	srcIP := netip.AddrFrom4([4]byte{127, 0, 0, 1})
	if dst.Addr().Is6() {
		srcIP = netip.IPv6Loopback()
	}
	metadata := &constant.Metadata{
		NetWork: constant.UDP,
		Type:    constant.INNER,
		DNSMode: constant.DNSNormal,
		Host:    host,
		DstIP:   dst.Addr(),
		DstPort: dst.Port(),
		SrcIP:   srcIP,
		SrcPort: randomEphemeralPort(),
		Process: constant.MihomoName,
	}
	pc, err := proxy.ListenPacketContext(ctx, metadata)
	if err != nil {
		return nil, netip.AddrPort{}, err
	}
	resolved := dst
	if metadata.DstIP.IsValid() && metadata.DstPort != 0 {
		resolved = netip.AddrPortFrom(metadata.DstIP.Unmap(), metadata.DstPort)
	}
	return pc, resolved, nil
}

func randomEphemeralPort() uint16 {
	var b [2]byte
	_, _ = rand.Read(b[:])
	return 49152 + binary.BigEndian.Uint16(b[:])%16383
}

func splitHostPort(server string) (string, uint16, error) {
	host, portStr, err := net.SplitHostPort(server)
	if err != nil {
		return "", 0, err
	}
	port, err := strconv.ParseUint(portStr, 10, 16)
	if err != nil || port == 0 {
		return "", 0, errors.New("invalid STUN port")
	}
	return host, uint16(port), nil
}

func resolveStunIPs(ctx context.Context, host string) ([]netip.Addr, string, error) {
	if ip, err := netip.ParseAddr(host); err == nil {
		return []netip.Addr{ip.Unmap()}, "", nil
	}
	var result []netip.Addr
	addUnique := func(ip netip.Addr) {
		ip = ip.Unmap()
		if !ip.IsValid() {
			return
		}
		for _, existing := range result {
			if existing.Is4() == ip.Is4() {
				return
			}
		}
		result = append(result, ip)
	}

	var lastErr error
	if resolver.DefaultResolver != nil {
		if ip4, err := resolver.ResolveIPv4(ctx, host); err == nil {
			addUnique(ip4)
		} else {
			lastErr = err
		}
		if ip6, err := resolver.ResolveIPv6(ctx, host); err == nil {
			addUnique(ip6)
		} else if lastErr == nil {
			lastErr = err
		}
	}
	if len(result) == 0 {
		if ips4, err := net.DefaultResolver.LookupNetIP(ctx, "ip4", host); err == nil {
			for _, ip := range ips4 {
				addUnique(ip)
			}
		} else {
			lastErr = err
		}
		if ips6, err := net.DefaultResolver.LookupNetIP(ctx, "ip6", host); err == nil {
			for _, ip := range ips6 {
				addUnique(ip)
			}
		} else if lastErr == nil {
			lastErr = err
		}
	}
	if len(result) > 0 {
		return result, host, nil
	}
	if lastErr == nil {
		lastErr = errors.New("no IP address for STUN server")
	}
	return nil, host, lastErr
}

func stunExchange(
	ctx context.Context,
	pc constant.PacketConn,
	dst netip.AddrPort,
	changeFlags uint32,
	stepTimeout time.Duration,
	retryDelay time.Duration,
) (*stunResponse, stunExchangeOutcome, error) {
	now := time.Now()
	stepDeadline := now.Add(stepTimeout)
	deadline := stepDeadline
	truncatedByParent := false
	if parentDeadline, ok := ctx.Deadline(); ok && parentDeadline.Before(deadline) {
		deadline = parentDeadline
		truncatedByParent = true
	}
	if !deadline.After(now) {
		return nil, stunOutcomeAborted, context.DeadlineExceeded
	}

	tid, packet := buildStunBindingRequest(changeFlags)
	udpDst := net.UDPAddrFromAddrPort(dst)

	startedAt := time.Now()
	_ = pc.SetWriteDeadline(deadline)
	_, err := pc.WriteTo(packet, udpDst)
	_ = pc.SetWriteDeadline(time.Time{})
	if err != nil {
		return nil, stunOutcomeAborted, err
	}

	retried := false
	nextRetry := startedAt.Add(retryDelay)
	buf := make([]byte, 1500)

	for {
		now = time.Now()
		if !now.Before(deadline) {
			_ = pc.SetReadDeadline(time.Time{})
			if ctx.Err() != nil || truncatedByParent {
				return nil, stunOutcomeAborted, context.DeadlineExceeded
			}
			return nil, stunOutcomeStepTimeout, context.DeadlineExceeded
		}
		readUntil := deadline
		if !retried && nextRetry.Before(readUntil) {
			readUntil = nextRetry
		}
		_ = pc.SetReadDeadline(readUntil)
		n, from, err := pc.ReadFrom(buf)
		if err != nil {
			_ = pc.SetReadDeadline(time.Time{})
			if ctx.Err() != nil {
				return nil, stunOutcomeAborted, ctx.Err()
			}
			if isTimeoutError(err) {
				if !retried && time.Now().Before(deadline) {
					retried = true
					_ = pc.SetWriteDeadline(deadline)
					_, wErr := pc.WriteTo(packet, udpDst)
					_ = pc.SetWriteDeadline(time.Time{})
					if wErr != nil {
						return nil, stunOutcomeAborted, wErr
					}
					continue
				}
				if truncatedByParent {
					return nil, stunOutcomeAborted, context.DeadlineExceeded
				}
				return nil, stunOutcomeStepTimeout, context.DeadlineExceeded
			}
			return nil, stunOutcomeAborted, err
		}

		resp, ok := parseStunResponse(buf[:n], tid)
		if !ok {
			continue
		}
		_ = pc.SetReadDeadline(time.Time{})
		resp.rtt = time.Since(startedAt)
		if from != nil {
			if ua, ok := from.(*net.UDPAddr); ok {
				if ap, ok := netip.AddrFromSlice(ua.IP); ok {
					resp.from = netip.AddrPortFrom(ap.Unmap(), uint16(ua.Port))
				}
			} else if ap, err := netip.ParseAddrPort(from.String()); err == nil {
				resp.from = netip.AddrPortFrom(ap.Addr().Unmap(), ap.Port())
			}
		}
		return resp, stunOutcomeReply, nil
	}
}

func buildStunBindingRequest(changeFlags uint32) ([12]byte, []byte) {
	var tid [12]byte
	_, _ = rand.Read(tid[:])

	attrLen := 0
	if changeFlags != 0 {
		attrLen = 8
	}
	pkt := make([]byte, stunHeaderSize+attrLen)
	binary.BigEndian.PutUint16(pkt[0:2], stunBindingRequest)
	binary.BigEndian.PutUint16(pkt[2:4], uint16(attrLen))
	binary.BigEndian.PutUint32(pkt[4:8], stunMagicCookie)
	copy(pkt[8:20], tid[:])
	if changeFlags != 0 {
		binary.BigEndian.PutUint16(pkt[20:22], stunAttrChangeRequest)
		binary.BigEndian.PutUint16(pkt[22:24], 4)
		binary.BigEndian.PutUint32(pkt[24:28], changeFlags)
	}
	return tid, pkt
}

func parseStunResponse(data []byte, expectedTID [12]byte) (*stunResponse, bool) {
	if len(data) < stunHeaderSize {
		return nil, false
	}
	msgType := binary.BigEndian.Uint16(data[0:2])
	msgLen := int(binary.BigEndian.Uint16(data[2:4]))
	cookie := binary.BigEndian.Uint32(data[4:8])
	if msgLen%4 != 0 || cookie != stunMagicCookie || !bytes.Equal(data[8:20], expectedTID[:]) {
		return nil, false
	}
	if msgType != stunBindingSuccess && msgType != stunBindingError {
		return nil, false
	}
	end := stunHeaderSize + msgLen
	if end > len(data) {
		return nil, false
	}

	resp := &stunResponse{msgType: msgType}
	var mappedFallback, otherFallback, originFallback netip.AddrPort

	pos := stunHeaderSize
	for pos < end {
		if pos+4 > end {
			return nil, false
		}
		attrType := binary.BigEndian.Uint16(data[pos : pos+2])
		attrLen := int(binary.BigEndian.Uint16(data[pos+2 : pos+4]))
		valStart := pos + 4
		valEnd := valStart + attrLen
		nextPos := valStart + ((attrLen + 3) &^ 3)
		if valEnd > end || nextPos > end {
			return nil, false
		}
		val := data[valStart:valEnd]
		switch attrType {
		case stunAttrXorMappedAddress:
			if ap, ok := parseStunAddr(val, true, expectedTID); ok {
				resp.mapped = ap
			}
		case stunAttrMappedAddress:
			if ap, ok := parseStunAddr(val, false, expectedTID); ok {
				mappedFallback = ap
			}
		case stunAttrOtherAddress:
			if ap, ok := parseStunAddr(val, false, expectedTID); ok {
				resp.other = ap
			}
		case stunAttrChangedAddress:
			if ap, ok := parseStunAddr(val, false, expectedTID); ok {
				otherFallback = ap
			}
		case stunAttrResponseOrigin:
			if ap, ok := parseStunAddr(val, false, expectedTID); ok {
				resp.origin = ap
			}
		case stunAttrSourceAddress:
			if ap, ok := parseStunAddr(val, false, expectedTID); ok {
				originFallback = ap
			}
		}
		pos = nextPos
	}

	if !resp.mapped.IsValid() {
		resp.mapped = mappedFallback
	}
	if !resp.other.IsValid() {
		resp.other = otherFallback
	}
	if !resp.origin.IsValid() {
		resp.origin = originFallback
	}
	return resp, true
}

func parseStunAddr(val []byte, xor bool, tid [12]byte) (netip.AddrPort, bool) {
	if len(val) < 8 {
		return netip.AddrPort{}, false
	}
	family := val[1]
	port := binary.BigEndian.Uint16(val[2:4])
	if xor {
		port ^= uint16(stunMagicCookie >> 16)
	}
	switch family {
	case 0x01:
		var ip [4]byte
		copy(ip[:], val[4:8])
		if xor {
			var cookieBytes [4]byte
			binary.BigEndian.PutUint32(cookieBytes[:], stunMagicCookie)
			for i := range ip {
				ip[i] ^= cookieBytes[i]
			}
		}
		return netip.AddrPortFrom(netip.AddrFrom4(ip), port), true
	case 0x02:
		if len(val) < 20 {
			return netip.AddrPort{}, false
		}
		var ip [16]byte
		copy(ip[:], val[4:20])
		if xor {
			var mask [16]byte
			binary.BigEndian.PutUint32(mask[0:4], stunMagicCookie)
			copy(mask[4:16], tid[:])
			for i := range ip {
				ip[i] ^= mask[i]
			}
		}
		return netip.AddrPortFrom(netip.AddrFrom16(ip), port), true
	default:
		return netip.AddrPort{}, false
	}
}

func isTimeoutError(err error) bool {
	var netErr net.Error
	return errors.Is(err, context.DeadlineExceeded) || (errors.As(err, &netErr) && netErr.Timeout())
}

func errorString(err error) string {
	if err == nil {
		return ""
	}
	return err.Error()
}
