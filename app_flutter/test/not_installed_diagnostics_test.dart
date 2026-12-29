import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/shared/package_display.dart';

AppSummary app(String status, List<GetterDiagnostic> diagnostics) => AppSummary(
  id: 'android/github/FossifyOrg/Notes/org.fossify.notes',
  name: 'Notes',
  installedVersion: null,
  latestVersion: '1.7.0',
  hasFreeNetworkWarning: false,
  updateStatus: status,
  diagnostics: diagnostics,
);

const missingInventory = GetterDiagnostic(
  code: 'startup.installed_inventory_missing',
  message: 'No matching installed inventory item was supplied',
);
const evalFailed = GetterDiagnostic(
  code: 'startup.package_eval_failed',
  message: 'evaluation failed',
);

void main() {
  test(
    'not-installed apps do not surface the missing inventory diagnostic',
    () {
      expect(
        visibleAppDiagnostics(app('not_installed', [missingInventory])),
        isEmpty,
      );
    },
  );

  test('other diagnostics on not-installed apps are kept', () {
    expect(
      visibleAppDiagnostics(
        app('not_installed', [missingInventory, evalFailed]),
      ),
      [evalFailed],
    );
  });

  test('installed apps keep the missing inventory diagnostic', () {
    expect(visibleAppDiagnostics(app('up_to_date', [missingInventory])), [
      missingInventory,
    ]);
  });
}
