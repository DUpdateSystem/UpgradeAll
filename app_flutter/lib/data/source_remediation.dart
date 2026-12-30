import 'package:flutter/widgets.dart';

import '../getter_adapter.dart';
import 'getter_rpc.dart';

/// Current supported schema version for source `on_error(err, ctx)` remediations.
const int kRemediationSchemaVersion = 1;
const int _maxLinks = 8;
const int _maxActions = 8;

/// Text that can be either a plain string or a locale-keyed map
/// (e.g. `{"zh": "...", "en": "..."}`).
class LocalizedText {
  const LocalizedText._({this.plain, this.map});

  final String? plain;
  final Map<String, String>? map;

  static LocalizedText? tryParse(Object? raw) {
    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return null;
      return LocalizedText._(plain: trimmed);
    }
    if (raw is Map) {
      final parsed = <String, String>{};
      for (final entry in raw.entries) {
        if (entry.key is String && entry.value is String) {
          final v = (entry.value as String).trim();
          if (v.isNotEmpty) {
            parsed[entry.key as String] = v;
          }
        }
      }
      if (parsed.isEmpty) return null;
      return LocalizedText._(map: Map<String, String>.unmodifiable(parsed));
    }
    return null;
  }

  /// Resolves the best string for [locale], falling back to base language,
  /// then `"en"`, then the first available value.
  String resolve(Locale? locale) {
    final p = plain;
    if (p != null) return p;
    final m = map;
    if (m == null || m.isEmpty) return '';
    if (locale != null) {
      final lang = locale.languageCode.toLowerCase();
      final country = locale.countryCode?.toLowerCase();
      if (country != null && country.isNotEmpty) {
        final full = '$lang-$country';
        for (final entry in m.entries) {
          if (entry.key.replaceAll('_', '-').toLowerCase() == full) {
            return entry.value;
          }
        }
      }
      for (final entry in m.entries) {
        if (entry.key.toLowerCase() == lang) {
          return entry.value;
        }
      }
    }
    final en = m['en'];
    if (en != null && en.isNotEmpty) return en;
    return m.values.first;
  }
}

enum RemediationSeverity { info, warning, error }

class RemediationLink {
  const RemediationLink({
    required this.label,
    required this.url,
    required this.host,
  });

  final LocalizedText label;
  final String url;
  final String host;
}

sealed class RemediationAction {
  const RemediationAction({required this.primary, required this.label});

  final bool primary;
  final LocalizedText label;
}

class ConfigureSecretAction extends RemediationAction {
  const ConfigureSecretAction({
    required super.primary,
    required super.label,
    required this.key,
    required this.title,
    this.placeholder,
    this.help,
    this.retryAfterSave = false,
  });

  final String key;
  final LocalizedText title;
  final String? placeholder;
  final LocalizedText? help;
  final bool retryAfterSave;

  /// Source/provider namespace prefix (e.g. `"github"` from `"github.pat"`).
  String get providerId => key.split('.').first;
}

class ConfigureOptionAction extends RemediationAction {
  const ConfigureOptionAction({
    required super.primary,
    required super.label,
    required this.key,
    required this.title,
    this.placeholder,
    this.help,
    this.retryAfterSave = false,
  });

  final String key;
  final LocalizedText title;
  final String? placeholder;
  final LocalizedText? help;
  final bool retryAfterSave;

  String get providerId => key.split('.').first;
}

class GrantPermissionAction extends RemediationAction {
  const GrantPermissionAction({
    required super.primary,
    required super.label,
    required this.permissionId,
    this.retryAfterGrant = false,
  });

  final String permissionId;
  final bool retryAfterGrant;
}

class RetryRemediationAction extends RemediationAction {
  const RetryRemediationAction({required super.primary, required super.label});
}

/// Validated, client-safe structured remediation returned by a source's
/// `on_error(err, ctx)` Lua hook.
class SourceRemediation {
  const SourceRemediation({
    required this.schemaVersion,
    required this.code,
    required this.severity,
    required this.title,
    required this.message,
    this.links = const <RemediationLink>[],
    this.actions = const <RemediationAction>[],
  });

  final int schemaVersion;
  final String code;
  final RemediationSeverity severity;
  final LocalizedText title;
  final LocalizedText message;
  final List<RemediationLink> links;
  final List<RemediationAction> actions;

