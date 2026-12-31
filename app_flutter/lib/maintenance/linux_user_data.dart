import 'desktop_storage.dart';

/// Deletes UpgradeAll's XDG data, config and cache directories.
Future<void> deleteLinuxUserData([DesktopStoragePaths? paths]) async {
  final resolved = paths ?? DesktopStoragePaths.resolve(os: DesktopOs.linux);
  for (final entry in resolved.userDataEntries) {
    await deletePathIfExists(entry);
  }
}
