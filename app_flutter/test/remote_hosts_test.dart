import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/data/remote_hosts_rpc.dart';
import 'package:upgradeall/features/remote/remote_hosts_page.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';

class _FakeRpc implements GetterRpcClient {
  final List<Map<String, Object?>> hosts = <Map<String, Object?>>[];
  final List<String> calls = <String>[];
  Map<String, Object?>? lastRunParams;

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    calls.add(method);
    switch (method) {
      case 'remote.hosts.list':
        return <String, Object?>{'hosts': hosts};
      case 'remote.hosts.upsert':
        final saved = Map<String, Object?>.from(params);
        saved['id'] = (saved['id'] as String?)?.isNotEmpty == true
            ? saved['id']
            : 'host_${hosts.length + 1}';
        saved['label'] ??= saved['host'];
        hosts.add(saved);
        return <String, Object?>{'host': saved};
      case 'remote.hosts.delete':
        hosts.removeWhere((h) => h['id'] == params['id']);
        return <String, Object?>{'removed': true};
      case 'credentials.list':
        return <String, Object?>{
          'credentials': <Object?>[
            <String, Object?>{
              'id': 'cred_1',
              'kind': 'ssh_key',
              'label': 'Laptop key',
              'source_ids': <String>['all'],
              'secret_refs': <String, Object?>{},
            },
          ],
          'priorities': <String, Object?>{},
        };
      case 'remote.ssh.check':
        lastRunParams = params;
        return <String, Object?>{
          'platform': <String, Object?>{
            'target': <String, Object?>{'os': 'linux', 'arch': 'aarch64'},
            'shell': 'posix',
          },
          'staged_path': '/home/pi/.cache/upa/getter/0.1.0/linux-aarch64/getter',
          'reused_staged': false,
          'remote_exit_code': 0,
          'output': <String, Object?>{
            'ok': true,
            'command': (params['args'] as List).join(' '),
            'data': <String, Object?>{'apps': <Object?>[]},
          },
        };
    }
    throw GetterRpcException(code: -32601, message: 'method not found: $method');
  }
}

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

void main() {
  test('remote operation arguments map to getter commands', () {
    expect(RemoteOperation.check.args(''), <String>['app', 'list']);
    expect(RemoteOperation.deps.args('app-misc/foo'), <String>[
      'deps',
      'app-misc/foo',
    ]);
    expect(RemoteOperation.depclean.args(''), <String>['depclean']);
    expect(RemoteOperation.install.args('app-misc/foo'), <String>[
      'app',
      'install',
      'app-misc/foo',
    ]);
  });

  testWidgets('adds a remote host with a custom shell command', (tester) async {
    final rpc = _FakeRpc();
    await tester.pumpWidget(_app(RemoteHostsPage(client: RemoteHostsRpcClient(rpc))));
    await tester.pumpAndSettle();
    expect(find.text('No remote hosts yet'), findsOneWidget);

    await tester.tap(find.byKey(const Key('remote_host_add')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('remote_host_host_field')),
      'pi.local',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Custom remote shell command'),
      'tailscale ssh pi@pi.local',
    );
    await tester.tap(find.byKey(const Key('remote_host_save')));
    await tester.pumpAndSettle();

    expect(rpc.hosts.single['host'], 'pi.local');
    expect(rpc.hosts.single['shell_command'], <String>[
      'tailscale',
      'ssh',
      'pi@pi.local',
    ]);
    expect(find.byKey(const Key('remote_host_host_1')), findsOneWidget);
  });

  testWidgets('runs remote dependency check and shows JSON result', (
    tester,
  ) async {
    final rpc = _FakeRpc();
    rpc.hosts.add(<String, Object?>{
      'id': 'host_1',
      'label': 'Pi',
      'host': 'pi.local',
    });
    await tester.pumpWidget(_app(RemoteHostsPage(client: RemoteHostsRpcClient(rpc))));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('remote_host_host_1')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('remote_custom_args_field')),
      'deps app-misc/foo',
    );
    await tester.tap(find.byKey(const Key('remote_run_button')));
    await tester.pumpAndSettle();

    expect(rpc.lastRunParams?['host_id'], 'host_1');
    expect(rpc.lastRunParams?['args'], <String>['deps', 'app-misc/foo']);
    expect(find.byKey(const Key('remote_result_text')), findsOneWidget);
    expect(find.textContaining('linux/aarch64'), findsOneWidget);
    expect(find.textContaining('deps app-misc/foo'), findsWidgets);
  });
}
