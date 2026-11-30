//go:build with_gvisor && !no_tailscale

package core

import (
	"context"
	"errors"
	"net/netip"
	"strings"
	"testing"
	"time"

	"github.com/metacubex/mihomo/adapter"
	"github.com/metacubex/mihomo/adapter/outbound"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/tailscale/ipn/ipnstate"
	"github.com/metacubex/tailscale/tailcfg"
	"github.com/metacubex/tailscale/types/key"
)

func TestConvertTailscaleStatus(t *testing.T) {
	status := &ipnstate.Status{
		BackendState:   "Running",
		MagicDNSSuffix: "tail.ts.net",
		TailscaleIPs:   []netip.Addr{netip.MustParseAddr("100.64.0.1")},
		Self:           &ipnstate.PeerStatus{HostName: "me", Online: true},
		Peer: map[key.NodePublic]*ipnstate.PeerStatus{
			key.NewNode().Public(): {HostName: "zeta", Online: true, ExitNodeOption: true,
				TailscaleIPs: []netip.Addr{netip.MustParseAddr("100.64.0.9"), netip.MustParseAddr("fd7a:115c:a1e0::9")}},
			key.NewNode().Public(): {HostName: "alpha", OS: "linux"},
		},
	}
	result := convertTailscaleStatus(status)
	if !result.Started || result.BackendState != "Running" || result.MagicDNSSuffix != "tail.ts.net" {
		t.Fatalf("unexpected header: %+v", result)
	}
	if result.Self == nil || len(result.Self.IPs) != 1 || result.Self.IPs[0] != "100.64.0.1" {
		t.Fatalf("self IPs should fall back to the node IPs: %+v", result.Self)
	}
	if len(result.Peers) != 2 || result.Peers[0].HostName != "zeta" || result.Peers[1].HostName != "alpha" {
		t.Fatalf("online peers should sort first: %+v", result.Peers)
	}
	if !result.Peers[0].ExitNodeOption || len(result.Peers[0].IPs) != 2 {
		t.Fatalf("peer fields lost: %+v", result.Peers[0])
	}
}

func TestTailscaleStatusMissingNode(t *testing.T) {
	result := handleTailscaleStatus(TailscaleStatusParams{Name: "absent"})
	if result.Error == "" || result.Started || result.Peers == nil {
		t.Fatalf("missing node should report an error: %+v", result)
	}
}

func parseTestTailscale(t *testing.T, authKey string) C.Proxy {
	t.Helper()
	proxy, err := adapter.ParseProxy(map[string]any{
		"name":      "Tailscale",
		"type":      "tailscale",
		"state-dir": "tailscale/reconcile",
		"auth-key":  authKey,
	})
	if err != nil {
		t.Fatalf("parse tailscale: %v", err)
	}
	return proxy
}

func TestReconcileKeepsTheRunningNode(t *testing.T) {
	C.SetHomeDir(t.TempDir())
	liveTailscale = map[string]C.Proxy{}
	t.Cleanup(func() { liveTailscale = map[string]C.Proxy{} })

	first := parseTestTailscale(t, "k")
	if _, changed := reconcileTailscaleNodes(map[string]C.Proxy{"Tailscale": first}); changed {
		t.Fatal("the first apply has nothing to keep")
	}
	second := parseTestTailscale(t, "k")
	next, changed := reconcileTailscaleNodes(map[string]C.Proxy{"Tailscale": second})
	if !changed || next["Tailscale"] != first {
		t.Fatal("an unchanged node must survive the reload")
	}
	dropped, _ := outbound.UnwrapTailscale(second.Adapter())
	if err := dropped.Start(context.Background()); err == nil || !strings.Contains(err.Error(), "closed") {
		t.Fatalf("the duplicate built by the reload must be closed, got %v", err)
	}
	node, _ := outbound.UnwrapTailscale(first.Adapter())

	third := parseTestTailscale(t, "changed")
	next, changed = reconcileTailscaleNodes(map[string]C.Proxy{"Tailscale": third})
	if changed || next["Tailscale"] != third {
		t.Fatal("changed options must take the new node")
	}
	if err := node.Start(context.Background()); err == nil || !strings.Contains(err.Error(), "closed") {
		t.Fatalf("the replaced node must be closed, got %v", err)
	}

	retireTailscaleNode("Tailscale")
	if len(liveTailscale) != 0 {
		t.Fatal("a reset must forget the node")
	}
	fourth := parseTestTailscale(t, "changed")
	t.Cleanup(func() { _ = fourth.Adapter().Close() })
	if next, _ := reconcileTailscaleNodes(map[string]C.Proxy{"Tailscale": fourth}); next["Tailscale"] != fourth {
		t.Fatal("after a reset the next apply must use its fresh node")
	}
}

