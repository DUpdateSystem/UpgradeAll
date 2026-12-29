/// JSON-RPC client for getter's server expose / IP allowlist settings
/// (`rpc.server.*`) and TLS certificate policy / custom CA certificates
/// (`TLS_CERT_PRIORITY`, `TLS_EXTRA_CA_CERTS`).
library;

import 'getter_config_rpc.dart';
import 'getter_rpc.dart';

/// Which trust anchor source getter prefers for HTTPS connections.
enum TlsCertPriority {
  /// Operating system / platform trust store first (default).
  system('system'),

  /// Bundled Mozilla roots first.
  builtin('builtin');

  const TlsCertPriority(this.wireValue);

  final String wireValue;

  static TlsCertPriority parse(String? raw) {
    final normalized = raw?.trim().toLowerCase() ?? '';
    return switch (normalized) {
      'builtin' || 'builtin-first' || 'bundled' || 'webpki' =>
        TlsCertPriority.builtin,
      _ => TlsCertPriority.system,
    };
  }
}

/// Snapshot of getter's TLS trust policy and extra CA certificate paths.
class TlsPolicySettings {
  const TlsPolicySettings({
    this.priority = TlsCertPriority.system,
    this.extraCaCerts = const <String>[],
  });

  final TlsCertPriority priority;
  final List<String> extraCaCerts;
}

/// Snapshot of getter's local RPC server settings and runtime status.
class RpcServerConfigState {
  const RpcServerConfigState({
    this.available = false,
    this.expose = false,
    this.bind = '',
    this.effectiveBind = '127.0.0.1:7420',
    this.allowlistEnabled = false,
    this.allowIps = const <String>[],
    this.tokenSet = false,
    this.running = false,
    this.localAddr,
    this.acceptedConnections = 0,
    this.rejectedConnections = 0,
    this.unauthorizedRequests = 0,
  });

  static const RpcServerConfigState unavailable = RpcServerConfigState(
    available: false,
  );

  final bool available;
  final bool expose;
  final String bind;
  final String effectiveBind;
  final bool allowlistEnabled;
  final List<String> allowIps;
  final bool tokenSet;
  final bool running;
  final String? localAddr;
  final int acceptedConnections;
  final int rejectedConnections;
  final int unauthorizedRequests;

  factory RpcServerConfigState.fromStatusAndSettings(
    Map<String, Object?> status,
    Map<String, Object?> settings,
  ) {
    final rawIps = settings['allow_ips'];
    final ips = <String>[
      if (rawIps is List)
        for (final item in rawIps)
          if (item is String && item.trim().isNotEmpty) item.trim(),
    ];
    final bind = settings['bind'] is String ? settings['bind'] as String : '';
    final effectiveBind = settings['effective_bind'] is String
        ? settings['effective_bind'] as String
        : (settings['expose'] == true ? '0.0.0.0:7420' : '127.0.0.1:7420');
    return RpcServerConfigState(
      available: true,
      expose: settings['expose'] == true,
      bind: bind,
      effectiveBind: effectiveBind,
      allowlistEnabled: settings['allowlist_enabled'] == true,
      allowIps: ips,
      tokenSet: settings['token_set'] == true || status['token_required'] == true,
      running: status['running'] == true,
      localAddr: status['local_addr'] is String
          ? status['local_addr'] as String
          : null,
      acceptedConnections: (status['accepted_connections'] as num?)?.toInt() ?? 0,
      rejectedConnections: (status['rejected_connections'] as num?)?.toInt() ?? 0,
      unauthorizedRequests:
          (status['unauthorized_requests'] as num?)?.toInt() ?? 0,
    );
  }
}

/// Validates a single IPv4/IPv6 address or CIDR range (matching getter's
/// `IpRule::parse`).
bool isValidIpOrCidr(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return false;
  final slash = trimmed.indexOf('/');
  if (slash < 0) {
    return _isValidIp(trimmed);
  }
  if (trimmed.indexOf('/', slash + 1) >= 0) return false;
  final ipPart = trimmed.substring(0, slash);
  final prefixPart = trimmed.substring(slash + 1);
  if (prefixPart.isEmpty) return false;
  final prefix = int.tryParse(prefixPart);
  if (prefix == null || prefix < 0) return false;
  if (_isValidIpv4(ipPart)) return prefix <= 32;
  if (_isValidIpv6(ipPart)) return prefix <= 128;
  return false;
}

bool _isValidIpv4(String s) {
  try {
    Uri.parseIPv4Address(s);
    return true;
  } on FormatException {
    return false;
  }
}

bool _isValidIpv6(String s) {
  try {
    Uri.parseIPv6Address(s);
    return true;
  } on FormatException {
    return false;
  }
}

bool _isValidIp(String s) => _isValidIpv4(s) || _isValidIpv6(s);

