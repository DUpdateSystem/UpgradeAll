import 'package:material_ui/material_ui.dart';

import '../app/app_keys.dart';
import '../l10n/gen/app_localizations.dart';

enum UnsavedChangesChoice { saveAndExit, discardAndExit, continueEditing }

/// Shows the localized unsaved-changes dialog.
///
/// Pressing Escape, Back, or tapping outside only dismisses the dialog and
/// keeps the user on the editing page.
Future<UnsavedChangesChoice> showUnsavedChangesDialog(
  BuildContext context,
) async {
  final l10n = AppLocalizations.of(context);
  final result = await showDialog<UnsavedChangesChoice>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      key: AppKeys.unsavedChangesDialog,
      title: Text(l10n.unsavedChangesTitle),
      content: Text(l10n.unsavedChangesBody),
      actions: <Widget>[
        TextButton(
          key: AppKeys.unsavedChangesCancel,
          onPressed: () => Navigator.of(
            dialogContext,
          ).pop(UnsavedChangesChoice.continueEditing),
          child: Text(l10n.unsavedChangesKeepEditing),
        ),
        TextButton(
          key: AppKeys.unsavedChangesDiscard,
          onPressed: () => Navigator.of(
            dialogContext,
          ).pop(UnsavedChangesChoice.discardAndExit),
          child: Text(l10n.unsavedChangesDiscardAndLeave),
        ),
        FilledButton(
          key: AppKeys.unsavedChangesSave,
          onPressed: () =>
              Navigator.of(dialogContext).pop(UnsavedChangesChoice.saveAndExit),
          child: Text(l10n.unsavedChangesSaveAndLeave),
        ),
      ],
    ),
  );
  return result ?? UnsavedChangesChoice.continueEditing;
}

/// Guards an editable page against accidental Back / Escape navigation when
/// [hasUnsavedChanges] is true.
///
/// Pressing Back, Escape, or mouse-back opens a 3-choice dialog:
/// - Save & leave
/// - Discard & leave
/// - Keep editing
///
/// Pressing Escape, Back, or tapping outside while the dialog is open only
/// dismisses the dialog (returns `null`), keeping the user on the page with
/// their unsaved edits intact.
class UnsavedChangesGuard extends StatefulWidget {
  const UnsavedChangesGuard({
    super.key,
    required this.hasUnsavedChanges,
    required this.onSave,
    required this.child,
  });

  final bool hasUnsavedChanges;
  final Future<bool> Function() onSave;
  final Widget child;

  @override
  State<UnsavedChangesGuard> createState() => _UnsavedChangesGuardState();
}

class _UnsavedChangesGuardState extends State<UnsavedChangesGuard> {
  bool _prompting = false;
  bool _allowPop = false;

  Future<void> _handleBlockedPop() async {
    if (_prompting || !mounted) return;
    _prompting = true;
    try {
      final choice = await showUnsavedChangesDialog(context);
      if (!mounted) return;
      if (choice == UnsavedChangesChoice.discardAndExit) {
        setState(() => _allowPop = true);
        if (mounted) Navigator.of(context).pop();
      } else if (choice == UnsavedChangesChoice.saveAndExit) {
        final saved = await widget.onSave();
        if (saved && mounted) {
          setState(() => _allowPop = true);
          Navigator.of(context).pop();
        }
      }
      // Esc / Back / barrier tap or continue editing: stay on page!
    } finally {
      _prompting = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _allowPop || !widget.hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && widget.hasUnsavedChanges) {
          _handleBlockedPop();
        }
      },
      child: widget.child,
    );
  }
}
