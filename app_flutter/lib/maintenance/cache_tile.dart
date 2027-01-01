import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import 'cache_maintenance.dart';
import 'desktop_storage.dart';

/// Settings entry that shows the current cache size and clears caches.
class ClearCacheSettingsTile extends StatefulWidget {
  const ClearCacheSettingsTile({
    super.key,
    required this.maintenance,
    this.narrow = false,
  });

  final CacheMaintenance maintenance;
  final bool narrow;

  @override
  State<ClearCacheSettingsTile> createState() => _ClearCacheSettingsTileState();
}

class _ClearCacheSettingsTileState extends State<ClearCacheSettingsTile> {
  int? _size;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    int? size;
    try {
      size = await widget.maintenance.cacheSizeBytes();
    } catch (_) {
      size = null;
    }
    if (mounted) setState(() => _size = size);
  }

  void _message(String text) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _clear() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final size = await widget.maintenance.clearCache();
      if (mounted) setState(() => _size = size);
      _message(l10n.clearCacheDone(formatByteSize(size)));
    } catch (error) {
      _message(l10n.clearCacheFailed('$error'));
      await _refresh();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final size = _size;
    return ListTile(
      key: const ValueKey<String>('clear-cache'),
      leading: widget.narrow
          ? null
          : const Icon(Icons.cleaning_services_outlined),
      title: Text(l10n.clearCache),
      subtitle: Text(
        size == null
            ? l10n.clearCacheSubtitleUnknown
            : l10n.clearCacheSubtitle(formatByteSize(size)),
        key: const ValueKey<String>('clear-cache-size'),
      ),
      trailing: _busy
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : null,
      onTap: _busy ? null : _clear,
    );
  }
}
