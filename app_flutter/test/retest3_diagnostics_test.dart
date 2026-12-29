import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/getter_adapter.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/shared/package_display.dart';
import 'package:upgradeall/shared/ui_labels.dart';

RuntimeTaskSnapshot _task(String status, String phase) => RuntimeTaskSnapshot(
  taskId: 'task-1',
  packageId: 'android/github/ekibun/QrCodeScanner/com.inklin.qrcodescanner',
  status: status,
  phase: RuntimeTaskPhase(category: phase, reason: null),
  progress: null,
  capabilities: const RuntimeTaskCapabilities(
    cancel: true,
    pause: false,
    resume: false,
    retry: false,
  ),
  currentDiagnostic: null,
  downloadedFile: const RuntimeDownloadedFile(
    fileName: 'app-release.apk',
    localPath: '/tmp/app-release.apk',
    sizeBytes: 285164,
    sha256: 'abc',
  ),
  updatedAt: 1,
);

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final zh = lookupAppLocalizations(const Locale('zh'));

  const rawMiss =
      'package evaluation failed: Lua runtime error in '
      '/data/user/0/net.xzos.upgradeall.debug/files/getter/repo/x/9999.lua: '
      "provider cache operation failed: provider cache-only miss for 'github:x' "
      '(github)\nstack traceback:\n\t[C]: in ?';

  test('cache-only miss before the first check reads as not checked yet', () {
    expect(
      appDiagnosticText(
        en,
        code: 'startup.provider_cache_miss',
        message: 'Not checked yet',
      ),
      'Not checked yet',
    );
    // Older getter builds still send the raw miss with a traceback.
    expect(
      appDiagnosticText(
        en,
        code: 'startup.package_eval_failed',
        message: rawMiss,
      ),
      'Not checked yet',
    );
    expect(
      appDiagnosticText(
        zh,
        code: 'startup.provider_cache_miss',
        message: 'Not checked yet',
      ),
      '尚未检查更新',
    );
  });

  test('raw internal errors and tracebacks are not shown verbatim', () {
    const raw =
        'package evaluation failed: Lua runtime error in /data/x/9999.lua: could not read release\n'
        'stack traceback:\n\t[C]: in ?';
    final text = appDiagnosticText(
      en,
      code: 'startup.package_eval_failed',
      message: raw,
    );
    expect(text, 'could not read release');
    expect(text.contains('traceback'), isFalse);
    expect(
      startupDiagnosticText(
        en,
        const GetterDiagnostic(
          code: 'startup.package_eval_failed',
          message: raw,
        ),
      ),
      'could not read release',
    );
  });

  test('routine startup migrations are not startup problems', () {
    const diagnostics = <GetterDiagnostic>[
      GetterDiagnostic(
        code: 'storage.main_migrations_applied',
        message: 'Main storage schema migrations were applied',
      ),
      GetterDiagnostic(
        code: 'storage.cache_migrations_applied',
        message: 'Cache storage schema migrations were applied',
      ),
      GetterDiagnostic(
        code: 'storage.text_state_migrated',
        message: 'Migrated user state from main.db to Portage-style text state',
      ),
    ];
    expect(startupProblemDiagnostics(diagnostics), isEmpty);
    expect(
      startupProblemDiagnostics(<GetterDiagnostic>[
        ...diagnostics,
        const GetterDiagnostic(code: 'startup.repo_sync_failed', message: 'x'),
      ]).map((d) => d.code),
      <String>['startup.repo_sync_failed'],
    );
  });

  test('download waiting for install confirmation is not "Downloading"', () {
    final waiting = runtimeTaskSubtitle(_task('running', 'waiting_user'), en);
    expect(waiting.startsWith('Confirm install'), isTrue, reason: waiting);
    expect(waiting.contains('Downloading'), isFalse, reason: waiting);
    final downloading = runtimeTaskSubtitle(_task('running', 'download'), en);
    expect(downloading.startsWith('Downloading'), isTrue, reason: downloading);
  });

  test('getter lifecycle text is hidden from the summary card', () {
    expect(getterLifecycleStatusText(en, 'Getter initialized'), isEmpty);
    expect(
      getterLifecycleStatusText(en, 'Getter already initialized'),
      isEmpty,
    );
    expect(getterLifecycleStatusText(en, en.loading), en.loading);
    expect(en.summaryNoTrackedApps, 'No apps tracked yet');
    expect(zh.summaryNoTrackedApps, '还没有跟踪任何应用');
  });
}