/// Validates a bind address `host:port` (IPv4:port, [IPv6]:port, or empty for
/// default).
bool isValidBindAddress(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return true;
  String host;
  String portStr;
  if (trimmed.startsWith('[')) {
    final close = trimmed.indexOf(']');
    if (close < 0 || close + 2 >= trimmed.length || trimmed[close + 1] != ':') {
      return false;
    }
    host = trimmed.substring(1, close);
    portStr = trimmed.substring(close + 2);
    if (!_isValidIpv6(host)) return false;
  } else {
    final colon = trimmed.lastIndexOf(':');
    if (colon <= 0 || colon + 1 >= trimmed.length) return false;
    host = trimmed.substring(0, colon);
    portStr = trimmed.substring(colon + 1);
    if (!_isValidIpv4(host) && host != 'localhost') return false;
  }
  final port = int.tryParse(portStr);
  return port != null && port >= 0 && port <= 65535;
}

/// Parses getter's `TLS_EXTRA_CA_CERTS` value into individual certificate paths.
List<String> parseExtraCaCertPaths(String? raw) {
  if (raw == null || raw.trim().isEmpty) return const <String>[];
  final out = <String>[];
  for (final line in raw.split(RegExp(r'[\r\n]+'))) {
    for (final part in line.split(':')) {
      final trimmed = part.trim();
      if (trimmed.isNotEmpty && !out.contains(trimmed)) {
        out.add(trimmed);
      }
    }
  }
  return out;
}

class ServerTlsRpcClient {
  ServerTlsRpcClient(this.rpc) : _config = GetterConfigRpcClient(rpc);

  final GetterRpcClient rpc;
  final GetterConfigRpcClient _config;

  Future<TlsPolicySettings> loadTlsPolicy() async {
    final priorityRes = await rpc.jsonRpcMap('config.get', <String, Object?>{
      'name': 'TLS_CERT_PRIORITY',
    });
    final extraCaRes = await rpc.jsonRpcMap('config.get', <String, Object?>{
      'name': 'TLS_EXTRA_CA_CERTS',
    });
    final priorityRaw = _extractVariableValue(priorityRes, 'TLS_CERT_PRIORITY');
    final extraCaRaw = _extractVariableValue(extraCaRes, 'TLS_EXTRA_CA_CERTS');
    return TlsPolicySettings(
      priority: TlsCertPriority.parse(priorityRaw),
      extraCaCerts: parseExtraCaCertPaths(extraCaRaw),
    );
  }

  String? _extractVariableValue(Map<String, Object?> raw, String name) {
    final variable = raw['variable'];
    if (variable is Map) {
      final val = variable['value'];
      if (val is String) return val;
      if (val is List) {
        return val.whereType<String>().join(':');
      }
    }
    final values = raw['values'];
    if (values is Map) {
      final lower = name.toLowerCase();
      final entry = values[lower] ?? values[name];
      if (entry is String) return entry;
      if (entry is Map && entry['raw'] is String) {
        return entry['raw'] as String;
      }
    }
    return null;
  }

  Future<String> _makeConfBaseHash() async {
    final luaRead = await _config.fileRead('etc/portage/make.conf.lua');
    if (luaRead.exists) return luaRead.baseHash;
    final confRead = await _config.fileRead('etc/portage/make.conf');
    if (confRead.exists) return confRead.baseHash;
    return luaRead.baseHash;
  }

  Future<void> saveTlsPolicy({
    required TlsCertPriority priority,
    required List<String> extraCaCerts,
  }) async {
    final cleanedPaths = <String>[
      for (final p in extraCaCerts)
        if (p.trim().isNotEmpty) p.trim(),
    ];
    final hash1 = await _makeConfBaseHash();
    await _config.configSet(
      name: 'TLS_CERT_PRIORITY',
      value: priority.wireValue,
      baseHash: hash1,
    );
    final hash2 = await _makeConfBaseHash();
    await _config.configSet(
      name: 'TLS_EXTRA_CA_CERTS',
      value: cleanedPaths.isEmpty ? '' : cleanedPaths,
      baseHash: hash2,
    );
  }

  Future<RpcServerConfigState> loadServerConfig() async {
    try {
      final status = await rpc.jsonRpcMap('rpc.server.status');
      final rawSettings = status['settings'];
      final settings = rawSettings is Map
          ? rawSettings.cast<String, Object?>()
          : await rpc.jsonRpcMap('rpc.server.config.get');
      return RpcServerConfigState.fromStatusAndSettings(status, settings);
    } on GetterRpcException catch (error) {
      if (error.code == -32601) {
        return RpcServerConfigState.unavailable;
      }
      rethrow;
    }
  }

  Future<RpcServerConfigState> saveServerConfig({
    required bool expose,
    required String bind,
    required bool allowlistEnabled,
    required List<String> allowIps,
    String? token,
  }) async {
    final params = <String, Object?>{
      'expose': expose,
      'bind': bind.trim().isEmpty ? null : bind.trim(),
      'allowlist_enabled': allowlistEnabled,
      'allow_ips': <String>[
        for (final ip in allowIps)
          if (ip.trim().isNotEmpty) ip.trim(),
      ],
    };
    if (token != null) {
      params['token'] = token.isEmpty ? null : token;
    }
    await rpc.jsonRpcMap('rpc.server.config.set', params);
    return loadServerConfig();
  }

  Future<RpcServerConfigState> startServer() async {
    await rpc.jsonRpcMap('rpc.server.start');
    return loadServerConfig();
  }

  Future<RpcServerConfigState> stopServer() async {
    await rpc.jsonRpcMap('rpc.server.stop');
    return loadServerConfig();
  }
}
