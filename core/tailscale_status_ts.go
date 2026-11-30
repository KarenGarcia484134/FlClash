//go:build with_gvisor && !no_tailscale

package core

import (
	"context"
	"errors"
	"maps"
	"net/netip"
	"slices"
	"sort"
	"sync"
	"time"

	"github.com/metacubex/mihomo/adapter/outbound"
	"github.com/metacubex/mihomo/adapter/outboundgroup"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/tunnel"
	"github.com/metacubex/tailscale/ipn/ipnstate"
	"github.com/metacubex/tailscale/tailcfg"
)

const tailscalePingMaxAttempts = 6

var tailscalePingRetryDelay = 750 * time.Millisecond
var tailscalePingDiscoTimeout = 3 * time.Second

func tailscalePing(ctx context.Context, name, target string) TailscalePingResult {
	result := TailscalePingResult{Target: target, LatencyMs: -1}
	ip, err := netip.ParseAddr(target)
	if err != nil {
		result.Error = err.Error()
		return result
	}
	node, ok := findTailscaleNode(tunnel.AllProxies(), name)
	if !ok {
		result.Error = errTailscaleNodeMissing.Error()
		return result
	}
	return pingTailscalePeer(ctx, target, ip, node.Ping)
}

func pingTailscalePeer(ctx context.Context, target string, ip netip.Addr, ping func(context.Context, netip.Addr, tailcfg.PingType) (*ipnstate.PingResult, error)) TailscalePingResult {
	var lastGood *ipnstate.PingResult
	for attempt := range tailscalePingMaxAttempts {
		if attempt > 0 {
			select {
			case <-ctx.Done():
			case <-time.After(tailscalePingRetryDelay):
			}
			if ctx.Err() != nil {
				break
			}
		}
		discoCtx, cancel := context.WithTimeout(ctx, tailscalePingDiscoTimeout)
		res, err := ping(discoCtx, ip, tailcfg.PingDisco)
		cancel()
		if err == nil && res != nil && res.Err == "" {
			lastGood = res
			if res.Endpoint != "" {
				break
			}
			continue
		}
		if lastGood != nil {
			break
		}
		if ctx.Err() == nil {
			if tsmp, tsmpErr := ping(ctx, ip, tailcfg.PingTSMP); tsmpErr == nil && tsmp != nil && tsmp.Err == "" {
				return convertTailscalePing(target, tsmp)
			}
		}
		if err != nil {
			return TailscalePingResult{Target: target, LatencyMs: -1, Error: err.Error()}
		}
		if res == nil {
			return TailscalePingResult{Target: target, LatencyMs: -1, Error: "empty ping result"}
		}
		return convertTailscalePing(target, res)
	}
	return convertTailscalePing(target, lastGood)
}

func convertTailscalePing(target string, res *ipnstate.PingResult) TailscalePingResult {
	result := TailscalePingResult{
		Target:    target,
		LatencyMs: -1,
		Endpoint:  res.Endpoint,
		DERPID:    res.DERPRegionID,
		DERPCode:  res.DERPRegionCode,
		PeerRelay: res.PeerRelay,
		Error:     res.Err,
	}
	if res.Err == "" {
		ms := int(res.LatencySeconds*1000 + 0.5)
		result.LatencyMs = max(ms, 1)
	}
	return result
}

func findTailscaleNode(proxies map[string]C.Proxy, name string) (*outbound.Tailscale, bool) {
	if proxy, ok := proxies[name]; ok && proxy != nil {
		if node, ok := outbound.UnwrapTailscale(proxy.Adapter()); ok {
			return node, true
		}
	}
	return nil, false
}

func tailscaleStatus(ctx context.Context, params TailscaleStatusParams) (TailscaleStatusResult, error) {
	node, ok := findTailscaleNode(tunnel.AllProxies(), params.Name)
	if !ok {
		return TailscaleStatusResult{}, errTailscaleNodeMissing
	}
	if params.Start && !node.Started() {
		if err := node.Start(ctx); err != nil {
			return TailscaleStatusResult{Started: node.Started(), DialerProxy: node.DialerProxy()}, err
		}
	} else if params.Start {
		// A connect on a node that is already up but stuck logged out after
		// a failed control dial retries the login now: on a fresh network,
		// with whatever dialer-proxy the node has now.
		node.NetworkChanged()
		if err := node.Reconnect(ctx); err != nil {
			return TailscaleStatusResult{Started: true, DialerProxy: node.DialerProxy()}, err
		}
	} else if params.Rebind {
		node.NetworkChanged()
	}
	if params.Wait && node.Started() {
		waitCtx, cancel := context.WithTimeout(ctx, tailscaleSettleTimeout)
		_, _, _ = node.WaitSettled(waitCtx)
		cancel()
	}
	status, err := node.Status(ctx)
	if errors.Is(err, outbound.ErrTailscaleNotStarted) {
		return TailscaleStatusResult{DialerProxy: node.DialerProxy()}, nil
	}
	if err != nil {
		return TailscaleStatusResult{Started: true, DialerProxy: node.DialerProxy()}, err
	}
	result := convertTailscaleStatus(status)
	result.DialerProxy = node.DialerProxy()
	result.DERPRoutes = node.DERPRoutes()
	result.ExitNodeError = node.ExitNodeError()
	return result, nil
}

