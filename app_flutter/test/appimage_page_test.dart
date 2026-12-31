import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/data/appimage_rpc.dart';
import 'package:upgradeall/data/getter_rpc.dart';
import 'package:upgradeall/features/sources/appimage_page.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';

class _Rpc implements GetterRpcClient {
  final List<(String, Map<String, Object?>)> calls =
      <(String, Map<String, Object?>)>[];
  final List<Map<String, Object?>> tracked = <Map<String, Object?>>[];

  Map<String, Object?> _entry(String path, {String version = '1.0.0'}) =>
      <String, Object?>{
        'path': path,
        'file_name': path.split('/').last,
        'name': 'Demo App',
        'version': version,
        'version_source': 'desktop_entry',
        'architecture': 'x86_64',
        'binding': <String, Object?>{
          'kind': 'github',
          'owner': 'o',
          'repo': 'r',
        },
      };

  @override
  Future<Object?> jsonRpc(
    String method, [
    Map<String, Object?> params = const <String, Object?>{},
  ]) async {
    calls.add((method, params));
    switch (method) {
      case 'appimage.list':
        return <String, Object?>{'appimages': tracked};
      case 'appimage.scan':
        return <String, Object?>{
          'dirs': <String>['/home/u/Applications'],
          'appimages': <Object?>[
            <String, Object?>{
              ..._entry('/home/u/Applications/Found.AppImage'),
              'tracked': tracked.any(
                (t) => t['path'] == '/home/u/Applications/Found.AppImage',
              ),
            },
          ],
        };
      case 'appimage.add':
        final entry = _entry(params['path']! as String);
        tracked.add(entry);
        return <String, Object?>{'appimage': entry};
      case 'appimage.check':
        return <String, Object?>{
          'results': <Object?>[
            for (final t in tracked)
              <String, Object?>{
                'path': t['path'],
                'status': 'update_available',
                'current_version': '1.0.0',
                'latest_version': '2.0.0',
                'directory_writable': true,
              },
          ],
        };
    }
    return <String, Object?>{};
  }
}

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

void main() {
  testWidgets('scan results can be added and checked', (tester) async {
    final rpc = _Rpc();
    await tester.pumpWidget(
      _app(AppImagePage(client: AppImageRpcClient(rpc))),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const Key('appimage_found_/home/u/Applications/Found.AppImage')),
      findsOneWidget,
    );
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(
      rpc.calls.any(
        (c) =>
            c.$1 == 'appimage.add' &&
            c.$2['path'] == '/home/u/Applications/Found.AppImage',
      ),
      isTrue,
    );
    expect(
      find.byKey(
        const Key('appimage_tracked_/home/u/Applications/Found.AppImage'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('appimage_check_all')));
    await tester.pumpAndSettle();
    expect(find.text('Update available: 2.0.0'), findsOneWidget);
  });

  testWidgets('Add AppImage uses the system picker and appimage.add', (
    tester,
  ) async {
    final rpc = _Rpc();
    await tester.pumpWidget(
      _app(
        AppImagePage(
          client: AppImageRpcClient(rpc),
          pickFile: (label) async => '/opt/elsewhere/Picked.AppImage',
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('appimage_add_file')));
    await tester.pumpAndSettle();
    expect(
      rpc.calls.any(
        (c) =>
            c.$1 == 'appimage.add' &&
            c.$2['path'] == '/opt/elsewhere/Picked.AppImage',
      ),
      isTrue,
    );
  });
}
