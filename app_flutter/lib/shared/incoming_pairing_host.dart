import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import '../data/getter_rpc.dart';
import '../getter_adapter.dart';
import '../l10n/gen/app_localizations.dart';
import 'device_segments.dart';
import 'pairing_permissions.dart';

/// Only the local shell can answer reviews. A withdrawal is not a user cancellation.
class IncomingPairingHost extends StatefulWidget {
  const IncomingPairingHost({
    super.key,
    required this.registry,
    required this.getter,
    required this.child,
  });
  final DeviceRegistry registry;
  final GetterAdapter getter;
  final Widget child;

  @override
  State<IncomingPairingHost> createState() => _IncomingPairingHostState();
}

class _IncomingPairingHostState extends State<IncomingPairingHost> {
  StreamSubscription<Map<String, Object?>>? _watch;
  DialogRoute<List<String>>? _route;
  PairingPrompt? _pending;
  String? _lastId;
  Timer? _expiry;
  final _clock = Stopwatch();
  Duration _budget = Duration.zero;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  void _listen() {
    final Object getter = widget.getter;
    if (kIsWeb ||
        getter is! IncomingPairingClient ||
        !identical(getter, widget.registry.local.getter) ||
        !widget.registry.local.device.local) {
      return;
    }
    widget.registry.addListener(_schedule);
    _watch = getter.incomingPairings().listen(
      _receive,
      onError: (_) => _withdraw(),
      onDone: _withdraw,
    );
  }

  @override
  void didUpdateWidget(IncomingPairingHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(widget.getter, oldWidget.getter) &&
        identical(widget.registry, oldWidget.registry)) {
      return;
    }
    _stop(oldWidget.registry);
    _listen();
  }

  void _stop(DeviceRegistry registry) {
    if (_watch == null) return;
    registry.removeListener(_schedule);
    _watch?.cancel();
    _watch = null;
    _lastId = null;
    _withdraw(defer: true);
  }

  @override
  void dispose() {
    _stop(widget.registry);
    super.dispose();
  }

  void _withdraw({bool defer = false}) {
    _expiry?.cancel();
    _pending = null;
    final route = _route;
    _route = null;
    if (route == null) return;
    void close() {
      if (route.isActive) route.navigator?.removeRoute(route);
    }

    if (defer) {
      WidgetsBinding.instance.addPostFrameCallback((_) => close());
    } else {
      close();
    }
  }

  void _receive(Map<String, Object?> params) {
    final ms = params['remaining_ms'];
    if (ms is! int || ms <= 0 || ms > 60000) return _withdraw();
    final PairingPrompt prompt;
    try {
      prompt = PairingPrompt.fromJson(
        params['pairing'] as Map<String, Object?>,
      );
    } catch (_) {
      return _withdraw();
    }
    if (_lastId == prompt.id || _pending?.id == prompt.id) return;
    _withdraw();
    _pending = prompt;
    _budget = Duration(milliseconds: ms);
    _clock
      ..reset()
      ..start();
    _expiry = Timer(_budget, () {
      _lastId = prompt.id;
      _withdraw();
    });
    _schedule();
  }

  void _schedule() {
    if (_pending == null || _route != null || widget.registry.busy) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _show());
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _show() async {
    final prompt = _pending;
    if (!mounted ||
        prompt == null ||
        _route != null ||
        widget.registry.busy ||
        _clock.elapsed >= _budget) {
      return;
    }
    final client = widget.getter as IncomingPairingClient;
    final route = _route = DialogRoute<List<String>>(
      context: context,
      builder: (_) => PairingPermissionsDialog(getter: client, prompt: prompt),
    );
    final choices = await Navigator.of(context).push(route);
    if (!mounted || _route != route || _clock.elapsed >= _budget) return;
    _lastId = prompt.id;
    _route = null;
    _pending = null;
    _expiry?.cancel();
    try {
      await widget.registry.answerIncoming(prompt, choices);
    } catch (_) {
      if (!mounted || choices == null || !identical(client, widget.getter)) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).deviceUnconfirmed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