func TestFindTailscaleNodeUnwraps(t *testing.T) {
	C.SetHomeDir(t.TempDir())
	proxy := parseTestTailscale(t, "")
	t.Cleanup(func() { _ = proxy.Adapter().Close() })
	if _, ok := findTailscaleNode(map[string]C.Proxy{"Tailscale": proxy}, "Tailscale"); !ok {
		t.Fatal("the parsed node must be found through its wrapper")
	}
}

func TestConvertTailscalePing(t *testing.T) {
	direct := convertTailscalePing("100.64.0.2", &ipnstate.PingResult{LatencySeconds: 0.0123, Endpoint: "1.2.3.4:41641"})
	if direct.LatencyMs != 12 || direct.Endpoint != "1.2.3.4:41641" || direct.Error != "" {
		t.Fatalf("direct: %+v", direct)
	}
	relayed := convertTailscalePing("100.64.0.3", &ipnstate.PingResult{LatencySeconds: 0.2, DERPRegionID: 11, DERPRegionCode: "tok"})
	if relayed.LatencyMs != 200 || relayed.Endpoint != "" || relayed.DERPCode != "tok" || relayed.DERPID != 11 {
		t.Fatalf("relayed: %+v", relayed)
	}
	tiny := convertTailscalePing("100.64.0.4", &ipnstate.PingResult{LatencySeconds: 0.0001, Endpoint: "x"})
	if tiny.LatencyMs != 1 {
		t.Fatalf("a reply must never read as 0 ms: %+v", tiny)
	}
	failed := convertTailscalePing("100.64.0.5", &ipnstate.PingResult{Err: "timeout"})
	if failed.LatencyMs != -1 || failed.Error != "timeout" {
		t.Fatalf("failed: %+v", failed)
	}
}

