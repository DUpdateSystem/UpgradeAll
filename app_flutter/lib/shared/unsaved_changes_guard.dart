/// Reusable 3-choice unsaved-changes confirmation dialog.
///
/// Pressing Esc or Back a second time while this dialog is open closes ONLY
/// the dialog and returns [UnsavedChangesChoice.continueEditing], keeping the
/// user on the editing page without making a choice for them.
library;

import 'package:material_ui/material_ui.dart';

enum UnsavedChangesChoice {
  saveAndExit,
  discardAndExit,
  continueEditing,
}

Future<UnsavedChangesChoice> showUnsavedChangesDialog(
  BuildContext context,
) async {
  final isZh =
      Localizations.localeOf(context).languageCode.toLowerCase() == 'zh';
  final result = await showDialog<UnsavedChangesChoice>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) => AlertDialog(
      title: Text(isZh ? '有未保存的更改' : 'Unsaved changes'),
      content: Text(
        isZh
            ? '当前页面有尚未保存的更改，离开前希望如何处理？'
            : 'You have unsaved changes. How would you like to proceed?',
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(
            dialogContext,
          ).pop(UnsavedChangesChoice.continueEditing),
          child: Text(isZh ? '继续编辑' : 'Continue editing'),
        ),
        TextButton(
          onPressed: () => Navigator.of(
            dialogContext,
          ).pop(UnsavedChangesChoice.discardAndExit),
          child: Text(isZh ? '不保存退出' : 'Discard & exit'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(
            dialogContext,
          ).pop(UnsavedChangesChoice.saveAndExit),
          child: Text(isZh ? '保存并退出' : 'Save & exit'),
        ),
      ],
    ),
  );
  // Esc / Back / barrier tap yields null -> keep user on the editing page.
  return result ?? UnsavedChangesChoice.continueEditing;
}
