import 'package:material_ui/material_ui.dart';

import '../data/getter_rpc.dart';
import '../l10n/gen/app_localizations.dart';
import 'window_size.dart';

class InventorySubscriptionDialog extends StatefulWidget {
  const InventorySubscriptionDialog({
    super.key,
    required this.getter,
    required this.peerId,
  });

  final LocalGetterRpcClient getter;
  final String peerId;

  @override
  State<InventorySubscriptionDialog> createState() =>
      _InventorySubscriptionDialogState();
}

class _InventorySubscriptionDialogState
    extends State<InventorySubscriptionDialog> {
  PeerSubscription? _current;
  bool _failed = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await widget.getter.localSettings('peer_subscription', {
        'peer_id': widget.peerId,
      });
      final current = PeerSubscription.fromJson(widget.peerId, data);
      if (mounted) setState(() => _current = current);
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _save() async {
    final current = _current;
    if (_saving || _failed || current == null) return;
    setState(() => _saving = true);
    try {
      final data = await widget.getter.localSettings('set_peer_subscription', {
        'peer_id': current.peerId,
        'base_hash': current.baseHash,
        'inventory': !current.inventory,
      });
      final saved = PeerSubscription.fromJson(current.peerId, data);
      if (saved.peerFingerprint != current.peerFingerprint ||
          saved.baseHash == current.baseHash ||
          saved.inventory == current.inventory) {
        throw const FormatException('Unconfirmed inventory subscription');
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _failed = true;
      });
      return;
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final current = _current;
    return PopScope(
      canPop: !_saving,
      child: windowDialog(
        context,
        title: Text(l10n.deviceSubscription),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_failed)
                Semantics(
                  liveRegion: true,
                  child: Text(l10n.deviceSubscriptionError),
                )
              else if (current == null)
                const LinearProgressIndicator()
              else ...[
                Text(
                  current.inventory
                      ? l10n.deviceSubscribed
                      : l10n.deviceNotSubscribed,
                ),
                const SizedBox(height: 12),
                SelectableText(current.peerId),
                const SizedBox(height: 8),
                Text(l10n.pairingPeerFingerprint),
                SelectableText(current.peerFingerprint),
                const Divider(),
                Text(l10n.deviceSubscriptionHint),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          if (!_failed && current != null)
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(
                current.inventory
                    ? l10n.deviceUnsubscribe
                    : l10n.deviceSubscribe,
              ),
            ),
        ],
      ),
    );
  }
}
