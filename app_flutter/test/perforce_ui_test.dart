import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/data/credentials_rpc.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/perforce_rpc.dart';
import 'package:upgradeall/features/credentials/self_hosted_instances_page.dart';
import 'package:upgradeall/features/perforce/perforce_add_package_page.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';

class _RecordingRpc implements GetterRpcClient {
  final List<(String, Map<String, Object?>)> calls =
      <(String, Map<String, Object?>)>[];
  final List<ProviderInstanceModel> instances;

  _RecordingRpc({List<ProviderInstanceModel>? instances})
    : instances = List<ProviderInstanceModel>.of(instances ?? const []);

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    calls.add((method, Map<String, Object?>.from(params)));
    switch (method) {
      case 'provider.instances.list':
        final filter = params['provider_id'] as String?;
        final filtered = filter == null
            ? instances
            : instances.where((i) => i.providerId == filter).toList();
        return <String, Object?>{
          'instances': filtered
              .map(
                (i) => <String, Object?>{
                  'id': i.id,
                  'provider_id': i.providerId,
                  'label': i.label,
                  'base_url': i.baseUrl,
                  'builtin': i.builtin,
                  'category': i.category,
                  if (i.p4port != null) 'p4port': i.p4port,
                  if (i.swarmUrl != null) 'swarm_url': i.swarmUrl,
                  if (i.username != null) 'username': i.username,
                  if (i.unicodeServer != null)
                    'unicode_server': i.unicodeServer,
                  if (i.client != null) 'client': i.client,
                  if (i.sslFingerprint != null)
                    'ssl_fingerprint': i.sslFingerprint,
                  if (i.p4Path != null) 'p4_path': i.p4Path,
                },
              )
              .toList(),
        };
      case 'provider.instances.add':
        final created = ProviderInstanceModel(
          id: 'perforce:studio',
          providerId: (params['provider_id'] as String?) ?? 'perforce',
          label: (params['label'] as String?) ?? 'Studio P4',
          baseUrl:
              (params['swarm_url'] as String?) ??
              (params['p4port'] as String?) ??
              '',
          builtin: false,
          category: 'code_hosting',
          p4port: params['p4port'] as String?,
          swarmUrl: params['swarm_url'] as String?,
          username: params['username'] as String?,
          unicodeServer: params['unicode_server'] as bool?,
          client: params['client'] as String?,
          sslFingerprint: params['ssl_fingerprint'] as String?,
          p4Path: params['p4_path'] as String?,
        );
        instances.add(created);
        return <String, Object?>{
          'instance': <String, Object?>{
            'id': created.id,
            'provider_id': created.providerId,
            'label': created.label,
            'base_url': created.baseUrl,
            'builtin': false,
            'category': 'code_hosting',
            if (created.p4port != null) 'p4port': created.p4port,
            if (created.swarmUrl != null) 'swarm_url': created.swarmUrl,
            if (created.username != null) 'username': created.username,
            if (created.unicodeServer != null)
              'unicode_server': created.unicodeServer,
          },
        };
      case 'perforce.test_connection':
        return <String, Object?>{
          'ok': true,
          'transport_used': 'p4_cli',
          'server_address': params['p4port'] ?? 'ssl:p4.studio:1666',
          'server_version': 'P4D/LINUX26X86_64/2025.2',
          'user': params['username'] ?? 'alice',
          'authenticated': true,
          'message': 'Connected and authenticated via p4 CLI',
        };
      case 'perforce.preview_package':
        return <String, Object?>{
          'package_id': 'perforce/internal-tool',
          'source_id': params['source_id'] ?? 'perforce:studio',
          'name': params['name'] ?? 'Internal Tool',
          'transport_used': 'p4_cli',
          'lua_script': 'return perforce.package({})',
          'candidates': <Object?>[
            <String, Object?>{
              'version': '#17 (CL 12345)',
              'revision_pin': '#17',
              'change': 12345,
              'file_rev': 17,
              'changelog': 'Fix crash on startup',
              'file_name': 'app.exe',
              'download_url':
                  'getter-p4://depot?source_id=perforce%3Astudio&path=%2F%2Fdepot%2Fmain%2Fapp.exe&rev=%2317',
            },
          ],
        };
      case 'perforce.save_package':
        return <String, Object?>{
          'package_id': 'perforce/internal-tool',
          'source_id': params['source_id'] ?? 'perforce:studio',
          'script_path': '/data/repo/autogen/perforce/internal-tool/9999.lua',
          'lua_script': 'return perforce.package({})',
          'added_to_world': true,
        };
      default:
        return <String, Object?>{};
    }
  }

}

Widget _wrapApp(Widget home) {
  return MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    locale: const Locale('en'),
    home: home,
  );
}

