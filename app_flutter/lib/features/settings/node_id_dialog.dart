import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/getter_rpc.dart';
import '../../l10n/gen/app_localizations.dart';

class NodeIdDialog extends StatefulWidget {
  const NodeIdDialog({super.key, required this.getter});

  final LocalGetterRpcClient getter;

  @override
  State<NodeIdDialog> createState() => _NodeIdDialogState();
}

class _NodeIdDialogState extends State<NodeIdDialog> {
  final _input = TextEditingController();
  bool _busy = false;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _request('node_id');
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _request(String action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _saving = action == 'set_node_id';
      _error = null;
    });
    try {
      final result = await widget.getter.localSettings(action, {
        if (_saving) ...{'node_id': _input.text, 'confirm': true},
      });
      if (!mounted) return;
      if (_saving) {
        Navigator.pop(context, true);
        return;
      }
      _input.text = result['node_id'] as String;
    } catch (error) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      _error = action == 'node_id'
          ? l10n.nodeIdUnavailable
          : error is GetterRpcException && error.code == -32602
          ? l10n.nodeIdInvalid
          : l10n.nodeIdError;
    }
    if (mounted) setState(() => _busy = _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        scrollable: true,
        title: Text(l10n.nodeIdTitle),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.nodeIdWarning),
              const SizedBox(height: 16),
              TextField(
                key: AppKeys.nodeIdField,
                controller: _input,
                enabled: !_busy,
                autocorrect: false,
                enableSuggestions: false,
                minLines: 1,
                maxLines: 3,
                keyboardType: TextInputType.text,
                decoration: InputDecoration(
                  labelText: 'UUIDv4',
                  border: const OutlineInputBorder(),
                  errorText: _error,
                  errorMaxLines: 4,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          OutlinedButton(
            key: AppKeys.nodeIdRandom,
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.transparent,
            ),
            onPressed: _busy ? null : () => _request('random_node_id'),
            child: Text(l10n.nodeIdRandom),
          ),
          FilledButton(
            key: AppKeys.nodeIdConfirm,
            onPressed: _busy ? null : () => _request('set_node_id'),
            child: Text(l10n.nodeIdConfirm),
          ),
        ],
      ),
    );
  }
}
