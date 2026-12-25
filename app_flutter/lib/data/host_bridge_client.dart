/// Narrow Dart wrapper over Android's `net.xzos.upgradeall/host_bridge`
/// MethodChannel for Keystore secret presence checks, Google Play anonymous
/// probe / WebView login, and root module manager detection.
///
/// Raw secrets (OAuth tokens, AAS tokens, cookies, PATs) are intentionally
/// never returned by the host bridge or exposed to Dart.
library;

import 'dart:convert';

import 'package:flutter/services.dart';

/// Redacted result returned by `play.launchWebLogin`.
class HostPlayWebLoginResult {
  const HostPlayWebLoginResult({
    required this.ok,
    this.cancelled = false,
    this.emailMasked,
    this.displayName,
    this.errorCode,
    this.message,
  });

  final bool ok;
  final bool cancelled;
  final String? emailMasked;
  final String? displayName;
  final String? errorCode;
  final String? message;

  factory HostPlayWebLoginResult.fromJson(Map<String, Object?> json) {
    return HostPlayWebLoginResult(
      ok: json['ok'] == true,
      cancelled: json['cancelled'] == true || json['error_code'] == 'cancelled',
      emailMasked: json['account_email_masked'] as String?,
      displayName: json['display_name'] as String?,
      errorCode: json['error_code'] as String?,
      message: json['message'] as String?,
    );
  }
}

/// Abstract host bridge contract so widget tests can inject a fake client.
abstract interface class HostBridgeClient {
  Future<bool> hasSecret(String ref);
  Future<Map<String, Object?>> playStatus();
  Future<Map<String, Object?>> playProbeAnonymous();
  Future<HostPlayWebLoginResult> playLaunchWebLogin();
  Future<Map<String, Object?>> playReset();
  Future<Map<String, Object?>> rootDetect({bool forceRefresh = false});
  Future<Map<String, Object?>> rootListModules();
}

/// Default [MethodChannel]-backed implementation talking to
/// `HostBridgeChannelHandler` on Android.
class MethodChannelHostBridgeClient implements HostBridgeClient {
  const MethodChannelHostBridgeClient({
    this._channel = const MethodChannel('net.xzos.upgradeall/host_bridge'),
  });

  final MethodChannel _channel;

  @override
  Future<bool> hasSecret(String ref) async {
    try {
      final result = await _channel.invokeMethod<bool>(
        'secrets.has',
        <String, Object?>{'ref': ref},
      );
      return result == true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<Map<String, Object?>> playStatus() => _invokeJson('play.status');

  @override
  Future<Map<String, Object?>> playProbeAnonymous() =>
      _invokeJson('play.probeAnonymous');

  @override
  Future<HostPlayWebLoginResult> playLaunchWebLogin() async {
    final json = await _invokeJson('play.launchWebLogin');
    return HostPlayWebLoginResult.fromJson(json);
  }

  @override
  Future<Map<String, Object?>> playReset() => _invokeJson('play.reset');

  @override
  Future<Map<String, Object?>> rootDetect({bool forceRefresh = false}) =>
      _invokeJson(
        'root.detect',
        <String, Object?>{'force_refresh': forceRefresh},
      );

  @override
  Future<Map<String, Object?>> rootListModules() =>
      _invokeJson('root.listModules');

  Future<Map<String, Object?>> _invokeJson(
    String method, [
    Map<String, Object?> args = const <String, Object?>{},
  ]) async {
    try {
      final raw = await _channel.invokeMethod<String>(method, args);
      if (raw == null || raw.isEmpty) {
        return const <String, Object?>{
          'ok': false,
          'error_code': 'empty_response',
          'message': 'Host bridge returned an empty response.',
        };
      }
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, Object?>) return decoded;
      if (decoded is Map) return decoded.cast<String, Object?>();
      return const <String, Object?>{
        'ok': false,
        'error_code': 'invalid_response',
        'message': 'Host bridge returned a non-object response.',
      };
    } on MissingPluginException {
      return <String, Object?>{
        'ok': false,
        'error_code': 'unavailable',
        'message': 'Host bridge is not available on this platform.',
      };
    } on PlatformException catch (error) {
      return <String, Object?>{
        'ok': false,
        'error_code': error.code,
        'message': error.message ?? 'Host bridge call failed.',
      };
    } on FormatException catch (error) {
      return <String, Object?>{
        'ok': false,
        'error_code': 'invalid_json',
        'message': error.message,
      };
    }
  }
}
