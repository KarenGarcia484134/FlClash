import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/features.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/dkly_ip.dart';
import 'package:fl_clash/providers/ip_quality.dart';
import 'package:fl_clash/providers/outbound_ip.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/providers/routed_probe.dart';
import 'package:fl_clash/providers/udp_probe.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/views/proxies/node_info.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

const _uuid = '11111111-2222-3333-4444-555555555555';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer(
      overrides: [profilesProvider.overrideWith(TestProfiles.new)],
    );
    globalState.container = container;
    container.listen(groupsProvider, (_, _) {});
    container.read(groupsProvider.notifier).value = [
      const Group(
        type: GroupType.Selector,
        name: 'Auto',
        hidden: false,
        now: 'HK',
        all: [
          Proxy(name: 'HK', type: 'Vless'),
          Proxy(name: 'JP', type: 'Ss'),
        ],
      ),
    ];
  });

  tearDown(() => container.dispose());

  Future<void> pump(
    WidgetTester tester,
    Proxy proxy, [
    Map<String, dynamic>? config,
  ]) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          child: SizedBox.expand(
            child: NodeInfoView(proxy: proxy, loadConfig: () async => config),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a node shows its fields with secrets masked until revealed', (
    tester,
  ) async {
    await pump(tester, const Proxy(name: 'HK', type: 'Vless'), {
      'proxies': [
        {
          'name': 'HK',
          'type': 'vless',
          'server': 'hk.example.com',
          'port': 443,
          'uuid': _uuid,
          'network': 'ws',
        },
      ],
    });

    expect(find.text('hk.example.com'), findsOneWidget);
    expect(find.text('443'), findsOneWidget);
    expect(find.text('Auto'), findsOneWidget);
    expect(find.text(_uuid), findsNothing);
    expect(find.byKey(const ValueKey('node-copy-yaml')), findsOneWidget);
    expect(find.byKey(const ValueKey('node-copy-json')), findsOneWidget);

    await tester.tap(find.byTooltip('Show'));
    await tester.pump();
    expect(find.text(_uuid), findsOneWidget);
    await tester.tap(find.byTooltip('Hide'));
    await tester.pump();
    expect(find.text(_uuid), findsNothing);
  });

  testWidgets('a node missing from the profile says so', (tester) async {
    await pump(tester, const Proxy(name: 'JP', type: 'Ss'), {'proxies': []});
    expect(find.byKey(const ValueKey('node-config-missing')), findsOneWidget);
    expect(find.text('JP'), findsOneWidget);
  });

  testWidgets('a group lists its members and selection', (tester) async {
    await pump(tester, const Proxy(name: 'Auto', type: 'Selector'));
    expect(find.text('Selector'), findsOneWidget);
    expect(find.text('Members (2)'), findsOneWidget);
    expect(find.byKey(const ValueKey('node-member-HK')), findsOneWidget);
    expect(find.text('✓ Vless'), findsOneWidget);
    expect(find.byKey(const ValueKey('node-config-missing')), findsNothing);
  });

  testWidgets('a running node shows its outbound IP and dkly security badge', (
    tester,
  ) async {
    const ip = '203.0.113.42';
    final runningContainer = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(TestProfiles.new),
        appSettingProvider.overrideWithBuild(
          (_, _) =>
              const AppSettingProps(dklyIpEnable: true, dklyIpToken: 'tok'),
        ),
        runTimeProvider.overrideWithBuild((_, _) => 1),
        outboundIpProbeProvider.overrideWithBuild(
          (_, _) => const RoutedProbeState({
            'HK': ProbeEntry(
              phase: ProbePhase.fresh,
              value: IpInfo(ip: ip, countryCode: 'HK'),
            ),
          }),
        ),
        ipQualityProvider.overrideWith(
          (_, _) async => const IpQuality(
            ip: ip,
            type: IpType.residential,
            reports: [IpSourceReport(source: IpQualitySource.ipLocate)],
          ),
        ),
        dklyIpInfoProvider.overrideWith(
          (_, _) async => const DklyIpInfo(
            ip: ip,
            countryCode: 'HK',
            countryEmoji: '🇭🇰',
            city: 'Hong Kong',
            hasSecurityData: true,
            isVpn: true,
          ),
        ),
      ],
    );
    addTearDown(runningContainer.dispose);
    runningContainer.listen(groupsProvider, (_, _) {});
    runningContainer.read(groupsProvider.notifier).value = const [];
    globalState.container = runningContainer;

    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: runningContainer,
        child: TestApp(
          locale: const Locale('en'),
          child: SizedBox.expand(
            child: NodeInfoView(
              proxy: const Proxy(name: 'HK', type: 'Vless'),
              loadConfig: () async => {'proxies': <Object>[]},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(ip), findsOneWidget);
    expect(find.byType(DklyBadge), findsOneWidget);
    expect(find.text('VPN'), findsOneWidget);
  });

  testWidgets('hides outbound IP row in node info when dkly is disabled', (
    tester,
  ) async {
    var qualityCalls = 0;
    final disabledContainer = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(TestProfiles.new),
        runTimeProvider.overrideWithBuild((_, _) => 1),
        outboundIpProbeProvider.overrideWithBuild(
          (_, _) => const RoutedProbeState({
            'HK': ProbeEntry(
              phase: ProbePhase.fresh,
              value: IpInfo(ip: '203.0.113.42', countryCode: 'HK'),
            ),
          }),
        ),
        ipQualityProvider.overrideWith((_, _) async {
          qualityCalls++;
          return const IpQuality(
            ip: '203.0.113.42',
            type: IpType.residential,
            reports: [IpSourceReport(source: IpQualitySource.ipLocate)],
          );
        }),
      ],
    );
    addTearDown(disabledContainer.dispose);
    disabledContainer.listen(groupsProvider, (_, _) {});
    disabledContainer.read(groupsProvider.notifier).value = const [];
    globalState.container = disabledContainer;

    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: disabledContainer,
        child: TestApp(
          locale: const Locale('en'),
          child: SizedBox.expand(
            child: NodeInfoView(
              proxy: const Proxy(name: 'HK', type: 'Vless'),
              loadConfig: () async => {'proxies': <Object>[]},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('203.0.113.42'), findsNothing);
    expect(qualityCalls, 0);
  });

  testWidgets('a node with udp disabled shows Disabled without running', (
    tester,
  ) async {
    await pump(tester, const Proxy(name: 'HK', type: 'Http', udp: false), {
      'proxies': <Object>[],
    });
    expect(find.byKey(const ValueKey('node-udp-row')), findsOneWidget);
    expect(find.text('UDP'), findsOneWidget);
    expect(find.text('Disabled'), findsOneWidget);
  });

  testWidgets('a group hides the UDP probe row', (tester) async {
    await pump(tester, const Proxy(name: 'Auto', type: 'Selector'));
    expect(find.byKey(const ValueKey('node-udp-row')), findsNothing);
  });

  testWidgets('a running node displays UDP probe check and NAT result', (
    tester,
  ) async {
    final udpContainer = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(TestProfiles.new),
        runTimeProvider.overrideWithBuild((_, _) => 1),
        udpProbeProvider.overrideWithBuild(
          (_, _) => const {
            'HK': UdpProbeEntry(
              phase: UdpProbePhase.done,
              result: UdpProbeResult(
                status: 'supported',
                natType: 'full-cone',
                delay: 48,
                externalAddr: '203.0.113.10:40001',
              ),
            ),
          },
        ),
      ],
    );
    addTearDown(udpContainer.dispose);
    udpContainer.listen(groupsProvider, (_, _) {});
    udpContainer.read(groupsProvider.notifier).value = const [];
    globalState.container = udpContainer;

    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: udpContainer,
        child: TestApp(
          locale: const Locale('en'),
          child: SizedBox.expand(
            child: NodeInfoView(
              proxy: const Proxy(name: 'HK', type: 'Vless'),
              loadConfig: () async => {'proxies': <Object>[]},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('node-udp-row')), findsOneWidget);
    expect(find.text('Full Cone'), findsOneWidget);
    expect(find.text('48 ms'), findsOneWidget);
    expect(find.text('203.0.113.10:40001'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('node-udp-scenario-quic-supported')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('node-udp-scenario-voip-supported')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('node-udp-scenario-gaming-supported')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('node-udp-scenario-p2p-supported')),
      findsOneWidget,
    );
  });

  testWidgets('port-restricted node marks P2P limited on narrow mobile width', (
    tester,
  ) async {
    final prContainer = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(TestProfiles.new),
        runTimeProvider.overrideWithBuild((_, _) => 1),
        udpProbeProvider.overrideWithBuild(
          (_, _) => const {
            'UK': UdpProbeEntry(
              phase: UdpProbePhase.done,
              result: UdpProbeResult(
                status: 'supported',
                natType: 'port-restricted-cone',
                delay: 226,
                externalAddr: '18.175.54.146:52527',
              ),
            ),
          },
        ),
      ],
    );
    addTearDown(prContainer.dispose);
    prContainer.listen(groupsProvider, (_, _) {});
    prContainer.read(groupsProvider.notifier).value = const [];
    globalState.container = prContainer;

    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: prContainer,
        child: TestApp(
          locale: const Locale('zh'),
          child: SizedBox.expand(
            child: NodeInfoView(
              proxy: const Proxy(name: 'UK', type: 'Vless'),
              loadConfig: () async => {'proxies': <Object>[]},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Port Restricted'), findsOneWidget);
    expect(find.text('226 ms'), findsOneWidget);
    expect(find.text('18.175.54.146:52527'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('node-udp-scenario-quic-supported')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('node-udp-scenario-voip-supported')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('node-udp-scenario-gaming-supported')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('node-udp-scenario-p2p-limited')),
      findsOneWidget,
    );
  });

  testWidgets('tapping Check triggers a UDP probe and shows symmetric result', (
    tester,
  ) async {
    final checked = <String>[];
    final tapContainer = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(TestProfiles.new),
        runTimeProvider.overrideWithBuild((_, _) => 1),
        udpProbeProvider.overrideWith(() => _StubUdpProbe(checked)),
      ],
    );
    addTearDown(tapContainer.dispose);
    tapContainer.listen(groupsProvider, (_, _) {});
    tapContainer.read(groupsProvider.notifier).value = const [];
    globalState.container = tapContainer;

    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: tapContainer,
        child: TestApp(
          locale: const Locale('en'),
          child: SizedBox.expand(
            child: NodeInfoView(
              proxy: const Proxy(name: 'UK', type: 'Vless'),
              loadConfig: () async => {'proxies': <Object>[]},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Check'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('node-udp-row')));
    await tester.pumpAndSettle();

    expect(checked, ['UK']);
    expect(find.text('Symmetric'), findsOneWidget);
    expect(find.text('62 ms'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('node-udp-scenario-quic-supported')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('node-udp-scenario-voip-limited')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('node-udp-scenario-gaming-limited')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('node-udp-scenario-p2p-unsupported')),
      findsOneWidget,
    );
  });
}

class _StubUdpProbe extends UdpProbe {
  _StubUdpProbe(this.checked);

  final List<String> checked;

  @override
  Map<String, UdpProbeEntry> build() => const {};

  @override
  Future<void> check(String proxyName) async {
    checked.add(proxyName);
    state = {
      ...state,
      proxyName: const UdpProbeEntry(
        phase: UdpProbePhase.done,
        result: UdpProbeResult(
          status: 'supported',
          natType: 'symmetric',
          delay: 62,
        ),
      ),
    };
  }
}
