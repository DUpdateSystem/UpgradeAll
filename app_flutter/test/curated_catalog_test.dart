import 'package:flutter_test/flutter_test.dart';
import 'package:upgradeall/data/repository_catalog.dart';
import 'package:upgradeall/features/discover/discover_page.dart';
import 'package:upgradeall/l10n/gen/app_localizations.dart';
import 'package:upgradeall/l10n/gen/app_localizations_en.dart';
import 'package:upgradeall/l10n/gen/app_localizations_zh.dart';

RepositoryPackageEntry _entry(
  String packageId,
  String displayName,
  List<String> platforms,
) => RepositoryPackageEntry(
  repositoryId: 'curated',
  packageId: packageId,
  displayName: displayName,
  type: 'generic',
  platforms: platforms,
);

void main() {
  const platforms = <String>['linux', 'macos', 'windows'];
  final strata = _entry('generic/github/Niko1221/Strata', 'Strata', platforms);
  final pi = _entry('generic/github/earendil-works/pi', 'Pi', platforms);
  final nodejs = _entry('generic/nodejs', 'Node.js', platforms);

  test('curated cross-platform packages use the curated Discover category', () {
    for (final entry in <RepositoryPackageEntry>[strata, pi, nodejs]) {
      expect(entry.category, 'curated');
      expect(entry.platforms, platforms);
      expect(entry.isMagiskModule, isFalse);
    }
    expect(kDiscoverCategoryOrder, contains('curated'));
  });

  test('curated packages match search by name, id, and platform tag', () {
    expect(strata.matches('strata'), isTrue);
    expect(pi.matches('pi-agent') || pi.matches('earendil'), isTrue);
    expect(nodejs.matches('node'), isTrue);
    expect(pi.matches('windows'), isTrue);
    expect(pi.matches('curated'), isTrue);
  });

  test('curated category label is localized', () {
    final AppLocalizations en = AppLocalizationsEn();
    final AppLocalizations zh = AppLocalizationsZh();
    expect(discoverCategoryLabel('curated', en), 'Curated');
    expect(discoverCategoryLabel('curated', zh), '精选');
  });

  test('android packages keep their provider category', () {
    const android = RepositoryPackageEntry(
      repositoryId: 'upgradeall-official',
      packageId: 'android/github/TeamNewPipe/NewPipe',
      displayName: 'NewPipe',
      type: 'android:app',
    );
    expect(android.category, 'github');
  });
}
