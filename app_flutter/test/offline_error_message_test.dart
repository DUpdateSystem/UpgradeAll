import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/shared/ui_labels.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final zh = lookupAppLocalizations(const Locale('zh'));

  test('browser offline fetch failures show a friendly localized message', () {
    const raw = <String>[
      'Cannot reach server: TypeError: Failed to fetch',
      'GetterRpcException(-32603): Cannot reach server: TypeError: Failed to fetch',
      'ClientException: Failed to fetch, uri=http://127.0.0.1/rpc',
      'ClientException with SocketException: Connection refused',
    ];
    for (final message in raw) {
      expect(userFacingDetail(en, message), en.serverUnreachable, reason: message);
      expect(userFacingDetail(zh, message), zh.serverUnreachable, reason: message);
      expect(userFacingDetail(en, message), isNot(contains('TypeError')));
      expect(userFacingDetail(zh, message), isNot(contains('Failed to fetch')));
    }
    expect(en.serverUnreachable, isNot(zh.serverUnreachable));
  });

  test('ordinary messages are unchanged', () {
    expect(userFacingDetail(en, 'Server returned HTTP 500.'), 'Server returned HTTP 500.');
  });
}
