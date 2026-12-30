/// Human-readable presentation of getter's `permission_required` errors.
///
/// When a package (or its source script) needs a permission the user has not
/// granted yet, getter reports a diagnostic whose code is
/// `permission_required` and whose message contains
/// `getter.permission_required:<id1,id2,...>` (for example
/// `getter.permission_required:allow_free_network`). That raw string is a
/// machine contract, so the UI parses it here and shows localized copy plus an
/// explicit Authorize action instead (ADR-0015: nothing is granted without the
/// user's confirmation).
library;

import 'package:material_ui/material_ui.dart';

import '../app/services.dart';
import '../data/source_permission_grants.dart';
import '../features/sources/permission_grant_sheet.dart';
import '../getter_adapter.dart';
import '../l10n/gen/app_localizations.dart';
import 'ui_labels.dart';

const String kPermissionRequiredPrefix = 'getter.permission_required:';
const String kPermissionRequiredCode = 'permission_required';

/// Missing permission ids encoded in [text], or null when [text] does not
/// carry a `getter.permission_required:` marker.
List<String>? permissionRequiredIdsFromText(String? text) {
  if (text == null) return null;
  // A bridge exception prints its code first, e.g.
  // "GetterBridgeException: getter.permission_required: Getter permission
  // grant is required: getter.permission_required:source:fdroid". The first
  // marker is then followed by the human message, so keep scanning until a
  // marker that actually carries ids is found.
  List<String>? fallback;
  var from = 0;
  while (true) {
    final start = text.indexOf(kPermissionRequiredPrefix, from);
    if (start < 0) return fallback;
    final rest = text.substring(start + kPermissionRequiredPrefix.length);
    final end = rest.indexOf(RegExp(r'''[\s"']'''));
    final ids = (end < 0 ? rest : rest.substring(0, end))
        .split(',')
        .map((id) => id.trim())
        .where((id) => id.isNotEmpty)
        .toList(growable: false);
    if (ids.isNotEmpty) return ids;
    fallback ??= ids;
    from = start + kPermissionRequiredPrefix.length;
  }
}

bool isPermissionRequiredDiagnostic(GetterDiagnostic diagnostic) =>
    diagnostic.code == kPermissionRequiredCode ||
    diagnostic.code == 'getter.permission_required' ||
    diagnostic.message.contains(kPermissionRequiredPrefix);

/// Missing permission ids for one diagnostic. Empty list means the diagnostic
/// is a permission error whose ids could not be parsed; null means it is not a
/// permission error at all.
List<String>? permissionRequiredIdsOfDiagnostic(GetterDiagnostic diagnostic) {
  if (!isPermissionRequiredDiagnostic(diagnostic)) return null;
  return permissionRequiredIdsFromText(diagnostic.message) ?? const <String>[];
}

/// Missing permission ids across [app]'s diagnostics, or null when the package
/// is not blocked by a missing permission.
List<String>? permissionRequiredIdsOfApp(AppSummary app) {
  List<String>? result;
  for (final diagnostic in app.diagnostics) {
    final ids = permissionRequiredIdsOfDiagnostic(diagnostic);
    if (ids == null) continue;
    result ??= <String>[];
    for (final id in ids) {
      if (!result.contains(id)) result.add(id);
    }
  }
  return result;
}

bool isPermissionRequiredText(String? text) =>
    text != null && text.contains(kPermissionRequiredPrefix);

/// Localized name of one getter permission id.
String permissionRequiredName(String id, AppLocalizations l10n) {
  if (id == SourcePermissionIds.network || id == 'free_network') {
    return l10n.permissionNameNetwork;
  }
  if (id.startsWith('network:host:')) {
    return l10n.permissionNameNetworkHost(id.substring('network:host:'.length));
  }
  if (id.startsWith('source:')) {
    return l10n.permissionNameSource(
      sourceDisplayName(id.substring('source:'.length)),
    );
  }
  if (id.startsWith('bridge:')) {
    return l10n.permissionNameBridge(id.substring('bridge:'.length));
  }
  return l10n.permissionNameOther(id);
}

String _joinNames(List<String> ids, AppLocalizations l10n) => ids
    .map((id) => permissionRequiredName(id, l10n))
    .join(l10n.localeName.startsWith('zh') ? '、' : ', ');

/// Short explanation, e.g. "需要授予网络访问权限".
String permissionRequiredSummary(List<String> ids, AppLocalizations l10n) {
  if (ids.isEmpty) return l10n.permissionRequiredGeneric;
  if (ids.length == 1 &&
      (ids.single == SourcePermissionIds.network ||
          ids.single == 'free_network')) {
    return l10n.permissionRequiredNetwork;
  }
  return l10n.permissionRequiredNamed(_joinNames(ids, l10n));
}

/// Row subtitle on Updates, e.g. "需要授予网络访问权限，点击\"授权\"".
String permissionRequiredRowText(List<String> ids, AppLocalizations l10n) =>
    l10n.permissionRequiredTapToAuthorize(permissionRequiredSummary(ids, l10n));

/// Localized replacement for any text that embeds a raw
/// `getter.permission_required:...` string; other text is returned unchanged.
String humanizePermissionRequiredText(String text, AppLocalizations l10n) {
  final ids = permissionRequiredIdsFromText(text);
  if (ids == null) return text;
  return permissionRequiredSummary(ids, l10n);
}

/// Localized title for a diagnostic row.
String diagnosticDisplayMessage(
  GetterDiagnostic diagnostic,
  AppLocalizations l10n,
) {
  final ids = permissionRequiredIdsOfDiagnostic(diagnostic);
  if (ids == null) return diagnostic.message;
  return permissionRequiredSummary(ids, l10n);
}

List<PendingGrant> pendingGrantsForPermissionIds(
  Iterable<String> ids, {
  required String sectionId,
  required String sectionTitle,
}) {
  final seen = <String>{};
  return <PendingGrant>[
    for (final id in ids)
      if (seen.add(id))
        PendingGrant(
          sectionId: sectionId,
          sectionTitle: sectionTitle,
          permissionId: id,
        ),
  ];
}

/// Explicit ADR-0015 confirmation followed by the same `permissions.grant`
/// call Sources uses, then a snapshot reload so blocked packages refresh.
/// Returns true only when the user confirmed and the grant succeeded.
Future<bool> authorizeMissingPermissions(
  BuildContext context,
  List<PendingGrant> lines,
) async {
  if (lines.isEmpty) return false;
  final grants = AppServices.of(context).grants;
  final ok = await confirmPermissionGrants(context, lines);
  if (!ok || !context.mounted) return false;
  try {
    await grants.apply(lines);
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            userFacingDetail(AppLocalizations.of(context), '$error'),
          ),
        ),
      );
    }
    return false;
  }
  if (!context.mounted) return true;
  ShellScope.read(context).reloadSnapshot();
  return true;
}

/// Inline "授权" / "Authorize" button.
class AuthorizePermissionButton extends StatelessWidget {
  const AuthorizePermissionButton({
    super.key,
    required this.onPressed,
    this.filled = false,
  });

  final VoidCallback? onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final label = Text(AppLocalizations.of(context).authorizePermission);
    const icon = Icon(Icons.shield_outlined, size: 18);
    if (filled) {
      return FilledButton.tonalIcon(
        onPressed: onPressed,
        icon: icon,
        label: label,
      );
    }
    return TextButton.icon(onPressed: onPressed, icon: icon, label: label);
  }
}
