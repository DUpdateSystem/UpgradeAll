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
  String get addPackage => 'Add package';

  @override
  String updatesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count updates available',
      one: '1 update available',
      zero: 'All packages are up to date',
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
  String get selectPackages => 'Select packages';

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
      one: '1 selected',
      zero: 'Select packages',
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
  String get freeNetworkPermission => 'Network access (allow_free_network)';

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
  String get getterUnavailable => 'Getter snapshot unavailable';

  @override
  String get startupDiagnostics => 'Startup diagnostics';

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
  String get searchPackages => 'Search packages';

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
  String get libraryEmpty => 'No packages match';

  @override
  String get libraryEmptyBody => 'Try another filter, or add a package.';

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
    return '$installed installed • no update candidates';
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
  String get statusNoCandidates => 'No candidates';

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
  String get repositoryLabel => 'Repository';

  @override
  String get packageIdLabel => 'Package ID';

  @override
  String get detailChangelog => 'What\'s new';

  @override
  String get detailVersions => 'Versions';

  @override
  String get detailSources => 'Sources';

  @override
  String get detailDiagnostics => 'Diagnostics';

  @override
  String get detailSecurity => 'Security advisories';

  @override
  String get noAdvisories => 'No known advisories for the installed version';

  @override
  String get networkAccessRequired => 'Network access required';

  @override
  String get networkAccessRequiredBody =>
      'This package\'s provider requests unrestricted network access (free_network).';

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
      'Getter will not offer updates beyond the pinned version.';

  @override
  String noUpdateTask(String status) {
    return 'No update task available: $status';
  }

  @override
  String submittedTask(String taskId) {
    return 'Queued task $taskId';
  }

  @override
  String get apiMissing => 'Not provided by getter yet';

  @override
  String apiMissingBody(String api) {
    return 'Needs getter API: $api';
  }

  @override
  String get selectPackage => 'Select a package to see details';

  @override
  String get tasksEmpty => 'No tasks';

  @override
  String get tasksEmptyBody =>
      'Downloads and installs started from Updates appear here.';

  @override
  String get tasksUnavailable => 'Runtime tasks unavailable';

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
  String get sourcesRepositories => 'Repositories & overlays';

  @override
  String get sourcesRepositoriesBody =>
      'When packages share an ID, the higher-priority repository wins.';

  @override
  String priority(int value) {
    return 'Priority $value';
  }

  @override
  String get sourcesProviders => 'Providers';

  @override
  String get sourcesProvidersBody =>
      'Lua providers that know how to check a source.';

  @override
  String get sourcesGenerate => 'Generate packages';

  @override
  String get sourcesGenerateBody =>
      'Scan installed apps, F-Droid or GitHub and create package entries';

  @override
  String get repositoryLocal => 'Your local overrides';

  @override
  String get repositoryOfficial => 'Official package catalog';

  @override
  String get repositoryAutogen => 'Generated from your device';

  @override
  String get repositoryOther => 'Repository';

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
  String get backgroundChecksBody => 'Every 6 hours, on unmetered networks';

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
  String get aboutBody => 'Package-manager style updater powered by getter';

  @override
  String get previewBadge => 'Preview';

  @override
  String get addPackageInputLabel => 'URL or package ID';

  @override
  String get addPackageInputHint =>
      'https://github.com/owner/repo · android/app/org.fdroid.fdroid';

  @override
  String addPackageDetected(String provider) {
    return 'Detected provider: $provider';
  }

  @override
  String get addPackageUnknown => 'No provider recognises this yet';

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
  String get deviceUnreachable =>
      'Could not reach the device. Nothing was saved. Choose Save for later to keep just the address.';

  @override
  String get deviceIdentityMismatch =>
      'The device identity does not match. Check the device and its key.';

  @override
  String get deviceBindingMismatch =>
      'Only one device has a pairing record. Check both devices before pairing again.';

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
  String get localEndpoint => 'Local (in-process)';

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
  String get settingsConfiguration => 'Configuration & hooks';

  @override
  String get configurationTitle => 'Configuration';

  @override
  String get configurationBody =>
      'Schema-driven settings for make.conf, text-state lists, and hooks.';

  @override
  String get configRpcUnavailableTitle => 'Getter RPC unavailable';

  @override
  String get configRpcUnavailableBody =>
      'Connect to a live getter backend to edit configuration, hooks, or sync repositories.';

  @override
  String get configModeSimple => 'Simple';

  @override
  String get configModeAdvanced => 'Advanced';

  @override
  String get configReadonly => 'Read-only';

  @override
  String get configAdvancedCardTitle => 'Advanced mode';

  @override
  String configAdvancedCardBody(String path) {
    return '$path does not match the simple template. Simple controls are hidden to keep your Lua intact.';
  }

  @override
  String get configOpenRawFile => 'Open in editor';

  @override
  String get configOpenFile => 'Open file';

  @override
  String get configConflictBanner =>
      'This file changed on disk (base_hash mismatch). Reload before saving.';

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
      'Plain-text editor with base_hash conflict checking. Syntax highlighting & diagnostics arrive in the next editor upgrade.';

  @override
  String get configValidationErrors => 'Validation diagnostics';

  @override
  String get configMakeConfSection => 'make.conf.lua';

  @override
  String get configFilesSection => 'Files & text state';

  @override
  String get configAcceptKeywords => 'Channels (ACCEPT_KEYWORDS)';

  @override
  String get configFeatures => 'Features (FEATURES)';

  @override
  String get configFeatureLocked => 'Locked on by getter';

  @override
  String get configMakeOpts => 'Concurrency (MAKEOPTS)';

  @override
  String configMakeOptsOutOfRange(String raw, int max) {
    return 'Current value $raw exceeds slider max $max and is preserved untouched until you change it.';
  }

  @override
  String configMakeOptsCurrent(String raw) {
    return 'Current: $raw';
  }

  @override
  String get configMirrors => 'Mirrors (GENTOO_MIRRORS)';

  @override
  String get configAddMirror => 'Add mirror URL';

  @override
  String get configProxySection => 'Proxy';

  @override
  String get configHttpProxy => 'http_proxy';

  @override
  String get configHttpsProxy => 'https_proxy';

  @override
  String get configSaveProxy => 'Save proxy';

  @override
  String get configHooksTitle => 'Hooks';

  @override
  String get configHooksBody =>
      'Hook files always open in the editor. Toggle whole files or individual functions.';

  @override
  String get configHooksExposedPhases => 'Exposed phases';

  @override
  String get configHooksEmpty => 'No hook files found.';

  @override
  String get configHooksFileEnabled => 'File enabled';

  @override
  String get configHooksFileHidden => 'Disabled (dot-prefix)';

  @override
  String get configHooksMayAbort => 'May abort';

  @override
  String get configEntriesEmpty => 'No entries yet.';

  @override
  String get configAddAtom => 'Add atom';

  @override
  String get configAddSet => 'Add set';

  @override
  String get configSetName => 'Set name';

  @override
  String get configAtomLabel => 'Atom (e.g. app/example)';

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
  String get configNoteHint => 'Leave empty to clear note lines';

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
      'Mask rules block package versions and are separate from version pins.';

  @override
  String get configWorld => 'World';

  @override
  String get configWorldSets => 'World sets';

  @override
  String get configWorldSetsHint =>
      'Groups tracked as @set entries in world_sets.';

  @override
  String get configRepoSync => 'Sync repositories';

  @override
  String get configRepoSyncRunning => 'Syncing repositories…';

  @override
  String configRepoSyncDone(int synced, int skipped, int failed) {
    return 'Synced $synced · Skipped $skipped · Failed $failed';
  }

  @override
  String get configRepoSyncPartialFailure => 'Some repositories failed to sync';

  @override
  String get configRepoSyncSynced => 'Synced';

  @override
  String get configRepoSyncSkipped => 'Skipped';

  @override
  String get configRepoSyncFailed => 'Failed';

  @override
  String get configRepoSyncChanged => 'Changed';

  @override
  String get configRepoSyncEmpty => 'No repositories processed.';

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
      'Canonical U8 Lua formatting (2-space indent, 100 columns, double quotes, call parens, LF) is applied by getter on Save.';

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
  String get configEditorNoHover => 'No docs for token at cursor.';

  @override
  String get configEditorHoverType => 'Type';

  @override
  String get configEditorHoverDefault => 'Default';

  @override
  String get configEditorHoverInvariants => 'Rules';

  @override
  String get configEditorSyntaxLua => 'Lua';

  @override
  String get configEditorSyntaxIni => 'INI';

  @override
  String get configEditorSyntaxDiff => 'Diff';

  @override
  String get configEditorSyntaxPortage => 'Portage';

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
  String get setupSectionTitle => 'Provider setup';

  @override
  String get setupSectionBody =>
      'All built-in and third-party Lua sources share the same privacy-first setup flow. Secrets stay in host secure storage.';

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
  String get setupQuickStart => 'Quick enable';

  @override
  String get setupConfigure => 'Configure';

  @override
  String get setupSwitchMode => 'Switch mode';

  @override
  String get setupReset => 'Reset';

  @override
  String setupResetConfirmTitle(String provider) {
    return 'Reset $provider?';
  }

  @override
  String get setupResetConfirmBody =>
      'Clears stored credentials and resets the provider setup state.';

  @override
  String setupResetDone(String provider) {
    return '$provider reset';
  }

  @override
  String setupQuickStartDone(String provider) {
    return '$provider is ready';
  }

  @override
  String get setupThirdPartyBadge => 'Lua module';

  @override
  String get setupEmpty => 'No setup providers reported by getter.';

  @override
  String setupLoadFailed(String error) {
    return 'Failed to load setup providers: $error';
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
  String get setupHostCapabilityCheck => 'Check capability';

  @override
  String get setupHostCapabilityGranted => 'Available on this host';

  @override
  String get setupHostCapabilityMissing => 'Not available on this host';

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
  String get setupActiveMode => 'Active mode';

  @override
  String setupErrorCode(String code) {
    return 'Error code: $code';
  }

  @override
  String get setupStoredSecretsNotice =>
      'Credentials are sent straight to secure host storage and never exposed to Lua.';

  @override
  String get setupRefresh => 'Refresh';

  @override
  String get logsEmptyBody =>
      'Runtime logs from getter appear here after checks, downloads and syncs.';

  @override
  String get logsUnavailable =>
      'Runtime logs need a getter connection that supports runtime.logs.';

  @override
  String get logsRefresh => 'Reload logs';

  @override
  String get logsTail => 'Load new logs';

  @override
  String get logsCopy => 'Copy logs';

  @override
  String get logsClear => 'Clear logs';

  @override
  String get logsClearConfirmTitle => 'Clear runtime logs?';

  @override
  String get logsClearConfirmBody =>
      'This removes every entry from getter\'s in-memory log buffer.';

  @override
  String get logsCancel => 'Cancel';

  @override
  String logsCleared(int count) {
    return 'Cleared $count log entries';
  }

  @override
  String logsCopied(int count) {
    return 'Copied $count log entries';
  }

  @override
  String get logsLevelAll => 'All';

  @override
  String get logsLevelInfo => 'Info+';

  @override
  String get logsLevelWarn => 'Warn+';

  @override
  String get logsLevelError => 'Error';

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
      'Installed Magisk/KernelSU/APatch modules can only be listed on a rooted Android device with a module manager. Tracked Magisk packages are still shown above.';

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
  String get magiskNotTracked => 'Not tracked by getter';

  @override
  String get trackingOptionsTitle => 'Tracking options';

  @override
  String get trackingUnavailable =>
      'Tracking options need getter\'s configuration RPC, which this getter connection does not provide.';

  @override
  String get trackingLoadFailed => 'Could not load tracking options';

  @override
  String get trackingNotTracked =>
      'This package is not in world or a selected set, so it has no tracking options.';

  @override
  String trackingSaveFailed(String error) {
    return 'Could not save: $error';
  }

  @override
  String get trackingPinTitle => 'Pin local baseline version';

  @override
  String get trackingPinBody =>
      'Writes # pin-version on the tracked entry. It overrides the local version used as the comparison baseline; it does not lock updates to that version.';

  @override
  String get trackingPinLabel => 'Baseline version';

  @override
  String get trackingPinSet => 'Set baseline';

  @override
  String get trackingPinClear => 'Clear baseline';

  @override
  String get trackingPinInvalid => 'Enter a version without spaces.';

  @override
  String get trackingEntryMissing =>
      'The tracked entry could not be located in world or sets.';

  @override
  String get trackingBetaTitle => 'Accept beta versions (~beta)';

  @override
  String get trackingBetaBody =>
      'Adds ~beta to package.accept_keywords for this package.';

  @override
  String get trackingPrereleaseTitle => 'Accept prereleases (~prerelease)';

  @override
  String get trackingPrereleaseBody =>
      'Adds ~prerelease to package.accept_keywords for this package. Beta and prerelease are separate keywords.';

  @override
  String get trackingMaskTitle => 'Ignore updates (package.mask)';

  @override
  String get trackingMaskBody =>
      'Masks this package in package.mask so its versions are ignored. This is different from pinning a baseline.';

  @override
  String get trackingMaskInherited =>
      'This package is masked by a rule that is not a package.mask entry for it; edit package.mask in the editor.';

  @override
  String get trackingTagsLabel => 'Tags';

  @override
  String get trackingTagsHelp =>
      'Comma-separated tags on the world entry (# tags:).';

  @override
  String get trackingNoteLabel => 'Note';

  @override
  String get trackingSaveTagsNotes => 'Save tags & note';

  @override
  String get trackingOpenInEditor => 'Open in Lua editor';

  @override
  String trackingAdvancedFile(String path) {
    return '$path is an advanced file';
  }

  @override
  String get trackingAdvancedBody =>
      'Simple controls are hidden for advanced files. Edit it in the Lua editor.';

  @override
  String get discoverTitle => 'Discover packages';

  @override
  String get discoverReload => 'Reload';

  @override
  String get discoverSearchHint => 'Search repository packages';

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
    return '$visible of $total packages';
  }

  @override
  String get discoverNoMatches => 'No packages match';

  @override
  String get discoverEmptyTitle => 'No repository packages yet';

  @override
  String get discoverEmptyBody =>
      'Add and sync the official Lua package repository to browse its packages.';

  @override
  String get discoverEmptyConfiguredBody =>
      'The official repository is configured, but no packages were found. Sync it, then reload.';

  @override
  String get discoverUnavailableTitle => 'Repository browsing unavailable';

  @override
  String get discoverUnavailableBody =>
      'This getter connection cannot list repository packages.';

  @override
  String get discoverLoadFailed => 'Could not load repository packages';

  @override
  String get discoverOfficialTitle => 'Official Lua package repository';

  @override
  String get discoverOfficialBody =>
      'Add DUpdateSystem/UpgradeAll-rules to etc/portage/repos.conf and sync it.';

  @override
  String get discoverOfficialConfigured => 'Configured';

  @override
  String discoverOfficialConfiguredBody(String alias) {
    return 'Configured as repository $alias.';
  }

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
    return 'Checked out $actual, but sync-git-branch is $expected. Sync to switch.';
  }

  @override
  String discoverRepoPackageCount(int count) {
    return '$count packages';
  }

  @override
  String discoverInvalidPackages(int count) {
    return '$count invalid packages';
  }

  @override
  String get discoverBrowse => 'Browse repository packages';

  @override
  String get discoverBrowseBody =>
      'Discover packages from configured Lua repositories and track them.';

  @override
  String get setupPermissionsGranted => 'Permissions granted';

  @override
  String setupPermissionsPending(int count) {
    return '$count permissions pending';
  }

  @override
  String get setupReviewPermissions => 'Review permissions';
}
