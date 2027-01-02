import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, setEquals;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_keys.dart';
import '../data/getter_rpc.dart';
import '../l10n/gen/app_localizations.dart';
import 'window_size.dart';

class PairingPermissionsDialog extends StatefulWidget {
  const PairingPermissionsDialog({super.key, required this.getter, this.prompt})
    : peerId = null;

  const PairingPermissionsDialog.forPeer({
    super.key,
    required this.getter,
    required String this.peerId,
  }) : prompt = null;

  final LocalGetterRpcClient getter;
  final PairingPrompt? prompt;
  final String? peerId;

  @override
  State<PairingPermissionsDialog> createState() =>
      _PairingPermissionsDialogState();
}

enum _Scan { pending, match, mismatch, unavailable }

class _PairingPermissionsDialogState extends State<PairingPermissionsDialog> {
  static const _camera = MethodChannel('net.xzos.upgradeall/pairing_scan');
  _Scan? _scan;
  final _errorKey = GlobalKey();
  PeerGrant? _grant;
  List<String>? _available;
  final _selected = <String>{};
  bool _failed = false;
  bool _saving = false;
  bool _verified = false;

  // Never replay a stale selection against a newly loaded grant.
  bool get _locked =>
      _saving || _scan == _Scan.pending || (_failed && widget.peerId != null);
  bool get _canSubmit =>
      _available != null && !_locked && (widget.prompt == null || _verified);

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

  Future<void> _scanPeer() async {
    final prompt = widget.prompt!;
    if (_locked) return;
    setState(() {
      _verified = false;
      _scan = _Scan.pending;
    });
    String? value;
    try {
      value = await _camera.invokeMethod<String>('scan', prompt.id);
    } on PlatformException {
      // Camera access is optional.
    } on MissingPluginException {
      // Older Android hosts still support manual review.
    }
    if (!mounted || !identical(widget.prompt, prompt)) return;
    setState(() {
      _scan = value == null
          ? _Scan.unavailable
          : value == prompt.peerFingerprint
          ? _Scan.match
          : _Scan.mismatch;
    });
  }

  @override
  void dispose() {
    if (_scan == _Scan.pending) {
      _camera.invokeMethod<void>('cancel', widget.prompt!.id).ignore();
    }
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final id = widget.peerId;
      if (id != null) {
        final data = await widget.getter.localSettings('peer_permissions', {
          'peer_id': id,
        });
        if (!mounted) return;
        final grant = PeerGrant.fromJson(id, data);
        setState(() {
          _grant = grant;
          _available = grant.available;
          _selected.addAll(grant.permissions);
        });
        return;
      }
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
    if (!_canSubmit) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    final choices = _available!.where(_selected.contains).toList();
    if (widget.prompt == null) {
      try {
        if (widget.peerId != null) {
          final grant = _grant!;
          final data = await widget.getter
              .localSettings('set_peer_permissions', {
                'peer_id': grant.peerId,
                'base_hash': grant.baseHash,
                'permissions': choices,
              });
          final saved = PeerGrant.fromJson(grant.peerId, data);
          if (saved.peerFingerprint != grant.peerFingerprint ||
              saved.baseHash == grant.baseHash ||
              !setEquals(saved.permissions.toSet(), choices.toSet())) {
            throw const FormatException('Unconfirmed device permissions');
          }
        } else {
          await widget.getter.localSettings('set_pairing_permissions', {
            'permissions': choices,
          });
        }
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _saving = false;
          _failed = true;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final error = _errorKey.currentContext;
          if (error != null && error.mounted) {
            Scrollable.ensureVisible(error, alignment: 0.5);
          }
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
    final (title, hint) = switch ((prompt, widget.peerId)) {
      (PairingPrompt(), _) => (
        l10n.pairingSelection,
        l10n.pairingSelectionHint,
      ),
      (_, String()) => (l10n.devicePermissions, l10n.devicePermissionsHint),
      _ => (l10n.pairingDefaults, l10n.pairingDefaultsHint),
    };
    final available = _available;
    return PopScope(
      canPop: !_saving,
      child: windowDialog(
        context,
        title: Text(title),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (prompt?.recheck == true) ...[
                Text(l10n.deviceBindingMismatch),
                const SizedBox(height: 8),
              ],
              Text(hint),
              if (_grant case final grant?) ...[
                const SizedBox(height: 12),
                SelectableText(grant.peerId),
                const SizedBox(height: 8),
                Text(l10n.pairingPeerFingerprint),
                SelectableText(grant.peerFingerprint),
                const Divider(),
              ],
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
                if (!kIsWeb &&
                    defaultTargetPlatform == TargetPlatform.android) ...[
                  OutlinedButton.icon(
                    onPressed: _locked ? null : _scanPeer,
                    icon: const Icon(Icons.qr_code_scanner),
                    label: Text(l10n.pairingScan),
                  ),
                  if (_scan != null && _scan != _Scan.pending)
                    Semantics(
                      liveRegion: true,
                      child: Text(switch (_scan!) {
                        _Scan.match => l10n.pairingScanMatch,
                        _Scan.mismatch => l10n.pairingScanMismatch,
                        _ => l10n.pairingScanUnavailable,
                      }),
                    ),
                ],
                CheckboxListTile(
                  key: AppKeys.pairingVerified,
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.pairingVerified),
                  value: _verified,
                  onChanged: _locked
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
                    onChanged: _locked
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
                Semantics(
                  key: _errorKey,
                  liveRegion: true,
                  child: Text(
                    available == null
                        ? l10n.pairingLoadError
                        : widget.peerId != null
                        ? l10n.devicePermissionsSaveError
                        : l10n.pairingSaveError,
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
          FilledButton(
            key: AppKeys.pairingContinue,
            onPressed: _canSubmit ? _submit : null,
            child: Text(
              prompt == null ? l10n.configSave : l10n.pairingContinue,
            ),
          ),
        ],
      ),
    );
  }
}
