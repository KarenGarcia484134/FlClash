import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/core/core.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'core.dart';
import 'route_state.dart';

part 'generated/udp_probe.g.dart';

enum UdpProbePhase { idle, probing, done }

@immutable
class UdpProbeEntry {
  const UdpProbeEntry({required this.phase, this.result});

  final UdpProbePhase phase;
  final UdpProbeResult? result;

  bool get isProbing => phase == UdpProbePhase.probing;

  @override
  bool operator ==(Object other) =>
      other is UdpProbeEntry && other.phase == phase && other.result == result;

  @override
  int get hashCode => Object.hash(phase, result);
}

@Riverpod(keepAlive: true)
class UdpProbe extends _$UdpProbe {
  int _generation = 0;
  RouteTracker? _tracker;

  void _ensureAttached() {
    if (_tracker != null) {
      return;
    }
    final tracker = ref.read(routeTrackerProvider.notifier);
    tracker.attach();
    _tracker = tracker;
  }

  void _detach() {
    final tracker = _tracker;
    if (tracker == null) {
      return;
    }
    _tracker = null;
    tracker.detach();
  }

  @override
  Map<String, UdpProbeEntry> build() {
    ref.onDispose(() {
      _tracker = null;
    });
    ref.listen(routeTrackerProvider, (previous, next) {
      if (previous != null &&
          previous.synced &&
          (!next.synced ||
              previous.coreEpoch != next.coreEpoch ||
              previous.hostEpoch != next.hostEpoch ||
              previous.routeVersion != next.routeVersion)) {
        _generation++;
        if (state.isNotEmpty) {
          state = const {};
        }
        _detach();
      }
    });
    return const {};
  }

  Future<void> check(String proxyName) async {
    if (state[proxyName]?.isProbing == true) {
      return;
    }
    _ensureAttached();
    final generation = _generation;
    state = {
      ...state,
      proxyName: UdpProbeEntry(
        phase: UdpProbePhase.probing,
        result: state[proxyName]?.result,
      ),
    };
    UdpProbeResult result;
    try {
      result = await ref
          .read(coreHandlerProvider)
          .api
          .probeUdp(
            UdpProbeParams(
              proxyName: proxyName,
              timeout: udpProbeTimeoutDuration.inMilliseconds,
            ),
          );
    } catch (_) {
      result = const UdpProbeResult(status: 'failed');
    }
    if (!ref.mounted || generation != _generation) {
      return;
    }
    state = {
      ...state,
      proxyName: UdpProbeEntry(phase: UdpProbePhase.done, result: result),
    };
  }
}
