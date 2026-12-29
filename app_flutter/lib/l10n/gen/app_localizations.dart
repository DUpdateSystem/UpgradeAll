// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'UpgradeAll'**
  String get appTitle;

  /// No description provided for @navUpdates.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get navUpdates;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @navTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get navTasks;

  /// No description provided for @navSources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get navSources;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @addPackage.
  ///
  /// In en, this message translates to:
  /// **'Add package'**
  String get addPackage;

  /// No description provided for @updatesAvailable.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{All packages are up to date} =1{1 update available} other{{count} updates available}}'**
  String updatesAvailable(int count);

  /// No description provided for @updateAll.
  ///
  /// In en, this message translates to:
  /// **'Update all'**
  String get updateAll;

  /// No description provided for @updateSelected.
  ///
  /// In en, this message translates to:
  /// **'Update ({count})'**
  String updateSelected(int count);

  /// No description provided for @selectPackages.
  ///
  /// In en, this message translates to:
  /// **'Select packages'**
  String get selectPackages;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @cancelSelection.
  ///
  /// In en, this message translates to:
  /// **'Cancel selection'**
  String get cancelSelection;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Select packages} =1{1 selected} other{{count} selected}}'**
  String selectedCount(int count);

  /// No description provided for @needsPermissions.
  ///
  /// In en, this message translates to:
  /// **'Needs permissions'**
  String get needsPermissions;

  /// No description provided for @needsPermissionsBody.
  ///
  /// In en, this message translates to:
  /// **'Update all skips these. Check them to include them.'**
  String get needsPermissionsBody;

  /// No description provided for @permissionNew.
  ///
  /// In en, this message translates to:
  /// **'New permissions: {names}'**
  String permissionNew(String names);

  /// No description provided for @freeNetworkPermission.
  ///
  /// In en, this message translates to:
  /// **'Network access (allow_free_network)'**
  String get freeNetworkPermission;

  /// No description provided for @autoSelected.
  ///
  /// In en, this message translates to:
  /// **'Auto-selected by Update all'**
  String get autoSelected;

  /// No description provided for @checking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get checking;

  /// No description provided for @queued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get queued;

  /// No description provided for @downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading'**
  String get downloading;

  /// No description provided for @installing.
  ///
  /// In en, this message translates to:
  /// **'Installing'**
  String get installing;

  /// No description provided for @waitingUser.
  ///
  /// In en, this message translates to:
  /// **'Confirm install'**
  String get waitingUser;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get failed;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @percent.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String percent(int value);

  /// No description provided for @progressBytes.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String progressBytes(String current, String total);

  /// No description provided for @checkForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get checkForUpdates;

  /// No description provided for @sectionAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available updates'**
  String get sectionAvailable;

  /// No description provided for @sectionPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get sectionPinned;

  /// No description provided for @sectionAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get sectionAttention;

  /// No description provided for @sectionUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get sectionUpToDate;

  /// No description provided for @showUpToDate.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 up-to-date package} other{Show {count} up-to-date packages}}'**
  String showUpToDate(int count);

  /// No description provided for @getterUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Getter snapshot unavailable'**
  String get getterUnavailable;

  /// No description provided for @startupDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Startup diagnostics'**
  String get startupDiagnostics;

  /// No description provided for @setUpInstalledApps.
  ///
  /// In en, this message translates to:
  /// **'Set up installed apps'**
  String get setUpInstalledApps;

  /// No description provided for @setUpInstalledAppsBody.
  ///
  /// In en, this message translates to:
  /// **'Choose installed apps for UpgradeAll to track'**
  String get setUpInstalledAppsBody;

  /// No description provided for @importLegacy.
  ///
  /// In en, this message translates to:
  /// **'Import from UpgradeAll 0.x'**
  String get importLegacy;

  /// No description provided for @importLegacyBody.
  ///
  /// In en, this message translates to:
  /// **'Restore tracked apps and review migration reports'**
  String get importLegacyBody;

  /// No description provided for @legacyRecoveryNote.
  ///
  /// In en, this message translates to:
  /// **'Your old database and preferences are still on this device. Review source permissions, sign in again and re-enter your WebDAV password. Automatic installation and custom download settings were not migrated.'**
  String get legacyRecoveryNote;

  /// No description provided for @searchPackages.
  ///
  /// In en, this message translates to:
  /// **'Search packages'**
  String get searchPackages;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterUpdates.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get filterUpdates;

  /// No description provided for @filterPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get filterPinned;

  /// No description provided for @filterNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get filterNetwork;

  /// No description provided for @filterNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'Not installed'**
  String get filterNotInstalled;

  /// No description provided for @platformFilter.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get platformFilter;

  /// No description provided for @platformOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get platformOther;

  /// No description provided for @localDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get localDevice;

  /// No description provided for @remoteDeviceOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get remoteDeviceOffline;

  /// No description provided for @libraryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No packages match'**
  String get libraryEmpty;

  /// No description provided for @libraryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Try another filter, or add a package.'**
  String get libraryEmptyBody;

  /// No description provided for @installedVersionLine.
  ///
  /// In en, this message translates to:
  /// **'{installed} installed • {latest} available'**
  String installedVersionLine(String installed, String latest);

  /// No description provided for @upToDateLine.
  ///
  /// In en, this message translates to:
  /// **'{installed} installed • up to date'**
  String upToDateLine(String installed);

  /// No description provided for @noCandidatesLine.
  ///
  /// In en, this message translates to:
  /// **'{installed} installed • no update candidates'**
  String noCandidatesLine(String installed);

  /// No description provided for @notInstalledLine.
  ///
  /// In en, this message translates to:
  /// **'Not installed'**
  String get notInstalledLine;

  /// No description provided for @versionUnknown.
  ///
  /// In en, this message translates to:
  /// **'unknown'**
  String get versionUnknown;

  /// No description provided for @statusAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get statusAvailable;

  /// No description provided for @statusUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get statusUpToDate;

  /// No description provided for @statusNoCandidates.
  ///
  /// In en, this message translates to:
  /// **'No candidates'**
  String get statusNoCandidates;

  /// No description provided for @statusNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'Not installed'**
  String get statusNotInstalled;

  /// No description provided for @pinnedTo.
  ///
  /// In en, this message translates to:
  /// **'Pinned to {version}'**
  String pinnedTo(String version);

  /// No description provided for @installedLabel.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get installedLabel;

  /// No description provided for @latestLabel.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get latestLabel;

  /// No description provided for @repositoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Repository'**
  String get repositoryLabel;

  /// No description provided for @packageIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Package ID'**
  String get packageIdLabel;

  /// No description provided for @detailChangelog.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get detailChangelog;

  /// No description provided for @detailVersions.
  ///
  /// In en, this message translates to:
  /// **'Versions'**
  String get detailVersions;

  /// No description provided for @detailSources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get detailSources;

  /// No description provided for @detailDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get detailDiagnostics;

  /// No description provided for @detailSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security advisories'**
  String get detailSecurity;

  /// No description provided for @noAdvisories.
  ///
  /// In en, this message translates to:
  /// **'No known advisories for the installed version'**
  String get noAdvisories;

  /// No description provided for @networkAccessRequired.
  ///
  /// In en, this message translates to:
  /// **'Network access required'**
  String get networkAccessRequired;

  /// No description provided for @networkAccessRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'This package\'s provider requests unrestricted network access (free_network).'**
  String get networkAccessRequiredBody;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @checkUpdate.
  ///
  /// In en, this message translates to:
  /// **'Check update'**
  String get checkUpdate;

  /// No description provided for @pinVersion.
  ///
  /// In en, this message translates to:
  /// **'Pin version'**
  String get pinVersion;

  /// No description provided for @unpinVersion.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpinVersion;

  /// No description provided for @pinDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Pin to a version'**
  String get pinDialogTitle;

  /// No description provided for @pinDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Getter will not offer updates beyond the pinned version.'**
  String get pinDialogBody;

  /// No description provided for @noUpdateTask.
  ///
  /// In en, this message translates to:
  /// **'No update task available: {status}'**
  String noUpdateTask(String status);

  /// No description provided for @submittedTask.
  ///
  /// In en, this message translates to:
  /// **'Queued task {taskId}'**
  String submittedTask(String taskId);

  /// No description provided for @apiMissing.
  ///
  /// In en, this message translates to:
  /// **'Not provided by getter yet'**
  String get apiMissing;

  /// No description provided for @apiMissingBody.
  ///
  /// In en, this message translates to:
  /// **'Needs getter API: {api}'**
  String apiMissingBody(String api);

  /// No description provided for @selectPackage.
  ///
  /// In en, this message translates to:
  /// **'Select a package to see details'**
  String get selectPackage;

  /// No description provided for @tasksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tasks'**
  String get tasksEmpty;

  /// No description provided for @tasksEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Downloads and installs started from Updates appear here.'**
  String get tasksEmptyBody;

  /// No description provided for @tasksUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Runtime tasks unavailable'**
  String get tasksUnavailable;

  /// No description provided for @tasksActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get tasksActive;

  /// No description provided for @tasksFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get tasksFinished;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @clearFinished.
  ///
  /// In en, this message translates to:
  /// **'Clear finished'**
  String get clearFinished;

  /// No description provided for @sourcesRepositories.
  ///
  /// In en, this message translates to:
  /// **'Repositories & overlays'**
  String get sourcesRepositories;

  /// No description provided for @sourcesRepositoriesBody.
  ///
  /// In en, this message translates to:
  /// **'When packages share an ID, the higher-priority repository wins.'**
  String get sourcesRepositoriesBody;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority {value}'**
  String priority(int value);

  /// No description provided for @sourcesProviders.
  ///
  /// In en, this message translates to:
  /// **'Providers'**
  String get sourcesProviders;

  /// No description provided for @sourcesProvidersBody.
  ///
  /// In en, this message translates to:
  /// **'Lua providers that know how to check a source.'**
  String get sourcesProvidersBody;

  /// No description provided for @sourcesGenerate.
  ///
  /// In en, this message translates to:
  /// **'Generate packages'**
  String get sourcesGenerate;

  /// No description provided for @sourcesGenerateBody.
  ///
  /// In en, this message translates to:
  /// **'Scan installed apps, F-Droid or GitHub and create package entries'**
  String get sourcesGenerateBody;

  /// No description provided for @repositoryLocal.
  ///
  /// In en, this message translates to:
  /// **'Your local overrides'**
  String get repositoryLocal;

  /// No description provided for @repositoryOfficial.
  ///
  /// In en, this message translates to:
  /// **'Official package catalog'**
  String get repositoryOfficial;

  /// No description provided for @repositoryAutogen.
  ///
  /// In en, this message translates to:
  /// **'Generated from your device'**
  String get repositoryAutogen;

  /// No description provided for @repositoryOther.
  ///
  /// In en, this message translates to:
  /// **'Repository'**
  String get repositoryOther;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @themeMode.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeMode;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @dynamicColor.
  ///
  /// In en, this message translates to:
  /// **'Dynamic color'**
  String get dynamicColor;

  /// No description provided for @dynamicColorBody.
  ///
  /// In en, this message translates to:
  /// **'Use wallpaper colors (Material You) when the platform provides them'**
  String get dynamicColorBody;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get languageSystem;

  /// No description provided for @settingsUpdates.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get settingsUpdates;

  /// No description provided for @backgroundChecks.
  ///
  /// In en, this message translates to:
  /// **'Background checks'**
  String get backgroundChecks;

  /// No description provided for @backgroundChecksBody.
  ///
  /// In en, this message translates to:
  /// **'Every 6 hours, on unmetered networks'**
  String get backgroundChecksBody;

  /// No description provided for @notifyUpdates.
  ///
  /// In en, this message translates to:
  /// **'Notify about updates'**
  String get notifyUpdates;

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'Data & migration'**
  String get settingsData;

  /// No description provided for @logs.
  ///
  /// In en, this message translates to:
  /// **'Logs'**
  String get logs;

  /// No description provided for @logsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No logs yet'**
  String get logsEmpty;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @aboutBody.
  ///
  /// In en, this message translates to:
  /// **'Package-manager style updater powered by getter'**
  String get aboutBody;

  /// No description provided for @previewBadge.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get previewBadge;

  /// No description provided for @addPackageInputLabel.
  ///
  /// In en, this message translates to:
  /// **'URL or package ID'**
  String get addPackageInputLabel;

  /// No description provided for @addPackageInputHint.
  ///
  /// In en, this message translates to:
  /// **'https://github.com/owner/repo · android/app/org.fdroid.fdroid'**
  String get addPackageInputHint;

  /// No description provided for @addPackageDetected.
  ///
  /// In en, this message translates to:
  /// **'Detected provider: {provider}'**
  String addPackageDetected(String provider);

  /// No description provided for @addPackageUnknown.
  ///
  /// In en, this message translates to:
  /// **'No provider recognises this yet'**
  String get addPackageUnknown;

  /// No description provided for @addPackageContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get addPackageContinue;

  /// No description provided for @addPackageOtherWays.
  ///
  /// In en, this message translates to:
  /// **'Other ways to add'**
  String get addPackageOtherWays;

  /// No description provided for @addScanInstalled.
  ///
  /// In en, this message translates to:
  /// **'Scan installed apps'**
  String get addScanInstalled;

  /// No description provided for @addScanInstalledBody.
  ///
  /// In en, this message translates to:
  /// **'Match apps on this device against F-Droid and other catalogs'**
  String get addScanInstalledBody;

  /// No description provided for @addFromGithub.
  ///
  /// In en, this message translates to:
  /// **'From a GitHub repository'**
  String get addFromGithub;

  /// No description provided for @addFromGithubBody.
  ///
  /// In en, this message translates to:
  /// **'Track releases of owner/repo'**
  String get addFromGithubBody;

  /// No description provided for @devices.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get devices;

  /// No description provided for @devicesBody.
  ///
  /// In en, this message translates to:
  /// **'Each device is a getter endpoint: this device, or a remote getter (e.g. a PC) exposing its JSON-RPC over the network.'**
  String get devicesBody;

  /// No description provided for @addDevice.
  ///
  /// In en, this message translates to:
  /// **'Add device'**
  String get addDevice;

  /// No description provided for @deviceName.
  ///
  /// In en, this message translates to:
  /// **'Device name'**
  String get deviceName;

  /// No description provided for @deviceRpcUrl.
  ///
  /// In en, this message translates to:
  /// **'Getter RPC URL'**
  String get deviceRpcUrl;

  /// No description provided for @localEndpoint.
  ///
  /// In en, this message translates to:
  /// **'Local (in-process)'**
  String get localEndpoint;

  /// No description provided for @removeDevice.
  ///
  /// In en, this message translates to:
  /// **'Remove device'**
  String get removeDevice;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @deviceCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 device} other{{count} devices}}'**
  String deviceCount(int count);

  /// No description provided for @grantAll.
  ///
  /// In en, this message translates to:
  /// **'Grant all'**
  String get grantAll;

  /// No description provided for @grantAllPending.
  ///
  /// In en, this message translates to:
  /// **'Grant all pending'**
  String get grantAllPending;

  /// No description provided for @authorizeAndUpdate.
  ///
  /// In en, this message translates to:
  /// **'Authorize and update'**
  String get authorizeAndUpdate;

  /// No description provided for @grantConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Grant these permissions?'**
  String get grantConfirmTitle;

  /// No description provided for @grantConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing is granted until you confirm. Built-in sources are not pre-authorized.'**
  String get grantConfirmBody;

  /// No description provided for @permissionGranted.
  ///
  /// In en, this message translates to:
  /// **'Granted'**
  String get permissionGranted;

  /// No description provided for @permissionPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get permissionPending;

  /// No description provided for @revokePermission.
  ///
  /// In en, this message translates to:
  /// **'Revoke {name}'**
  String revokePermission(String name);

  /// No description provided for @grantBuiltinSources.
  ///
  /// In en, this message translates to:
  /// **'Grant built-in sources'**
  String get grantBuiltinSources;

  /// No description provided for @builtinSourcesBody.
  ///
  /// In en, this message translates to:
  /// **'GitHub and F-Droid need the same permission grant as any other source. They are not pre-authorized.'**
  String get builtinSourcesBody;

  /// No description provided for @sourceRequestedPermissions.
  ///
  /// In en, this message translates to:
  /// **'Requested permissions'**
  String get sourceRequestedPermissions;

  /// No description provided for @sourceKindBuiltin.
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get sourceKindBuiltin;

  /// No description provided for @sourceKindExtra.
  ///
  /// In en, this message translates to:
  /// **'Extra'**
  String get sourceKindExtra;

  /// No description provided for @settingsConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Configuration & hooks'**
  String get settingsConfiguration;

  /// No description provided for @configurationTitle.
  ///
  /// In en, this message translates to:
  /// **'Configuration'**
  String get configurationTitle;

  /// No description provided for @configurationBody.
  ///
  /// In en, this message translates to:
  /// **'Schema-driven settings for make.conf, text-state lists, and hooks.'**
  String get configurationBody;

  /// No description provided for @configRpcUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Getter RPC unavailable'**
  String get configRpcUnavailableTitle;

  /// No description provided for @configRpcUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Connect to a live getter backend to edit configuration, hooks, or sync repositories.'**
  String get configRpcUnavailableBody;

  /// No description provided for @configModeSimple.
  ///
  /// In en, this message translates to:
  /// **'Simple'**
  String get configModeSimple;

  /// No description provided for @configModeAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get configModeAdvanced;

  /// No description provided for @configReadonly.
  ///
  /// In en, this message translates to:
  /// **'Read-only'**
  String get configReadonly;

  /// No description provided for @configAdvancedCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Advanced mode'**
  String get configAdvancedCardTitle;

  /// No description provided for @configAdvancedCardBody.
  ///
  /// In en, this message translates to:
  /// **'{path} does not match the simple template. Simple controls are hidden to keep your Lua intact.'**
  String configAdvancedCardBody(String path);

  /// No description provided for @configOpenRawFile.
  ///
  /// In en, this message translates to:
  /// **'Open in editor'**
  String get configOpenRawFile;

  /// No description provided for @configOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Open file'**
  String get configOpenFile;

  /// No description provided for @configConflictBanner.
  ///
  /// In en, this message translates to:
  /// **'This file changed on disk (base_hash mismatch). Reload before saving.'**
  String get configConflictBanner;

  /// No description provided for @configReload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get configReload;

  /// No description provided for @configSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get configSave;

  /// No description provided for @configSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved {path}'**
  String configSaved(String path);

  /// No description provided for @configRawEditorSlice2bNote.
  ///
  /// In en, this message translates to:
  /// **'Plain-text editor with base_hash conflict checking. Syntax highlighting & diagnostics arrive in the next editor upgrade.'**
  String get configRawEditorSlice2bNote;

  /// No description provided for @configValidationErrors.
  ///
  /// In en, this message translates to:
  /// **'Validation diagnostics'**
  String get configValidationErrors;

  /// No description provided for @configMakeConfSection.
  ///
  /// In en, this message translates to:
  /// **'make.conf.lua'**
  String get configMakeConfSection;

  /// No description provided for @configFilesSection.
  ///
  /// In en, this message translates to:
  /// **'Files & text state'**
  String get configFilesSection;

  /// No description provided for @configAcceptKeywords.
  ///
  /// In en, this message translates to:
  /// **'Channels (ACCEPT_KEYWORDS)'**
  String get configAcceptKeywords;

  /// No description provided for @configFeatures.
  ///
  /// In en, this message translates to:
  /// **'Features (FEATURES)'**
  String get configFeatures;

  /// No description provided for @configFeatureLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked on by getter'**
  String get configFeatureLocked;

  /// No description provided for @configMakeOpts.
  ///
  /// In en, this message translates to:
  /// **'Concurrency (MAKEOPTS)'**
  String get configMakeOpts;

  /// No description provided for @configMakeOptsOutOfRange.
  ///
  /// In en, this message translates to:
  /// **'Current value {raw} exceeds slider max {max} and is preserved untouched until you change it.'**
  String configMakeOptsOutOfRange(String raw, int max);

  /// No description provided for @configMakeOptsCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current: {raw}'**
  String configMakeOptsCurrent(String raw);

  /// No description provided for @configMirrors.
  ///
  /// In en, this message translates to:
  /// **'Mirrors (GENTOO_MIRRORS)'**
  String get configMirrors;

  /// No description provided for @configAddMirror.
  ///
  /// In en, this message translates to:
  /// **'Add mirror URL'**
  String get configAddMirror;

  /// No description provided for @configProxySection.
  ///
  /// In en, this message translates to:
  /// **'Proxy'**
  String get configProxySection;

  /// No description provided for @configHttpProxy.
  ///
  /// In en, this message translates to:
  /// **'http_proxy'**
  String get configHttpProxy;

  /// No description provided for @configHttpsProxy.
  ///
  /// In en, this message translates to:
  /// **'https_proxy'**
  String get configHttpsProxy;

  /// No description provided for @configSaveProxy.
  ///
  /// In en, this message translates to:
  /// **'Save proxy'**
  String get configSaveProxy;

  /// No description provided for @configHooksTitle.
  ///
  /// In en, this message translates to:
  /// **'Hooks'**
  String get configHooksTitle;

  /// No description provided for @configHooksBody.
  ///
  /// In en, this message translates to:
  /// **'Hook files always open in the editor. Toggle whole files or individual functions.'**
  String get configHooksBody;

  /// No description provided for @configHooksExposedPhases.
  ///
  /// In en, this message translates to:
  /// **'Exposed phases'**
  String get configHooksExposedPhases;

  /// No description provided for @configHooksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No hook files found.'**
  String get configHooksEmpty;

  /// No description provided for @configHooksFileEnabled.
  ///
  /// In en, this message translates to:
  /// **'File enabled'**
  String get configHooksFileEnabled;

  /// No description provided for @configHooksFileHidden.
  ///
  /// In en, this message translates to:
  /// **'Disabled (dot-prefix)'**
  String get configHooksFileHidden;

  /// No description provided for @configHooksMayAbort.
  ///
  /// In en, this message translates to:
  /// **'May abort'**
  String get configHooksMayAbort;

  /// No description provided for @configEntriesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No entries yet.'**
  String get configEntriesEmpty;

  /// No description provided for @configAddAtom.
  ///
  /// In en, this message translates to:
  /// **'Add atom'**
  String get configAddAtom;

  /// No description provided for @configAddSet.
  ///
  /// In en, this message translates to:
  /// **'Add set'**
  String get configAddSet;

  /// No description provided for @configSetName.
  ///
  /// In en, this message translates to:
  /// **'Set name'**
  String get configSetName;

  /// No description provided for @configAtomLabel.
  ///
  /// In en, this message translates to:
  /// **'Atom (e.g. app/example)'**
  String get configAtomLabel;

  /// No description provided for @configTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get configTags;

  /// No description provided for @configAddTag.
  ///
  /// In en, this message translates to:
  /// **'Add tag'**
  String get configAddTag;

  /// No description provided for @configTagFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get configTagFavorite;

  /// No description provided for @configNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get configNotes;

  /// No description provided for @configEditNote.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get configEditNote;

  /// No description provided for @configNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to clear note lines'**
  String get configNoteHint;

  /// No description provided for @configEntryVersion.
  ///
  /// In en, this message translates to:
  /// **'Version: {version}'**
  String configEntryVersion(String version);

  /// No description provided for @configEntryPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned: {version}'**
  String configEntryPinned(String version);

  /// No description provided for @configMaskNotice.
  ///
  /// In en, this message translates to:
  /// **'Mask rules block package versions and are separate from version pins.'**
  String get configMaskNotice;

  /// No description provided for @configWorld.
  ///
  /// In en, this message translates to:
  /// **'World'**
  String get configWorld;

  /// No description provided for @configWorldSets.
  ///
  /// In en, this message translates to:
  /// **'World sets'**
  String get configWorldSets;

  /// No description provided for @configWorldSetsHint.
  ///
  /// In en, this message translates to:
  /// **'Groups tracked as @set entries in world_sets.'**
  String get configWorldSetsHint;

  /// No description provided for @configRepoSync.
  ///
  /// In en, this message translates to:
  /// **'Sync repositories'**
  String get configRepoSync;

  /// No description provided for @configRepoSyncRunning.
  ///
  /// In en, this message translates to:
  /// **'Syncing repositories…'**
  String get configRepoSyncRunning;

  /// No description provided for @configRepoSyncDone.
  ///
  /// In en, this message translates to:
  /// **'Synced {synced} · Skipped {skipped} · Failed {failed}'**
  String configRepoSyncDone(int synced, int skipped, int failed);

  /// No description provided for @configRepoSyncPartialFailure.
  ///
  /// In en, this message translates to:
  /// **'Some repositories failed to sync'**
  String get configRepoSyncPartialFailure;

  /// No description provided for @configRepoSyncSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get configRepoSyncSynced;

  /// No description provided for @configRepoSyncSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get configRepoSyncSkipped;

  /// No description provided for @configRepoSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get configRepoSyncFailed;

  /// No description provided for @configRepoSyncChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get configRepoSyncChanged;

  /// No description provided for @configRepoSyncEmpty.
  ///
  /// In en, this message translates to:
  /// **'No repositories processed.'**
  String get configRepoSyncEmpty;

  /// No description provided for @configLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load: {error}'**
  String configLoadFailed(String error);

  /// No description provided for @configClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get configClose;

  /// No description provided for @configCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get configCancel;

  /// No description provided for @configDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get configDelete;

  /// No description provided for @configLine.
  ///
  /// In en, this message translates to:
  /// **'Line {line}'**
  String configLine(int line);

  /// No description provided for @configSavedFormatted.
  ///
  /// In en, this message translates to:
  /// **'Saved and formatted {path}'**
  String configSavedFormatted(String path);

  /// No description provided for @configEditorUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get configEditorUndo;

  /// No description provided for @configEditorRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get configEditorRedo;

  /// No description provided for @configEditorWrap.
  ///
  /// In en, this message translates to:
  /// **'Wrap'**
  String get configEditorWrap;

  /// No description provided for @configEditorComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get configEditorComplete;

  /// No description provided for @configEditorDocs.
  ///
  /// In en, this message translates to:
  /// **'Docs'**
  String get configEditorDocs;

  /// No description provided for @configEditorCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get configEditorCheck;

  /// No description provided for @configEditorFormatOnSave.
  ///
  /// In en, this message translates to:
  /// **'Format (U8)'**
  String get configEditorFormatOnSave;

  /// No description provided for @configEditorFormatOnSaveNote.
  ///
  /// In en, this message translates to:
  /// **'Canonical U8 Lua formatting (2-space indent, 100 columns, double quotes, call parens, LF) is applied by getter on Save.'**
  String get configEditorFormatOnSaveNote;

  /// No description provided for @configEditorNoDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'No issues'**
  String get configEditorNoDiagnostics;

  /// No description provided for @configEditorErrorCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 error} other{{count} errors}}'**
  String configEditorErrorCount(int count);

  /// No description provided for @configEditorWarningCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 warning} other{{count} warnings}}'**
  String configEditorWarningCount(int count);

  /// No description provided for @configEditorCursorPos.
  ///
  /// In en, this message translates to:
  /// **'Ln {line}, Col {column}'**
  String configEditorCursorPos(int line, int column);

  /// No description provided for @configEditorNoCompletions.
  ///
  /// In en, this message translates to:
  /// **'No suggestions at cursor.'**
  String get configEditorNoCompletions;

  /// No description provided for @configEditorNoHover.
  ///
  /// In en, this message translates to:
  /// **'No docs for token at cursor.'**
  String get configEditorNoHover;

  /// No description provided for @configEditorHoverType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get configEditorHoverType;

  /// No description provided for @configEditorHoverDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get configEditorHoverDefault;

  /// No description provided for @configEditorHoverInvariants.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get configEditorHoverInvariants;

  /// No description provided for @configEditorSyntaxLua.
  ///
  /// In en, this message translates to:
  /// **'Lua'**
  String get configEditorSyntaxLua;

  /// No description provided for @configEditorSyntaxIni.
  ///
  /// In en, this message translates to:
  /// **'INI'**
  String get configEditorSyntaxIni;

  /// No description provided for @configEditorSyntaxDiff.
  ///
  /// In en, this message translates to:
  /// **'Diff'**
  String get configEditorSyntaxDiff;

  /// No description provided for @configEditorSyntaxPortage.
  ///
  /// In en, this message translates to:
  /// **'Portage'**
  String get configEditorSyntaxPortage;

  /// No description provided for @configEditorSyntaxPlain.
  ///
  /// In en, this message translates to:
  /// **'Plain text'**
  String get configEditorSyntaxPlain;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending…'**
  String get pending;

  /// No description provided for @preparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing…'**
  String get preparing;

  /// No description provided for @verifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying…'**
  String get verifying;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @etaRemaining.
  ///
  /// In en, this message translates to:
  /// **'{eta} left'**
  String etaRemaining(String eta);

  /// No description provided for @speedStalled.
  ///
  /// In en, this message translates to:
  /// **'Waiting for data…'**
  String get speedStalled;

  /// No description provided for @setupSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Provider setup'**
  String get setupSectionTitle;

  /// No description provided for @setupSectionBody.
  ///
  /// In en, this message translates to:
  /// **'All built-in and third-party Lua sources share the same privacy-first setup flow. Secrets stay in host secure storage.'**
  String get setupSectionBody;

  /// No description provided for @setupPrivacyNone.
  ///
  /// In en, this message translates to:
  /// **'No account'**
  String get setupPrivacyNone;

  /// No description provided for @setupPrivacyAnonymous.
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get setupPrivacyAnonymous;

  /// No description provided for @setupPrivacyAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get setupPrivacyAccount;

  /// No description provided for @setupStateReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get setupStateReady;

  /// No description provided for @setupStateUnconfigured.
  ///
  /// In en, this message translates to:
  /// **'Needs setup'**
  String get setupStateUnconfigured;

  /// No description provided for @setupStateNeedsReauth.
  ///
  /// In en, this message translates to:
  /// **'Needs sign-in'**
  String get setupStateNeedsReauth;

  /// No description provided for @setupStateRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Rate limited'**
  String get setupStateRateLimited;

  /// No description provided for @setupStateNeedsRoot.
  ///
  /// In en, this message translates to:
  /// **'Needs root'**
  String get setupStateNeedsRoot;

  /// No description provided for @setupStateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get setupStateUnavailable;

  /// No description provided for @setupStateError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get setupStateError;

  /// No description provided for @setupRetryAfter.
  ///
  /// In en, this message translates to:
  /// **'Retry in {seconds}s'**
  String setupRetryAfter(int seconds);

  /// No description provided for @setupRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get setupRecommended;

  /// No description provided for @setupQuickStart.
  ///
  /// In en, this message translates to:
  /// **'Quick enable'**
  String get setupQuickStart;

  /// No description provided for @setupConfigure.
  ///
  /// In en, this message translates to:
  /// **'Configure'**
  String get setupConfigure;

  /// No description provided for @setupSwitchMode.
  ///
  /// In en, this message translates to:
  /// **'Switch mode'**
  String get setupSwitchMode;

  /// No description provided for @setupReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get setupReset;

  /// No description provided for @setupResetConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset {provider}?'**
  String setupResetConfirmTitle(String provider);

  /// No description provided for @setupResetConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Clears stored credentials and resets the provider setup state.'**
  String get setupResetConfirmBody;

  /// No description provided for @setupResetDone.
  ///
  /// In en, this message translates to:
  /// **'{provider} reset'**
  String setupResetDone(String provider);

  /// No description provided for @setupQuickStartDone.
  ///
  /// In en, this message translates to:
  /// **'{provider} is ready'**
  String setupQuickStartDone(String provider);

  /// No description provided for @setupThirdPartyBadge.
  ///
  /// In en, this message translates to:
  /// **'Lua module'**
  String get setupThirdPartyBadge;

  /// No description provided for @setupEmpty.
  ///
  /// In en, this message translates to:
  /// **'No setup providers reported by getter.'**
  String get setupEmpty;

  /// No description provided for @setupLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load setup providers: {error}'**
  String setupLoadFailed(String error);

  /// No description provided for @setupStepRunning.
  ///
  /// In en, this message translates to:
  /// **'Running {action}…'**
  String setupStepRunning(String action);

  /// No description provided for @setupStepRun.
  ///
  /// In en, this message translates to:
  /// **'Run'**
  String get setupStepRun;

  /// No description provided for @setupFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required.'**
  String get setupFieldRequired;

  /// No description provided for @setupFieldInvalidPattern.
  ///
  /// In en, this message translates to:
  /// **'Value does not match the required format.'**
  String get setupFieldInvalidPattern;

  /// No description provided for @setupFieldHelpLink.
  ///
  /// In en, this message translates to:
  /// **'Help link'**
  String get setupFieldHelpLink;

  /// No description provided for @setupCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get setupCopy;

  /// No description provided for @setupCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get setupCopied;

  /// No description provided for @setupCopyUrl.
  ///
  /// In en, this message translates to:
  /// **'Copy URL'**
  String get setupCopyUrl;

  /// No description provided for @setupOpenWebSignIn.
  ///
  /// In en, this message translates to:
  /// **'Open sign-in'**
  String get setupOpenWebSignIn;

  /// No description provided for @setupWebLoginCancelled.
  ///
  /// In en, this message translates to:
  /// **'Sign-in was cancelled. You can retry anytime.'**
  String get setupWebLoginCancelled;

  /// No description provided for @setupWebLoginUnavailable.
  ///
  /// In en, this message translates to:
  /// **'In-app WebView login is not available on this host. Copy the URL to finish externally, then continue.'**
  String get setupWebLoginUnavailable;

  /// No description provided for @setupDeviceCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get setupDeviceCodeLabel;

  /// No description provided for @setupDeviceExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'Expires in {seconds}s'**
  String setupDeviceExpiresIn(int seconds);

  /// No description provided for @setupDevicePollInterval.
  ///
  /// In en, this message translates to:
  /// **'Checks every {seconds}s'**
  String setupDevicePollInterval(int seconds);

  /// No description provided for @setupHostCapabilityOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get setupHostCapabilityOptional;

  /// No description provided for @setupHostCapabilityCheck.
  ///
  /// In en, this message translates to:
  /// **'Check capability'**
  String get setupHostCapabilityCheck;

  /// No description provided for @setupHostCapabilityGranted.
  ///
  /// In en, this message translates to:
  /// **'Available on this host'**
  String get setupHostCapabilityGranted;

  /// No description provided for @setupHostCapabilityMissing.
  ///
  /// In en, this message translates to:
  /// **'Not available on this host'**
  String get setupHostCapabilityMissing;

  /// No description provided for @setupChoiceRequired.
  ///
  /// In en, this message translates to:
  /// **'Select an option to continue.'**
  String get setupChoiceRequired;

  /// No description provided for @setupRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get setupRetry;

  /// No description provided for @setupUseFallback.
  ///
  /// In en, this message translates to:
  /// **'Switch to {mode}'**
  String setupUseFallback(String mode);

  /// No description provided for @setupDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get setupDone;

  /// No description provided for @setupClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get setupClose;

  /// No description provided for @setupPreferences.
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get setupPreferences;

  /// No description provided for @setupCapabilities.
  ///
  /// In en, this message translates to:
  /// **'Capabilities'**
  String get setupCapabilities;

  /// No description provided for @setupActiveMode.
  ///
  /// In en, this message translates to:
  /// **'Active mode'**
  String get setupActiveMode;

  /// No description provided for @setupErrorCode.
  ///
  /// In en, this message translates to:
  /// **'Error code: {code}'**
  String setupErrorCode(String code);

  /// No description provided for @setupStoredSecretsNotice.
  ///
  /// In en, this message translates to:
  /// **'Credentials are sent straight to secure host storage and never exposed to Lua.'**
  String get setupStoredSecretsNotice;

  /// No description provided for @setupRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get setupRefresh;

  /// No description provided for @logsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Runtime logs from getter appear here after checks, downloads and syncs.'**
  String get logsEmptyBody;

  /// No description provided for @logsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Runtime logs need a getter connection that supports runtime.logs.'**
  String get logsUnavailable;

  /// No description provided for @logsRefresh.
  ///
  /// In en, this message translates to:
  /// **'Reload logs'**
  String get logsRefresh;

  /// No description provided for @logsTail.
  ///
  /// In en, this message translates to:
  /// **'Load new logs'**
  String get logsTail;

  /// No description provided for @logsCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy logs'**
  String get logsCopy;

  /// No description provided for @logsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear logs'**
  String get logsClear;

  /// No description provided for @logsClearConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear runtime logs?'**
  String get logsClearConfirmTitle;

  /// No description provided for @logsClearConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This removes every entry from getter\'s in-memory log buffer.'**
  String get logsClearConfirmBody;

  /// No description provided for @logsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get logsCancel;

  /// No description provided for @logsCleared.
  ///
  /// In en, this message translates to:
  /// **'Cleared {count} log entries'**
  String logsCleared(int count);

  /// No description provided for @logsCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied {count} log entries'**
  String logsCopied(int count);

  /// No description provided for @logsLevelAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get logsLevelAll;

  /// No description provided for @logsLevelInfo.
  ///
  /// In en, this message translates to:
  /// **'Info+'**
  String get logsLevelInfo;

  /// No description provided for @logsLevelWarn.
  ///
  /// In en, this message translates to:
  /// **'Warn+'**
  String get logsLevelWarn;

  /// No description provided for @logsLevelError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get logsLevelError;

  /// No description provided for @logsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Filter by target, message or fields'**
  String get logsSearchHint;

  /// No description provided for @logsStats.
  ///
  /// In en, this message translates to:
  /// **'{buffered} of {capacity} buffered'**
  String logsStats(int buffered, int capacity);

  /// No description provided for @logsDropped.
  ///
  /// In en, this message translates to:
  /// **'{count} dropped since last poll'**
  String logsDropped(int count);

  /// No description provided for @logsLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load logs'**
  String get logsLoadFailed;

  /// No description provided for @logsRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get logsRetry;

  /// No description provided for @logsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No logs match the current filters'**
  String get logsNoMatch;

  /// No description provided for @filterMagisk.
  ///
  /// In en, this message translates to:
  /// **'Magisk'**
  String get filterMagisk;

  /// No description provided for @magiskTrackedHeader.
  ///
  /// In en, this message translates to:
  /// **'Tracked Magisk modules'**
  String get magiskTrackedHeader;

  /// No description provided for @magiskInstalledHeader.
  ///
  /// In en, this message translates to:
  /// **'Installed modules not tracked'**
  String get magiskInstalledHeader;

  /// No description provided for @magiskNoTracked.
  ///
  /// In en, this message translates to:
  /// **'No tracked Magisk modules.'**
  String get magiskNoTracked;

  /// No description provided for @magiskRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh installed modules'**
  String get magiskRefresh;

  /// No description provided for @magiskUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Installed modules unavailable'**
  String get magiskUnavailableTitle;

  /// No description provided for @magiskUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Installed Magisk/KernelSU/APatch modules can only be listed on a rooted Android device with a module manager. Tracked Magisk packages are still shown above.'**
  String get magiskUnavailableBody;

  /// No description provided for @magiskInstalledEmpty.
  ///
  /// In en, this message translates to:
  /// **'No Magisk modules are installed.'**
  String get magiskInstalledEmpty;

  /// No description provided for @magiskAllInstalledTracked.
  ///
  /// In en, this message translates to:
  /// **'Every installed module is already tracked.'**
  String get magiskAllInstalledTracked;

  /// No description provided for @magiskInstalledOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get magiskInstalledOnDevice;

  /// No description provided for @magiskEnabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get magiskEnabled;

  /// No description provided for @magiskDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get magiskDisabled;

  /// No description provided for @magiskPendingReboot.
  ///
  /// In en, this message translates to:
  /// **'Pending reboot'**
  String get magiskPendingReboot;

  /// No description provided for @magiskRemoveMarked.
  ///
  /// In en, this message translates to:
  /// **'Marked for removal'**
  String get magiskRemoveMarked;

  /// No description provided for @magiskNotTracked.
  ///
  /// In en, this message translates to:
  /// **'Not tracked by getter'**
  String get magiskNotTracked;

  /// No description provided for @trackingOptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tracking options'**
  String get trackingOptionsTitle;

  /// No description provided for @trackingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Tracking options need getter\'s configuration RPC, which this getter connection does not provide.'**
  String get trackingUnavailable;

  /// No description provided for @trackingLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load tracking options'**
  String get trackingLoadFailed;

  /// No description provided for @trackingNotTracked.
  ///
  /// In en, this message translates to:
  /// **'This package is not in world or a selected set, so it has no tracking options.'**
  String get trackingNotTracked;

  /// No description provided for @trackingSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save: {error}'**
  String trackingSaveFailed(String error);

  /// No description provided for @trackingPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Pin local baseline version'**
  String get trackingPinTitle;

  /// No description provided for @trackingPinBody.
  ///
  /// In en, this message translates to:
  /// **'Writes # pin-version on the tracked entry. It overrides the local version used as the comparison baseline; it does not lock updates to that version.'**
  String get trackingPinBody;

  /// No description provided for @trackingPinLabel.
  ///
  /// In en, this message translates to:
  /// **'Baseline version'**
  String get trackingPinLabel;

  /// No description provided for @trackingPinSet.
  ///
  /// In en, this message translates to:
  /// **'Set baseline'**
  String get trackingPinSet;

  /// No description provided for @trackingPinClear.
  ///
  /// In en, this message translates to:
  /// **'Clear baseline'**
  String get trackingPinClear;

  /// No description provided for @trackingPinInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a version without spaces.'**
  String get trackingPinInvalid;

  /// No description provided for @trackingEntryMissing.
  ///
  /// In en, this message translates to:
  /// **'The tracked entry could not be located in world or sets.'**
  String get trackingEntryMissing;

  /// No description provided for @trackingBetaTitle.
  ///
  /// In en, this message translates to:
  /// **'Accept beta versions (~beta)'**
  String get trackingBetaTitle;

  /// No description provided for @trackingBetaBody.
  ///
  /// In en, this message translates to:
  /// **'Adds ~beta to package.accept_keywords for this package.'**
  String get trackingBetaBody;

  /// No description provided for @trackingPrereleaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Accept prereleases (~prerelease)'**
  String get trackingPrereleaseTitle;

  /// No description provided for @trackingPrereleaseBody.
  ///
  /// In en, this message translates to:
  /// **'Adds ~prerelease to package.accept_keywords for this package. Beta and prerelease are separate keywords.'**
  String get trackingPrereleaseBody;

  /// No description provided for @trackingMaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Ignore updates (package.mask)'**
  String get trackingMaskTitle;

  /// No description provided for @trackingMaskBody.
  ///
  /// In en, this message translates to:
  /// **'Masks this package in package.mask so its versions are ignored. This is different from pinning a baseline.'**
  String get trackingMaskBody;

  /// No description provided for @trackingMaskInherited.
  ///
  /// In en, this message translates to:
  /// **'This package is masked by a rule that is not a package.mask entry for it; edit package.mask in the editor.'**
  String get trackingMaskInherited;

  /// No description provided for @trackingTagsLabel.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get trackingTagsLabel;

  /// No description provided for @trackingTagsHelp.
  ///
  /// In en, this message translates to:
  /// **'Comma-separated tags on the world entry (# tags:).'**
  String get trackingTagsHelp;

  /// No description provided for @trackingNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get trackingNoteLabel;

  /// No description provided for @trackingSaveTagsNotes.
  ///
  /// In en, this message translates to:
  /// **'Save tags & note'**
  String get trackingSaveTagsNotes;

  /// No description provided for @trackingOpenInEditor.
  ///
  /// In en, this message translates to:
  /// **'Open in Lua editor'**
  String get trackingOpenInEditor;

  /// No description provided for @trackingAdvancedFile.
  ///
  /// In en, this message translates to:
  /// **'{path} is an advanced file'**
  String trackingAdvancedFile(String path);

  /// No description provided for @trackingAdvancedBody.
  ///
  /// In en, this message translates to:
  /// **'Simple controls are hidden for advanced files. Edit it in the Lua editor.'**
  String get trackingAdvancedBody;

  /// No description provided for @discoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover packages'**
  String get discoverTitle;

  /// No description provided for @discoverReload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get discoverReload;

  /// No description provided for @discoverSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search repository packages'**
  String get discoverSearchHint;

  /// No description provided for @discoverCategoryCoolapk.
  ///
  /// In en, this message translates to:
  /// **'CoolApk'**
  String get discoverCategoryCoolapk;

  /// No description provided for @discoverTrack.
  ///
  /// In en, this message translates to:
  /// **'Track'**
  String get discoverTrack;

  /// No description provided for @discoverUntrack.
  ///
  /// In en, this message translates to:
  /// **'Untrack'**
  String get discoverUntrack;

  /// No description provided for @discoverTrackedBadge.
  ///
  /// In en, this message translates to:
  /// **'Tracked'**
  String get discoverTrackedBadge;

  /// No description provided for @discoverTracked.
  ///
  /// In en, this message translates to:
  /// **'Now tracking {name}'**
  String discoverTracked(String name);

  /// No description provided for @discoverUntracked.
  ///
  /// In en, this message translates to:
  /// **'Stopped tracking {name}'**
  String discoverUntracked(String name);

  /// No description provided for @discoverResultCount.
  ///
  /// In en, this message translates to:
  /// **'{visible} of {total} packages'**
  String discoverResultCount(int visible, int total);

  /// No description provided for @discoverNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No packages match'**
  String get discoverNoMatches;

  /// No description provided for @discoverEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No repository packages yet'**
  String get discoverEmptyTitle;

  /// No description provided for @discoverEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add and sync the official Lua package repository to browse its packages.'**
  String get discoverEmptyBody;

  /// No description provided for @discoverEmptyConfiguredBody.
  ///
  /// In en, this message translates to:
  /// **'The official repository is configured, but no packages were found. Sync it, then reload.'**
  String get discoverEmptyConfiguredBody;

  /// No description provided for @discoverUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Repository browsing unavailable'**
  String get discoverUnavailableTitle;

  /// No description provided for @discoverUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'This getter connection cannot list repository packages.'**
  String get discoverUnavailableBody;

  /// No description provided for @discoverLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load repository packages'**
  String get discoverLoadFailed;

  /// No description provided for @discoverOfficialTitle.
  ///
  /// In en, this message translates to:
  /// **'Official Lua package repository'**
  String get discoverOfficialTitle;

  /// No description provided for @discoverOfficialBody.
  ///
  /// In en, this message translates to:
  /// **'Add DUpdateSystem/UpgradeAll-rules to etc/portage/repos.conf and sync it.'**
  String get discoverOfficialBody;

  /// No description provided for @discoverOfficialConfigured.
  ///
  /// In en, this message translates to:
  /// **'Configured'**
  String get discoverOfficialConfigured;

  /// No description provided for @discoverOfficialConfiguredBody.
  ///
  /// In en, this message translates to:
  /// **'Configured as repository {alias}.'**
  String discoverOfficialConfiguredBody(String alias);

  /// No description provided for @discoverOfficialAdd.
  ///
  /// In en, this message translates to:
  /// **'Add & sync'**
  String get discoverOfficialAdd;

  /// No description provided for @discoverOfficialSync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get discoverOfficialSync;

  /// No description provided for @discoverOfficialAdded.
  ///
  /// In en, this message translates to:
  /// **'Added and synced {alias}'**
  String discoverOfficialAdded(String alias);

  /// No description provided for @discoverOfficialSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced {alias}'**
  String discoverOfficialSynced(String alias);

  /// No description provided for @discoverOfficialSyncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync of {alias} failed: {error}'**
  String discoverOfficialSyncFailed(String alias, String error);

  /// No description provided for @discoverRepoSynced.
  ///
  /// In en, this message translates to:
  /// **'synced'**
  String get discoverRepoSynced;

  /// No description provided for @discoverRepoNotSynced.
  ///
  /// In en, this message translates to:
  /// **'not synced'**
  String get discoverRepoNotSynced;

  /// No description provided for @discoverRepoBranch.
  ///
  /// In en, this message translates to:
  /// **'branch {branch}'**
  String discoverRepoBranch(String branch);

  /// No description provided for @discoverRepoBranchMismatch.
  ///
  /// In en, this message translates to:
  /// **'Checked out {actual}, but sync-git-branch is {expected}. Sync to switch.'**
  String discoverRepoBranchMismatch(String actual, String expected);

  /// No description provided for @discoverRepoPackageCount.
  ///
  /// In en, this message translates to:
  /// **'{count} packages'**
  String discoverRepoPackageCount(int count);

  /// No description provided for @discoverInvalidPackages.
  ///
  /// In en, this message translates to:
  /// **'{count} invalid packages'**
  String discoverInvalidPackages(int count);

  /// No description provided for @discoverBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse repository packages'**
  String get discoverBrowse;

  /// No description provided for @discoverBrowseBody.
  ///
  /// In en, this message translates to:
  /// **'Discover packages from configured Lua repositories and track them.'**
  String get discoverBrowseBody;

  /// No description provided for @setupPermissionsGranted.
  ///
  /// In en, this message translates to:
  /// **'Permissions granted'**
  String get setupPermissionsGranted;

  /// No description provided for @setupPermissionsPending.
  ///
  /// In en, this message translates to:
  /// **'{count} permissions pending'**
  String setupPermissionsPending(int count);

  /// No description provided for @setupReviewPermissions.
  ///
  /// In en, this message translates to:
  /// **'Review permissions'**
  String get setupReviewPermissions;

  /// No description provided for @authorizePermission.
  ///
  /// In en, this message translates to:
  /// **'Authorize'**
  String get authorizePermission;

  /// No description provided for @permissionNameNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network access'**
  String get permissionNameNetwork;

  /// No description provided for @permissionNameNetworkHost.
  ///
  /// In en, this message translates to:
  /// **'Network access to {host}'**
  String permissionNameNetworkHost(String host);

  /// No description provided for @permissionNameSource.
  ///
  /// In en, this message translates to:
  /// **'Use of the {source} source'**
  String permissionNameSource(String source);

  /// No description provided for @permissionNameBridge.
  ///
  /// In en, this message translates to:
  /// **'Use of the {bridge} bridge'**
  String permissionNameBridge(String bridge);

  /// No description provided for @permissionNameOther.
  ///
  /// In en, this message translates to:
  /// **'Permission {id}'**
  String permissionNameOther(String id);

  /// No description provided for @permissionRequiredNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network access permission required'**
  String get permissionRequiredNetwork;

  /// No description provided for @permissionRequiredNamed.
  ///
  /// In en, this message translates to:
  /// **'Permission required: {names}'**
  String permissionRequiredNamed(String names);

  /// No description provided for @permissionRequiredGeneric.
  ///
  /// In en, this message translates to:
  /// **'Permission required'**
  String get permissionRequiredGeneric;

  /// No description provided for @permissionRequiredTapToAuthorize.
  ///
  /// In en, this message translates to:
  /// **'{summary}. Tap Authorize to review and grant it.'**
  String permissionRequiredTapToAuthorize(String summary);

  /// No description provided for @permissionRequiredCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Waiting for your authorization'**
  String get permissionRequiredCodeLabel;

  /// No description provided for @permissionRequiredDetailBody.
  ///
  /// In en, this message translates to:
  /// **'This package cannot be checked until you grant the missing permission. Nothing is granted until you confirm.'**
  String get permissionRequiredDetailBody;

  /// No description provided for @authorizeAttention.
  ///
  /// In en, this message translates to:
  /// **'Authorize'**
  String get authorizeAttention;

  /// No description provided for @summaryNeedsIntervention.
  ///
  /// In en, this message translates to:
  /// **'Action required'**
  String get summaryNeedsIntervention;

  /// No description provided for @summaryNeedsAttentionBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 package needs attention} other{{count} packages need attention}}'**
  String summaryNeedsAttentionBody(int count);

  /// No description provided for @autogenTitle.
  ///
  /// In en, this message translates to:
  /// **'Autogen'**
  String get autogenTitle;

  /// No description provided for @autogenPasteUrlQuickFill.
  ///
  /// In en, this message translates to:
  /// **'Paste URL to quick-fill'**
  String get autogenPasteUrlQuickFill;

  /// No description provided for @autogenSupportedSources.
  ///
  /// In en, this message translates to:
  /// **'Supported autogen sources'**
  String get autogenSupportedSources;

  /// No description provided for @autogenGithubSource.
  ///
  /// In en, this message translates to:
  /// **'GitHub Android APK autogen'**
  String get autogenGithubSource;

  /// No description provided for @autogenGitlabSource.
  ///
  /// In en, this message translates to:
  /// **'GitLab Android APK autogen'**
  String get autogenGitlabSource;

  /// No description provided for @autogenForgeSourceBody.
  ///
  /// In en, this message translates to:
  /// **'Generate an Android APK package from {forge} releases'**
  String autogenForgeSourceBody(String forge);

  /// No description provided for @autogenInstalledSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Installed apps autogen'**
  String get autogenInstalledSourceTitle;

  /// No description provided for @autogenInstalledSourceBody.
  ///
  /// In en, this message translates to:
  /// **'Scan installed apps and the F-Droid catalog to generate fallback packages'**
  String get autogenInstalledSourceBody;

  /// No description provided for @autogenUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Project URL'**
  String get autogenUrlLabel;

  /// No description provided for @autogenUrlNotMatched.
  ///
  /// In en, this message translates to:
  /// **'This URL does not match a GitHub or GitLab project'**
  String get autogenUrlNotMatched;

  /// No description provided for @autogenForgeFormDescription.
  ///
  /// In en, this message translates to:
  /// **'Fill in the Android package and the {forge} project to generate a package'**
  String autogenForgeFormDescription(String forge);

  /// No description provided for @autogenAndroidPackage.
  ///
  /// In en, this message translates to:
  /// **'Android package'**
  String get autogenAndroidPackage;

  /// No description provided for @autogenPickInstalledApp.
  ///
  /// In en, this message translates to:
  /// **'Choose an installed app'**
  String get autogenPickInstalledApp;

  /// No description provided for @autogenSearchInstalledApps.
  ///
  /// In en, this message translates to:
  /// **'Search by app name or package'**
  String get autogenSearchInstalledApps;

  /// No description provided for @autogenIncludeSystemApps.
  ///
  /// In en, this message translates to:
  /// **'Include system apps'**
  String get autogenIncludeSystemApps;

  /// No description provided for @autogenNoInstalledApps.
  ///
  /// In en, this message translates to:
  /// **'No installed apps available. You can type the package name manually.'**
  String get autogenNoInstalledApps;

  /// No description provided for @autogenOwnerLabel.
  ///
  /// In en, this message translates to:
  /// **'{forge} owner'**
  String autogenOwnerLabel(String forge);

  /// No description provided for @autogenRepositoryLabel.
  ///
  /// In en, this message translates to:
  /// **'{forge} repository'**
  String autogenRepositoryLabel(String forge);

  /// No description provided for @autogenCheckRepository.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get autogenCheckRepository;

  /// No description provided for @autogenRepoChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get autogenRepoChecking;

  /// No description provided for @autogenRepoExists.
  ///
  /// In en, this message translates to:
  /// **'Repository exists'**
  String get autogenRepoExists;

  /// No description provided for @autogenRepoNotFound.
  ///
  /// In en, this message translates to:
  /// **'Repository not found'**
  String get autogenRepoNotFound;

  /// No description provided for @autogenRepoCheckNeedsInput.
  ///
  /// In en, this message translates to:
  /// **'Enter owner and repository first'**
  String get autogenRepoCheckNeedsInput;

  /// No description provided for @autogenRepoCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check the repository'**
  String get autogenRepoCheckFailed;

  /// No description provided for @autogenGitlabHost.
  ///
  /// In en, this message translates to:
  /// **'GitLab host (optional, for self-hosted)'**
  String get autogenGitlabHost;

  /// No description provided for @autogenDisplayNameOptional.
  ///
  /// In en, this message translates to:
  /// **'Display name (optional)'**
  String get autogenDisplayNameOptional;

  /// No description provided for @autogenWorking.
  ///
  /// In en, this message translates to:
  /// **'Working…'**
  String get autogenWorking;

  /// No description provided for @autogenPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get autogenPreview;

  /// No description provided for @autogenBridgeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Getter autogen bridge is not connected'**
  String get autogenBridgeUnavailable;

  /// No description provided for @autogenInputIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Owner, repository, and Android package are required'**
  String get autogenInputIncomplete;

  /// No description provided for @autogenPreviewSummary.
  ///
  /// In en, this message translates to:
  /// **'{candidates} candidates, {skipped} skipped'**
  String autogenPreviewSummary(int candidates, int skipped);

  /// No description provided for @autogenApply.
  ///
  /// In en, this message translates to:
  /// **'Apply all candidates'**
  String get autogenApply;

  /// No description provided for @autogenApplied.
  ///
  /// In en, this message translates to:
  /// **'Applied {count} packages'**
  String autogenApplied(int count);

  /// No description provided for @autogenApplyConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Apply generated packages?'**
  String get autogenApplyConfirmTitle;

  /// No description provided for @autogenTargetRepository.
  ///
  /// In en, this message translates to:
  /// **'Target repository: {repo}'**
  String autogenTargetRepository(String repo);

  /// No description provided for @autogenPackagesToWrite.
  ///
  /// In en, this message translates to:
  /// **'Packages to write:'**
  String get autogenPackagesToWrite;

  /// No description provided for @autogenApplyAction.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get autogenApplyAction;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