func TestPingTailscalePeer(t *testing.T) {
	delay := tailscalePingRetryDelay
	tailscalePingRetryDelay = 0
	t.Cleanup(func() { tailscalePingRetryDelay = delay })

	const target = "fd7a:115c:a1e0::9"
	const endpoint = "[2001:db8::1]:41641"
	ip := netip.MustParseAddr(target)
	type probe struct {
		kind  tailcfg.PingType
		reply *ipnstate.PingResult
		err   error
	}
	derp := probe{kind: tailcfg.PingDisco, reply: &ipnstate.PingResult{LatencySeconds: 0.2, DERPRegionID: 11}}
	lastDERP := probe{kind: tailcfg.PingDisco, reply: &ipnstate.PingResult{LatencySeconds: 0.15, DERPRegionID: 11}}
	direct := probe{kind: tailcfg.PingDisco, reply: &ipnstate.PingResult{LatencySeconds: 0.01, Endpoint: endpoint}}
	tsmp := probe{kind: tailcfg.PingTSMP, reply: &ipnstate.PingResult{LatencySeconds: 0.02}}
	for _, tt := range []struct {
		name   string
		probes []probe
		want   TailscalePingResult
	}{
		{
			name:   "upgrades to direct IPv6",
			probes: []probe{derp, derp, direct},
			want:   TailscalePingResult{Target: target, LatencyMs: 10, Endpoint: endpoint},
		},
		{
			name:   "returns the last DERP reply",
			probes: []probe{derp, derp, derp, derp, derp, lastDERP},
			want:   TailscalePingResult{Target: target, LatencyMs: 150, DERPID: 11},
		},
		{
			name:   "falls back to TSMP after the first failure",
			probes: []probe{{kind: tailcfg.PingDisco, reply: &ipnstate.PingResult{Err: "disco failed"}}, tsmp},
			want:   TailscalePingResult{Target: target, LatencyMs: 20},
		},
		{
			name:   "keeps the good DERP reply after a failure",
			probes: []probe{derp, {kind: tailcfg.PingDisco, err: errors.New("disco failed")}},
			want:   TailscalePingResult{Target: target, LatencyMs: 200, DERPID: 11},
		},
	} {
		t.Run(tt.name, func(t *testing.T) {
			calls := 0
			got := pingTailscalePeer(t.Context(), target, ip, func(_ context.Context, _ netip.Addr, kind tailcfg.PingType) (*ipnstate.PingResult, error) {
				if calls >= len(tt.probes) || kind != tt.probes[calls].kind {
					t.Fatalf("unexpected probe %d: %v", calls+1, kind)
				}
				probe := tt.probes[calls]
				calls++
				return probe.reply, probe.err
			})
			if calls != len(tt.probes) || got != tt.want {
				t.Fatalf("got %+v after %d probes, want %+v after %d", got, calls, tt.want, len(tt.probes))
			}
		})
	}

	t.Run("falls back to TSMP after a Disco timeout", func(t *testing.T) {
		timeout := tailscalePingDiscoTimeout
		tailscalePingDiscoTimeout = 20 * time.Millisecond
		t.Cleanup(func() { tailscalePingDiscoTimeout = timeout })

		ctx, cancel := context.WithTimeout(t.Context(), time.Second)
		defer cancel()
		calls := 0
		got := pingTailscalePeer(ctx, target, ip, func(probeCtx context.Context, _ netip.Addr, kind tailcfg.PingType) (*ipnstate.PingResult, error) {
			calls++
			switch {
			case calls == 1 && kind == tailcfg.PingDisco:
				<-probeCtx.Done()
				return nil, probeCtx.Err()
			case calls == 2 && kind == tailcfg.PingTSMP && probeCtx.Err() == nil:
				return tsmp.reply, nil
			default:
				t.Fatalf("unexpected probe %d: %v (%v)", calls, kind, probeCtx.Err())
				return nil, nil
			}
		})
		want := TailscalePingResult{Target: target, LatencyMs: 20}
		if got != want {
			t.Fatalf("got %+v, want %+v", got, want)
		}
	})

	t.Run("skips TSMP when the parent is canceled during Disco", func(t *testing.T) {
		ctx, cancel := context.WithCancel(t.Context())
		defer cancel()
		got := pingTailscalePeer(ctx, target, ip, func(probeCtx context.Context, _ netip.Addr, kind tailcfg.PingType) (*ipnstate.PingResult, error) {
			if kind != tailcfg.PingDisco {
				t.Fatalf("unexpected probe: %v", kind)
			}
			cancel()
			<-probeCtx.Done()
			return nil, probeCtx.Err()
		})
		want := TailscalePingResult{Target: target, LatencyMs: -1, Error: context.Canceled.Error()}
		if got != want {
			t.Fatalf("got %+v, want %+v", got, want)
		}
	})
}

func TestTailscalePingKeepsTargetOrder(t *testing.T) {
	results := handleTailscalePing(TailscalePingParams{
		Name:    "missing",
		Targets: []string{"100.64.0.1", "not-an-ip", "100.64.0.2"},
	})
	if len(results) != 3 {
		t.Fatalf("got %d results", len(results))
	}
	for i, target := range []string{"100.64.0.1", "not-an-ip", "100.64.0.2"} {
		if results[i].Target != target || results[i].LatencyMs != -1 || results[i].Error == "" {
			t.Fatalf("result %d: %+v", i, results[i])
		}
	}
	if !strings.Contains(results[0].Error, "not found") {
		t.Fatalf("a missing node must say so: %+v", results[0])
	}
}

func TestNetworkChangeKeepsTheNode(t *testing.T) {
	C.SetHomeDir(t.TempDir())
	liveTailscale = map[string]C.Proxy{}
	t.Cleanup(func() { liveTailscale = map[string]C.Proxy{} })

	node := parseTestTailscale(t, "k")
	t.Cleanup(func() { _ = node.Adapter().Close() })
	reconcileTailscaleNodes(map[string]C.Proxy{"Tailscale": node})

	handleResetNetwork()

	if liveTailscale["Tailscale"] != node {
		t.Fatal("a network change must keep the running node, not build a new one")
	}
	again := parseTestTailscale(t, "k")
	if next, changed := reconcileTailscaleNodes(map[string]C.Proxy{"Tailscale": again}); !changed || next["Tailscale"] != node {
		t.Fatal("the node must still be the one later applies keep")
	}
}
