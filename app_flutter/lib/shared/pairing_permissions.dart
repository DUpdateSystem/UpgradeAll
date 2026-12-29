import 'package:material_ui/material_ui.dart';

import '../app/app_keys.dart';
import '../data/getter_rpc.dart';
import '../l10n/gen/app_localizations.dart';
import 'window_size.dart';

class PairingPermissionsDialog extends StatefulWidget {
  const PairingPermissionsDialog({
    super.key,
    required this.getter,
    this.prompt,
  });

  final LocalGetterRpcClient getter;
  final PairingPrompt? prompt;

  @override
  State<PairingPermissionsDialog> createState() =>
      _PairingPermissionsDialogState();
}

class _PairingPermissionsDialogState extends State<PairingPermissionsDialog> {
  List<String>? _available;
  final _selected = <String>{};
  bool _failed = false;
  bool _saving = false;
  bool _verified = false;

  @override
  void initState() {
    super.initState();
    final prompt = widget.prompt;
    if (prompt == null) {
      _load();
    } else {
      _available = prompt.available;
      _selected.addAll(prompt.permissions);
    }
  }

  Future<void> _load() async {
    try {
      final data = await widget.getter.localSettings('pairing_permissions');
      if (!mounted) return;
      final available = List<String>.from(data['available'] as List);
      _selected.addAll(List<String>.from(data['permissions'] as List));
      setState(() => _available = available);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _submit() async {
    if (_saving || (widget.prompt != null && !_verified)) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    final choices = _available!.where(_selected.contains).toList();
    if (widget.prompt == null) {
      try {
        await widget.getter.localSettings('set_pairing_permissions', {
          'permissions': choices,
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _saving = false;
          _failed = true;
        });
        return;
      }
    }
    if (mounted) Navigator.pop(context, choices);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final prompt = widget.prompt;
    final defaults = prompt == null;
    final available = _available;
    return PopScope(
      canPop: !_saving,
      child: windowDialog(
        context,
        title: Text(defaults ? l10n.pairingDefaults : l10n.pairingSelection),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                defaults ? l10n.pairingDefaultsHint : l10n.pairingSelectionHint,
              ),
              if (prompt != null) ...[
                const SizedBox(height: 12),
                Text(prompt.address),
                Text(prompt.peerId),
                const SizedBox(height: 8),
                Text(l10n.pairingLocalFingerprint),
                SelectableText(prompt.localFingerprint),
                const SizedBox(height: 8),
                Text(l10n.pairingPeerFingerprint),
                SelectableText(prompt.peerFingerprint),
                CheckboxListTile(
                  key: AppKeys.pairingVerified,
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.pairingVerified),
                  value: _verified,
                  onChanged: _saving
                      ? null
                      : (value) => setState(() => _verified = value == true),
                ),
                const Divider(),
              ],
              if (available != null)
                for (final id in available)
                  CheckboxListTile(
                    key: AppKeys.pairingPermission(id),
                    contentPadding: EdgeInsets.zero,
                    title: Text(switch (id) {
                      'inventory' => l10n.pairingInventory,
                      'cache' => l10n.pairingCache,
                      'forward' => l10n.pairingForward,
                      'control' => l10n.pairingControl,
                      _ => id,
                    }),
                    value: _selected.contains(id),
                    onChanged: _saving
                        ? null
                        : (value) => setState(() {
                            if (value == true) {
                              _selected.add(id);
                            } else {
                              _selected.remove(id);
                            }
                          }),
                  )
              else if (!_failed)
                const LinearProgressIndicator(),
              if (_failed)
                Text(
                  available == null
                      ? l10n.pairingLoadError
                      : l10n.pairingSaveError,
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: AppKeys.pairingContinue,
            onPressed: available == null || _saving || (!defaults && !_verified)
                ? null
                : _submit,
            child: Text(defaults ? l10n.configSave : l10n.pairingContinue),
          ),
        ],
      ),
    );
  }
}