void main() {
  test('PerforceRpcClient parses connection test, preview, and save', () async {
    final rpc = _RecordingRpc();
    final p4 = PerforceRpcClient(rpc);
    final creds = CredentialsRpcClient(rpc);

    final added = await creds.addPerforceInstance(
      label: 'Studio P4',
      p4port: 'ssl:p4.studio:1666',
      swarmUrl: 'https://swarm.studio',
      username: 'alice',
      unicodeServer: true,
    );
    expect(added.id, 'perforce:studio');
    expect(added.p4port, 'ssl:p4.studio:1666');
    expect(added.swarmUrl, 'https://swarm.studio');
    expect(added.unicodeServer, isTrue);

    final conn = await p4.testConnection(
      p4port: 'ssl:p4.studio:1666',
      username: 'alice',
    );
    expect(conn.ok, isTrue);
    expect(conn.transportUsed, 'p4_cli');
    expect(conn.authenticated, isTrue);

    final preview = await p4.previewPackage(
      sourceId: 'perforce:studio',
      mode: PerforceTrackMode.file,
      depotPath: '//depot/main/app.exe',
      name: 'Internal Tool',
    );
    expect(preview.candidates, hasLength(1));
    expect(preview.candidates.first.version, '#17 (CL 12345)');

    final saved = await p4.savePackage(
      sourceId: 'perforce:studio',
      mode: PerforceTrackMode.file,
      depotPath: '//depot/main/app.exe',
      name: 'Internal Tool',
    );
    expect(saved.packageId, 'perforce/internal-tool');
    expect(saved.addedToWorld, isTrue);
  });

  testWidgets('SelfHostedInstancesPage tests and adds a Perforce instance', (
    tester,
  ) async {
    final rpc = _RecordingRpc();
    final creds = CredentialsRpcClient(rpc);
    final p4 = PerforceRpcClient(rpc);

    await tester.pumpWidget(
      _wrapApp(SelfHostedInstancesPage(client: creds, perforceClient: p4)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add_self_hosted_instance_fab')));
    await tester.pumpAndSettle();

    // Select Perforce (P4 / Swarm)
    await tester.tap(find.byKey(const Key('instance_provider_dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perforce (P4 / Swarm)').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('instance_label_field')),
      'Studio P4',
    );
    await tester.enterText(
      find.byKey(const Key('perforce_p4port_field')),
      'ssl:p4.studio:1666',
    );
    await tester.enterText(
      find.byKey(const Key('perforce_username_field')),
      'alice',
    );
    await tester.enterText(
      find.byKey(const Key('perforce_swarm_url_field')),
      'https://swarm.studio',
    );
    await tester.pumpAndSettle();

    // Test connection
    final testBtn = find.byKey(const Key('perforce_test_connection_button'));
    await tester.scrollUntilVisible(
      testBtn,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(testBtn);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('perforce_test_result_card')), findsOneWidget);
    expect(
      rpc.calls.any((c) => c.$1 == 'perforce.test_connection'),
      isTrue,
    );

    // Save instance
    final saveBtn = find.byKey(const Key('save_instance_button'));
    await tester.scrollUntilVisible(
      saveBtn,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    final addCall = rpc.calls.firstWhere(
      (c) => c.$1 == 'provider.instances.add',
    );
    expect(addCall.$2['provider_id'], 'perforce');
    expect(addCall.$2['p4port'], 'ssl:p4.studio:1666');
    expect(addCall.$2['swarm_url'], 'https://swarm.studio');
    expect(find.text('Studio P4'), findsOneWidget);
  });

  testWidgets('PerforceAddPackagePage previews and saves a tracked package', (
    tester,
  ) async {
    final rpc = _RecordingRpc(
      instances: const <ProviderInstanceModel>[
        ProviderInstanceModel(
          id: 'perforce:studio',
          providerId: 'perforce',
          label: 'Studio P4',
          baseUrl: 'https://swarm.studio',
          builtin: false,
          category: 'code_hosting',
          p4port: 'ssl:p4.studio:1666',
          swarmUrl: 'https://swarm.studio',
        ),
      ],
    );
    final creds = CredentialsRpcClient(rpc);
    final p4 = PerforceRpcClient(rpc);

    await tester.pumpWidget(
      _wrapApp(
        PerforceAddPackagePage(
          credentialsClient: creds,
          perforceClient: p4,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('perforce_pkg_name_field')),
      'Internal Tool',
    );
    await tester.enterText(
      find.byKey(const Key('perforce_depot_path_field')),
      '//depot/main/app.exe',
    );

    final previewBtn = find.byKey(const Key('perforce_preview_button'));
    await tester.ensureVisible(previewBtn);
    await tester.tap(previewBtn);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('perforce_preview_candidates')), findsOneWidget);
    expect(find.text('#17 (CL 12345)'), findsOneWidget);

    final saveBtn = find.byKey(const Key('perforce_save_button'));
    await tester.ensureVisible(saveBtn);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    final saveCall = rpc.calls.firstWhere(
      (c) => c.$1 == 'perforce.save_package',
    );
    expect(saveCall.$2['source_id'], 'perforce:studio');
    expect(saveCall.$2['depot_path'], '//depot/main/app.exe');
    expect(saveCall.$2['add_to_world'], isTrue);
  });

  testWidgets('PerforceAddPackagePage shows empty state when no instances exist', (
    tester,
  ) async {
    final rpc = _RecordingRpc();
    await tester.pumpWidget(
      _wrapApp(
        PerforceAddPackagePage(
          credentialsClient: CredentialsRpcClient(rpc),
          perforceClient: PerforceRpcClient(rpc),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('perforce_no_instances_notice')), findsOneWidget);
  });
}
