import 'dart:convert';

import 'package:fl_clash/database/migration.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

class _WindowsMigrationStore implements MigrationStore {
  _WindowsMigrationStore({
    required this.configMap,
    required this.upgradeVersion,
  });

  final Map<String, Object?> configMap;
  int upgradeVersion;

  @override
  Future<bool> get isAvailable async => true;

  @override
  Future<Map<String, Object?>?> getConfigMap() async => configMap;

  @override
  Future<int> getVersion() async => Migration.currentVersion;

  @override
  Future<Map<String, Object?>?> getClashConfigMap() async => null;

  @override
  Future<void> restore(MigrationData data) async {}

  @override
  Future<bool> saveConfig(Config config) async => true;

  @override
  Future<void> clearClashConfig() async {}

  @override
  Future<void> setVersion(int version) async {}

  @override
  Future<int> getUpgradeVersion() async => upgradeVersion;

  @override
  Future<void> setUpgradeVersion(int version) async {
    upgradeVersion = version;
  }

  @override
  Future<void> backfillTailscaleDialer(
    int profileId,
    String dialerProxy,
  ) async {}
}

Map<String, Object?> _baseConfig() =>
    jsonDecode(jsonEncode(const Config(themeProps: defaultThemeProps)))
        as Map<String, Object?>;

void main() {
  test('keeps a Windows fork install strict choice from v8 and migrates '
      'an upstream v9 install', () async {
    final forkConfig = _baseConfig()
      ..['patchClashConfig'] = {'find-process-mode': 'strict'};
    final forkStore = _WindowsMigrationStore(
      configMap: forkConfig,
      upgradeVersion: 8,
    );
    final forkMigrated = await Migration(store: forkStore, windows: true).run();
    expect(
      forkMigrated.patchClashConfig.findProcessMode,
      FindProcessMode.strict,
    );
    expect(forkStore.upgradeVersion, Migration.upgradeVersion);

    final upstreamConfig = _baseConfig()
      ..remove('listenersProps')
      ..remove('dialerProxies')
      ..['patchClashConfig'] = {'find-process-mode': 'strict'};
    (upstreamConfig['appSettingProps']! as Map<String, Object?>).remove(
      'seededDashboardWidgets',
    );
    final upstreamStore = _WindowsMigrationStore(
      configMap: upstreamConfig,
      upgradeVersion: 9,
    );
    final upstreamMigrated = await Migration(
      store: upstreamStore,
      windows: true,
    ).run();
    expect(
      upstreamMigrated.patchClashConfig.findProcessMode,
      FindProcessMode.always,
    );
    expect(upstreamStore.upgradeVersion, Migration.upgradeVersion);
  });
}
