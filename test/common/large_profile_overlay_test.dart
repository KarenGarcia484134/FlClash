import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

/// What profile outbounds return for a large profile: the base config and the
/// outline of the sections the Core keeps.
Map<String, dynamic> _base() => withProfileOutline(
  {
    'mixed-port': 7890,
    'dns': <String, dynamic>{
      'enable': true,
      'nameserver': ['223.5.5.5'],
    },
    'listeners': [
      {'name': 'own', 'type': 'socks', 'port': 17000, 'listen': '127.0.0.1'},
    ],
    'rule-providers': <String, dynamic>{},
  },
  {
    'proxies': [
      {'name': 'HK', 'type': 'socks5'},
      {'name': 'JP', 'type': 'socks5', 'dialer-proxy': 'SG'},
      {'name': 'SG', 'type': 'socks5'},
    ],
    'proxy-groups': [
      {
        'name': 'Auto',
        'type': 'select',
        'proxies': ['JP', 'SG'],
      },
    ],
    'sub-rules': ['sub'],
  },
);

MakeRealProfileState _state() => MakeRealProfileState(
  profilesPath: '/profiles',
  profileId: 1,
  rawConfig: _base(),
  realPatchConfig: const PatchClashConfig(),
  appendSystemDns: false,
  proxyGroups: const [],
  rules: const [],
  addedRules: const [],
  customRoutings: const [
    CustomRouting(
      id: 1,
      target: 'Auto',
      conditions: [
        CustomRoutingCondition(values: ['routed.example']),
      ],
    ),
  ],
  dialerProxies: const {'HK': 'Auto', 'JP': dialerProxyDirect},
  listeners: const ListenersProps(
    items: [
      InboundListenerProps(
        id: 'l1',
        name: 'via-auto',
        port: 17001,
        proxy: 'Auto',
      ),
      InboundListenerProps(id: 'l2', name: 'via-sub', port: 17002, rule: 'sub'),
    ],
  ),
  defaultUA: 'FlClash-Test',
  outlineOnly: true,
);

void main() {
  test('a large profile overlay keeps every fork injection', () async {
    final result = await makeRealProfileTask(_state());
    final overlay = loadYaml(result.yaml) as YamlMap;

    expect(overlay.containsKey('proxy-groups'), isFalse);
    expect(overlay.containsKey('sub-rules'), isFalse);
    final proxies = [
      for (final item in overlay['proxies'] as YamlList)
        Map<String, dynamic>.from(item as YamlMap),
    ];
    expect(proxies, [
      {'name': 'HK', 'dialer-proxy': 'Auto'},
      {'name': 'JP', 'dialer-proxy': null},
    ]);

    final rules = List<String>.from(overlay['rules'] as YamlList);
    expect(rules, contains('DOMAIN-SUFFIX,routed.example,Auto'));

    final listeners = (overlay['listeners'] as YamlList)
        .map((item) => Map<String, dynamic>.from(item as YamlMap))
        .toList();
    expect(listeners.map((item) => item['name']), [
      'own',
      'via-auto',
      'via-sub',
    ]);
    expect(listeners[1]['proxy'], 'Auto');
    expect(listeners[2]['rule'], 'sub');
  });

  test('without changes the overlay sends no outline proxies', () async {
    final result = await makeRealProfileTask(
      _state().copyWith(dialerProxies: const {}),
    );
    final overlay = loadYaml(result.yaml) as YamlMap;
    expect(overlay.containsKey('proxies'), isFalse);
  });

  test('profile outbounds from the Core carry the sub-rule names', () async {
    final config = await clashConfigTask({
      'proxies': [
        {'name': 'HK', 'type': 'socks5'},
      ],
      'proxy-groups': [
        {'name': 'Auto', 'type': 'select'},
      ],
      'sub-rules': {'sub': <String>[]},
    });
    expect(config.subRules, ['sub']);
    expect(config.proxyGroups.single.name, 'Auto');
  });
}
