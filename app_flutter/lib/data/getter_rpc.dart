/// Generic JSON-RPC 2.0 client contract for getter operations.
///
/// Maps directly onto `getter::operations::handle_json_rpc_at` over the
/// Android MethodChannel (`NativeLib.jsonRpc`) or a remote HTTP/WS client.
library;

import '../getter_adapter.dart' show PeerInventoryApp;

/// Error returned when a getter JSON-RPC call fails at the RPC or transport
/// layer.
class GetterRpcException implements Exception {
  const GetterRpcException({
    required this.code,
    required this.message,
    this.data,
  });

  final int code;
  final String message;
  final Object? data;

  @override
  String toString() => data == null
      ? 'GetterRpcException($code): $message'
      : 'GetterRpcException($code): $message ($data)';
}

/// Minimal interface implemented by getter adapters that speak JSON-RPC 2.0.
abstract interface class GetterRpcClient {
  /// Sends a JSON-RPC 2.0 request for [method] with [params] and returns the
  /// decoded `result` value, or throws [GetterRpcException].
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]);
}

/// Only native adapters for this device (embedded or local IPC) expose its settings.
abstract interface class LocalGetterRpcClient implements GetterRpcClient {}

/// Current unclaimed incoming review on this local profile. An empty map clears it.
abstract interface class IncomingPairingClient implements LocalGetterRpcClient {
  Stream<Map<String, Object?>> incomingPairings();
}

final _fingerprint = RegExp(r'^[0-9a-f]{64}$');
final _uuid = RegExp(r'^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$');

class PeerInventory {
  PeerInventory.fromJson(String expectedPeer, Map<String, Object?> data)
    : peerId = data['peer_id'] as String,
      peerFingerprint = data['peer_fingerprint'] as String {
    if (peerId != expectedPeer ||
        !_uuid.hasMatch(peerId) ||
        !_fingerprint.hasMatch(peerFingerprint) ||
        !data.containsKey('cached_inventory')) {
      throw const FormatException('Invalid inventory response');
    }
    final saved = data['cached_inventory'] as Map<String, Object?>?;
    if (saved == null) {
      copy = null;
      return;
    }
    final seconds = saved['captured_at_unix'] as int;
    final revision = saved['revision'] as int;
    final apps = saved['apps'] as List;
    if (!_uuid.hasMatch(saved['generation'] as String) ||
        revision <= 0 ||
        seconds < 0 ||
        apps.length > 128) {
      throw const FormatException('Invalid cached inventory');
    }
    final entries = [
      for (final app in apps)
        PeerInventoryApp.fromJson(app as Map<String, Object?>),
    ];
    if (entries.map((app) => app.id).toSet().length != entries.length) {
      throw const FormatException('Duplicate inventory package');
    }
    copy = (capturedAtUnix: seconds, revision: revision, apps: entries);
  }

  final String peerId;
  final String peerFingerprint;
  late final ({int capturedAtUnix, int revision, List<PeerInventoryApp> apps})?
  copy;
}

class PeerUnpairPreview {
  PeerUnpairPreview.fromJson(String expectedPeer, Map<String, Object?> data)
    : peerId = data['peer_id'] as String,
      peerFingerprint = data['peer_fingerprint'] as String,
      baseHash = data['base_hash'] as String,
      addresses = List<String>.unmodifiable(data['addresses'] as List) {
    if (peerId != expectedPeer ||
        !_uuid.hasMatch(peerId) ||
        !_fingerprint.hasMatch(peerFingerprint) ||
        !_fingerprint.hasMatch(baseHash) ||
        addresses.any((address) => address.trim().isEmpty)) {
      throw const FormatException('Invalid unpair preview');
    }
  }

  final String peerId;
  final String peerFingerprint;
  final String baseHash;
  final List<String> addresses;
}

class PeerSubscription {
  PeerSubscription.fromJson(String expectedPeer, Map<String, Object?> data)
    : peerId = data['peer_id'] as String,
      peerFingerprint = data['peer_fingerprint'] as String,
      baseHash = data['base_hash'] as String,
      inventory = data['inventory'] as bool {
    if (peerId != expectedPeer ||
        !_uuid.hasMatch(peerId) ||
        !_fingerprint.hasMatch(peerFingerprint) ||
        baseHash.isEmpty) {
      throw const FormatException('Invalid inventory subscription');
    }
  }

  final String peerId;
  final String peerFingerprint;
  final String baseHash;
  final bool inventory;
}

/// The local grant for an existing pairing, not a live connection or a preset.
class PeerGrant {
  PeerGrant.fromJson(String expectedPeer, Map<String, Object?> data)
    : peerId = data['peer_id'] as String,
      peerFingerprint = data['peer_fingerprint'] as String,
      baseHash = data['base_hash'] as String,
      available = List<String>.from(data['available'] as List),
      permissions = List<String>.from(data['permissions'] as List) {
    if (peerId.isEmpty ||
        peerId != expectedPeer ||
        !_fingerprint.hasMatch(peerFingerprint) ||
        baseHash.isEmpty ||
        available.isEmpty ||
        available.toSet().length != available.length ||
        permissions.toSet().length != permissions.length ||
        !permissions.every(available.contains)) {
      throw const FormatException('Invalid device permissions');
    }
  }

  final String peerId;
  final String peerFingerprint;
  final String baseHash;
  final List<String> available;
  final List<String> permissions;
}

/// Identity and initial choices from this device's live Getter session.
class PairingPrompt {
  PairingPrompt.fromJson(Map<String, Object?> data)
    : recheck = data['recheck'] as bool? ?? false,
      id = data['pairing_id'] as String,
      address = data['address'] as String,
      peerId = data['peer_id'] as String,
      localFingerprint = data['local_fingerprint'] as String,
      peerFingerprint = data['peer_fingerprint'] as String,
      available = List<String>.from(data['available'] as List),
      permissions = List<String>.from(data['permissions'] as List) {
    if (id.isEmpty ||
        address.isEmpty ||
        peerId.isEmpty ||
        !_fingerprint.hasMatch(localFingerprint) ||
        !_fingerprint.hasMatch(peerFingerprint)) {
      throw const FormatException('Incomplete pairing identity');
    }
  }

  final bool recheck;
  final String id;
  final String address;
  final String peerId;
  final String localFingerprint;
  final String peerFingerprint;
  final List<String> available;
  final List<String> permissions;
}

extension LocalSettingsRpc on LocalGetterRpcClient {
  Future<Map<String, Object?>> localSettings(
    String action, [
    Map<String, Object?> params = const {},
  ]) => jsonRpcMap('local.settings', {'action': action, ...params});
}

extension GetterRpcClientX on GetterRpcClient {
  /// Convenience wrapper for RPC methods that return a JSON object.
  Future<Map<String, Object?>> jsonRpcMap(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    final result = await jsonRpc(method, params);
    if (result is Map<String, Object?>) return result;
    if (result is Map) return result.cast<String, Object?>();
    throw GetterRpcException(
      code: -32603,
      message: 'Getter JSON-RPC $method returned a non-object result',
      data: result,
    );
  }
}
