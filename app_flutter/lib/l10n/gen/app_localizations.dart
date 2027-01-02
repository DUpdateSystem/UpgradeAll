// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_cs.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_th.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';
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
    Locale('cs'),
    Locale('de'),
    Locale('es'),
    Locale('fr'),
    Locale('id'),
    Locale('it'),
    Locale('pt'),
    Locale('pt', 'BR'),
    Locale('ru'),
    Locale('ta'),
    Locale('th'),
    Locale('tr'),
    Locale('uk'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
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
  /// **'Add app'**
  String get addPackage;

  /// No description provided for @updatesAvailable.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{All apps are up to date} =1{1 update available} other{{count} updates available}}'**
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
  /// **'Select apps'**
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
  /// **'{count, plural, =0{Select apps} other{{count} selected}}'**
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
  /// **'Internet access for app scripts'**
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

  /// No description provided for @summaryNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 package not installed} other{{count} packages not installed}}'**
  String summaryNotInstalled(int count);

  /// No description provided for @updateStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Status unknown'**
  String get updateStatusUnknown;

  /// No description provided for @summaryUnknown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 package with unknown status} other{{count} packages with unknown status}}'**
  String summaryUnknown(int count);

  /// No description provided for @showUpToDate.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Show 1 up-to-date package} other{Show {count} up-to-date packages}}'**
  String showUpToDate(int count);

  /// No description provided for @getterUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not load your app list'**
  String get getterUnavailable;

  /// No description provided for @startupDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Startup problems'**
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
  /// **'Search apps'**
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
  /// **'No apps match'**
  String get libraryEmpty;

  /// No description provided for @libraryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Discover apps from stores or code repositories to track updates.'**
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
  /// **'{installed} installed • no newer version found'**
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
  /// **'No newer version found'**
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

  /// No description provided for @packageIdLabel.
  ///
  /// In en, this message translates to:
  /// **'App package name'**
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
  /// **'Things to check'**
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
  /// **'UpgradeAll will not suggest versions newer than the one you pin.'**
  String get pinDialogBody;

  /// No description provided for @noUpdateTask.
  ///
  /// In en, this message translates to:
  /// **'No update is needed right now.'**
  String noUpdateTask(String status);

  /// No description provided for @selectPackage.
  ///
  /// In en, this message translates to:
  /// **'Select an app to see details'**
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
  /// **'Tasks are not available right now'**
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
  /// **'App sources'**
  String get sourcesRepositories;

  /// No description provided for @sourcesRepositoriesBody.
  ///
  /// In en, this message translates to:
  /// **'When the same app comes from several sources, the source listed higher wins.'**
  String get sourcesRepositoriesBody;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority {value}'**
  String priority(int value);

  /// No description provided for @sourcesProviders.
  ///
  /// In en, this message translates to:
  /// **'Source types'**
  String get sourcesProviders;

  /// No description provided for @sourcesProvidersBody.
  ///
  /// In en, this message translates to:
  /// **'The kinds of websites and services UpgradeAll can check for updates.'**
  String get sourcesProvidersBody;

  /// No description provided for @sourcesGenerate.
  ///
  /// In en, this message translates to:
  /// **'Add apps automatically'**
  String get sourcesGenerate;

  /// No description provided for @sourcesGenerateBody.
  ///
  /// In en, this message translates to:
  /// **'Scan installed apps, F-Droid or GitHub and add them'**
  String get sourcesGenerateBody;

  /// No description provided for @repositoryLocal.
  ///
  /// In en, this message translates to:
  /// **'Added on this device'**
  String get repositoryLocal;

  /// No description provided for @repositoryOfficial.
  ///
  /// In en, this message translates to:
  /// **'Official app catalog'**
  String get repositoryOfficial;

  /// No description provided for @repositoryAutogen.
  ///
  /// In en, this message translates to:
  /// **'Generated from your device'**
  String get repositoryAutogen;

  /// No description provided for @repositoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other source'**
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
  /// **'Periodically check tracked apps for updates.'**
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

  /// No description provided for @nodeIdTitle.
  ///
  /// In en, this message translates to:
  /// **'This device’s node ID'**
  String get nodeIdTitle;

  /// No description provided for @nodeIdEdit.
  ///
  /// In en, this message translates to:
  /// **'View or change the UUID for this device'**
  String get nodeIdEdit;

  /// No description provided for @nodeIdRandom.
  ///
  /// In en, this message translates to:
  /// **'Generate random ID'**
  String get nodeIdRandom;

  /// No description provided for @nodeIdConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get nodeIdConfirm;

  /// No description provided for @nodeIdInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid UUIDv4 or generate a random ID.'**
  String get nodeIdInvalid;

  /// No description provided for @nodeIdUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not read the current ID. Confirm a new ID to replace it.'**
  String get nodeIdUnavailable;

  /// No description provided for @nodeIdError.
  ///
  /// In en, this message translates to:
  /// **'The node ID operation failed. Try again.'**
  String get nodeIdError;

  /// No description provided for @nodeIdSaved.
  ///
  /// In en, this message translates to:
  /// **'Node ID saved.'**
  String get nodeIdSaved;

  /// No description provided for @backupNodeIdNote.
  ///
  /// In en, this message translates to:
  /// **'Backups include this device’s node ID. Restoring the ID is optional.'**
  String get backupNodeIdNote;

  /// No description provided for @restoreNodeId.
  ///
  /// In en, this message translates to:
  /// **'Restore node ID?'**
  String get restoreNodeId;

  /// No description provided for @restoreNodeIdHelp.
  ///
  /// In en, this message translates to:
  /// **'When should I restore the ID?'**
  String get restoreNodeIdHelp;

  /// No description provided for @restoreNodeIdUse.
  ///
  /// In en, this message translates to:
  /// **'Restore the ID only if you are replacing the old device or restoring it from a backup.'**
  String get restoreNodeIdUse;

  /// No description provided for @nodeIdWarning.
  ///
  /// In en, this message translates to:
  /// **'Do not use the same ID on two devices. This can cause unpredictable behavior.'**
  String get nodeIdWarning;

  /// No description provided for @restoreBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore backup?'**
  String get restoreBackupTitle;

  /// No description provided for @restoreBackupAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreBackupAction;

  /// No description provided for @restoreBackupBody.
  ///
  /// In en, this message translates to:
  /// **'Matching Getter configuration files will be overwritten. Files not in the backup will be kept.'**
  String get restoreBackupBody;

  /// No description provided for @restoreBackupFiles.
  ///
  /// In en, this message translates to:
  /// **'{count} files'**
  String restoreBackupFiles(int count);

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
  /// **'Keeps your apps up to date, like an app store does.'**
  String get aboutBody;

  /// No description provided for @previewBadge.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get previewBadge;

  /// No description provided for @addPackageInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Link or app package name'**
  String get addPackageInputLabel;

  /// No description provided for @addPackageInputHint.
  ///
  /// In en, this message translates to:
  /// **'https://github.com/owner/repo · android/app/org.fdroid.fdroid'**
  String get addPackageInputHint;

  /// No description provided for @addPackageDetected.
  ///
  /// In en, this message translates to:
  /// **'Recognized source: {provider}'**
  String addPackageDetected(String provider);

  /// No description provided for @addPackageUnknown.
  ///
  /// In en, this message translates to:
  /// **'No source recognizes this'**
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
  /// **'Saving an address does not connect to the device. Removing an address keeps the pairing.'**
  String get devicesBody;

  /// No description provided for @addDevice.
  ///
  /// In en, this message translates to:
  /// **'Add device'**
  String get addDevice;

  /// No description provided for @deviceInventory.
  ///
  /// In en, this message translates to:
  /// **'Saved inventory'**
  String get deviceInventory;

  /// No description provided for @deviceInventoryUnknown.
  ///
  /// In en, this message translates to:
  /// **'No inventory has been saved for this device.'**
  String get deviceInventoryUnknown;

  /// No description provided for @deviceInventoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'The saved inventory is empty.'**
  String get deviceInventoryEmpty;

  /// No description provided for @deviceInventoryError.
  ///
  /// In en, this message translates to:
  /// **'Could not read the saved inventory.'**
  String get deviceInventoryError;

  /// No description provided for @deviceInventoryStale.
  ///
  /// In en, this message translates to:
  /// **'This local copy may be out of date.'**
  String get deviceInventoryStale;

  /// No description provided for @deviceInventoryCaptured.
  ///
  /// In en, this message translates to:
  /// **'Captured {time} · Revision {revision}'**
  String deviceInventoryCaptured(String time, int revision);

  /// No description provided for @deviceInventoryVersions.
  ///
  /// In en, this message translates to:
  /// **'Installed: {installed} · Latest: {latest}'**
  String deviceInventoryVersions(String installed, String latest);

  /// No description provided for @deviceInventoryEffective.
  ///
  /// In en, this message translates to:
  /// **'Effective installed version: {version}'**
  String deviceInventoryEffective(String version);

  /// No description provided for @deviceUnpair.
  ///
  /// In en, this message translates to:
  /// **'Unpair'**
  String get deviceUnpair;

  /// No description provided for @deviceUnpairWarning.
  ///
  /// In en, this message translates to:
  /// **'This device will revoke the other device’s access and end the inventory subscription. Saved addresses are removed by default.'**
  String get deviceUnpairWarning;

  /// No description provided for @deviceUnpairKeepAddresses.
  ///
  /// In en, this message translates to:
  /// **'Keep addresses as pending devices'**
  String get deviceUnpairKeepAddresses;

  /// No description provided for @deviceSubscription.
  ///
  /// In en, this message translates to:
  /// **'Inventory subscription'**
  String get deviceSubscription;

  /// No description provided for @deviceSubscriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Subscribe on this device to request the paired device’s inventory. The other device must allow access separately. Unsubscribing keeps any copy already here.'**
  String get deviceSubscriptionHint;

  /// No description provided for @deviceSubscribed.
  ///
  /// In en, this message translates to:
  /// **'Subscribed'**
  String get deviceSubscribed;

  /// No description provided for @deviceNotSubscribed.
  ///
  /// In en, this message translates to:
  /// **'Not subscribed'**
  String get deviceNotSubscribed;

  /// No description provided for @deviceSubscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get deviceSubscribe;

  /// No description provided for @deviceUnsubscribe.
  ///
  /// In en, this message translates to:
  /// **'Unsubscribe'**
  String get deviceUnsubscribe;

  /// No description provided for @deviceSubscriptionError.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm the subscription status. Reopen the subscription to check it.'**
  String get deviceSubscriptionError;

  /// No description provided for @devicePermissions.
  ///
  /// In en, this message translates to:
  /// **'Device permissions'**
  String get devicePermissions;

  /// No description provided for @devicePermissionsHint.
  ///
  /// In en, this message translates to:
  /// **'Choose what the paired device can do here. Clear all permissions to keep it paired without access.'**
  String get devicePermissionsHint;

  /// No description provided for @devicePermissionsSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm the change. Reopen device permissions to check the current settings.'**
  String get devicePermissionsSaveError;

  /// No description provided for @peerReconcileTitle.
  ///
  /// In en, this message translates to:
  /// **'Inventory check interval'**
  String get peerReconcileTitle;

  /// No description provided for @peerReconcileHint.
  ///
  /// In en, this message translates to:
  /// **'Check subscribed inventories on connected devices. This setting does not start a connection.'**
  String get peerReconcileHint;

  /// No description provided for @peerReconcileSeconds.
  ///
  /// In en, this message translates to:
  /// **'Interval in seconds'**
  String get peerReconcileSeconds;

  /// No description provided for @peerReconcileOff.
  ///
  /// In en, this message translates to:
  /// **'Enter 0 to turn off periodic checks. Checks on connection and change notifications stay enabled.'**
  String get peerReconcileOff;

  /// No description provided for @peerReconcileInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number from 0 to 4294967295.'**
  String get peerReconcileInvalid;

  /// No description provided for @peerReconcileError.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm the interval. Reopen this setting to check the saved value.'**
  String get peerReconcileError;

  /// No description provided for @pairingDefaults.
  ///
  /// In en, this message translates to:
  /// **'Default pairing permissions'**
  String get pairingDefaults;

  /// No description provided for @pairingSelection.
  ///
  /// In en, this message translates to:
  /// **'Verify device and permissions'**
  String get pairingSelection;

  /// No description provided for @pairingDefaultsHint.
  ///
  /// In en, this message translates to:
  /// **'Choose which permissions start checked for new devices. Existing permissions won’t change.'**
  String get pairingDefaultsHint;

  /// No description provided for @pairingSelectionHint.
  ///
  /// In en, this message translates to:
  /// **'Compare both fingerprints with the other device. Select what the other device may do on this one.'**
  String get pairingSelectionHint;

  /// No description provided for @pairingLocalFingerprint.
  ///
  /// In en, this message translates to:
  /// **'This device · SHA-256'**
  String get pairingLocalFingerprint;

  /// No description provided for @pairingPeerFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Other device · SHA-256'**
  String get pairingPeerFingerprint;

  /// Button that opens the offline scanner for the other device's public fingerprint. Scanning does not confirm pairing.
  ///
  /// In en, this message translates to:
  /// **'Scan QR code'**
  String get pairingScan;

  /// No description provided for @pairingScanMatch.
  ///
  /// In en, this message translates to:
  /// **'Peer fingerprint matches. Check your fingerprint on the other device too.'**
  String get pairingScanMatch;

  /// No description provided for @pairingScanMismatch.
  ///
  /// In en, this message translates to:
  /// **'This code does not match the other device’s fingerprint. Do not pair if the fingerprints differ.'**
  String get pairingScanMismatch;

  /// No description provided for @pairingScanUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No scan result. Check manually or try again.'**
  String get pairingScanUnavailable;

  /// No description provided for @pairingVerified.
  ///
  /// In en, this message translates to:
  /// **'I checked both fingerprints on the other device.'**
  String get pairingVerified;

  /// No description provided for @pairingInventory.
  ///
  /// In en, this message translates to:
  /// **'Read this device’s app list'**
  String get pairingInventory;

  /// No description provided for @pairingCache.
  ///
  /// In en, this message translates to:
  /// **'Cache shared data'**
  String get pairingCache;

  /// No description provided for @pairingForward.
  ///
  /// In en, this message translates to:
  /// **'Forward (compatibility only, not required for routing)'**
  String get pairingForward;

  /// No description provided for @pairingControl.
  ///
  /// In en, this message translates to:
  /// **'Request remote actions'**
  String get pairingControl;

  /// No description provided for @pairingContinue.
  ///
  /// In en, this message translates to:
  /// **'Confirm pairing'**
  String get pairingContinue;

  /// No description provided for @pairingLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load pairing permissions.'**
  String get pairingLoadError;

  /// No description provided for @pairingSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save default permissions.'**
  String get pairingSaveError;

  /// No description provided for @deviceName.
  ///
  /// In en, this message translates to:
  /// **'Device name'**
  String get deviceName;

  /// No description provided for @deviceAddress.
  ///
  /// In en, this message translates to:
  /// **'Address (host:port)'**
  String get deviceAddress;

  /// No description provided for @devicePair.
  ///
  /// In en, this message translates to:
  /// **'Pair'**
  String get devicePair;

  /// No description provided for @deviceSaveLater.
  ///
  /// In en, this message translates to:
  /// **'Save for later'**
  String get deviceSaveLater;

  /// No description provided for @editDevice.
  ///
  /// In en, this message translates to:
  /// **'Edit device'**
  String get editDevice;

  /// No description provided for @devicePending.
  ///
  /// In en, this message translates to:
  /// **'Unavailable · Pairing pending'**
  String get devicePending;

  /// No description provided for @devicePaired.
  ///
  /// In en, this message translates to:
  /// **'Paired · Connection unknown'**
  String get devicePaired;

  /// No description provided for @removeDeviceAddress.
  ///
  /// In en, this message translates to:
  /// **'Remove address and keep pairing'**
  String get removeDeviceAddress;

  /// No description provided for @devicePairError.
  ///
  /// In en, this message translates to:
  /// **'Pairing is unavailable. Nothing was saved. Choose Save for later to keep just the address.'**
  String get devicePairError;

  /// No description provided for @peerUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the device. Nothing was saved. Choose Save for later to keep just the address.'**
  String get peerUnreachable;

  /// No description provided for @deviceIdentityMismatch.
  ///
  /// In en, this message translates to:
  /// **'The device identity does not match. Check the device and its key.'**
  String get deviceIdentityMismatch;

  /// No description provided for @deviceBindingMismatch.
  ///
  /// In en, this message translates to:
  /// **'Pairing records differ. Check both fingerprints again on both devices.'**
  String get deviceBindingMismatch;

  /// No description provided for @deviceUnconfirmed.
  ///
  /// In en, this message translates to:
  /// **'Pairing was not confirmed. Check both devices before retrying.'**
  String get deviceUnconfirmed;

  /// No description provided for @deviceInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the device name and address (host:port).'**
  String get deviceInvalid;

  /// No description provided for @deviceLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load the device list.'**
  String get deviceLoadError;

  /// No description provided for @deviceSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save device changes.'**
  String get deviceSaveError;

  /// No description provided for @deviceRpcUrl.
  ///
  /// In en, this message translates to:
  /// **'Device address'**
  String get deviceRpcUrl;

  /// No description provided for @localEndpoint.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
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
  /// **'Advanced settings & scripts'**
  String get settingsConfiguration;

  /// No description provided for @configurationTitle.
  ///
  /// In en, this message translates to:
  /// **'Advanced settings'**
  String get configurationTitle;

  /// No description provided for @configurationBody.
  ///
  /// In en, this message translates to:
  /// **'Update channels, download settings, app lists and custom scripts.'**
  String get configurationBody;

  /// No description provided for @configRpcUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings are unavailable'**
  String get configRpcUnavailableTitle;

  /// No description provided for @configRpcUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'Connect to a running UpgradeAll service to change settings, manage scripts or sync sources.'**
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
  /// **'Advanced editing'**
  String get configAdvancedCardTitle;

  /// No description provided for @configAdvancedCardBody.
  ///
  /// In en, this message translates to:
  /// **'{path} has been customized by hand, so the simple controls are hidden to keep your changes intact.'**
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
  /// **'This file was changed somewhere else. Reload it before saving.'**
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
  /// **'Plain-text editor that warns you if the file changed elsewhere.'**
  String get configRawEditorSlice2bNote;

  /// No description provided for @configValidationErrors.
  ///
  /// In en, this message translates to:
  /// **'Problems found'**
  String get configValidationErrors;

  /// No description provided for @configMakeConfSection.
  ///
  /// In en, this message translates to:
  /// **'General update settings'**
  String get configMakeConfSection;

  /// No description provided for @configFilesSection.
  ///
  /// In en, this message translates to:
  /// **'Settings files'**
  String get configFilesSection;

  /// No description provided for @configAcceptKeywords.
  ///
  /// In en, this message translates to:
  /// **'Update channels'**
  String get configAcceptKeywords;

  /// No description provided for @configFeatures.
  ///
  /// In en, this message translates to:
  /// **'Extra options'**
  String get configFeatures;

  /// No description provided for @configFeatureLocked.
  ///
  /// In en, this message translates to:
  /// **'Always on'**
  String get configFeatureLocked;

  /// No description provided for @configMakeOpts.
  ///
  /// In en, this message translates to:
  /// **'Parallel downloads and builds'**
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
  /// **'Download mirrors'**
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
  /// **'HTTP proxy'**
  String get configHttpProxy;

  /// No description provided for @configHttpsProxy.
  ///
  /// In en, this message translates to:
  /// **'HTTPS proxy'**
  String get configHttpsProxy;

  /// No description provided for @configSaveProxy.
  ///
  /// In en, this message translates to:
  /// **'Save proxy'**
  String get configSaveProxy;

  /// No description provided for @configHooksTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom scripts'**
  String get configHooksTitle;

  /// No description provided for @configHooksBody.
  ///
  /// In en, this message translates to:
  /// **'Scripts that run automatically at certain moments, such as after syncing sources or installing an app. You can turn whole files or single steps on and off.'**
  String get configHooksBody;

  /// No description provided for @configHooksExposedPhases.
  ///
  /// In en, this message translates to:
  /// **'Moments when scripts can run'**
  String get configHooksExposedPhases;

  /// No description provided for @configHooksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No custom scripts yet.'**
  String get configHooksEmpty;

  /// No description provided for @configHooksFileEnabled.
  ///
  /// In en, this message translates to:
  /// **'File enabled'**
  String get configHooksFileEnabled;

  /// No description provided for @configHooksFileHidden.
  ///
  /// In en, this message translates to:
  /// **'Turned off'**
  String get configHooksFileHidden;

  /// No description provided for @configHooksMayAbort.
  ///
  /// In en, this message translates to:
  /// **'Can stop the operation'**
  String get configHooksMayAbort;

  /// No description provided for @configEntriesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get configEntriesEmpty;

  /// No description provided for @configAddAtom.
  ///
  /// In en, this message translates to:
  /// **'Add app'**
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
  /// **'App package name (e.g. android/app/org.example)'**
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
  /// **'Leave empty to remove the note'**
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
  /// **'Ignored apps are skipped when checking for updates. This is separate from pinning a version.'**
  String get configMaskNotice;

  /// No description provided for @configWorld.
  ///
  /// In en, this message translates to:
  /// **'Tracked apps'**
  String get configWorld;

  /// No description provided for @configWorldSets.
  ///
  /// In en, this message translates to:
  /// **'App groups'**
  String get configWorldSets;

  /// No description provided for @configWorldSetsHint.
  ///
  /// In en, this message translates to:
  /// **'Named groups of tracked apps.'**
  String get configWorldSetsHint;

  /// No description provided for @configRepoSync.
  ///
  /// In en, this message translates to:
  /// **'Sync sources'**
  String get configRepoSync;

  /// No description provided for @configRepoSyncRunning.
  ///
  /// In en, this message translates to:
  /// **'Syncing sources…'**
  String get configRepoSyncRunning;

  /// No description provided for @configRepoSyncDone.
  ///
  /// In en, this message translates to:
  /// **'Synced {synced} · Skipped {skipped} · Failed {failed}'**
  String configRepoSyncDone(int synced, int skipped, int failed);

  /// No description provided for @configRepoSyncPartialFailure.
  ///
  /// In en, this message translates to:
  /// **'Some sources failed to sync'**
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
  /// **'No sources were synced.'**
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
  /// **'When you save, the file is tidied automatically (consistent indentation, quotes and line endings).'**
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
  /// **'No description for this spot.'**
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
  /// **'Script'**
  String get configEditorSyntaxLua;

  /// No description provided for @configEditorSyntaxIni.
  ///
  /// In en, this message translates to:
  /// **'Settings file'**
  String get configEditorSyntaxIni;

  /// No description provided for @configEditorSyntaxDiff.
  ///
  /// In en, this message translates to:
  /// **'Changes'**
  String get configEditorSyntaxDiff;

  /// No description provided for @configEditorSyntaxPortage.
  ///
  /// In en, this message translates to:
  /// **'App list'**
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
  /// **'Source setup'**
  String get setupSectionTitle;

  /// No description provided for @setupSectionBody.
  ///
  /// In en, this message translates to:
  /// **'Set up built-in and third-party sources. Signing in is optional, and saved passwords stay in secure storage on this device.'**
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
  /// **'Enable without sign-in'**
  String get setupQuickStart;

  /// No description provided for @setupConfigure.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get setupConfigure;

  /// No description provided for @setupSwitchMode.
  ///
  /// In en, this message translates to:
  /// **'Change sign-in method'**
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
  /// **'Clears saved sign-in details and resets this source.'**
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
  /// **'Third-party'**
  String get setupThirdPartyBadge;

  /// No description provided for @setupEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sources can be set up right now.'**
  String get setupEmpty;

  /// No description provided for @setupLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load source setup: {error}'**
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
  /// **'Check this device'**
  String get setupHostCapabilityCheck;

  /// No description provided for @setupHostCapabilityGranted.
  ///
  /// In en, this message translates to:
  /// **'Available on this device'**
  String get setupHostCapabilityGranted;

  /// No description provided for @setupHostCapabilityMissing.
  ///
  /// In en, this message translates to:
  /// **'Not available on this device'**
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
  /// **'Current sign-in method'**
  String get setupActiveMode;

  /// No description provided for @setupErrorCode.
  ///
  /// In en, this message translates to:
  /// **'Error code: {code}'**
  String setupErrorCode(String code);

  /// No description provided for @setupStoredSecretsNotice.
  ///
  /// In en, this message translates to:
  /// **'Passwords and sign-in keys go straight into secure storage on this device and are never written to plain settings files.'**
  String get setupStoredSecretsNotice;

  /// No description provided for @setupRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get setupRefresh;

  /// No description provided for @logsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Activity from update checks, downloads and syncs appears here.'**
  String get logsEmptyBody;

  /// No description provided for @logsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Activity logs are not available on this connection.'**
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
  /// **'Clear logs?'**
  String get logsClearConfirmTitle;

  /// No description provided for @logsClearConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This removes every log message stored in memory.'**
  String get logsClearConfirmBody;

  /// No description provided for @logsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get logsCancel;

  /// No description provided for @logsCleared.
  ///
  /// In en, this message translates to:
  /// **'Cleared {count, plural, =1{1 log message} other{{count} log messages}}'**
  String logsCleared(int count);

  /// No description provided for @logsCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied {count, plural, =1{1 log message} other{{count} log messages}}'**
  String logsCopied(int count);

  /// No description provided for @logsLevelAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get logsLevelAll;

  /// No description provided for @logsLevelInfo.
  ///
  /// In en, this message translates to:
  /// **'Info & above'**
  String get logsLevelInfo;

  /// No description provided for @logsLevelWarn.
  ///
  /// In en, this message translates to:
  /// **'Warnings & errors'**
  String get logsLevelWarn;

  /// No description provided for @logsLevelError.
  ///
  /// In en, this message translates to:
  /// **'Errors only'**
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
  /// **'Installed Magisk/KernelSU/APatch modules can only be listed on a rooted Android device with a module manager. Tracked Magisk modules are still shown above.'**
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
  /// **'Not tracked'**
  String get magiskNotTracked;

  /// No description provided for @trackingOptionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Update preferences'**
  String get trackingOptionsTitle;

  /// No description provided for @trackingUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Update preferences are not available on this connection.'**
  String get trackingUnavailable;

  /// No description provided for @trackingLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load update preferences'**
  String get trackingLoadFailed;

  /// No description provided for @trackingNotTracked.
  ///
  /// In en, this message translates to:
  /// **'This app is not being tracked, so it has no update preferences.'**
  String get trackingNotTracked;

  /// No description provided for @trackingSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save: {error}'**
  String trackingSaveFailed(String error);

  /// No description provided for @trackingPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Set the current version manually'**
  String get trackingPinTitle;

  /// No description provided for @trackingPinBody.
  ///
  /// In en, this message translates to:
  /// **'If UpgradeAll cannot read this app\'s installed version correctly, enter the version you have now. UpgradeAll will compare against it when looking for updates. This does not stop updates.'**
  String get trackingPinBody;

  /// No description provided for @trackingPinLabel.
  ///
  /// In en, this message translates to:
  /// **'Current version'**
  String get trackingPinLabel;

  /// No description provided for @trackingPinSet.
  ///
  /// In en, this message translates to:
  /// **'Save version'**
  String get trackingPinSet;

  /// No description provided for @trackingPinClear.
  ///
  /// In en, this message translates to:
  /// **'Use detected version'**
  String get trackingPinClear;

  /// No description provided for @trackingPinInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a version without spaces.'**
  String get trackingPinInvalid;

  /// No description provided for @trackingEntryMissing.
  ///
  /// In en, this message translates to:
  /// **'Could not find where this app is tracked.'**
  String get trackingEntryMissing;

  /// No description provided for @trackingBetaTitle.
  ///
  /// In en, this message translates to:
  /// **'Include beta versions'**
  String get trackingBetaTitle;

  /// No description provided for @trackingBetaBody.
  ///
  /// In en, this message translates to:
  /// **'Also offer beta versions of this app as updates.'**
  String get trackingBetaBody;

  /// No description provided for @trackingPrereleaseTitle.
  ///
  /// In en, this message translates to:
  /// **'Include preview versions'**
  String get trackingPrereleaseTitle;

  /// No description provided for @trackingPrereleaseBody.
  ///
  /// In en, this message translates to:
  /// **'Also offer preview (pre-release) versions of this app. Beta and preview versions are chosen separately.'**
  String get trackingPrereleaseBody;

  /// No description provided for @trackingMaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Ignore updates for this app'**
  String get trackingMaskTitle;

  /// No description provided for @trackingMaskBody.
  ///
  /// In en, this message translates to:
  /// **'Stop offering updates for this app. You can turn this off again at any time.'**
  String get trackingMaskBody;

  /// No description provided for @trackingMaskInherited.
  ///
  /// In en, this message translates to:
  /// **'Updates for this app are ignored because of a general rule. Change it in the text editor.'**
  String get trackingMaskInherited;

  /// No description provided for @trackingTagsLabel.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get trackingTagsLabel;

  /// No description provided for @trackingTagsHelp.
  ///
  /// In en, this message translates to:
  /// **'Separate tags with commas.'**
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
  /// **'Open in text editor'**
  String get trackingOpenInEditor;

  /// No description provided for @trackingAdvancedFile.
  ///
  /// In en, this message translates to:
  /// **'The settings for {path} were customized by hand'**
  String trackingAdvancedFile(String path);

  /// No description provided for @trackingAdvancedBody.
  ///
  /// In en, this message translates to:
  /// **'Simple controls are hidden for hand-edited settings. Change them in the text editor.'**
  String get trackingAdvancedBody;

  /// No description provided for @discoverTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover apps'**
  String get discoverTitle;

  /// No description provided for @discoverReload.
  ///
  /// In en, this message translates to:
  /// **'Reload'**
  String get discoverReload;

  /// No description provided for @discoverSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search apps from your sources'**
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
  /// **'{visible} of {total} apps'**
  String discoverResultCount(int visible, int total);

  /// No description provided for @discoverNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No apps match'**
  String get discoverNoMatches;

  /// No description provided for @discoverEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No apps from your sources yet'**
  String get discoverEmptyTitle;

  /// No description provided for @discoverEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add and sync the official app source to browse its apps.'**
  String get discoverEmptyBody;

  /// No description provided for @discoverEmptyConfiguredBody.
  ///
  /// In en, this message translates to:
  /// **'The official source is set up, but no apps were found. Sync it, then reload.'**
  String get discoverEmptyConfiguredBody;

  /// No description provided for @discoverUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Cannot browse sources'**
  String get discoverUnavailableTitle;

  /// No description provided for @discoverUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'This connection cannot list apps from your sources.'**
  String get discoverUnavailableBody;

  /// No description provided for @discoverLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load apps from your sources'**
  String get discoverLoadFailed;

  /// No description provided for @discoverOfficialTitle.
  ///
  /// In en, this message translates to:
  /// **'Official app source'**
  String get discoverOfficialTitle;

  /// No description provided for @discoverOfficialBody.
  ///
  /// In en, this message translates to:
  /// **'Add the official UpgradeAll app source (DUpdateSystem/UpgradeAll-rules) and sync it.'**
  String get discoverOfficialBody;

  /// No description provided for @discoverOfficialConfigured.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get discoverOfficialConfigured;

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
  /// **'This source is on {actual}, but it is set to follow {expected}. Sync to switch.'**
  String discoverRepoBranchMismatch(String actual, String expected);

  /// No description provided for @discoverRepoPackageCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 app} other{{count} apps}}'**
  String discoverRepoPackageCount(int count);

  /// No description provided for @discoverInvalidPackages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 app could not be read} other{{count} apps could not be read}}'**
  String discoverInvalidPackages(int count);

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

  /// No description provided for @autogenPasteUrlQuickFill.
  ///
  /// In en, this message translates to:
  /// **'Paste URL to quick-fill'**
  String get autogenPasteUrlQuickFill;

  /// No description provided for @autogenSupportedSources.
  ///
  /// In en, this message translates to:
  /// **'Add from'**
  String get autogenSupportedSources;

  /// No description provided for @autogenGithubSource.
  ///
  /// In en, this message translates to:
  /// **'GitHub project'**
  String get autogenGithubSource;

  /// No description provided for @autogenGitlabSource.
  ///
  /// In en, this message translates to:
  /// **'GitLab project'**
  String get autogenGitlabSource;

  /// No description provided for @autogenCodebergSource.
  ///
  /// In en, this message translates to:
  /// **'Codeberg project'**
  String get autogenCodebergSource;

  /// No description provided for @autogenGiteaSource.
  ///
  /// In en, this message translates to:
  /// **'Gitea / Forgejo project'**
  String get autogenGiteaSource;

  /// No description provided for @autogenGitSource.
  ///
  /// In en, this message translates to:
  /// **'Git repository (Tags / .zip)'**
  String get autogenGitSource;

  /// No description provided for @autogenGitSourceBody.
  ///
  /// In en, this message translates to:
  /// **'Track remote Git tags and download a .zip source archive'**
  String get autogenGitSourceBody;

  /// No description provided for @autogenGiteaHost.
  ///
  /// In en, this message translates to:
  /// **'Gitea / Forgejo host'**
  String get autogenGiteaHost;

  /// No description provided for @autogenGitRemoteUrl.
  ///
  /// In en, this message translates to:
  /// **'Git remote URL'**
  String get autogenGitRemoteUrl;

  /// No description provided for @autogenGitRemoteUrlHelp.
  ///
  /// In en, this message translates to:
  /// **'Supports https://, http://, git://, ssh://, and git@host:owner/repo.git'**
  String get autogenGitRemoteUrlHelp;

  /// No description provided for @autogenGitSourceIdOptional.
  ///
  /// In en, this message translates to:
  /// **'Source ID for SSH key binding (optional)'**
  String get autogenGitSourceIdOptional;

  /// No description provided for @autogenGitIsolatedSshKeys.
  ///
  /// In en, this message translates to:
  /// **'Use isolated SSH keys only for this source'**
  String get autogenGitIsolatedSshKeys;

  /// No description provided for @autogenForgeSourceBody.
  ///
  /// In en, this message translates to:
  /// **'Track an Android app published in {forge} releases'**
  String autogenForgeSourceBody(String forge);

  /// No description provided for @autogenInstalledSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Apps on this device'**
  String get autogenInstalledSourceTitle;

  /// No description provided for @autogenInstalledSourceBody.
  ///
  /// In en, this message translates to:
  /// **'Find installed apps that UpgradeAll can keep up to date, including apps from F-Droid'**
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
  /// **'Enter the {forge} project and the Android package name of its app.'**
  String autogenForgeFormDescription(String forge);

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
  /// **'Enter the owner and repository first'**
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

  /// No description provided for @autogenPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get autogenPreview;

  /// No description provided for @autogenInputIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Enter the owner, repository and Android package name.'**
  String get autogenInputIncomplete;

  /// No description provided for @autogenPreviewSummary.
  ///
  /// In en, this message translates to:
  /// **'{candidates, plural, =0{No new apps to add} =1{1 app to add} other{{candidates} apps to add}}{skipped, plural, =0{} other{ · {skipped} not added}}'**
  String autogenPreviewSummary(int candidates, int skipped);

  /// No description provided for @backgroundLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading background check settings…'**
  String get backgroundLoading;

  /// No description provided for @backgroundAndroidOnly.
  ///
  /// In en, this message translates to:
  /// **'Periodic background checks and notifications are available on Android.'**
  String get backgroundAndroidOnly;

  /// No description provided for @backgroundInterval.
  ///
  /// In en, this message translates to:
  /// **'Check interval'**
  String get backgroundInterval;

  /// No description provided for @backgroundEveryHours.
  ///
  /// In en, this message translates to:
  /// **'{hours, plural, =1{Every hour} other{Every {hours} hours}}'**
  String backgroundEveryHours(int hours);

  /// No description provided for @backgroundWifiOnly.
  ///
  /// In en, this message translates to:
  /// **'Wi-Fi only'**
  String get backgroundWifiOnly;

  /// No description provided for @backgroundWifiOnlyBody.
  ///
  /// In en, this message translates to:
  /// **'Only run background checks on unmetered networks.'**
  String get backgroundWifiOnlyBody;

  /// No description provided for @backgroundChargingOnly.
  ///
  /// In en, this message translates to:
  /// **'Only while charging'**
  String get backgroundChargingOnly;

  /// No description provided for @backgroundNotify.
  ///
  /// In en, this message translates to:
  /// **'Notify about updates'**
  String get backgroundNotify;

  /// No description provided for @backgroundNotifyBody.
  ///
  /// In en, this message translates to:
  /// **'Show a notification when a background check finds updates.'**
  String get backgroundNotifyBody;

  /// No description provided for @backgroundNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get backgroundNotifications;

  /// No description provided for @backgroundNotificationsAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get backgroundNotificationsAllowed;

  /// No description provided for @backgroundNotificationsBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get backgroundNotificationsBlocked;

  /// No description provided for @backgroundNotificationsAllowedBody.
  ///
  /// In en, this message translates to:
  /// **'UpgradeAll can show update and download notifications.'**
  String get backgroundNotificationsAllowedBody;

  /// No description provided for @backgroundNotificationsBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'Notifications are blocked. Background checks still run, but no notification is shown.'**
  String get backgroundNotificationsBlockedBody;

  /// No description provided for @backgroundAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get backgroundAllow;

  /// No description provided for @backgroundWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting…'**
  String get backgroundWaiting;

  /// No description provided for @backgroundRunNow.
  ///
  /// In en, this message translates to:
  /// **'Check now'**
  String get backgroundRunNow;

  /// No description provided for @backgroundRunNowBody.
  ///
  /// In en, this message translates to:
  /// **'Run a single update check in the background.'**
  String get backgroundRunNowBody;

  /// No description provided for @backgroundRunScheduled.
  ///
  /// In en, this message translates to:
  /// **'Background check scheduled. Results appear as a notification.'**
  String get backgroundRunScheduled;

  /// No description provided for @backgroundRunUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Background checks are not available on this platform.'**
  String get backgroundRunUnavailable;

  /// No description provided for @backgroundLastCheck.
  ///
  /// In en, this message translates to:
  /// **'{updates, plural, =0{Last check: no updates} =1{Last check: 1 update} other{Last check: {updates} updates}} in {checked, plural, =1{1 app} other{{checked} apps}}'**
  String backgroundLastCheck(int updates, int checked);

  /// No description provided for @backgroundLastCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Last check failed: {error}'**
  String backgroundLastCheckFailed(String error);

  /// No description provided for @installMethodTitle.
  ///
  /// In en, this message translates to:
  /// **'How to install apps'**
  String get installMethodTitle;

  /// No description provided for @installMethodSystem.
  ///
  /// In en, this message translates to:
  /// **'System installer'**
  String get installMethodSystem;

  /// No description provided for @installMethodShizuku.
  ///
  /// In en, this message translates to:
  /// **'Shizuku'**
  String get installMethodShizuku;

  /// No description provided for @installMethodRoot.
  ///
  /// In en, this message translates to:
  /// **'Root'**
  String get installMethodRoot;

  /// No description provided for @installMethodSystemBody.
  ///
  /// In en, this message translates to:
  /// **'Android asks you to confirm each install.'**
  String get installMethodSystemBody;

  /// No description provided for @installMethodShizukuBody.
  ///
  /// In en, this message translates to:
  /// **'Installs without tapping confirm, using the Shizuku app. No root needed.'**
  String get installMethodShizukuBody;

  /// No description provided for @installMethodRootBody.
  ///
  /// In en, this message translates to:
  /// **'Installs silently using root access.'**
  String get installMethodRootBody;

  /// No description provided for @installShizukuNotReady.
  ///
  /// In en, this message translates to:
  /// **'Shizuku is selected, but it is not ready yet.'**
  String get installShizukuNotReady;

  /// No description provided for @installShizukuNotReadyDetail.
  ///
  /// In en, this message translates to:
  /// **'Shizuku is selected, but it is not ready yet: {detail}'**
  String installShizukuNotReadyDetail(String detail);

  /// No description provided for @installRootNotReady.
  ///
  /// In en, this message translates to:
  /// **'Root is selected, but root access is not available. Installs will fail until root access is granted.'**
  String get installRootNotReady;

  /// No description provided for @installShizukuTitle.
  ///
  /// In en, this message translates to:
  /// **'Shizuku'**
  String get installShizukuTitle;

  /// No description provided for @installRootTitle.
  ///
  /// In en, this message translates to:
  /// **'Root access'**
  String get installRootTitle;

  /// No description provided for @installShizukuUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Shizuku status is not available on this platform.'**
  String get installShizukuUnavailable;

  /// No description provided for @installGrant.
  ///
  /// In en, this message translates to:
  /// **'Grant'**
  String get installGrant;

  /// No description provided for @statusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get statusReady;

  /// No description provided for @statusPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Permission needed'**
  String get statusPermissionRequired;

  /// No description provided for @statusPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission denied'**
  String get statusPermissionDenied;

  /// No description provided for @statusNotRunning.
  ///
  /// In en, this message translates to:
  /// **'Not running'**
  String get statusNotRunning;

  /// No description provided for @statusAvailableLabel.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get statusAvailableLabel;

  /// No description provided for @statusUnavailableLabel.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get statusUnavailableLabel;

  /// No description provided for @shizukuReady.
  ///
  /// In en, this message translates to:
  /// **'Shizuku is ready.'**
  String get shizukuReady;

  /// No description provided for @shizukuReadyRoot.
  ///
  /// In en, this message translates to:
  /// **'Shizuku is ready (running with root).'**
  String get shizukuReadyRoot;

  /// No description provided for @shizukuPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Shizuku permission was denied. Allow UpgradeAll in the Shizuku app.'**
  String get shizukuPermissionDenied;

  /// No description provided for @shizukuPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Shizuku is running. Grant UpgradeAll permission to install with Shizuku.'**
  String get shizukuPermissionRequired;

  /// No description provided for @shizukuNotRunning.
  ///
  /// In en, this message translates to:
  /// **'Shizuku is installed but not running. Start Shizuku and try again.'**
  String get shizukuNotRunning;

  /// No description provided for @shizukuNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'Shizuku is not installed.'**
  String get shizukuNotInstalled;

  /// No description provided for @installAutoDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete downloaded file after install'**
  String get installAutoDelete;

  /// No description provided for @installAutoDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Only downloaded install files saved by UpgradeAll in its own download cache are removed, and only after a successful install.'**
  String get installAutoDeleteBody;

  /// No description provided for @deviceEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit device'**
  String get deviceEdit;

  /// No description provided for @deviceEditAction.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get deviceEditAction;

  /// No description provided for @deviceViewPackages.
  ///
  /// In en, this message translates to:
  /// **'View apps'**
  String get deviceViewPackages;

  /// No description provided for @deviceAddressHelp.
  ///
  /// In en, this message translates to:
  /// **'Enter host:port, tcp://host:port or http(s)://host:port'**
  String get deviceAddressHelp;

  /// No description provided for @deviceTokenLabel.
  ///
  /// In en, this message translates to:
  /// **'Access password (optional)'**
  String get deviceTokenLabel;

  /// No description provided for @deviceTokenHelp.
  ///
  /// In en, this message translates to:
  /// **'Only needed if the other device requires a password. Stored securely on this device.'**
  String get deviceTokenHelp;

  /// No description provided for @deviceTestConnection.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get deviceTestConnection;

  /// No description provided for @deviceInvalidAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid device address, for example tcp://192.168.1.20:7420.'**
  String get deviceInvalidAddress;

  /// No description provided for @deviceNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a device name.'**
  String get deviceNameRequired;

  /// No description provided for @deviceConnectedCount.
  ///
  /// In en, this message translates to:
  /// **'Connected: {count, plural, =0{no tracked apps} =1{1 tracked app} other{{count} tracked apps}}.'**
  String deviceConnectedCount(int count);

  /// No description provided for @discoverBrowse.
  ///
  /// In en, this message translates to:
  /// **'Browse apps from sources'**
  String get discoverBrowse;

  /// No description provided for @discoverBrowseBody.
  ///
  /// In en, this message translates to:
  /// **'Find apps in the sources you have added and track them.'**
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

  /// No description provided for @deviceConnectedCountShort.
  ///
  /// In en, this message translates to:
  /// **'Connected · {count, plural, =0{no tracked apps} =1{1 tracked app} other{{count} tracked apps}}'**
  String deviceConnectedCountShort(int count);

  /// No description provided for @deviceUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not connect: {reason}'**
  String deviceUnreachable(String reason);

  /// No description provided for @deviceUnreachableShort.
  ///
  /// In en, this message translates to:
  /// **'Could not connect · {reason}'**
  String deviceUnreachableShort(String reason);

  /// No description provided for @deviceUnknownError.
  ///
  /// In en, this message translates to:
  /// **'unknown error'**
  String get deviceUnknownError;

  /// No description provided for @deviceInvalidEndpointStatus.
  ///
  /// In en, this message translates to:
  /// **'Invalid device address.'**
  String get deviceInvalidEndpointStatus;

  /// No description provided for @deviceNotTested.
  ///
  /// In en, this message translates to:
  /// **'Not tested yet.'**
  String get deviceNotTested;

  /// No description provided for @deviceNoPackages.
  ///
  /// In en, this message translates to:
  /// **'No tracked apps on this device.'**
  String get deviceNoPackages;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @backupLocalSection.
  ///
  /// In en, this message translates to:
  /// **'Backup to a file'**
  String get backupLocalSection;

  /// No description provided for @backupLocalBody.
  ///
  /// In en, this message translates to:
  /// **'Saves your settings, sources, custom scripts and tracked apps. Passwords, sign-in keys and other secrets are kept in secure storage on this device and are left out of backups for your safety.'**
  String get backupLocalBody;

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get backupExport;

  /// No description provided for @backupRestoreFile.
  ///
  /// In en, this message translates to:
  /// **'Restore from file'**
  String get backupRestoreFile;

  /// No description provided for @backupNeedsService.
  ///
  /// In en, this message translates to:
  /// **'Backup is not available because the UpgradeAll service is not connected.'**
  String get backupNeedsService;

  /// No description provided for @restoreNeedsService.
  ///
  /// In en, this message translates to:
  /// **'Restore is not available because the UpgradeAll service is not connected.'**
  String get restoreNeedsService;

  /// No description provided for @backupNothingToSave.
  ///
  /// In en, this message translates to:
  /// **'There is nothing to back up yet.'**
  String get backupNothingToSave;

  /// No description provided for @backupReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read your settings: {error}'**
  String backupReadFailed(String error);

  /// No description provided for @backupExportCancelled.
  ///
  /// In en, this message translates to:
  /// **'Export cancelled.'**
  String get backupExportCancelled;

  /// No description provided for @backupExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed.'**
  String get backupExportFailed;

  /// No description provided for @backupTextTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup ({count, plural, =1{1 file} other{{count} files}})'**
  String backupTextTitle(int count);

  /// No description provided for @backupTextNote.
  ///
  /// In en, this message translates to:
  /// **'Choosing a file is only available on Android. Copy this backup text and save it somewhere safe.'**
  String get backupTextNote;

  /// No description provided for @backupPasteTitle.
  ///
  /// In en, this message translates to:
  /// **'Paste backup'**
  String get backupPasteTitle;

  /// No description provided for @backupPasteHint.
  ///
  /// In en, this message translates to:
  /// **'Paste the contents of an UpgradeAll backup file'**
  String get backupPasteHint;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @restoreCancelled.
  ///
  /// In en, this message translates to:
  /// **'Restore cancelled.'**
  String get restoreCancelled;

  /// No description provided for @restoreOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the backup file.'**
  String get restoreOpenFailed;

  /// No description provided for @restoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore backup?'**
  String get restoreConfirmTitle;

  /// No description provided for @restoreConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{source} contains {count, plural, =1{1 file} other{{count} files}}{created}.\n\nRestoring replaces the matching settings on this device. Settings that are not in the backup are kept.'**
  String restoreConfirmBody(String source, int count, String created);

  /// No description provided for @restoreCreatedAt.
  ///
  /// In en, this message translates to:
  /// **' (created {date})'**
  String restoreCreatedAt(String date);

  /// No description provided for @restoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restoreAction;

  /// No description provided for @restoreSourceFile.
  ///
  /// In en, this message translates to:
  /// **'The backup'**
  String get restoreSourceFile;

  /// No description provided for @restoreSourceWebdav.
  ///
  /// In en, this message translates to:
  /// **'The WebDAV backup {name}'**
  String restoreSourceWebdav(String name);

  /// No description provided for @restoreDone.
  ///
  /// In en, this message translates to:
  /// **'Restored {count, plural, =1{1 file} other{{count} files}}.'**
  String restoreDone(int count);

  /// No description provided for @restorePartial.
  ///
  /// In en, this message translates to:
  /// **'Restored {restored, plural, =1{1 file} other{{restored} files}}, {failed, plural, =1{1 failed} other{{failed} failed}}: {details}'**
  String restorePartial(int restored, int failed, String details);

  /// No description provided for @backupInvalidEmpty.
  ///
  /// In en, this message translates to:
  /// **'The file is empty.'**
  String get backupInvalidEmpty;

  /// No description provided for @backupInvalidTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The backup file is too large.'**
  String get backupInvalidTooLarge;

  /// No description provided for @backupInvalidJson.
  ///
  /// In en, this message translates to:
  /// **'This is not a valid UpgradeAll backup (the file is damaged or not a backup).'**
  String get backupInvalidJson;

  /// No description provided for @backupInvalidFormat.
  ///
  /// In en, this message translates to:
  /// **'This is not a valid UpgradeAll backup.'**
  String get backupInvalidFormat;

  /// No description provided for @backupInvalidNotBackup.
  ///
  /// In en, this message translates to:
  /// **'This file is not an UpgradeAll backup.'**
  String get backupInvalidNotBackup;

  /// No description provided for @backupInvalidVersion.
  ///
  /// In en, this message translates to:
  /// **'This backup was made by a newer version of UpgradeAll (version {version}). Update UpgradeAll and try again.'**
  String backupInvalidVersion(String version);

  /// No description provided for @backupInvalidNoFiles.
  ///
  /// In en, this message translates to:
  /// **'The backup has no file list.'**
  String get backupInvalidNoFiles;

  /// No description provided for @backupInvalidBadEntry.
  ///
  /// In en, this message translates to:
  /// **'The backup contains damaged content.'**
  String get backupInvalidBadEntry;

  /// No description provided for @backupInvalidEntryFields.
  ///
  /// In en, this message translates to:
  /// **'The backup contains a part without a path or content.'**
  String get backupInvalidEntryFields;

  /// No description provided for @backupInvalidPath.
  ///
  /// In en, this message translates to:
  /// **'The backup contains a file that does not belong to UpgradeAll settings: {path}'**
  String backupInvalidPath(String path);

  /// No description provided for @backupInvalidDuplicate.
  ///
  /// In en, this message translates to:
  /// **'The backup lists {path} twice.'**
  String backupInvalidDuplicate(String path);

  /// No description provided for @backupInvalidEmptyFiles.
  ///
  /// In en, this message translates to:
  /// **'The backup contains no files.'**
  String get backupInvalidEmptyFiles;

  /// No description provided for @webdavSection.
  ///
  /// In en, this message translates to:
  /// **'WebDAV (online storage)'**
  String get webdavSection;

  /// No description provided for @webdavUnavailable.
  ///
  /// In en, this message translates to:
  /// **'WebDAV backup is only available in the Android app.'**
  String get webdavUnavailable;

  /// No description provided for @webdavUrl.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get webdavUrl;

  /// No description provided for @webdavPath.
  ///
  /// In en, this message translates to:
  /// **'Folder on the server (optional)'**
  String get webdavPath;

  /// No description provided for @webdavFilename.
  ///
  /// In en, this message translates to:
  /// **'Backup file name'**
  String get webdavFilename;

  /// No description provided for @webdavUsername.
  ///
  /// In en, this message translates to:
  /// **'Username (optional)'**
  String get webdavUsername;

  /// No description provided for @webdavPassword.
  ///
  /// In en, this message translates to:
  /// **'Password (optional)'**
  String get webdavPassword;

  /// No description provided for @webdavPasswordStored.
  ///
  /// In en, this message translates to:
  /// **'A password is saved securely on this device. Leave empty to keep it.'**
  String get webdavPasswordStored;

  /// No description provided for @webdavPasswordNotStored.
  ///
  /// In en, this message translates to:
  /// **'Saved securely on this device.'**
  String get webdavPasswordNotStored;

  /// No description provided for @webdavRemovePassword.
  ///
  /// In en, this message translates to:
  /// **'Remove saved password'**
  String get webdavRemovePassword;

  /// No description provided for @webdavUpload.
  ///
  /// In en, this message translates to:
  /// **'Back up to WebDAV'**
  String get webdavUpload;

  /// No description provided for @webdavRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore from WebDAV'**
  String get webdavRestore;

  /// No description provided for @webdavList.
  ///
  /// In en, this message translates to:
  /// **'Show backups'**
  String get webdavList;

  /// No description provided for @webdavSaved.
  ///
  /// In en, this message translates to:
  /// **'WebDAV settings saved.'**
  String get webdavSaved;

  /// No description provided for @webdavPasswordRemoved.
  ///
  /// In en, this message translates to:
  /// **'Saved WebDAV password removed.'**
  String get webdavPasswordRemoved;

  /// No description provided for @webdavConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected to the WebDAV server.'**
  String get webdavConnected;

  /// No description provided for @webdavConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the WebDAV server.'**
  String get webdavConnectFailed;

  /// No description provided for @webdavUploaded.
  ///
  /// In en, this message translates to:
  /// **'Backup uploaded ({count, plural, =1{1 file} other{{count} files}}).'**
  String webdavUploaded(int count);

  /// No description provided for @webdavUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'WebDAV upload failed.'**
  String get webdavUploadFailed;

  /// No description provided for @webdavDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not download the backup from WebDAV.'**
  String get webdavDownloadFailed;

  /// No description provided for @webdavListFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not list WebDAV backups.'**
  String get webdavListFailed;

  /// No description provided for @webdavNoBackups.
  ///
  /// In en, this message translates to:
  /// **'No backups found in the WebDAV folder.'**
  String get webdavNoBackups;

  /// No description provided for @webdavFoundBackups.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 backup found. Tap it to restore it.} other{{count} backups found. Tap one to restore it.}}'**
  String webdavFoundBackups(int count);

  /// No description provided for @configFileMakeConf.
  ///
  /// In en, this message translates to:
  /// **'General update settings'**
  String get configFileMakeConf;

  /// No description provided for @configFileMakeConfBody.
  ///
  /// In en, this message translates to:
  /// **'Update channels, extra options, mirrors and proxies'**
  String get configFileMakeConfBody;

  /// No description provided for @configFileMakeGlobals.
  ///
  /// In en, this message translates to:
  /// **'Default settings'**
  String get configFileMakeGlobals;

  /// No description provided for @configFileMakeGlobalsBody.
  ///
  /// In en, this message translates to:
  /// **'Built-in defaults used when you have not changed a setting'**
  String get configFileMakeGlobalsBody;

  /// No description provided for @configFileMakeDefaults.
  ///
  /// In en, this message translates to:
  /// **'Default settings'**
  String get configFileMakeDefaults;

  /// No description provided for @configFileMakeDefaultsBody.
  ///
  /// In en, this message translates to:
  /// **'Defaults supplied by the selected default settings'**
  String get configFileMakeDefaultsBody;

  /// No description provided for @configFileEnv.
  ///
  /// In en, this message translates to:
  /// **'Environment settings'**
  String get configFileEnv;

  /// No description provided for @configFileEnvBody.
  ///
  /// In en, this message translates to:
  /// **'Extra settings passed to downloads and scripts'**
  String get configFileEnvBody;

  /// No description provided for @configFileBashrc.
  ///
  /// In en, this message translates to:
  /// **'Install scripts'**
  String get configFileBashrc;

  /// No description provided for @configFileBashrcBody.
  ///
  /// In en, this message translates to:
  /// **'Scripts that run while an app is being prepared or installed'**
  String get configFileBashrcBody;

  /// No description provided for @configFileEnvHook.
  ///
  /// In en, this message translates to:
  /// **'Per-app environment scripts'**
  String get configFileEnvHook;

  /// No description provided for @configFileEnvHookBody.
  ///
  /// In en, this message translates to:
  /// **'Scripts that change settings for specific apps'**
  String get configFileEnvHookBody;

  /// No description provided for @configFilePostsync.
  ///
  /// In en, this message translates to:
  /// **'After-sync scripts'**
  String get configFilePostsync;

  /// No description provided for @configFilePostsyncBody.
  ///
  /// In en, this message translates to:
  /// **'Scripts that run after sources are synced'**
  String get configFilePostsyncBody;

  /// No description provided for @configFileRepoPostsync.
  ///
  /// In en, this message translates to:
  /// **'Source-specific after-sync scripts'**
  String get configFileRepoPostsync;

  /// No description provided for @configFileRepoPostsyncBody.
  ///
  /// In en, this message translates to:
  /// **'Scripts that a source runs after it is synced'**
  String get configFileRepoPostsyncBody;

  /// No description provided for @configFilePatch.
  ///
  /// In en, this message translates to:
  /// **'Patches'**
  String get configFilePatch;

  /// No description provided for @configFilePatchBody.
  ///
  /// In en, this message translates to:
  /// **'Custom changes applied to apps before installing'**
  String get configFilePatchBody;

  /// No description provided for @configFilePackageMask.
  ///
  /// In en, this message translates to:
  /// **'Ignored apps'**
  String get configFilePackageMask;

  /// No description provided for @configFilePackageMaskBody.
  ///
  /// In en, this message translates to:
  /// **'Apps and versions that are skipped when checking for updates'**
  String get configFilePackageMaskBody;

  /// No description provided for @configFilePackageUnmask.
  ///
  /// In en, this message translates to:
  /// **'No-longer-ignored apps'**
  String get configFilePackageUnmask;

  /// No description provided for @configFilePackageUnmaskBody.
  ///
  /// In en, this message translates to:
  /// **'Apps that should get updates again even if a general rule ignores them'**
  String get configFilePackageUnmaskBody;

  /// No description provided for @configFileAcceptKeywords.
  ///
  /// In en, this message translates to:
  /// **'Per-app update channels'**
  String get configFileAcceptKeywords;

  /// No description provided for @configFileAcceptKeywordsBody.
  ///
  /// In en, this message translates to:
  /// **'Which release channels each app accepts, such as beta versions'**
  String get configFileAcceptKeywordsBody;

  /// No description provided for @configFilePackageUse.
  ///
  /// In en, this message translates to:
  /// **'Per-app options'**
  String get configFilePackageUse;

  /// No description provided for @configFilePackageUseBody.
  ///
  /// In en, this message translates to:
  /// **'Options that apply to specific apps only'**
  String get configFilePackageUseBody;

  /// No description provided for @configFilePackageEnv.
  ///
  /// In en, this message translates to:
  /// **'Per-app settings'**
  String get configFilePackageEnv;

  /// No description provided for @configFilePackageEnvBody.
  ///
  /// In en, this message translates to:
  /// **'Settings files used for specific apps only'**
  String get configFilePackageEnvBody;

  /// No description provided for @configFilePackageLicense.
  ///
  /// In en, this message translates to:
  /// **'Per-app licenses'**
  String get configFilePackageLicense;

  /// No description provided for @configFilePackageLicenseBody.
  ///
  /// In en, this message translates to:
  /// **'Which licenses are accepted for specific apps'**
  String get configFilePackageLicenseBody;

  /// No description provided for @configFileMirrors.
  ///
  /// In en, this message translates to:
  /// **'Download mirrors'**
  String get configFileMirrors;

  /// No description provided for @configFileMirrorsBody.
  ///
  /// In en, this message translates to:
  /// **'Alternative download servers'**
  String get configFileMirrorsBody;

  /// No description provided for @configFileWorldBody.
  ///
  /// In en, this message translates to:
  /// **'The apps UpgradeAll keeps up to date'**
  String get configFileWorldBody;

  /// No description provided for @configFileWorldSetsBody.
  ///
  /// In en, this message translates to:
  /// **'Groups of tracked apps'**
  String get configFileWorldSetsBody;

  /// No description provided for @configFileSet.
  ///
  /// In en, this message translates to:
  /// **'App group: {name}'**
  String configFileSet(String name);

  /// No description provided for @configFileSetBody.
  ///
  /// In en, this message translates to:
  /// **'Apps in this group'**
  String get configFileSetBody;

  /// No description provided for @configFileReposConf.
  ///
  /// In en, this message translates to:
  /// **'App sources'**
  String get configFileReposConf;

  /// No description provided for @configFileReposConfBody.
  ///
  /// In en, this message translates to:
  /// **'Where app lists are downloaded from'**
  String get configFileReposConfBody;

  /// No description provided for @configFilePermissions.
  ///
  /// In en, this message translates to:
  /// **'Source permissions'**
  String get configFilePermissions;

  /// No description provided for @configFilePermissionsBody.
  ///
  /// In en, this message translates to:
  /// **'Which permissions you have allowed for sources and scripts'**
  String get configFilePermissionsBody;

  /// No description provided for @configFileOther.
  ///
  /// In en, this message translates to:
  /// **'Other settings file'**
  String get configFileOther;

  /// No description provided for @configKeywordStable.
  ///
  /// In en, this message translates to:
  /// **'Stable releases'**
  String get configKeywordStable;

  /// No description provided for @configKeywordBeta.
  ///
  /// In en, this message translates to:
  /// **'Beta releases'**
  String get configKeywordBeta;

  /// No description provided for @configKeywordPrerelease.
  ///
  /// In en, this message translates to:
  /// **'Preview releases'**
  String get configKeywordPrerelease;

  /// No description provided for @configKeywordAll.
  ///
  /// In en, this message translates to:
  /// **'All channels'**
  String get configKeywordAll;

  /// No description provided for @configFeatureUserpriv.
  ///
  /// In en, this message translates to:
  /// **'Run builds with limited permissions'**
  String get configFeatureUserpriv;

  /// No description provided for @configFeatureTest.
  ///
  /// In en, this message translates to:
  /// **'Run app tests when building'**
  String get configFeatureTest;

  /// No description provided for @configFeatureUnknownWarn.
  ///
  /// In en, this message translates to:
  /// **'Warn about unknown options'**
  String get configFeatureUnknownWarn;

  /// No description provided for @hookPhasePkgPretend.
  ///
  /// In en, this message translates to:
  /// **'Before checking an install'**
  String get hookPhasePkgPretend;

  /// No description provided for @hookPhasePkgSetup.
  ///
  /// In en, this message translates to:
  /// **'Before preparing an install'**
  String get hookPhasePkgSetup;

  /// No description provided for @hookPhasePkgNofetch.
  ///
  /// In en, this message translates to:
  /// **'When a download is missing'**
  String get hookPhasePkgNofetch;

  /// No description provided for @hookPhaseSrcUnpack.
  ///
  /// In en, this message translates to:
  /// **'While unpacking'**
  String get hookPhaseSrcUnpack;

  /// No description provided for @hookPhaseSrcPrepare.
  ///
  /// In en, this message translates to:
  /// **'While preparing files'**
  String get hookPhaseSrcPrepare;

  /// No description provided for @hookPhaseSrcInstall.
  ///
  /// In en, this message translates to:
  /// **'While installing files'**
  String get hookPhaseSrcInstall;

  /// No description provided for @hookPhasePkgPreinst.
  ///
  /// In en, this message translates to:
  /// **'Just before installing'**
  String get hookPhasePkgPreinst;

  /// No description provided for @hookPhasePkgPostinst.
  ///
  /// In en, this message translates to:
  /// **'Just after installing'**
  String get hookPhasePkgPostinst;

  /// No description provided for @hookPhasePostsync.
  ///
  /// In en, this message translates to:
  /// **'After syncing sources'**
  String get hookPhasePostsync;

  /// No description provided for @hookPhaseRepoPostsync.
  ///
  /// In en, this message translates to:
  /// **'After syncing a source'**
  String get hookPhaseRepoPostsync;

  /// No description provided for @hookErrors.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 error} other{{count} errors}}'**
  String hookErrors(int count);

  /// No description provided for @diagSeverityError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get diagSeverityError;

  /// No description provided for @diagSeverityWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get diagSeverityWarning;

  /// No description provided for @diagSeverityInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get diagSeverityInfo;

  /// No description provided for @diagPosition.
  ///
  /// In en, this message translates to:
  /// **'Line {line}, column {column}'**
  String diagPosition(int line, int column);

  /// No description provided for @configMessageUnknown.
  ///
  /// In en, this message translates to:
  /// **'UpgradeAll reported a problem with this file.'**
  String get configMessageUnknown;

  /// No description provided for @cfgMsgConfigAcceptKeywordsDescription.
  ///
  /// In en, this message translates to:
  /// **'Which release channels to accept, such as stable, beta or preview versions.'**
  String get cfgMsgConfigAcceptKeywordsDescription;

  /// No description provided for @cfgMsgConfigAcceptLicenseDescription.
  ///
  /// In en, this message translates to:
  /// **'Which licenses are accepted.'**
  String get cfgMsgConfigAcceptLicenseDescription;

  /// No description provided for @cfgMsgConfigDistdirDescription.
  ///
  /// In en, this message translates to:
  /// **'Folder where downloaded files are stored.'**
  String get cfgMsgConfigDistdirDescription;

  /// No description provided for @cfgMsgConfigEmergeDefaultOptsDescription.
  ///
  /// In en, this message translates to:
  /// **'Default options used when installing.'**
  String get cfgMsgConfigEmergeDefaultOptsDescription;

  /// No description provided for @cfgMsgConfigFeaturesDescription.
  ///
  /// In en, this message translates to:
  /// **'Extra options that change how installs and builds run.'**
  String get cfgMsgConfigFeaturesDescription;

  /// No description provided for @cfgMsgConfigFeaturesTestDescription.
  ///
  /// In en, this message translates to:
  /// **'Run the app tests while building.'**
  String get cfgMsgConfigFeaturesTestDescription;

  /// No description provided for @cfgMsgConfigFeaturesUnknownFeaturesWarnDescription.
  ///
  /// In en, this message translates to:
  /// **'Warn when an option is not recognized.'**
  String get cfgMsgConfigFeaturesUnknownFeaturesWarnDescription;

  /// No description provided for @cfgMsgConfigFeaturesUserprivDescription.
  ///
  /// In en, this message translates to:
  /// **'Run builds with limited permissions for safety.'**
  String get cfgMsgConfigFeaturesUserprivDescription;

  /// No description provided for @cfgMsgConfigGentooMirrorsDescription.
  ///
  /// In en, this message translates to:
  /// **'Alternative servers used for downloads.'**
  String get cfgMsgConfigGentooMirrorsDescription;

  /// No description provided for @cfgMsgConfigMakeoptsDescription.
  ///
  /// In en, this message translates to:
  /// **'How many jobs can run at the same time.'**
  String get cfgMsgConfigMakeoptsDescription;

  /// No description provided for @cfgMsgConfigNotesDescription.
  ///
  /// In en, this message translates to:
  /// **'A personal note attached to a tracked app.'**
  String get cfgMsgConfigNotesDescription;

  /// No description provided for @cfgMsgConfigPortageLogdirDescription.
  ///
  /// In en, this message translates to:
  /// **'Folder where build logs are stored.'**
  String get cfgMsgConfigPortageLogdirDescription;

  /// No description provided for @cfgMsgConfigPortageTmpdirDescription.
  ///
  /// In en, this message translates to:
  /// **'Folder used for temporary files while building.'**
  String get cfgMsgConfigPortageTmpdirDescription;

  /// No description provided for @cfgMsgConfigReposConfPriorityDescription.
  ///
  /// In en, this message translates to:
  /// **'When sources overlap, the one with the higher priority wins.'**
  String get cfgMsgConfigReposConfPriorityDescription;

  /// No description provided for @cfgMsgConfigReposConfSyncHooksOnlyOnChangeDescription.
  ///
  /// In en, this message translates to:
  /// **'Run after-sync scripts only when the source actually changed.'**
  String get cfgMsgConfigReposConfSyncHooksOnlyOnChangeDescription;

  /// No description provided for @cfgMsgConfigTagsDescription.
  ///
  /// In en, this message translates to:
  /// **'Labels you attach to tracked apps.'**
  String get cfgMsgConfigTagsDescription;

  /// No description provided for @cfgMsgConfigUseDescription.
  ///
  /// In en, this message translates to:
  /// **'Optional features to turn on or off.'**
  String get cfgMsgConfigUseDescription;

  /// No description provided for @cfgMsgConfigUseOrderDescription.
  ///
  /// In en, this message translates to:
  /// **'The order in which feature settings are applied.'**
  String get cfgMsgConfigUseOrderDescription;

  /// No description provided for @cfgMsgHookApiEapplyUserDescription.
  ///
  /// In en, this message translates to:
  /// **'Applies your patches to an app.'**
  String get cfgMsgHookApiEapplyUserDescription;

  /// No description provided for @cfgMsgHookApiGetterBuiltinDescription.
  ///
  /// In en, this message translates to:
  /// **'Built-in helper functions for scripts.'**
  String get cfgMsgHookApiGetterBuiltinDescription;

  /// No description provided for @cfgMsgHookCtxAbortDescription.
  ///
  /// In en, this message translates to:
  /// **'Stops the current operation.'**
  String get cfgMsgHookCtxAbortDescription;

  /// No description provided for @cfgMsgHookCtxHostHttpGetDescription.
  ///
  /// In en, this message translates to:
  /// **'Downloads content from a web address.'**
  String get cfgMsgHookCtxHostHttpGetDescription;

  /// No description provided for @cfgMsgHookCtxLogDescription.
  ///
  /// In en, this message translates to:
  /// **'Writes a message to the activity log.'**
  String get cfgMsgHookCtxLogDescription;

  /// No description provided for @cfgMsgHookCtxWorkDirDescription.
  ///
  /// In en, this message translates to:
  /// **'The folder the script is working in.'**
  String get cfgMsgHookCtxWorkDirDescription;

  /// No description provided for @cfgMsgHookDisabledMarkerDescription.
  ///
  /// In en, this message translates to:
  /// **'Marks a script step as turned off.'**
  String get cfgMsgHookDisabledMarkerDescription;

  /// No description provided for @cfgMsgWorldPinVersionDescription.
  ///
  /// In en, this message translates to:
  /// **'A version you entered manually to compare updates against.'**
  String get cfgMsgWorldPinVersionDescription;

  /// No description provided for @cfgMsgConfigDownloadAutoRetryMaxAttemptsDescription.
  ///
  /// In en, this message translates to:
  /// **'How many times a failed download is retried.'**
  String get cfgMsgConfigDownloadAutoRetryMaxAttemptsDescription;

  /// No description provided for @cfgMsgConfigDownloadResumeDescription.
  ///
  /// In en, this message translates to:
  /// **'Continue interrupted downloads instead of starting over.'**
  String get cfgMsgConfigDownloadResumeDescription;

  /// No description provided for @cfgMsgConfigDownloadRetryBackoffMsDescription.
  ///
  /// In en, this message translates to:
  /// **'How long to wait before retrying a failed download.'**
  String get cfgMsgConfigDownloadRetryBackoffMsDescription;

  /// No description provided for @cfgMsgConfigFetchcommandDescription.
  ///
  /// In en, this message translates to:
  /// **'Custom command used to download files.'**
  String get cfgMsgConfigFetchcommandDescription;

  /// No description provided for @cfgMsgConfigResumecommandDescription.
  ///
  /// In en, this message translates to:
  /// **'Custom command used to continue interrupted downloads.'**
  String get cfgMsgConfigResumecommandDescription;

  /// No description provided for @cfgMsgConfigHttpProxyDescription.
  ///
  /// In en, this message translates to:
  /// **'Proxy server used for HTTP downloads.'**
  String get cfgMsgConfigHttpProxyDescription;

  /// No description provided for @cfgMsgConfigHttpsProxyDescription.
  ///
  /// In en, this message translates to:
  /// **'Proxy server used for HTTPS downloads.'**
  String get cfgMsgConfigHttpsProxyDescription;

  /// No description provided for @cfgMsgConfigMirrorsDescription.
  ///
  /// In en, this message translates to:
  /// **'Alternative download servers.'**
  String get cfgMsgConfigMirrorsDescription;

  /// No description provided for @cfgMsgConfigPackageAcceptKeywordsDescription.
  ///
  /// In en, this message translates to:
  /// **'Release channels accepted for specific apps.'**
  String get cfgMsgConfigPackageAcceptKeywordsDescription;

  /// No description provided for @cfgMsgConfigPackageEnvDescription.
  ///
  /// In en, this message translates to:
  /// **'Settings used for specific apps.'**
  String get cfgMsgConfigPackageEnvDescription;

  /// No description provided for @cfgMsgConfigPackageLicenseDescription.
  ///
  /// In en, this message translates to:
  /// **'Licenses accepted for specific apps.'**
  String get cfgMsgConfigPackageLicenseDescription;

  /// No description provided for @cfgMsgConfigPackageMaskDescription.
  ///
  /// In en, this message translates to:
  /// **'Apps and versions that are ignored when checking for updates.'**
  String get cfgMsgConfigPackageMaskDescription;

  /// No description provided for @cfgMsgConfigPackageUnmaskDescription.
  ///
  /// In en, this message translates to:
  /// **'Apps that receive updates again.'**
  String get cfgMsgConfigPackageUnmaskDescription;

  /// No description provided for @cfgMsgConfigPackageUseDescription.
  ///
  /// In en, this message translates to:
  /// **'Options for specific apps.'**
  String get cfgMsgConfigPackageUseDescription;

  /// No description provided for @cfgMsgConfigPermissionsDescription.
  ///
  /// In en, this message translates to:
  /// **'Permissions allowed for sources and scripts.'**
  String get cfgMsgConfigPermissionsDescription;

  /// No description provided for @cfgMsgConfigReposConfDescription.
  ///
  /// In en, this message translates to:
  /// **'The app sources UpgradeAll downloads from.'**
  String get cfgMsgConfigReposConfDescription;

  /// No description provided for @cfgMsgConfigReposConfAdvancedAttributesNote.
  ///
  /// In en, this message translates to:
  /// **'This source uses extra settings that can only be edited as text.'**
  String get cfgMsgConfigReposConfAdvancedAttributesNote;

  /// No description provided for @cfgMsgConfigReposConfBooleanDescription.
  ///
  /// In en, this message translates to:
  /// **'A yes/no setting.'**
  String get cfgMsgConfigReposConfBooleanDescription;

  /// No description provided for @cfgMsgConfigSetsDescription.
  ///
  /// In en, this message translates to:
  /// **'Named groups of tracked apps.'**
  String get cfgMsgConfigSetsDescription;

  /// No description provided for @cfgMsgConfigWorldDescription.
  ///
  /// In en, this message translates to:
  /// **'The apps UpgradeAll keeps up to date.'**
  String get cfgMsgConfigWorldDescription;

  /// No description provided for @cfgMsgConfigWorldSetsDescription.
  ///
  /// In en, this message translates to:
  /// **'Groups of tracked apps.'**
  String get cfgMsgConfigWorldSetsDescription;

  /// No description provided for @cfgMsgConfigAdvanced.
  ///
  /// In en, this message translates to:
  /// **'This file was customized by hand.'**
  String get cfgMsgConfigAdvanced;

  /// No description provided for @cfgMsgConfigAdvancedMember.
  ///
  /// In en, this message translates to:
  /// **'A file in this folder was customized by hand.'**
  String get cfgMsgConfigAdvancedMember;

  /// No description provided for @cfgMsgConfigAlwaysAdvancedHook.
  ///
  /// In en, this message translates to:
  /// **'Scripts are always edited as text.'**
  String get cfgMsgConfigAlwaysAdvancedHook;

  /// No description provided for @cfgMsgConfigAlwaysAdvancedPatch.
  ///
  /// In en, this message translates to:
  /// **'Patches are always edited as text.'**
  String get cfgMsgConfigAlwaysAdvancedPatch;

  /// No description provided for @cfgMsgConfigConflict.
  ///
  /// In en, this message translates to:
  /// **'This file was changed somewhere else. Reload it before saving.'**
  String get cfgMsgConfigConflict;

  /// No description provided for @cfgMsgConfigFeatureUnknown.
  ///
  /// In en, this message translates to:
  /// **'This option is not recognized.'**
  String get cfgMsgConfigFeatureUnknown;

  /// No description provided for @cfgMsgConfigFeatureUserprivForced.
  ///
  /// In en, this message translates to:
  /// **'Running builds with limited permissions is always on.'**
  String get cfgMsgConfigFeatureUserprivForced;

  /// No description provided for @cfgMsgConfigFeaturesUserprivLocked.
  ///
  /// In en, this message translates to:
  /// **'Running builds with limited permissions is always on.'**
  String get cfgMsgConfigFeaturesUserprivLocked;

  /// No description provided for @cfgMsgConfigFormatVerificationFailed.
  ///
  /// In en, this message translates to:
  /// **'The file could not be tidied safely, so it was not changed.'**
  String get cfgMsgConfigFormatVerificationFailed;

  /// No description provided for @cfgMsgConfigInvalid.
  ///
  /// In en, this message translates to:
  /// **'This setting is not valid.'**
  String get cfgMsgConfigInvalid;

  /// No description provided for @cfgMsgConfigInvalidMakeopts.
  ///
  /// In en, this message translates to:
  /// **'Enter a number of parallel jobs, such as 4.'**
  String get cfgMsgConfigInvalidMakeopts;

  /// No description provided for @cfgMsgConfigInvalidParams.
  ///
  /// In en, this message translates to:
  /// **'The request was not valid.'**
  String get cfgMsgConfigInvalidParams;

  /// No description provided for @cfgMsgConfigInvalidPath.
  ///
  /// In en, this message translates to:
  /// **'This file location is not valid.'**
  String get cfgMsgConfigInvalidPath;

  /// No description provided for @cfgMsgConfigInvalidValueType.
  ///
  /// In en, this message translates to:
  /// **'This value has the wrong type.'**
  String get cfgMsgConfigInvalidValueType;

  /// No description provided for @cfgMsgConfigIoError.
  ///
  /// In en, this message translates to:
  /// **'The file could not be read or written.'**
  String get cfgMsgConfigIoError;

  /// No description provided for @cfgMsgConfigLuaDisabled.
  ///
  /// In en, this message translates to:
  /// **'Script settings are turned off.'**
  String get cfgMsgConfigLuaDisabled;

  /// No description provided for @cfgMsgConfigMakeoptsNoTruncate.
  ///
  /// In en, this message translates to:
  /// **'A value above the slider maximum is kept as it is.'**
  String get cfgMsgConfigMakeoptsNoTruncate;

  /// No description provided for @cfgMsgConfigMissingPackageEnv.
  ///
  /// In en, this message translates to:
  /// **'A settings file used by an app is missing.'**
  String get cfgMsgConfigMissingPackageEnv;

  /// No description provided for @cfgMsgConfigPackageEnvUnreadable.
  ///
  /// In en, this message translates to:
  /// **'A settings file used by an app could not be read.'**
  String get cfgMsgConfigPackageEnvUnreadable;

  /// No description provided for @cfgMsgConfigParseError.
  ///
  /// In en, this message translates to:
  /// **'The file contains text that could not be understood.'**
  String get cfgMsgConfigParseError;

  /// No description provided for @cfgMsgConfigReadonlyFile.
  ///
  /// In en, this message translates to:
  /// **'This file cannot be changed.'**
  String get cfgMsgConfigReadonlyFile;

  /// No description provided for @cfgMsgConfigReadonlyVariable.
  ///
  /// In en, this message translates to:
  /// **'This setting cannot be changed.'**
  String get cfgMsgConfigReadonlyVariable;

  /// No description provided for @cfgMsgConfigSymlinkRejected.
  ///
  /// In en, this message translates to:
  /// **'Links to other files are not allowed here.'**
  String get cfgMsgConfigSymlinkRejected;

  /// No description provided for @cfgMsgConfigSyntaxError.
  ///
  /// In en, this message translates to:
  /// **'There is a writing mistake in this file.'**
  String get cfgMsgConfigSyntaxError;

  /// No description provided for @cfgMsgConfigTextStateInvalid.
  ///
  /// In en, this message translates to:
  /// **'This list contains something that could not be read.'**
  String get cfgMsgConfigTextStateInvalid;

  /// No description provided for @cfgMsgConfigUnexpectedAssignment.
  ///
  /// In en, this message translates to:
  /// **'There is an unexpected setting here.'**
  String get cfgMsgConfigUnexpectedAssignment;

  /// No description provided for @cfgMsgConfigUnexpectedExpression.
  ///
  /// In en, this message translates to:
  /// **'There is unexpected content here.'**
  String get cfgMsgConfigUnexpectedExpression;

  /// No description provided for @cfgMsgConfigUnexpectedFileKind.
  ///
  /// In en, this message translates to:
  /// **'This file is not the expected type.'**
  String get cfgMsgConfigUnexpectedFileKind;

  /// No description provided for @cfgMsgConfigUnexpectedSemicolon.
  ///
  /// In en, this message translates to:
  /// **'There is an unexpected semicolon here.'**
  String get cfgMsgConfigUnexpectedSemicolon;

  /// No description provided for @cfgMsgConfigUnexpectedStatement.
  ///
  /// In en, this message translates to:
  /// **'There is an unexpected instruction here.'**
  String get cfgMsgConfigUnexpectedStatement;

  /// No description provided for @cfgMsgConfigUnexpectedTarget.
  ///
  /// In en, this message translates to:
  /// **'This item points to something unexpected.'**
  String get cfgMsgConfigUnexpectedTarget;

  /// No description provided for @cfgMsgConfigUnknownReposConfAttribute.
  ///
  /// In en, this message translates to:
  /// **'This source setting is not recognized.'**
  String get cfgMsgConfigUnknownReposConfAttribute;

  /// No description provided for @cfgMsgConfigUnknownVariable.
  ///
  /// In en, this message translates to:
  /// **'This setting is not recognized.'**
  String get cfgMsgConfigUnknownVariable;

  /// No description provided for @cfgMsgConfigUnsupportedPath.
  ///
  /// In en, this message translates to:
  /// **'This file is not supported.'**
  String get cfgMsgConfigUnsupportedPath;

  /// No description provided for @diagPermissionNetwork.
  ///
  /// In en, this message translates to:
  /// **'This app needs internet access to check for updates. Allow network access for its source.'**
  String get diagPermissionNetwork;

  /// No description provided for @diagPermissionGeneric.
  ///
  /// In en, this message translates to:
  /// **'This app needs a permission that has not been granted yet.'**
  String get diagPermissionGeneric;

  /// No description provided for @diagSourceNotFound.
  ///
  /// In en, this message translates to:
  /// **'The update source could not find this app.'**
  String get diagSourceNotFound;

  /// No description provided for @diagSourceHttpError.
  ///
  /// In en, this message translates to:
  /// **'The update source could not be reached or returned an error.'**
  String get diagSourceHttpError;

  /// No description provided for @diagGeneric.
  ///
  /// In en, this message translates to:
  /// **'UpgradeAll noticed a problem while checking this app.'**
  String get diagGeneric;

  /// No description provided for @channelStable.
  ///
  /// In en, this message translates to:
  /// **'Stable'**
  String get channelStable;

  /// No description provided for @channelBeta.
  ///
  /// In en, this message translates to:
  /// **'Beta'**
  String get channelBeta;

  /// No description provided for @channelPrerelease.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get channelPrerelease;

  /// No description provided for @severityCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get severityCritical;

  /// No description provided for @severityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get severityHigh;

  /// No description provided for @severityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get severityMedium;

  /// No description provided for @severityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get severityLow;

  /// No description provided for @logLevelTrace.
  ///
  /// In en, this message translates to:
  /// **'TRACE'**
  String get logLevelTrace;

  /// No description provided for @logLevelDebug.
  ///
  /// In en, this message translates to:
  /// **'DEBUG'**
  String get logLevelDebug;

  /// No description provided for @logLevelInfo.
  ///
  /// In en, this message translates to:
  /// **'INFO'**
  String get logLevelInfo;

  /// No description provided for @logLevelWarn.
  ///
  /// In en, this message translates to:
  /// **'WARN'**
  String get logLevelWarn;

  /// No description provided for @logLevelError.
  ///
  /// In en, this message translates to:
  /// **'ERROR'**
  String get logLevelError;

  /// No description provided for @autogenTitle.
  ///
  /// In en, this message translates to:
  /// **'Add apps automatically'**
  String get autogenTitle;

  /// No description provided for @autogenPreviewInstalled.
  ///
  /// In en, this message translates to:
  /// **'Find apps on this device'**
  String get autogenPreviewInstalled;

  /// No description provided for @autogenRefreshFdroid.
  ///
  /// In en, this message translates to:
  /// **'Refresh F-Droid catalog'**
  String get autogenRefreshFdroid;

  /// No description provided for @autogenPreviewFdroid.
  ///
  /// In en, this message translates to:
  /// **'Match with F-Droid'**
  String get autogenPreviewFdroid;

  /// No description provided for @autogenBridgeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Adding apps automatically is not available on this connection.'**
  String get autogenBridgeUnavailable;

  /// No description provided for @autogenWorking.
  ///
  /// In en, this message translates to:
  /// **'Working…'**
  String get autogenWorking;

  /// No description provided for @autogenFdroidStatus.
  ///
  /// In en, this message translates to:
  /// **'F-Droid app list ({source}): {apps} apps, {releases} versions'**
  String autogenFdroidStatus(String source, int apps, int releases);

  /// No description provided for @autogenCacheKey.
  ///
  /// In en, this message translates to:
  /// **'Saved catalog: {key}'**
  String autogenCacheKey(String key);

  /// No description provided for @autogenScanStats.
  ///
  /// In en, this message translates to:
  /// **'Checked {seen} apps, kept {returned}, skipped {system} system apps and UpgradeAll itself ({self})'**
  String autogenScanStats(int seen, int returned, int system, int self);

  /// No description provided for @autogenCandidates.
  ///
  /// In en, this message translates to:
  /// **'Can be added'**
  String get autogenCandidates;

  /// No description provided for @autogenSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get autogenSkipped;

  /// No description provided for @autogenDiagnostics.
  ///
  /// In en, this message translates to:
  /// **'Problems'**
  String get autogenDiagnostics;

  /// No description provided for @autogenGithubSection.
  ///
  /// In en, this message translates to:
  /// **'Generate from a GitHub repository'**
  String get autogenGithubSection;

  /// No description provided for @autogenGithubOwner.
  ///
  /// In en, this message translates to:
  /// **'GitHub owner'**
  String get autogenGithubOwner;

  /// No description provided for @autogenGithubRepo.
  ///
  /// In en, this message translates to:
  /// **'GitHub repository'**
  String get autogenGithubRepo;

  /// No description provided for @autogenAndroidPackage.
  ///
  /// In en, this message translates to:
  /// **'Android package name'**
  String get autogenAndroidPackage;

  /// No description provided for @autogenDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Display name (optional)'**
  String get autogenDisplayName;

  /// No description provided for @autogenPreviewGithub.
  ///
  /// In en, this message translates to:
  /// **'Preview GitHub app'**
  String get autogenPreviewGithub;

  /// No description provided for @autogenGithubIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Fill in the owner, repository and Android package name.'**
  String get autogenGithubIncomplete;

  /// No description provided for @autogenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not add apps.'**
  String get autogenFailed;

  /// No description provided for @autogenConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Add these apps?'**
  String get autogenConfirmTitle;

  /// No description provided for @autogenTargetRepo.
  ///
  /// In en, this message translates to:
  /// **'Saved to: {repo}'**
  String autogenTargetRepo(String repo);

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get apply;

  /// No description provided for @setupInstalledTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up installed apps'**
  String get setupInstalledTitle;

  /// No description provided for @setupPreviewUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not load the list of installed apps: {error}'**
  String setupPreviewUnavailable(String error);

  /// No description provided for @setupApplyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save your selection: {error}'**
  String setupApplyFailed(String error);

  /// No description provided for @setupInstalledFallback.
  ///
  /// In en, this message translates to:
  /// **'Installed on this device'**
  String get setupInstalledFallback;

  /// No description provided for @setupTrackSelected.
  ///
  /// In en, this message translates to:
  /// **'Track selected apps'**
  String get setupTrackSelected;

  /// No description provided for @setupApplying.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get setupApplying;

  /// No description provided for @migrationTitle.
  ///
  /// In en, this message translates to:
  /// **'Import from old version'**
  String get migrationTitle;

  /// No description provided for @migrationFailed.
  ///
  /// In en, this message translates to:
  /// **'Import from the old version failed'**
  String get migrationFailed;

  /// No description provided for @migrationPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing the old app database'**
  String get migrationPreparing;

  /// No description provided for @migrationNoDatabase.
  ///
  /// In en, this message translates to:
  /// **'No old version data found'**
  String get migrationNoDatabase;

  /// No description provided for @migrationAlreadyDone.
  ///
  /// In en, this message translates to:
  /// **'The old version was already imported'**
  String get migrationAlreadyDone;

  /// No description provided for @migrationImported.
  ///
  /// In en, this message translates to:
  /// **'Legacy migration imported {count} records'**
  String migrationImported(int count);

  /// No description provided for @migrationTrackedAfter.
  ///
  /// In en, this message translates to:
  /// **'{count} tracked apps after import'**
  String migrationTrackedAfter(int count);

  /// No description provided for @migrationMissingDefinition.
  ///
  /// In en, this message translates to:
  /// **'No app information found for {id}'**
  String migrationMissingDefinition(String id);

  /// No description provided for @migrationStart.
  ///
  /// In en, this message translates to:
  /// **'Start import'**
  String get migrationStart;

  /// No description provided for @migrationRunning.
  ///
  /// In en, this message translates to:
  /// **'Importing…'**
  String get migrationRunning;

  /// No description provided for @migrationBridgeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Importing from the old version is not available on this connection.'**
  String get migrationBridgeUnavailable;

  /// No description provided for @migrationReady.
  ///
  /// In en, this message translates to:
  /// **'Bring over the apps you tracked in UpgradeAll 0.x.'**
  String get migrationReady;

  /// No description provided for @migrationReports.
  ///
  /// In en, this message translates to:
  /// **'Import results'**
  String get migrationReports;

  /// No description provided for @migrationReportImported.
  ///
  /// In en, this message translates to:
  /// **'{message} • imported {count}'**
  String migrationReportImported(String message, int count);

  /// No description provided for @migrationWarning.
  ///
  /// In en, this message translates to:
  /// **'Note: {message}'**
  String migrationWarning(String message);

  /// No description provided for @taskInstallAndroidOnly.
  ///
  /// In en, this message translates to:
  /// **'Installing is only available in the Android app.'**
  String get taskInstallAndroidOnly;

  /// No description provided for @taskInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing…'**
  String get taskInstalling;

  /// No description provided for @taskChooseSaveLocation.
  ///
  /// In en, this message translates to:
  /// **'Choose where to save…'**
  String get taskChooseSaveLocation;

  /// No description provided for @taskOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening…'**
  String get taskOpening;

  /// No description provided for @taskMoreInstallOptions.
  ///
  /// In en, this message translates to:
  /// **'More install options'**
  String get taskMoreInstallOptions;

  /// No description provided for @taskSaveTo.
  ///
  /// In en, this message translates to:
  /// **'Save to…'**
  String get taskSaveTo;

  /// No description provided for @taskOpenWith.
  ///
  /// In en, this message translates to:
  /// **'Open with another app'**
  String get taskOpenWith;

  /// No description provided for @taskWorking.
  ///
  /// In en, this message translates to:
  /// **'Working…'**
  String get taskWorking;

  /// No description provided for @taskInstall.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get taskInstall;

  /// No description provided for @taskSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to the chosen location.'**
  String get taskSaved;

  /// No description provided for @taskModuleInstalled.
  ///
  /// In en, this message translates to:
  /// **'Module installed. Restart your device to activate it.'**
  String get taskModuleInstalled;

  /// No description provided for @taskInstalled.
  ///
  /// In en, this message translates to:
  /// **'Installed successfully.'**
  String get taskInstalled;

  /// No description provided for @taskOpened.
  ///
  /// In en, this message translates to:
  /// **'Opened with another app.'**
  String get taskOpened;

  /// No description provided for @taskSaveCancelled.
  ///
  /// In en, this message translates to:
  /// **'Save cancelled.'**
  String get taskSaveCancelled;

  /// No description provided for @taskInstallCancelled.
  ///
  /// In en, this message translates to:
  /// **'Install cancelled.'**
  String get taskInstallCancelled;

  /// No description provided for @taskSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Save failed'**
  String get taskSaveFailed;

  /// No description provided for @taskOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Open failed'**
  String get taskOpenFailed;

  /// No description provided for @taskInstallFailed.
  ///
  /// In en, this message translates to:
  /// **'Install failed'**
  String get taskInstallFailed;

  /// No description provided for @taskFailureDetail.
  ///
  /// In en, this message translates to:
  /// **'{prefix}: {detail}'**
  String taskFailureDetail(String prefix, String detail);

  /// No description provided for @show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get show;

  /// No description provided for @hide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hide;

  /// No description provided for @serverUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the server. Check the connection and try again.'**
  String get serverUnreachable;

  /// No description provided for @errorDetailHidden.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get errorDetailHidden;

  /// No description provided for @autogenSkipDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This app was listed more than once.'**
  String get autogenSkipDuplicate;

  /// No description provided for @discoverInvalidReason.
  ///
  /// In en, this message translates to:
  /// **'This app\'s information could not be read.'**
  String get discoverInvalidReason;

  /// No description provided for @setupCapCheckUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get setupCapCheckUpdates;

  /// No description provided for @setupCapDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get setupCapDownload;

  /// No description provided for @setupCapDownloadFree.
  ///
  /// In en, this message translates to:
  /// **'Download free apps'**
  String get setupCapDownloadFree;

  /// No description provided for @setupCapDownloadPaid.
  ///
  /// In en, this message translates to:
  /// **'Download paid apps'**
  String get setupCapDownloadPaid;

  /// No description provided for @setupCapVersionHistory.
  ///
  /// In en, this message translates to:
  /// **'See past versions'**
  String get setupCapVersionHistory;

  /// No description provided for @setupCapHigherRateLimit.
  ///
  /// In en, this message translates to:
  /// **'Fewer request limits'**
  String get setupCapHigherRateLimit;

  /// No description provided for @setupCapPrivateProjects.
  ///
  /// In en, this message translates to:
  /// **'Access private projects'**
  String get setupCapPrivateProjects;

  /// No description provided for @setupCapInstalledVersion.
  ///
  /// In en, this message translates to:
  /// **'Read the installed version'**
  String get setupCapInstalledVersion;

  /// No description provided for @setupCapInstallModule.
  ///
  /// In en, this message translates to:
  /// **'Install modules'**
  String get setupCapInstallModule;

  /// No description provided for @setupModeAnonymous.
  ///
  /// In en, this message translates to:
  /// **'Without signing in'**
  String get setupModeAnonymous;

  /// No description provided for @setupModeAccount.
  ///
  /// In en, this message translates to:
  /// **'Signed in with an account'**
  String get setupModeAccount;

  /// No description provided for @setupModeToken.
  ///
  /// In en, this message translates to:
  /// **'Access key'**
  String get setupModeToken;

  /// No description provided for @setupModeCookie.
  ///
  /// In en, this message translates to:
  /// **'Browser sign-in'**
  String get setupModeCookie;

  /// No description provided for @setupModeWebLogin.
  ///
  /// In en, this message translates to:
  /// **'Web sign-in'**
  String get setupModeWebLogin;

  /// No description provided for @setupModeDispenser.
  ///
  /// In en, this message translates to:
  /// **'Shared sign-in service'**
  String get setupModeDispenser;

  /// No description provided for @setupModeRoot.
  ///
  /// In en, this message translates to:
  /// **'Uses root access'**
  String get setupModeRoot;

  /// No description provided for @setupModeFallback.
  ///
  /// In en, this message translates to:
  /// **'Backup sign-in'**
  String get setupModeFallback;

  /// No description provided for @setupPrefDispenserUrl.
  ///
  /// In en, this message translates to:
  /// **'Shared sign-in service address'**
  String get setupPrefDispenserUrl;

  /// No description provided for @autogenSourceCache.
  ///
  /// In en, this message translates to:
  /// **'saved copy'**
  String get autogenSourceCache;

  /// No description provided for @autogenSourceRefreshed.
  ///
  /// In en, this message translates to:
  /// **'just updated'**
  String get autogenSourceRefreshed;

  /// No description provided for @autogenSourceStale.
  ///
  /// In en, this message translates to:
  /// **'older saved copy'**
  String get autogenSourceStale;

  /// No description provided for @diagNotCheckedYet.
  ///
  /// In en, this message translates to:
  /// **'Not checked yet'**
  String get diagNotCheckedYet;

  /// No description provided for @summaryNoTrackedApps.
  ///
  /// In en, this message translates to:
  /// **'No apps tracked yet'**
  String get summaryNoTrackedApps;

  /// No description provided for @diagnosticDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get diagnosticDetails;

  /// No description provided for @diagnosticCopyDetails.
  ///
  /// In en, this message translates to:
  /// **'Copy details'**
  String get diagnosticCopyDetails;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup & restore'**
  String get backupTitle;

  /// No description provided for @backupEntryBody.
  ///
  /// In en, this message translates to:
  /// **'Save your settings and tracked apps to a file or a WebDAV server, or restore them'**
  String get backupEntryBody;

  /// No description provided for @permissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get permissionsTitle;

  /// No description provided for @permissionsSummaryPending.
  ///
  /// In en, this message translates to:
  /// **'{count} waiting for your approval'**
  String permissionsSummaryPending(int count);

  /// No description provided for @permissionsSummaryAllGranted.
  ///
  /// In en, this message translates to:
  /// **'All {count} allowed'**
  String permissionsSummaryAllGranted(int count);

  /// No description provided for @permissionsSummaryNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing needs approval'**
  String get permissionsSummaryNone;

  /// No description provided for @permissionsIntro.
  ///
  /// In en, this message translates to:
  /// **'Sources and app scripts ask before they use the network or run. Allow only what you trust.'**
  String get permissionsIntro;

  /// No description provided for @permissionsScriptsSection.
  ///
  /// In en, this message translates to:
  /// **'App scripts'**
  String get permissionsScriptsSection;

  /// No description provided for @permissionsSourcesSection.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get permissionsSourcesSection;

  /// No description provided for @permissionAllowNetworkBody.
  ///
  /// In en, this message translates to:
  /// **'Lets the update scripts inside apps reach the internet. Without it, those apps cannot check for new versions.'**
  String get permissionAllowNetworkBody;

  /// No description provided for @permissionConnectHost.
  ///
  /// In en, this message translates to:
  /// **'Connect to {host}'**
  String permissionConnectHost(String host);

  /// No description provided for @permissionUseSource.
  ///
  /// In en, this message translates to:
  /// **'Use the {name} source'**
  String permissionUseSource(String name);

  /// No description provided for @permissionInstallPackage.
  ///
  /// In en, this message translates to:
  /// **'Install {package}'**
  String permissionInstallPackage(String package);

  /// No description provided for @permissionHookPostsync.
  ///
  /// In en, this message translates to:
  /// **'Run scripts after syncing'**
  String get permissionHookPostsync;

  /// No description provided for @permissionHookRepoPostsync.
  ///
  /// In en, this message translates to:
  /// **'Run repository scripts after syncing'**
  String get permissionHookRepoPostsync;

  /// No description provided for @permissionBridge.
  ///
  /// In en, this message translates to:
  /// **'Use the {name} connection'**
  String permissionBridge(String name);

  /// No description provided for @permissionGrantAction.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get permissionGrantAction;

  /// No description provided for @permissionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No permissions have been requested.'**
  String get permissionsEmpty;

  /// No description provided for @devicesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} devices'**
  String devicesCount(int count);

  /// No description provided for @settingsBackgroundNotifications.
  ///
  /// In en, this message translates to:
  /// **'Background & notifications'**
  String get settingsBackgroundNotifications;

  /// No description provided for @settingsInstallation.
  ///
  /// In en, this message translates to:
  /// **'Installation'**
  String get settingsInstallation;

  /// No description provided for @backgroundSummaryEvery.
  ///
  /// In en, this message translates to:
  /// **'{state} · every {hours} h'**
  String backgroundSummaryEvery(String state, int hours);

  /// No description provided for @backgroundSummaryOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get backgroundSummaryOn;

  /// No description provided for @backgroundSummaryOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get backgroundSummaryOff;

  /// No description provided for @backgroundSummaryAndroidOnly.
  ///
  /// In en, this message translates to:
  /// **'Available on Android'**
  String get backgroundSummaryAndroidOnly;

  /// No description provided for @installerSystemName.
  ///
  /// In en, this message translates to:
  /// **'System installer'**
  String get installerSystemName;

  /// No description provided for @installerShizukuName.
  ///
  /// In en, this message translates to:
  /// **'Shizuku'**
  String get installerShizukuName;

  /// No description provided for @installerRootName.
  ///
  /// In en, this message translates to:
  /// **'Root'**
  String get installerRootName;

  /// No description provided for @permissionBannerGranted.
  ///
  /// In en, this message translates to:
  /// **'Internet access allowed'**
  String get permissionBannerGranted;

  /// No description provided for @permissionBannerManage.
  ///
  /// In en, this message translates to:
  /// **'Tap to manage permissions'**
  String get permissionBannerManage;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorRepositoryNotSynced.
  ///
  /// In en, this message translates to:
  /// **'The repository {repo} has not been synced yet. Sync it from Discover packages, then try again.'**
  String errorRepositoryNotSynced(String repo);

  /// No description provided for @errorRepositoryNotSyncedUnknown.
  ///
  /// In en, this message translates to:
  /// **'A repository has not been synced yet. Sync it from Discover packages, then try again.'**
  String get errorRepositoryNotSyncedUnknown;

  /// No description provided for @errorRepoSyncGitUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The repository could not be downloaded because Git is not available on this device.'**
  String get errorRepoSyncGitUnavailable;

  /// No description provided for @errorNetworkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the network. Check the connection and try again.'**
  String get errorNetworkFailed;

  /// No description provided for @errorGithubRateLimited.
  ///
  /// In en, this message translates to:
  /// **'GitHub API rate limit reached. Add a GitHub token in Sources or try again later.'**
  String get errorGithubRateLimited;

  /// No description provided for @errorSourceAuthRequired.
  ///
  /// In en, this message translates to:
  /// **'The update source requires authentication. Check its account or token in Sources.'**
  String get errorSourceAuthRequired;

  /// No description provided for @errorInvalidProxy.
  ///
  /// In en, this message translates to:
  /// **'The configured HTTP proxy URL is invalid. Check your proxy settings.'**
  String get errorInvalidProxy;

  /// No description provided for @errorTlsFailed.
  ///
  /// In en, this message translates to:
  /// **'Secure connection (TLS/certificate) failed. Check your network, system clock, or TLS settings.'**
  String get errorTlsFailed;

  /// No description provided for @discoverSyncFailedBanner.
  ///
  /// In en, this message translates to:
  /// **'Could not sync {alias}. {error}'**
  String discoverSyncFailedBanner(String alias, String error);

  /// No description provided for @discoverSyncFailedUnknown.
  ///
  /// In en, this message translates to:
  /// **'The sync did not finish, so no apps were downloaded. Try again.'**
  String get discoverSyncFailedUnknown;

  /// No description provided for @autogenApply.
  ///
  /// In en, this message translates to:
  /// **'Add all listed apps'**
  String get autogenApply;

  /// No description provided for @autogenApplied.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 app added} other{{count} apps added}}'**
  String autogenApplied(int count);

  /// No description provided for @autogenPackagesToWrite.
  ///
  /// In en, this message translates to:
  /// **'Apps to add:'**
  String get autogenPackagesToWrite;

  /// No description provided for @autogenApplyAction.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get autogenApplyAction;

  /// No description provided for @autogenSkipCovered.
  ///
  /// In en, this message translates to:
  /// **'Already provided by {repo}. You can track that app instead.'**
  String autogenSkipCovered(String repo);

  /// No description provided for @autogenSkipCoveredUnknown.
  ///
  /// In en, this message translates to:
  /// **'Already provided by another source. You can track that app instead.'**
  String get autogenSkipCoveredUnknown;

  /// No description provided for @autogenSkipOther.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get autogenSkipOther;

  /// No description provided for @autogenOpenExisting.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get autogenOpenExisting;

  /// No description provided for @autogenTrackFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not track this app. Try again.'**
  String get autogenTrackFailed;

  /// No description provided for @fdroidRefreshNeedsPermission.
  ///
  /// In en, this message translates to:
  /// **'Refreshing the F-Droid catalog needs permission to use F-Droid and connect to f-droid.org.'**
  String get fdroidRefreshNeedsPermission;

  /// No description provided for @autogenCandidatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Apps you can add'**
  String get autogenCandidatesTitle;

  /// No description provided for @webSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to UpgradeAll'**
  String get webSignInTitle;

  /// No description provided for @webSignInBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the access token set on this server.'**
  String get webSignInBody;

  /// No description provided for @webSignInTokenLabel.
  ///
  /// In en, this message translates to:
  /// **'Access token'**
  String get webSignInTokenLabel;

  /// No description provided for @webSignInTokenHint.
  ///
  /// In en, this message translates to:
  /// **'Paste your server token'**
  String get webSignInTokenHint;

  /// No description provided for @webSignInTokenRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the server access token.'**
  String get webSignInTokenRequired;

  /// No description provided for @webSignInAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get webSignInAction;

  /// No description provided for @webSignOutAction.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get webSignOutAction;

  /// No description provided for @statusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get statusUnknown;

  /// No description provided for @statusUnknownLine.
  ///
  /// In en, this message translates to:
  /// **'Installed version unknown'**
  String get statusUnknownLine;

  /// No description provided for @unknownStatusWithLatestLine.
  ///
  /// In en, this message translates to:
  /// **'Latest {latest} · installed version unknown'**
  String unknownStatusWithLatestLine(String latest);

  /// No description provided for @sectionStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Status unknown'**
  String get sectionStatusUnknown;

  /// No description provided for @statusUnknownSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 package has unknown status} other{{count} packages have unknown status}}'**
  String statusUnknownSummary(int count);

  /// No description provided for @webStaleDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Showing saved data'**
  String get webStaleDataTitle;

  /// No description provided for @webStaleDataBody.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh from the server. Tap to try again. {error}'**
  String webStaleDataBody(String error);

  /// No description provided for @webRetryAction.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get webRetryAction;

  /// No description provided for @webSignInUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'That token was not accepted. Check the access token set on the server.'**
  String get webSignInUnauthorized;

  /// No description provided for @webSignInForbidden.
  ///
  /// In en, this message translates to:
  /// **'This server does not allow connections from your network address.'**
  String get webSignInForbidden;

  /// No description provided for @backupConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore backup?'**
  String get backupConfirmTitle;

  /// No description provided for @backupConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{source} contains {count} files{created}.\n\nRestoring overwrites the matching settings files on this device. Files not in the backup are kept.'**
  String backupConfirmBody(String source, int count, String created);

  /// No description provided for @backupConfirmCreated.
  ///
  /// In en, this message translates to:
  /// **' (created {date})'**
  String backupConfirmCreated(String date);

  /// No description provided for @backupConfirmLocalRecipes.
  ///
  /// In en, this message translates to:
  /// **'Local or generated package files: {count}'**
  String backupConfirmLocalRecipes(int count);

  /// No description provided for @backupConfirmScriptsWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning: this backup includes scripts that can run inside UpgradeAll:'**
  String get backupConfirmScriptsWarning;

  /// No description provided for @backupConfirmPermissions.
  ///
  /// In en, this message translates to:
  /// **'Permission grants in this backup ({count}):'**
  String backupConfirmPermissions(int count);

  /// No description provided for @backupConfirmRestorePermissions.
  ///
  /// In en, this message translates to:
  /// **'Also restore these permission grants'**
  String get backupConfirmRestorePermissions;

  /// No description provided for @backupCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get backupCancel;

  /// No description provided for @backupRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupRestoreAction;

  /// No description provided for @backupSourceDefault.
  ///
  /// In en, this message translates to:
  /// **'The backup'**
  String get backupSourceDefault;

  /// No description provided for @backupWarningsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes ({count}):'**
  String backupWarningsTitle(int count);

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Restored {count, plural, =1{1 file} other{{count} files}}.'**
  String backupRestored(int count);

  /// No description provided for @backupRestoredSkipped.
  ///
  /// In en, this message translates to:
  /// **'Restored {count} files. Skipped: {skipped}.'**
  String backupRestoredSkipped(int count, String skipped);

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved ({count, plural, =1{1 file} other{{count} files}}).'**
  String backupSaved(int count);

  /// No description provided for @backupTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The backup is too large to save or restore (limit {limit} MB).'**
  String backupTooLarge(int limit);

  /// No description provided for @backupPermissionsNotRestored.
  ///
  /// In en, this message translates to:
  /// **'Permission grants weren\'t restored. Your current permissions on this device were kept.'**
  String get backupPermissionsNotRestored;

  /// No description provided for @backupFilePermissions.
  ///
  /// In en, this message translates to:
  /// **'Permission grants'**
  String get backupFilePermissions;

  /// No description provided for @backupFileSources.
  ///
  /// In en, this message translates to:
  /// **'App source settings'**
  String get backupFileSources;

  /// No description provided for @backupFileTrackedApps.
  ///
  /// In en, this message translates to:
  /// **'Tracked apps'**
  String get backupFileTrackedApps;

  /// No description provided for @backupWarningItem.
  ///
  /// In en, this message translates to:
  /// **'{file}: {message}'**
  String backupWarningItem(String file, String message);

  /// No description provided for @backupKeptCredentials.
  ///
  /// In en, this message translates to:
  /// **'Kept the sign-in credentials already saved on this device.'**
  String get backupKeptCredentials;

  /// No description provided for @backupRemovedCredentials.
  ///
  /// In en, this message translates to:
  /// **'Removed sign-in credentials because backups do not include secrets. You may need to enter them again after restoring.'**
  String get backupRemovedCredentials;

  /// No description provided for @backupPossibleSecret.
  ///
  /// In en, this message translates to:
  /// **'This file may contain a secret access token. Keep the backup private and move the token to secure storage.'**
  String get backupPossibleSecret;

  /// No description provided for @backupPortableSources.
  ///
  /// In en, this message translates to:
  /// **'Adjusted the saved location of an app source so this backup can be used on another device.'**
  String get backupPortableSources;

  /// No description provided for @backupSkippedLink.
  ///
  /// In en, this message translates to:
  /// **'This link to another file or folder was not backed up.'**
  String get backupSkippedLink;

  /// No description provided for @backupSkippedBinary.
  ///
  /// In en, this message translates to:
  /// **'This file was not backed up because it is not a text file.'**
  String get backupSkippedBinary;

  /// No description provided for @backupWarningUnknown.
  ///
  /// In en, this message translates to:
  /// **'There was a problem with part of this backup. Check your backup and restored settings.'**
  String get backupWarningUnknown;

  /// No description provided for @backupUnknownDate.
  ///
  /// In en, this message translates to:
  /// **'unknown date'**
  String get backupUnknownDate;

  /// No description provided for @backupDateTime.
  ///
  /// In en, this message translates to:
  /// **'{date}, {time}'**
  String backupDateTime(String date, String time);

  /// No description provided for @backupListSeparator.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get backupListSeparator;

  /// No description provided for @backupSentenceSeparator.
  ///
  /// In en, this message translates to:
  /// **' '**
  String get backupSentenceSeparator;

  /// No description provided for @taskInstallUnverifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm unverified installation'**
  String get taskInstallUnverifiedTitle;

  /// No description provided for @taskInstallUnverifiedBody.
  ///
  /// In en, this message translates to:
  /// **'This APK has no published checksum and was not verified as downloaded over HTTPS. Only continue if you trust the source.'**
  String get taskInstallUnverifiedBody;

  /// No description provided for @taskInstallUnverifiedConfirm.
  ///
  /// In en, this message translates to:
  /// **'Install anyway'**
  String get taskInstallUnverifiedConfirm;

  /// No description provided for @taskInstallErrorUnverifiedConfirmationRequired.
  ///
  /// In en, this message translates to:
  /// **'Confirmation is required because this APK has no checksum and was not verified over HTTPS.'**
  String get taskInstallErrorUnverifiedConfirmationRequired;

  /// No description provided for @taskInstallErrorPlanMissing.
  ///
  /// In en, this message translates to:
  /// **'This download cannot be installed directly. Use “Open with another app” or “Save to…”.'**
  String get taskInstallErrorPlanMissing;

  /// No description provided for @taskInstallErrorSha256Mismatch.
  ///
  /// In en, this message translates to:
  /// **'The downloaded file failed verification. Please download it again.'**
  String get taskInstallErrorSha256Mismatch;

  /// No description provided for @taskInstallErrorArtifactMissing.
  ///
  /// In en, this message translates to:
  /// **'The downloaded file is no longer available. Please download it again.'**
  String get taskInstallErrorArtifactMissing;

  /// No description provided for @taskInstallErrorArtifactChanged.
  ///
  /// In en, this message translates to:
  /// **'The downloaded file changed after download. Please download it again.'**
  String get taskInstallErrorArtifactChanged;

  /// No description provided for @taskInstallErrorTaskNotReady.
  ///
  /// In en, this message translates to:
  /// **'This download is no longer waiting for installation.'**
  String get taskInstallErrorTaskNotReady;

  /// No description provided for @taskInstallErrorPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Allow UpgradeAll to install unknown apps in system settings, then try again.'**
  String get taskInstallErrorPermissionRequired;

  /// No description provided for @taskInstallErrorPackageMismatch.
  ///
  /// In en, this message translates to:
  /// **'This APK does not match the tracked app’s package name and was blocked.'**
  String get taskInstallErrorPackageMismatch;

  /// No description provided for @taskInstallErrorInvalidArtifact.
  ///
  /// In en, this message translates to:
  /// **'The downloaded file is not a valid APK package.'**
  String get taskInstallErrorInvalidArtifact;

  /// No description provided for @taskInstallErrorNoHandler.
  ///
  /// In en, this message translates to:
  /// **'No app on this device can open this file.'**
  String get taskInstallErrorNoHandler;

  /// No description provided for @taskInstallErrorRootUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Root access is unavailable. Choose another installer in Settings.'**
  String get taskInstallErrorRootUnavailable;

  /// No description provided for @taskInstallErrorShizukuUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Shizuku is unavailable or not authorized. Open Shizuku or choose another installer in Settings.'**
  String get taskInstallErrorShizukuUnavailable;

  /// No description provided for @taskOpenWithoutPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'Open with another app?'**
  String get taskOpenWithoutPlanTitle;

  /// No description provided for @taskOpenWithoutPlanBody.
  ///
  /// In en, this message translates to:
  /// **'UpgradeAll cannot install this file directly. You can try opening it with another app. Only continue if you trust the source.'**
  String get taskOpenWithoutPlanBody;

  /// No description provided for @taskOpenWithoutPlanConfirm.
  ///
  /// In en, this message translates to:
  /// **'Open with another app'**
  String get taskOpenWithoutPlanConfirm;

  /// No description provided for @taskOpenCancelled.
  ///
  /// In en, this message translates to:
  /// **'Opening cancelled.'**
  String get taskOpenCancelled;

  /// No description provided for @taskInstallPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow UpgradeAll to install apps'**
  String get taskInstallPermissionTitle;

  /// No description provided for @taskInstallPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'Android needs your permission before UpgradeAll can install apps. Open settings and turn on \"Allow from this source\". When you come back, the installation will continue.'**
  String get taskInstallPermissionBody;

  /// No description provided for @taskInstallOpenPermissionSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get taskInstallOpenPermissionSettings;

  /// No description provided for @taskInstallPermissionStillDenied.
  ///
  /// In en, this message translates to:
  /// **'UpgradeAll is still not allowed to install apps. You can open settings again or save the file.'**
  String get taskInstallPermissionStillDenied;

  /// No description provided for @taskInstallPermissionSettingsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open Android settings. Allow UpgradeAll to install unknown apps in system settings, then try again.'**
  String get taskInstallPermissionSettingsFailed;

  /// No description provided for @setupReviewPermissions.
  ///
  /// In en, this message translates to:
  /// **'Review permissions'**
  String get setupReviewPermissions;

  /// No description provided for @downloadAction.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get downloadAction;

  /// No description provided for @updateCheckReadyToDownload.
  ///
  /// In en, this message translates to:
  /// **'Latest version {version} is ready to download'**
  String updateCheckReadyToDownload(String version);

  /// No description provided for @updateCheckDownloadReady.
  ///
  /// In en, this message translates to:
  /// **'An update is ready to download'**
  String get updateCheckDownloadReady;

  /// No description provided for @updateCheckUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Already up to date'**
  String get updateCheckUpToDate;

  /// No description provided for @updateCheckNoCandidates.
  ///
  /// In en, this message translates to:
  /// **'No downloadable version found'**
  String get updateCheckNoCandidates;

  /// No description provided for @permissionsRequiredCount.
  ///
  /// In en, this message translates to:
  /// **'{count} permissions required'**
  String permissionsRequiredCount(int count);

  /// No description provided for @submittedTask.
  ///
  /// In en, this message translates to:
  /// **'Added to your tasks.'**
  String get submittedTask;

  /// No description provided for @permissionsGranted.
  ///
  /// In en, this message translates to:
  /// **'Permissions allowed'**
  String get permissionsGranted;

  /// No description provided for @updateChecksFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not check {failed} of {total} apps. {detail}'**
  String updateChecksFailed(int failed, int total, String detail);

  /// No description provided for @installAvailability.
  ///
  /// In en, this message translates to:
  /// **'Other ways to install'**
  String get installAvailability;

  /// No description provided for @httpTimeoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Request timeout'**
  String get httpTimeoutTitle;

  /// No description provided for @httpTimeoutBody.
  ///
  /// In en, this message translates to:
  /// **'How long to wait for a source to answer. Try 60 seconds on a slow connection.'**
  String get httpTimeoutBody;

  /// No description provided for @httpTimeoutUnit.
  ///
  /// In en, this message translates to:
  /// **'s'**
  String get httpTimeoutUnit;

  /// No description provided for @httpTimeoutInvalid.
  ///
  /// In en, this message translates to:
  /// **'At least 1'**
  String get httpTimeoutInvalid;

  /// No description provided for @httpTimeoutSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String httpTimeoutSeconds(int seconds);

  /// No description provided for @sourcesAccess.
  ///
  /// In en, this message translates to:
  /// **'Permissions & devices'**
  String get sourcesAccess;

  /// No description provided for @webdavSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the WebDAV settings.'**
  String get webdavSaveFailed;

  /// No description provided for @webSignInUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check that it is running and try again.'**
  String get webSignInUnreachable;

  /// No description provided for @autogenPasteUrlBody.
  ///
  /// In en, this message translates to:
  /// **'Fill in the form from a GitHub or GitLab link'**
  String get autogenPasteUrlBody;

  /// No description provided for @addPackageUnknownBody.
  ///
  /// In en, this message translates to:
  /// **'Check the link, or add the app another way below.'**
  String get addPackageUnknownBody;

  /// No description provided for @settingsNetworkTls.
  ///
  /// In en, this message translates to:
  /// **'Server, network & TLS'**
  String get settingsNetworkTls;

  /// No description provided for @settingsNetworkTlsBody.
  ///
  /// In en, this message translates to:
  /// **'Certificate trust order, custom CA certificates, and local RPC server'**
  String get settingsNetworkTlsBody;

  /// No description provided for @networkTlsTitle.
  ///
  /// In en, this message translates to:
  /// **'Server, network & TLS'**
  String get networkTlsTitle;

  /// No description provided for @tlsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'TLS & certificates'**
  String get tlsSectionTitle;

  /// No description provided for @tlsPriorityTitle.
  ///
  /// In en, this message translates to:
  /// **'Certificate trust order'**
  String get tlsPriorityTitle;

  /// No description provided for @tlsPriorityBody.
  ///
  /// In en, this message translates to:
  /// **'Choose whether to trust operating system certificates (including private CAs) or built-in root certificates first.'**
  String get tlsPriorityBody;

  /// No description provided for @tlsPrioritySystem.
  ///
  /// In en, this message translates to:
  /// **'System first'**
  String get tlsPrioritySystem;

  /// No description provided for @tlsPriorityBuiltin.
  ///
  /// In en, this message translates to:
  /// **'Built-in first'**
  String get tlsPriorityBuiltin;

  /// No description provided for @tlsExtraCaTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom CA certificates'**
  String get tlsExtraCaTitle;

  /// No description provided for @tlsExtraCaBody.
  ///
  /// In en, this message translates to:
  /// **'Add PEM or DER certificate file paths trusted for HTTPS requests.'**
  String get tlsExtraCaBody;

  /// No description provided for @tlsExtraCaEmpty.
  ///
  /// In en, this message translates to:
  /// **'No custom CA certificates configured.'**
  String get tlsExtraCaEmpty;

  /// No description provided for @tlsExtraCaAdd.
  ///
  /// In en, this message translates to:
  /// **'Add certificate path'**
  String get tlsExtraCaAdd;

  /// No description provided for @tlsExtraCaAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add custom CA certificate'**
  String get tlsExtraCaAddTitle;

  /// No description provided for @tlsExtraCaPathLabel.
  ///
  /// In en, this message translates to:
  /// **'Certificate file path'**
  String get tlsExtraCaPathLabel;

  /// No description provided for @tlsExtraCaPathHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. /etc/ssl/certs/my-ca.pem'**
  String get tlsExtraCaPathHint;

  /// No description provided for @tlsExtraCaPathInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid certificate file path.'**
  String get tlsExtraCaPathInvalid;

  /// No description provided for @tlsSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save TLS settings'**
  String get tlsSaveAction;

  /// No description provided for @tlsSaved.
  ///
  /// In en, this message translates to:
  /// **'TLS settings saved.'**
  String get tlsSaved;

  /// No description provided for @serverSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Local RPC server'**
  String get serverSectionTitle;

  /// No description provided for @serverUnavailableNote.
  ///
  /// In en, this message translates to:
  /// **'Local RPC server controls are only available when running against a local getter instance.'**
  String get serverUnavailableNote;

  /// No description provided for @serverStatusRunning.
  ///
  /// In en, this message translates to:
  /// **'Running on {address}'**
  String serverStatusRunning(String address);

  /// No description provided for @serverStatusStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped'**
  String get serverStatusStopped;

  /// No description provided for @serverStartAction.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get serverStartAction;

  /// No description provided for @serverStopAction.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get serverStopAction;

  /// No description provided for @serverExposeTitle.
  ///
  /// In en, this message translates to:
  /// **'Expose on local network'**
  String get serverExposeTitle;

  /// No description provided for @serverExposeBody.
  ///
  /// In en, this message translates to:
  /// **'Listen on all network interfaces (0.0.0.0) instead of localhost only.'**
  String get serverExposeBody;

  /// No description provided for @serverAdvancedToggle.
  ///
  /// In en, this message translates to:
  /// **'Advanced address & token'**
  String get serverAdvancedToggle;

  /// No description provided for @serverBindLabel.
  ///
  /// In en, this message translates to:
  /// **'Bind address (optional)'**
  String get serverBindLabel;

  /// No description provided for @serverBindHint.
  ///
  /// In en, this message translates to:
  /// **'127.0.0.1:7420 or 0.0.0.0:7420'**
  String get serverBindHint;

  /// No description provided for @serverBindInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid host:port address (for example 127.0.0.1:7420 or [::1]:7420).'**
  String get serverBindInvalid;

  /// No description provided for @serverTokenLabel.
  ///
  /// In en, this message translates to:
  /// **'Shared auth token (optional)'**
  String get serverTokenLabel;

  /// No description provided for @serverTokenHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to keep current token'**
  String get serverTokenHint;

  /// No description provided for @serverTokenConfigured.
  ///
  /// In en, this message translates to:
  /// **'A shared auth token is configured.'**
  String get serverTokenConfigured;

  /// No description provided for @serverTokenClear.
  ///
  /// In en, this message translates to:
  /// **'Clear token'**
  String get serverTokenClear;

  /// No description provided for @serverAllowlistTitle.
  ///
  /// In en, this message translates to:
  /// **'Restrict by IP allowlist'**
  String get serverAllowlistTitle;

  /// No description provided for @serverAllowlistBody.
  ///
  /// In en, this message translates to:
  /// **'Only accept RPC connections from listed IP addresses or CIDR ranges.'**
  String get serverAllowlistBody;

  /// No description provided for @serverAllowlistEmpty.
  ///
  /// In en, this message translates to:
  /// **'No allowed IPs added yet.'**
  String get serverAllowlistEmpty;

  /// No description provided for @serverAllowlistAdd.
  ///
  /// In en, this message translates to:
  /// **'Add IP or subnet'**
  String get serverAllowlistAdd;

  /// No description provided for @serverAllowlistAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add allowed IP or CIDR'**
  String get serverAllowlistAddTitle;

  /// No description provided for @serverAllowlistInputLabel.
  ///
  /// In en, this message translates to:
  /// **'IP address or CIDR'**
  String get serverAllowlistInputLabel;

  /// No description provided for @serverAllowlistInputHint.
  ///
  /// In en, this message translates to:
  /// **'192.168.1.0/24 or 10.0.0.5'**
  String get serverAllowlistInputHint;

  /// No description provided for @serverAllowlistInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid IPv4/IPv6 address or CIDR range.'**
  String get serverAllowlistInvalid;

  /// No description provided for @serverSaveAction.
  ///
  /// In en, this message translates to:
  /// **'Save server settings'**
  String get serverSaveAction;

  /// No description provided for @serverSaved.
  ///
  /// In en, this message translates to:
  /// **'Server settings saved.'**
  String get serverSaved;

  /// No description provided for @serverSavedRestartNote.
  ///
  /// In en, this message translates to:
  /// **'Server settings saved. Restart the server to apply changes.'**
  String get serverSavedRestartNote;

  /// No description provided for @backupConfirmPreferences.
  ///
  /// In en, this message translates to:
  /// **'Includes app preferences (theme, language, timeout). Passwords and tokens are never included.'**
  String get backupConfirmPreferences;

  /// No description provided for @backupReplaceModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace existing configuration'**
  String get backupReplaceModeTitle;

  /// No description provided for @backupReplaceModeBody.
  ///
  /// In en, this message translates to:
  /// **'Removes local configuration files that are not in this backup. Leave off to merge safely.'**
  String get backupReplaceModeBody;

  /// No description provided for @backupReplaceConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace existing configuration?'**
  String get backupReplaceConfirmTitle;

  /// No description provided for @backupReplaceConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will delete local configuration files that are not present in the backup. Passwords and tokens are not affected. Continue?'**
  String get backupReplaceConfirmBody;

  /// No description provided for @backupReplaceConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Replace and restore'**
  String get backupReplaceConfirmAction;

  /// No description provided for @backupRemovedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Removed 1 extra file.} other{Removed {count} extra files.}}'**
  String backupRemovedCount(int count);

  /// No description provided for @backupPreferencesRestored.
  ///
  /// In en, this message translates to:
  /// **'App preferences restored.'**
  String get backupPreferencesRestored;

  /// No description provided for @webdavDesktopPasswordNote.
  ///
  /// In en, this message translates to:
  /// **'On desktop, the WebDAV password is kept in memory for this session and is never included in backups.'**
  String get webdavDesktopPasswordNote;

  /// No description provided for @backupConfirmOtherPermission.
  ///
  /// In en, this message translates to:
  /// **'Other permission'**
  String get backupConfirmOtherPermission;

  /// No description provided for @readyToInstall.
  ///
  /// In en, this message translates to:
  /// **'Ready to install'**
  String get readyToInstall;

  /// No description provided for @abiMismatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Wrong package architecture'**
  String get abiMismatchTitle;

  /// No description provided for @abiMismatchAndroid.
  ///
  /// In en, this message translates to:
  /// **'This UpgradeAll package does not contain the getter library for this device\'s architecture. Device architecture: {abi} (supported: {abis}). Download the UpgradeAll APK for {abi}, or the universal APK.'**
  String abiMismatchAndroid(String abi, String abis);

  /// No description provided for @abiMismatchLinux.
  ///
  /// In en, this message translates to:
  /// **'This UpgradeAll package does not match this device\'s architecture, so getter cannot start. Device architecture: {arch}. Download the UpgradeAll-{arch}.AppImage.'**
  String abiMismatchLinux(String arch);

  /// No description provided for @discoverAppsAction.
  ///
  /// In en, this message translates to:
  /// **'Discover apps'**
  String get discoverAppsAction;

  /// No description provided for @sourcesManagementTooltip.
  ///
  /// In en, this message translates to:
  /// **'Manage sources'**
  String get sourcesManagementTooltip;

  /// No description provided for @libraryLastCheckedJustNow.
  ///
  /// In en, this message translates to:
  /// **'Last checked: just now'**
  String get libraryLastCheckedJustNow;

  /// No description provided for @libraryLastCheckedMinutes.
  ///
  /// In en, this message translates to:
  /// **'Last checked: {minutes}m ago'**
  String libraryLastCheckedMinutes(int minutes);

  /// No description provided for @libraryLastCheckedHours.
  ///
  /// In en, this message translates to:
  /// **'Last checked: {hours}h ago'**
  String libraryLastCheckedHours(int hours);

  /// No description provided for @libraryLastCheckedNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not checked yet'**
  String get libraryLastCheckedNotYet;

  /// No description provided for @libraryInProgressHeader.
  ///
  /// In en, this message translates to:
  /// **'In progress - {count}'**
  String libraryInProgressHeader(int count);

  /// No description provided for @libraryUpdatesAvailableBanner.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 update available} other{{count} updates available}}'**
  String libraryUpdatesAvailableBanner(int count);

  /// No description provided for @libraryUpToDateHeader.
  ///
  /// In en, this message translates to:
  /// **'Up to date - {count}'**
  String libraryUpToDateHeader(int count);

  /// No description provided for @libraryAllAppsHeader.
  ///
  /// In en, this message translates to:
  /// **'Apps - {count}'**
  String libraryAllAppsHeader(int count);

  /// No description provided for @libraryRecentTasksHeader.
  ///
  /// In en, this message translates to:
  /// **'Recent tasks - {count}'**
  String libraryRecentTasksHeader(int count);

  /// No description provided for @librarySortName.
  ///
  /// In en, this message translates to:
  /// **'Sort: Name'**
  String get librarySortName;

  /// No description provided for @librarySortStatus.
  ///
  /// In en, this message translates to:
  /// **'Sort: Status'**
  String get librarySortStatus;

  /// No description provided for @librarySortSource.
  ///
  /// In en, this message translates to:
  /// **'Sort: Source'**
  String get librarySortSource;

  /// No description provided for @discoverSearchOrPasteHint.
  ///
  /// In en, this message translates to:
  /// **'Search apps or paste a GitHub / GitLab / F-Droid URL'**
  String get discoverSearchOrPasteHint;

  /// No description provided for @discoverDirectAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add from pasted URL or ID'**
  String get discoverDirectAddTitle;

  /// No description provided for @discoverDirectAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add now'**
  String get discoverDirectAddAction;

  /// No description provided for @discoverScanInstalledApps.
  ///
  /// In en, this message translates to:
  /// **'Scan installed apps'**
  String get discoverScanInstalledApps;

  /// No description provided for @discoverStarredTitle.
  ///
  /// In en, this message translates to:
  /// **'Starred repositories'**
  String get discoverStarredTitle;

  /// No description provided for @discoverStarredEmpty.
  ///
  /// In en, this message translates to:
  /// **'No starred repositories found.'**
  String get discoverStarredEmpty;

  /// No description provided for @discoverStarredLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get discoverStarredLoadMore;

  /// No description provided for @discoverStarredAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get discoverStarredAdded;

  /// No description provided for @discoverStarredAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get discoverStarredAdd;

  /// No description provided for @discoverBindPatTitle.
  ///
  /// In en, this message translates to:
  /// **'Bind {provider} account (PAT)'**
  String discoverBindPatTitle(String provider);

  /// No description provided for @discoverBindPatBody.
  ///
  /// In en, this message translates to:
  /// **'Bind a read-only Personal Access Token to browse your starred repositories and raise API rate limits.'**
  String get discoverBindPatBody;

  /// No description provided for @discoverBindPatRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'The saved token was rejected by {provider}. Bind a new read-only Personal Access Token to continue.'**
  String discoverBindPatRejectedBody(String provider);

  /// No description provided for @discoverBindPatButton.
  ///
  /// In en, this message translates to:
  /// **'Bind PAT'**
  String get discoverBindPatButton;

  /// No description provided for @discoverChangePatButton.
  ///
  /// In en, this message translates to:
  /// **'Update PAT'**
  String get discoverChangePatButton;

  /// No description provided for @discoverCreatePatLink.
  ///
  /// In en, this message translates to:
  /// **'Create read-only token on {provider}'**
  String discoverCreatePatLink(String provider);

  /// No description provided for @discoverPatFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Personal Access Token'**
  String get discoverPatFieldLabel;

  /// No description provided for @discoverGitlabHostLabel.
  ///
  /// In en, this message translates to:
  /// **'GitLab host (optional)'**
  String get discoverGitlabHostLabel;

  /// No description provided for @discoverGitlabHostHint.
  ///
  /// In en, this message translates to:
  /// **'https://gitlab.com'**
  String get discoverGitlabHostHint;

  /// No description provided for @discoverPatSaved.
  ///
  /// In en, this message translates to:
  /// **'{provider} token saved'**
  String discoverPatSaved(String provider);

  /// No description provided for @tokenScopesCheckButton.
  ///
  /// In en, this message translates to:
  /// **'Check scopes'**
  String get tokenScopesCheckButton;

  /// No description provided for @tokenScopesDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'{provider} token permissions'**
  String tokenScopesDialogTitle(String provider);

  /// No description provided for @tokenScopesInfoTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show raw scope IDs'**
  String get tokenScopesInfoTooltip;

  /// No description provided for @tokenScopesRawIdsHeader.
  ///
  /// In en, this message translates to:
  /// **'Raw scope IDs'**
  String get tokenScopesRawIdsHeader;

  /// No description provided for @tokenScopesAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get tokenScopesAccountLabel;

  /// No description provided for @tokenScopesTokenNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Token name'**
  String get tokenScopesTokenNameLabel;

  /// No description provided for @tokenScopesTokenKindLabel.
  ///
  /// In en, this message translates to:
  /// **'Token type'**
  String get tokenScopesTokenKindLabel;

  /// No description provided for @tokenScopesKindFineGrained.
  ///
  /// In en, this message translates to:
  /// **'Fine-grained PAT'**
  String get tokenScopesKindFineGrained;

  /// No description provided for @tokenScopesKindClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic PAT'**
  String get tokenScopesKindClassic;

  /// No description provided for @tokenScopesKindGitlab.
  ///
  /// In en, this message translates to:
  /// **'GitLab PAT'**
  String get tokenScopesKindGitlab;

  /// No description provided for @tokenScopesRateLimitLabel.
  ///
  /// In en, this message translates to:
  /// **'API rate limit'**
  String get tokenScopesRateLimitLabel;

  /// No description provided for @tokenScopesRateLimitValue.
  ///
  /// In en, this message translates to:
  /// **'{remaining} / {limit} remaining'**
  String tokenScopesRateLimitValue(int remaining, int limit);

  /// No description provided for @tokenScopesExpiresLabel.
  ///
  /// In en, this message translates to:
  /// **'Expires'**
  String get tokenScopesExpiresLabel;

  /// No description provided for @tokenScopesStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get tokenScopesStatusLabel;

  /// No description provided for @tokenScopesStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get tokenScopesStatusActive;

  /// No description provided for @tokenScopesStatusRevoked.
  ///
  /// In en, this message translates to:
  /// **'Revoked'**
  String get tokenScopesStatusRevoked;

  /// No description provided for @tokenScopesStatusInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get tokenScopesStatusInactive;

  /// No description provided for @tokenScopesPermissionsHeader.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get tokenScopesPermissionsHeader;

  /// No description provided for @tokenScopesStarredAccessGranted.
  ///
  /// In en, this message translates to:
  /// **'Read starred repositories (verified)'**
  String get tokenScopesStarredAccessGranted;

  /// No description provided for @tokenScopesStarredAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'Starred repositories access not granted'**
  String get tokenScopesStarredAccessDenied;

  /// No description provided for @tokenScopesNoRawIds.
  ///
  /// In en, this message translates to:
  /// **'No explicit OAuth scope headers (fine-grained token)'**
  String get tokenScopesNoRawIds;

  /// No description provided for @scopeDescReadApi.
  ///
  /// In en, this message translates to:
  /// **'Read-only API access'**
  String get scopeDescReadApi;

  /// No description provided for @scopeDescApi.
  ///
  /// In en, this message translates to:
  /// **'Full API read/write access'**
  String get scopeDescApi;

  /// No description provided for @scopeDescReadUser.
  ///
  /// In en, this message translates to:
  /// **'Read user profile'**
  String get scopeDescReadUser;

  /// No description provided for @scopeDescReadRepository.
  ///
  /// In en, this message translates to:
  /// **'Read repository contents'**
  String get scopeDescReadRepository;

  /// No description provided for @scopeDescReadRegistry.
  ///
  /// In en, this message translates to:
  /// **'Read container registry'**
  String get scopeDescReadRegistry;

  /// No description provided for @scopeDescRepo.
  ///
  /// In en, this message translates to:
  /// **'Full control of public and private repositories'**
  String get scopeDescRepo;

  /// No description provided for @scopeDescPublicRepo.
  ///
  /// In en, this message translates to:
  /// **'Access public repositories'**
  String get scopeDescPublicRepo;

  /// No description provided for @scopeDescReadOrg.
  ///
  /// In en, this message translates to:
  /// **'Read organization info'**
  String get scopeDescReadOrg;

  /// No description provided for @scopeDescReadPackages.
  ///
  /// In en, this message translates to:
  /// **'Read packages'**
  String get scopeDescReadPackages;

  /// No description provided for @scopeDescStarringRead.
  ///
  /// In en, this message translates to:
  /// **'Read starred repositories'**
  String get scopeDescStarringRead;

  /// No description provided for @scopeDescPublicReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Read-only access to public repositories'**
  String get scopeDescPublicReadOnly;

  /// No description provided for @scopeDescOther.
  ///
  /// In en, this message translates to:
  /// **'Other permission'**
  String get scopeDescOther;

  /// No description provided for @sourceGroupAppStores.
  ///
  /// In en, this message translates to:
  /// **'App stores'**
  String get sourceGroupAppStores;

  /// No description provided for @sourceGroupCodeHosting.
  ///
  /// In en, this message translates to:
  /// **'Code hosting'**
  String get sourceGroupCodeHosting;

  /// No description provided for @copiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copiedToClipboard;

  /// No description provided for @checkUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get checkUpdates;

  /// No description provided for @taskInstallOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get taskInstallOpenSettings;

  /// No description provided for @libraryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No tracked apps yet'**
  String get libraryEmptyTitle;

  /// No description provided for @unsavedChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get unsavedChangesTitle;

  /// No description provided for @unsavedChangesBody.
  ///
  /// In en, this message translates to:
  /// **'Do you want to save your changes before leaving?'**
  String get unsavedChangesBody;

  /// No description provided for @unsavedChangesSaveAndLeave.
  ///
  /// In en, this message translates to:
  /// **'Save & leave'**
  String get unsavedChangesSaveAndLeave;

  /// No description provided for @unsavedChangesDiscardAndLeave.
  ///
  /// In en, this message translates to:
  /// **'Discard & leave'**
  String get unsavedChangesDiscardAndLeave;

  /// No description provided for @unsavedChangesKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get unsavedChangesKeepEditing;

  /// No description provided for @sectionUnusedDependencies.
  ///
  /// In en, this message translates to:
  /// **'Unused dependencies'**
  String get sectionUnusedDependencies;

  /// No description provided for @unusedDependenciesCount.
  ///
  /// In en, this message translates to:
  /// **'Unused dependencies ({count})'**
  String unusedDependenciesCount(int count);

  /// No description provided for @unusedDependencySubtitle.
  ///
  /// In en, this message translates to:
  /// **'No longer needed by any app'**
  String get unusedDependencySubtitle;

  /// No description provided for @uninstallAll.
  ///
  /// In en, this message translates to:
  /// **'Uninstall all'**
  String get uninstallAll;

  /// No description provided for @uninstallAction.
  ///
  /// In en, this message translates to:
  /// **'Uninstall'**
  String get uninstallAction;

  /// No description provided for @keepDependencyAction.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keepDependencyAction;

  /// No description provided for @uninstallAllConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Uninstall unused dependencies?'**
  String get uninstallAllConfirmTitle;

  /// No description provided for @uninstallAllConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will uninstall {count} unused dependencies that are no longer required by any installed app.'**
  String uninstallAllConfirmBody(int count);

  /// No description provided for @uninstallDependencyDone.
  ///
  /// In en, this message translates to:
  /// **'Uninstalled {name}'**
  String uninstallDependencyDone(String name);

  /// No description provided for @uninstallAllDone.
  ///
  /// In en, this message translates to:
  /// **'Uninstalled {count} unused dependencies'**
  String uninstallAllDone(int count);

  /// No description provided for @keepDependencyDone.
  ///
  /// In en, this message translates to:
  /// **'Kept {name} as manually installed'**
  String keepDependencyDone(String name);

  /// No description provided for @detailDependencies.
  ///
  /// In en, this message translates to:
  /// **'Dependencies'**
  String get detailDependencies;

  /// No description provided for @detailRequiredBy.
  ///
  /// In en, this message translates to:
  /// **'Required by'**
  String get detailRequiredBy;

  /// No description provided for @autoInstalledDependencyBadge.
  ///
  /// In en, this message translates to:
  /// **'Auto-installed as dependency'**
  String get autoInstalledDependencyBadge;

  /// No description provided for @keepAsManualAction.
  ///
  /// In en, this message translates to:
  /// **'Keep as manually installed'**
  String get keepAsManualAction;

  /// No description provided for @dependencyMissing.
  ///
  /// In en, this message translates to:
  /// **'Not installed'**
  String get dependencyMissing;

  /// No description provided for @dependencyConflictTitle.
  ///
  /// In en, this message translates to:
  /// **'Version dependency conflict'**
  String get dependencyConflictTitle;

  /// No description provided for @telegramSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Telegram Channel source'**
  String get telegramSourceTitle;

  /// No description provided for @telegramSourceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Subscribe to public or joined private Telegram channels as software sources.'**
  String get telegramSourceSubtitle;

  /// No description provided for @telegramModeMtprotoRecommended.
  ///
  /// In en, this message translates to:
  /// **'MTProto mode (Recommended)'**
  String get telegramModeMtprotoRecommended;

  /// No description provided for @telegramModeAnonymousPublic.
  ///
  /// In en, this message translates to:
  /// **'Anonymous public mode'**
  String get telegramModeAnonymousPublic;

  /// No description provided for @telegramAnonymousModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Scrapes public https://t.me/s/<channel> without login. Supports update tracking, opening posts in Telegram, and extracting direct external download links. Direct Telegram attachment downloads and private channels require MTProto mode (Recommended).'**
  String get telegramAnonymousModeDescription;

  /// No description provided for @telegramApiGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'How to get your own api_id & api_hash'**
  String get telegramApiGuideTitle;

  /// No description provided for @telegramApiGuideSteps.
  ///
  /// In en, this message translates to:
  /// **'UpgradeAll never bundles shared API credentials.\n1. Open https://my.telegram.org/apps and sign in with your Telegram phone number.\n2. Click \"API development tools\" and create an app (any title/short name, platform: Other/Desktop).\n3. Copy App api_id and App api_hash and paste them below (stored locally in encrypted credentials, never shared).'**
  String get telegramApiGuideSteps;

  /// No description provided for @telegramApiGuideOpenPortal.
  ///
  /// In en, this message translates to:
  /// **'Open my.telegram.org/apps'**
  String get telegramApiGuideOpenPortal;

  /// No description provided for @telegramApiIdLabel.
  ///
  /// In en, this message translates to:
  /// **'App api_id'**
  String get telegramApiIdLabel;

  /// No description provided for @telegramApiHashLabel.
  ///
  /// In en, this message translates to:
  /// **'App api_hash'**
  String get telegramApiHashLabel;

  /// No description provided for @telegramPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Telegram phone number (international format)'**
  String get telegramPhoneLabel;

  /// No description provided for @telegramSendCodeButton.
  ///
  /// In en, this message translates to:
  /// **'Send login code'**
  String get telegramSendCodeButton;

  /// No description provided for @telegramLoginCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Telegram login code'**
  String get telegramLoginCodeLabel;

  /// No description provided for @telegramVerifyCodeButton.
  ///
  /// In en, this message translates to:
  /// **'Verify login code'**
  String get telegramVerifyCodeButton;

  /// No description provided for @telegramTwoFactorPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'2FA cloud password'**
  String get telegramTwoFactorPasswordLabel;

  /// No description provided for @telegramVerifyPasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Verify 2FA password'**
  String get telegramVerifyPasswordButton;

  /// No description provided for @telegramSignOutButton.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get telegramSignOutButton;

  /// No description provided for @telegramMtprotoAuthorizedStatus.
  ///
  /// In en, this message translates to:
  /// **'MTProto signed in (direct resumable downloads enabled)'**
  String get telegramMtprotoAuthorizedStatus;

  /// No description provided for @telegramLoginCodeSent.
  ///
  /// In en, this message translates to:
  /// **'Login code sent to your Telegram app. Enter it below.'**
  String get telegramLoginCodeSent;

  /// No description provided for @telegramTwoFactorRequired.
  ///
  /// In en, this message translates to:
  /// **'Two-step verification enabled. Enter your 2FA cloud password.'**
  String get telegramTwoFactorRequired;

  /// No description provided for @telegramMtprotoSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Telegram MTProto sign-in succeeded.'**
  String get telegramMtprotoSignedIn;

  /// No description provided for @telegramMtprotoSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Signed out of Telegram MTProto.'**
  String get telegramMtprotoSignedOut;

  /// No description provided for @telegramValidationApiIdRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid positive integer App api_id from https://my.telegram.org/apps.'**
  String get telegramValidationApiIdRequired;

  /// No description provided for @telegramValidationApiHashRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your App api_hash from https://my.telegram.org/apps.'**
  String get telegramValidationApiHashRequired;

  /// No description provided for @telegramValidationPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your Telegram phone number in international format (e.g. +8613800138000).'**
  String get telegramValidationPhoneRequired;

  /// No description provided for @telegramValidationCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the login code sent to your Telegram app.'**
  String get telegramValidationCodeRequired;

  /// No description provided for @telegramValidationPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your Telegram 2FA cloud password.'**
  String get telegramValidationPasswordRequired;

  /// No description provided for @telegramChannelInputLabel.
  ///
  /// In en, this message translates to:
  /// **'Telegram Channel (@channel, t.me/<channel>, t.me/c/<id>)'**
  String get telegramChannelInputLabel;

  /// No description provided for @telegramFileRegexLabel.
  ///
  /// In en, this message translates to:
  /// **'Filename regex (optional)'**
  String get telegramFileRegexLabel;

  /// No description provided for @telegramVersionRegexLabel.
  ///
  /// In en, this message translates to:
  /// **'Version regex (optional)'**
  String get telegramVersionRegexLabel;

  /// No description provided for @telegramDetectedPublicChannel.
  ///
  /// In en, this message translates to:
  /// **'Detected public channel: {channel}'**
  String telegramDetectedPublicChannel(String channel);

  /// No description provided for @telegramDetectedPrivateChannel.
  ///
  /// In en, this message translates to:
  /// **'Detected private channel ({channel}) — requires MTProto mode (Recommended)'**
  String telegramDetectedPrivateChannel(String channel);

  /// No description provided for @telegramUnsavedChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsaved Telegram setup changes'**
  String get telegramUnsavedChangesTitle;

  /// No description provided for @telegramUnsavedChangesBody.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved input in the Telegram setup form. Leave without saving?'**
  String get telegramUnsavedChangesBody;

  /// No description provided for @telegramUnsavedKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get telegramUnsavedKeepEditing;

  /// No description provided for @telegramUnsavedDiscardAndExit.
  ///
  /// In en, this message translates to:
  /// **'Discard and exit'**
  String get telegramUnsavedDiscardAndExit;

  /// No description provided for @sourcesPlatformGroup.
  ///
  /// In en, this message translates to:
  /// **'{platform} sources ({count})'**
  String sourcesPlatformGroup(String platform, int count);

  /// No description provided for @sourcesAllPlatforms.
  ///
  /// In en, this message translates to:
  /// **'Software sources'**
  String get sourcesAllPlatforms;

  /// No description provided for @sourcesOtherPlatformRepositories.
  ///
  /// In en, this message translates to:
  /// **'Repositories for other platforms'**
  String get sourcesOtherPlatformRepositories;

  /// No description provided for @discoverPlatformFilter.
  ///
  /// In en, this message translates to:
  /// **'Filter by platform'**
  String get discoverPlatformFilter;

  /// No description provided for @discoverAllPlatforms.
  ///
  /// In en, this message translates to:
  /// **'All platforms'**
  String get discoverAllPlatforms;

  /// No description provided for @syspkgTitle.
  ///
  /// In en, this message translates to:
  /// **'System package managers'**
  String get syspkgTitle;

  /// No description provided for @syspkgDescription.
  ///
  /// In en, this message translates to:
  /// **'Read installed software directly from local package databases and check for updates without administrator privileges.'**
  String get syspkgDescription;

  /// No description provided for @syspkgAllPlatforms.
  ///
  /// In en, this message translates to:
  /// **'All platforms'**
  String get syspkgAllPlatforms;

  /// No description provided for @syspkgDetected.
  ///
  /// In en, this message translates to:
  /// **'Detected'**
  String get syspkgDetected;

  /// No description provided for @syspkgNotDetected.
  ///
  /// In en, this message translates to:
  /// **'Not detected'**
  String get syspkgNotDetected;

  /// No description provided for @syspkgCheckUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get syspkgCheckUpdates;

  /// No description provided for @syspkgSearch.
  ///
  /// In en, this message translates to:
  /// **'Search installed packages'**
  String get syspkgSearch;

  /// No description provided for @syspkgUpdatesOnly.
  ///
  /// In en, this message translates to:
  /// **'Updates only'**
  String get syspkgUpdatesOnly;

  /// No description provided for @syspkgNoManagers.
  ///
  /// In en, this message translates to:
  /// **'No package managers detected on this device.'**
  String get syspkgNoManagers;

  /// No description provided for @syspkgEmpty.
  ///
  /// In en, this message translates to:
  /// **'No matching packages.'**
  String get syspkgEmpty;

  /// No description provided for @syspkgInstall.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get syspkgInstall;

  /// No description provided for @syspkgUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get syspkgUpgrade;

  /// No description provided for @syspkgPackageName.
  ///
  /// In en, this message translates to:
  /// **'Package name'**
  String get syspkgPackageName;

  /// No description provided for @syspkgScopeUser.
  ///
  /// In en, this message translates to:
  /// **'Current user'**
  String get syspkgScopeUser;

  /// No description provided for @syspkgScopeSystem.
  ///
  /// In en, this message translates to:
  /// **'System-wide'**
  String get syspkgScopeSystem;

  /// No description provided for @syspkgPermissionNotice.
  ///
  /// In en, this message translates to:
  /// **'The operation starts without administrator privileges. If permission is denied, the system will ask for authorization.'**
  String get syspkgPermissionNotice;

  /// No description provided for @syspkgInstallPackage.
  ///
  /// In en, this message translates to:
  /// **'Install {package}'**
  String syspkgInstallPackage(String package);

  /// No description provided for @syspkgUpgradePackage.
  ///
  /// In en, this message translates to:
  /// **'Upgrade {package}'**
  String syspkgUpgradePackage(String package);

  /// No description provided for @syspkgSuccess.
  ///
  /// In en, this message translates to:
  /// **'Completed the operation for {package}.'**
  String syspkgSuccess(String package);

  /// No description provided for @syspkgSuccessElevated.
  ///
  /// In en, this message translates to:
  /// **'Completed the operation for {package} with authorization through {method}.'**
  String syspkgSuccessElevated(String package, String method);

  /// No description provided for @syspkgFailed.
  ///
  /// In en, this message translates to:
  /// **'The operation for {package} failed.'**
  String syspkgFailed(String package);

  /// No description provided for @syspkgVersionUpdate.
  ///
  /// In en, this message translates to:
  /// **'{current} → {latest}'**
  String syspkgVersionUpdate(String current, String latest);

  /// No description provided for @syspkgInstalledVersion.
  ///
  /// In en, this message translates to:
  /// **'Installed: {current}'**
  String syspkgInstalledVersion(String current);

  /// No description provided for @syspkgFreeBsdPorts.
  ///
  /// In en, this message translates to:
  /// **'FreeBSD Ports'**
  String get syspkgFreeBsdPorts;

  /// No description provided for @platformFreeBsd.
  ///
  /// In en, this message translates to:
  /// **'FreeBSD'**
  String get platformFreeBsd;

  /// No description provided for @remoteHostsTitle.
  ///
  /// In en, this message translates to:
  /// **'Remote hosts'**
  String get remoteHostsTitle;

  /// No description provided for @remoteHostsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Run update checks, dependency, download and install commands on other machines over SSH'**
  String get remoteHostsSubtitle;

  /// No description provided for @remoteHostAdd.
  ///
  /// In en, this message translates to:
  /// **'Add remote host'**
  String get remoteHostAdd;

  /// No description provided for @remoteHostEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit remote host'**
  String get remoteHostEdit;

  /// No description provided for @remoteHostDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete remote host'**
  String get remoteHostDelete;

  /// No description provided for @remoteHostsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No remote hosts yet'**
  String get remoteHostsEmpty;

  /// No description provided for @remoteHostLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get remoteHostLabel;

  /// No description provided for @remoteHostAddress.
  ///
  /// In en, this message translates to:
  /// **'Host'**
  String get remoteHostAddress;

  /// No description provided for @remoteHostPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get remoteHostPort;

  /// No description provided for @remoteHostUser.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get remoteHostUser;

  /// No description provided for @remoteHostCredential.
  ///
  /// In en, this message translates to:
  /// **'SSH key'**
  String get remoteHostCredential;

  /// No description provided for @remoteHostCredentialDefault.
  ///
  /// In en, this message translates to:
  /// **'Default SSH keys and agent'**
  String get remoteHostCredentialDefault;

  /// No description provided for @remoteShellCommand.
  ///
  /// In en, this message translates to:
  /// **'Custom remote shell command'**
  String get remoteShellCommand;

  /// No description provided for @remoteShellCommandHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. Any command that runs something on the remote host, for example: tailscale ssh user@host'**
  String get remoteShellCommandHint;

  /// No description provided for @remoteHostCacheDir.
  ///
  /// In en, this message translates to:
  /// **'Remote cache directory'**
  String get remoteHostCacheDir;

  /// No description provided for @remoteHostCacheDirHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. Leave empty to use the remote system\'s cache directory'**
  String get remoteHostCacheDirHint;

  /// No description provided for @remoteHostDataDir.
  ///
  /// In en, this message translates to:
  /// **'Remote getter data directory'**
  String get remoteHostDataDir;

  /// No description provided for @remoteOperation.
  ///
  /// In en, this message translates to:
  /// **'Operation'**
  String get remoteOperation;

  /// No description provided for @remoteOpCheck.
  ///
  /// In en, this message translates to:
  /// **'Check updates'**
  String get remoteOpCheck;

  /// No description provided for @remoteOpDeps.
  ///
  /// In en, this message translates to:
  /// **'Show dependencies'**
  String get remoteOpDeps;

  /// No description provided for @remoteOpDepclean.
  ///
  /// In en, this message translates to:
  /// **'Clean unused dependencies'**
  String get remoteOpDepclean;

  /// No description provided for @remoteOpDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get remoteOpDownload;

  /// No description provided for @remoteOpInstall.
  ///
  /// In en, this message translates to:
  /// **'Install or upgrade'**
  String get remoteOpInstall;

  /// No description provided for @remotePackageId.
  ///
  /// In en, this message translates to:
  /// **'Package ID'**
  String get remotePackageId;

  /// No description provided for @remoteCustomArgs.
  ///
  /// In en, this message translates to:
  /// **'Custom getter arguments'**
  String get remoteCustomArgs;

  /// No description provided for @remoteCustomArgsHint.
  ///
  /// In en, this message translates to:
  /// **'Optional. Overrides the operation, for example: app check category/package'**
  String get remoteCustomArgsHint;

  /// No description provided for @remoteEphemeral.
  ///
  /// In en, this message translates to:
  /// **'Remove the temporary getter from the remote host afterwards'**
  String get remoteEphemeral;

  /// No description provided for @remoteRun.
  ///
  /// In en, this message translates to:
  /// **'Run on remote host'**
  String get remoteRun;

  /// No description provided for @remoteResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get remoteResult;

  /// No description provided for @remoteSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get remoteSave;

  /// No description provided for @remoteCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get remoteCancel;

  /// Shown when a downloaded file fails checksum, size, or format integrity verification.
  ///
  /// In en, this message translates to:
  /// **'Downloaded file failed integrity verification and was discarded. Please retry the download.'**
  String get diagDownloadIntegrityFailed;

  /// No description provided for @appimageTitle.
  ///
  /// In en, this message translates to:
  /// **'AppImage'**
  String get appimageTitle;

  /// No description provided for @appimageDescription.
  ///
  /// In en, this message translates to:
  /// **'Track AppImage files on this computer, see their version, and update them by replacing the file. Updating never needs administrator rights.'**
  String get appimageDescription;

  /// No description provided for @appimageAdd.
  ///
  /// In en, this message translates to:
  /// **'Add AppImage…'**
  String get appimageAdd;

  /// No description provided for @appimageFileTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'AppImage files'**
  String get appimageFileTypeLabel;

  /// No description provided for @appimageScan.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get appimageScan;

  /// No description provided for @appimageFound.
  ///
  /// In en, this message translates to:
  /// **'Found on this computer'**
  String get appimageFound;

  /// No description provided for @appimageScannedFolders.
  ///
  /// In en, this message translates to:
  /// **'Scanned folders: {dirs}'**
  String appimageScannedFolders(String dirs);

  /// No description provided for @appimageNoFound.
  ///
  /// In en, this message translates to:
  /// **'No new AppImage files were found in these folders. Use “Add AppImage…” to pick one anywhere.'**
  String get appimageNoFound;

  /// No description provided for @appimageAddFound.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get appimageAddFound;

  /// No description provided for @appimageTracked.
  ///
  /// In en, this message translates to:
  /// **'Tracked AppImages'**
  String get appimageTracked;

  /// No description provided for @appimageEmpty.
  ///
  /// In en, this message translates to:
  /// **'No AppImages are tracked yet.'**
  String get appimageEmpty;

  /// No description provided for @appimageVersion.
  ///
  /// In en, this message translates to:
  /// **'Version: {version}'**
  String appimageVersion(String version);

  /// No description provided for @appimageUnknownVersion.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get appimageUnknownVersion;

  /// No description provided for @appimageAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {name}.'**
  String appimageAdded(String name);

  /// No description provided for @appimageBindSource.
  ///
  /// In en, this message translates to:
  /// **'Choose source'**
  String get appimageBindSource;

  /// No description provided for @appimageBoundTo.
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String appimageBoundTo(String source);

  /// No description provided for @appimageUnbound.
  ///
  /// In en, this message translates to:
  /// **'No source chosen yet'**
  String get appimageUnbound;

  /// No description provided for @appimageSuggested.
  ///
  /// In en, this message translates to:
  /// **'Filled in from the update information stored in this AppImage.'**
  String get appimageSuggested;

  /// No description provided for @appimageSourceKind.
  ///
  /// In en, this message translates to:
  /// **'Source type'**
  String get appimageSourceKind;

  /// No description provided for @appimageKindGitea.
  ///
  /// In en, this message translates to:
  /// **'Codeberg / Gitea / Forgejo'**
  String get appimageKindGitea;

  /// No description provided for @appimageKindPackage.
  ///
  /// In en, this message translates to:
  /// **'Package in an added source'**
  String get appimageKindPackage;

  /// No description provided for @appimageKindUrl.
  ///
  /// In en, this message translates to:
  /// **'Direct download link'**
  String get appimageKindUrl;

  /// No description provided for @appimageOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get appimageOwner;

  /// No description provided for @appimageRepo.
  ///
  /// In en, this message translates to:
  /// **'Repository'**
  String get appimageRepo;

  /// No description provided for @appimageApiBaseUrl.
  ///
  /// In en, this message translates to:
  /// **'API base URL (optional)'**
  String get appimageApiBaseUrl;

  /// No description provided for @appimagePackageId.
  ///
  /// In en, this message translates to:
  /// **'Package ID'**
  String get appimagePackageId;

  /// No description provided for @appimageRepositoryId.
  ///
  /// In en, this message translates to:
  /// **'Source ID (optional)'**
  String get appimageRepositoryId;

  /// No description provided for @appimageUrl.
  ///
  /// In en, this message translates to:
  /// **'Download link of the .AppImage'**
  String get appimageUrl;

  /// No description provided for @appimageInclude.
  ///
  /// In en, this message translates to:
  /// **'File name filter (regular expression, optional)'**
  String get appimageInclude;

  /// No description provided for @appimageSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get appimageSave;

  /// No description provided for @appimageCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get appimageCancel;

  /// No description provided for @appimageUnbind.
  ///
  /// In en, this message translates to:
  /// **'Remove source'**
  String get appimageUnbind;

  /// No description provided for @appimageCheck.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get appimageCheck;

  /// No description provided for @appimageCheckAll.
  ///
  /// In en, this message translates to:
  /// **'Check all for updates'**
  String get appimageCheckAll;

  /// No description provided for @appimageUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get appimageUpdate;

  /// No description provided for @appimageRemove.
  ///
  /// In en, this message translates to:
  /// **'Stop tracking'**
  String get appimageRemove;

  /// No description provided for @appimageUpdateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update available: {version}'**
  String appimageUpdateAvailable(String version);

  /// No description provided for @appimageUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date'**
  String get appimageUpToDate;

  /// No description provided for @appimageUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated to {version}.'**
  String appimageUpdated(String version);

  /// No description provided for @appimageNoMatchingAsset.
  ///
  /// In en, this message translates to:
  /// **'The source has no .AppImage for this architecture.'**
  String get appimageNoMatchingAsset;

  /// No description provided for @appimageNotWritable.
  ///
  /// In en, this message translates to:
  /// **'The folder containing this file is not writable, so it was not replaced.'**
  String get appimageNotWritable;

  /// No description provided for @appImageInstallTitle.
  ///
  /// In en, this message translates to:
  /// **'Install UpgradeAll?'**
  String get appImageInstallTitle;

  /// No description provided for @appImageInstallBody.
  ///
  /// In en, this message translates to:
  /// **'You\'re running UpgradeAll straight from the file you downloaded. Install it for your user account? It will be copied to your personal applications folder and added to the app menu, and it can then update itself. The original file stays where it is.'**
  String get appImageInstallBody;

  /// No description provided for @appImageInstallAction.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get appImageInstallAction;

  /// No description provided for @appImageInstallNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get appImageInstallNotNow;

  /// No description provided for @appImageInstallDontAskAgain.
  ///
  /// In en, this message translates to:
  /// **'Don\'t ask again'**
  String get appImageInstallDontAskAgain;

  /// No description provided for @appImageInstalledTitle.
  ///
  /// In en, this message translates to:
  /// **'UpgradeAll is installed'**
  String get appImageInstalledTitle;

  /// No description provided for @appImageInstalledBody.
  ///
  /// In en, this message translates to:
  /// **'UpgradeAll was copied to your personal applications folder and added to the app menu. Open the installed copy now?'**
  String get appImageInstalledBody;

  /// No description provided for @appImageInstalledLaunch.
  ///
  /// In en, this message translates to:
  /// **'Open installed copy'**
  String get appImageInstalledLaunch;

  /// No description provided for @appImageInstalledLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get appImageInstalledLater;

  /// No description provided for @appImageInstallFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t install UpgradeAll: {error}'**
  String appImageInstallFailed(String error);

  /// No description provided for @appImageUninstall.
  ///
  /// In en, this message translates to:
  /// **'Remove installed copy'**
  String get appImageUninstall;

  /// No description provided for @appImageUninstallSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Removes the installed AppImage, its app menu entry and its icon'**
  String get appImageUninstallSubtitle;

  /// No description provided for @appImageUninstallBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the installed AppImage, its app menu entry and its icon. The file you originally downloaded is not deleted.'**
  String get appImageUninstallBody;

  /// No description provided for @appImageUninstallAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get appImageUninstallAction;

  /// No description provided for @appImageUninstalled.
  ///
  /// In en, this message translates to:
  /// **'The installed copy of UpgradeAll was removed'**
  String get appImageUninstalled;

  /// No description provided for @appImageUpdatedRestart.
  ///
  /// In en, this message translates to:
  /// **'UpgradeAll was updated. Restart it to use the new version.'**
  String get appImageUpdatedRestart;

  /// No description provided for @appImageUpdateNotWritable.
  ///
  /// In en, this message translates to:
  /// **'A new version of UpgradeAll is available, but the folder containing it isn\'t writable, so it wasn\'t replaced.'**
  String get appImageUpdateNotWritable;

  /// No description provided for @appImageUpdateVerificationFailed.
  ///
  /// In en, this message translates to:
  /// **'The downloaded UpgradeAll update failed verification and was not installed.'**
  String get appImageUpdateVerificationFailed;

  /// No description provided for @syspkgRefreshMetadata.
  ///
  /// In en, this message translates to:
  /// **'Sync metadata'**
  String get syspkgRefreshMetadata;

  /// No description provided for @syspkgRefreshConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync {manager}'**
  String syspkgRefreshConfirmTitle(String manager);

  /// No description provided for @syspkgRefreshSuccess.
  ///
  /// In en, this message translates to:
  /// **'Synced metadata for {manager}.'**
  String syspkgRefreshSuccess(String manager);

  /// No description provided for @syspkgRefreshSuccessElevated.
  ///
  /// In en, this message translates to:
  /// **'Synced metadata for {manager} with authorization through {method}.'**
  String syspkgRefreshSuccessElevated(String manager, String method);

  /// No description provided for @syspkgRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to sync metadata for {manager}.'**
  String syspkgRefreshFailed(String manager);

  /// No description provided for @syspkgScopeInstalled.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get syspkgScopeInstalled;

  /// No description provided for @syspkgScopeAll.
  ///
  /// In en, this message translates to:
  /// **'All available'**
  String get syspkgScopeAll;

  /// No description provided for @syspkgSearchAll.
  ///
  /// In en, this message translates to:
  /// **'Search all available packages'**
  String get syspkgSearchAll;

  /// No description provided for @syspkgSearchAllPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter a keyword to search all available packages.'**
  String get syspkgSearchAllPrompt;

  /// No description provided for @syspkgInstalledBadge.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get syspkgInstalledBadge;

  /// No description provided for @settingsGetterDaemon.
  ///
  /// In en, this message translates to:
  /// **'getter background service'**
  String get settingsGetterDaemon;

  /// No description provided for @getterDaemonAutoStart.
  ///
  /// In en, this message translates to:
  /// **'Automatically start getter'**
  String get getterDaemonAutoStart;

  /// No description provided for @getterDaemonAutoStartBody.
  ///
  /// In en, this message translates to:
  /// **'Start the getter background service automatically when it is not running. This is getter\'s own daemon.auto_start setting.'**
  String get getterDaemonAutoStartBody;

  /// No description provided for @webuiPort.
  ///
  /// In en, this message translates to:
  /// **'Web UI port'**
  String get webuiPort;

  /// No description provided for @webuiPortBody.
  ///
  /// In en, this message translates to:
  /// **'Port used by the UpgradeAll Web UI launcher. Default: 6262.'**
  String get webuiPortBody;

  /// No description provided for @webuiPortInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a port from 1 to 65535.'**
  String get webuiPortInvalid;

  /// No description provided for @webuiPortUseDefault.
  ///
  /// In en, this message translates to:
  /// **'Use default'**
  String get webuiPortUseDefault;

  /// No description provided for @getterDaemonNotRunning.
  ///
  /// In en, this message translates to:
  /// **'getter background service is not running'**
  String get getterDaemonNotRunning;

  /// No description provided for @getterDaemonNotRunningBody.
  ///
  /// In en, this message translates to:
  /// **'Automatic start is turned off, and no getter daemon is running.'**
  String get getterDaemonNotRunningBody;

  /// No description provided for @getterDaemonStartOnce.
  ///
  /// In en, this message translates to:
  /// **'Start once'**
  String get getterDaemonStartOnce;

  /// No description provided for @getterDaemonStartHint.
  ///
  /// In en, this message translates to:
  /// **'You can also run getter daemon yourself, or let a service manager such as systemd or launchd keep it running.'**
  String get getterDaemonStartHint;

  /// No description provided for @getterDaemonStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the getter background service: {error}'**
  String getterDaemonStartFailed(String error);

  /// No description provided for @uninstallSelf.
  ///
  /// In en, this message translates to:
  /// **'Uninstall UpgradeAll'**
  String get uninstallSelf;

  /// No description provided for @uninstallSelfSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Removes UpgradeAll from this device'**
  String get uninstallSelfSubtitle;

  /// No description provided for @uninstallSelfTitle.
  ///
  /// In en, this message translates to:
  /// **'Uninstall UpgradeAll?'**
  String get uninstallSelfTitle;

  /// No description provided for @uninstallSelfBody.
  ///
  /// In en, this message translates to:
  /// **'UpgradeAll will be removed, along with its Start menu and desktop shortcuts. Your data is kept unless you choose to delete it.'**
  String get uninstallSelfBody;

  /// No description provided for @uninstallSelfDeleteData.
  ///
  /// In en, this message translates to:
  /// **'Also delete my data'**
  String get uninstallSelfDeleteData;

  /// No description provided for @uninstallSelfKeepDataHint.
  ///
  /// In en, this message translates to:
  /// **'Settings, tracked apps and downloaded files'**
  String get uninstallSelfKeepDataHint;

  /// No description provided for @uninstallSelfAction.
  ///
  /// In en, this message translates to:
  /// **'Uninstall'**
  String get uninstallSelfAction;

  /// No description provided for @uninstallSelfFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t uninstall UpgradeAll: {error}'**
  String uninstallSelfFailed(String error);

  /// No description provided for @windowsInstallTitle.
  ///
  /// In en, this message translates to:
  /// **'Install UpgradeAll?'**
  String get windowsInstallTitle;

  /// No description provided for @windowsInstallBody.
  ///
  /// In en, this message translates to:
  /// **'You\'re running UpgradeAll from outside its installed location. Install it for your user account? It will be installed in your personal programs folder and added to the Start menu, and it can then update itself. No administrator rights are needed.'**
  String get windowsInstallBody;

  /// No description provided for @windowsInstallAction.
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get windowsInstallAction;

  /// No description provided for @windowsInstallNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get windowsInstallNotNow;

  /// No description provided for @windowsInstallDontAskAgain.
  ///
  /// In en, this message translates to:
  /// **'Don\'t ask again'**
  String get windowsInstallDontAskAgain;

  /// No description provided for @windowsInstalling.
  ///
  /// In en, this message translates to:
  /// **'Downloading the UpgradeAll installer…'**
  String get windowsInstalling;

  /// No description provided for @windowsInstallFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t install UpgradeAll: {error}'**
  String windowsInstallFailed(String error);

  /// No description provided for @windowsUpdatingRestart.
  ///
  /// In en, this message translates to:
  /// **'UpgradeAll will now close and install the update. It opens again when the update is finished.'**
  String get windowsUpdatingRestart;

  /// No description provided for @windowsUpdateVerificationFailed.
  ///
  /// In en, this message translates to:
  /// **'The downloaded UpgradeAll update failed verification and was not installed.'**
  String get windowsUpdateVerificationFailed;

  /// No description provided for @discoverStoreEmpty.
  ///
  /// In en, this message translates to:
  /// **'No apps in this store yet.'**
  String get discoverStoreEmpty;

  /// No description provided for @discoverPatSet.
  ///
  /// In en, this message translates to:
  /// **'{provider} PAT is set'**
  String discoverPatSet(String provider);

  /// No description provided for @discoverRemovePatButton.
  ///
  /// In en, this message translates to:
  /// **'Remove PAT'**
  String get discoverRemovePatButton;

  /// Discover category label for locally installed Windows applications
  ///
  /// In en, this message translates to:
  /// **'Windows Apps'**
  String get discoverCategoryWindowsApps;

  /// Discover category label for locally installed macOS applications
  ///
  /// In en, this message translates to:
  /// **'macOS Apps'**
  String get discoverCategoryMacosApps;

  /// Notice shown when a package install or upgrade completed via on-demand privilege escalation
  ///
  /// In en, this message translates to:
  /// **'Completed with system administrator authorization ({method}).'**
  String platformPackageEscalatedNotice(String method);

  /// No description provided for @selfInstallManagedExternally.
  ///
  /// In en, this message translates to:
  /// **'Managed by an external package manager; self-install is disabled'**
  String get selfInstallManagedExternally;

  /// No description provided for @uninstallSelfLinuxBody.
  ///
  /// In en, this message translates to:
  /// **'UpgradeAll and its menu entry and icon will be removed. Your data is kept unless you choose to delete it.'**
  String get uninstallSelfLinuxBody;

  /// No description provided for @uninstallSelfMacBody.
  ///
  /// In en, this message translates to:
  /// **'UpgradeAll will be moved to the Trash. Your data is kept unless you choose to delete it.'**
  String get uninstallSelfMacBody;

  /// No description provided for @uninstallSelfAndroidBody.
  ///
  /// In en, this message translates to:
  /// **'Android will ask you to confirm before UpgradeAll is uninstalled.'**
  String get uninstallSelfAndroidBody;

  /// No description provided for @uninstallSelfAndroidDataNote.
  ///
  /// In en, this message translates to:
  /// **'On the next screen, Android lets you choose whether to keep UpgradeAll\'s data.'**
  String get uninstallSelfAndroidDataNote;

  /// No description provided for @clearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get clearCache;

  /// No description provided for @clearCacheSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cache size: {size}'**
  String clearCacheSubtitle(String size);

  /// No description provided for @clearCacheSubtitleUnknown.
  ///
  /// In en, this message translates to:
  /// **'Frees space used by temporary files'**
  String get clearCacheSubtitleUnknown;

  /// No description provided for @clearCacheDone.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared. Cache size: {size}'**
  String clearCacheDone(String size);

  /// No description provided for @clearCacheFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t clear the cache: {error}'**
  String clearCacheFailed(String error);

  /// No description provided for @settingsTelemetry.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics & crash reports'**
  String get settingsTelemetry;

  /// No description provided for @settingsTelemetryBody.
  ///
  /// In en, this message translates to:
  /// **'Send usage data, performance data, and crash reports to help improve UpgradeAll'**
  String get settingsTelemetryBody;

  /// No description provided for @settingsTelemetrySaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the diagnostics and crash reports setting'**
  String get settingsTelemetrySaveFailed;

  /// No description provided for @addFromPerforce.
  ///
  /// In en, this message translates to:
  /// **'Add from Perforce'**
  String get addFromPerforce;

  /// No description provided for @addFromPerforceBody.
  ///
  /// In en, this message translates to:
  /// **'Track depot files, changelists, or labels via p4 CLI or Swarm'**
  String get addFromPerforceBody;

  /// No description provided for @perforceP4PortLabel.
  ///
  /// In en, this message translates to:
  /// **'Server address (P4PORT)'**
  String get perforceP4PortLabel;

  /// No description provided for @perforceP4PortHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. ssl:perforce.company.com:1666'**
  String get perforceP4PortHint;

  /// No description provided for @perforceUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Perforce username (optional)'**
  String get perforceUsernameLabel;

  /// No description provided for @perforceUnicodeServerLabel.
  ///
  /// In en, this message translates to:
  /// **'Unicode server (UTF-8)'**
  String get perforceUnicodeServerLabel;

  /// No description provided for @perforceUnicodeServerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set P4CHARSET=utf8 when connecting to a Unicode-enabled server'**
  String get perforceUnicodeServerSubtitle;

  /// No description provided for @perforceClientLabel.
  ///
  /// In en, this message translates to:
  /// **'Workspace / client name (optional)'**
  String get perforceClientLabel;

  /// No description provided for @perforceSslFingerprintLabel.
  ///
  /// In en, this message translates to:
  /// **'SSL fingerprint (optional)'**
  String get perforceSslFingerprintLabel;

  /// No description provided for @perforceSwarmUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'P4 Code Review (Swarm) URL (optional)'**
  String get perforceSwarmUrlLabel;

  /// No description provided for @perforceSwarmUrlHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. https://swarm.company.com'**
  String get perforceSwarmUrlHint;

  /// No description provided for @perforceP4PathLabel.
  ///
  /// In en, this message translates to:
  /// **'Custom p4 CLI path (optional)'**
  String get perforceP4PathLabel;

  /// No description provided for @perforceAuthNote.
  ///
  /// In en, this message translates to:
  /// **'On desktop, existing \'p4 login\' tickets are reused automatically. To save a password or ticket (or use Swarm on Android), bind a credential to this instance in Credentials.'**
  String get perforceAuthNote;

  /// No description provided for @perforceTestConnection.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get perforceTestConnection;

  /// No description provided for @perforceTestingConnection.
  ///
  /// In en, this message translates to:
  /// **'Testing...'**
  String get perforceTestingConnection;

  /// No description provided for @perforceManageCredentials.
  ///
  /// In en, this message translates to:
  /// **'Manage credentials'**
  String get perforceManageCredentials;

  /// No description provided for @perforceNeedPortOrSwarm.
  ///
  /// In en, this message translates to:
  /// **'Enter at least a P4PORT server address or a Swarm URL.'**
  String get perforceNeedPortOrSwarm;

  /// No description provided for @perforceInstanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Perforce instance'**
  String get perforceInstanceLabel;

  /// No description provided for @perforceNoInstancesTitle.
  ///
  /// In en, this message translates to:
  /// **'No Perforce instances configured'**
  String get perforceNoInstancesTitle;

  /// No description provided for @perforceNoInstancesBody.
  ///
  /// In en, this message translates to:
  /// **'Add a Perforce server or Swarm URL first, then return here to track a depot file, changelist, or label.'**
  String get perforceNoInstancesBody;

  /// No description provided for @perforceConfigureInstance.
  ///
  /// In en, this message translates to:
  /// **'Configure instance'**
  String get perforceConfigureInstance;

  /// No description provided for @perforcePackageNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Package display name (optional)'**
  String get perforcePackageNameLabel;

  /// No description provided for @perforceTrackModeLabel.
  ///
  /// In en, this message translates to:
  /// **'Tracking mode'**
  String get perforceTrackModeLabel;

  /// No description provided for @perforceModeFile.
  ///
  /// In en, this message translates to:
  /// **'Single file (revision)'**
  String get perforceModeFile;

  /// No description provided for @perforceModeChanges.
  ///
  /// In en, this message translates to:
  /// **'Directory / stream (changelists)'**
  String get perforceModeChanges;

  /// No description provided for @perforceModeLabels.
  ///
  /// In en, this message translates to:
  /// **'Labels (releases)'**
  String get perforceModeLabels;

  /// No description provided for @perforceDepotPathLabel.
  ///
  /// In en, this message translates to:
  /// **'Depot path'**
  String get perforceDepotPathLabel;

  /// No description provided for @perforceDepotPathHintFile.
  ///
  /// In en, this message translates to:
  /// **'e.g. //depot/main/tools/app.exe'**
  String get perforceDepotPathHintFile;

  /// No description provided for @perforceDepotPathHintDir.
  ///
  /// In en, this message translates to:
  /// **'e.g. //depot/main/...'**
  String get perforceDepotPathHintDir;

  /// No description provided for @perforceVersionFileLabel.
  ///
  /// In en, this message translates to:
  /// **'Version file path (optional)'**
  String get perforceVersionFileLabel;

  /// No description provided for @perforceVersionFileHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. //depot/main/VERSION'**
  String get perforceVersionFileHint;

  /// No description provided for @perforceArtifactPathLabel.
  ///
  /// In en, this message translates to:
  /// **'Artifact path to download (optional)'**
  String get perforceArtifactPathLabel;

  /// No description provided for @perforceLabelPatternLabel.
  ///
  /// In en, this message translates to:
  /// **'Label pattern'**
  String get perforceLabelPatternLabel;

  /// No description provided for @perforceLabelPatternHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. release-*'**
  String get perforceLabelPatternHint;

  /// No description provided for @perforceArchiveZipLabel.
  ///
  /// In en, this message translates to:
  /// **'Download directory as ZIP archive'**
  String get perforceArchiveZipLabel;

  /// No description provided for @perforceTransportLabel.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get perforceTransportLabel;

  /// No description provided for @perforceTransportAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto (p4 CLI, fallback to Swarm)'**
  String get perforceTransportAuto;

  /// No description provided for @perforceTransportCli.
  ///
  /// In en, this message translates to:
  /// **'p4 CLI'**
  String get perforceTransportCli;

  /// No description provided for @perforceTransportSwarm.
  ///
  /// In en, this message translates to:
  /// **'Swarm HTTP API'**
  String get perforceTransportSwarm;

  /// No description provided for @perforcePreviewButton.
  ///
  /// In en, this message translates to:
  /// **'Preview candidates'**
  String get perforcePreviewButton;

  /// No description provided for @perforceSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save & track package'**
  String get perforceSaveButton;

  /// No description provided for @perforceNoCandidates.
  ///
  /// In en, this message translates to:
  /// **'No matching candidates found.'**
  String get perforceNoCandidates;

  /// No description provided for @perforceSavedMessage.
  ///
  /// In en, this message translates to:
  /// **'Saved Perforce package {packageId}'**
  String perforceSavedMessage(String packageId);

  /// No description provided for @releaseFilesTitle.
  ///
  /// In en, this message translates to:
  /// **'Release files'**
  String get releaseFilesTitle;

  /// No description provided for @releaseFileManualOnly.
  ///
  /// In en, this message translates to:
  /// **'Manual selection only'**
  String get releaseFileManualOnly;

  /// No description provided for @releaseFileSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get releaseFileSelected;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'cs',
    'de',
    'en',
    'es',
    'fr',
    'id',
    'it',
    'pt',
    'ru',
    'ta',
    'th',
    'tr',
    'uk',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'BR':
            return AppLocalizationsPtBr();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'cs':
      return AppLocalizationsCs();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'ta':
      return AppLocalizationsTa();
    case 'th':
      return AppLocalizationsTh();
    case 'tr':
      return AppLocalizationsTr();
    case 'uk':
      return AppLocalizationsUk();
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
