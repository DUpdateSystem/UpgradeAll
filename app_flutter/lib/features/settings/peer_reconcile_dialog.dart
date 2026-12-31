import 'package:material_ui/material_ui.dart';

import '../../app/app_keys.dart';
import '../../data/getter_rpc.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../shared/window_size.dart';

class PeerReconcileDialog extends StatefulWidget {
  const PeerReconcileDialog({super.key, required this.getter});

  final LocalGetterRpcClient getter;

  @override
  State<PeerReconcileDialog> createState() => _PeerReconcileDialogState();
}

class _PeerReconcileDialogState extends State<PeerReconcileDialog> {
  // Keep the focused field when keyboard insets switch the dialog to fullscreen.
  final _formKey = GlobalKey();
  final _input = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  bool _failed = false;

  static bool _valid(int seconds) => seconds >= 0 && seconds <= 0xffffffff;
  static final _decimal = RegExp(r'^[0-9]+$');

  int? get _seconds {
    final text = _input.text;
    if (!_decimal.hasMatch(text)) return null;
    final value = int.tryParse(text, radix: 10);
    return value != null && _valid(value) ? value : null;
  }

  @override
  void initState() {
    super.initState();
    _request();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  bool get _current => mounted && ModalRoute.of(context)?.isCurrent == true;

  void _cancel() {
    if (!_saving && _current) Navigator.pop(context);
  }

  Future<void> _request({bool save = false}) async {
    if (_saving || _failed || (save && !_current)) return;
    final seconds = save ? _seconds : null;
    if (save && seconds == null) return;
    if (save) setState(() => _saving = true);
    try {
      final result = seconds == null
          ? await widget.getter.localSettings('peer_reconcile')
          : await widget.getter.localSettings('set_peer_reconcile', {
              'seconds': seconds,
            });
      if (!mounted) return;
      final saved = result['seconds'];
      if (saved is! int ||
          !_valid(saved) ||
          (seconds != null && (saved != seconds || !_current))) {
        throw const FormatException('Unconfirmed inventory interval');
      }
      if (seconds != null) {
        Navigator.pop(context);
        return;
      }
      _input.text = saved.toString();
      setState(() => _loading = false);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final valid = _seconds != null;
    return PopScope(
      canPop: !_saving,
      child: windowDialog(
        context,
        title: Text(l10n.peerReconcileTitle),
        content: SizedBox(
          key: _formKey,
          width: 400,
          child: _failed
              ? Semantics(
                  liveRegion: true,
                  child: Text(l10n.peerReconcileError),
                )
              : _loading
              ? const LinearProgressIndicator()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.peerReconcileOff),
                    const SizedBox(height: 16),
                    TextField(
                      key: AppKeys.peerReconcileSeconds,
                      controller: _input,
                      enabled: !_saving,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: l10n.peerReconcileSeconds,
                        border: const OutlineInputBorder(),
                        errorText: valid ? null : l10n.peerReconcileInvalid,
                        errorMaxLines: 4,
                      ),
                    ),
                  ],
                ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : _cancel,
            child: Text(l10n.cancel),
          ),
          if (!_loading && !_failed)
            FilledButton(
              key: AppKeys.peerReconcileSave,
              onPressed: valid && !_saving ? () => _request(save: true) : null,
              child: Text(l10n.configSave),
            ),
        ],
      ),
    );
  }
}
