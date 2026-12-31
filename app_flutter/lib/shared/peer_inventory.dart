import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/getter_rpc.dart';
import '../l10n/gen/app_localizations.dart';
import 'package_display.dart';

class PeerInventoryPage extends StatefulWidget {
  const PeerInventoryPage({
    super.key,
    required this.getter,
    required this.peerId,
  });

  final LocalGetterRpcClient getter;
  final String peerId;

  @override
  State<PeerInventoryPage> createState() => _PeerInventoryPageState();
}

class _PeerInventoryPageState extends State<PeerInventoryPage> {
  late final _inventory = _load();

  Future<PeerInventory> _load() async {
    final id = widget.peerId;
    final data = await widget.getter.localSettings('peer_inventory', {
      'peer_id': id,
    });
    return PeerInventory.fromJson(id, data);
  }

  String _captureTime(int seconds) {
    // Getter accepts Unix seconds beyond Dart's 100-million-day calendar.
    if (seconds > 8640000000000) return 'Unix $seconds s (UTC)';
    final time = DateTime.fromMillisecondsSinceEpoch(
      seconds * 1000,
      isUtc: true,
    );
    return DateFormat("yyyy-MM-dd HH:mm:ss 'UTC'", 'en').format(time);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.deviceInventory)),
      body: FutureBuilder<PeerInventory>(
        future: _inventory,
        builder: (context, result) {
          if (result.hasError) {
            return ListView(
              children: [ListTile(title: Text(l10n.deviceInventoryError))],
            );
          }
          final view = result.data;
          if (view == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final copy = view.copy;
          return ListView.builder(
            itemCount: 1 + (copy?.apps.length ?? 0),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SelectableText(view.peerId),
                      const SizedBox(height: 8),
                      Text(l10n.pairingPeerFingerprint),
                      SelectableText(view.peerFingerprint),
                      const Divider(),
                      if (copy == null)
                        Text(l10n.deviceInventoryUnknown)
                      else ...[
                        Text(l10n.deviceInventoryStale),
                        Text(
                          l10n.deviceInventoryCaptured(
                            _captureTime(copy.capturedAtUnix),
                            copy.revision,
                          ),
                        ),
                        if (copy.apps.isEmpty) Text(l10n.deviceInventoryEmpty),
                      ],
                    ],
                  ),
                );
              }
              final app = copy!.apps[index - 1];
              final name = app.name?.trim();
              final hasName = name != null && name.isNotEmpty && name != app.id;
              return ListTile(
                title: Text(hasName ? name : app.id),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hasName) Text(app.id),
                    Text(displayUpdateStatus(app.status, l10n)),
                    Text(
                      l10n.deviceInventoryVersions(
                        displayVersion(app.installed, l10n),
                        displayVersion(app.latest, l10n),
                      ),
                    ),
                    if (app.effective != null && app.effective != app.installed)
                      Text(l10n.deviceInventoryEffective(app.effective!)),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
