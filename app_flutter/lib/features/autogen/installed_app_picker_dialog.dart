import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../l10n/gen/app_localizations.dart';
import 'autogen_platform.dart';

/// Searchable dialog listing apps installed on the phone, mirroring legacy
/// UPA's installed-app list (label + package name). Returns the tapped
/// package name, or null when dismissed. Manual text entry stays available in
/// the field itself when the list is empty (desktop / no inventory).
Future<String?> showInstalledAppPickerDialog(
  BuildContext context, {
  required AutogenPlatform platform,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => InstalledAppPickerDialog(platform: platform),
  );
}

class InstalledAppPickerDialog extends StatefulWidget {
  const InstalledAppPickerDialog({super.key, required this.platform});

  final AutogenPlatform platform;

  @override
  State<InstalledAppPickerDialog> createState() =>
      _InstalledAppPickerDialogState();
}

class _InstalledAppPickerDialogState extends State<InstalledAppPickerDialog> {
  List<InstalledAppEntry>? _apps;
  String _query = '';
  bool _includeSystem = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _apps = null);
    List<InstalledAppEntry> apps;
    try {
      apps = await widget.platform.listInstalledApps(
        includeSystemApps: _includeSystem,
      );
    } catch (_) {
      apps = const <InstalledAppEntry>[];
    }
    if (!mounted) return;
    setState(() => _apps = apps);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final apps = _apps;
    final query = _query.trim().toLowerCase();
    final filtered = apps == null
        ? const <InstalledAppEntry>[]
        : apps
              .where(
                (app) =>
                    query.isEmpty ||
                    app.label.toLowerCase().contains(query) ||
                    app.packageName.toLowerCase().contains(query),
              )
              .toList();
    return AlertDialog(
      key: AppKeys.installedAppPickerDialog,
      title: Text(l10n.autogenPickInstalledApp),
      content: SizedBox(
        width: 420,
        height: 420,
        child: Column(
          children: <Widget>[
            TextField(
              key: AppKeys.installedAppPickerSearch,
              autofocus: false,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.autogenSearchInstalledApps,
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.autogenIncludeSystemApps),
              value: _includeSystem,
              onChanged: (value) {
                _includeSystem = value;
                _load();
              },
            ),
            Expanded(
              child: apps == null
                  ? const Center(child: CircularProgressIndicator())
                  : filtered.isEmpty
                  ? Center(
                      child: Text(
                        l10n.autogenNoInstalledApps,
                        key: AppKeys.installedAppPickerEmpty,
                        textAlign: TextAlign.center,
                      ),
                    )
                  : ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final app = filtered[index];
                        return ListTile(
                          key: AppKeys.installedAppPickerRow(app.packageName),
                          title: Text(
                            app.label.isEmpty ? app.packageName : app.label,
                          ),
                          subtitle: Text(app.packageName),
                          onTap: () =>
                              Navigator.of(context).pop(app.packageName),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
      ],
    );
  }
}
