import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/widgets.dart';

class LogsPage extends StatelessWidget {
  const LogsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      key: AppKeys.logsRoute,
      appBar: AppBar(title: Text(l10n.logs)),
      body: StateView(
        icon: Icons.receipt_long_outlined,
        textKey: AppKeys.logsEmpty,
        title: l10n.logsEmpty,
        body: l10n.apiMissingBody('runtime.logs / diagnostics stream'),
      ),
    );
  }
}
