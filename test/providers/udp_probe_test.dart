import 'dart:async';

import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/desktop/model.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/core/spill.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/core.dart';
import 'package:fl_clash/providers/route_state.dart';
import 'package:fl_clash/providers/udp_probe.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeUdpCoreHandler extends CoreHandlerInterface {
  _FakeUdpCoreHandler(this.onProbe);

  final Future<UdpProbeResult> Function(UdpProbeParams params) onProbe;
  int calls = 0;

  @override
  Future<CoreLifecycleResult> start() async => const CoreLifecycleResult(
    revision: 1,
    outcome: CoreLifecycleOutcome.applied,
  );

  @override
  Future<CoreLifecycleResult> restart() => start();

  @override
  Future<CoreLifecycleResult> stop() => start();

  @override
  Future<CoreLifecycleResult> close() => start();

  @override
  Future<Object?> invokeMethod({
    required CoreMethod method,
    Object? arguments,
    Duration? timeout,
    CoreResultModel? model,
  }) async {
    if (method == CoreMethod.probeUdp) {
      calls++;
      final params = UdpProbeParams.fromJson(
        Map<String, Object?>.from(arguments as Map),
      );
      final raw = (await onProbe(params)).toJson();
      return model == null ? raw : model(raw);
    }
    return null;
  }
}

class _StubRouteTracker extends RouteTracker {
  _StubRouteTracker({this.initialSynced = true});

  final bool initialSynced;
  int attaches = 0;
  int detaches = 0;

  @override
  RouteState build() => RouteState(
    coreEpoch: initialSynced ? 1 : 0,
    hostEpoch: initialSynced ? 1 : 0,
    routeVersion: initialSynced ? 1 : 0,
    synced: initialSynced,
  );

  @override
  void attach() {
    attaches++;
  }

  @override
  void detach() {
    detaches++;
  }

  void deliverInitialSync() {
    state = const RouteState(
      coreEpoch: 1,
      hostEpoch: 1,
      routeVersion: 1,
      synced: true,
    );
  }

  void bumpRouteVersion() {
    state = state.copyWith(routeVersion: state.routeVersion + 1);
  }
}

void main() {
  test(
    'UdpProbe runs once per node while in flight and stores result',
    () async {
      final completer = Completer<UdpProbeResult>();
      final handler = _FakeUdpCoreHandler((_) => completer.future);
      final tracker = _StubRouteTracker();
      final container = ProviderContainer(
        overrides: [
          coreHandlerProvider.overrideWithValue(CoreController.scoped(handler)),
          routeTrackerProvider.overrideWith(() => tracker),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(udpProbeProvider.notifier);
      final first = notifier.check('UK');
      final second = notifier.check('UK');
      expect(container.read(udpProbeProvider)['UK']?.isProbing, isTrue);
      expect(handler.calls, 1);
      expect(tracker.attaches, 1);

      const expected = UdpProbeResult(
        status: 'supported',
        natType: 'full-cone',
        delay: 35,
        externalAddr: '203.0.113.10:40001',
      );
      completer.complete(expected);
      await Future.wait([first, second]);

      final entry = container.read(udpProbeProvider)['UK'];
      expect(entry?.phase, UdpProbePhase.done);
      expect(entry?.result, expected);
    },
  );

  test(
    'UdpProbe clears cache and drops in-flight reply on routeVersion bump',
    () async {
      final completer = Completer<UdpProbeResult>();
      final handler = _FakeUdpCoreHandler((_) => completer.future);
      final tracker = _StubRouteTracker();
      final container = ProviderContainer(
        overrides: [
          coreHandlerProvider.overrideWithValue(CoreController.scoped(handler)),
          routeTrackerProvider.overrideWith(() => tracker),
        ],
      );
      addTearDown(container.dispose);

      final pending = container.read(udpProbeProvider.notifier).check('UK');
      expect(tracker.attaches, 1);

      tracker.bumpRouteVersion();
      expect(container.read(udpProbeProvider), isEmpty);
      expect(tracker.detaches, 1);

      completer.complete(const UdpProbeResult(status: 'supported', delay: 20));
      await pending;
      expect(container.read(udpProbeProvider), isEmpty);
    },
  );

  test('UdpProbe recovers to failed status when Core call throws', () async {
    final handler = _FakeUdpCoreHandler(
      (_) => Future.error(StateError('core unavailable')),
    );
    final tracker = _StubRouteTracker();
    final container = ProviderContainer(
      overrides: [
        coreHandlerProvider.overrideWithValue(CoreController.scoped(handler)),
        routeTrackerProvider.overrideWith(() => tracker),
      ],
    );
    addTearDown(container.dispose);

    await container.read(udpProbeProvider.notifier).check('UK');
    final entry = container.read(udpProbeProvider)['UK'];
    expect(entry?.phase, UdpProbePhase.done);
    expect(entry?.result?.status, 'failed');
  });

  test(
    'UdpProbe keeps first check result when initial route sync lands',
    () async {
      final completer = Completer<UdpProbeResult>();
      final handler = _FakeUdpCoreHandler((_) => completer.future);
      final tracker = _StubRouteTracker(initialSynced: false);
      final container = ProviderContainer(
        overrides: [
          coreHandlerProvider.overrideWithValue(CoreController.scoped(handler)),
          routeTrackerProvider.overrideWith(() => tracker),
        ],
      );
      addTearDown(container.dispose);

      final pending = container.read(udpProbeProvider.notifier).check('UK');
      tracker.deliverInitialSync();
      expect(container.read(udpProbeProvider)['UK']?.isProbing, isTrue);

      const expected = UdpProbeResult(status: 'supported', delay: 25);
      completer.complete(expected);
      await pending;
      expect(container.read(udpProbeProvider)['UK']?.result, expected);
    },
  );
}