func convertTailscaleStatus(status *ipnstate.Status) TailscaleStatusResult {
	result := TailscaleStatusResult{
		Started:        true,
		BackendState:   status.BackendState,
		AuthURL:        status.AuthURL,
		Health:         status.Health,
		MagicDNSSuffix: status.MagicDNSSuffix,
	}
	if status.CurrentTailnet != nil && status.CurrentTailnet.MagicDNSSuffix != "" {
		result.MagicDNSSuffix = status.CurrentTailnet.MagicDNSSuffix
	}
	if status.Self != nil {
		self := convertTailscalePeer(status.Self)
		if len(self.IPs) == 0 {
			for _, ip := range status.TailscaleIPs {
				self.IPs = append(self.IPs, ip.String())
			}
		}
		result.Self = &self
	}
	for _, peer := range status.Peer {
		if peer != nil {
			result.Peers = append(result.Peers, convertTailscalePeer(peer))
		}
	}
	sort.SliceStable(result.Peers, func(i, j int) bool {
		a, b := result.Peers[i], result.Peers[j]
		if a.Online != b.Online {
			return a.Online
		}
		return a.HostName < b.HostName
	})
	return result
}

func convertTailscalePeer(peer *ipnstate.PeerStatus) TailscalePeer {
	item := TailscalePeer{
		ID:             string(peer.ID),
		HostName:       peer.HostName,
		DNSName:        peer.DNSName,
		OS:             peer.OS,
		Online:         peer.Online,
		ExitNode:       peer.ExitNode,
		ExitNodeOption: peer.ExitNodeOption,
		IPs:            []string{},
	}
	for _, ip := range peer.TailscaleIPs {
		item.IPs = append(item.IPs, ip.String())
	}
	if !peer.LastSeen.IsZero() {
		item.LastSeen = peer.LastSeen.UTC().Format(time.RFC3339)
	}
	return item
}

var (
	liveTailscaleMu sync.Mutex
	liveTailscale   = map[string]C.Proxy{}
)

func groupMembers(proxies map[string]C.Proxy) map[C.Proxy]bool {
	members := map[C.Proxy]bool{}
	for _, proxy := range proxies {
		if group, ok := proxy.Adapter().(outboundgroup.ProxyGroup); ok {
			for _, member := range group.Proxies() {
				members[member] = true
			}
		}
	}
	return members
}

// Every apply parses a fresh tailscale outbound, and mihomo never closes the
// one it replaces. Each would be its own tsnet node on the same state dir:
// a login started on one is lost when the next takes over, and the replaced
// ones keep running. Keep the running node when its options are unchanged,
// and close the ones that are really gone.
func reconcileTailscaleNodes(current map[string]C.Proxy) (map[string]C.Proxy, bool) {
	liveTailscaleMu.Lock()
	defer liveTailscaleMu.Unlock()
	var next map[string]C.Proxy
	var members map[C.Proxy]bool
	kept := map[string]C.Proxy{}
	for name, proxy := range current {
		node, ok := outbound.UnwrapTailscale(proxy.Adapter())
		if !ok {
			continue
		}
		kept[name] = proxy
		old, ok := liveTailscale[name]
		if !ok || old == proxy {
			continue
		}
		oldNode, ok := outbound.UnwrapTailscale(old.Adapter())
		if !ok || !oldNode.SameConfig(node) {
			continue
		}
		if members == nil {
			members = groupMembers(current)
		}
		if members[proxy] {
			continue
		}
		oldNode.Adopt()
		_ = proxy.Adapter().Close()
		if next == nil {
			next = maps.Clone(current)
		}
		next[name] = old
		kept[name] = old
	}
	for name, old := range liveTailscale {
		if kept[name] != old {
			_ = old.Adapter().Close()
		}
	}
	liveTailscale = kept
	if next == nil {
		return current, false
	}
	return next, true
}

// notifyTailscaleNetworkChange tells every running node the network changed,
// so it rebinds instead of waiting for tsnet's own slow poll.
func notifyTailscaleNetworkChange() {
	liveTailscaleMu.Lock()
	proxies := slices.Collect(maps.Values(liveTailscale))
	liveTailscaleMu.Unlock()
	for _, proxy := range proxies {
		if node, ok := outbound.UnwrapTailscale(proxy.Adapter()); ok {
			node.NetworkChanged()
		}
	}
}

func reconcileTailscale() {
	if next, changed := reconcileTailscaleNodes(tunnel.Proxies()); changed {
		tunnel.UpdateProxies(next, tunnel.Providers())
	}
}

// retireTailscaleNode closes the running node so the next apply starts a
// fresh one, which a reset needs after it wipes the state dir.
func retireTailscaleNode(name string) {
	liveTailscaleMu.Lock()
	defer liveTailscaleMu.Unlock()
	if proxy, ok := liveTailscale[name]; ok {
		_ = proxy.Adapter().Close()
		delete(liveTailscale, name)
	}
}
