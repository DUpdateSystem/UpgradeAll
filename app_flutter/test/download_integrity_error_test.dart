import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/data/task_install.dart';
import 'package:upgradeall/features/tasks/tasks_page.dart';
import 'package:upgradeall/l10n/gen/app_localizations_en.dart';
import 'package:upgradeall/l10n/gen/app_localizations_zh.dart';
import 'package:upgradeall/shared/ui_labels.dart';

void main() {
  test('download.integrity_failed maps to localized message and rejected code', () {
    final en = AppLocalizationsEn();
    final zh = AppLocalizationsZh();

    expect(isRejectedArtifactCode('download.integrity_failed'), isTrue);
    expect(
      appDiagnosticText(
        en,
        code: 'download.integrity_failed',
        message: 'download integrity verification failed: SHA-256 digest mismatch',
      ),
      en.diagDownloadIntegrityFailed,
    );
    expect(
      appDiagnosticText(
        zh,
        code: 'download.integrity_failed',
        message: 'download integrity verification failed: HTML page',
      ),
      zh.diagDownloadIntegrityFailed,
    );
    expect(
      describeInstallErrorCode('download.integrity_failed', l10n: en),
      en.diagDownloadIntegrityFailed,
    );
    expect(
      describeInstallErrorCode('download.integrity_failed', l10n: zh),
      zh.diagDownloadIntegrityFailed,
    );
  });
}
