// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'UpgradeAll';

  @override
  String get navUpdates => 'Updates';

  @override
  String get navLibrary => 'Library';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navSources => 'Sources';

  @override
  String get settings => 'Settings';

  @override
  String get addPackage => 'Add app';

  @override
  String updatesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count updates available',
      one: '1 update available',
      zero: 'All apps are up to date',
    );
    return '$_temp0';
  }

  @override
  String get updateAll => 'Update all';

  @override
  String updateSelected(int count) {
    return 'Update ($count)';
  }

  @override
  String get selectPackages => 'Select apps';

  @override
  String get selectAll => 'Select all';

  @override
  String get cancelSelection => 'Cancel selection';

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selected',
      zero: 'Select apps',
    );
    return '$_temp0';
  }

  @override
  String get needsPermissions => 'Needs permissions';

  @override
  String get needsPermissionsBody =>
      'Update all skips these. Check them to include them.';

  @override
  String permissionNew(String names) {
    return 'New permissions: $names';
  }

  @override
  String get freeNetworkPermission => 'Internet access for app scripts';

  @override
  String get autoSelected => 'Auto-selected by Update all';

  @override
  String get checking => 'Checking…';

  @override
  String get queued => 'Queued';

  @override
  String get downloading => 'Downloading';

  @override
  String get installing => 'Installing';

  @override
  String get waitingUser => 'Confirm install';

  @override
  String get done => 'Done';

  @override
  String get failed => 'Failed';

  @override
  String get cancelled => 'Cancelled';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String progressBytes(String current, String total) {
    return '$current / $total';
  }

  @override
  String get checkForUpdates => 'Check for updates';

  @override
  String get sectionAvailable => 'Available updates';

  @override
  String get sectionPinned => 'Pinned';

  @override
  String get sectionAttention => 'Needs attention';

  @override
  String get sectionUpToDate => 'Up to date';

  @override
  String summaryNotInstalled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count packages not installed',
      one: '1 package not installed',
    );
    return '$_temp0';
  }

  @override
  String get updateStatusUnknown => 'Status unknown';

  @override
  String summaryUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count packages with unknown status',
      one: '1 package with unknown status',
    );
    return '$_temp0';
  }

  @override
  String showUpToDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count up-to-date packages',
      one: 'Show 1 up-to-date package',
    );
    return '$_temp0';
  }

  @override
  String get getterUnavailable => 'Could not load your app list';

  @override
  String get startupDiagnostics => 'Startup problems';

  @override
  String get setUpInstalledApps => 'Set up installed apps';

  @override
  String get setUpInstalledAppsBody =>
      'Choose installed apps for UpgradeAll to track';

  @override
  String get importLegacy => 'Import from UpgradeAll 0.x';

  @override
  String get importLegacyBody =>
      'Restore tracked apps and review migration reports';

  @override
  String get legacyRecoveryNote =>
      'Your old database and preferences are still on this device. Review source permissions, sign in again and re-enter your WebDAV password. Automatic installation and custom download settings were not migrated.';

  @override
  String get searchPackages => 'Search apps';

  @override
  String get filterAll => 'All';

  @override
  String get filterUpdates => 'Updates';

  @override
  String get filterPinned => 'Pinned';

  @override
  String get filterNetwork => 'Network';

  @override
  String get filterNotInstalled => 'Not installed';

  @override
  String get platformFilter => 'Platform';

  @override
  String get platformOther => 'Other';

  @override
  String get localDevice => 'This device';

  @override
  String get remoteDeviceOffline => 'Offline';

  @override
  String get libraryEmpty => 'No apps match';

  @override
  String get libraryEmptyBody =>
      'Discover apps from stores or code repositories to track updates.';

  @override
  String installedVersionLine(String installed, String latest) {
    return '$installed installed • $latest available';
  }

  @override
  String upToDateLine(String installed) {
    return '$installed installed • up to date';
  }

  @override
  String noCandidatesLine(String installed) {
    return '$installed installed • no newer version found';
  }

  @override
  String get notInstalledLine => 'Not installed';

  @override
  String get versionUnknown => 'unknown';

  @override
  String get statusAvailable => 'Update available';

  @override
  String get statusUpToDate => 'Up to date';

  @override
  String get statusNoCandidates => 'No newer version found';

  @override
  String get statusNotInstalled => 'Not installed';

  @override
  String pinnedTo(String version) {
    return 'Pinned to $version';
  }

  @override
  String get installedLabel => 'Installed';

  @override
  String get latestLabel => 'Latest';

  @override
  String get packageIdLabel => 'App package name';

  @override
  String get detailChangelog => 'What\'s new';

  @override
  String get detailVersions => 'Versions';

  @override
  String get detailSources => 'Sources';

  @override
  String get detailDiagnostics => 'Things to check';

  @override
  String get detailSecurity => 'Security advisories';

  @override
  String get noAdvisories => 'No known advisories for the installed version';

  @override
  String get networkAccessRequired => 'Network access required';

  @override
  String get update => 'Update';

  @override
  String get checkUpdate => 'Check update';

  @override
  String get pinVersion => 'Pin version';

  @override
  String get unpinVersion => 'Unpin';

  @override
  String get pinDialogTitle => 'Pin to a version';

  @override
  String get pinDialogBody =>
      'UpgradeAll will not suggest versions newer than the one you pin.';

  @override
  String noUpdateTask(String status) {
    return 'No update is needed right now.';
  }

  @override
  String get selectPackage => 'Select an app to see details';

  @override
  String get tasksEmpty => 'No tasks';

  @override
  String get tasksEmptyBody =>
      'Downloads and installs started from Updates appear here.';

  @override
  String get tasksUnavailable => 'Tasks are not available right now';

  @override
  String get tasksActive => 'Active';

  @override
  String get tasksFinished => 'Finished';

  @override
  String get cancel => 'Cancel';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get retry => 'Retry';

  @override
  String get clearFinished => 'Clear finished';

  @override
  String get sourcesRepositories => 'App sources';

  @override
  String get sourcesRepositoriesBody =>
      'When the same app comes from several sources, the source listed higher wins.';

  @override
  String priority(int value) {
    return 'Priority $value';
  }

  @override
  String get sourcesProviders => 'Source types';

  @override
  String get sourcesProvidersBody =>
      'The kinds of websites and services UpgradeAll can check for updates.';

  @override
  String get sourcesGenerate => 'Add apps automatically';

  @override
  String get sourcesGenerateBody =>
      'Scan installed apps, F-Droid or GitHub and add them';

  @override
  String get repositoryLocal => 'Added on this device';

  @override
  String get repositoryOfficial => 'Official app catalog';

  @override
  String get repositoryAutogen => 'Generated from your device';

  @override
  String get repositoryOther => 'Other source';

  @override
  String get loading => 'Loading…';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get themeMode => 'Theme';

  @override
  String get themeSystem => 'Follow system';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get dynamicColor => 'Dynamic color';

  @override
  String get dynamicColorBody =>
      'Use wallpaper colors (Material You) when the platform provides them';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Follow system';

  @override
  String get settingsUpdates => 'Updates';

  @override
  String get backgroundChecks => 'Background checks';

  @override
  String get backgroundChecksBody =>
      'Periodically check tracked apps for updates.';

  @override
  String get notifyUpdates => 'Notify about updates';

  @override
  String get settingsData => 'Data & migration';

  @override
  String get nodeIdTitle => 'This device’s node ID';

  @override
  String get nodeIdEdit => 'View or change the UUID for this device';

  @override
  String get nodeIdRandom => 'Generate random ID';

  @override
  String get nodeIdConfirm => 'Confirm';

  @override
  String get nodeIdInvalid => 'Enter a valid UUIDv4 or generate a random ID.';

  @override
  String get nodeIdUnavailable =>
      'Could not read the current ID. Confirm a new ID to replace it.';

  @override
  String get nodeIdError => 'The node ID operation failed. Try again.';

  @override
  String get nodeIdSaved => 'Node ID saved.';

  @override
  String get backupNodeIdNote =>
      'Backups include this device’s node ID. Restoring the ID is optional.';

  @override
  String get restoreNodeId => 'Restore node ID?';

  @override
  String get restoreNodeIdHelp => 'When should I restore the ID?';

  @override
  String get restoreNodeIdUse =>
      'Restore the ID only if you are replacing the old device or restoring it from a backup.';

  @override
  String get nodeIdWarning =>
      'Do not use the same ID on two devices. This can cause unpredictable behavior.';

  @override
  String get restoreBackupTitle => 'Restore backup?';

  @override
  String get restoreBackupAction => 'Restore';

  @override
  String get restoreBackupBody =>
      'Matching Getter configuration files will be overwritten. Files not in the backup will be kept.';

  @override
  String restoreBackupFiles(int count) {
    return '$count files';
  }

  @override
  String get logs => 'Logs';

  @override
  String get logsEmpty => 'No logs yet';

  @override
  String get settingsAbout => 'About';

  @override
  String get aboutBody => 'Keeps your apps up to date, like an app store does.';

  @override
  String get previewBadge => 'Preview';

  @override
  String get addPackageInputLabel => 'Link or app package name';

  @override
  String get addPackageInputHint =>
      'https://github.com/owner/repo · android/app/org.fdroid.fdroid';

  @override
  String addPackageDetected(String provider) {
    return 'Recognized source: $provider';
  }

  @override
  String get addPackageUnknown => 'No source recognizes this';

  @override
  String get addPackageContinue => 'Continue';

  @override
  String get addPackageOtherWays => 'Other ways to add';

  @override
  String get addScanInstalled => 'Scan installed apps';

  @override
  String get addScanInstalledBody =>
      'Match apps on this device against F-Droid and other catalogs';

  @override
  String get addFromGithub => 'From a GitHub repository';

  @override
  String get addFromGithubBody => 'Track releases of owner/repo';

  @override
  String get devices => 'Devices';

  @override
  String get devicesBody =>
      'Saving an address does not connect to the device. Removing an address keeps the pairing.';

  @override
  String get addDevice => 'Add device';

  @override
  String get deviceInventory => 'Saved inventory';

  @override
  String get deviceInventoryUnknown =>
      'No inventory has been saved for this device.';

  @override
  String get deviceInventoryEmpty => 'The saved inventory is empty.';

  @override
  String get deviceInventoryError => 'Could not read the saved inventory.';

  @override
  String get deviceInventoryStale => 'This local copy may be out of date.';

  @override
  String deviceInventoryCaptured(String time, int revision) {
    return 'Captured $time · Revision $revision';
  }

  @override
  String deviceInventoryVersions(String installed, String latest) {
    return 'Installed: $installed · Latest: $latest';
  }

  @override
  String deviceInventoryEffective(String version) {
    return 'Effective installed version: $version';
  }

  @override
  String get deviceUnpair => 'Unpair';

  @override
  String get deviceUnpairWarning =>
      'This device will revoke the other device’s access and end the inventory subscription. Saved addresses are removed by default.';

  @override
  String get deviceUnpairKeepAddresses => 'Keep addresses as pending devices';

  @override
  String get deviceSubscription => 'Inventory subscription';

  @override
  String get deviceSubscriptionHint =>
      'Subscribe on this device to request the paired device’s inventory. The other device must allow access separately. Unsubscribing keeps any copy already here.';

  @override
  String get deviceSubscribed => 'Subscribed';

  @override
  String get deviceNotSubscribed => 'Not subscribed';

  @override
  String get deviceSubscribe => 'Subscribe';

  @override
  String get deviceUnsubscribe => 'Unsubscribe';

  @override
  String get deviceSubscriptionError =>
      'Could not confirm the subscription status. Reopen the subscription to check it.';

  @override
  String get devicePermissions => 'Device permissions';

  @override
  String get devicePermissionsHint =>
      'Choose what the paired device can do here. Clear all permissions to keep it paired without access.';

  @override
  String get devicePermissionsSaveError =>
      'Could not confirm the change. Reopen device permissions to check the current settings.';

  @override
  String get peerReconcileTitle => 'Inventory check interval';

  @override
  String get peerReconcileHint =>
      'Check subscribed inventories on connected devices. This setting does not start a connection.';

  @override
  String get peerReconcileSeconds => 'Interval in seconds';

  @override
  String get peerReconcileOff =>
      'Enter 0 to turn off periodic checks. Checks on connection and change notifications stay enabled.';

  @override
  String get peerReconcileInvalid =>
      'Enter a whole number from 0 to 4294967295.';

  @override
  String get peerReconcileError =>
      'Could not confirm the interval. Reopen this setting to check the saved value.';

  @override
  String get pairingDefaults => 'Default pairing permissions';

  @override
  String get pairingSelection => 'Verify device and permissions';

  @override
  String get pairingDefaultsHint =>
      'Choose which permissions start checked for new devices. Existing permissions won’t change.';

  @override
  String get pairingSelectionHint =>
      'Compare both fingerprints with the other device. Select what the other device may do on this one.';

  @override
  String get pairingLocalFingerprint => 'This device · SHA-256';

  @override
  String get pairingPeerFingerprint => 'Other device · SHA-256';

  @override
  String get pairingScan => 'Scan QR code';

  @override
  String get pairingScanMatch =>
      'Peer fingerprint matches. Check your fingerprint on the other device too.';

  @override
  String get pairingScanMismatch =>
      'This code does not match the other device’s fingerprint. Do not pair if the fingerprints differ.';

  @override
  String get pairingScanUnavailable =>
      'No scan result. Check manually or try again.';

  @override
  String get pairingVerified =>
      'I checked both fingerprints on the other device.';

  @override
  String get pairingInventory => 'Read this device’s app list';

  @override
  String get pairingCache => 'Cache shared data';

  @override
  String get pairingForward =>
      'Forward (compatibility only, not required for routing)';

  @override
  String get pairingControl => 'Request remote actions';

  @override
  String get pairingContinue => 'Confirm pairing';

  @override
  String get pairingLoadError => 'Could not load pairing permissions.';

  @override
  String get pairingSaveError => 'Could not save default permissions.';

  @override
  String get deviceName => 'Device name';

  @override
  String get deviceAddress => 'Address (host:port)';

  @override
  String get devicePair => 'Pair';

  @override
  String get deviceSaveLater => 'Save for later';

  @override
  String get editDevice => 'Edit device';

  @override
  String get devicePending => 'Unavailable · Pairing pending';

  @override
  String get devicePaired => 'Paired · Connection unknown';

  @override
  String get removeDeviceAddress => 'Remove address and keep pairing';

  @override
  String get devicePairError =>
      'Pairing is unavailable. Nothing was saved. Choose Save for later to keep just the address.';

  @override
  String get peerUnreachable =>
      'Could not reach the device. Nothing was saved. Choose Save for later to keep just the address.';

  @override
  String get deviceIdentityMismatch =>
      'The device identity does not match. Check the device and its key.';

  @override
  String get deviceBindingMismatch =>
      'Pairing records differ. Check both fingerprints again on both devices.';

  @override
  String get deviceUnconfirmed =>
      'Pairing was not confirmed. Check both devices before retrying.';

  @override
  String get deviceInvalid => 'Check the device name and address (host:port).';

  @override
  String get deviceLoadError => 'Could not load the device list.';

  @override
  String get deviceSaveError => 'Could not save device changes.';

  @override
  String get deviceRpcUrl => 'Device address';

  @override
  String get localEndpoint => 'On this device';

  @override
  String get removeDevice => 'Remove device';

  @override
  String get add => 'Add';

  @override
  String deviceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count devices',
      one: '1 device',
    );
    return '$_temp0';
  }

  @override
  String get grantAll => 'Grant all';

  @override
  String get grantAllPending => 'Grant all pending';

  @override
  String get authorizeAndUpdate => 'Authorize and update';

  @override
  String get grantConfirmTitle => 'Grant these permissions?';

  @override
  String get grantConfirmBody =>
      'Nothing is granted until you confirm. Built-in sources are not pre-authorized.';

  @override
  String get permissionGranted => 'Granted';

  @override
  String get permissionPending => 'Pending';

  @override
  String revokePermission(String name) {
    return 'Revoke $name';
  }

  @override
  String get grantBuiltinSources => 'Grant built-in sources';

  @override
  String get builtinSourcesBody =>
      'GitHub and F-Droid need the same permission grant as any other source. They are not pre-authorized.';

  @override
  String get sourceRequestedPermissions => 'Requested permissions';

  @override
  String get sourceKindBuiltin => 'Built-in';

  @override
  String get sourceKindExtra => 'Extra';

  @override
  String get settingsConfiguration => 'Advanced settings & scripts';

  @override
  String get configurationTitle => 'Advanced settings';

  @override
  String get configurationBody =>
      'Update channels, download settings, app lists and custom scripts.';

  @override
  String get configRpcUnavailableTitle => 'Settings are unavailable';

  @override
  String get configRpcUnavailableBody =>
      'Connect to a running UpgradeAll service to change settings, manage scripts or sync sources.';

  @override
  String get configModeSimple => 'Simple';

  @override
  String get configModeAdvanced => 'Advanced';

  @override
  String get configReadonly => 'Read-only';

  @override
  String get configAdvancedCardTitle => 'Advanced editing';

  @override
  String configAdvancedCardBody(String path) {
    return '$path has been customized by hand, so the simple controls are hidden to keep your changes intact.';
  }

  @override
  String get configOpenRawFile => 'Open in editor';

  @override
  String get configOpenFile => 'Open file';

  @override
  String get configConflictBanner =>
      'This file was changed somewhere else. Reload it before saving.';

  @override
  String get configReload => 'Reload';

  @override
  String get configSave => 'Save';

  @override
  String configSaved(String path) {
    return 'Saved $path';
  }

  @override
  String get configRawEditorSlice2bNote =>
      'Plain-text editor that warns you if the file changed elsewhere.';

  @override
  String get configValidationErrors => 'Problems found';

  @override
  String get configMakeConfSection => 'General update settings';

  @override
  String get configFilesSection => 'Settings files';

  @override
  String get configAcceptKeywords => 'Update channels';

  @override
  String get configFeatures => 'Extra options';

  @override
  String get configFeatureLocked => 'Always on';

  @override
  String get configMakeOpts => 'Parallel downloads and builds';

  @override
  String configMakeOptsOutOfRange(String raw, int max) {
    return 'Current value $raw exceeds slider max $max and is preserved untouched until you change it.';
  }

  @override
  String configMakeOptsCurrent(String raw) {
    return 'Current: $raw';
  }

  @override
  String get configMirrors => 'Download mirrors';

  @override
  String get configAddMirror => 'Add mirror URL';

  @override
  String get configProxySection => 'Proxy';

  @override
  String get configHttpProxy => 'HTTP proxy';

  @override
  String get configHttpsProxy => 'HTTPS proxy';

  @override
  String get configSaveProxy => 'Save proxy';

  @override
  String get configHooksTitle => 'Custom scripts';

  @override
  String get configHooksBody =>
      'Scripts that run automatically at certain moments, such as after syncing sources or installing an app. You can turn whole files or single steps on and off.';

  @override
  String get configHooksExposedPhases => 'Moments when scripts can run';

  @override
  String get configHooksEmpty => 'No custom scripts yet.';

  @override
  String get configHooksFileEnabled => 'File enabled';

  @override
  String get configHooksFileHidden => 'Turned off';

  @override
  String get configHooksMayAbort => 'Can stop the operation';

  @override
  String get configEntriesEmpty => 'Nothing here yet.';

  @override
  String get configAddAtom => 'Add app';

  @override
  String get configAddSet => 'Add set';

  @override
  String get configSetName => 'Set name';

  @override
  String get configAtomLabel =>
      'App package name (e.g. android/app/org.example)';

  @override
  String get configTags => 'Tags';

  @override
  String get configAddTag => 'Add tag';

  @override
  String get configTagFavorite => 'Favorite';

  @override
  String get configNotes => 'Notes';

  @override
  String get configEditNote => 'Edit note';

  @override
  String get configNoteHint => 'Leave empty to remove the note';

  @override
  String configEntryVersion(String version) {
    return 'Version: $version';
  }

  @override
  String configEntryPinned(String version) {
    return 'Pinned: $version';
  }

  @override
  String get configMaskNotice =>
      'Ignored apps are skipped when checking for updates. This is separate from pinning a version.';

  @override
  String get configWorld => 'Tracked apps';

  @override
  String get configWorldSets => 'App groups';

  @override
  String get configWorldSetsHint => 'Named groups of tracked apps.';

  @override
  String get configRepoSync => 'Sync sources';

  @override
  String get configRepoSyncRunning => 'Syncing sources…';

  @override
  String configRepoSyncDone(int synced, int skipped, int failed) {
    return 'Synced $synced · Skipped $skipped · Failed $failed';
  }

  @override
  String get configRepoSyncPartialFailure => 'Some sources failed to sync';

  @override
  String get configRepoSyncSynced => 'Synced';

  @override
  String get configRepoSyncSkipped => 'Skipped';

  @override
  String get configRepoSyncFailed => 'Failed';

  @override
  String get configRepoSyncChanged => 'Changed';

  @override
  String get configRepoSyncEmpty => 'No sources were synced.';

  @override
  String configLoadFailed(String error) {
    return 'Failed to load: $error';
  }

  @override
  String get configClose => 'Close';

  @override
  String get configCancel => 'Cancel';

  @override
  String get configDelete => 'Delete';

  @override
  String configLine(int line) {
    return 'Line $line';
  }

  @override
  String configSavedFormatted(String path) {
    return 'Saved and formatted $path';
  }

  @override
  String get configEditorUndo => 'Undo';

  @override
  String get configEditorRedo => 'Redo';

  @override
  String get configEditorWrap => 'Wrap';

  @override
  String get configEditorComplete => 'Complete';

  @override
  String get configEditorDocs => 'Docs';

  @override
  String get configEditorCheck => 'Check';

  @override
  String get configEditorFormatOnSave => 'Format (U8)';

  @override
  String get configEditorFormatOnSaveNote =>
      'When you save, the file is tidied automatically (consistent indentation, quotes and line endings).';

  @override
  String get configEditorNoDiagnostics => 'No issues';

  @override
  String configEditorErrorCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errors',
      one: '1 error',
    );
    return '$_temp0';
  }

  @override
  String configEditorWarningCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warnings',
      one: '1 warning',
    );
    return '$_temp0';
  }

  @override
  String configEditorCursorPos(int line, int column) {
    return 'Ln $line, Col $column';
  }

  @override
  String get configEditorNoCompletions => 'No suggestions at cursor.';

  @override
  String get configEditorNoHover => 'No description for this spot.';

  @override
  String get configEditorHoverType => 'Type';

  @override
  String get configEditorHoverDefault => 'Default';

  @override
  String get configEditorHoverInvariants => 'Rules';

  @override
  String get configEditorSyntaxLua => 'Script';

  @override
  String get configEditorSyntaxIni => 'Settings file';

  @override
  String get configEditorSyntaxDiff => 'Changes';

  @override
  String get configEditorSyntaxPortage => 'App list';

  @override
  String get configEditorSyntaxPlain => 'Plain text';

  @override
  String get pending => 'Pending…';

  @override
  String get preparing => 'Preparing…';

  @override
  String get verifying => 'Verifying…';

  @override
  String get paused => 'Paused';

  @override
  String etaRemaining(String eta) {
    return '$eta left';
  }

  @override
  String get speedStalled => 'Waiting for data…';

  @override
  String get setupSectionTitle => 'Source setup';

  @override
  String get setupSectionBody =>
      'Set up built-in and third-party sources. Signing in is optional, and saved passwords stay in secure storage on this device.';

  @override
  String get setupPrivacyNone => 'No account';

  @override
  String get setupPrivacyAnonymous => 'Anonymous';

  @override
  String get setupPrivacyAccount => 'Account';

  @override
  String get setupStateReady => 'Ready';

  @override
  String get setupStateUnconfigured => 'Needs setup';

  @override
  String get setupStateNeedsReauth => 'Needs sign-in';

  @override
  String get setupStateRateLimited => 'Rate limited';

  @override
  String get setupStateNeedsRoot => 'Needs root';

  @override
  String get setupStateUnavailable => 'Unavailable';

  @override
  String get setupStateError => 'Error';

  @override
  String setupRetryAfter(int seconds) {
    return 'Retry in ${seconds}s';
  }

  @override
  String get setupRecommended => 'Recommended';

  @override
  String get setupQuickStart => 'Enable without sign-in';

  @override
  String get setupConfigure => 'Set up';

  @override
  String get setupSwitchMode => 'Change sign-in method';

  @override
  String get setupReset => 'Reset';

  @override
  String setupResetConfirmTitle(String provider) {
    return 'Reset $provider?';
  }

  @override
  String get setupResetConfirmBody =>
      'Clears saved sign-in details and resets this source.';

  @override
  String setupResetDone(String provider) {
    return '$provider reset';
  }

  @override
  String setupQuickStartDone(String provider) {
    return '$provider is ready';
  }

  @override
  String get setupThirdPartyBadge => 'Third-party';

  @override
  String get setupEmpty => 'No sources can be set up right now.';

  @override
  String setupLoadFailed(String error) {
    return 'Could not load source setup: $error';
  }

  @override
  String setupStepRunning(String action) {
    return 'Running $action…';
  }

  @override
  String get setupStepRun => 'Run';

  @override
  String get setupFieldRequired => 'This field is required.';

  @override
  String get setupFieldInvalidPattern =>
      'Value does not match the required format.';

  @override
  String get setupFieldHelpLink => 'Help link';

  @override
  String get setupCopy => 'Copy';

  @override
  String get setupCopied => 'Copied';

  @override
  String get setupCopyUrl => 'Copy URL';

  @override
  String get setupOpenWebSignIn => 'Open sign-in';

  @override
  String get setupWebLoginCancelled =>
      'Sign-in was cancelled. You can retry anytime.';

  @override
  String get setupWebLoginUnavailable =>
      'In-app WebView login is not available on this host. Copy the URL to finish externally, then continue.';

  @override
  String get setupDeviceCodeLabel => 'Verification code';

  @override
  String setupDeviceExpiresIn(int seconds) {
    return 'Expires in ${seconds}s';
  }

  @override
  String setupDevicePollInterval(int seconds) {
    return 'Checks every ${seconds}s';
  }

  @override
  String get setupHostCapabilityOptional => 'Optional';

  @override
  String get setupHostCapabilityCheck => 'Check this device';

  @override
  String get setupHostCapabilityGranted => 'Available on this device';

  @override
  String get setupHostCapabilityMissing => 'Not available on this device';

  @override
  String get setupChoiceRequired => 'Select an option to continue.';

  @override
  String get setupRetry => 'Retry';

  @override
  String setupUseFallback(String mode) {
    return 'Switch to $mode';
  }

  @override
  String get setupDone => 'Done';

  @override
  String get setupClose => 'Close';

  @override
  String get setupPreferences => 'Preferences';

  @override
  String get setupCapabilities => 'Capabilities';

  @override
  String get setupActiveMode => 'Current sign-in method';

  @override
  String setupErrorCode(String code) {
    return 'Error code: $code';
  }

  @override
  String get setupStoredSecretsNotice =>
      'Passwords and sign-in keys go straight into secure storage on this device and are never written to plain settings files.';

  @override
  String get setupRefresh => 'Refresh';

  @override
  String get logsEmptyBody =>
      'Activity from update checks, downloads and syncs appears here.';

  @override
  String get logsUnavailable =>
      'Activity logs are not available on this connection.';

  @override
  String get logsRefresh => 'Reload logs';

  @override
  String get logsTail => 'Load new logs';

  @override
  String get logsCopy => 'Copy logs';

  @override
  String get logsClear => 'Clear logs';

  @override
  String get logsClearConfirmTitle => 'Clear logs?';

  @override
  String get logsClearConfirmBody =>
      'This removes every log message stored in memory.';

  @override
  String get logsCancel => 'Cancel';

  @override
  String logsCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count log messages',
      one: '1 log message',
    );
    return 'Cleared $_temp0';
  }

  @override
  String logsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count log messages',
      one: '1 log message',
    );
    return 'Copied $_temp0';
  }

  @override
  String get logsLevelAll => 'All';

  @override
  String get logsLevelInfo => 'Info & above';

  @override
  String get logsLevelWarn => 'Warnings & errors';

  @override
  String get logsLevelError => 'Errors only';

  @override
  String get logsSearchHint => 'Filter by target, message or fields';

  @override
  String logsStats(int buffered, int capacity) {
    return '$buffered of $capacity buffered';
  }

  @override
  String logsDropped(int count) {
    return '$count dropped since last poll';
  }

  @override
  String get logsLoadFailed => 'Could not load logs';

  @override
  String get logsRetry => 'Retry';

  @override
  String get logsNoMatch => 'No logs match the current filters';

  @override
  String get filterMagisk => 'Magisk';

  @override
  String get magiskTrackedHeader => 'Tracked Magisk modules';

  @override
  String get magiskInstalledHeader => 'Installed modules not tracked';

  @override
  String get magiskNoTracked => 'No tracked Magisk modules.';

  @override
  String get magiskRefresh => 'Refresh installed modules';

  @override
  String get magiskUnavailableTitle => 'Installed modules unavailable';

  @override
  String get magiskUnavailableBody =>
      'Installed Magisk/KernelSU/APatch modules can only be listed on a rooted Android device with a module manager. Tracked Magisk modules are still shown above.';

  @override
  String get magiskInstalledEmpty => 'No Magisk modules are installed.';

  @override
  String get magiskAllInstalledTracked =>
      'Every installed module is already tracked.';

  @override
  String get magiskInstalledOnDevice => 'Installed';

  @override
  String get magiskEnabled => 'Enabled';

  @override
  String get magiskDisabled => 'Disabled';

  @override
  String get magiskPendingReboot => 'Pending reboot';

  @override
  String get magiskRemoveMarked => 'Marked for removal';

  @override
  String get magiskNotTracked => 'Not tracked';

  @override
  String get trackingOptionsTitle => 'Update preferences';

  @override
  String get trackingUnavailable =>
      'Update preferences are not available on this connection.';

  @override
  String get trackingLoadFailed => 'Could not load update preferences';

  @override
  String get trackingNotTracked =>
      'This app is not being tracked, so it has no update preferences.';

  @override
  String trackingSaveFailed(String error) {
    return 'Could not save: $error';
  }

  @override
  String get trackingPinTitle => 'Set the current version manually';

  @override
  String get trackingPinBody =>
      'If UpgradeAll cannot read this app\'s installed version correctly, enter the version you have now. UpgradeAll will compare against it when looking for updates. This does not stop updates.';

  @override
  String get trackingPinLabel => 'Current version';

  @override
  String get trackingPinSet => 'Save version';

  @override
  String get trackingPinClear => 'Use detected version';

  @override
  String get trackingPinInvalid => 'Enter a version without spaces.';

  @override
  String get trackingEntryMissing =>
      'Could not find where this app is tracked.';

  @override
  String get trackingBetaTitle => 'Include beta versions';

  @override
  String get trackingBetaBody =>
      'Also offer beta versions of this app as updates.';

  @override
  String get trackingPrereleaseTitle => 'Include preview versions';

  @override
  String get trackingPrereleaseBody =>
      'Also offer preview (pre-release) versions of this app. Beta and preview versions are chosen separately.';

  @override
  String get trackingMaskTitle => 'Ignore updates for this app';

  @override
  String get trackingMaskBody =>
      'Stop offering updates for this app. You can turn this off again at any time.';

  @override
  String get trackingMaskInherited =>
      'Updates for this app are ignored because of a general rule. Change it in the text editor.';

  @override
  String get trackingTagsLabel => 'Tags';

  @override
  String get trackingTagsHelp => 'Separate tags with commas.';

  @override
  String get trackingNoteLabel => 'Note';

  @override
  String get trackingSaveTagsNotes => 'Save tags & note';

  @override
  String get trackingOpenInEditor => 'Open in text editor';

  @override
  String trackingAdvancedFile(String path) {
    return 'The settings for $path were customized by hand';
  }

  @override
  String get trackingAdvancedBody =>
      'Simple controls are hidden for hand-edited settings. Change them in the text editor.';

  @override
  String get discoverTitle => 'Discover apps';

  @override
  String get discoverReload => 'Reload';

  @override
  String get discoverSearchHint => 'Search apps from your sources';

  @override
  String get discoverCategoryCoolapk => 'CoolApk';

  @override
  String get discoverTrack => 'Track';

  @override
  String get discoverUntrack => 'Untrack';

  @override
  String get discoverTrackedBadge => 'Tracked';

  @override
  String discoverTracked(String name) {
    return 'Now tracking $name';
  }

  @override
  String discoverUntracked(String name) {
    return 'Stopped tracking $name';
  }

  @override
  String discoverResultCount(int visible, int total) {
    return '$visible of $total apps';
  }

  @override
  String get discoverNoMatches => 'No apps match';

  @override
  String get discoverEmptyTitle => 'No apps from your sources yet';

  @override
  String get discoverEmptyBody =>
      'Add and sync the official app source to browse its apps.';

  @override
  String get discoverEmptyConfiguredBody =>
      'The official source is set up, but no apps were found. Sync it, then reload.';

  @override
  String get discoverUnavailableTitle => 'Cannot browse sources';

  @override
  String get discoverUnavailableBody =>
      'This connection cannot list apps from your sources.';

  @override
  String get discoverLoadFailed => 'Could not load apps from your sources';

  @override
  String get discoverOfficialTitle => 'Official app source';

  @override
  String get discoverOfficialBody =>
      'Add the official UpgradeAll app source (DUpdateSystem/UpgradeAll-rules) and sync it.';

  @override
  String get discoverOfficialConfigured => 'Added';

  @override
  String get discoverOfficialAdd => 'Add & sync';

  @override
  String get discoverOfficialSync => 'Sync';

  @override
  String discoverOfficialAdded(String alias) {
    return 'Added and synced $alias';
  }

  @override
  String discoverOfficialSynced(String alias) {
    return 'Synced $alias';
  }

  @override
  String discoverOfficialSyncFailed(String alias, String error) {
    return 'Sync of $alias failed: $error';
  }

  @override
  String get discoverRepoSynced => 'synced';

  @override
  String get discoverRepoNotSynced => 'not synced';

  @override
  String discoverRepoBranch(String branch) {
    return 'branch $branch';
  }

  @override
  String discoverRepoBranchMismatch(String actual, String expected) {
    return 'This source is on $actual, but it is set to follow $expected. Sync to switch.';
  }

  @override
  String discoverRepoPackageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps',
      one: '1 app',
    );
    return '$_temp0';
  }

  @override
  String discoverInvalidPackages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps could not be read',
      one: '1 app could not be read',
    );
    return '$_temp0';
  }

  @override
  String get authorizePermission => 'Authorize';

  @override
  String get permissionNameNetwork => 'Network access';

  @override
  String permissionNameNetworkHost(String host) {
    return 'Network access to $host';
  }

  @override
  String permissionNameSource(String source) {
    return 'Use of the $source source';
  }

  @override
  String permissionNameBridge(String bridge) {
    return 'Use of the $bridge bridge';
  }

  @override
  String permissionNameOther(String id) {
    return 'Permission $id';
  }

  @override
  String get permissionRequiredNetwork => 'Network access permission required';

  @override
  String permissionRequiredNamed(String names) {
    return 'Permission required: $names';
  }

  @override
  String get permissionRequiredGeneric => 'Permission required';

  @override
  String permissionRequiredTapToAuthorize(String summary) {
    return '$summary. Tap Authorize to review and grant it.';
  }

  @override
  String get permissionRequiredDetailBody =>
      'This package cannot be checked until you grant the missing permission. Nothing is granted until you confirm.';

  @override
  String get authorizeAttention => 'Authorize';

  @override
  String get summaryNeedsIntervention => 'Action required';

  @override
  String summaryNeedsAttentionBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count packages need attention',
      one: '1 package needs attention',
    );
    return '$_temp0';
  }

  @override
  String get autogenPasteUrlQuickFill => 'Paste URL to quick-fill';

  @override
  String get autogenSupportedSources => 'Add from';

  @override
  String get autogenGithubSource => 'GitHub project';

  @override
  String get autogenGitlabSource => 'GitLab project';

  @override
  String get autogenCodebergSource => 'Codeberg project';

  @override
  String get autogenGiteaSource => 'Gitea / Forgejo project';

  @override
  String get autogenGitSource => 'Git repository (Tags / .zip)';

  @override
  String get autogenGitSourceBody =>
      'Track remote Git tags and download a .zip source archive';

  @override
  String get autogenGiteaHost => 'Gitea / Forgejo host';

  @override
  String get autogenGitRemoteUrl => 'Git remote URL';

  @override
  String get autogenGitRemoteUrlHelp =>
      'Supports https://, http://, git://, ssh://, and git@host:owner/repo.git';

  @override
  String get autogenGitSourceIdOptional =>
      'Source ID for SSH key binding (optional)';

  @override
  String get autogenGitIsolatedSshKeys =>
      'Use isolated SSH keys only for this source';

  @override
  String autogenForgeSourceBody(String forge) {
    return 'Track an Android app published in $forge releases';
  }

  @override
  String get autogenInstalledSourceTitle => 'Apps on this device';

  @override
  String get autogenInstalledSourceBody =>
      'Find installed apps that UpgradeAll can keep up to date, including apps from F-Droid';

  @override
  String get autogenUrlLabel => 'Project URL';

  @override
  String get autogenUrlNotMatched =>
      'This URL does not match a GitHub or GitLab project';

  @override
  String autogenForgeFormDescription(String forge) {
    return 'Enter the $forge project and the Android package name of its app.';
  }

  @override
  String get autogenPickInstalledApp => 'Choose an installed app';

  @override
  String get autogenSearchInstalledApps => 'Search by app name or package';

  @override
  String get autogenIncludeSystemApps => 'Include system apps';

  @override
  String get autogenNoInstalledApps =>
      'No installed apps available. You can type the package name manually.';

  @override
  String autogenOwnerLabel(String forge) {
    return '$forge owner';
  }

  @override
  String autogenRepositoryLabel(String forge) {
    return '$forge repository';
  }

  @override
  String get autogenCheckRepository => 'Check';

  @override
  String get autogenRepoChecking => 'Checking…';

  @override
  String get autogenRepoExists => 'Repository exists';

  @override
  String get autogenRepoNotFound => 'Repository not found';

  @override
  String get autogenRepoCheckNeedsInput =>
      'Enter the owner and repository first';

  @override
  String get autogenRepoCheckFailed => 'Could not check the repository';

  @override
  String get autogenGitlabHost => 'GitLab host (optional, for self-hosted)';

  @override
  String get autogenDisplayNameOptional => 'Display name (optional)';

  @override
  String get autogenPreview => 'Preview';

  @override
  String get autogenInputIncomplete =>
      'Enter the owner, repository and Android package name.';

  @override
  String autogenPreviewSummary(int candidates, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      candidates,
      locale: localeName,
      other: '$candidates apps to add',
      one: '1 app to add',
      zero: 'No new apps to add',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: ' · $skipped not added',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get backgroundLoading => 'Loading background check settings…';

  @override
  String get backgroundAndroidOnly =>
      'Periodic background checks and notifications are available on Android.';

  @override
  String get backgroundInterval => 'Check interval';

  @override
  String backgroundEveryHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Every $hours hours',
      one: 'Every hour',
    );
    return '$_temp0';
  }

  @override
  String get backgroundWifiOnly => 'Wi-Fi only';

  @override
  String get backgroundWifiOnlyBody =>
      'Only run background checks on unmetered networks.';

  @override
  String get backgroundChargingOnly => 'Only while charging';

  @override
  String get backgroundNotify => 'Notify about updates';

  @override
  String get backgroundNotifyBody =>
      'Show a notification when a background check finds updates.';

  @override
  String get backgroundNotifications => 'Notifications';

  @override
  String get backgroundNotificationsAllowed => 'Allowed';

  @override
  String get backgroundNotificationsBlocked => 'Blocked';

  @override
  String get backgroundNotificationsAllowedBody =>
      'UpgradeAll can show update and download notifications.';

  @override
  String get backgroundNotificationsBlockedBody =>
      'Notifications are blocked. Background checks still run, but no notification is shown.';

  @override
  String get backgroundAllow => 'Allow';

  @override
  String get backgroundWaiting => 'Waiting…';

  @override
  String get backgroundRunNow => 'Check now';

  @override
  String get backgroundRunNowBody =>
      'Run a single update check in the background.';

  @override
  String get backgroundRunScheduled =>
      'Background check scheduled. Results appear as a notification.';

  @override
  String get backgroundRunUnavailable =>
      'Background checks are not available on this platform.';

  @override
  String backgroundLastCheck(int updates, int checked) {
    String _temp0 = intl.Intl.pluralLogic(
      updates,
      locale: localeName,
      other: 'Last check: $updates updates',
      one: 'Last check: 1 update',
      zero: 'Last check: no updates',
    );
    String _temp1 = intl.Intl.pluralLogic(
      checked,
      locale: localeName,
      other: '$checked apps',
      one: '1 app',
    );
    return '$_temp0 in $_temp1';
  }

  @override
  String backgroundLastCheckFailed(String error) {
    return 'Last check failed: $error';
  }

  @override
  String get installMethodTitle => 'How to install apps';

  @override
  String get installMethodSystem => 'System installer';

  @override
  String get installMethodShizuku => 'Shizuku';

  @override
  String get installMethodRoot => 'Root';

  @override
  String get installMethodSystemBody =>
      'Android asks you to confirm each install.';

  @override
  String get installMethodShizukuBody =>
      'Installs without tapping confirm, using the Shizuku app. No root needed.';

  @override
  String get installMethodRootBody => 'Installs silently using root access.';

  @override
  String get installShizukuNotReady =>
      'Shizuku is selected, but it is not ready yet.';

  @override
  String installShizukuNotReadyDetail(String detail) {
    return 'Shizuku is selected, but it is not ready yet: $detail';
  }

  @override
  String get installRootNotReady =>
      'Root is selected, but root access is not available. Installs will fail until root access is granted.';

  @override
  String get installShizukuTitle => 'Shizuku';

  @override
  String get installRootTitle => 'Root access';

  @override
  String get installShizukuUnavailable =>
      'Shizuku status is not available on this platform.';

  @override
  String get installGrant => 'Grant';

  @override
  String get statusReady => 'Ready';

  @override
  String get statusPermissionRequired => 'Permission needed';

  @override
  String get statusPermissionDenied => 'Permission denied';

  @override
  String get statusNotRunning => 'Not running';

  @override
  String get statusAvailableLabel => 'Available';

  @override
  String get statusUnavailableLabel => 'Unavailable';

  @override
  String get shizukuReady => 'Shizuku is ready.';

  @override
  String get shizukuReadyRoot => 'Shizuku is ready (running with root).';

  @override
  String get shizukuPermissionDenied =>
      'Shizuku permission was denied. Allow UpgradeAll in the Shizuku app.';

  @override
  String get shizukuPermissionRequired =>
      'Shizuku is running. Grant UpgradeAll permission to install with Shizuku.';

  @override
  String get shizukuNotRunning =>
      'Shizuku is installed but not running. Start Shizuku and try again.';

  @override
  String get shizukuNotInstalled => 'Shizuku is not installed.';

  @override
  String get installAutoDelete => 'Delete downloaded file after install';

  @override
  String get installAutoDeleteBody =>
      'Only downloaded install files saved by UpgradeAll in its own download cache are removed, and only after a successful install.';

  @override
  String get deviceEdit => 'Edit device';

  @override
  String get deviceEditAction => 'Edit';

  @override
  String get deviceViewPackages => 'View apps';

  @override
  String get deviceAddressHelp =>
      'Enter host:port, tcp://host:port or http(s)://host:port';

  @override
  String get deviceTokenLabel => 'Access password (optional)';

  @override
  String get deviceTokenHelp =>
      'Only needed if the other device requires a password. Stored securely on this device.';

  @override
  String get deviceTestConnection => 'Test connection';

  @override
  String get deviceInvalidAddress =>
      'Enter a valid device address, for example tcp://192.168.1.20:7420.';

  @override
  String get deviceNameRequired => 'Enter a device name.';

  @override
  String deviceConnectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracked apps',
      one: '1 tracked app',
      zero: 'no tracked apps',
    );
    return 'Connected: $_temp0.';
  }

  @override
  String get discoverBrowse => 'Browse apps from sources';

  @override
  String get discoverBrowseBody =>
      'Find apps in the sources you have added and track them.';

  @override
  String get setupPermissionsGranted => 'Permissions granted';

  @override
  String setupPermissionsPending(int count) {
    return '$count permissions pending';
  }

  @override
  String deviceConnectedCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tracked apps',
      one: '1 tracked app',
      zero: 'no tracked apps',
    );
    return 'Connected · $_temp0';
  }

  @override
  String deviceUnreachable(String reason) {
    return 'Could not connect: $reason';
  }

  @override
  String deviceUnreachableShort(String reason) {
    return 'Could not connect · $reason';
  }

  @override
  String get deviceUnknownError => 'unknown error';

  @override
  String get deviceInvalidEndpointStatus => 'Invalid device address.';

  @override
  String get deviceNotTested => 'Not tested yet.';

  @override
  String get deviceNoPackages => 'No tracked apps on this device.';

  @override
  String get close => 'Close';

  @override
  String get save => 'Save';

  @override
  String get backupLocalSection => 'Backup to a file';

  @override
  String get backupLocalBody =>
      'Saves your settings, sources, custom scripts and tracked apps. Passwords, sign-in keys and other secrets are kept in secure storage on this device and are left out of backups for your safety.';

  @override
  String get backupExport => 'Export backup';

  @override
  String get backupRestoreFile => 'Restore from file';

  @override
  String get backupNeedsService =>
      'Backup is not available because the UpgradeAll service is not connected.';

  @override
  String get restoreNeedsService =>
      'Restore is not available because the UpgradeAll service is not connected.';

  @override
  String get backupNothingToSave => 'There is nothing to back up yet.';

  @override
  String backupReadFailed(String error) {
    return 'Could not read your settings: $error';
  }

  @override
  String get backupExportCancelled => 'Export cancelled.';

  @override
  String get backupExportFailed => 'Export failed.';

  @override
  String backupTextTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return 'Backup ($_temp0)';
  }

  @override
  String get backupTextNote =>
      'Choosing a file is only available on Android. Copy this backup text and save it somewhere safe.';

  @override
  String get backupPasteTitle => 'Paste backup';

  @override
  String get backupPasteHint =>
      'Paste the contents of an UpgradeAll backup file';

  @override
  String get continueAction => 'Continue';

  @override
  String get restoreCancelled => 'Restore cancelled.';

  @override
  String get restoreOpenFailed => 'Could not open the backup file.';

  @override
  String get restoreConfirmTitle => 'Restore backup?';

  @override
  String restoreConfirmBody(String source, int count, String created) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$source contains $_temp0$created.\n\nRestoring replaces the matching settings on this device. Settings that are not in the backup are kept.';
  }

  @override
  String restoreCreatedAt(String date) {
    return ' (created $date)';
  }

  @override
  String get restoreAction => 'Restore';

  @override
  String get restoreSourceFile => 'The backup';

  @override
  String restoreSourceWebdav(String name) {
    return 'The WebDAV backup $name';
  }

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return 'Restored $_temp0.';
  }

  @override
  String restorePartial(int restored, int failed, String details) {
    String _temp0 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored files',
      one: '1 file',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed failed',
      one: '1 failed',
    );
    return 'Restored $_temp0, $_temp1: $details';
  }

  @override
  String get backupInvalidEmpty => 'The file is empty.';

  @override
  String get backupInvalidTooLarge => 'The backup file is too large.';

  @override
  String get backupInvalidJson =>
      'This is not a valid UpgradeAll backup (the file is damaged or not a backup).';

  @override
  String get backupInvalidFormat => 'This is not a valid UpgradeAll backup.';

  @override
  String get backupInvalidNotBackup => 'This file is not an UpgradeAll backup.';

  @override
  String backupInvalidVersion(String version) {
    return 'This backup was made by a newer version of UpgradeAll (version $version). Update UpgradeAll and try again.';
  }

  @override
  String get backupInvalidNoFiles => 'The backup has no file list.';

  @override
  String get backupInvalidBadEntry => 'The backup contains damaged content.';

  @override
  String get backupInvalidEntryFields =>
      'The backup contains a part without a path or content.';

  @override
  String backupInvalidPath(String path) {
    return 'The backup contains a file that does not belong to UpgradeAll settings: $path';
  }

  @override
  String backupInvalidDuplicate(String path) {
    return 'The backup lists $path twice.';
  }

  @override
  String get backupInvalidEmptyFiles => 'The backup contains no files.';

  @override
  String get webdavSection => 'WebDAV (online storage)';

  @override
  String get webdavUnavailable =>
      'WebDAV backup is only available in the Android app.';

  @override
  String get webdavUrl => 'Server address';

  @override
  String get webdavPath => 'Folder on the server (optional)';

  @override
  String get webdavFilename => 'Backup file name';

  @override
  String get webdavUsername => 'Username (optional)';

  @override
  String get webdavPassword => 'Password (optional)';

  @override
  String get webdavPasswordStored =>
      'A password is saved securely on this device. Leave empty to keep it.';

  @override
  String get webdavPasswordNotStored => 'Saved securely on this device.';

  @override
  String get webdavRemovePassword => 'Remove saved password';

  @override
  String get webdavUpload => 'Back up to WebDAV';

  @override
  String get webdavRestore => 'Restore from WebDAV';

  @override
  String get webdavList => 'Show backups';

  @override
  String get webdavSaved => 'WebDAV settings saved.';

  @override
  String get webdavPasswordRemoved => 'Saved WebDAV password removed.';

  @override
  String get webdavConnected => 'Connected to the WebDAV server.';

  @override
  String get webdavConnectFailed => 'Could not connect to the WebDAV server.';

  @override
  String webdavUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return 'Backup uploaded ($_temp0).';
  }

  @override
  String get webdavUploadFailed => 'WebDAV upload failed.';

  @override
  String get webdavDownloadFailed =>
      'Could not download the backup from WebDAV.';

  @override
  String get webdavListFailed => 'Could not list WebDAV backups.';

  @override
  String get webdavNoBackups => 'No backups found in the WebDAV folder.';

  @override
  String webdavFoundBackups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count backups found. Tap one to restore it.',
      one: '1 backup found. Tap it to restore it.',
    );
    return '$_temp0';
  }

  @override
  String get configFileMakeConf => 'General update settings';

  @override
  String get configFileMakeConfBody =>
      'Update channels, extra options, mirrors and proxies';

  @override
  String get configFileMakeGlobals => 'Default settings';

  @override
  String get configFileMakeGlobalsBody =>
      'Built-in defaults used when you have not changed a setting';

  @override
  String get configFileMakeDefaults => 'Default settings';

  @override
  String get configFileMakeDefaultsBody =>
      'Defaults supplied by the selected default settings';

  @override
  String get configFileEnv => 'Environment settings';

  @override
  String get configFileEnvBody =>
      'Extra settings passed to downloads and scripts';

  @override
  String get configFileBashrc => 'Install scripts';

  @override
  String get configFileBashrcBody =>
      'Scripts that run while an app is being prepared or installed';

  @override
  String get configFileEnvHook => 'Per-app environment scripts';

  @override
  String get configFileEnvHookBody =>
      'Scripts that change settings for specific apps';

  @override
  String get configFilePostsync => 'After-sync scripts';

  @override
  String get configFilePostsyncBody =>
      'Scripts that run after sources are synced';

  @override
  String get configFileRepoPostsync => 'Source-specific after-sync scripts';

  @override
  String get configFileRepoPostsyncBody =>
      'Scripts that a source runs after it is synced';

  @override
  String get configFilePatch => 'Patches';

  @override
  String get configFilePatchBody =>
      'Custom changes applied to apps before installing';

  @override
  String get configFilePackageMask => 'Ignored apps';

  @override
  String get configFilePackageMaskBody =>
      'Apps and versions that are skipped when checking for updates';

  @override
  String get configFilePackageUnmask => 'No-longer-ignored apps';

  @override
  String get configFilePackageUnmaskBody =>
      'Apps that should get updates again even if a general rule ignores them';

  @override
  String get configFileAcceptKeywords => 'Per-app update channels';

  @override
  String get configFileAcceptKeywordsBody =>
      'Which release channels each app accepts, such as beta versions';

  @override
  String get configFilePackageUse => 'Per-app options';

  @override
  String get configFilePackageUseBody =>
      'Options that apply to specific apps only';

  @override
  String get configFilePackageEnv => 'Per-app settings';

  @override
  String get configFilePackageEnvBody =>
      'Settings files used for specific apps only';

  @override
  String get configFilePackageLicense => 'Per-app licenses';

  @override
  String get configFilePackageLicenseBody =>
      'Which licenses are accepted for specific apps';

  @override
  String get configFileMirrors => 'Download mirrors';

  @override
  String get configFileMirrorsBody => 'Alternative download servers';

  @override
  String get configFileWorldBody => 'The apps UpgradeAll keeps up to date';

  @override
  String get configFileWorldSetsBody => 'Groups of tracked apps';

  @override
  String configFileSet(String name) {
    return 'App group: $name';
  }

  @override
  String get configFileSetBody => 'Apps in this group';

  @override
  String get configFileReposConf => 'App sources';

  @override
  String get configFileReposConfBody => 'Where app lists are downloaded from';

  @override
  String get configFilePermissions => 'Source permissions';

  @override
  String get configFilePermissionsBody =>
      'Which permissions you have allowed for sources and scripts';

  @override
  String get configFileOther => 'Other settings file';

  @override
  String get configKeywordStable => 'Stable releases';

  @override
  String get configKeywordBeta => 'Beta releases';

  @override
  String get configKeywordPrerelease => 'Preview releases';

  @override
  String get configKeywordAll => 'All channels';

  @override
  String get configFeatureUserpriv => 'Run builds with limited permissions';

  @override
  String get configFeatureTest => 'Run app tests when building';

  @override
  String get configFeatureUnknownWarn => 'Warn about unknown options';

  @override
  String get hookPhasePkgPretend => 'Before checking an install';

  @override
  String get hookPhasePkgSetup => 'Before preparing an install';

  @override
  String get hookPhasePkgNofetch => 'When a download is missing';

  @override
  String get hookPhaseSrcUnpack => 'While unpacking';

  @override
  String get hookPhaseSrcPrepare => 'While preparing files';

  @override
  String get hookPhaseSrcInstall => 'While installing files';

  @override
  String get hookPhasePkgPreinst => 'Just before installing';

  @override
  String get hookPhasePkgPostinst => 'Just after installing';

  @override
  String get hookPhasePostsync => 'After syncing sources';

  @override
  String get hookPhaseRepoPostsync => 'After syncing a source';

  @override
  String hookErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errors',
      one: '1 error',
    );
    return '$_temp0';
  }

  @override
  String get diagSeverityError => 'Error';

  @override
  String get diagSeverityWarning => 'Warning';

  @override
  String get diagSeverityInfo => 'Info';

  @override
  String diagPosition(int line, int column) {
    return 'Line $line, column $column';
  }

  @override
  String get configMessageUnknown =>
      'UpgradeAll reported a problem with this file.';

  @override
  String get cfgMsgConfigAcceptKeywordsDescription =>
      'Which release channels to accept, such as stable, beta or preview versions.';

  @override
  String get cfgMsgConfigAcceptLicenseDescription =>
      'Which licenses are accepted.';

  @override
  String get cfgMsgConfigDistdirDescription =>
      'Folder where downloaded files are stored.';

  @override
  String get cfgMsgConfigEmergeDefaultOptsDescription =>
      'Default options used when installing.';

  @override
  String get cfgMsgConfigFeaturesDescription =>
      'Extra options that change how installs and builds run.';

  @override
  String get cfgMsgConfigFeaturesTestDescription =>
      'Run the app tests while building.';

  @override
  String get cfgMsgConfigFeaturesUnknownFeaturesWarnDescription =>
      'Warn when an option is not recognized.';

  @override
  String get cfgMsgConfigFeaturesUserprivDescription =>
      'Run builds with limited permissions for safety.';

  @override
  String get cfgMsgConfigGentooMirrorsDescription =>
      'Alternative servers used for downloads.';

  @override
  String get cfgMsgConfigMakeoptsDescription =>
      'How many jobs can run at the same time.';

  @override
  String get cfgMsgConfigNotesDescription =>
      'A personal note attached to a tracked app.';

  @override
  String get cfgMsgConfigPortageLogdirDescription =>
      'Folder where build logs are stored.';

  @override
  String get cfgMsgConfigPortageTmpdirDescription =>
      'Folder used for temporary files while building.';

  @override
  String get cfgMsgConfigReposConfPriorityDescription =>
      'When sources overlap, the one with the higher priority wins.';

  @override
  String get cfgMsgConfigReposConfSyncHooksOnlyOnChangeDescription =>
      'Run after-sync scripts only when the source actually changed.';

  @override
  String get cfgMsgConfigTagsDescription =>
      'Labels you attach to tracked apps.';

  @override
  String get cfgMsgConfigUseDescription =>
      'Optional features to turn on or off.';

  @override
  String get cfgMsgConfigUseOrderDescription =>
      'The order in which feature settings are applied.';

  @override
  String get cfgMsgHookApiEapplyUserDescription =>
      'Applies your patches to an app.';

  @override
  String get cfgMsgHookApiGetterBuiltinDescription =>
      'Built-in helper functions for scripts.';

  @override
  String get cfgMsgHookCtxAbortDescription => 'Stops the current operation.';

  @override
  String get cfgMsgHookCtxHostHttpGetDescription =>
      'Downloads content from a web address.';

  @override
  String get cfgMsgHookCtxLogDescription =>
      'Writes a message to the activity log.';

  @override
  String get cfgMsgHookCtxWorkDirDescription =>
      'The folder the script is working in.';

  @override
  String get cfgMsgHookDisabledMarkerDescription =>
      'Marks a script step as turned off.';

  @override
  String get cfgMsgWorldPinVersionDescription =>
      'A version you entered manually to compare updates against.';

  @override
  String get cfgMsgConfigDownloadAutoRetryMaxAttemptsDescription =>
      'How many times a failed download is retried.';

  @override
  String get cfgMsgConfigDownloadResumeDescription =>
      'Continue interrupted downloads instead of starting over.';

  @override
  String get cfgMsgConfigDownloadRetryBackoffMsDescription =>
      'How long to wait before retrying a failed download.';

  @override
  String get cfgMsgConfigFetchcommandDescription =>
      'Custom command used to download files.';

  @override
  String get cfgMsgConfigResumecommandDescription =>
      'Custom command used to continue interrupted downloads.';

  @override
  String get cfgMsgConfigHttpProxyDescription =>
      'Proxy server used for HTTP downloads.';

  @override
  String get cfgMsgConfigHttpsProxyDescription =>
      'Proxy server used for HTTPS downloads.';

  @override
  String get cfgMsgConfigMirrorsDescription => 'Alternative download servers.';

  @override
  String get cfgMsgConfigPackageAcceptKeywordsDescription =>
      'Release channels accepted for specific apps.';

  @override
  String get cfgMsgConfigPackageEnvDescription =>
      'Settings used for specific apps.';

  @override
  String get cfgMsgConfigPackageLicenseDescription =>
      'Licenses accepted for specific apps.';

  @override
  String get cfgMsgConfigPackageMaskDescription =>
      'Apps and versions that are ignored when checking for updates.';

  @override
  String get cfgMsgConfigPackageUnmaskDescription =>
      'Apps that receive updates again.';

  @override
  String get cfgMsgConfigPackageUseDescription => 'Options for specific apps.';

  @override
  String get cfgMsgConfigPermissionsDescription =>
      'Permissions allowed for sources and scripts.';

  @override
  String get cfgMsgConfigReposConfDescription =>
      'The app sources UpgradeAll downloads from.';

  @override
  String get cfgMsgConfigReposConfAdvancedAttributesNote =>
      'This source uses extra settings that can only be edited as text.';

  @override
  String get cfgMsgConfigReposConfBooleanDescription => 'A yes/no setting.';

  @override
  String get cfgMsgConfigSetsDescription => 'Named groups of tracked apps.';

  @override
  String get cfgMsgConfigWorldDescription =>
      'The apps UpgradeAll keeps up to date.';

  @override
  String get cfgMsgConfigWorldSetsDescription => 'Groups of tracked apps.';

  @override
  String get cfgMsgConfigAdvanced => 'This file was customized by hand.';

  @override
  String get cfgMsgConfigAdvancedMember =>
      'A file in this folder was customized by hand.';

  @override
  String get cfgMsgConfigAlwaysAdvancedHook =>
      'Scripts are always edited as text.';

  @override
  String get cfgMsgConfigAlwaysAdvancedPatch =>
      'Patches are always edited as text.';

  @override
  String get cfgMsgConfigConflict =>
      'This file was changed somewhere else. Reload it before saving.';

  @override
  String get cfgMsgConfigFeatureUnknown => 'This option is not recognized.';

  @override
  String get cfgMsgConfigFeatureUserprivForced =>
      'Running builds with limited permissions is always on.';

  @override
  String get cfgMsgConfigFeaturesUserprivLocked =>
      'Running builds with limited permissions is always on.';

  @override
  String get cfgMsgConfigFormatVerificationFailed =>
      'The file could not be tidied safely, so it was not changed.';

  @override
  String get cfgMsgConfigInvalid => 'This setting is not valid.';

  @override
  String get cfgMsgConfigInvalidMakeopts =>
      'Enter a number of parallel jobs, such as 4.';

  @override
  String get cfgMsgConfigInvalidParams => 'The request was not valid.';

  @override
  String get cfgMsgConfigInvalidPath => 'This file location is not valid.';

  @override
  String get cfgMsgConfigInvalidValueType => 'This value has the wrong type.';

  @override
  String get cfgMsgConfigIoError => 'The file could not be read or written.';

  @override
  String get cfgMsgConfigLuaDisabled => 'Script settings are turned off.';

  @override
  String get cfgMsgConfigMakeoptsNoTruncate =>
      'A value above the slider maximum is kept as it is.';

  @override
  String get cfgMsgConfigMissingPackageEnv =>
      'A settings file used by an app is missing.';

  @override
  String get cfgMsgConfigPackageEnvUnreadable =>
      'A settings file used by an app could not be read.';

  @override
  String get cfgMsgConfigParseError =>
      'The file contains text that could not be understood.';

  @override
  String get cfgMsgConfigReadonlyFile => 'This file cannot be changed.';

  @override
  String get cfgMsgConfigReadonlyVariable => 'This setting cannot be changed.';

  @override
  String get cfgMsgConfigSymlinkRejected =>
      'Links to other files are not allowed here.';

  @override
  String get cfgMsgConfigSyntaxError =>
      'There is a writing mistake in this file.';

  @override
  String get cfgMsgConfigTextStateInvalid =>
      'This list contains something that could not be read.';

  @override
  String get cfgMsgConfigUnexpectedAssignment =>
      'There is an unexpected setting here.';

  @override
  String get cfgMsgConfigUnexpectedExpression =>
      'There is unexpected content here.';

  @override
  String get cfgMsgConfigUnexpectedFileKind =>
      'This file is not the expected type.';

  @override
  String get cfgMsgConfigUnexpectedSemicolon =>
      'There is an unexpected semicolon here.';

  @override
  String get cfgMsgConfigUnexpectedStatement =>
      'There is an unexpected instruction here.';

  @override
  String get cfgMsgConfigUnexpectedTarget =>
      'This item points to something unexpected.';

  @override
  String get cfgMsgConfigUnknownReposConfAttribute =>
      'This source setting is not recognized.';

  @override
  String get cfgMsgConfigUnknownVariable => 'This setting is not recognized.';

  @override
  String get cfgMsgConfigUnsupportedPath => 'This file is not supported.';

  @override
  String get diagPermissionNetwork =>
      'This app needs internet access to check for updates. Allow network access for its source.';

  @override
  String get diagPermissionGeneric =>
      'This app needs a permission that has not been granted yet.';

  @override
  String get diagSourceNotFound => 'The update source could not find this app.';

  @override
  String get diagSourceHttpError =>
      'The update source could not be reached or returned an error.';

  @override
  String get diagGeneric =>
      'UpgradeAll noticed a problem while checking this app.';

  @override
  String get channelStable => 'Stable';

  @override
  String get channelBeta => 'Beta';

  @override
  String get channelPrerelease => 'Preview';

  @override
  String get severityCritical => 'Critical';

  @override
  String get severityHigh => 'High';

  @override
  String get severityMedium => 'Medium';

  @override
  String get severityLow => 'Low';

  @override
  String get logLevelTrace => 'TRACE';

  @override
  String get logLevelDebug => 'DEBUG';

  @override
  String get logLevelInfo => 'INFO';

  @override
  String get logLevelWarn => 'WARN';

  @override
  String get logLevelError => 'ERROR';

  @override
  String get autogenTitle => 'Add apps automatically';

  @override
  String get autogenPreviewInstalled => 'Find apps on this device';

  @override
  String get autogenRefreshFdroid => 'Refresh F-Droid catalog';

  @override
  String get autogenPreviewFdroid => 'Match with F-Droid';

  @override
  String get autogenBridgeUnavailable =>
      'Adding apps automatically is not available on this connection.';

  @override
  String get autogenWorking => 'Working…';

  @override
  String autogenFdroidStatus(String source, int apps, int releases) {
    return 'F-Droid app list ($source): $apps apps, $releases versions';
  }

  @override
  String autogenCacheKey(String key) {
    return 'Saved catalog: $key';
  }

  @override
  String autogenScanStats(int seen, int returned, int system, int self) {
    return 'Checked $seen apps, kept $returned, skipped $system system apps and UpgradeAll itself ($self)';
  }

  @override
  String get autogenCandidates => 'Can be added';

  @override
  String get autogenSkipped => 'Skipped';

  @override
  String get autogenDiagnostics => 'Problems';

  @override
  String get autogenGithubSection => 'Generate from a GitHub repository';

  @override
  String get autogenGithubOwner => 'GitHub owner';

  @override
  String get autogenGithubRepo => 'GitHub repository';

  @override
  String get autogenAndroidPackage => 'Android package name';

  @override
  String get autogenDisplayName => 'Display name (optional)';

  @override
  String get autogenPreviewGithub => 'Preview GitHub app';

  @override
  String get autogenGithubIncomplete =>
      'Fill in the owner, repository and Android package name.';

  @override
  String get autogenFailed => 'Could not add apps.';

  @override
  String get autogenConfirmTitle => 'Add these apps?';

  @override
  String autogenTargetRepo(String repo) {
    return 'Saved to: $repo';
  }

  @override
  String get apply => 'Add';

  @override
  String get setupInstalledTitle => 'Set up installed apps';

  @override
  String setupPreviewUnavailable(String error) {
    return 'Could not load the list of installed apps: $error';
  }

  @override
  String setupApplyFailed(String error) {
    return 'Could not save your selection: $error';
  }

  @override
  String get setupInstalledFallback => 'Installed on this device';

  @override
  String get setupTrackSelected => 'Track selected apps';

  @override
  String get setupApplying => 'Saving…';

  @override
  String get migrationTitle => 'Import from old version';

  @override
  String get migrationFailed => 'Import from the old version failed';

  @override
  String get migrationPreparing => 'Preparing the old app database';

  @override
  String get migrationNoDatabase => 'No old version data found';

  @override
  String get migrationAlreadyDone => 'The old version was already imported';

  @override
  String migrationImported(int count) {
    return 'Legacy migration imported $count records';
  }

  @override
  String migrationTrackedAfter(int count) {
    return '$count tracked apps after import';
  }

  @override
  String migrationMissingDefinition(String id) {
    return 'No app information found for $id';
  }

  @override
  String get migrationStart => 'Start import';

  @override
  String get migrationRunning => 'Importing…';

  @override
  String get migrationBridgeUnavailable =>
      'Importing from the old version is not available on this connection.';

  @override
  String get migrationReady =>
      'Bring over the apps you tracked in UpgradeAll 0.x.';

  @override
  String get migrationReports => 'Import results';

  @override
  String migrationReportImported(String message, int count) {
    return '$message • imported $count';
  }

  @override
  String migrationWarning(String message) {
    return 'Note: $message';
  }

  @override
  String get taskInstallAndroidOnly =>
      'Installing is only available in the Android app.';

  @override
  String get taskInstalling => 'Installing…';

  @override
  String get taskChooseSaveLocation => 'Choose where to save…';

  @override
  String get taskOpening => 'Opening…';

  @override
  String get taskMoreInstallOptions => 'More install options';

  @override
  String get taskSaveTo => 'Save to…';

  @override
  String get taskOpenWith => 'Open with another app';

  @override
  String get taskWorking => 'Working…';

  @override
  String get taskInstall => 'Install';

  @override
  String get taskSaved => 'Saved to the chosen location.';

  @override
  String get taskModuleInstalled =>
      'Module installed. Restart your device to activate it.';

  @override
  String get taskInstalled => 'Installed successfully.';

  @override
  String get taskOpened => 'Opened with another app.';

  @override
  String get taskSaveCancelled => 'Save cancelled.';

  @override
  String get taskInstallCancelled => 'Install cancelled.';

  @override
  String get taskSaveFailed => 'Save failed';

  @override
  String get taskOpenFailed => 'Open failed';

  @override
  String get taskInstallFailed => 'Install failed';

  @override
  String taskFailureDetail(String prefix, String detail) {
    return '$prefix: $detail';
  }

  @override
  String get show => 'Show';

  @override
  String get hide => 'Hide';

  @override
  String get serverUnreachable =>
      'Cannot reach the server. Check the connection and try again.';

  @override
  String get errorDetailHidden => 'Please try again.';

  @override
  String get autogenSkipDuplicate => 'This app was listed more than once.';

  @override
  String get discoverInvalidReason =>
      'This app\'s information could not be read.';

  @override
  String get setupCapCheckUpdates => 'Check for updates';

  @override
  String get setupCapDownload => 'Download';

  @override
  String get setupCapDownloadFree => 'Download free apps';

  @override
  String get setupCapDownloadPaid => 'Download paid apps';

  @override
  String get setupCapVersionHistory => 'See past versions';

  @override
  String get setupCapHigherRateLimit => 'Fewer request limits';

  @override
  String get setupCapPrivateProjects => 'Access private projects';

  @override
  String get setupCapInstalledVersion => 'Read the installed version';

  @override
  String get setupCapInstallModule => 'Install modules';

  @override
  String get setupModeAnonymous => 'Without signing in';

  @override
  String get setupModeAccount => 'Signed in with an account';

  @override
  String get setupModeToken => 'Access key';

  @override
  String get setupModeCookie => 'Browser sign-in';

  @override
  String get setupModeWebLogin => 'Web sign-in';

  @override
  String get setupModeDispenser => 'Shared sign-in service';

  @override
  String get setupModeRoot => 'Uses root access';

  @override
  String get setupModeFallback => 'Backup sign-in';

  @override
  String get setupPrefDispenserUrl => 'Shared sign-in service address';

  @override
  String get autogenSourceCache => 'saved copy';

  @override
  String get autogenSourceRefreshed => 'just updated';

  @override
  String get autogenSourceStale => 'older saved copy';

  @override
  String get diagNotCheckedYet => 'Not checked yet';

  @override
  String get summaryNoTrackedApps => 'No apps tracked yet';

  @override
  String get diagnosticDetails => 'Details';

  @override
  String get diagnosticCopyDetails => 'Copy details';

  @override
  String get backupTitle => 'Backup & restore';

  @override
  String get backupEntryBody =>
      'Save your settings and tracked apps to a file or a WebDAV server, or restore them';

  @override
  String get permissionsTitle => 'Permissions';

  @override
  String permissionsSummaryPending(int count) {
    return '$count waiting for your approval';
  }

  @override
  String permissionsSummaryAllGranted(int count) {
    return 'All $count allowed';
  }

  @override
  String get permissionsSummaryNone => 'Nothing needs approval';

  @override
  String get permissionsIntro =>
      'Sources and app scripts ask before they use the network or run. Allow only what you trust.';

  @override
  String get permissionsScriptsSection => 'App scripts';

  @override
  String get permissionsSourcesSection => 'Sources';

  @override
  String get permissionAllowNetworkBody =>
      'Lets the update scripts inside apps reach the internet. Without it, those apps cannot check for new versions.';

  @override
  String permissionConnectHost(String host) {
    return 'Connect to $host';
  }

  @override
  String permissionUseSource(String name) {
    return 'Use the $name source';
  }

  @override
  String permissionInstallPackage(String package) {
    return 'Install $package';
  }

  @override
  String get permissionHookPostsync => 'Run scripts after syncing';

  @override
  String get permissionHookRepoPostsync =>
      'Run repository scripts after syncing';

  @override
  String permissionBridge(String name) {
    return 'Use the $name connection';
  }

  @override
  String get permissionGrantAction => 'Allow';

  @override
  String get permissionsEmpty => 'No permissions have been requested.';

  @override
  String devicesCount(int count) {
    return '$count devices';
  }

  @override
  String get settingsBackgroundNotifications => 'Background & notifications';

  @override
  String get settingsInstallation => 'Installation';

  @override
  String backgroundSummaryEvery(String state, int hours) {
    return '$state · every $hours h';
  }

  @override
  String get backgroundSummaryOn => 'On';

  @override
  String get backgroundSummaryOff => 'Off';

  @override
  String get backgroundSummaryAndroidOnly => 'Available on Android';

  @override
  String get installerSystemName => 'System installer';

  @override
  String get installerShizukuName => 'Shizuku';

  @override
  String get installerRootName => 'Root';

  @override
  String get permissionBannerGranted => 'Internet access allowed';

  @override
  String get permissionBannerManage => 'Tap to manage permissions';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String errorRepositoryNotSynced(String repo) {
    return 'The repository $repo has not been synced yet. Sync it from Discover packages, then try again.';
  }

  @override
  String get errorRepositoryNotSyncedUnknown =>
      'A repository has not been synced yet. Sync it from Discover packages, then try again.';

  @override
  String get errorRepoSyncGitUnavailable =>
      'The repository could not be downloaded because Git is not available on this device.';

  @override
  String get errorNetworkFailed =>
      'Could not reach the network. Check the connection and try again.';

  @override
  String get errorGithubRateLimited =>
      'GitHub API rate limit reached. Add a GitHub token in Sources or try again later.';

  @override
  String get errorSourceAuthRequired =>
      'The update source requires authentication. Check its account or token in Sources.';

  @override
  String get errorInvalidProxy =>
      'The configured HTTP proxy URL is invalid. Check your proxy settings.';

  @override
  String get errorTlsFailed =>
      'Secure connection (TLS/certificate) failed. Check your network, system clock, or TLS settings.';

  @override
  String discoverSyncFailedBanner(String alias, String error) {
    return 'Could not sync $alias. $error';
  }

  @override
  String get discoverSyncFailedUnknown =>
      'The sync did not finish, so no apps were downloaded. Try again.';

  @override
  String get autogenApply => 'Add all listed apps';

  @override
  String autogenApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps added',
      one: '1 app added',
    );
    return '$_temp0';
  }

  @override
  String get autogenPackagesToWrite => 'Apps to add:';

  @override
  String get autogenApplyAction => 'Add';

  @override
  String autogenSkipCovered(String repo) {
    return 'Already provided by $repo. You can track that app instead.';
  }

  @override
  String get autogenSkipCoveredUnknown =>
      'Already provided by another source. You can track that app instead.';

  @override
  String get autogenSkipOther => 'Skipped';

  @override
  String get autogenOpenExisting => 'Open';

  @override
  String get autogenTrackFailed => 'Could not track this app. Try again.';

  @override
  String get fdroidRefreshNeedsPermission =>
      'Refreshing the F-Droid catalog needs permission to use F-Droid and connect to f-droid.org.';

  @override
  String get autogenCandidatesTitle => 'Apps you can add';

  @override
  String get webSignInTitle => 'Sign in to UpgradeAll';

  @override
  String get webSignInBody => 'Enter the access token set on this server.';

  @override
  String get webSignInTokenLabel => 'Access token';

  @override
  String get webSignInTokenHint => 'Paste your server token';

  @override
  String get webSignInTokenRequired => 'Please enter the server access token.';

  @override
  String get webSignInAction => 'Sign in';

  @override
  String get webSignOutAction => 'Sign out';

  @override
  String get statusUnknown => 'Unknown';

  @override
  String get statusUnknownLine => 'Installed version unknown';

  @override
  String unknownStatusWithLatestLine(String latest) {
    return 'Latest $latest · installed version unknown';
  }

  @override
  String get sectionStatusUnknown => 'Status unknown';

  @override
  String statusUnknownSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count packages have unknown status',
      one: '1 package has unknown status',
    );
    return '$_temp0';
  }

  @override
  String get webStaleDataTitle => 'Showing saved data';

  @override
  String webStaleDataBody(String error) {
    return 'Could not refresh from the server. Tap to try again. $error';
  }

  @override
  String get webRetryAction => 'Retry';

  @override
  String get webSignInUnauthorized =>
      'That token was not accepted. Check the access token set on the server.';

  @override
  String get webSignInForbidden =>
      'This server does not allow connections from your network address.';

  @override
  String get backupConfirmTitle => 'Restore backup?';

  @override
  String backupConfirmBody(String source, int count, String created) {
    return '$source contains $count files$created.\n\nRestoring overwrites the matching settings files on this device. Files not in the backup are kept.';
  }

  @override
  String backupConfirmCreated(String date) {
    return ' (created $date)';
  }

  @override
  String backupConfirmLocalRecipes(int count) {
    return 'Local or generated package files: $count';
  }

  @override
  String get backupConfirmScriptsWarning =>
      'Warning: this backup includes scripts that can run inside UpgradeAll:';

  @override
  String backupConfirmPermissions(int count) {
    return 'Permission grants in this backup ($count):';
  }

  @override
  String get backupConfirmRestorePermissions =>
      'Also restore these permission grants';

  @override
  String get backupCancel => 'Cancel';

  @override
  String get backupRestoreAction => 'Restore';

  @override
  String get backupSourceDefault => 'The backup';

  @override
  String backupWarningsTitle(int count) {
    return 'Notes ($count):';
  }

  @override
  String backupRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return 'Restored $_temp0.';
  }

  @override
  String backupRestoredSkipped(int count, String skipped) {
    return 'Restored $count files. Skipped: $skipped.';
  }

  @override
  String backupSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return 'Backup saved ($_temp0).';
  }

  @override
  String backupTooLarge(int limit) {
    return 'The backup is too large to save or restore (limit $limit MB).';
  }

  @override
  String get backupPermissionsNotRestored =>
      'Permission grants weren\'t restored. Your current permissions on this device were kept.';

  @override
  String get backupFilePermissions => 'Permission grants';

  @override
  String get backupFileSources => 'App source settings';

  @override
  String get backupFileTrackedApps => 'Tracked apps';

  @override
  String backupWarningItem(String file, String message) {
    return '$file: $message';
  }

  @override
  String get backupKeptCredentials =>
      'Kept the sign-in credentials already saved on this device.';

  @override
  String get backupRemovedCredentials =>
      'Removed sign-in credentials because backups do not include secrets. You may need to enter them again after restoring.';

  @override
  String get backupPossibleSecret =>
      'This file may contain a secret access token. Keep the backup private and move the token to secure storage.';

  @override
  String get backupPortableSources =>
      'Adjusted the saved location of an app source so this backup can be used on another device.';

  @override
  String get backupSkippedLink =>
      'This link to another file or folder was not backed up.';

  @override
  String get backupSkippedBinary =>
      'This file was not backed up because it is not a text file.';

  @override
  String get backupWarningUnknown =>
      'There was a problem with part of this backup. Check your backup and restored settings.';

  @override
  String get backupUnknownDate => 'unknown date';

  @override
  String backupDateTime(String date, String time) {
    return '$date, $time';
  }

  @override
  String get backupListSeparator => ', ';

  @override
  String get backupSentenceSeparator => ' ';

  @override
  String get taskInstallUnverifiedTitle => 'Confirm unverified installation';

  @override
  String get taskInstallUnverifiedBody =>
      'This APK has no published checksum and was not verified as downloaded over HTTPS. Only continue if you trust the source.';

  @override
  String get taskInstallUnverifiedConfirm => 'Install anyway';

  @override
  String get taskInstallErrorUnverifiedConfirmationRequired =>
      'Confirmation is required because this APK has no checksum and was not verified over HTTPS.';

  @override
  String get taskInstallErrorPlanMissing =>
      'This download cannot be installed directly. Use “Open with another app” or “Save to…”.';

  @override
  String get taskInstallErrorSha256Mismatch =>
      'The downloaded file failed verification. Please download it again.';

  @override
  String get taskInstallErrorArtifactMissing =>
      'The downloaded file is no longer available. Please download it again.';

  @override
  String get taskInstallErrorArtifactChanged =>
      'The downloaded file changed after download. Please download it again.';

  @override
  String get taskInstallErrorTaskNotReady =>
      'This download is no longer waiting for installation.';

  @override
  String get taskInstallErrorPermissionRequired =>
      'Allow UpgradeAll to install unknown apps in system settings, then try again.';

  @override
  String get taskInstallErrorPackageMismatch =>
      'This APK does not match the tracked app’s package name and was blocked.';

  @override
  String get taskInstallErrorInvalidArtifact =>
      'The downloaded file is not a valid APK package.';

  @override
  String get taskInstallErrorNoHandler =>
      'No app on this device can open this file.';

  @override
  String get taskInstallErrorRootUnavailable =>
      'Root access is unavailable. Choose another installer in Settings.';

  @override
  String get taskInstallErrorShizukuUnavailable =>
      'Shizuku is unavailable or not authorized. Open Shizuku or choose another installer in Settings.';

  @override
  String get taskOpenWithoutPlanTitle => 'Open with another app?';

  @override
  String get taskOpenWithoutPlanBody =>
      'UpgradeAll cannot install this file directly. You can try opening it with another app. Only continue if you trust the source.';

  @override
  String get taskOpenWithoutPlanConfirm => 'Open with another app';

  @override
  String get taskOpenCancelled => 'Opening cancelled.';

  @override
  String get taskInstallPermissionTitle => 'Allow UpgradeAll to install apps';

  @override
  String get taskInstallPermissionBody =>
      'Android needs your permission before UpgradeAll can install apps. Open settings and turn on \"Allow from this source\". When you come back, the installation will continue.';

  @override
  String get taskInstallOpenPermissionSettings => 'Open settings';

  @override
  String get taskInstallPermissionStillDenied =>
      'UpgradeAll is still not allowed to install apps. You can open settings again or save the file.';

  @override
  String get taskInstallPermissionSettingsFailed =>
      'Could not open Android settings. Allow UpgradeAll to install unknown apps in system settings, then try again.';

  @override
  String get setupReviewPermissions => 'Review permissions';

  @override
  String get downloadAction => 'Download';

  @override
  String updateCheckReadyToDownload(String version) {
    return 'Latest version $version is ready to download';
  }

  @override
  String get updateCheckDownloadReady => 'An update is ready to download';

  @override
  String get updateCheckUpToDate => 'Already up to date';

  @override
  String get updateCheckNoCandidates => 'No downloadable version found';

  @override
  String permissionsRequiredCount(int count) {
    return '$count permissions required';
  }

  @override
  String get submittedTask => 'Added to your tasks.';

  @override
  String get permissionsGranted => 'Permissions allowed';

  @override
  String updateChecksFailed(int failed, int total, String detail) {
    return 'Could not check $failed of $total apps. $detail';
  }

  @override
  String get installAvailability => 'Other ways to install';

  @override
  String get httpTimeoutTitle => 'Request timeout';

  @override
  String get httpTimeoutBody =>
      'How long to wait for a source to answer. Try 60 seconds on a slow connection.';

  @override
  String get httpTimeoutUnit => 's';

  @override
  String get httpTimeoutInvalid => 'At least 1';

  @override
  String httpTimeoutSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get sourcesAccess => 'Permissions & devices';

  @override
  String get webdavSaveFailed => 'Could not save the WebDAV settings.';

  @override
  String get webSignInUnreachable =>
      'Could not reach the server. Check that it is running and try again.';

  @override
  String get autogenPasteUrlBody =>
      'Fill in the form from a GitHub or GitLab link';

  @override
  String get addPackageUnknownBody =>
      'Check the link, or add the app another way below.';

  @override
  String get settingsNetworkTls => 'Server, network & TLS';

  @override
  String get settingsNetworkTlsBody =>
      'Certificate trust order, custom CA certificates, and local RPC server';

  @override
  String get networkTlsTitle => 'Server, network & TLS';

  @override
  String get tlsSectionTitle => 'TLS & certificates';

  @override
  String get tlsPriorityTitle => 'Certificate trust order';

  @override
  String get tlsPriorityBody =>
      'Choose whether to trust operating system certificates (including private CAs) or built-in root certificates first.';

  @override
  String get tlsPrioritySystem => 'System first';

  @override
  String get tlsPriorityBuiltin => 'Built-in first';

  @override
  String get tlsExtraCaTitle => 'Custom CA certificates';

  @override
  String get tlsExtraCaBody =>
      'Add PEM or DER certificate file paths trusted for HTTPS requests.';

  @override
  String get tlsExtraCaEmpty => 'No custom CA certificates configured.';

  @override
  String get tlsExtraCaAdd => 'Add certificate path';

  @override
  String get tlsExtraCaAddTitle => 'Add custom CA certificate';

  @override
  String get tlsExtraCaPathLabel => 'Certificate file path';

  @override
  String get tlsExtraCaPathHint => 'e.g. /etc/ssl/certs/my-ca.pem';

  @override
  String get tlsExtraCaPathInvalid => 'Enter a valid certificate file path.';

  @override
  String get tlsSaveAction => 'Save TLS settings';

  @override
  String get tlsSaved => 'TLS settings saved.';

  @override
  String get serverSectionTitle => 'Local RPC server';

  @override
  String get serverUnavailableNote =>
      'Local RPC server controls are only available when running against a local getter instance.';

  @override
  String serverStatusRunning(String address) {
    return 'Running on $address';
  }

  @override
  String get serverStatusStopped => 'Stopped';

  @override
  String get serverStartAction => 'Start';

  @override
  String get serverStopAction => 'Stop';

  @override
  String get serverExposeTitle => 'Expose on local network';

  @override
  String get serverExposeBody =>
      'Listen on all network interfaces (0.0.0.0) instead of localhost only.';

  @override
  String get serverAdvancedToggle => 'Advanced address & token';

  @override
  String get serverBindLabel => 'Bind address (optional)';

  @override
  String get serverBindHint => '127.0.0.1:7420 or 0.0.0.0:7420';

  @override
  String get serverBindInvalid =>
      'Enter a valid host:port address (for example 127.0.0.1:7420 or [::1]:7420).';

  @override
  String get serverTokenLabel => 'Shared auth token (optional)';

  @override
  String get serverTokenHint => 'Leave empty to keep current token';

  @override
  String get serverTokenConfigured => 'A shared auth token is configured.';

  @override
  String get serverTokenClear => 'Clear token';

  @override
  String get serverAllowlistTitle => 'Restrict by IP allowlist';

  @override
  String get serverAllowlistBody =>
      'Only accept RPC connections from listed IP addresses or CIDR ranges.';

  @override
  String get serverAllowlistEmpty => 'No allowed IPs added yet.';

  @override
  String get serverAllowlistAdd => 'Add IP or subnet';

  @override
  String get serverAllowlistAddTitle => 'Add allowed IP or CIDR';

  @override
  String get serverAllowlistInputLabel => 'IP address or CIDR';

  @override
  String get serverAllowlistInputHint => '192.168.1.0/24 or 10.0.0.5';

  @override
  String get serverAllowlistInvalid =>
      'Enter a valid IPv4/IPv6 address or CIDR range.';

  @override
  String get serverSaveAction => 'Save server settings';

  @override
  String get serverSaved => 'Server settings saved.';

  @override
  String get serverSavedRestartNote =>
      'Server settings saved. Restart the server to apply changes.';

  @override
  String get backupConfirmPreferences =>
      'Includes app preferences (theme, language, timeout). Passwords and tokens are never included.';

  @override
  String get backupReplaceModeTitle => 'Replace existing configuration';

  @override
  String get backupReplaceModeBody =>
      'Removes local configuration files that are not in this backup. Leave off to merge safely.';

  @override
  String get backupReplaceConfirmTitle => 'Replace existing configuration?';

  @override
  String get backupReplaceConfirmBody =>
      'This will delete local configuration files that are not present in the backup. Passwords and tokens are not affected. Continue?';

  @override
  String get backupReplaceConfirmAction => 'Replace and restore';

  @override
  String backupRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Removed $count extra files.',
      one: 'Removed 1 extra file.',
    );
    return '$_temp0';
  }

  @override
  String get backupPreferencesRestored => 'App preferences restored.';

  @override
  String get webdavDesktopPasswordNote =>
      'On desktop, the WebDAV password is kept in memory for this session and is never included in backups.';

  @override
  String get backupConfirmOtherPermission => 'Other permission';

  @override
  String get readyToInstall => 'Ready to install';

  @override
  String get abiMismatchTitle => 'Wrong package architecture';

  @override
  String abiMismatchAndroid(String abi, String abis) {
    return 'This UpgradeAll package does not contain the getter library for this device\'s architecture. Device architecture: $abi (supported: $abis). Download the UpgradeAll APK for $abi, or the universal APK.';
  }

  @override
  String abiMismatchLinux(String arch) {
    return 'This UpgradeAll package does not match this device\'s architecture, so getter cannot start. Device architecture: $arch. Download the UpgradeAll-$arch.AppImage.';
  }

  @override
  String get discoverAppsAction => 'Discover apps';

  @override
  String get sourcesManagementTooltip => 'Manage sources';

  @override
  String get libraryLastCheckedJustNow => 'Last checked: just now';

  @override
  String libraryLastCheckedMinutes(int minutes) {
    return 'Last checked: ${minutes}m ago';
  }

  @override
  String libraryLastCheckedHours(int hours) {
    return 'Last checked: ${hours}h ago';
  }

  @override
  String get libraryLastCheckedNotYet => 'Not checked yet';

  @override
  String libraryInProgressHeader(int count) {
    return 'In progress - $count';
  }

  @override
  String libraryUpdatesAvailableBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count updates available',
      one: '1 update available',
    );
    return '$_temp0';
  }

  @override
  String libraryUpToDateHeader(int count) {
    return 'Up to date - $count';
  }

  @override
  String libraryAllAppsHeader(int count) {
    return 'Apps - $count';
  }

  @override
  String libraryRecentTasksHeader(int count) {
    return 'Recent tasks - $count';
  }

  @override
  String get librarySortName => 'Sort: Name';

  @override
  String get librarySortStatus => 'Sort: Status';

  @override
  String get librarySortSource => 'Sort: Source';

  @override
  String get discoverSearchOrPasteHint =>
      'Search apps or paste a GitHub / GitLab / F-Droid URL';

  @override
  String get discoverDirectAddTitle => 'Add from pasted URL or ID';

  @override
  String get discoverDirectAddAction => 'Add now';

  @override
  String get discoverScanInstalledApps => 'Scan installed apps';

  @override
  String get discoverStarredTitle => 'Starred repositories';

  @override
  String get discoverStarredEmpty => 'No starred repositories found.';

  @override
  String get discoverStarredLoadMore => 'Load more';

  @override
  String get discoverStarredAdded => 'Added';

  @override
  String get discoverStarredAdd => 'Add';

  @override
  String discoverBindPatTitle(String provider) {
    return 'Bind $provider account (PAT)';
  }

  @override
  String get discoverBindPatBody =>
      'Bind a read-only Personal Access Token to browse your starred repositories and raise API rate limits.';

  @override
  String discoverBindPatRejectedBody(String provider) {
    return 'The saved token was rejected by $provider. Bind a new read-only Personal Access Token to continue.';
  }

  @override
  String get discoverBindPatButton => 'Bind PAT';

  @override
  String get discoverChangePatButton => 'Update PAT';

  @override
  String discoverCreatePatLink(String provider) {
    return 'Create read-only token on $provider';
  }

  @override
  String get discoverPatFieldLabel => 'Personal Access Token';

  @override
  String get discoverGitlabHostLabel => 'GitLab host (optional)';

  @override
  String get discoverGitlabHostHint => 'https://gitlab.com';

  @override
  String discoverPatSaved(String provider) {
    return '$provider token saved';
  }

  @override
  String get tokenScopesCheckButton => 'Check scopes';

  @override
  String tokenScopesDialogTitle(String provider) {
    return '$provider token permissions';
  }

  @override
  String get tokenScopesInfoTooltip => 'Show raw scope IDs';

  @override
  String get tokenScopesRawIdsHeader => 'Raw scope IDs';

  @override
  String get tokenScopesAccountLabel => 'Account';

  @override
  String get tokenScopesTokenNameLabel => 'Token name';

  @override
  String get tokenScopesTokenKindLabel => 'Token type';

  @override
  String get tokenScopesKindFineGrained => 'Fine-grained PAT';

  @override
  String get tokenScopesKindClassic => 'Classic PAT';

  @override
  String get tokenScopesKindGitlab => 'GitLab PAT';

  @override
  String get tokenScopesRateLimitLabel => 'API rate limit';

  @override
  String tokenScopesRateLimitValue(int remaining, int limit) {
    return '$remaining / $limit remaining';
  }

  @override
  String get tokenScopesExpiresLabel => 'Expires';

  @override
  String get tokenScopesStatusLabel => 'Status';

  @override
  String get tokenScopesStatusActive => 'Active';

  @override
  String get tokenScopesStatusRevoked => 'Revoked';

  @override
  String get tokenScopesStatusInactive => 'Inactive';

  @override
  String get tokenScopesPermissionsHeader => 'Permissions';

  @override
  String get tokenScopesStarredAccessGranted =>
      'Read starred repositories (verified)';

  @override
  String get tokenScopesStarredAccessDenied =>
      'Starred repositories access not granted';

  @override
  String get tokenScopesNoRawIds =>
      'No explicit OAuth scope headers (fine-grained token)';

  @override
  String get scopeDescReadApi => 'Read-only API access';

  @override
  String get scopeDescApi => 'Full API read/write access';

  @override
  String get scopeDescReadUser => 'Read user profile';

  @override
  String get scopeDescReadRepository => 'Read repository contents';

  @override
  String get scopeDescReadRegistry => 'Read container registry';

  @override
  String get scopeDescRepo => 'Full control of public and private repositories';

  @override
  String get scopeDescPublicRepo => 'Access public repositories';

  @override
  String get scopeDescReadOrg => 'Read organization info';

  @override
  String get scopeDescReadPackages => 'Read packages';

  @override
  String get scopeDescStarringRead => 'Read starred repositories';

  @override
  String get scopeDescPublicReadOnly =>
      'Read-only access to public repositories';

  @override
  String get scopeDescOther => 'Other permission';

  @override
  String get sourceGroupAppStores => 'App stores';

  @override
  String get sourceGroupCodeHosting => 'Code hosting';

  @override
  String get copiedToClipboard => 'Copied to clipboard';

  @override
  String get checkUpdates => 'Check for updates';

  @override
  String get taskInstallOpenSettings => 'Open settings';

  @override
  String get libraryEmptyTitle => 'No tracked apps yet';

  @override
  String get unsavedChangesTitle => 'Unsaved changes';

  @override
  String get unsavedChangesBody =>
      'Do you want to save your changes before leaving?';

  @override
  String get unsavedChangesSaveAndLeave => 'Save & leave';

  @override
  String get unsavedChangesDiscardAndLeave => 'Discard & leave';

  @override
  String get unsavedChangesKeepEditing => 'Keep editing';

  @override
  String get sectionUnusedDependencies => 'Unused dependencies';

  @override
  String unusedDependenciesCount(int count) {
    return 'Unused dependencies ($count)';
  }

  @override
  String get unusedDependencySubtitle => 'No longer needed by any app';

  @override
  String get uninstallAll => 'Uninstall all';

  @override
  String get uninstallAction => 'Uninstall';

  @override
  String get keepDependencyAction => 'Keep';

  @override
  String get uninstallAllConfirmTitle => 'Uninstall unused dependencies?';

  @override
  String uninstallAllConfirmBody(int count) {
    return 'This will uninstall $count unused dependencies that are no longer required by any installed app.';
  }

  @override
  String uninstallDependencyDone(String name) {
    return 'Uninstalled $name';
  }

  @override
  String uninstallAllDone(int count) {
    return 'Uninstalled $count unused dependencies';
  }

  @override
  String keepDependencyDone(String name) {
    return 'Kept $name as manually installed';
  }

  @override
  String get detailDependencies => 'Dependencies';

  @override
  String get detailRequiredBy => 'Required by';

  @override
  String get autoInstalledDependencyBadge => 'Auto-installed as dependency';

  @override
  String get keepAsManualAction => 'Keep as manually installed';

  @override
  String get dependencyMissing => 'Not installed';

  @override
  String get dependencyConflictTitle => 'Version dependency conflict';

  @override
  String get telegramSourceTitle => 'Telegram Channel source';

  @override
  String get telegramSourceSubtitle =>
      'Subscribe to public or joined private Telegram channels as software sources.';

  @override
  String get telegramModeMtprotoRecommended => 'MTProto mode (Recommended)';

  @override
  String get telegramModeAnonymousPublic => 'Anonymous public mode';

  @override
  String get telegramAnonymousModeDescription =>
      'Scrapes public https://t.me/s/<channel> without login. Supports update tracking, opening posts in Telegram, and extracting direct external download links. Direct Telegram attachment downloads and private channels require MTProto mode (Recommended).';

  @override
  String get telegramApiGuideTitle => 'How to get your own api_id & api_hash';

  @override
  String get telegramApiGuideSteps =>
      'UpgradeAll never bundles shared API credentials.\n1. Open https://my.telegram.org/apps and sign in with your Telegram phone number.\n2. Click \"API development tools\" and create an app (any title/short name, platform: Other/Desktop).\n3. Copy App api_id and App api_hash and paste them below (stored locally in encrypted credentials, never shared).';

  @override
  String get telegramApiGuideOpenPortal => 'Open my.telegram.org/apps';

  @override
  String get telegramApiIdLabel => 'App api_id';

  @override
  String get telegramApiHashLabel => 'App api_hash';

  @override
  String get telegramPhoneLabel =>
      'Telegram phone number (international format)';

  @override
  String get telegramSendCodeButton => 'Send login code';

  @override
  String get telegramLoginCodeLabel => 'Telegram login code';

  @override
  String get telegramVerifyCodeButton => 'Verify login code';

  @override
  String get telegramTwoFactorPasswordLabel => '2FA cloud password';

  @override
  String get telegramVerifyPasswordButton => 'Verify 2FA password';

  @override
  String get telegramSignOutButton => 'Sign out';

  @override
  String get telegramMtprotoAuthorizedStatus =>
      'MTProto signed in (direct resumable downloads enabled)';

  @override
  String get telegramLoginCodeSent =>
      'Login code sent to your Telegram app. Enter it below.';

  @override
  String get telegramTwoFactorRequired =>
      'Two-step verification enabled. Enter your 2FA cloud password.';

  @override
  String get telegramMtprotoSignedIn => 'Telegram MTProto sign-in succeeded.';

  @override
  String get telegramMtprotoSignedOut => 'Signed out of Telegram MTProto.';

  @override
  String get telegramValidationApiIdRequired =>
      'Enter a valid positive integer App api_id from https://my.telegram.org/apps.';

  @override
  String get telegramValidationApiHashRequired =>
      'Enter your App api_hash from https://my.telegram.org/apps.';

  @override
  String get telegramValidationPhoneRequired =>
      'Enter your Telegram phone number in international format (e.g. +8613800138000).';

  @override
  String get telegramValidationCodeRequired =>
      'Enter the login code sent to your Telegram app.';

  @override
  String get telegramValidationPasswordRequired =>
      'Enter your Telegram 2FA cloud password.';

  @override
  String get telegramChannelInputLabel =>
      'Telegram Channel (@channel, t.me/<channel>, t.me/c/<id>)';

  @override
  String get telegramFileRegexLabel => 'Filename regex (optional)';

  @override
  String get telegramVersionRegexLabel => 'Version regex (optional)';

  @override
  String telegramDetectedPublicChannel(String channel) {
    return 'Detected public channel: $channel';
  }

  @override
  String telegramDetectedPrivateChannel(String channel) {
    return 'Detected private channel ($channel) — requires MTProto mode (Recommended)';
  }

  @override
  String get telegramUnsavedChangesTitle => 'Unsaved Telegram setup changes';

  @override
  String get telegramUnsavedChangesBody =>
      'You have unsaved input in the Telegram setup form. Leave without saving?';

  @override
  String get telegramUnsavedKeepEditing => 'Keep editing';

  @override
  String get telegramUnsavedDiscardAndExit => 'Discard and exit';

  @override
  String sourcesPlatformGroup(String platform, int count) {
    return '$platform sources ($count)';
  }

  @override
  String get sourcesAllPlatforms => 'Software sources';

  @override
  String get sourcesOtherPlatformRepositories =>
      'Repositories for other platforms';

  @override
  String get discoverPlatformFilter => 'Filter by platform';

  @override
  String get discoverAllPlatforms => 'All platforms';

  @override
  String get syspkgTitle => 'System package managers';

  @override
  String get syspkgDescription =>
      'Read installed software directly from local package databases and check for updates without administrator privileges.';

  @override
  String get syspkgAllPlatforms => 'All platforms';

  @override
  String get syspkgDetected => 'Detected';

  @override
  String get syspkgNotDetected => 'Not detected';

  @override
  String get syspkgCheckUpdates => 'Check for updates';

  @override
  String get syspkgSearch => 'Search installed packages';

  @override
  String get syspkgUpdatesOnly => 'Updates only';

  @override
  String get syspkgNoManagers => 'No package managers detected on this device.';

  @override
  String get syspkgEmpty => 'No matching packages.';

  @override
  String get syspkgInstall => 'Install';

  @override
  String get syspkgUpgrade => 'Upgrade';

  @override
  String get syspkgPackageName => 'Package name';

  @override
  String get syspkgScopeUser => 'Current user';

  @override
  String get syspkgScopeSystem => 'System-wide';

  @override
  String get syspkgPermissionNotice =>
      'The operation starts without administrator privileges. If permission is denied, the system will ask for authorization.';

  @override
  String syspkgInstallPackage(String package) {
    return 'Install $package';
  }

  @override
  String syspkgUpgradePackage(String package) {
    return 'Upgrade $package';
  }

  @override
  String syspkgSuccess(String package) {
    return 'Completed the operation for $package.';
  }

  @override
  String syspkgSuccessElevated(String package, String method) {
    return 'Completed the operation for $package with authorization through $method.';
  }

  @override
  String syspkgFailed(String package) {
    return 'The operation for $package failed.';
  }

  @override
  String syspkgVersionUpdate(String current, String latest) {
    return '$current → $latest';
  }

  @override
  String syspkgInstalledVersion(String current) {
    return 'Installed: $current';
  }

  @override
  String get syspkgFreeBsdPorts => 'FreeBSD Ports';

  @override
  String get platformFreeBsd => 'FreeBSD';

  @override
  String get remoteHostsTitle => 'Remote hosts';

  @override
  String get remoteHostsSubtitle =>
      'Run update checks, dependency, download and install commands on other machines over SSH';

  @override
  String get remoteHostAdd => 'Add remote host';

  @override
  String get remoteHostEdit => 'Edit remote host';

  @override
  String get remoteHostDelete => 'Delete remote host';

  @override
  String get remoteHostsEmpty => 'No remote hosts yet';

  @override
  String get remoteHostLabel => 'Name';

  @override
  String get remoteHostAddress => 'Host';

  @override
  String get remoteHostPort => 'Port';

  @override
  String get remoteHostUser => 'Username';

  @override
  String get remoteHostCredential => 'SSH key';

  @override
  String get remoteHostCredentialDefault => 'Default SSH keys and agent';

  @override
  String get remoteShellCommand => 'Custom remote shell command';

  @override
  String get remoteShellCommandHint =>
      'Optional. Any command that runs something on the remote host, for example: tailscale ssh user@host';

  @override
  String get remoteHostCacheDir => 'Remote cache directory';

  @override
  String get remoteHostCacheDirHint =>
      'Optional. Leave empty to use the remote system\'s cache directory';

  @override
  String get remoteHostDataDir => 'Remote getter data directory';

  @override
  String get remoteOperation => 'Operation';

  @override
  String get remoteOpCheck => 'Check updates';

  @override
  String get remoteOpDeps => 'Show dependencies';

  @override
  String get remoteOpDepclean => 'Clean unused dependencies';

  @override
  String get remoteOpDownload => 'Download';

  @override
  String get remoteOpInstall => 'Install or upgrade';

  @override
  String get remotePackageId => 'Package ID';

  @override
  String get remoteCustomArgs => 'Custom getter arguments';

  @override
  String get remoteCustomArgsHint =>
      'Optional. Overrides the operation, for example: app check category/package';

  @override
  String get remoteEphemeral =>
      'Remove the temporary getter from the remote host afterwards';

  @override
  String get remoteRun => 'Run on remote host';

  @override
  String get remoteResult => 'Result';

  @override
  String get remoteSave => 'Save';

  @override
  String get remoteCancel => 'Cancel';

  @override
  String get diagDownloadIntegrityFailed =>
      'Downloaded file failed integrity verification and was discarded. Please retry the download.';

  @override
  String get appimageTitle => 'AppImage';

  @override
  String get appimageDescription =>
      'Track AppImage files on this computer, see their version, and update them by replacing the file. Updating never needs administrator rights.';

  @override
  String get appimageAdd => 'Add AppImage…';

  @override
  String get appimageFileTypeLabel => 'AppImage files';

  @override
  String get appimageScan => 'Scan again';

  @override
  String get appimageFound => 'Found on this computer';

  @override
  String appimageScannedFolders(String dirs) {
    return 'Scanned folders: $dirs';
  }

  @override
  String get appimageNoFound =>
      'No new AppImage files were found in these folders. Use “Add AppImage…” to pick one anywhere.';

  @override
  String get appimageAddFound => 'Add';

  @override
  String get appimageTracked => 'Tracked AppImages';

  @override
  String get appimageEmpty => 'No AppImages are tracked yet.';

  @override
  String appimageVersion(String version) {
    return 'Version: $version';
  }

  @override
  String get appimageUnknownVersion => 'Unknown';

  @override
  String appimageAdded(String name) {
    return 'Added $name.';
  }

  @override
  String get appimageBindSource => 'Choose source';

  @override
  String appimageBoundTo(String source) {
    return 'Source: $source';
  }

  @override
  String get appimageUnbound => 'No source chosen yet';

  @override
  String get appimageSuggested =>
      'Filled in from the update information stored in this AppImage.';

  @override
  String get appimageSourceKind => 'Source type';

  @override
  String get appimageKindGitea => 'Codeberg / Gitea / Forgejo';

  @override
  String get appimageKindPackage => 'Package in an added source';

  @override
  String get appimageKindUrl => 'Direct download link';

  @override
  String get appimageOwner => 'Owner';

  @override
  String get appimageRepo => 'Repository';

  @override
  String get appimageApiBaseUrl => 'API base URL (optional)';

  @override
  String get appimagePackageId => 'Package ID';

  @override
  String get appimageRepositoryId => 'Source ID (optional)';

  @override
  String get appimageUrl => 'Download link of the .AppImage';

  @override
  String get appimageInclude =>
      'File name filter (regular expression, optional)';

  @override
  String get appimageSave => 'Save';

  @override
  String get appimageCancel => 'Cancel';

  @override
  String get appimageUnbind => 'Remove source';

  @override
  String get appimageCheck => 'Check for updates';

  @override
  String get appimageCheckAll => 'Check all for updates';

  @override
  String get appimageUpdate => 'Update';

  @override
  String get appimageRemove => 'Stop tracking';

  @override
  String appimageUpdateAvailable(String version) {
    return 'Update available: $version';
  }

  @override
  String get appimageUpToDate => 'Up to date';

  @override
  String appimageUpdated(String version) {
    return 'Updated to $version.';
  }

  @override
  String get appimageNoMatchingAsset =>
      'The source has no .AppImage for this architecture.';

  @override
  String get appimageNotWritable =>
      'The folder containing this file is not writable, so it was not replaced.';

  @override
  String get appImageInstallTitle => 'Install UpgradeAll?';

  @override
  String get appImageInstallBody =>
      'You\'re running UpgradeAll straight from the file you downloaded. Install it for your user account? It will be copied to your personal applications folder and added to the app menu, and it can then update itself. The original file stays where it is.';

  @override
  String get appImageInstallAction => 'Install';

  @override
  String get appImageInstallNotNow => 'Not now';

  @override
  String get appImageInstallDontAskAgain => 'Don\'t ask again';

  @override
  String get appImageInstalledTitle => 'UpgradeAll is installed';

  @override
  String get appImageInstalledBody =>
      'UpgradeAll was copied to your personal applications folder and added to the app menu. Open the installed copy now?';

  @override
  String get appImageInstalledLaunch => 'Open installed copy';

  @override
  String get appImageInstalledLater => 'Not now';

  @override
  String appImageInstallFailed(String error) {
    return 'Couldn\'t install UpgradeAll: $error';
  }

  @override
  String get appImageUninstall => 'Remove installed copy';

  @override
  String get appImageUninstallSubtitle =>
      'Removes the installed AppImage, its app menu entry and its icon';

  @override
  String get appImageUninstallBody =>
      'This removes the installed AppImage, its app menu entry and its icon. The file you originally downloaded is not deleted.';

  @override
  String get appImageUninstallAction => 'Remove';

  @override
  String get appImageUninstalled =>
      'The installed copy of UpgradeAll was removed';

  @override
  String get appImageUpdatedRestart =>
      'UpgradeAll was updated. Restart it to use the new version.';

  @override
  String get appImageUpdateNotWritable =>
      'A new version of UpgradeAll is available, but the folder containing it isn\'t writable, so it wasn\'t replaced.';

  @override
  String get appImageUpdateVerificationFailed =>
      'The downloaded UpgradeAll update failed verification and was not installed.';

  @override
  String get syspkgRefreshMetadata => 'Sync metadata';

  @override
  String syspkgRefreshConfirmTitle(String manager) {
    return 'Sync $manager';
  }

  @override
  String syspkgRefreshSuccess(String manager) {
    return 'Synced metadata for $manager.';
  }

  @override
  String syspkgRefreshSuccessElevated(String manager, String method) {
    return 'Synced metadata for $manager with authorization through $method.';
  }

  @override
  String syspkgRefreshFailed(String manager) {
    return 'Failed to sync metadata for $manager.';
  }

  @override
  String get syspkgScopeInstalled => 'Installed';

  @override
  String get syspkgScopeAll => 'All available';

  @override
  String get syspkgSearchAll => 'Search all available packages';

  @override
  String get syspkgSearchAllPrompt =>
      'Enter a keyword to search all available packages.';

  @override
  String get syspkgInstalledBadge => 'Installed';

  @override
  String get settingsGetterDaemon => 'getter background service';

  @override
  String get getterDaemonAutoStart => 'Automatically start getter';

  @override
  String get getterDaemonAutoStartBody =>
      'Start the getter background service automatically when it is not running. This is getter\'s own daemon.auto_start setting.';

  @override
  String get webuiPort => 'Web UI port';

  @override
  String get webuiPortBody =>
      'Port used by the UpgradeAll Web UI launcher. Default: 6262.';

  @override
  String get webuiPortInvalid => 'Enter a port from 1 to 65535.';

  @override
  String get webuiPortUseDefault => 'Use default';

  @override
  String get getterDaemonNotRunning =>
      'getter background service is not running';

  @override
  String get getterDaemonNotRunningBody =>
      'Automatic start is turned off, and no getter daemon is running.';

  @override
  String get getterDaemonStartOnce => 'Start once';

  @override
  String get getterDaemonStartHint =>
      'You can also run getter daemon yourself, or let a service manager such as systemd or launchd keep it running.';

  @override
  String getterDaemonStartFailed(String error) {
    return 'Couldn\'t start the getter background service: $error';
  }

  @override
  String get uninstallSelf => 'Uninstall UpgradeAll';

  @override
  String get uninstallSelfSubtitle => 'Removes UpgradeAll from this device';

  @override
  String get uninstallSelfTitle => 'Uninstall UpgradeAll?';

  @override
  String get uninstallSelfBody =>
      'UpgradeAll will be removed, along with its Start menu and desktop shortcuts. Your data is kept unless you choose to delete it.';

  @override
  String get uninstallSelfDeleteData => 'Also delete my data';

  @override
  String get uninstallSelfKeepDataHint =>
      'Settings, tracked apps and downloaded files';

  @override
  String get uninstallSelfAction => 'Uninstall';

  @override
  String uninstallSelfFailed(String error) {
    return 'Couldn\'t uninstall UpgradeAll: $error';
  }

  @override
  String get windowsInstallTitle => 'Install UpgradeAll?';

  @override
  String get windowsInstallBody =>
      'You\'re running UpgradeAll from outside its installed location. Install it for your user account? It will be installed in your personal programs folder and added to the Start menu, and it can then update itself. No administrator rights are needed.';

  @override
  String get windowsInstallAction => 'Install';

  @override
  String get windowsInstallNotNow => 'Not now';

  @override
  String get windowsInstallDontAskAgain => 'Don\'t ask again';

  @override
  String get windowsInstalling => 'Downloading the UpgradeAll installer…';

  @override
  String windowsInstallFailed(String error) {
    return 'Couldn\'t install UpgradeAll: $error';
  }

  @override
  String get windowsUpdatingRestart =>
      'UpgradeAll will now close and install the update. It opens again when the update is finished.';

  @override
  String get windowsUpdateVerificationFailed =>
      'The downloaded UpgradeAll update failed verification and was not installed.';

  @override
  String get discoverStoreEmpty => 'No apps in this store yet.';

  @override
  String discoverPatSet(String provider) {
    return '$provider PAT is set';
  }

  @override
  String get discoverRemovePatButton => 'Remove PAT';

  @override
  String get discoverCategoryWindowsApps => 'Windows Apps';

  @override
  String get discoverCategoryMacosApps => 'macOS Apps';

  @override
  String platformPackageEscalatedNotice(String method) {
    return 'Completed with system administrator authorization ($method).';
  }

  @override
  String get selfInstallManagedExternally =>
      'Managed by an external package manager; self-install is disabled';

  @override
  String get uninstallSelfLinuxBody =>
      'UpgradeAll and its menu entry and icon will be removed. Your data is kept unless you choose to delete it.';

  @override
  String get uninstallSelfMacBody =>
      'UpgradeAll will be moved to the Trash. Your data is kept unless you choose to delete it.';

  @override
  String get uninstallSelfAndroidBody =>
      'Android will ask you to confirm before UpgradeAll is uninstalled.';

  @override
  String get uninstallSelfAndroidDataNote =>
      'On the next screen, Android lets you choose whether to keep UpgradeAll\'s data.';

  @override
  String get clearCache => 'Clear cache';

  @override
  String clearCacheSubtitle(String size) {
    return 'Cache size: $size';
  }

  @override
  String get clearCacheSubtitleUnknown => 'Frees space used by temporary files';

  @override
  String clearCacheDone(String size) {
    return 'Cache cleared. Cache size: $size';
  }

  @override
  String clearCacheFailed(String error) {
    return 'Couldn\'t clear the cache: $error';
  }

  @override
  String get settingsTelemetry => 'Diagnostics & crash reports';

  @override
  String get settingsTelemetryBody =>
      'Send usage data, performance data, and crash reports to help improve UpgradeAll';

  @override
  String get settingsTelemetrySaveFailed =>
      'Could not update the diagnostics and crash reports setting';

  @override
  String get addFromPerforce => 'Add from Perforce';

  @override
  String get addFromPerforceBody =>
      'Track depot files, changelists, or labels via p4 CLI or Swarm';

  @override
  String get perforceP4PortLabel => 'Server address (P4PORT)';

  @override
  String get perforceP4PortHint => 'e.g. ssl:perforce.company.com:1666';

  @override
  String get perforceUsernameLabel => 'Perforce username (optional)';

  @override
  String get perforceUnicodeServerLabel => 'Unicode server (UTF-8)';

  @override
  String get perforceUnicodeServerSubtitle =>
      'Set P4CHARSET=utf8 when connecting to a Unicode-enabled server';

  @override
  String get perforceClientLabel => 'Workspace / client name (optional)';

  @override
  String get perforceSslFingerprintLabel => 'SSL fingerprint (optional)';

  @override
  String get perforceSwarmUrlLabel => 'P4 Code Review (Swarm) URL (optional)';

  @override
  String get perforceSwarmUrlHint => 'e.g. https://swarm.company.com';

  @override
  String get perforceP4PathLabel => 'Custom p4 CLI path (optional)';

  @override
  String get perforceAuthNote =>
      'On desktop, existing \'p4 login\' tickets are reused automatically. To save a password or ticket (or use Swarm on Android), bind a credential to this instance in Credentials.';

  @override
  String get perforceTestConnection => 'Test connection';

  @override
  String get perforceTestingConnection => 'Testing...';

  @override
  String get perforceManageCredentials => 'Manage credentials';

  @override
  String get perforceNeedPortOrSwarm =>
      'Enter at least a P4PORT server address or a Swarm URL.';

  @override
  String get perforceInstanceLabel => 'Perforce instance';

  @override
  String get perforceNoInstancesTitle => 'No Perforce instances configured';

  @override
  String get perforceNoInstancesBody =>
      'Add a Perforce server or Swarm URL first, then return here to track a depot file, changelist, or label.';

  @override
  String get perforceConfigureInstance => 'Configure instance';

  @override
  String get perforcePackageNameLabel => 'Package display name (optional)';

  @override
  String get perforceTrackModeLabel => 'Tracking mode';

  @override
  String get perforceModeFile => 'Single file (revision)';

  @override
  String get perforceModeChanges => 'Directory / stream (changelists)';

  @override
  String get perforceModeLabels => 'Labels (releases)';

  @override
  String get perforceDepotPathLabel => 'Depot path';

  @override
  String get perforceDepotPathHintFile => 'e.g. //depot/main/tools/app.exe';

  @override
  String get perforceDepotPathHintDir => 'e.g. //depot/main/...';

  @override
  String get perforceVersionFileLabel => 'Version file path (optional)';

  @override
  String get perforceVersionFileHint => 'e.g. //depot/main/VERSION';

  @override
  String get perforceArtifactPathLabel =>
      'Artifact path to download (optional)';

  @override
  String get perforceLabelPatternLabel => 'Label pattern';

  @override
  String get perforceLabelPatternHint => 'e.g. release-*';

  @override
  String get perforceArchiveZipLabel => 'Download directory as ZIP archive';

  @override
  String get perforceTransportLabel => 'Transport';

  @override
  String get perforceTransportAuto => 'Auto (p4 CLI, fallback to Swarm)';

  @override
  String get perforceTransportCli => 'p4 CLI';

  @override
  String get perforceTransportSwarm => 'Swarm HTTP API';

  @override
  String get perforcePreviewButton => 'Preview candidates';

  @override
  String get perforceSaveButton => 'Save & track package';

  @override
  String get perforceNoCandidates => 'No matching candidates found.';

  @override
  String perforceSavedMessage(String packageId) {
    return 'Saved Perforce package $packageId';
  }

  @override
  String get releaseFilesTitle => 'Release files';

  @override
  String get releaseFileManualOnly => 'Manual selection only';

  @override
  String get releaseFileSelected => 'Selected';
}