  /// Validates and parses [raw] JSON with strict client-side security guardrails:
  /// - `schema_version` must be `1`.
  /// - `links[].url` must be a strict `https://` URL with a non-empty host and no userinfo.
  /// - `configure_secret` and `configure_option` keys must be well-formed dotted IDs
  ///   scoped to `<source_id>.*` (using [expectedSourceId] or inferred from [code]).
  /// Returns `null` if any guardrail fails.
  static SourceRemediation? tryParse(
    Object? raw, {
    String? expectedSourceId,
  }) {
    if (raw is! Map) return null;
    final json = raw.cast<Object?, Object?>();
    final version = json['schema_version'];
    if (version is! num || version.toInt() != kRemediationSchemaVersion) {
      return null;
    }
    final code = json['code'];
    if (code is! String || code.trim().isEmpty) return null;
    final trimmedCode = code.trim();

    final severity = switch (json['severity']) {
      'info' => RemediationSeverity.info,
      'warning' => RemediationSeverity.warning,
      'error' => RemediationSeverity.error,
      _ => null,
    };
    if (severity == null) return null;

    final title = LocalizedText.tryParse(json['title']);
    final message = LocalizedText.tryParse(json['message']);
    if (title == null || message == null) return null;

    final sourceScope = _resolveSourceScope(expectedSourceId, trimmedCode);

    final rawLinks = json['links'];
    final links = <RemediationLink>[];
    if (rawLinks != null) {
      if (rawLinks is! List || rawLinks.length > _maxLinks) return null;
      for (final item in rawLinks) {
        if (item is! Map) return null;
        final label = LocalizedText.tryParse(item['label']);
        final url = item['url'];
        if (label == null || url is! String) return null;
        final host = parseSafeHttpsHost(url);
        if (host == null) return null;
        links.add(RemediationLink(label: label, url: url, host: host));
      }
    }

    final rawActions = json['actions'];
    final actions = <RemediationAction>[];
    if (rawActions != null) {
      if (rawActions is! List || rawActions.length > _maxActions) return null;
      for (final item in rawActions) {
        if (item is! Map) return null;
        final type = item['type'];
        final primary = item['primary'] == true;
        final label = LocalizedText.tryParse(item['label']);
        if (label == null) return null;
        switch (type) {
          case 'configure_secret':
            final spec = item['secret'];
            if (spec is! Map) return null;
            final key = spec['key'];
            final specTitle = LocalizedText.tryParse(spec['title']);
            if (key is! String ||
                specTitle == null ||
                !isValidScopedKey(key, expectedSourceId: sourceScope)) {
              return null;
            }
            actions.add(
              ConfigureSecretAction(
                primary: primary,
                label: label,
                key: key,
                title: specTitle,
                placeholder: spec['placeholder'] is String
                    ? spec['placeholder'] as String
                    : null,
                help: LocalizedText.tryParse(spec['help']),
                retryAfterSave: spec['retry_after_save'] == true,
              ),
            );
          case 'configure_option':
            final spec = item['option'];
            if (spec is! Map) return null;
            final key = spec['key'];
            final specTitle = LocalizedText.tryParse(spec['title']);
            if (key is! String ||
                specTitle == null ||
                !isValidScopedKey(key, expectedSourceId: sourceScope)) {
              return null;
            }
            actions.add(
              ConfigureOptionAction(
                primary: primary,
                label: label,
                key: key,
                title: specTitle,
                placeholder: spec['placeholder'] is String
                    ? spec['placeholder'] as String
                    : null,
                help: LocalizedText.tryParse(spec['help']),
                retryAfterSave: spec['retry_after_save'] == true,
              ),
            );
          case 'grant_permission':
            final spec = item['permission'];
            if (spec is! Map) return null;
            final permissionId = spec['permission_id'];
            if (permissionId is! String || permissionId.trim().isEmpty) {
              return null;
            }
            actions.add(
              GrantPermissionAction(
                primary: primary,
                label: label,
                permissionId: permissionId.trim(),
                retryAfterGrant: spec['retry_after_grant'] == true,
              ),
            );
          case 'retry':
            actions.add(
              RetryRemediationAction(primary: primary, label: label),
            );
          default:
            return null;
        }
      }
    }

    return SourceRemediation(
      schemaVersion: kRemediationSchemaVersion,
      code: trimmedCode,
      severity: severity,
      title: title,
      message: message,
      links: List<RemediationLink>.unmodifiable(links),
      actions: List<RemediationAction>.unmodifiable(actions),
    );
  }
}

String? _resolveSourceScope(String? explicit, String code) {
  if (explicit != null && explicit.trim().isNotEmpty) {
    return explicit.trim();
  }
  final dot = code.indexOf('.');
  if (dot > 0) {
    return code.substring(0, dot);
  }
  return null;
}

/// Returns the target host if [url] is a strict, safe `https://` URL,
/// or `null` if rejected.
String? parseSafeHttpsHost(String url) {
  if (url.isEmpty || url.trim() != url) return null;
  for (final codeUnit in url.codeUnits) {
    if (codeUnit <= 0x20 || codeUnit == 0x7f) return null;
  }
  if (!url.startsWith('https://')) return null;
  final uri = Uri.tryParse(url);
  if (uri == null || uri.scheme != 'https') return null;
  if (uri.userInfo.isNotEmpty) return null;
  final host = uri.host;
  if (host.isEmpty) return null;
  return host;
}

final RegExp _dottedSegment = RegExp(r'^[a-z][a-z0-9_]*$');

/// Validates a scoped secret or option key (`<source_id>.<name>`).
bool isValidScopedKey(String key, {String? expectedSourceId}) {
  final parts = key.split('.');
  if (parts.length < 2) return false;
  for (final part in parts) {
    if (!_dottedSegment.hasMatch(part)) return false;
  }
  if (expectedSourceId != null && expectedSourceId.isNotEmpty) {
    return parts.first == expectedSourceId;
  }
  return true;
}

/// Extracts a validated [SourceRemediation] from a bridge or JSON-RPC error, if present.
SourceRemediation? extractSourceRemediation(Object error) {
  if (error is GetterBridgeException) {
    return error.error.remediation;
  }
  if (error is GetterRpcException) {
    final data = error.data;
    if (data is Map) {
      return SourceRemediation.tryParse(data['remediation']);
    }
  }
  return null;
}
