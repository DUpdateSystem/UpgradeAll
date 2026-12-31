/// JSON-RPC 2.0 client for Telegram MTProto account authentication.
///
/// Maps onto `telegram.auth.*` methods in `getter-operations::telegram`.
/// UpgradeAll never bundles shared `api_id`/`api_hash` credentials; users
/// always provide their own from https://my.telegram.org/apps.
library;

import 'getter_rpc.dart';

const String kTelegramMyAppsUrl = 'https://my.telegram.org/apps';

enum TelegramAuthPendingStep { none, code, password }

class TelegramAuthAccount {
  const TelegramAuthAccount({
    this.id,
    this.username,
    this.firstName,
    this.phoneMasked,
  });

  final int? id;
  final String? username;
  final String? firstName;
  final String? phoneMasked;

  factory TelegramAuthAccount.fromJson(Map<String, Object?> json) {
    return TelegramAuthAccount(
      id: (json['id'] as num?)?.toInt(),
      username: json['username'] as String?,
      firstName: json['first_name'] as String?,
      phoneMasked: json['phone_masked'] as String?,
    );
  }
}

class TelegramAuthStatus {
  const TelegramAuthStatus({
    required this.authorized,
    required this.hasApiCredentials,
    required this.pendingStep,
    this.passwordHint,
    this.phoneMasked,
    this.guideUrl = kTelegramMyAppsUrl,
  });

  final bool authorized;
  final bool hasApiCredentials;
  final TelegramAuthPendingStep pendingStep;
  final String? passwordHint;
  final String? phoneMasked;
  final String guideUrl;

  factory TelegramAuthStatus.fromJson(Map<String, Object?> json) {
    final stepRaw = (json['pending_step'] as String?) ?? 'none';
    final step = switch (stepRaw) {
      'code' => TelegramAuthPendingStep.code,
      'password' => TelegramAuthPendingStep.password,
      _ => TelegramAuthPendingStep.none,
    };
    return TelegramAuthStatus(
      authorized: json['authorized'] == true,
      hasApiCredentials: json['has_api_credentials'] == true,
      pendingStep: step,
      passwordHint: json['password_hint'] as String?,
      phoneMasked: json['phone_masked'] as String?,
      guideUrl: (json['guide_url'] as String?) ?? kTelegramMyAppsUrl,
    );
  }
}

class TelegramVerifyCodeResult {
  const TelegramVerifyCodeResult({
    required this.status,
    this.passwordHint,
    this.account,
  });

  /// `"authorized"` or `"password_required"`.
  final String status;
  final String? passwordHint;
  final TelegramAuthAccount? account;

  bool get isAuthorized => status == 'authorized';
  bool get needsPassword => status == 'password_required';

  factory TelegramVerifyCodeResult.fromJson(Map<String, Object?> json) {
    final acct = json['account'];
    return TelegramVerifyCodeResult(
      status: (json['status'] as String?) ?? '',
      passwordHint: json['password_hint'] as String?,
      account: acct is Map
          ? TelegramAuthAccount.fromJson(acct.cast<String, Object?>())
          : null,
    );
  }
}

class TelegramAuthRpcClient {
  const TelegramAuthRpcClient(this._rpc);

  final GetterRpcClient _rpc;

  Future<TelegramAuthStatus> status() async {
    final map = await _rpc.jsonRpcMap('telegram.auth.status');
    return TelegramAuthStatus.fromJson(map);
  }

  Future<String?> startPhone({
    required String apiId,
    required String apiHash,
    required String phone,
  }) async {
    final map = await _rpc.jsonRpcMap('telegram.auth.start_phone', <String, Object?>{
      'api_id': apiId.trim(),
      'api_hash': apiHash.trim(),
      'phone': phone.trim(),
    });
    return map['phone_masked'] as String?;
  }

  Future<TelegramVerifyCodeResult> verifyCode(String code) async {
    final map = await _rpc.jsonRpcMap('telegram.auth.verify_code', <String, Object?>{
      'code': code.trim(),
    });
    return TelegramVerifyCodeResult.fromJson(map);
  }

  Future<TelegramAuthAccount?> verifyPassword(String password) async {
    final map = await _rpc.jsonRpcMap('telegram.auth.verify_password', <String, Object?>{
      'password': password,
    });
    final acct = map['account'];
    return acct is Map
        ? TelegramAuthAccount.fromJson(acct.cast<String, Object?>())
        : null;
  }

  Future<void> logout({bool clearApiCredentials = false}) async {
    await _rpc.jsonRpcMap('telegram.auth.logout', <String, Object?>{
      'clear_api_credentials': clearApiCredentials,
    });
  }
}
