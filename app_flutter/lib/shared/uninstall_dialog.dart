import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';

/// Platform backend that removes UpgradeAll itself.
///
/// Each platform plugs in its own implementation (Windows runs the registered
/// per-user uninstaller; Android, macOS and Linux follow later).
abstract class UninstallBackend {
  const UninstallBackend();

  /// Whether uninstalling is possible right now (for example, the app was
  /// installed by an installer that registered an uninstaller).
  Future<bool> isAvailable();

  /// Whether the confirmation dialog offers "Also delete my data".
  bool get supportsDeleteUserData => true;

  /// Whether the confirmation dialog explains that the Android system
  /// uninstall dialog asks about keeping data, instead of offering our own
  /// checkbox.
  bool get showsSystemDataChoiceNote => false;

  /// Removes the app. May exit the process.
  Future<void> uninstall({required bool deleteUserData});

  /// Explanation shown in the confirmation dialog, or null for the default.
  String? confirmationBody(AppLocalizations l10n) => null;
}

/// What the user chose in the uninstall confirmation dialog.
class UninstallChoice {
  const UninstallChoice({required this.deleteUserData});

  final bool deleteUserData;
}

/// Asks the user to confirm uninstalling UpgradeAll.
///
/// Returns null when cancelled. The "Also delete my data" checkbox is only
/// shown when [offerDeleteUserData] is true and starts unchecked, so user
/// data is kept unless the user opts in.
Future<UninstallChoice?> showUninstallConfirmDialog(
  BuildContext context, {
  bool offerDeleteUserData = true,
  bool showSystemDataChoiceNote = false,
  String? body,
}) {
  return showDialog<UninstallChoice>(
    context: context,
    builder: (context) => UninstallConfirmDialog(
      offerDeleteUserData: offerDeleteUserData,
      showSystemDataChoiceNote: showSystemDataChoiceNote,
      body: body,
    ),
  );
}

class UninstallConfirmDialog extends StatefulWidget {
  const UninstallConfirmDialog({
    super.key,
    this.offerDeleteUserData = true,
    this.showSystemDataChoiceNote = false,
    this.body,
  });

  final bool offerDeleteUserData;

  /// Shows the one-line note about the Android system uninstall dialog.
  final bool showSystemDataChoiceNote;

  /// Platform-specific explanation. Defaults to the Windows text.
  final String? body;

  @override
  State<UninstallConfirmDialog> createState() => _UninstallConfirmDialogState();
}

class _UninstallConfirmDialogState extends State<UninstallConfirmDialog> {
  bool _deleteUserData = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      key: const ValueKey<String>('uninstall-confirm-dialog'),
      title: Text(l10n.uninstallSelfTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(widget.body ?? l10n.uninstallSelfBody),
          if (widget.showSystemDataChoiceNote) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              l10n.uninstallSelfAndroidDataNote,
              key: const ValueKey<String>('uninstall-android-data-note'),
            ),
          ] else if (widget.offerDeleteUserData) ...<Widget>[
            const SizedBox(height: 8),
            CheckboxListTile(
              key: const ValueKey<String>('uninstall-delete-data'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _deleteUserData,
              onChanged: (value) =>
                  setState(() => _deleteUserData = value ?? false),
              title: Text(l10n.uninstallSelfDeleteData),
              subtitle: Text(l10n.uninstallSelfKeepDataHint),
            ),
          ],
        ],
      ),
      actions: <Widget>[
        TextButton(
          key: const ValueKey<String>('uninstall-cancel'),
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const ValueKey<String>('uninstall-confirm'),
          onPressed: () => Navigator.pop(
            context,
            UninstallChoice(deleteUserData: _deleteUserData),
          ),
          child: Text(l10n.uninstallSelfAction),
        ),
      ],
    );
  }
}

/// Settings entry that confirms and then uninstalls UpgradeAll through
/// [backend]. Hidden while the backend reports it is unavailable.
class UninstallSettingsTile extends StatefulWidget {
  const UninstallSettingsTile({
    super.key,
    required this.backend,
    this.narrow = false,
  });

  final UninstallBackend? backend;
  final bool narrow;

  @override
  State<UninstallSettingsTile> createState() => _UninstallSettingsTileState();
}

class _UninstallSettingsTileState extends State<UninstallSettingsTile> {
  bool _available = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final backend = widget.backend;
    var available = false;
    if (backend != null) {
      try {
        available = await backend.isAvailable();
      } catch (_) {
        available = false;
      }
    }
    if (mounted) setState(() => _available = available);
  }

  Future<void> _uninstall() async {
    final backend = widget.backend;
    if (backend == null) return;
    final choice = await showUninstallConfirmDialog(
      context,
      offerDeleteUserData:
          backend.supportsDeleteUserData && !backend.showsSystemDataChoiceNote,
      showSystemDataChoiceNote: backend.showsSystemDataChoiceNote,
      body: backend.confirmationBody(AppLocalizations.of(context)),
    );
    if (choice == null || !mounted) return;
    final l10n = AppLocalizations.of(context);
    try {
      await backend.uninstall(deleteUserData: choice.deleteUserData);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(l10n.uninstallSelfFailed('$error'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_available) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return ListTile(
      key: const ValueKey<String>('uninstall-self'),
      leading: widget.narrow ? null : const Icon(Icons.delete_outline),
      title: Text(l10n.uninstallSelf),
      subtitle: Text(l10n.uninstallSelfSubtitle),
      onTap: _uninstall,
    );
  }
}
