// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appTitle => 'UpgradeAll';

  @override
  String get navUpdates => 'புதுப்பிப்புகள்';

  @override
  String get navLibrary => 'செயலித் தொகுப்பு';

  @override
  String get navTasks => 'பணிகள்';

  @override
  String get navSources => 'மூலங்கள்';

  @override
  String get settings => 'அமைப்புகள்';

  @override
  String get addPackage => 'செயலியைச் சேர்க்கவும்';

  @override
  String updatesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count புதுப்பிப்புகள் கிடைக்கின்றன',
      one: '1 புதுப்பிப்பு கிடைக்கிறது',
      zero: 'அனைத்து செயலிகளும் புதுப்பிக்கப்பட்டுள்ளன',
    );
    return '$_temp0';
  }

  @override
  String get updateAll => 'அனைத்தையும் புதுப்பிக்கவும்';

  @override
  String updateSelected(int count) {
    return 'புதுப்பி ($count)';
  }

  @override
  String get selectPackages => 'செயலிகளைத் தேர்ந்தெடுக்கவும்';

  @override
  String get selectAll => 'அனைத்தையும் தேர்ந்தெடுக்கவும்';

  @override
  String get cancelSelection => 'தேர்வை ரத்து செய்யவும்';

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count தேர்ந்தெடுக்கப்பட்ட',
      zero: 'செயலிகளைத் தேர்ந்தெடுக்கவும்',
    );
    return '$_temp0';
  }

  @override
  String get needsPermissions => 'அனுமதிகள் தேவை';

  @override
  String get needsPermissionsBody =>
      '“அனைத்தையும் புதுப்பிக்கவும்” இவற்றைத் தவிர்க்கும். சேர்க்க அவற்றைத் தேர்ந்தெடுக்கவும்.';

  @override
  String permissionNew(String names) {
    return 'புதிய அனுமதிகள்: $names';
  }

  @override
  String get freeNetworkPermission => 'செயலி ஸ்கிரிப்ட்களுக்கு இணைய அணுகல்';

  @override
  String get autoSelected =>
      '“அனைத்தையும் புதுப்பிக்கவும்” தானாகத் தேர்ந்தெடுத்தது';

  @override
  String get checking => 'சரிபார்க்கிறது…';

  @override
  String get queued => 'வரிசையில்';

  @override
  String get downloading => 'பதிவிறக்கம்';

  @override
  String get installing => 'நிறுவல்';

  @override
  String get waitingUser => 'நிறுவலை உறுதிப்படுத்தவும்';

  @override
  String get done => 'முடிந்தது';

  @override
  String get failed => 'தோல்வியடைந்தது';

  @override
  String get cancelled => 'ரத்து செய்யப்பட்டது';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String progressBytes(String current, String total) {
    return '$current / $total';
  }

  @override
  String get checkForUpdates => 'புதுப்பிப்புகளை சரிபார்க்கவும்';

  @override
  String get sectionAvailable => 'கிடைக்கும் புதுப்பிப்புகள்';

  @override
  String get sectionPinned => 'பின் செய்யப்பட்டவை';

  @override
  String get sectionAttention => 'கவனிக்க வேண்டியவை';

  @override
  String get sectionUpToDate => 'புதுப்பிக்கப்பட்ட';

  @override
  String summaryNotInstalled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count நிறுவப்படாத தொகுப்புகள்',
      one: '1 தொகுப்பு நிறுவப்படவில்லை',
    );
    return '$_temp0';
  }

  @override
  String get updateStatusUnknown => 'நிலை தெரியவில்லை';

  @override
  String summaryUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count அறியப்படாத நிலை கொண்ட தொகுப்புகள்',
      one: 'அறியப்படாத நிலை கொண்ட 1 தொகுப்பு',
    );
    return '$_temp0';
  }

  @override
  String showUpToDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ஏற்கனவே புதுப்பித்த $count தொகுப்புகளைக் காட்டு',
      one: 'ஏற்கனவே புதுப்பித்த 1 தொகுப்பைக் காட்டு',
    );
    return '$_temp0';
  }

  @override
  String get getterUnavailable => 'உங்கள் செயலி பட்டியலை ஏற்ற முடியவில்லை';

  @override
  String get startupDiagnostics => 'தொடக்க பிரச்சனைகள்';

  @override
  String get setUpInstalledApps => 'நிறுவப்பட்ட செயலிகளை அமைக்கவும்';

  @override
  String get setUpInstalledAppsBody =>
      'UpgradeAll க்கான நிறுவப்பட்ட செயலிகளை தேர்வு செய்து கண்காணிக்கவும்';

  @override
  String get importLegacy => 'UpgradeAll 0.x இலிருந்து இறக்குமதி';

  @override
  String get importLegacyBody =>
      'கண்காணிக்கப்பட்ட செயலிகளை மீட்டமைக்கவும், இடமாற்ற அறிக்கைகளை மதிப்பாய்வு செய்யவும்';

  @override
  String get legacyRecoveryNote =>
      'உங்கள் பழைய தரவுத்தளமும் விருப்பங்களும் இன்னும் இந்த சாதனத்தில் உள்ளன. மூல அனுமதிகளை பரிசீலித்து, மீண்டும் உள்நுழைந்து உங்கள் WebDAV கடவுச்சொல்லை மீண்டும் உள்ளிடவும். தானாக நிறுவல் மற்றும் தனிப்பயன் பதிவிறக்க அமைப்புகள் மாற்றப்படவில்லை.';

  @override
  String get searchPackages => 'தேடல் செயலிகள்';

  @override
  String get filterAll => 'அனைத்தும்';

  @override
  String get filterUpdates => 'புதுப்பிப்புகள்';

  @override
  String get filterPinned => 'பின் செய்யப்பட்டது';

  @override
  String get filterNetwork => 'நெட்வொர்க்';

  @override
  String get filterNotInstalled => 'நிறுவப்படவில்லை';

  @override
  String get platformFilter => 'தளம்';

  @override
  String get platformOther => 'மற்றவை';

  @override
  String get localDevice => 'இந்த சாதனம்';

  @override
  String get remoteDeviceOffline => 'ஆஃப்லைன்';

  @override
  String get libraryEmpty => 'எந்த செயலிகளும் பொருந்தவில்லை';

  @override
  String get libraryEmptyBody =>
      'மற்றொரு வடிகட்டியை முயற்சிக்கவும், அல்லது ஒரு செயலியைச் சேர்க்கவும்.';

  @override
  String installedVersionLine(String installed, String latest) {
    return '$installed நிறுவப்பட்டது • $latest கிடைக்கும்';
  }

  @override
  String upToDateLine(String installed) {
    return '$installed நிறுவப்பட்டது • புதுப்பிக்கப்பட்டது';
  }

  @override
  String noCandidatesLine(String installed) {
    return '$installed நிறுவப்பட்டது • புதிய பதிப்பு எதுவும் கண்டுபிடிக்கப்படவில்லை';
  }

  @override
  String get notInstalledLine => 'நிறுவப்படவில்லை';

  @override
  String get versionUnknown => 'தெரியாத';

  @override
  String get statusAvailable => 'புதுப்பிப்பு கிடைக்கிறது';

  @override
  String get statusUpToDate => 'புதுப்பிக்கப்பட்ட';

  @override
  String get statusNoCandidates => 'புதிய பதிப்பு எதுவும் கிடைக்கவில்லை';

  @override
  String get statusNotInstalled => 'நிறுவப்படவில்லை';

  @override
  String pinnedTo(String version) {
    return 'பின் செய்யப்பட்டது $version';
  }

  @override
  String get installedLabel => 'நிறுவப்பட்டது';

  @override
  String get latestLabel => 'சமீபத்தியது';

  @override
  String get packageIdLabel => 'செயலி தொகுப்பு பெயர்';

  @override
  String get detailChangelog => 'புதியவை என்ன';

  @override
  String get detailVersions => 'பதிப்புகள்';

  @override
  String get detailSources => 'மூலங்கள்';

  @override
  String get detailDiagnostics => 'சரிபார்க்க வேண்டியவை';

  @override
  String get detailSecurity => 'பாதுகாப்பு அறிவுறுத்தல்கள்';

  @override
  String get noAdvisories =>
      'நிறுவப்பட்ட பதிப்புக்கான அறியப்பட்ட ஆலோசனைகள் இல்லை';

  @override
  String get networkAccessRequired => 'நெட்வொர்க் அணுகல் தேவை';

  @override
  String get update => 'புதுப்பிப்பு';

  @override
  String get checkUpdate => 'புதுப்பிப்பை சரிபார்க்கவும்';

  @override
  String get pinVersion => 'பின் பதிப்பு';

  @override
  String get unpinVersion => 'பின் நீக்கவும்';

  @override
  String get pinDialogTitle => 'ஒரு பதிப்புக்கு பின் செய்யவும்';

  @override
  String get pinDialogBody =>
      'UpgradeAll நீங்கள் பின் செய்த பதிப்பை விட புதிய பதிப்புகளை பரிந்துரைக்காது.';

  @override
  String noUpdateTask(String status) {
    return 'இப்போது எந்த புதுப்பிப்பும் தேவையில்லை.';
  }

  @override
  String get selectPackage =>
      'விவரங்களைப் பார்க்க ஒரு செயலியைத் தேர்ந்தெடுக்கவும்';

  @override
  String get tasksEmpty => 'பணிகள் இல்லை';

  @override
  String get tasksEmptyBody =>
      'புதுப்பிப்புகளிலிருந்து தொடங்கிய பதிவிறக்கங்கள் மற்றும் நிறுவல்கள் இங்கே தோன்றுகின்றன.';

  @override
  String get tasksUnavailable => 'பணிகள் இப்போது கிடைக்கவில்லை';

  @override
  String get tasksActive => 'செயலில் உள்ள';

  @override
  String get tasksFinished => 'முடிந்தது';

  @override
  String get cancel => 'ரத்து செய்யவும்';

  @override
  String get pause => 'இடைநிறுத்து';

  @override
  String get resume => 'தொடரவும்';

  @override
  String get retry => 'மீண்டும் முயற்சி';

  @override
  String get clearFinished => 'தெளிவாக முடிக்கப்பட்டது';

  @override
  String get sourcesRepositories => 'செயலி மூலங்கள்';

  @override
  String get sourcesRepositoriesBody =>
      'ஒரே செயலி பல மூலங்களிலிருந்து வந்தால், மேலே பட்டியலிடப்பட்ட மூலம் வெற்றி பெறும்.';

  @override
  String priority(int value) {
    return 'முன்னுரிமை $value';
  }

  @override
  String get sourcesProviders => 'மூல வகைகள்';

  @override
  String get sourcesProvidersBody =>
      'UpgradeAll புதுப்பிப்புகளை சரிபார்க்கக்கூடிய வலைத்தளங்கள் மற்றும் சேவைகளின் வகைகள்.';

  @override
  String get sourcesGenerate => 'செயலிகளை தானாக சேர்க்கவும்';

  @override
  String get sourcesGenerateBody =>
      'நிறுவப்பட்ட செயலிகள், F-Droid அல்லது GitHub ஆகியவற்றை ஸ்கேன் செய்து சேர்க்கவும்';

  @override
  String get repositoryLocal => 'இந்த சாதனத்தில் சேர்க்கப்பட்டது';

  @override
  String get repositoryOfficial => 'அதிகாரப்பூர்வ செயலி பட்டியல்';

  @override
  String get repositoryAutogen => 'உங்கள் சாதனத்திலிருந்து உருவாக்கப்பட்டது';

  @override
  String get repositoryOther => 'மற்ற மூலங்கள்';

  @override
  String get loading => 'ஏற்றப்படுகிறது...';

  @override
  String get errorTitle => 'ஏதோ தவறு நடந்தது';

  @override
  String get settingsAppearance => 'தோற்றம்';

  @override
  String get themeMode => 'தீம்';

  @override
  String get themeSystem => 'கணினியைப் பின்பற்று';

  @override
  String get themeLight => 'ஒளி';

  @override
  String get themeDark => 'இருண்ட';

  @override
  String get dynamicColor => 'இயக்கமுள்ள நிறம்';

  @override
  String get dynamicColorBody =>
      'தளம் வழங்கும் போது வால்பேப்பர் நிறங்களை (Material You) பயன்படுத்தவும்';

  @override
  String get language => 'மொழி';

  @override
  String get languageSystem => 'கணினியைப் பின்பற்று';

  @override
  String get settingsUpdates => 'புதுப்பிப்புகள்';

  @override
  String get backgroundChecks => 'பின்னணி சரிபார்ப்புகள்';

  @override
  String get backgroundChecksBody =>
      'கண்காணிக்கப்பட்ட செயலிகளை புதுப்பிப்புகளுக்காக காலக்கெடுவாக சரிபார்க்கவும்.';

  @override
  String get notifyUpdates => 'புதுப்பிப்புகள் பற்றி அறிவிக்கவும்';

  @override
  String get settingsData => 'தரவு மற்றும் இடமாற்றம்';

  @override
  String get nodeIdTitle => 'இந்தச் சாதனத்தின் முனை ஐடி';

  @override
  String get nodeIdEdit =>
      'இந்தச் சாதனத்தின் UUID-ஐப் பார்க்கவும் அல்லது மாற்றவும்';

  @override
  String get nodeIdRandom => 'சீரற்ற ஐடியை உருவாக்கு';

  @override
  String get nodeIdConfirm => 'உறுதிசெய்';

  @override
  String get nodeIdInvalid =>
      'செல்லுபடியாகும் UUIDv4-ஐ உள்ளிடவும் அல்லது சீரற்ற ஐடியை உருவாக்கவும்.';

  @override
  String get nodeIdUnavailable =>
      'தற்போதைய ஐடியைப் படிக்க முடியவில்லை. புதிய ஐடியை உறுதிசெய்தால் பழைய ஐடி மாற்றப்படும்.';

  @override
  String get nodeIdError =>
      'முனை ஐடி தொடர்பான செயல் தோல்வியடைந்தது. மீண்டும் முயலவும்.';

  @override
  String get nodeIdSaved => 'முனை ஐடி சேமிக்கப்பட்டது.';

  @override
  String get backupNodeIdNote =>
      'காப்புப்பிரதியில் இந்தச் சாதனத்தின் முனை ஐடியும் இருக்கும். அதை மீட்டெடுப்பது உங்கள் விருப்பம்.';

  @override
  String get restoreNodeId => 'முனை ஐடியை மீட்டெடுக்கவா?';

  @override
  String get restoreNodeIdHelp => 'ஐடியை எப்போது மீட்டெடுக்க வேண்டும்?';

  @override
  String get restoreNodeIdUse =>
      'பழைய சாதனத்துக்குப் பதிலாகப் புதிய சாதனத்தைப் பயன்படுத்தும்போது அல்லது பழைய சாதனத்தைக் காப்புப்பிரதியிலிருந்து மீட்டெடுக்கும்போது மட்டும் ஐடியை மீட்டெடுக்கவும்.';

  @override
  String get nodeIdWarning =>
      'ஒரே ஐடியை இரு சாதனங்களில் பயன்படுத்த வேண்டாம். இது எதிர்பாராத விளைவுகளை ஏற்படுத்தலாம்.';

  @override
  String get restoreBackupTitle => 'காப்புப்பிரதியை மீட்டெடுக்கவா?';

  @override
  String get restoreBackupAction => 'மீட்டெடு';

  @override
  String get restoreBackupBody =>
      'காப்புப்பிரதியில் உள்ள Getter அமைப்புக் கோப்புகள் இந்தச் சாதனத்தில் உள்ள அதே பெயருடைய கோப்புகளை மாற்றும். மற்ற கோப்புகள் அப்படியே இருக்கும்.';

  @override
  String restoreBackupFiles(int count) {
    return '$count கோப்புகள்';
  }

  @override
  String get logs => 'பதிவுகள்';

  @override
  String get logsEmpty => 'இன்னும் பதிவுகள் இல்லை';

  @override
  String get settingsAbout => 'பற்றி';

  @override
  String get aboutBody =>
      'ஒரு ஆப் ஸ்டோர் செய்வது போல, உங்கள் செயலிகளை புதுப்பித்து வைத்திருக்கிறது.';

  @override
  String get previewBadge => 'முன்னோட்டம்';

  @override
  String get addPackageInputLabel => 'இணைப்பு அல்லது செயலி தொகுப்பு பெயர்';

  @override
  String get addPackageInputHint =>
      'https://github.com/owner/repo · android/app/org.fdroid.fdroid';

  @override
  String addPackageDetected(String provider) {
    return 'அங்கீகாரம் பெற்ற மூலம்: $provider';
  }

  @override
  String get addPackageUnknown => 'எந்த மூலமும் இதை அங்கீகரிக்கவில்லை';

  @override
  String get addPackageContinue => 'தொடரவும்';

  @override
  String get addPackageOtherWays => 'மற்ற சேர்க்கும் வழிகள்';

  @override
  String get addScanInstalled => 'நிறுவப்பட்ட செயலிகளை ஸ்கேன் செய்யவும்';

  @override
  String get addScanInstalledBody =>
      'இந்த சாதனத்தில் உள்ள செயலிகளை F-Droid மற்றும் பிற பட்டியல்களுடன் பொருத்துங்கள்';

  @override
  String get addFromGithub => 'GitHub களஞ்சியத்திலிருந்து';

  @override
  String get addFromGithubBody => 'owner/repo இன் வெளியீடுகளைக் கண்காணிக்கவும்';

  @override
  String get devices => 'சாதனங்கள்';

  @override
  String get devicesBody =>
      'முகவரியைச் சேமித்தால் சாதனத்துடன் இணைப்பு ஏற்படாது. முகவரியை நீக்கினாலும் இணைசேர்ப்பு நீடிக்கும்.';

  @override
  String get addDevice => 'சாதனத்தைச் சேர்க்கவும்';

  @override
  String get deviceInventory => 'சேமித்த செயலிப் பட்டியல்';

  @override
  String get deviceInventoryUnknown =>
      'இந்தச் சாதனத்தின் செயலிப் பட்டியல் இன்னும் சேமிக்கப்படவில்லை.';

  @override
  String get deviceInventoryEmpty => 'சேமித்த செயலிப் பட்டியல் காலியாக உள்ளது.';

  @override
  String get deviceInventoryError =>
      'சேமித்த செயலிப் பட்டியலைப் படிக்க முடியவில்லை.';

  @override
  String get deviceInventoryStale => 'இங்குள்ள நகல் பழையதாக இருக்கலாம்.';

  @override
  String deviceInventoryCaptured(String time, int revision) {
    return 'பதிவு நேரம்: $time · திருத்த எண்: $revision';
  }

  @override
  String deviceInventoryVersions(String installed, String latest) {
    return 'நிறுவியது: $installed · சமீபத்தியது: $latest';
  }

  @override
  String deviceInventoryEffective(String version) {
    return 'ஒப்பிடப் பயன்படும் நிறுவப்பட்ட பதிப்பு: $version';
  }

  @override
  String get deviceUnpair => 'இணைசேர்ப்பை நீக்கு';

  @override
  String get deviceUnpairWarning =>
      'இந்தச் சாதனம் மற்ற சாதனத்தின் அணுகலை ரத்துசெய்து அதன் செயலிப் பட்டியல் சந்தாவை நிறுத்தும். இயல்பாகச் சேமித்த முகவரிகள் நீக்கப்படும்.';

  @override
  String get deviceUnpairKeepAddresses =>
      'முகவரிகளை இணைசேர்ப்புக்காகக் காத்திருக்கும் சாதனங்களாக வைத்திரு';

  @override
  String get deviceSubscription => 'செயலிப் பட்டியல் சந்தா';

  @override
  String get deviceSubscriptionHint =>
      'இணைசேர்த்த சாதனத்தின் செயலிப் பட்டியலைக் கோர இங்கே சந்தா சேரவும். அந்தச் சாதனத்தில் தனியாக அனுமதி வழங்க வேண்டும். சந்தாவை ரத்துசெய்தாலும் இங்குள்ள நகல் நீக்கப்படாது.';

  @override
  String get deviceSubscribed => 'சந்தா உள்ளது';

  @override
  String get deviceNotSubscribed => 'சந்தா இல்லை';

  @override
  String get deviceSubscribe => 'சந்தா சேர்';

  @override
  String get deviceUnsubscribe => 'சந்தாவை ரத்துசெய்';

  @override
  String get deviceSubscriptionError =>
      'சந்தா நிலையை உறுதிசெய்ய முடியவில்லை. நிலையைச் சரிபார்க்கச் செயலிப் பட்டியல் சந்தாவை மீண்டும் திறக்கவும்.';

  @override
  String get devicePermissions => 'சாதன அனுமதிகள்';

  @override
  String get devicePermissionsHint =>
      'இணைசேர்த்த சாதனம் இங்கே என்ன செய்யலாம் என்பதைத் தேர்ந்தெடுக்கவும். இணைசேர்ப்பைத் தக்கவைத்து அணுகலை மட்டும் தடுக்க எல்லா அனுமதிகளையும் நீக்கவும்.';

  @override
  String get devicePermissionsSaveError =>
      'மாற்றம் செயல்பட்டதா என்பதை உறுதிசெய்ய முடியவில்லை. தற்போதைய அமைப்புகளைச் சரிபார்க்கச் சாதன அனுமதிகளை மீண்டும் திறக்கவும்.';

  @override
  String get peerReconcileTitle => 'பட்டியல் சரிபார்ப்பு இடைவெளி';

  @override
  String get peerReconcileHint =>
      'இணைப்பில் உள்ள சாதனங்களில் சந்தா சேர்ந்த பட்டியல்களைச் சரிபார்க்கும். இந்த அமைப்பு இணைப்பைத் தொடங்காது.';

  @override
  String get peerReconcileSeconds => 'இடைவெளி (வினாடிகள்)';

  @override
  String get peerReconcileOff =>
      'குறிப்பிட்ட இடைவெளியில் சரிபார்ப்பதை நிறுத்த 0 என உள்ளிடவும். இணைப்பு ஏற்படும்போதும் மாற்ற அறிவிப்பு வரும்போதும் சரிபார்ப்பு தொடரும்.';

  @override
  String get peerReconcileInvalid =>
      '0 முதல் 4294967295 வரையிலான முழு எண்ணை உள்ளிடவும்.';

  @override
  String get peerReconcileError =>
      'இடைவெளியை உறுதிசெய்ய முடியவில்லை. சேமித்த மதிப்பைச் சரிபார்க்க இந்த அமைப்பை மீண்டும் திறக்கவும்.';

  @override
  String get pairingDefaults => 'இயல்புநிலை இணைசேர்ப்பு அனுமதிகள்';

  @override
  String get pairingSelection => 'சாதனத்தையும் அனுமதிகளையும் சரிபார்';

  @override
  String get pairingDefaultsHint =>
      'புதிய சாதனங்களுக்கு இயல்பாகத் தேர்வாகும் அனுமதிகளைத் தேர்ந்தெடுக்கவும். ஏற்கெனவே உள்ள அனுமதிகள் மாறாது.';

  @override
  String get pairingSelectionHint =>
      'இரு கைரேகைகளையும் மற்ற சாதனத்தில் உள்ளவற்றுடன் ஒப்பிடவும். அந்தச் சாதனம் இங்கே என்ன செய்யலாம் என்பதைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get pairingLocalFingerprint => 'இந்தச் சாதனம் · SHA-256';

  @override
  String get pairingPeerFingerprint => 'மற்ற சாதனம் · SHA-256';

  @override
  String get pairingScan => 'QR குறியீட்டை ஸ்கேன் செய்';

  @override
  String get pairingScanMatch =>
      'மற்ற சாதனத்தின் கைரேகை பொருந்துகிறது. அந்தச் சாதனத்தில் உங்கள் கைரேகையையும் சரிபார்க்கவும்.';

  @override
  String get pairingScanMismatch =>
      'மற்ற சாதனத்தின் கைரேகையுடன் குறியீடு பொருந்தவில்லை. கைரேகைகள் வேறுபட்டால் இணைக்க வேண்டாம்.';

  @override
  String get pairingScanUnavailable =>
      'முடிவு இல்லை. கைமுறையாகச் சரிபார்க்கவும் அல்லது மீண்டும் முயலவும்.';

  @override
  String get pairingVerified =>
      'மற்ற சாதனத்தில் இரு கைரேகைகளையும் சரிபார்த்தேன்.';

  @override
  String get pairingInventory => 'இந்தச் சாதனத்தின் செயலிப் பட்டியலைப் படிக்க';

  @override
  String get pairingCache => 'பகிர்ந்த தரவைத் தற்காலிகமாகச் சேமிக்க';

  @override
  String get pairingForward =>
      'முன்னனுப்ப (இணக்கத்துக்கு மட்டும், வழித்தேர்வுக்குத் தேவையில்லை)';

  @override
  String get pairingControl => 'தொலைவிலிருந்து செயல்களைக் கோர';

  @override
  String get pairingContinue => 'இணைசேர்ப்பை உறுதிசெய்';

  @override
  String get pairingLoadError => 'இணைசேர்ப்பு அனுமதிகளை ஏற்ற முடியவில்லை.';

  @override
  String get pairingSaveError => 'இயல்புநிலை அனுமதிகளைச் சேமிக்க முடியவில்லை.';

  @override
  String get deviceName => 'சாதனத்தின் பெயர்';

  @override
  String get deviceAddress => 'முகவரி (host:port)';

  @override
  String get devicePair => 'இணைசேர்';

  @override
  String get deviceSaveLater => 'முகவரியை மட்டும் சேமி';

  @override
  String get editDevice => 'சாதனத்தைத் திருத்து';

  @override
  String get devicePending => 'கிடைக்கவில்லை · இணைசேர்ப்பு நிலுவையில் உள்ளது';

  @override
  String get devicePaired => 'இணைசேர்க்கப்பட்டது · இணைப்பு நிலை தெரியவில்லை';

  @override
  String get removeDeviceAddress => 'முகவரியை நீக்கி இணைசேர்ப்பைத் தக்கவை';

  @override
  String get devicePairError =>
      'இப்போது இணைசேர்க்க முடியவில்லை. எதுவும் சேமிக்கப்படவில்லை. முகவரியை வைத்திருக்க “முகவரியை மட்டும் சேமி” என்பதைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get peerUnreachable =>
      'சாதனத்தைத் தொடர்புகொள்ள முடியவில்லை. எதுவும் சேமிக்கப்படவில்லை. முகவரியை வைத்திருக்க “முகவரியை மட்டும் சேமி” என்பதைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get deviceIdentityMismatch =>
      'சாதனத்தின் அடையாளம் பொருந்தவில்லை. சாதனத்தையும் அதன் விசையையும் சரிபார்க்கவும்.';

  @override
  String get deviceBindingMismatch =>
      'இணைசேர்ப்புப் பதிவுகள் வேறுபடுகின்றன. இரு சாதனங்களிலும் இரண்டு கைரேகைகளையும் மீண்டும் சரிபார்க்கவும்.';

  @override
  String get deviceUnconfirmed =>
      'இணைசேர்ப்பு உறுதிசெய்யப்படவில்லை. மீண்டும் முயலும் முன் இரு சாதனங்களையும் சரிபார்க்கவும்.';

  @override
  String get deviceInvalid =>
      'சாதனத்தின் பெயரையும் முகவரியையும் (host:port) சரிபார்க்கவும்.';

  @override
  String get deviceLoadError => 'சாதனப் பட்டியலை ஏற்ற முடியவில்லை.';

  @override
  String get deviceSaveError =>
      'சாதனத்தில் செய்த மாற்றங்களைச் சேமிக்க முடியவில்லை.';

  @override
  String get deviceRpcUrl => 'சாதன முகவரி';

  @override
  String get localEndpoint => 'இந்த சாதனத்தில்';

  @override
  String get removeDevice => 'சாதனத்தை அகற்றவும்';

  @override
  String get add => 'சேர்க்கவும்';

  @override
  String deviceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count சாதனங்கள்',
      one: '1 சாதனம்',
    );
    return '$_temp0';
  }

  @override
  String get grantAll => 'அனைத்தையும் வழங்குங்கள்';

  @override
  String get grantAllPending =>
      'நிலுவையில் உள்ள அனைத்து நிலுவைகளையும் வழங்கவும்';

  @override
  String get authorizeAndUpdate => 'அங்கீகாரம் மற்றும் புதுப்பிப்பு';

  @override
  String get grantConfirmTitle => 'இந்த அனுமதிகளை வழங்க வேண்டுமா?';

  @override
  String get grantConfirmBody =>
      'நீங்கள் உறுதிப்படுத்தும் வரை எதுவும் வழங்கப்படாது. உள்ளமைக்கப்பட்ட மூலங்கள் முன்கூட்டியே அங்கீகாரம் பெற்றவை அல்ல.';

  @override
  String get permissionGranted => 'ஒப்புக்கொள்ளப்பட்டது';

  @override
  String get permissionPending => 'நிலுவையில்';

  @override
  String revokePermission(String name) {
    return 'ரத்து செய் $name';
  }

  @override
  String get grantBuiltinSources => 'உள்ளமைக்கப்பட்ட மூலங்களை வழங்குதல்';

  @override
  String get builtinSourcesBody =>
      'GitHub மற்றும் F-Droid மற்ற எந்த மூலத்தையும் போலவே அனுமதி வழங்க வேண்டும். அவை முன்கூட்டியே அங்கீகாரம் பெற்றவை அல்ல.';

  @override
  String get sourceRequestedPermissions => 'அனுமதிகள் கோரப்பட்டது';

  @override
  String get sourceKindBuiltin => 'உள்ளமைக்கப்பட்ட';

  @override
  String get sourceKindExtra => 'கூடுதல்';

  @override
  String get settingsConfiguration =>
      'மேம்பட்ட அமைப்புகள் மற்றும் ஸ்கிரிப்ட்கள்';

  @override
  String get configurationTitle => 'மேம்பட்ட அமைப்புகள்';

  @override
  String get configurationBody =>
      'சேனல்கள், பதிவிறக்க அமைப்புகள், செயலி பட்டியல்கள் மற்றும் தனிப்பயன் ஸ்கிரிப்ட்களை புதுப்பிக்கவும்.';

  @override
  String get configRpcUnavailableTitle => 'அமைப்புகள் கிடைக்கவில்லை';

  @override
  String get configRpcUnavailableBody =>
      'அமைப்புகளை மாற்ற, ஸ்கிரிப்ட்களை நிர்வகிக்க அல்லது மூலங்களை ஒத்திசைக்க இயங்கும் UpgradeAll சேவையுடன் இணைக்கவும்.';

  @override
  String get configModeSimple => 'எளிமையானது';

  @override
  String get configModeAdvanced => 'மேம்பட்ட';

  @override
  String get configReadonly => 'படிக்க மட்டும்';

  @override
  String get configAdvancedCardTitle => 'மேம்பட்ட திருத்தம்';

  @override
  String configAdvancedCardBody(String path) {
    return '$path கையால் தனிப்பயனாக்கப்பட்டுள்ளது, எனவே எளிய கட்டுப்பாடுகள் மறைக்கப்பட்டு உங்கள் மாற்றங்களை பாதுகாக்கின்றன.';
  }

  @override
  String get configOpenRawFile => 'தொகுப்பாளரில் திறக்கவும்';

  @override
  String get configOpenFile => 'கோப்பைத் திறக்கவும்';

  @override
  String get configConflictBanner =>
      'இந்த கோப்பு வேறு இடத்தில் மாற்றப்பட்டது. சேமிப்பதற்கு முன் அதை மீண்டும் ஏற்றவும்.';

  @override
  String get configReload => 'மீண்டும் ஏற்று';

  @override
  String get configSave => 'சேமிக்கவும்';

  @override
  String configSaved(String path) {
    return 'சேமிக்கப்பட்டது $path';
  }

  @override
  String get configRawEditorSlice2bNote =>
      'கோப்பு வேறு இடத்தில் மாற்றப்பட்டால் எச்சரிக்கும் சாதாரண உரை தொகுப்பி.';

  @override
  String get configValidationErrors => 'கண்டுபிடிக்கப்பட்ட பிரச்சனைகள்';

  @override
  String get configMakeConfSection => 'பொதுவான புதுப்பிப்பு அமைப்புகள்';

  @override
  String get configFilesSection => 'அமைப்புகள் கோப்புகள்';

  @override
  String get configAcceptKeywords => 'சேனல்களை புதுப்பிக்கவும்';

  @override
  String get configFeatures => 'கூடுதல் விருப்பங்கள்';

  @override
  String get configFeatureLocked => 'எப்போதும் இயக்கத்தில் இருக்கும்';

  @override
  String get configMakeOpts => 'இணை பதிவிறக்கங்கள் மற்றும் கட்டமைப்புகள்';

  @override
  String configMakeOptsOutOfRange(String raw, int max) {
    return 'தற்போதைய மதிப்பு $raw ஸ்லைடர் அதிகபட்சத்தை மீறுகிறது $max நீங்கள் அதை மாற்றும் வரை அது தொடப்படாமல் பாதுகாக்கப்படுகிறது.';
  }

  @override
  String configMakeOptsCurrent(String raw) {
    return 'தற்போதையது: $raw';
  }

  @override
  String get configMirrors => 'பதிவிறக்க மிரர்கள்';

  @override
  String get configAddMirror => 'மிரர் URL சேர்க்கவும்';

  @override
  String get configProxySection => 'ப்ராக்ஸி';

  @override
  String get configHttpProxy => 'HTTP ப்ராக்ஸி';

  @override
  String get configHttpsProxy => 'HTTPS பிரதிநிதி';

  @override
  String get configSaveProxy => 'ப்ராக்ஸியை சேமிக்கவும்';

  @override
  String get configHooksTitle => 'தனிப்பயன் ஸ்கிரிப்ட்கள்';

  @override
  String get configHooksBody =>
      'மூலங்களை ஒத்திசைத்த பிறகு அல்லது செயலியை நிறுவிய பிறகு போன்ற சில நேரங்களில் தானாக இயங்கும் ஸ்கிரிப்ட்கள். நீங்கள் முழு கோப்புகளை அல்லது தனி படிகளை இயக்கவும் அணைக்கவும் முடியும்.';

  @override
  String get configHooksExposedPhases => 'ஸ்கிரிப்ட்கள் இயங்கக்கூடிய தருணங்கள்';

  @override
  String get configHooksEmpty => 'இன்னும் தனிப்பயன் ஸ்கிரிப்ட்கள் இல்லை.';

  @override
  String get configHooksFileEnabled => 'கோப்பு இயக்கப்பட்டது';

  @override
  String get configHooksFileHidden => 'அணைக்கப்பட்டது';

  @override
  String get configHooksMayAbort => 'செயல்பாட்டை நிறுத்த முடியும்';

  @override
  String get configEntriesEmpty => 'இங்கே இன்னும் எதுவும் இல்லை.';

  @override
  String get configAddAtom => 'செயலியைச் சேர்க்கவும்';

  @override
  String get configAddSet => 'தொகுப்பைச் சேர்க்கவும்';

  @override
  String get configSetName => 'பெயரை அமைக்கவும்';

  @override
  String get configAtomLabel =>
      'செயலி தொகுப்பு பெயர் (எ.கா. android/app/org.example)';

  @override
  String get configTags => 'குறிச்சொற்கள்';

  @override
  String get configAddTag => 'குறிச்சொல்லைச் சேர்க்கவும்';

  @override
  String get configTagFavorite => 'பிடித்தது';

  @override
  String get configNotes => 'குறிப்புகள்';

  @override
  String get configEditNote => 'திருத்தக் குறிப்பு';

  @override
  String get configNoteHint => 'குறிப்பு அகற்ற காலியாக விடவும்';

  @override
  String configEntryVersion(String version) {
    return 'பதிப்பு: $version';
  }

  @override
  String configEntryPinned(String version) {
    return 'பின் செய்யப்பட்டது: $version';
  }

  @override
  String get configMaskNotice =>
      'புதுப்பிப்புகளை சரிபார்க்கும் போது புறக்கணிக்கப்பட்ட செயலிகள் தவிர்க்கப்படுகின்றன. இது ஒரு பதிப்பை பின் செய்வதிலிருந்து தனித்துவமானது.';

  @override
  String get configWorld => 'கண்காணிக்கப்பட்ட செயலிகள்';

  @override
  String get configWorldSets => 'செயலி குழுக்கள்';

  @override
  String get configWorldSetsHint =>
      'கண்காணிக்கப்பட்ட செயலிகளின் பெயரிடப்பட்ட குழுக்கள்.';

  @override
  String get configRepoSync => 'ஒத்திசைவு மூலங்கள்';

  @override
  String get configRepoSyncRunning => 'மூலங்களை ஒத்திசைக்கிறது...';

  @override
  String configRepoSyncDone(int synced, int skipped, int failed) {
    return 'ஒத்திசைக்கப்பட்டது $synced · தவிர்க்கப்பட்டது $skipped · தோல்வியடைந்தது $failed';
  }

  @override
  String get configRepoSyncPartialFailure =>
      'சில மூலங்கள் ஒத்திசைக்க முடியவில்லை';

  @override
  String get configRepoSyncSynced => 'ஒத்திசைக்கப்பட்டது';

  @override
  String get configRepoSyncSkipped => 'தவிர்க்கப்பட்டது';

  @override
  String get configRepoSyncFailed => 'தோல்வியடைந்தது';

  @override
  String get configRepoSyncChanged => 'மாற்றப்பட்டது';

  @override
  String get configRepoSyncEmpty => 'எந்த ஆதாரங்களும் ஒத்திசைக்கப்படவில்லை.';

  @override
  String configLoadFailed(String error) {
    return 'ஏற்ற முடியவில்லை: $error';
  }

  @override
  String get configClose => 'மூடு';

  @override
  String get configCancel => 'ரத்து செய்யவும்';

  @override
  String get configDelete => 'நீக்கவும்';

  @override
  String configLine(int line) {
    return 'கோடு $line';
  }

  @override
  String configSavedFormatted(String path) {
    return 'சேமிக்கப்பட்டதும் வடிவமைக்கப்பட்டதும் $path';
  }

  @override
  String get configEditorUndo => 'திரும்ப பெற';

  @override
  String get configEditorRedo => 'மீண்டும் செய்யுங்கள்';

  @override
  String get configEditorWrap => 'சுருட்டல்';

  @override
  String get configEditorComplete => 'முழுமையானது';

  @override
  String get configEditorDocs => 'ஆவணங்கள்';

  @override
  String get configEditorCheck => 'சரிபார்';

  @override
  String get configEditorFormatOnSave => 'வடிவமைப்பு (U8)';

  @override
  String get configEditorFormatOnSaveNote =>
      'சேமிக்கும் போது, கோப்பு தானாகவே சுத்தமாகிறது (ஒரே மாதிரியான இடைவெளி, மேற்கோள்கள் மற்றும் வரி முடிவுகள்).';

  @override
  String get configEditorNoDiagnostics => 'பிரச்சனைகள் இல்லை';

  @override
  String configEditorErrorCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பிழைகள்',
      one: '1 பிழை',
    );
    return '$_temp0';
  }

  @override
  String configEditorWarningCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count எச்சரிக்கைகள்',
      one: '1 எச்சரிக்கை',
    );
    return '$_temp0';
  }

  @override
  String configEditorCursorPos(int line, int column) {
    return 'வரி $line, நெடுவரிசை $column';
  }

  @override
  String get configEditorNoCompletions => 'கர்சரில் பரிந்துரைகள் இல்லை.';

  @override
  String get configEditorNoHover => 'இந்த இடத்திற்கு விளக்கம் இல்லை.';

  @override
  String get configEditorHoverType => 'வகை';

  @override
  String get configEditorHoverDefault => 'இயல்புநிலை';

  @override
  String get configEditorHoverInvariants => 'விதிகள்';

  @override
  String get configEditorSyntaxLua => 'ஸ்கிரிப்ட்';

  @override
  String get configEditorSyntaxIni => 'அமைப்புகள் கோப்பு';

  @override
  String get configEditorSyntaxDiff => 'மாற்றங்கள்';

  @override
  String get configEditorSyntaxPortage => 'செயலி பட்டியல்';

  @override
  String get configEditorSyntaxPlain => 'எளிய உரை';

  @override
  String get pending => 'நிலுவையில் உள்ளது...';

  @override
  String get preparing => 'தயாராகிறது…';

  @override
  String get verifying => 'சரிபார்க்கிறது...';

  @override
  String get paused => 'நிறுத்தப்பட்டது';

  @override
  String etaRemaining(String eta) {
    return '$eta மீதம்';
  }

  @override
  String get speedStalled => 'தரவுக்காகக் காத்திருக்கிறது…';

  @override
  String get setupSectionTitle => 'மூல அமைப்பு';

  @override
  String get setupSectionBody =>
      'உள்ளமைக்கப்பட்ட மற்றும் மூன்றாம் தரப்பு மூலங்களை அமைக்கவும். உள்நுழைவது விருப்பமானது, மற்றும் சேமிக்கப்பட்ட கடவுச்சொற்கள் இந்த சாதனத்தில் பாதுகாப்பான சேமிப்பில் இருக்கும்.';

  @override
  String get setupPrivacyNone => 'கணக்கு இல்லை';

  @override
  String get setupPrivacyAnonymous => 'பெயரில்லா';

  @override
  String get setupPrivacyAccount => 'கணக்கு';

  @override
  String get setupStateReady => 'தயார்';

  @override
  String get setupStateUnconfigured => 'அமைக்க வேண்டும்';

  @override
  String get setupStateNeedsReauth => 'உள்நுழைவு தேவை';

  @override
  String get setupStateRateLimited => 'கோரிக்கை வரம்பு எட்டப்பட்டது';

  @override
  String get setupStateNeedsRoot => 'Root தேவை';

  @override
  String get setupStateUnavailable => 'கிடைக்கவில்லை';

  @override
  String get setupStateError => 'பிழை';

  @override
  String setupRetryAfter(int seconds) {
    return 'மீண்டும் முயற்சி செய்யவும் ${seconds}s';
  }

  @override
  String get setupRecommended => 'பரிந்துரைக்கப்படுகிறது';

  @override
  String get setupQuickStart => 'உள்நுழைவு இல்லாமல் இயக்கு';

  @override
  String get setupConfigure => 'அமைக்கவும்';

  @override
  String get setupSwitchMode => 'உள்நுழைவு முறையை மாற்றவும்';

  @override
  String get setupReset => 'மீட்டமைக்கவும்';

  @override
  String setupResetConfirmTitle(String provider) {
    return 'மீட்டமைக்கவும் $provider?';
  }

  @override
  String get setupResetConfirmBody =>
      'சேமிக்கப்பட்ட உள்நுழைவு விவரங்களை நீக்கி இந்த மூலத்தை மீட்டமைக்கிறது.';

  @override
  String setupResetDone(String provider) {
    return '$provider மீட்டமைக்கு';
  }

  @override
  String setupQuickStartDone(String provider) {
    return '$provider தயார்';
  }

  @override
  String get setupThirdPartyBadge => 'மூன்றாம் தரப்பு';

  @override
  String get setupEmpty => 'இப்போது எந்த ஆதாரங்களும் அமைக்க முடியாது.';

  @override
  String setupLoadFailed(String error) {
    return 'மூல அமைப்பை ஏற்ற முடியவில்லை: $error';
  }

  @override
  String setupStepRunning(String action) {
    return '$action இயங்குகிறது…';
  }

  @override
  String get setupStepRun => 'இயக்கு';

  @override
  String get setupFieldRequired => 'இந்த புலம் அவசியம்.';

  @override
  String get setupFieldInvalidPattern =>
      'மதிப்பு தேவையான வடிவத்துடன் பொருந்தவில்லை.';

  @override
  String get setupFieldHelpLink => 'உதவி இணைப்பு';

  @override
  String get setupCopy => 'நகலெடு';

  @override
  String get setupCopied => 'நகலெடுக்கப்பட்டது';

  @override
  String get setupCopyUrl => 'URL-ஐ நகலெடுக்கவும்';

  @override
  String get setupOpenWebSignIn => 'திறப்பு உள்நுழைவு';

  @override
  String get setupWebLoginCancelled =>
      'உள்நுழைவு ரத்து செய்யப்பட்டது. நீங்கள் எப்போது வேண்டுமானாலும் மீண்டும் முயற்சிக்கலாம்.';

  @override
  String get setupWebLoginUnavailable =>
      'இந்த ஹோஸ்டில் செயலியில் உள்ள WebView உள்நுழைவு கிடைக்காது. URL-ஐ வெளியே முடிக்க நகலெடுக்கவும், பின்னர் தொடரவும்.';

  @override
  String get setupDeviceCodeLabel => 'சரிபார்ப்பு குறியீடு';

  @override
  String setupDeviceExpiresIn(int seconds) {
    return 'காலாவதியாகும் ${seconds}s';
  }

  @override
  String setupDevicePollInterval(int seconds) {
    return 'ஒவ்வொரு முறையையும் சரிபார்க்கிறது ${seconds}s';
  }

  @override
  String get setupHostCapabilityOptional => 'விருப்பமானது';

  @override
  String get setupHostCapabilityCheck => 'இந்த சாதனத்தை சரிபார்க்கவும்';

  @override
  String get setupHostCapabilityGranted => 'இந்த சாதனத்தில் கிடைக்கிறது';

  @override
  String get setupHostCapabilityMissing => 'இந்த சாதனத்தில் கிடைக்கவில்லை';

  @override
  String get setupChoiceRequired => 'தொடர ஒரு விருப்பத்தைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get setupRetry => 'மீண்டும் முயற்சி';

  @override
  String setupUseFallback(String mode) {
    return 'மாற்று $mode';
  }

  @override
  String get setupDone => 'முடிந்தது';

  @override
  String get setupClose => 'மூடு';

  @override
  String get setupPreferences => 'விருப்பங்கள்';

  @override
  String get setupCapabilities => 'திறன்கள்';

  @override
  String get setupActiveMode => 'தற்போதைய உள்நுழைவு முறை';

  @override
  String setupErrorCode(String code) {
    return 'பிழை குறியீடு: $code';
  }

  @override
  String get setupStoredSecretsNotice =>
      'கடவுச்சொற்கள் மற்றும் உள்நுழைவு விசைகள் நேரடியாக இந்த சாதனத்தில் பாதுகாப்பான சேமிப்பில் செல்லும் மற்றும் எளிய அமைப்புகள் கோப்புகளுக்கு ஒருபோதும் எழுதப்படாது.';

  @override
  String get setupRefresh => 'புதுப்பி';

  @override
  String get logsEmptyBody =>
      'புதுப்பிப்பு சரிபார்ப்புகள், பதிவிறக்கங்கள் மற்றும் ஒத்திசைவுகளின் செயல்பாடு இங்கே தோன்றும்.';

  @override
  String get logsUnavailable =>
      'இந்த இணைப்பில் செயல்பாட்டு பதிவுகள் கிடைக்கவில்லை.';

  @override
  String get logsRefresh => 'பதிவுகளை மீண்டும் ஏற்றவும்';

  @override
  String get logsTail => 'புதிய பதிவுகளை ஏற்றவும்';

  @override
  String get logsCopy => 'பதிவுகளை நகலெடுக்கவும்';

  @override
  String get logsClear => 'பதிவுகளை அழி';

  @override
  String get logsClearConfirmTitle => 'பதிவுகளை அழிக்கவா?';

  @override
  String get logsClearConfirmBody =>
      'இது நினைவகத்தில் சேமிக்கப்பட்ட அனைத்து பதிவு செய்திகளையும் நீக்குகிறது.';

  @override
  String get logsCancel => 'ரத்து செய்யவும்';

  @override
  String logsCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பதிவு செய்திகள்',
      one: '1 பதிவு செய்தி',
    );
    return 'சுத்தம் செய்யப்பட்டது $_temp0';
  }

  @override
  String logsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பதிவு செய்திகள்',
      one: '1 பதிவு செய்தி',
    );
    return 'நகலெடுக்கப்பட்டது $_temp0';
  }

  @override
  String get logsLevelAll => 'அனைத்தும்';

  @override
  String get logsLevelInfo => 'தகவல் & மேலே';

  @override
  String get logsLevelWarn => 'எச்சரிக்கைகள் மற்றும் பிழைகள்';

  @override
  String get logsLevelError => 'பிழைகள் மட்டும்';

  @override
  String get logsSearchHint =>
      'இலக்கு, செய்தி அல்லது புலங்களின் அடிப்படையில் வடிகட்டவும்';

  @override
  String logsStats(int buffered, int capacity) {
    return '$buffered இன் $capacity பஃபர் செய்யப்பட்ட';
  }

  @override
  String logsDropped(int count) {
    return 'கடைசி முறை பார்த்த பிறகு $count நீக்கப்பட்டன';
  }

  @override
  String get logsLoadFailed => 'பதிவுகளை ஏற்ற முடியவில்லை';

  @override
  String get logsRetry => 'மீண்டும் முயற்சி';

  @override
  String get logsNoMatch =>
      'தற்போதைய வடிகட்டிகளுடன் எந்த பதிவுகளும் பொருந்தவில்லை';

  @override
  String get filterMagisk => 'Magisk';

  @override
  String get magiskTrackedHeader => 'கண்காணிக்கப்பட்ட Magisk தொகுதிகள்';

  @override
  String get magiskInstalledHeader =>
      'நிறுவப்பட்ட மாட்யூல்கள் கண்காணிக்கப்படவில்லை';

  @override
  String get magiskNoTracked => 'கண்காணிக்கப்பட்ட Magisk மாட்யூல்கள் இல்லை.';

  @override
  String get magiskRefresh => 'நிறுவப்பட்ட தொகுதிகளை புதுப்பிக்கவும்';

  @override
  String get magiskUnavailableTitle => 'நிறுவப்பட்ட தொகுதிகள் கிடைக்கவில்லை';

  @override
  String get magiskUnavailableBody =>
      'நிறுவப்பட்ட Magisk/KernelSU/APatch மாட்யூல்கள் ரூட் செய்யப்பட்ட Android சாதனத்தில் மட்டுமே மாட்யூல் மேலாளருடன் பட்டியலிடப்பட முடியும். கண்காணிக்கப்பட்ட Magisk தொகுதிகள் இன்னும் மேலே காட்டப்பட்டுள்ளன.';

  @override
  String get magiskInstalledEmpty => 'Magisk தொகுதிகள் நிறுவப்படவில்லை.';

  @override
  String get magiskAllInstalledTracked =>
      'நிறுவப்பட்ட ஒவ்வொரு மாட்யூலும் ஏற்கனவே கண்காணிக்கப்பட்டுள்ளது.';

  @override
  String get magiskInstalledOnDevice => 'நிறுவப்பட்டது';

  @override
  String get magiskEnabled => 'இயக்கப்பட்டது';

  @override
  String get magiskDisabled => 'முடக்கப்பட்டது';

  @override
  String get magiskPendingReboot => 'மீள்தொடக்கம் நிலுவையில் உள்ளது';

  @override
  String get magiskRemoveMarked => 'அகற்றுவதற்காக குறிக்கப்பட்டுள்ளது';

  @override
  String get magiskNotTracked => 'கண்காணிக்கப்படவில்லை';

  @override
  String get trackingOptionsTitle => 'புதுப்பிப்பு விருப்பங்கள்';

  @override
  String get trackingUnavailable =>
      'இந்த இணைப்பில் புதுப்பிப்பு விருப்பங்கள் கிடைக்கவில்லை.';

  @override
  String get trackingLoadFailed => 'புதுப்பிப்பு விருப்பங்களை ஏற்ற முடியவில்லை';

  @override
  String get trackingNotTracked =>
      'இந்த செயலி கண்காணிக்கப்படவில்லை, எனவே இதற்கு எந்த புதுப்பிப்பு விருப்பங்களும் இல்லை.';

  @override
  String trackingSaveFailed(String error) {
    return 'சேமிக்க முடியவில்லை: $error';
  }

  @override
  String get trackingPinTitle => 'தற்போதைய பதிப்பை கைமுறையாக அமைக்கவும்';

  @override
  String get trackingPinBody =>
      'UpgradeAll இந்த செயலியின் நிறுவப்பட்ட பதிப்பை சரியாக படிக்க முடியாவிட்டால், இப்போது உள்ள பதிப்பை உள்ளிடவும். UpgradeAll புதுப்பிப்புகளைத் தேடும் போது அதனுடன் ஒப்பிடும். இது புதுப்பிப்புகளை நிறுத்தாது.';

  @override
  String get trackingPinLabel => 'தற்போதைய பதிப்பு';

  @override
  String get trackingPinSet => 'பதிப்பை சேமிக்கவும்';

  @override
  String get trackingPinClear => 'கண்டறியப்பட்ட பதிப்பைப் பயன்படுத்தவும்';

  @override
  String get trackingPinInvalid => 'இடைவெளிகள் இல்லாத பதிப்பை உள்ளிடவும்.';

  @override
  String get trackingEntryMissing =>
      'இந்த செயலி எங்கே கண்காணிக்கப்படுகிறது என்பதை கண்டுபிடிக்க முடியவில்லை.';

  @override
  String get trackingBetaTitle => 'பீட்டா பதிப்புகளை சேர்க்கவும்';

  @override
  String get trackingBetaBody =>
      'இந்தச் செயலியின் பீட்டா பதிப்புகளையும் புதுப்பிப்புகளாக வழங்கும்.';

  @override
  String get trackingPrereleaseTitle => 'முன்னோட்ட பதிப்புகளை சேர்க்கவும்';

  @override
  String get trackingPrereleaseBody =>
      'இந்த செயலியின் முன்னோட்ட (முன்-வெளியீடு) பதிப்புகளையும் வழங்கவும். பீட்டா மற்றும் முன்னோட்ட பதிப்புகள் தனித்தனியாக தேர்ந்தெடுக்கப்படுகின்றன.';

  @override
  String get trackingMaskTitle =>
      'இந்த செயலிக்கான புதுப்பிப்புகளை புறக்கணிக்கவும்';

  @override
  String get trackingMaskBody =>
      'இந்த செயலிக்காக புதுப்பிப்புகளை வழங்குவதை நிறுத்துங்கள். நீங்கள் இதை எப்போது வேண்டுமானாலும் மீண்டும் அணைக்கலாம்.';

  @override
  String get trackingMaskInherited =>
      'இந்த செயலியின் புதுப்பிப்புகள் பொதுவான விதி காரணமாக புறக்கணிக்கப்படுகின்றன. அதை உரை தொகுப்பியில் மாற்றவும்.';

  @override
  String get trackingTagsLabel => 'குறிச்சொற்கள்';

  @override
  String get trackingTagsHelp => 'குறிச்சொற்களை காமாக்களால் பிரிக்கவும்.';

  @override
  String get trackingNoteLabel => 'குறிப்பு';

  @override
  String get trackingSaveTagsNotes =>
      'குறிச்சொற்களை சேமிக்கவும் மற்றும் குறிப்பு செய்யவும்';

  @override
  String get trackingOpenInEditor => 'உரை தொகுப்பியை திறக்கவும்';

  @override
  String trackingAdvancedFile(String path) {
    return 'அமைப்புகள் $path கையால் தனிப்பயனாக்கப்பட்டன';
  }

  @override
  String get trackingAdvancedBody =>
      'கைமுறையாக திருத்தப்பட்ட அமைப்புகளுக்கு எளிய கட்டுப்பாடுகள் மறைக்கப்பட்டுள்ளன. அவற்றை உரை தொகுப்பியில் மாற்றவும்.';

  @override
  String get discoverTitle => 'செயலிகளைக் கண்டறிதல்';

  @override
  String get discoverReload => 'மீண்டும் ஏற்று';

  @override
  String get discoverSearchHint =>
      'உங்கள் மூலங்களிலிருந்து செயலிகளைத் தேடுங்கள்';

  @override
  String get discoverCategoryCoolapk => 'CoolApk';

  @override
  String get discoverTrack => 'கண்காணி';

  @override
  String get discoverUntrack => 'கண்காணிப்பை நிறுத்து';

  @override
  String get discoverTrackedBadge => 'கண்காணிக்கப்பட்டது';

  @override
  String discoverTracked(String name) {
    return 'இப்போது கண்காணிப்பு $name';
  }

  @override
  String discoverUntracked(String name) {
    return 'கண்காணிப்பு நிறுத்தப்பட்டது $name';
  }

  @override
  String discoverResultCount(int visible, int total) {
    return '$visible இன் $total செயலிகள்';
  }

  @override
  String get discoverNoMatches => 'எந்த செயலிகளும் பொருந்தவில்லை';

  @override
  String get discoverEmptyTitle =>
      'உங்கள் மூலங்களிலிருந்து இன்னும் எந்த செயலிகளும் இல்லை';

  @override
  String get discoverEmptyBody =>
      'அதன் செயலிகளை உலாவ அதிகாரப்பூர்வ செயலி மூலத்தைச் சேர்த்து ஒத்திசைக்கவும்.';

  @override
  String get discoverEmptyConfiguredBody =>
      'அதிகாரப்பூர்வ மூலம் அமைக்கப்பட்டுள்ளது, ஆனால் எந்த செயலிகளும் கண்டுபிடிக்கப்படவில்லை. அதை ஒத்திசைத்து, பிறகு மீண்டும் ஏற்றவும்.';

  @override
  String get discoverUnavailableTitle => 'மூலங்களை உலாவ முடியவில்லை';

  @override
  String get discoverUnavailableBody =>
      'இந்த இணைப்பு உங்கள் மூலங்களிலிருந்து பயன்பாடுகளை பட்டியலிட முடியாது.';

  @override
  String get discoverLoadFailed =>
      'உங்கள் மூலங்களிலிருந்து செயலிகளை ஏற்ற முடியவில்லை';

  @override
  String get discoverOfficialTitle => 'அதிகாரப்பூர்வ செயலி மூலம்';

  @override
  String get discoverOfficialBody =>
      'அதிகாரப்பூர்வ UpgradeAll செயலி மூலத்தை (DUpdateSystem/UpgradeAll-rules) சேர்த்து ஒத்திசைக்கவும்.';

  @override
  String get discoverOfficialConfigured => 'சேர்க்கப்பட்டது';

  @override
  String get discoverOfficialAdd => 'சேர்க்கவும் ஒத்திசைக்கவும்';

  @override
  String get discoverOfficialSync => 'ஒத்திசைவு';

  @override
  String discoverOfficialAdded(String alias) {
    return 'சேர்க்கப்பட்டது மற்றும் ஒத்திசைக்கப்பட்டது $alias';
  }

  @override
  String discoverOfficialSynced(String alias) {
    return 'ஒத்திசைக்கப்பட்டது $alias';
  }

  @override
  String discoverOfficialSyncFailed(String alias, String error) {
    return 'ஒத்திசைவு $alias தோல்வியடைந்தது: $error';
  }

  @override
  String get discoverRepoSynced => 'ஒத்திசைக்கப்பட்டது';

  @override
  String get discoverRepoNotSynced => 'ஒத்திசைக்கப்படவில்லை';

  @override
  String discoverRepoBranch(String branch) {
    return 'கிளை $branch';
  }

  @override
  String discoverRepoBranchMismatch(String actual, String expected) {
    return 'இந்த மூலம் $actual இல் உள்ளது, ஆனால் $expected ஐப் பின்பற்ற அமைக்கப்பட்டுள்ளது. மாற்ற ஒத்திசைக்கவும்.';
  }

  @override
  String discoverRepoPackageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count செயலிகள்',
      one: '1 செயலி',
    );
    return '$_temp0';
  }

  @override
  String discoverInvalidPackages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count செயலிகள் படிக்க முடியவில்லை',
      one: '1 செயலியை படிக்க முடியவில்லை',
    );
    return '$_temp0';
  }

  @override
  String get authorizePermission => 'அங்கீகரிக்கவும்';

  @override
  String get permissionNameNetwork => 'நெட்வொர்க் அணுகல்';

  @override
  String permissionNameNetworkHost(String host) {
    return 'நெட்வொர்க் அணுகல் $host';
  }

  @override
  String permissionNameSource(String source) {
    return '$source மூலத்தைப் பயன்படுத்துதல்';
  }

  @override
  String permissionNameBridge(String bridge) {
    return 'பயன்பாடு $bridge பாலம்';
  }

  @override
  String permissionNameOther(String id) {
    return 'அனுமதி $id';
  }

  @override
  String get permissionRequiredNetwork => 'நெட்வொர்க் அணுகல் அனுமதி தேவை';

  @override
  String permissionRequiredNamed(String names) {
    return 'அனுமதி தேவை: $names';
  }

  @override
  String get permissionRequiredGeneric => 'அனுமதி தேவை';

  @override
  String permissionRequiredTapToAuthorize(String summary) {
    return '$summary. அதைப் பார்த்து வழங்க “அனுமதி” என்பதைத் தட்டவும்.';
  }

  @override
  String get permissionRequiredDetailBody =>
      'விடுபட்ட அனுமதியை நீங்கள் வழங்கும் வரை இந்தத் தொகுப்பைச் சரிபார்க்க முடியாது. நீங்கள் உறுதிப்படுத்தும் வரை எதுவும் வழங்கப்படாது.';

  @override
  String get authorizeAttention => 'அங்கீகரிக்கவும்';

  @override
  String get summaryNeedsIntervention => 'நடவடிக்கை தேவை';

  @override
  String summaryNeedsAttentionBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count தொகுப்புகளுக்கு கவனம் தேவை',
      one: '1 தொகுப்புக்கு கவனம் தேவை',
    );
    return '$_temp0';
  }

  @override
  String get autogenPasteUrlQuickFill => 'விரைவு நிரப்ப URL ஐ ஒட்டவும்';

  @override
  String get autogenSupportedSources => 'இருந்து சேர்க்கவும்';

  @override
  String get autogenGithubSource => 'GitHub திட்டம்';

  @override
  String get autogenGitlabSource => 'GitLab திட்டம்';

  @override
  String get autogenCodebergSource => 'Codeberg திட்டம்';

  @override
  String get autogenGiteaSource => 'Gitea / Forgejo திட்டம்';

  @override
  String get autogenGitSource => 'Git களஞ்சியம் (குறிச்சொற்கள் / .zip)';

  @override
  String get autogenGitSourceBody =>
      'தொலைநிலை Git குறிச்சொற்களைக் கண்காணித்து மூலக் குறியீட்டை .zip காப்பகமாகப் பதிவிறக்கவும்';

  @override
  String get autogenGiteaHost => 'Gitea / Forgejo ஹோஸ்ட்';

  @override
  String get autogenGitRemoteUrl => 'தொலைநிலை Git URL';

  @override
  String get autogenGitRemoteUrlHelp =>
      'https://, http://, git://, ssh:// மற்றும் git@host:owner/repo.git ஆகியவற்றை ஆதரிக்கிறது';

  @override
  String get autogenGitSourceIdOptional =>
      'SSH சாவியை இணைப்பதற்கான மூல ஐடி (விருப்பமானது)';

  @override
  String get autogenGitIsolatedSshKeys =>
      'இந்த மூலத்திற்குத் தனிமைப்படுத்தப்பட்ட SSH சாவிகளை மட்டும் பயன்படுத்தவும்';

  @override
  String autogenForgeSourceBody(String forge) {
    return 'வெளியிடப்பட்ட ஆண்ட்ராய்டு செயலியை கண்காணிக்கவும் $forge வெளியீடுகள்';
  }

  @override
  String get autogenInstalledSourceTitle => 'இந்த சாதனத்தில் உள்ள செயலிகள்';

  @override
  String get autogenInstalledSourceBody =>
      'F-Droid செயலிகள் உட்பட, UpgradeAll புதுப்பித்து வைத்திருக்கக்கூடிய நிறுவப்பட்ட செயலிகளை கண்டறியவும்';

  @override
  String get autogenUrlLabel => 'திட்ட URL';

  @override
  String get autogenUrlNotMatched =>
      'இந்த URL GitHub அல்லது GitLab திட்டத்துடன் பொருந்தவில்லை';

  @override
  String autogenForgeFormDescription(String forge) {
    return 'நுழையுங்கள் $forge திட்டம் மற்றும் அதன் செயலியின் ஆண்ட்ராய்டு தொகுப்பு பெயர்.';
  }

  @override
  String get autogenPickInstalledApp => 'நிறுவப்பட்ட செயலியை தேர்ந்தெடுக்கவும்';

  @override
  String get autogenSearchInstalledApps =>
      'செயலி பெயர் அல்லது தொகுப்பின் மூலம் தேடவும்';

  @override
  String get autogenIncludeSystemApps => 'சிஸ்டம் செயலிகளை சேர்க்கவும்';

  @override
  String get autogenNoInstalledApps =>
      'நிறுவப்பட்ட செயலிகள் எதுவும் கிடைக்கவில்லை. நீங்கள் தொகுப்பின் பெயரை கைமுறையாக தட்டச்சு செய்யலாம்.';

  @override
  String autogenOwnerLabel(String forge) {
    return '$forge உரிமையாளர்';
  }

  @override
  String autogenRepositoryLabel(String forge) {
    return '$forge களஞ்சியம்';
  }

  @override
  String get autogenCheckRepository => 'சரி';

  @override
  String get autogenRepoChecking => 'சரிபார்க்கிறேன்...';

  @override
  String get autogenRepoExists => 'களஞ்சியம் உள்ளது';

  @override
  String get autogenRepoNotFound => 'களஞ்சியம் கண்டுபிடிக்கப்படவில்லை';

  @override
  String get autogenRepoCheckNeedsInput =>
      'முதலில் உரிமையாளர் மற்றும் களஞ்சியத்தை உள்ளிடவும்';

  @override
  String get autogenRepoCheckFailed => 'களஞ்சியத்தை சரிபார்க்க முடியவில்லை';

  @override
  String get autogenGitlabHost =>
      'GitLab ஹோஸ்ட் (விருப்பமானது, சுயமாக ஹோஸ்ட் செய்ய)';

  @override
  String get autogenDisplayNameOptional => 'காட்சி பெயர் (விருப்பமானது)';

  @override
  String get autogenPreview => 'முன்னோட்டம்';

  @override
  String get autogenInputIncomplete =>
      'உரிமையாளர், களஞ்சியம் மற்றும் ஆண்ட்ராய்டு தொகுப்பு பெயரை உள்ளிடவும்.';

  @override
  String autogenPreviewSummary(int candidates, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      candidates,
      locale: localeName,
      other: '$candidates சேர்க்க வேண்டிய செயலிகள்',
      one: 'சேர்க்க வேண்டிய 1 செயலி',
      zero: 'சேர்க்க புதிய செயலிகள் இல்லை',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: ' · $skipped சேர்க்கப்படவில்லை',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get backgroundLoading =>
      'பின்னணி சரிபார்ப்பு அமைப்புகளை ஏற்றுகிறது...';

  @override
  String get backgroundAndroidOnly =>
      'காலக்கெடுவாக பின்னணி சரிபார்ப்புகள் மற்றும் அறிவிப்புகள் ஆண்ட்ராய்டில் கிடைக்கின்றன.';

  @override
  String get backgroundInterval => 'இடைவெளியை சரிபார்க்கவும்';

  @override
  String backgroundEveryHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'ஒவ்வொரு $hours மணிநேரங்கள்',
      one: 'ஒவ்வொரு மணி நேரமும்',
    );
    return '$_temp0';
  }

  @override
  String get backgroundWifiOnly => 'Wi-Fi மட்டும்';

  @override
  String get backgroundWifiOnlyBody =>
      'அளவிடப்படாத நெட்வொர்க்குகளில் மட்டுமே பின்னணி சரிபார்ப்புகளை இயக்கவும்.';

  @override
  String get backgroundChargingOnly => 'சார்ஜ் செய்யும் போது மட்டுமே';

  @override
  String get backgroundNotify => 'புதுப்பிப்புகள் பற்றி அறிவிக்கவும்';

  @override
  String get backgroundNotifyBody =>
      'பின்னணி சரிபார்ப்பு புதுப்பிப்புகளை கண்டுபிடிக்கும் போது அறிவிப்பை காட்டவும்.';

  @override
  String get backgroundNotifications => 'அறிவிப்புகள்';

  @override
  String get backgroundNotificationsAllowed => 'அனுமதிக்கப்பட்டது';

  @override
  String get backgroundNotificationsBlocked => 'தடுக்கப்பட்டது';

  @override
  String get backgroundNotificationsAllowedBody =>
      'UpgradeAll புதுப்பிப்பு மற்றும் பதிவிறக்க அறிவிப்புகளை காட்ட முடியும்.';

  @override
  String get backgroundNotificationsBlockedBody =>
      'அறிவிப்புகள் தடைசெய்யப்பட்டுள்ளன. பின்னணி சரிபார்ப்புகள் இன்னும் இயங்குகின்றன, ஆனால் எந்த அறிவிப்பும் காட்டப்படவில்லை.';

  @override
  String get backgroundAllow => 'அனுமதிக்கவும்';

  @override
  String get backgroundWaiting => 'காத்திருக்கிறது...';

  @override
  String get backgroundRunNow => 'இப்போது சரிபார்க்கவும்';

  @override
  String get backgroundRunNowBody =>
      'பின்னணியில் ஒரு புதுப்பிப்பு சரிபார்ப்பை இயக்கவும்.';

  @override
  String get backgroundRunScheduled =>
      'பின்னணி சரிபார்ப்பு திட்டமிடப்பட்டுள்ளது. முடிவுகள் அறிவிப்பாக தோன்றும்.';

  @override
  String get backgroundRunUnavailable =>
      'இந்த தளத்தில் பின்னணி சரிபார்ப்புகள் கிடைக்கவில்லை.';

  @override
  String backgroundLastCheck(int updates, int checked) {
    String _temp0 = intl.Intl.pluralLogic(
      updates,
      locale: localeName,
      other: 'கடைசி சரிபார்ப்பு: $updates புதுப்பிப்புகள்',
      one: 'கடைசி சரிபார்ப்பு: 1 புதுப்பிப்பு',
      zero: 'கடைசி சரிபார்ப்பு: புதுப்பிப்புகள் இல்லை',
    );
    String _temp1 = intl.Intl.pluralLogic(
      checked,
      locale: localeName,
      other: '$checked செயலிகள்',
      one: '1 செயலி',
    );
    return '$_temp0 இல் $_temp1';
  }

  @override
  String backgroundLastCheckFailed(String error) {
    return 'கடைசி சரிபார்ப்பு தோல்வியடைந்தது: $error';
  }

  @override
  String get installMethodTitle => 'செயலிகளை எப்படி நிறுவுவது';

  @override
  String get installMethodSystem => 'கணினி நிறுவி';

  @override
  String get installMethodShizuku => 'Shizuku';

  @override
  String get installMethodRoot => 'Root';

  @override
  String get installMethodSystemBody =>
      'ஆண்ட்ராய்டு ஒவ்வொரு நிறுவலையும் உறுதிப்படுத்துமாறு கேட்கிறது.';

  @override
  String get installMethodShizukuBody =>
      'Shizuku செயலியைப் பயன்படுத்தி உறுதிப்படுத்த தட்டாமல் நிறுவுகிறது. வேர் தேவையில்லை.';

  @override
  String get installMethodRootBody =>
      'ரூட் அணுகலை பயன்படுத்தி அமைதியாக நிறுவுகிறது.';

  @override
  String get installShizukuNotReady =>
      'Shizuku தேர்ந்தெடுக்கப்பட்டது, ஆனால் அது இன்னும் தயாராக இல்லை.';

  @override
  String installShizukuNotReadyDetail(String detail) {
    return 'Shizuku தேர்ந்தெடுக்கப்பட்டது, ஆனால் அது இன்னும் தயாராக இல்லை: $detail';
  }

  @override
  String get installRootNotReady =>
      'ரூட் தேர்ந்தெடுக்கப்பட்டுள்ளது, ஆனால் ரூட் அணுகல் கிடைக்கவில்லை. ரூட் அணுகல் வழங்கப்படும் வரை நிறுவல்கள் தோல்வியடையும்.';

  @override
  String get installShizukuTitle => 'Shizuku';

  @override
  String get installRootTitle => 'ரூட் அணுகல்';

  @override
  String get installShizukuUnavailable =>
      'இந்த தளத்தில் Shizuku நிலை கிடைக்கவில்லை.';

  @override
  String get installGrant => 'வழங்கு';

  @override
  String get statusReady => 'தயார்';

  @override
  String get statusPermissionRequired => 'அனுமதி தேவை';

  @override
  String get statusPermissionDenied => 'அனுமதி மறுக்கப்பட்டது';

  @override
  String get statusNotRunning => 'இயங்கவில்லை';

  @override
  String get statusAvailableLabel => 'கிடைக்கும்';

  @override
  String get statusUnavailableLabel => 'கிடைக்கவில்லை';

  @override
  String get shizukuReady => 'Shizuku தயார்.';

  @override
  String get shizukuReadyRoot => 'Shizuku தயார் (Root உடன் இயங்குகிறது).';

  @override
  String get shizukuPermissionDenied =>
      'Shizuku அனுமதி மறுக்கப்பட்டது. Shizuku செயலியில் UpgradeAll-ஐ அனுமதிக்கவும்.';

  @override
  String get shizukuPermissionRequired =>
      'Shizuku இயங்குகிறது. Shizuku மூலம் நிறுவ UpgradeAll-க்கு அனுமதி வழங்கவும்.';

  @override
  String get shizukuNotRunning =>
      'Shizuku நிறுவப்பட்டுள்ளது ஆனால் இயங்கவில்லை. Shizuku-வை தொடங்கி மீண்டும் முயற்சி செய்.';

  @override
  String get shizukuNotInstalled => 'Shizuku நிறுவப்படவில்லை.';

  @override
  String get installAutoDelete =>
      'நிறுவிய பிறகு பதிவிறக்கப்பட்ட கோப்பை நீக்கவும்';

  @override
  String get installAutoDeleteBody =>
      'UpgradeAll தனது சொந்த பதிவிறக்க கேஷில் சேமித்த பதிவிறக்கப்பட்ட நிறுவல் கோப்புகள் மட்டுமே அகற்றப்படுகின்றன, அது வெற்றிகரமாக நிறுவப்பட்ட பிறகு மட்டுமே.';

  @override
  String get deviceEdit => 'சாதனத்தை திருத்தவும்';

  @override
  String get deviceEditAction => 'திருத்தம்';

  @override
  String get deviceViewPackages => 'செயலிகளைப் பார்க்கவும்';

  @override
  String get deviceAddressHelp =>
      'host:port, tcp://host:port அல்லது http(s)://host:port என உள்ளிடவும்';

  @override
  String get deviceTokenLabel => 'கடவுச்சொல்லை அணுகவும் (விருப்பமானது)';

  @override
  String get deviceTokenHelp =>
      'மற்ற சாதனத்திற்கு கடவுச்சொல் தேவைப்பட்டால் மட்டுமே தேவை. இந்த சாதனத்தில் பாதுகாப்பாக சேமிக்கப்பட்டுள்ளது.';

  @override
  String get deviceTestConnection => 'சோதனை இணைப்பு';

  @override
  String get deviceInvalidAddress =>
      'சரியான சாதன முகவரியை உள்ளிடவும், உதாரணமாக tcp://192.168.1.20:7420.';

  @override
  String get deviceNameRequired => 'சாதனத்தின் பெயரை உள்ளிடவும்.';

  @override
  String deviceConnectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கண்காணிக்கப்பட்ட செயலிகள்',
      one: '1 கண்காணிக்கப்பட்ட செயலி',
      zero: 'கண்காணிக்கப்படும் செயலிகள் இல்லை',
    );
    return 'இணைக்கப்பட்டது: $_temp0.';
  }

  @override
  String get discoverBrowse => 'மூலங்களிலிருந்து செயலிகளை உலாவவும்';

  @override
  String get discoverBrowseBody =>
      'நீங்கள் சேர்த்த மூலங்களில் செயலிகளை கண்டுபிடித்து அவற்றை கண்காணிக்கவும்.';

  @override
  String get setupPermissionsGranted => 'வழங்கப்பட்ட அனுமதிகள்';

  @override
  String setupPermissionsPending(int count) {
    return '$count அனுமதிகள் நிலுவையில் உள்ளன';
  }

  @override
  String deviceConnectedCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கண்காணிக்கப்பட்ட செயலிகள்',
      one: '1 கண்காணிக்கப்பட்ட செயலி',
      zero: 'கண்காணிக்கப்படும் செயலிகள் இல்லை',
    );
    return 'இணைக்கப்பட்டது · $_temp0';
  }

  @override
  String deviceUnreachable(String reason) {
    return 'இணைக்க முடியவில்லை: $reason';
  }

  @override
  String deviceUnreachableShort(String reason) {
    return 'இணைக்க முடியவில்லை · $reason';
  }

  @override
  String get deviceUnknownError => 'தெரியாத பிழை';

  @override
  String get deviceInvalidEndpointStatus => 'தவறான சாதன முகவரி.';

  @override
  String get deviceNotTested => 'இன்னும் சோதிக்கப்படவில்லை.';

  @override
  String get deviceNoPackages =>
      'இந்த சாதனத்தில் எந்த கண்காணிப்பு செயலிகளும் இல்லை.';

  @override
  String get close => 'மூடு';

  @override
  String get save => 'சேமிக்கவும்';

  @override
  String get backupLocalSection => 'கோப்புக்கு காப்புப்பிரதி எடுக்கவும்';

  @override
  String get backupLocalBody =>
      'உங்கள் அமைப்புகள், மூலங்கள், தனிப்பயன் ஸ்கிரிப்ட்கள் மற்றும் கண்காணிக்கப்பட்ட செயலிகளை சேமிக்கிறது. கடவுச்சொற்கள், உள்நுழைவு விசைகள் மற்றும் பிற ரகசியங்கள் இந்த சாதனத்தில் பாதுகாப்பான சேமிப்பில் வைக்கப்படுகின்றன மற்றும் உங்கள் பாதுகாப்புக்காக காப்புப்பிரதிகளில் வைக்கப்படவில்லை.';

  @override
  String get backupExport => 'காப்புப்பிரதி ஏற்றுமதி';

  @override
  String get backupRestoreFile => 'கோப்பிலிருந்து மீட்டமைக்கவும்';

  @override
  String get backupNeedsService =>
      'UpgradeAll சேவை இணைக்கப்படாததால் காப்புப்பிரதி கிடைக்கவில்லை.';

  @override
  String get restoreNeedsService =>
      'UpgradeAll சேவை இணைக்கப்படாததால் மீட்டமைப்பு கிடைக்கவில்லை.';

  @override
  String get backupNothingToSave => 'இன்னும் காப்பு எடுக்க எதுவும் இல்லை.';

  @override
  String backupReadFailed(String error) {
    return 'உங்கள் அமைப்புகளை படிக்க முடியவில்லை: $error';
  }

  @override
  String get backupExportCancelled => 'ஏற்றுமதி ரத்து செய்யப்பட்டது.';

  @override
  String get backupExportFailed => 'ஏற்றுமதி தோல்வியடைந்தது.';

  @override
  String backupTextTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கோப்புகள்',
      one: '1 கோப்பு',
    );
    return 'காப்புப்பிரதி ($_temp0)';
  }

  @override
  String get backupTextNote =>
      'கோப்பை தேர்வு செய்வது ஆண்ட்ராய்டில் மட்டுமே கிடைக்கும். இந்த காப்புப்பிரதி உரையை நகலெடுத்து பாதுகாப்பான இடத்தில் சேமிக்கவும்.';

  @override
  String get backupPasteTitle => 'காப்புப்பிரதி ஒட்டவும்';

  @override
  String get backupPasteHint =>
      'UpgradeAll காப்புப்பிரதி கோப்பின் உள்ளடக்கத்தை ஒட்டவும்';

  @override
  String get continueAction => 'தொடரவும்';

  @override
  String get restoreCancelled => 'மீட்டமைப்பு ரத்து செய்யப்பட்டது.';

  @override
  String get restoreOpenFailed => 'காப்புப்பிரதி கோப்பை திறக்க முடியவில்லை.';

  @override
  String get restoreConfirmTitle => 'காப்புப்பிரதியை மீட்டமைக்கலாமா?';

  @override
  String restoreConfirmBody(String source, int count, String created) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கோப்புகள்',
      one: '1 கோப்பு',
    );
    return '$source இல் $_temp0 உள்ளன$created.\n\nமீட்டமைத்தால் இந்தச் சாதனத்தில் பொருந்தும் அமைப்புகள் மாற்றப்படும். காப்புப்பிரதியில் இல்லாத அமைப்புகள் அப்படியே இருக்கும்.';
  }

  @override
  String restoreCreatedAt(String date) {
    return ' (உருவாக்கப்பட்டது $date)';
  }

  @override
  String get restoreAction => 'மீட்டமைக்கவும்';

  @override
  String get restoreSourceFile => 'காப்பு';

  @override
  String restoreSourceWebdav(String name) {
    return 'WebDAV காப்புப்பிரதி $name';
  }

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கோப்புகள்',
      one: '1 கோப்பு',
    );
    return 'மீட்டமைக்கப்பட்டது $_temp0.';
  }

  @override
  String restorePartial(int restored, int failed, String details) {
    String _temp0 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored கோப்புகள்',
      one: '1 கோப்பு',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed தோல்வியடைந்தது',
      one: '1 தோல்வியடைந்தது',
    );
    return 'மீட்டமைக்கப்பட்டது $_temp0, $_temp1: $details';
  }

  @override
  String get backupInvalidEmpty => 'கோப்பு காலியாக உள்ளது.';

  @override
  String get backupInvalidTooLarge => 'காப்புப்பிரதி கோப்பு மிகவும் பெரியது.';

  @override
  String get backupInvalidJson =>
      'இது செல்லுபடியாகும் UpgradeAll காப்புப்பிரதி அல்ல (கோப்பு சேதமடைந்துள்ளது அல்லது காப்புப்பிரதி இல்லை).';

  @override
  String get backupInvalidFormat =>
      'இது செல்லுபடியாகும் UpgradeAll காப்புப்பிரதி அல்ல.';

  @override
  String get backupInvalidNotBackup =>
      'இந்த கோப்பு UpgradeAll காப்புப்பிரதி அல்ல.';

  @override
  String backupInvalidVersion(String version) {
    return 'இந்தக் காப்புப்பிரதி UpgradeAll-இன் புதிய பதிப்பால் (பதிப்பு $version) உருவாக்கப்பட்டது. UpgradeAll-ஐப் புதுப்பித்து மீண்டும் முயற்சிக்கவும்.';
  }

  @override
  String get backupInvalidNoFiles => 'காப்புப்பிரதிக்கு கோப்பு பட்டியல் இல்லை.';

  @override
  String get backupInvalidBadEntry =>
      'காப்புப்பிரதி சேதமடைந்த உள்ளடக்கத்தை கொண்டுள்ளது.';

  @override
  String get backupInvalidEntryFields =>
      'காப்புப்பிரதியில் பாதை அல்லது உள்ளடக்கம் இல்லாத ஒரு பகுதி உள்ளது.';

  @override
  String backupInvalidPath(String path) {
    return 'காப்புப்பிரதியில் UpgradeAll அமைப்புகளுக்கு சொந்தமில்லாத ஒரு கோப்பு உள்ளது: $path';
  }

  @override
  String backupInvalidDuplicate(String path) {
    return 'காப்புப்பிரதி பட்டியல்கள் $path இருமுறை.';
  }

  @override
  String get backupInvalidEmptyFiles =>
      'காப்புப்பிரதியில் எந்த கோப்புகளும் இல்லை.';

  @override
  String get webdavSection => 'WebDAV (ஆன்லைன் சேமிப்பு)';

  @override
  String get webdavUnavailable =>
      'WebDAV காப்புப்பிரதி Android செயலியில் மட்டுமே கிடைக்கிறது.';

  @override
  String get webdavUrl => 'சேவையக முகவரி';

  @override
  String get webdavPath => 'சர்வரில் உள்ள கோப்புறை (விருப்பமானது)';

  @override
  String get webdavFilename => 'காப்புப்பிரதி கோப்பு பெயர்';

  @override
  String get webdavUsername => 'பயனர் பெயர் (விருப்பமானது)';

  @override
  String get webdavPassword => 'கடவுச்சொல் (விருப்பமானது)';

  @override
  String get webdavPasswordStored =>
      'இந்த சாதனத்தில் கடவுச்சொல் பாதுகாப்பாக சேமிக்கப்பட்டுள்ளது. அதை வைத்திருக்க காலியாக விடுங்கள்.';

  @override
  String get webdavPasswordNotStored =>
      'இந்த சாதனத்தில் பாதுகாப்பாக சேமிக்கப்பட்டுள்ளது.';

  @override
  String get webdavRemovePassword => 'சேமிக்கப்பட்ட கடவுச்சொல்லை அகற்றவும்';

  @override
  String get webdavUpload => 'WebDAV-க்கு காப்புப்பிரதி எடுக்கவும்';

  @override
  String get webdavRestore => 'WebDAV-இல் இருந்து மீட்டமைக்கவும்';

  @override
  String get webdavList => 'காப்புப்பிரதிகளை காட்டு';

  @override
  String get webdavSaved => 'WebDAV அமைப்புகள் சேமிக்கப்பட்டுள்ளன.';

  @override
  String get webdavPasswordRemoved =>
      'சேமிக்கப்பட்ட WebDAV கடவுச்சொல் நீக்கப்பட்டது.';

  @override
  String get webdavConnected => 'WebDAV சேவையகத்துடன் இணைக்கப்பட்டது.';

  @override
  String get webdavConnectFailed => 'WebDAV சேவையகத்துடன் இணைக்க முடியவில்லை.';

  @override
  String webdavUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கோப்புகள்',
      one: '1 கோப்பு',
    );
    return 'காப்புப்பிரதி பதிவேற்றப்பட்டது ($_temp0).';
  }

  @override
  String get webdavUploadFailed => 'WebDAV பதிவேற்றம் தோல்வியடைந்தது.';

  @override
  String get webdavDownloadFailed =>
      'WebDAV-இல் இருந்து காப்புப்பிரதியை பதிவிறக்கம் செய்ய முடியவில்லை.';

  @override
  String get webdavListFailed =>
      'WebDAV காப்புப்பிரதிகளை பட்டியலிட முடியவில்லை.';

  @override
  String get webdavNoBackups =>
      'WebDAV கோப்புறையில் எந்த காப்புப்பிரதிகளும் காணப்படவில்லை.';

  @override
  String webdavFoundBackups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count காப்புப்பிரதிகள் கண்டுபிடிக்கப்பட்டன. அதை மீட்டெடுக்க ஒன்றைத் தட்டவும்.',
      one: '1 காப்புப்பிரதி கண்டுபிடிக்கப்பட்டது. அதை மீட்டெடுக்க தட்டவும்.',
    );
    return '$_temp0';
  }

  @override
  String get configFileMakeConf => 'பொதுவான புதுப்பிப்பு அமைப்புகள்';

  @override
  String get configFileMakeConfBody =>
      'சேனல்கள், கூடுதல் விருப்பங்கள், கண்ணாடிகள் மற்றும் ப்ராக்ஸிகளை புதுப்பிக்கவும்';

  @override
  String get configFileMakeGlobals => 'இயல்புநிலை அமைப்புகள்';

  @override
  String get configFileMakeGlobalsBody =>
      'நீங்கள் ஒரு அமைப்பை மாற்றவில்லை என்றால் பயன்படுத்தப்படும் உள்ளமைக்கப்பட்ட இயல்புநிலைகள்';

  @override
  String get configFileMakeDefaults => 'இயல்புநிலை அமைப்புகள்';

  @override
  String get configFileMakeDefaultsBody =>
      'தேர்ந்தெடுக்கப்பட்ட இயல்புநிலை அமைப்புகளால் வழங்கப்படும் இயல்புநிலைகள்';

  @override
  String get configFileEnv => 'சூழல் அமைப்புகள்';

  @override
  String get configFileEnvBody =>
      'பதிவிறக்கங்கள் மற்றும் ஸ்கிரிப்ட்களுக்கு கூடுதல் அமைப்புகள் வழங்கப்படுகின்றன';

  @override
  String get configFileBashrc => 'ஸ்கிரிப்ட்களை நிறுவவும்';

  @override
  String get configFileBashrcBody =>
      'ஒரு செயலி தயாரிக்கப்படும் அல்லது நிறுவப்படும் போது இயங்கும் ஸ்கிரிப்ட்கள்';

  @override
  String get configFileEnvHook => 'ஒவ்வொரு செயலியின் சூழல் ஸ்கிரிப்ட்கள்';

  @override
  String get configFileEnvHookBody =>
      'குறிப்பிட்ட செயலிகளுக்கான அமைப்புகளை மாற்றும் ஸ்கிரிப்ட்கள்';

  @override
  String get configFilePostsync => 'பின்னர்-ஒத்திசைவு ஸ்கிரிப்ட்கள்';

  @override
  String get configFilePostsyncBody =>
      'மூலங்களுக்குப் பிறகு இயங்கும் ஸ்கிரிப்ட்கள் ஒத்திசைக்கப்படுகின்றன';

  @override
  String get configFileRepoPostsync =>
      'மூல-சார்ந்த பிந்தைய ஒத்திசைவு ஸ்கிரிப்ட்கள்';

  @override
  String get configFileRepoPostsyncBody =>
      'ஒரு மூலம் ஒத்திசைக்கப்பட்ட பிறகு இயங்கும் ஸ்கிரிப்ட்கள்';

  @override
  String get configFilePatch => 'பேட்ச்கள்';

  @override
  String get configFilePatchBody =>
      'நிறுவுவதற்கு முன் செயலிகளுக்கு தனிப்பயன் மாற்றங்கள் பயன்படுத்தப்படுகின்றன';

  @override
  String get configFilePackageMask => 'புறக்கணிக்கப்பட்ட செயலிகள்';

  @override
  String get configFilePackageMaskBody =>
      'புதுப்பிப்புகளை சரிபார்க்கும் போது தவிர்க்கப்படும் செயலிகள் மற்றும் பதிப்புகள்';

  @override
  String get configFilePackageUnmask => 'இனி புறக்கணிக்கப்படாத செயலிகள்';

  @override
  String get configFilePackageUnmaskBody =>
      'பொதுவான விதி அவற்றை புறக்கணித்தாலும் மீண்டும் புதுப்பிப்புகளை பெற வேண்டிய செயலிகள்';

  @override
  String get configFileAcceptKeywords =>
      'ஒவ்வொரு செயலியிலும் புதுப்பிப்பு சேனல்கள்';

  @override
  String get configFileAcceptKeywordsBody =>
      'ஒவ்வொரு செயலியும் எந்த வெளியீட்டு சேனல்களை ஏற்றுக்கொள்கிறது, உதாரணமாக பீட்டா பதிப்புகள்';

  @override
  String get configFilePackageUse => 'ஒவ்வொரு செயலியிலும் விருப்பங்கள்';

  @override
  String get configFilePackageUseBody =>
      'குறிப்பிட்ட செயலிகளுக்கு மட்டுமே பொருந்தும் விருப்பங்கள்';

  @override
  String get configFilePackageEnv => 'ஒவ்வொரு செயலியின் அமைப்புகள்';

  @override
  String get configFilePackageEnvBody =>
      'குறிப்பிட்ட செயலிகளுக்கு மட்டும் பயன்படுத்தப்படும் அமைப்புகள் கோப்புகள்';

  @override
  String get configFilePackageLicense => 'ஒவ்வொரு செயலியின் உரிமங்கள்';

  @override
  String get configFilePackageLicenseBody =>
      'குறிப்பிட்ட செயலிகளுக்கு எந்த உரிமங்கள் ஏற்றுக்கொள்ளப்படுகின்றன';

  @override
  String get configFileMirrors => 'கண்ணாடிகளை பதிவிறக்கம் செய்யவும்';

  @override
  String get configFileMirrorsBody => 'மாற்று பதிவிறக்க சேவையகங்கள்';

  @override
  String get configFileWorldBody => 'UpgradeAll செயலி புதுப்பித்ததாக இருக்கும்';

  @override
  String get configFileWorldSetsBody => 'கண்காணிக்கப்பட்ட செயலிகளின் குழுக்கள்';

  @override
  String configFileSet(String name) {
    return 'செயலி குழு: $name';
  }

  @override
  String get configFileSetBody => 'இந்த குழுவில் உள்ள செயலிகள்';

  @override
  String get configFileReposConf => 'செயலி மூலங்கள்';

  @override
  String get configFileReposConfBody =>
      'செயலி பட்டியல்கள் எங்கிருந்து பதிவிறக்கம் செய்யப்படுகின்றன';

  @override
  String get configFilePermissions => 'மூல அனுமதிகள்';

  @override
  String get configFilePermissionsBody =>
      'மூலங்கள் மற்றும் ஸ்கிரிப்ட்களுக்கு நீங்கள் அனுமதித்த அனுமதிகள் எவை';

  @override
  String get configFileOther => 'மற்ற அமைப்புகள் கோப்பு';

  @override
  String get configKeywordStable => 'நிலையான வெளியீடுகள்';

  @override
  String get configKeywordBeta => 'பீட்டா வெளியீடுகள்';

  @override
  String get configKeywordPrerelease => 'முன்னோட்ட வெளியீடுகள்';

  @override
  String get configKeywordAll => 'அனைத்து சேனல்கள்';

  @override
  String get configFeatureUserpriv =>
      'குறைந்த அனுமதிகளுடன் கட்டமைப்புகளை இயக்கவும்';

  @override
  String get configFeatureTest => 'கட்டும் போது செயலி சோதனைகளை இயக்கவும்';

  @override
  String get configFeatureUnknownWarn =>
      'அறியப்படாத விருப்பங்களைப் பற்றி எச்சரிக்கவும்';

  @override
  String get hookPhasePkgPretend => 'நிறுவலை சரிபார்ப்பதற்கு முன்';

  @override
  String get hookPhasePkgSetup => 'நிறுவலைத் தயாராகும் முன்';

  @override
  String get hookPhasePkgNofetch => 'பதிவிறக்கம் காணாமல் போனால்';

  @override
  String get hookPhaseSrcUnpack => 'பொருட்களை திறக்கும் போது';

  @override
  String get hookPhaseSrcPrepare => 'கோப்புகளைத் தயாரிக்கும் போது';

  @override
  String get hookPhaseSrcInstall => 'கோப்புகளை நிறுவும் போது';

  @override
  String get hookPhasePkgPreinst => 'நிறுவுவதற்கு முன்';

  @override
  String get hookPhasePkgPostinst => 'நிறுவிய உடனே';

  @override
  String get hookPhasePostsync => 'மூலங்களை ஒத்திசைத்த பிறகு';

  @override
  String get hookPhaseRepoPostsync => 'ஒரு மூலத்தை ஒத்திசைத்த பிறகு';

  @override
  String hookErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count பிழைகள்',
      one: '1 பிழை',
    );
    return '$_temp0';
  }

  @override
  String get diagSeverityError => 'பிழை';

  @override
  String get diagSeverityWarning => 'எச்சரிக்கை';

  @override
  String get diagSeverityInfo => 'தகவல்';

  @override
  String diagPosition(int line, int column) {
    return 'கோடு $line, நெடுவரிசை $column';
  }

  @override
  String get configMessageUnknown =>
      'UpgradeAll இந்த கோப்பில் ஒரு பிரச்சனையை அறிவித்தது.';

  @override
  String get cfgMsgConfigAcceptKeywordsDescription =>
      'எந்த வெளியீட்டு சேனல்களை ஏற்றுக்கொள்ள வேண்டும், உதாரணமாக நிலையான, பீட்டா அல்லது முன்னோட்ட பதிப்புகள்.';

  @override
  String get cfgMsgConfigAcceptLicenseDescription =>
      'எந்த உரிமங்கள் ஏற்றுக்கொள்ளப்படுகின்றன.';

  @override
  String get cfgMsgConfigDistdirDescription =>
      'பதிவிறக்கம் செய்யப்பட்ட கோப்புகள் சேமிக்கப்படும் கோப்புறை.';

  @override
  String get cfgMsgConfigEmergeDefaultOptsDescription =>
      'நிறுவும் போது பயன்படுத்தப்படும் இயல்புநிலை விருப்பங்கள்.';

  @override
  String get cfgMsgConfigFeaturesDescription =>
      'நிறுவல்கள் மற்றும் கட்டமைப்புகள் எப்படி இயங்குகின்றன என்பதை மாற்றும் கூடுதல் விருப்பங்கள்.';

  @override
  String get cfgMsgConfigFeaturesTestDescription =>
      'உருவாக்கும் போது செயலி சோதனைகளை இயக்கவும்.';

  @override
  String get cfgMsgConfigFeaturesUnknownFeaturesWarnDescription =>
      'ஒரு விருப்பம் அடையாளம் காணப்படாதபோது எச்சரிக்கவும்.';

  @override
  String get cfgMsgConfigFeaturesUserprivDescription =>
      'பாதுகாப்புக்காக வரையறுக்கப்பட்ட அனுமதிகளுடன் கட்டமைப்புகளை இயக்கவும்.';

  @override
  String get cfgMsgConfigGentooMirrorsDescription =>
      'பதிவிறக்கங்களுக்கு மாற்று சேவையகங்கள் பயன்படுத்தப்படுகின்றன.';

  @override
  String get cfgMsgConfigMakeoptsDescription =>
      'ஒரே நேரத்தில் எத்தனை வேலைகள் இயங்க முடியும்.';

  @override
  String get cfgMsgConfigNotesDescription =>
      'கண்காணிக்கப்பட்ட செயலியுடன் இணைக்கப்பட்ட தனிப்பட்ட குறிப்பு.';

  @override
  String get cfgMsgConfigPortageLogdirDescription =>
      'கட்டுமான பதிவுகள் சேமிக்கப்படும் கோப்புறை.';

  @override
  String get cfgMsgConfigPortageTmpdirDescription =>
      'தற்காலிக கோப்புகளை உருவாக்கும் போது பயன்படுத்தப்படும் கோப்புறை.';

  @override
  String get cfgMsgConfigReposConfPriorityDescription =>
      'மூலங்கள் ஒத்துப்போகும் போது, அதிக முன்னுரிமை கொண்டவர் வெற்றி பெறுவார்.';

  @override
  String get cfgMsgConfigReposConfSyncHooksOnlyOnChangeDescription =>
      'மூலம் உண்மையில் மாறிய பிறகு மட்டுமே பின்னர்-ஒத்திசைவு ஸ்கிரிப்ட்களை இயக்கவும்.';

  @override
  String get cfgMsgConfigTagsDescription =>
      'கண்காணிக்கப்பட்ட செயலிகளுக்கு நீங்கள் இணைக்கும் லேபிள்கள்.';

  @override
  String get cfgMsgConfigUseDescription =>
      'இயக்க அல்லது நிறுத்த விருப்ப அம்சங்கள்.';

  @override
  String get cfgMsgConfigUseOrderDescription =>
      'அம்ச அமைப்புகள் எந்த வரிசையில் பயன்படுத்தப்படுகின்றன என்பது.';

  @override
  String get cfgMsgHookApiEapplyUserDescription =>
      'உங்கள் பேட்ச்களை ஒரு செயலியில் பயன்படுத்துகிறது.';

  @override
  String get cfgMsgHookApiGetterBuiltinDescription =>
      'ஸ்கிரிப்ட்களுக்கான உள்ளமைக்கப்பட்ட உதவி செயல்பாடுகள்.';

  @override
  String get cfgMsgHookCtxAbortDescription =>
      'தற்போதைய செயல்பாட்டை நிறுத்துகிறது.';

  @override
  String get cfgMsgHookCtxHostHttpGetDescription =>
      'ஒரு வலை முகவரியிலிருந்து உள்ளடக்கத்தை பதிவிறக்கம் செய்கிறது.';

  @override
  String get cfgMsgHookCtxLogDescription =>
      'செயல்பாட்டு பதிவுக்கு ஒரு செய்தி எழுதுகிறது.';

  @override
  String get cfgMsgHookCtxWorkDirDescription =>
      'ஸ்கிரிப்ட் வேலை செய்யும் கோப்புறை.';

  @override
  String get cfgMsgHookDisabledMarkerDescription =>
      'ஒரு ஸ்கிரிப்ட் படி அணைக்கப்பட்டதாக குறிக்கிறது.';

  @override
  String get cfgMsgWorldPinVersionDescription =>
      'புதுப்பிப்புகளை ஒப்பிட நீங்கள் கைமுறையாக உள்ளிடும் பதிப்பு.';

  @override
  String get cfgMsgConfigDownloadAutoRetryMaxAttemptsDescription =>
      'தோல்வியடைந்த பதிவிறக்கம் எத்தனை முறை மீண்டும் முயற்சிக்கப்படுகிறது.';

  @override
  String get cfgMsgConfigDownloadResumeDescription =>
      'மீண்டும் தொடங்காமல், இடைநிறுத்தப்பட்ட பதிவிறக்கங்களை தொடரவும்.';

  @override
  String get cfgMsgConfigDownloadRetryBackoffMsDescription =>
      'தோல்வியடைந்த பதிவிறக்கத்தை மீண்டும் முயற்சிக்க எவ்வளவு நேரம் காத்திருக்க வேண்டும்.';

  @override
  String get cfgMsgConfigFetchcommandDescription =>
      'கோப்புகளை பதிவிறக்கம் செய்ய பயன்படுத்தப்படும் தனிப்பயன் கட்டளை.';

  @override
  String get cfgMsgConfigResumecommandDescription =>
      'இடையூறு செய்யப்பட்ட பதிவிறக்கங்களை தொடர தனிப்பயன் கட்டளை பயன்படுத்தப்படுகிறது.';

  @override
  String get cfgMsgConfigHttpProxyDescription =>
      'HTTP பதிவிறக்கங்களுக்கு பயன்படுத்தப்படும் ப்ராக்ஸி சர்வர்.';

  @override
  String get cfgMsgConfigHttpsProxyDescription =>
      'HTTPS பதிவிறக்கங்களுக்கு பயன்படுத்தப்படும் ப்ராக்ஸி சர்வர்.';

  @override
  String get cfgMsgConfigMirrorsDescription => 'மாற்று பதிவிறக்க சேவையகங்கள்.';

  @override
  String get cfgMsgConfigPackageAcceptKeywordsDescription =>
      'குறிப்பிட்ட செயலிகளுக்கான விடுவிப்பு சேனல்கள் ஏற்றுக்கொள்ளப்படுகின்றன.';

  @override
  String get cfgMsgConfigPackageEnvDescription =>
      'குறிப்பிட்ட செயலிகளுக்கான அமைப்புகள்.';

  @override
  String get cfgMsgConfigPackageLicenseDescription =>
      'குறிப்பிட்ட செயலிகளுக்கான உரிமங்கள் ஏற்றுக்கொள்ளப்படுகின்றன.';

  @override
  String get cfgMsgConfigPackageMaskDescription =>
      'புதுப்பிப்புகளை சரிபார்க்கும் போது புறக்கணிக்கப்படும் செயலிகள் மற்றும் பதிப்புகள்.';

  @override
  String get cfgMsgConfigPackageUnmaskDescription =>
      'மீண்டும் புதுப்பிப்புகளைப் பெறும் செயலிகள்.';

  @override
  String get cfgMsgConfigPackageUseDescription =>
      'குறிப்பிட்ட செயலிகளுக்கான விருப்பங்கள்.';

  @override
  String get cfgMsgConfigPermissionsDescription =>
      'மூலங்கள் மற்றும் ஸ்கிரிப்ட்களுக்கு அனுமதிக்கப்பட்ட அனுமதிகள்.';

  @override
  String get cfgMsgConfigReposConfDescription =>
      'செயலி UpgradeAll பதிவிறக்கங்களை எங்கிருந்து பெறுகிறது.';

  @override
  String get cfgMsgConfigReposConfAdvancedAttributesNote =>
      'இந்த மூலாதாரம் கூடுதல் அமைப்புகளை பயன்படுத்துகிறது, அவை உரையாக மட்டுமே திருத்தக்கூடியவை.';

  @override
  String get cfgMsgConfigReposConfBooleanDescription => 'ஆம்/இல்லை என்ற சூழல்.';

  @override
  String get cfgMsgConfigSetsDescription =>
      'கண்காணிக்கப்பட்ட செயலிகளின் பெயரிடப்பட்ட குழுக்கள்.';

  @override
  String get cfgMsgConfigWorldDescription =>
      'UpgradeAll செயலி புதுப்பிக்கப்பட்டு வருகிறது.';

  @override
  String get cfgMsgConfigWorldSetsDescription =>
      'கண்காணிக்கப்பட்ட செயலிகளின் குழுக்கள்.';

  @override
  String get cfgMsgConfigAdvanced => 'இந்த கோப்பு கையால் தனிப்பயனாக்கப்பட்டது.';

  @override
  String get cfgMsgConfigAdvancedMember =>
      'இந்த கோப்புறையில் உள்ள ஒரு கோப்பு கையால் தனிப்பயனாக்கப்பட்டது.';

  @override
  String get cfgMsgConfigAlwaysAdvancedHook =>
      'ஸ்கிரிப்ட்கள் எப்போதும் உரையாக திருத்தப்படுகின்றன.';

  @override
  String get cfgMsgConfigAlwaysAdvancedPatch =>
      'பேட்ச்கள் எப்போதும் உரையாக திருத்தப்படுகின்றன.';

  @override
  String get cfgMsgConfigConflict =>
      'இந்த கோப்பு வேறு இடத்தில் மாற்றப்பட்டது. சேமிப்பதற்கு முன் அதை மீண்டும் ஏற்றவும்.';

  @override
  String get cfgMsgConfigFeatureUnknown =>
      'இந்த விருப்பம் அங்கீகரிக்கப்படவில்லை.';

  @override
  String get cfgMsgConfigFeatureUserprivForced =>
      'குறைந்த அனுமதிகளுடன் கட்டமைப்புகளை இயக்குவது எப்போதும் இயங்கும்.';

  @override
  String get cfgMsgConfigFeaturesUserprivLocked =>
      'குறைந்த அனுமதிகளுடன் கட்டமைப்புகளை இயக்குவது எப்போதும் இயங்கும்.';

  @override
  String get cfgMsgConfigFormatVerificationFailed =>
      'கோப்பை பாதுகாப்பாக சுத்தம் செய்ய முடியவில்லை, எனவே மாற்றப்படவில்லை.';

  @override
  String get cfgMsgConfigInvalid => 'இந்த அமைப்பு செல்லுபடியாகாது.';

  @override
  String get cfgMsgConfigInvalidMakeopts =>
      '4 போன்ற பல இணை வேலைகளை உள்ளிடவும்.';

  @override
  String get cfgMsgConfigInvalidParams => 'கோரிக்கை செல்லுபடியாகவில்லை.';

  @override
  String get cfgMsgConfigInvalidPath => 'இந்த கோப்பு இடம் செல்லுபடியாகாது.';

  @override
  String get cfgMsgConfigInvalidValueType =>
      'இந்த மதிப்புக்கு தவறான வகை உள்ளது.';

  @override
  String get cfgMsgConfigIoError => 'கோப்பை படிக்கவோ எழுதவோ முடியவில்லை.';

  @override
  String get cfgMsgConfigLuaDisabled =>
      'ஸ்கிரிப்ட் அமைப்புகள் அணைக்கப்பட்டுள்ளன.';

  @override
  String get cfgMsgConfigMakeoptsNoTruncate =>
      'ஸ்லைடர் அதிகபட்சத்திற்கு மேல் மதிப்பு அப்படியே இருக்கும்.';

  @override
  String get cfgMsgConfigMissingPackageEnv =>
      'ஒரு செயலி பயன்படுத்தும் அமைப்புகள் கோப்பு காணாமல் போயுள்ளது.';

  @override
  String get cfgMsgConfigPackageEnvUnreadable =>
      'ஒரு செயலி பயன்படுத்தும் அமைப்புகள் கோப்பை படிக்க முடியவில்லை.';

  @override
  String get cfgMsgConfigParseError =>
      'கோப்பில் புரிந்துகொள்ள முடியாத உரை உள்ளது.';

  @override
  String get cfgMsgConfigReadonlyFile => 'இந்த கோப்பை மாற்ற முடியாது.';

  @override
  String get cfgMsgConfigReadonlyVariable => 'இந்த அமைப்பை மாற்ற முடியாது.';

  @override
  String get cfgMsgConfigSymlinkRejected =>
      'மற்ற கோப்புகளுக்கான இணைப்புகள் இங்கே அனுமதிக்கப்படவில்லை.';

  @override
  String get cfgMsgConfigSyntaxError =>
      'இந்த கோப்பில் ஒரு எழுத்து பிழை உள்ளது.';

  @override
  String get cfgMsgConfigTextStateInvalid =>
      'இந்த பட்டியலில் படிக்க முடியாத ஏதோ ஒன்று உள்ளது.';

  @override
  String get cfgMsgConfigUnexpectedAssignment =>
      'இங்கே எதிர்பாராத ஒரு சூழல் உள்ளது.';

  @override
  String get cfgMsgConfigUnexpectedExpression =>
      'இங்கே எதிர்பாராத உள்ளடக்கம் உள்ளது.';

  @override
  String get cfgMsgConfigUnexpectedFileKind =>
      'இந்த கோப்பு எதிர்பார்க்கப்படும் வகை அல்ல.';

  @override
  String get cfgMsgConfigUnexpectedSemicolon =>
      'இங்கே எதிர்பாராத ஒரு செமிகோலன் உள்ளது.';

  @override
  String get cfgMsgConfigUnexpectedStatement =>
      'இங்கே எதிர்பாராத ஒரு வழிகாட்டல் உள்ளது.';

  @override
  String get cfgMsgConfigUnexpectedTarget =>
      'இந்த பொருள் எதிர்பாராத ஒன்றை குறிக்கிறது.';

  @override
  String get cfgMsgConfigUnknownReposConfAttribute =>
      'இந்த மூல அமைப்பு அங்கீகாரம் பெறவில்லை.';

  @override
  String get cfgMsgConfigUnknownVariable =>
      'இந்த அமைப்பு அங்கீகாரம் பெறவில்லை.';

  @override
  String get cfgMsgConfigUnsupportedPath => 'இந்த கோப்பு ஆதரிக்கப்படவில்லை.';

  @override
  String get diagPermissionNetwork =>
      'இந்த செயலிக்கு புதுப்பிப்புகளை சரிபார்க்க இணைய அணுகல் தேவை. அதன் மூலத்திற்கு நெட்வொர்க் அணுகலை அனுமதிக்கவும்.';

  @override
  String get diagPermissionGeneric =>
      'இந்த செயலிக்கு இன்னும் வழங்கப்படாத அனுமதி தேவை.';

  @override
  String get diagSourceNotFound =>
      'புதுப்பிப்பு மூலத்தால் இந்த செயலியை கண்டுபிடிக்க முடியவில்லை.';

  @override
  String get diagSourceHttpError =>
      'புதுப்பிப்பு மூலத்தை அணுக முடியவில்லை அல்லது பிழையை திருப்பி வழங்கியது.';

  @override
  String get diagGeneric =>
      'UpgradeAll இந்த செயலியை சரிபார்க்கும்போது ஒரு பிரச்சனையை கவனித்தது.';

  @override
  String get channelStable => 'ஸ்டேபிள்';

  @override
  String get channelBeta => 'பீட்டா';

  @override
  String get channelPrerelease => 'முன்னோட்டம்';

  @override
  String get severityCritical => 'மிக முக்கியம்';

  @override
  String get severityHigh => 'உயர்';

  @override
  String get severityMedium => 'நடுத்தர';

  @override
  String get severityLow => 'குறைவு';

  @override
  String get logLevelTrace => 'தடம்';

  @override
  String get logLevelDebug => 'பிழைத்திருத்தல்';

  @override
  String get logLevelInfo => 'தகவல்';

  @override
  String get logLevelWarn => 'எச்சரிக்கவும்';

  @override
  String get logLevelError => 'பிழை';

  @override
  String get autogenTitle => 'செயலிகளை தானாக சேர்க்கவும்';

  @override
  String get autogenPreviewInstalled => 'இந்த சாதனத்தில் செயலிகளை கண்டறியவும்';

  @override
  String get autogenRefreshFdroid => 'F-Droid பட்டியலை புதுப்பிக்கவும்';

  @override
  String get autogenPreviewFdroid => 'F-Droid உடன் பொருத்து';

  @override
  String get autogenBridgeUnavailable =>
      'இந்த இணைப்பில் தானாக செயலிகளைச் சேர்ப்பது கிடைக்காது.';

  @override
  String get autogenWorking => 'வேலை செய்கிறது...';

  @override
  String autogenFdroidStatus(String source, int apps, int releases) {
    return 'F-Droid செயலி பட்டியல் ($source): $apps செயலிகள், $releases பதிப்புகள்';
  }

  @override
  String autogenCacheKey(String key) {
    return 'சேமிக்கப்பட்ட பட்டியல்: $key';
  }

  @override
  String autogenScanStats(int seen, int returned, int system, int self) {
    return 'சரிபார்க்கப்பட்டது $seen செயலிகள், பாதுகாக்கப்பட்டவை $returned, தவிர்க்கப்பட்டது $system சிஸ்டம் செயலிகள் மற்றும் UpgradeAll தானே ($self)';
  }

  @override
  String get autogenCandidates => 'சேர்க்கலாம்';

  @override
  String get autogenSkipped => 'தவிர்க்கப்பட்டது';

  @override
  String get autogenDiagnostics => 'பிரச்சனைகள்';

  @override
  String get autogenGithubSection => 'GitHub களஞ்சியத்திலிருந்து உருவாக்கவும்';

  @override
  String get autogenGithubOwner => 'GitHub உரிமையாளர்';

  @override
  String get autogenGithubRepo => 'GitHub களஞ்சியம்';

  @override
  String get autogenAndroidPackage => 'ஆண்ட்ராய்டு தொகுப்பு பெயர்';

  @override
  String get autogenDisplayName => 'காட்சி பெயர் (விருப்பமானது)';

  @override
  String get autogenPreviewGithub => 'GitHub செயலியை முன்னோட்டம் காணவும்';

  @override
  String get autogenGithubIncomplete =>
      'உரிமையாளர், களஞ்சியம் மற்றும் ஆண்ட்ராய்டு தொகுப்பு பெயரை நிரப்பவும்.';

  @override
  String get autogenFailed => 'செயலிகளைச் சேர்க்க முடியவில்லை.';

  @override
  String get autogenConfirmTitle => 'இந்த செயலிகளைச் சேர்க்கலாமா?';

  @override
  String autogenTargetRepo(String repo) {
    return 'சேமிக்கப்பட்டது: $repo';
  }

  @override
  String get apply => 'சேர்க்கவும்';

  @override
  String get setupInstalledTitle => 'நிறுவப்பட்ட செயலிகளை அமைக்கவும்';

  @override
  String setupPreviewUnavailable(String error) {
    return 'நிறுவப்பட்ட செயலிகளின் பட்டியலை ஏற்ற முடியவில்லை: $error';
  }

  @override
  String setupApplyFailed(String error) {
    return 'உங்கள் தேர்வை சேமிக்க முடியவில்லை: $error';
  }

  @override
  String get setupInstalledFallback => 'இந்த சாதனத்தில் நிறுவப்பட்டது';

  @override
  String get setupTrackSelected =>
      'தேர்ந்தெடுக்கப்பட்ட செயலிகளை கண்காணிக்கவும்';

  @override
  String get setupApplying => 'சேமித்தல்...';

  @override
  String get migrationTitle => 'பழைய பதிப்பிலிருந்து இறக்குமதி செய்யவும்';

  @override
  String get migrationFailed => 'பழைய பதிப்பிலிருந்து இறக்குமதி தோல்வியடைந்தது';

  @override
  String get migrationPreparing => 'பழைய செயலி தரவுத்தளத்தை தயாரித்தல்';

  @override
  String get migrationNoDatabase => 'பழைய பதிப்பு தரவு எதுவும் கிடைக்கவில்லை';

  @override
  String get migrationAlreadyDone =>
      'பழைய பதிப்பு ஏற்கனவே இறக்குமதி செய்யப்பட்டிருந்தது';

  @override
  String migrationImported(int count) {
    return 'பாரம்பரிய இடமாற்றம் இறக்குமதி செய்யப்பட்டது $count பதிவுகள்';
  }

  @override
  String migrationTrackedAfter(int count) {
    return '$count இறக்குமதிக்குப் பிறகு கண்காணிக்கப்பட்ட செயலிகள்';
  }

  @override
  String migrationMissingDefinition(String id) {
    return 'பயன்பாட்டு தகவல் எதுவும் கிடைக்கவில்லை $id';
  }

  @override
  String get migrationStart => 'இறக்குமதியை துவங்கு';

  @override
  String get migrationRunning => 'இறக்குமதி செய்கிறது...';

  @override
  String get migrationBridgeUnavailable =>
      'பழைய பதிப்பிலிருந்து இறக்குமதி செய்வது இந்த இணைப்பில் கிடைக்கவில்லை.';

  @override
  String get migrationReady =>
      'UpgradeAll 0.x இல் நீங்கள் கண்காணித்த செயலிகளை கொண்டு வாருங்கள்.';

  @override
  String get migrationReports => 'இறக்குமதி முடிவுகள்';

  @override
  String migrationReportImported(String message, int count) {
    return '$message • இறக்குமதி செய்யப்பட்டது $count';
  }

  @override
  String migrationWarning(String message) {
    return 'குறிப்பு: $message';
  }

  @override
  String get taskInstallAndroidOnly =>
      'நிறுவல் Android செயலியில் மட்டுமே கிடைக்கிறது.';

  @override
  String get taskInstalling => 'நிறுவல்...';

  @override
  String get taskChooseSaveLocation =>
      'எங்கே சேமிக்க வேண்டும் என்பதைத் தேர்ந்தெடுக்கவும்...';

  @override
  String get taskOpening => 'திறப்பு...';

  @override
  String get taskMoreInstallOptions => 'மேலும் நிறுவல் விருப்பங்கள்';

  @override
  String get taskSaveTo => 'சேமிக்கவும்...';

  @override
  String get taskOpenWith => 'மற்றொரு செயலியுடன் திறக்கவும்';

  @override
  String get taskWorking => 'வேலை செய்கிறது...';

  @override
  String get taskInstall => 'நிறுவவும்';

  @override
  String get taskSaved => 'தேர்ந்தெடுக்கப்பட்ட இடத்தில் சேமிக்கப்பட்டது.';

  @override
  String get taskModuleInstalled =>
      'மாட்யூல் நிறுவப்பட்டது. அதைச் செயல்படுத்த உங்கள் சாதனத்தை மறுதொடக்கம் செய்யவும்.';

  @override
  String get taskInstalled => 'வெற்றிகரமாக நிறுவப்பட்டது.';

  @override
  String get taskOpened => 'மற்றொரு செயலியுடன் திறக்கப்பட்டது.';

  @override
  String get taskSaveCancelled => 'சேமிப்பு ரத்து செய்யப்பட்டது.';

  @override
  String get taskInstallCancelled => 'நிறுவல் ரத்து செய்யப்பட்டது.';

  @override
  String get taskSaveFailed => 'சேமிப்பு தோல்வியடைந்தது';

  @override
  String get taskOpenFailed => 'திறப்பு தோல்வியடைந்தது';

  @override
  String get taskInstallFailed => 'நிறுவல் தோல்வியடைந்தது';

  @override
  String taskFailureDetail(String prefix, String detail) {
    return '$prefix: $detail';
  }

  @override
  String get show => 'காட்சி';

  @override
  String get hide => 'மறை';

  @override
  String get serverUnreachable =>
      'சேவையகத்தை அணுக முடியவில்லை. இணைப்பை சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get errorDetailHidden => 'தயவுசெய்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get autogenSkipDuplicate => 'இந்த செயலி பலமுறை பட்டியலிடப்பட்டது.';

  @override
  String get discoverInvalidReason =>
      'இந்த செயலியின் தகவலை படிக்க முடியவில்லை.';

  @override
  String get setupCapCheckUpdates => 'புதுப்பிப்புகளை சரிபார்க்கவும்';

  @override
  String get setupCapDownload => 'பதிவிறக்கம் செய்யவும்';

  @override
  String get setupCapDownloadFree => 'இலவச செயலிகளை பதிவிறக்கவும்';

  @override
  String get setupCapDownloadPaid => 'பணம் செலுத்தும் செயலிகளை பதிவிறக்கவும்';

  @override
  String get setupCapVersionHistory => 'முந்தைய பதிப்புகளைப் பார்க்கவும்';

  @override
  String get setupCapHigherRateLimit => 'குறைந்த கோரிக்கை வரம்புகள்';

  @override
  String get setupCapPrivateProjects => 'தனியார் திட்டங்களை அணுகவும்';

  @override
  String get setupCapInstalledVersion => 'நிறுவப்பட்ட பதிப்பை படியுங்கள்';

  @override
  String get setupCapInstallModule => 'மாட்யூல்களை நிறுவவும்';

  @override
  String get setupModeAnonymous => 'உள்நுழையாமல்';

  @override
  String get setupModeAccount => 'கணக்குடன் உள்நுழைந்தது';

  @override
  String get setupModeToken => 'அணுகல் விசை';

  @override
  String get setupModeCookie => 'உலாவி உள்நுழைவு';

  @override
  String get setupModeWebLogin => 'வலை உள்நுழைவு';

  @override
  String get setupModeDispenser => 'பகிரப்பட்ட உள்நுழைவு சேவை';

  @override
  String get setupModeRoot => 'ரூட் அணுகலைப் பயன்படுத்துகிறது';

  @override
  String get setupModeFallback => 'மாற்று உள்நுழைவு';

  @override
  String get setupPrefDispenserUrl => 'பகிரப்பட்ட உள்நுழைவு சேவை முகவரி';

  @override
  String get autogenSourceCache => 'சேமிக்கப்பட்ட நகல்';

  @override
  String get autogenSourceRefreshed => 'இப்போதுதான் புதுப்பிக்கப்பட்டது';

  @override
  String get autogenSourceStale => 'பழைய சேமிக்கப்பட்ட நகல்';

  @override
  String get diagNotCheckedYet => 'இன்னும் சரிபார்க்கப்படவில்லை';

  @override
  String get summaryNoTrackedApps =>
      'இன்னும் எந்த செயலிகளும் கண்காணிக்கப்படவில்லை';

  @override
  String get diagnosticDetails => 'விவரங்கள்';

  @override
  String get diagnosticCopyDetails => 'விவரங்களை நகலெடுக்கவும்';

  @override
  String get backupTitle => 'காப்புப்பிரதி மற்றும் மீட்டமைப்பு';

  @override
  String get backupEntryBody =>
      'உங்கள் அமைப்புகள் மற்றும் கண்காணிக்கப்பட்ட செயலிகளை ஒரு கோப்பு அல்லது WebDAV சேவையகத்தில் சேமிக்கவும் அல்லது மீட்டமைக்கவும்';

  @override
  String get permissionsTitle => 'அனுமதிகள்';

  @override
  String permissionsSummaryPending(int count) {
    return '$count உங்கள் அனுமதிக்காக காத்திருக்கிறது';
  }

  @override
  String permissionsSummaryAllGranted(int count) {
    return 'அனைத்தும் $count அனுமதிக்கப்பட்ட';
  }

  @override
  String get permissionsSummaryNone => 'எதற்கும் ஒப்புதல் தேவையில்லை';

  @override
  String get permissionsIntro =>
      'மூலங்கள் மற்றும் செயலி ஸ்கிரிப்ட்கள் நெட்வொர்க்கை பயன்படுத்துவதற்கு முன் அல்லது இயக்குவதற்கு முன் கேட்கின்றன. நீங்கள் நம்பும் விஷயங்களை மட்டுமே அனுமதிக்கவும்.';

  @override
  String get permissionsScriptsSection => 'செயலி ஸ்கிரிப்ட்கள்';

  @override
  String get permissionsSourcesSection => 'மூலங்கள்';

  @override
  String get permissionAllowNetworkBody =>
      'செயலிகளுக்குள் உள்ள புதுப்பிப்பு ஸ்கிரிப்ட்கள் இணையத்திற்கு செல்ல அனுமதிக்கிறது. அது இல்லாமல், அந்த செயலிகள் புதிய பதிப்புகளை சரிபார்க்க முடியாது.';

  @override
  String permissionConnectHost(String host) {
    return 'இணைக்கவும் $host';
  }

  @override
  String permissionUseSource(String name) {
    return '$name மூலத்தைப் பயன்படுத்தவும்';
  }

  @override
  String permissionInstallPackage(String package) {
    return 'நிறுவவும் $package';
  }

  @override
  String get permissionHookPostsync =>
      'ஒத்திசைவு செய்த பிறகு ஸ்கிரிப்ட்களை இயக்கவும்';

  @override
  String get permissionHookRepoPostsync =>
      'ஒத்திசைவு செய்த பிறகு களஞ்சிய ஸ்கிரிப்ட்களை இயக்கவும்';

  @override
  String permissionBridge(String name) {
    return '$name இணைப்பைப் பயன்படுத்தவும்';
  }

  @override
  String get permissionGrantAction => 'அனுமதிக்கவும்';

  @override
  String get permissionsEmpty => 'எந்த அனுமதிகளும் கோரப்படவில்லை.';

  @override
  String devicesCount(int count) {
    return '$count சாதனங்கள்';
  }

  @override
  String get settingsBackgroundNotifications => 'பின்னணி மற்றும் அறிவிப்புகள்';

  @override
  String get settingsInstallation => 'நிறுவல்';

  @override
  String backgroundSummaryEvery(String state, int hours) {
    return '$state · ஒவ்வொரு $hours h';
  }

  @override
  String get backgroundSummaryOn => 'ஆன்';

  @override
  String get backgroundSummaryOff => 'ஆஃப்';

  @override
  String get backgroundSummaryAndroidOnly => 'ஆண்ட்ராய்டில் கிடைக்கிறது';

  @override
  String get installerSystemName => 'கணினி நிறுவி';

  @override
  String get installerShizukuName => 'Shizuku';

  @override
  String get installerRootName => 'Root';

  @override
  String get permissionBannerGranted => 'இணைய அணுகல் அனுமதிக்கப்பட்டது';

  @override
  String get permissionBannerManage => 'அனுமதிகளை நிர்வகிக்க தட்டவும்';

  @override
  String get errorGeneric =>
      'ஏதோ தவறு நடந்தது. தயவுசெய்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String errorRepositoryNotSynced(String repo) {
    return 'களஞ்சியம் $repo இன்னும் ஒத்திசைக்கப்படவில்லை. செயலிகளைக் கண்டறிதல்-இல் ஒத்திசைத்து, மீண்டும் முயற்சிக்கவும்.';
  }

  @override
  String get errorRepositoryNotSyncedUnknown =>
      'ஒரு களஞ்சியம் இன்னும் ஒத்திசைக்கப்படவில்லை. செயலிகளைக் கண்டறிதல்-இல் ஒத்திசைத்து, மீண்டும் முயற்சிக்கவும்.';

  @override
  String get errorRepoSyncGitUnavailable =>
      'இந்த சாதனத்தில் Git கிடைக்காததால் களஞ்சியத்தை பதிவிறக்கம் செய்ய முடியவில்லை.';

  @override
  String get errorNetworkFailed =>
      'நெட்வொர்க்கை அணுக முடியவில்லை. இணைப்பை சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get errorGithubRateLimited =>
      'GitHub API விகித வரம்பு எட்டப்பட்டது. Sources இல் GitHub டோக்கனைச் சேர்க்கவும் அல்லது பின்னர் மீண்டும் முயற்சிக்கவும்.';

  @override
  String get errorSourceAuthRequired =>
      'புதுப்பிப்பு மூலத்திற்கு அங்கீகாரம் தேவை. அதன் கணக்கு அல்லது டோக்கனை Sources இல் சரிபார்க்கவும்.';

  @override
  String get errorInvalidProxy =>
      'அமைக்கப்பட்ட HTTP ப்ராக்ஸி URL செல்லுபடியாகாது. உங்கள் ப்ராக்ஸி அமைப்புகளைச் சரிபார்க்கவும்.';

  @override
  String get errorTlsFailed =>
      'பாதுகாப்பான இணைப்பு (TLS/சான்றிதழ்) தோல்வியடைந்தது. உங்கள் நெட்வொர்க், சிஸ்டம் கடிகாரம் அல்லது TLS அமைப்புகளை சரிபார்க்கவும்.';

  @override
  String discoverSyncFailedBanner(String alias, String error) {
    return 'ஒத்திசைக்க முடியவில்லை $alias. $error';
  }

  @override
  String get discoverSyncFailedUnknown =>
      'ஒத்திசைவு முடிவடையவில்லை, எனவே எந்த செயலிகளும் பதிவிறக்கம் செய்யப்படவில்லை. மீண்டும் முயற்சி செய்.';

  @override
  String get autogenApply => 'பட்டியலிடப்பட்ட அனைத்து செயலிகளையும் சேர்க்கவும்';

  @override
  String autogenApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count செயலிகள் சேர்க்கப்பட்டுள்ளன',
      one: '1 செயலி சேர்க்கப்பட்டது',
    );
    return '$_temp0';
  }

  @override
  String get autogenPackagesToWrite => 'சேர்க்க வேண்டிய செயலிகள்:';

  @override
  String get autogenApplyAction => 'சேர்க்கவும்';

  @override
  String autogenSkipCovered(String repo) {
    return 'ஏற்கனவே வழங்கப்பட்டது $repo. நீங்கள் அந்த செயலியை கண்காணிக்கலாம்.';
  }

  @override
  String get autogenSkipCoveredUnknown =>
      'ஏற்கனவே மற்றொரு மூலத்தால் வழங்கப்பட்டுள்ளது. நீங்கள் அந்த செயலியை கண்காணிக்கலாம்.';

  @override
  String get autogenSkipOther => 'தவிர்க்கப்பட்டது';

  @override
  String get autogenOpenExisting => 'திற';

  @override
  String get autogenTrackFailed =>
      'இந்த செயலியை கண்காணிக்க முடியவில்லை. மீண்டும் முயற்சிக்கவும்.';

  @override
  String get fdroidRefreshNeedsPermission =>
      'F-Droid பட்டியலை புதுப்பிக்க F-Droid பயன்படுத்தி f-droid.org-க்கு இணைக்க அனுமதி தேவை.';

  @override
  String get autogenCandidatesTitle => 'நீங்கள் சேர்க்கக்கூடிய செயலிகள்';

  @override
  String get webSignInTitle => 'UpgradeAll-இல் உள்நுழையவும்';

  @override
  String get webSignInBody =>
      'இந்தச் சேவையகத்தில் அமைக்கப்பட்ட அணுகல் டோக்கனை உள்ளிடவும்.';

  @override
  String get webSignInTokenLabel => 'அணுகல் டோக்கன்';

  @override
  String get webSignInTokenHint => 'உங்கள் சர்வர் டோக்கனை ஒட்டவும்';

  @override
  String get webSignInTokenRequired =>
      'தயவுசெய்து சேவையக அணுகல் டோக்கனை உள்ளிடவும்.';

  @override
  String get webSignInAction => 'உள்நுழையவும்';

  @override
  String get webSignOutAction => 'வெளியேறவும்';

  @override
  String get statusUnknown => 'தெரியவில்லை';

  @override
  String get statusUnknownLine => 'நிறுவப்பட்ட பதிப்பு தெரியவில்லை';

  @override
  String unknownStatusWithLatestLine(String latest) {
    return 'சமீபத்தியது $latest · நிறுவப்பட்ட பதிப்பு தெரியவில்லை';
  }

  @override
  String get sectionStatusUnknown => 'நிலை தெரியவில்லை';

  @override
  String statusUnknownSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count தொகுப்புகளுக்கு தெரியாத நிலை உள்ளது',
      one: '1 தொகுப்புக்கு தெரியாத நிலை உள்ளது',
    );
    return '$_temp0';
  }

  @override
  String get webStaleDataTitle => 'சேமிக்கப்பட்ட தரவை காட்டுதல்';

  @override
  String webStaleDataBody(String error) {
    return 'சேவையகத்திலிருந்து புதுப்பிக்க முடியவில்லை. மீண்டும் முயற்சிக்க தட்டவும். $error';
  }

  @override
  String get webRetryAction => 'மீண்டும் முயற்சி';

  @override
  String get webSignInUnauthorized =>
      'அந்த டோக்கன் ஏற்றுக்கொள்ளப்படவில்லை. சர்வரில் உள்ள அணுகல் டோக்கன் செட்டை சரிபார்க்கவும்.';

  @override
  String get webSignInForbidden =>
      'இந்த சேவையகம் உங்கள் நெட்வொர்க் முகவரியிலிருந்து இணைப்புகளை அனுமதிக்காது.';

  @override
  String get backupConfirmTitle => 'காப்புப்பிரதியை மீட்டமைக்கலாமா?';

  @override
  String backupConfirmBody(String source, int count, String created) {
    return '$source இல் $count கோப்புகள் உள்ளன$created.\n\nமீட்டமைத்தால் இந்தச் சாதனத்தில் பொருந்தும் அமைப்புக் கோப்புகள் மேலெழுதப்படும். காப்புப்பிரதியில் இல்லாத கோப்புகள் அப்படியே இருக்கும்.';
  }

  @override
  String backupConfirmCreated(String date) {
    return ' (உருவாக்கப்பட்டது $date)';
  }

  @override
  String backupConfirmLocalRecipes(int count) {
    return 'உள்ளூர் அல்லது உருவாக்கப்பட்ட தொகுப்பு கோப்புகள்: $count';
  }

  @override
  String get backupConfirmScriptsWarning =>
      'எச்சரிக்கை: இந்த காப்புப்பிரதியில் UpgradeAll-இல் இயங்கக்கூடிய ஸ்கிரிப்ட்கள் உள்ளன:';

  @override
  String backupConfirmPermissions(int count) {
    return 'இந்த காப்புப்பிரதியில் அனுமதி வழங்கல்கள் ($count):';
  }

  @override
  String get backupConfirmRestorePermissions =>
      'மேலும், இந்த அனுமதி வழங்கல்களை மீட்டமைக்கவும்';

  @override
  String get backupCancel => 'ரத்து செய்யவும்';

  @override
  String get backupRestoreAction => 'மீட்டமைக்கவும்';

  @override
  String get backupSourceDefault => 'காப்பு';

  @override
  String backupWarningsTitle(int count) {
    return 'குறிப்புகள் ($count):';
  }

  @override
  String backupRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கோப்புகள்',
      one: '1 கோப்பு',
    );
    return 'மீட்டமைக்கப்பட்டது $_temp0.';
  }

  @override
  String backupRestoredSkipped(int count, String skipped) {
    return 'மீட்டமைக்கப்பட்டது $count கோப்புகள். தவிர்க்கப்பட்டது: $skipped.';
  }

  @override
  String backupSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count கோப்புகள்',
      one: '1 கோப்பு',
    );
    return 'காப்புப்பிரதி சேமிக்கப்பட்டது ($_temp0).';
  }

  @override
  String backupTooLarge(int limit) {
    return 'காப்புப்பிரதி சேமிக்க அல்லது மீட்டெடுக்க முடியாத அளவுக்கு பெரியது (வரம்பு $limit MB).';
  }

  @override
  String get backupPermissionsNotRestored =>
      'அனுமதி வழங்கல்கள் மீட்டமைக்கப்படவில்லை. இந்த சாதனத்தில் உங்கள் தற்போதைய அனுமதிகள் பாதுகாக்கப்பட்டன.';

  @override
  String get backupFilePermissions => 'அனுமதி வழங்கல்கள்';

  @override
  String get backupFileSources => 'செயலி மூல அமைப்புகள்';

  @override
  String get backupFileTrackedApps => 'கண்காணிக்கப்பட்ட செயலிகள்';

  @override
  String backupWarningItem(String file, String message) {
    return '$file: $message';
  }

  @override
  String get backupKeptCredentials =>
      'இந்தச் சாதனத்தில் ஏற்கனவே சேமிக்கப்பட்ட உள்நுழைவு விவரங்கள் அப்படியே வைக்கப்பட்டன.';

  @override
  String get backupRemovedCredentials =>
      'காப்புப்பிரதிகளில் ரகசியங்கள் இல்லாததால் உள்நுழைவு அங்கீகாரங்கள் நீக்கப்பட்டன. மீட்டமைத்த பிறகு அவற்றை மீண்டும் உள்ளிட வேண்டியிருக்கலாம்.';

  @override
  String get backupPossibleSecret =>
      'இந்த கோப்பில் ஒரு ரகசிய அணுகல் டோக்கன் இருக்கலாம். காப்புப்பிரதியை தனிப்பட்டதாக வைத்திருங்கள் மற்றும் டோக்கனை பாதுகாப்பான சேமிப்புக்கு நகர்த்தவும்.';

  @override
  String get backupPortableSources =>
      'ஒரு செயலி மூலத்தின் சேமிக்கப்பட்ட இடத்தை சரிசெய்து, இந்த காப்புப்பிரதி மற்றொரு சாதனத்தில் பயன்படுத்தப்படலாம்.';

  @override
  String get backupSkippedLink =>
      'இந்த இணைப்பு மற்றொரு கோப்பு அல்லது கோப்புறைக்கு காப்புப்பிரதி எடுக்கப்படவில்லை.';

  @override
  String get backupSkippedBinary =>
      'இந்த கோப்பு உரை கோப்பு அல்லாததால் காப்புப்பிரதி எடுக்கப்படவில்லை.';

  @override
  String get backupWarningUnknown =>
      'இந்த காப்புப்பிரதியில் ஒரு பிரச்சனை இருந்தது. உங்கள் காப்புப்பிரதி மற்றும் மீட்டமைக்கப்பட்ட அமைப்புகளை சரிபார்க்கவும்.';

  @override
  String get backupUnknownDate => 'தெரியாத தேதி';

  @override
  String backupDateTime(String date, String time) {
    return '$date, $time';
  }

  @override
  String get backupListSeparator => ', ';

  @override
  String get backupSentenceSeparator => ' ';

  @override
  String get taskInstallUnverifiedTitle =>
      'சரிபார்க்கப்படாத நிறுவலை உறுதிப்படுத்தவும்';

  @override
  String get taskInstallUnverifiedBody =>
      'இந்த APK-க்கு வெளியிடப்பட்ட checksum எதுவும் இல்லை, மேலும் அது HTTPS-இல் பதிவிறக்கம் செய்யப்பட்டதாக சரிபார்க்கப்படவில்லை. மூலத்தை நம்பினால் மட்டுமே தொடரவும்.';

  @override
  String get taskInstallUnverifiedConfirm => 'எப்படியும் நிறுவுங்கள்';

  @override
  String get taskInstallErrorUnverifiedConfirmationRequired =>
      'இந்த APK-க்கு checksum இல்லை மற்றும் HTTPS மூலம் சரிபார்க்கப்படவில்லை என்பதால் உறுதிப்படுத்தல் தேவை.';

  @override
  String get taskInstallErrorPlanMissing =>
      'இந்த பதிவிறக்கத்தை நேரடியாக நிறுவ முடியாது. \"மற்றொரு செயலியுடன் திறக்கவும்\" அல்லது \"சேமிக்கவும்...\" என்பதைப் பயன்படுத்தவும்.';

  @override
  String get taskInstallErrorSha256Mismatch =>
      'பதிவிறக்கம் செய்யப்பட்ட கோப்பு சரிபார்ப்பில் தோல்வியடைந்தது. தயவுசெய்து அதை மீண்டும் பதிவிறக்கவும்.';

  @override
  String get taskInstallErrorArtifactMissing =>
      'பதிவிறக்கம் செய்யப்பட்ட கோப்பு இனி கிடைக்காது. தயவுசெய்து அதை மீண்டும் பதிவிறக்கவும்.';

  @override
  String get taskInstallErrorArtifactChanged =>
      'பதிவிறக்கம் செய்யப்பட்ட கோப்பு பதிவிறக்கம் செய்யப்பட்ட பிறகு மாற்றப்பட்டது. தயவுசெய்து அதை மீண்டும் பதிவிறக்கவும்.';

  @override
  String get taskInstallErrorTaskNotReady =>
      'இந்த பதிவிறக்கம் இனி நிறுவலுக்காக காத்திருக்கவில்லை.';

  @override
  String get taskInstallErrorPermissionRequired =>
      'கணினி அமைப்புகளில் அறியப்படாத செயலிகளை நிறுவ UpgradeAll அனுமதிக்கவும், பின்னர் மீண்டும் முயற்சிக்கவும்.';

  @override
  String get taskInstallErrorPackageMismatch =>
      'இந்த APK கண்காணிக்கப்பட்ட செயலியின் தொகுப்பு பெயருடன் பொருந்தவில்லை மற்றும் தடைசெய்யப்பட்டது.';

  @override
  String get taskInstallErrorInvalidArtifact =>
      'பதிவிறக்கம் செய்யப்பட்ட கோப்பு செல்லுபடியாகும் APK தொகுப்பு அல்ல.';

  @override
  String get taskInstallErrorNoHandler =>
      'இந்த சாதனத்தில் உள்ள எந்த செயலியும் இந்த கோப்பை திறக்க முடியாது.';

  @override
  String get taskInstallErrorRootUnavailable =>
      'ரூட் அணுகல் கிடைக்கவில்லை. அமைப்புகளில் வேறு நிறுவுநரை தேர்ந்தெடுக்கவும்.';

  @override
  String get taskInstallErrorShizukuUnavailable =>
      'Shizuku கிடைக்கவில்லை அல்லது அனுமதிக்கப்படவில்லை. Shizuku-வைத் திறக்கவும் அல்லது அமைப்புகளில் வேறு நிறுவுநரைத் தேர்ந்தெடுக்கவும்.';

  @override
  String get taskOpenWithoutPlanTitle => 'வேறு ஒரு செயலியுடன் திறக்கலாமா?';

  @override
  String get taskOpenWithoutPlanBody =>
      'UpgradeAll இந்த கோப்பை நேரடியாக நிறுவ முடியாது. நீங்கள் வேறு செயலியில் திறக்க முயற்சிக்கலாம். மூலத்தை நம்பினால் மட்டுமே தொடரவும்.';

  @override
  String get taskOpenWithoutPlanConfirm => 'மற்றொரு செயலியுடன் திறக்கவும்';

  @override
  String get taskOpenCancelled => 'திறப்பு ரத்து செய்யப்பட்டது.';

  @override
  String get taskInstallPermissionTitle =>
      'UpgradeAll செயலிகளை நிறுவ அனுமதிக்கவும்';

  @override
  String get taskInstallPermissionBody =>
      'UpgradeAll செயலிகளை நிறுவுவதற்கு முன் ஆண்ட்ராய்டுக்கு உங்கள் அனுமதி தேவை. அமைப்புகளை திறந்து \"இந்த மூலத்திலிருந்து அனுமதி\" இயக்கவும். நீங்கள் திரும்பி வந்தபோது, நிறுவல் தொடரும்.';

  @override
  String get taskInstallOpenPermissionSettings => 'அமைப்புகளைத் திறக்கவும்';

  @override
  String get taskInstallPermissionStillDenied =>
      'UpgradeAll இன்னும் செயலிகளை நிறுவ அனுமதிக்கப்படவில்லை. அமைப்புகளை மீண்டும் திறக்கவோ அல்லது கோப்பை சேமிக்கவோ முடியும்.';

  @override
  String get taskInstallPermissionSettingsFailed =>
      'Android அமைப்புகளை திறக்க முடியவில்லை. கணினி அமைப்புகளில் அறியப்படாத செயலிகளை நிறுவ UpgradeAll அனுமதிக்கவும், பின்னர் மீண்டும் முயற்சிக்கவும்.';

  @override
  String get setupReviewPermissions => 'அனுமதிகளை மதிப்பாய்வு செய்யவும்';

  @override
  String get downloadAction => 'பதிவிறக்கம் செய்யவும்';

  @override
  String updateCheckReadyToDownload(String version) {
    return 'சமீபத்திய பதிப்பு $version பதிவிறக்கம் செய்ய தயாராக உள்ளது';
  }

  @override
  String get updateCheckDownloadReady =>
      'ஒரு புதுப்பிப்பு பதிவிறக்கம் செய்ய தயாராக உள்ளது';

  @override
  String get updateCheckUpToDate => 'ஏற்கனவே புதுப்பிக்கப்பட்டது';

  @override
  String get updateCheckNoCandidates =>
      'பதிவிறக்கக்கூடிய பதிப்பு எதுவும் கிடைக்கவில்லை';

  @override
  String permissionsRequiredCount(int count) {
    return '$count தேவையான அனுமதிகள்';
  }

  @override
  String get submittedTask => 'உங்கள் பணிகளுக்கு சேர்க்கப்பட்டது.';

  @override
  String get permissionsGranted => 'அனுமதிகள் அனுமதிக்கப்படுகின்றன';

  @override
  String updateChecksFailed(int failed, int total, String detail) {
    return 'சரிபார்க்க முடியவில்லை $failed இன் $total செயலிகள். $detail';
  }

  @override
  String get installAvailability => 'நிறுவுவதற்கான பிற வழிகள்';

  @override
  String get httpTimeoutTitle => 'கோரிக்கை கால முடிவு';

  @override
  String get httpTimeoutBody =>
      'ஒரு ஆதாரம் பதிலளிக்க எவ்வளவு நேரம் காத்திருக்க வேண்டும். மெதுவான இணைப்பில் 60 விநாடிகள் முயற்சிக்கவும்.';

  @override
  String get httpTimeoutUnit => 's';

  @override
  String get httpTimeoutInvalid => 'குறைந்தது 1';

  @override
  String httpTimeoutSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get sourcesAccess => 'அனுமதிகள் மற்றும் சாதனங்கள்';

  @override
  String get webdavSaveFailed => 'WebDAV அமைப்புகளை சேமிக்க முடியவில்லை.';

  @override
  String get webSignInUnreachable =>
      'சர்வரை அணுக முடியவில்லை. அது இயங்குகிறதா என்று சரிபார்த்து மீண்டும் முயற்சிக்கவும்.';

  @override
  String get autogenPasteUrlBody =>
      'GitHub அல்லது GitLab இணைப்பிலிருந்து படிவத்தை நிரப்பவும்';

  @override
  String get addPackageUnknownBody =>
      'இணைப்பை சரிபார்க்கவும், அல்லது செயலியை கீழே வேறு முறையில் சேர்க்கவும்.';

  @override
  String get settingsNetworkTls => 'சர்வர், நெட்வொர்க் & TLS';

  @override
  String get settingsNetworkTlsBody =>
      'சான்றிதழ் நம்பிக்கை ஆர்டர், தனிப்பயன் CA சான்றிதழ்கள் மற்றும் உள்ளூர் RPC சேவையகம்';

  @override
  String get networkTlsTitle => 'சர்வர், நெட்வொர்க் & TLS';

  @override
  String get tlsSectionTitle => 'TLS & சான்றிதழ்கள்';

  @override
  String get tlsPriorityTitle => 'சான்றிதழ் நம்பிக்கை உத்தரவு';

  @override
  String get tlsPriorityBody =>
      'முதலில் இயக்க முறைமை சான்றிதழ்களை (தனியார் CA உட்பட) நம்ப வேண்டுமா அல்லது உள்ளமைக்கப்பட்ட ரூட் சான்றிதழ்களை தேர்ந்தெடுக்கவும்.';

  @override
  String get tlsPrioritySystem => 'முதலில் அமைப்பு';

  @override
  String get tlsPriorityBuiltin => 'முதலில் உள்ளமைக்கப்பட்டது';

  @override
  String get tlsExtraCaTitle => 'தனிப்பயன் CA சான்றிதழ்கள்';

  @override
  String get tlsExtraCaBody =>
      'HTTPS கோரிக்கைகளுக்கு நம்பகமான PEM அல்லது DER சான்றிதழ் கோப்பு பாதைகளைச் சேர்க்கவும்.';

  @override
  String get tlsExtraCaEmpty => 'தனிப்பயன் CA சான்றிதழ்கள் அமைக்கப்படவில்லை.';

  @override
  String get tlsExtraCaAdd => 'சான்றிதழ் பாதையைச் சேர்க்கவும்';

  @override
  String get tlsExtraCaAddTitle => 'தனிப்பயன் CA சான்றிதழைச் சேர்க்கவும்';

  @override
  String get tlsExtraCaPathLabel => 'சான்றிதழ் கோப்பு பாதை';

  @override
  String get tlsExtraCaPathHint => 'எ.கா. /etc/ssl/certs/my-ca.pem';

  @override
  String get tlsExtraCaPathInvalid =>
      'செல்லுபடியாகும் சான்றிதழ் கோப்பு பாதையை உள்ளிடவும்.';

  @override
  String get tlsSaveAction => 'TLS அமைப்புகளை சேமிக்கவும்';

  @override
  String get tlsSaved => 'TLS அமைப்புகள் சேமிக்கப்பட்டுள்ளன.';

  @override
  String get serverSectionTitle => 'உள்ளூர் RPC சர்வர்';

  @override
  String get serverUnavailableNote =>
      'உள்ளூர் RPC சர்வர் கட்டுப்பாடுகள் உள்ளூர் getter instance-க்கு எதிராக இயங்கும் போது மட்டுமே கிடைக்கும்.';

  @override
  String serverStatusRunning(String address) {
    return 'தொடர்கிறது $address';
  }

  @override
  String get serverStatusStopped => 'நிறுத்தப்பட்டது';

  @override
  String get serverStartAction => 'தொடக்கம்';

  @override
  String get serverStopAction => 'நிறுத்து';

  @override
  String get serverExposeTitle => 'உள்ளூர் நெட்வொர்க்கில் வெளிப்படுத்தவும்';

  @override
  String get serverExposeBody =>
      'localhost மட்டும் அல்ல, அனைத்து நெட்வொர்க் இடைமுகங்களிலும் (0.0.0.0) கேட்கவும்.';

  @override
  String get serverAdvancedToggle => 'மேம்பட்ட முகவரி மற்றும் டோக்கன்';

  @override
  String get serverBindLabel => 'பிணைப்பு முகவரி (விருப்பமானது)';

  @override
  String get serverBindHint => '127.0.0.1:7420 அல்லது 0.0.0.0:7420';

  @override
  String get serverBindInvalid =>
      'செல்லுபடியாகும் host:port முகவரியை உள்ளிடவும் (உதாரணமாக 127.0.0.1:7420 அல்லது [::1]:7420).';

  @override
  String get serverTokenLabel => 'பகிரப்பட்ட அங்கீகார டோக்கன் (விருப்பமானது)';

  @override
  String get serverTokenHint => 'தற்போதைய டோக்கனை வைத்திருக்க காலியாக விடவும்';

  @override
  String get serverTokenConfigured =>
      'பகிரப்பட்ட அங்கீகார டோக்கன் அமைக்கப்பட்டுள்ளது.';

  @override
  String get serverTokenClear => 'தெளிவான டோக்கன்';

  @override
  String get serverAllowlistTitle => 'IP அனுமதி பட்டியலால் கட்டுப்படுத்தவும்';

  @override
  String get serverAllowlistBody =>
      'பட்டியலிடப்பட்ட IP முகவரிகள் அல்லது CIDR வரம்புகளிலிருந்து மட்டுமே RPC இணைப்புகளை ஏற்கவும்.';

  @override
  String get serverAllowlistEmpty =>
      'இன்னும் அனுமதிக்கப்பட்ட IPகள் சேர்க்கப்படவில்லை.';

  @override
  String get serverAllowlistAdd => 'IP அல்லது subnet சேர்க்கவும்';

  @override
  String get serverAllowlistAddTitle =>
      'அனுமதிக்கப்பட்ட IP அல்லது CIDR ஐ சேர்க்கவும்';

  @override
  String get serverAllowlistInputLabel => 'IP முகவரி அல்லது CIDR';

  @override
  String get serverAllowlistInputHint => '192.168.1.0/24 அல்லது 10.0.0.5';

  @override
  String get serverAllowlistInvalid =>
      'செல்லுபடியாகும் IPv4/IPv6 முகவரி அல்லது CIDR வரம்பை உள்ளிடவும்.';

  @override
  String get serverSaveAction => 'சேவையக அமைப்புகளை சேமிக்கவும்';

  @override
  String get serverSaved => 'சேவையக அமைப்புகள் சேமிக்கப்பட்டுள்ளன.';

  @override
  String get serverSavedRestartNote =>
      'சேவையக அமைப்புகள் சேமிக்கப்பட்டுள்ளன. மாற்றங்களைப் பயன்படுத்த சர்வரை மீண்டும் துவக்கவும்.';

  @override
  String get backupConfirmPreferences =>
      'செயலி விருப்பங்கள் (தீம், மொழி, டைம்அவுட்) அடங்கும். கடவுச்சொற்கள் மற்றும் டோக்கன்கள் ஒருபோதும் சேர்க்கப்படவில்லை.';

  @override
  String get backupReplaceModeTitle => 'தற்போதைய கட்டமைப்பை மாற்றவும்';

  @override
  String get backupReplaceModeBody =>
      'இந்த காப்புப்பிரதியில் இல்லாத உள்ளூர் கட்டமைப்பு கோப்புகளை நீக்குகிறது. பாதுகாப்பாக இணைக்க விடு.';

  @override
  String get backupReplaceConfirmTitle => 'தற்போதைய கட்டமைப்பை மாற்றலாமா?';

  @override
  String get backupReplaceConfirmBody =>
      'இது காப்புப்பிரதியில் இல்லாத உள்ளூர் கட்டமைப்பு கோப்புகளை நீக்கும். கடவுச்சொற்கள் மற்றும் டோக்கன்கள் பாதிக்கப்படாது. தொடர்வதா?';

  @override
  String get backupReplaceConfirmAction => 'மாற்றி மீட்டமைக்கவும்';

  @override
  String backupRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'நீக்கப்பட்டது $count கூடுதல் கோப்புகள்.',
      one: '1 கூடுதல் கோப்பு நீக்கப்பட்டது.',
    );
    return '$_temp0';
  }

  @override
  String get backupPreferencesRestored =>
      'செயலி விருப்பங்கள் மீட்டமைக்கப்பட்டுள்ளன.';

  @override
  String get webdavDesktopPasswordNote =>
      'டெஸ்க்டாப்பில், WebDAV கடவுச்சொல் இந்த அமர்வுக்காக நினைவகத்தில் வைக்கப்படுகிறது மற்றும் காப்புப்பிரதிகளில் ஒருபோதும் சேர்க்கப்படாது.';

  @override
  String get backupConfirmOtherPermission => 'மற்ற அனுமதி';

  @override
  String get readyToInstall => 'நிறுவ தயாராக உள்ளது';

  @override
  String get abiMismatchTitle => 'தொகுப்பின் கட்டமைப்பு பொருந்தவில்லை';

  @override
  String abiMismatchAndroid(String abi, String abis) {
    return 'இந்த UpgradeAll தொகுப்பில் இந்தச் சாதனத்தின் கட்டமைப்புக்கான getter நூலகம் இல்லை. சாதனக் கட்டமைப்பு: $abi (ஆதரிக்கப்படுபவை: $abis). $abi க்கான UpgradeAll APK ஐ அல்லது universal APK ஐப் பதிவிறக்கவும்.';
  }

  @override
  String abiMismatchLinux(String arch) {
    return 'இந்த UpgradeAll தொகுப்பு இந்தச் சாதனத்தின் கட்டமைப்புடன் பொருந்தவில்லை, எனவே getter தொடங்க முடியாது. சாதனக் கட்டமைப்பு: $arch. UpgradeAll-$arch.AppImage ஐப் பதிவிறக்கவும்.';
  }

  @override
  String get discoverAppsAction => 'செயலிகளைக் கண்டறி';

  @override
  String get sourcesManagementTooltip => 'மூலங்களை நிர்வகி';

  @override
  String get libraryLastCheckedJustNow => 'கடைசி சோதனை: இப்போது';

  @override
  String libraryLastCheckedMinutes(int minutes) {
    return 'கடைசி சோதனை: $minutes நிமிடங்களுக்கு முன்';
  }

  @override
  String libraryLastCheckedHours(int hours) {
    return 'கடைசி சோதனை: $hours மணி நேரத்திற்கு முன்';
  }

  @override
  String get libraryLastCheckedNotYet => 'இன்னும் சோதிக்கப்படவில்லை';

  @override
  String libraryInProgressHeader(int count) {
    return 'செயலில் - $count';
  }

  @override
  String libraryUpdatesAvailableBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count புதுப்பிப்புகள் உள்ளன',
      one: '1 புதுப்பிப்பு உள்ளது',
    );
    return '$_temp0';
  }

  @override
  String libraryUpToDateHeader(int count) {
    return 'புதுப்பித்தது - $count';
  }

  @override
  String libraryAllAppsHeader(int count) {
    return 'செயலிகள் - $count';
  }

  @override
  String libraryRecentTasksHeader(int count) {
    return 'சமீபத்திய பணிகள் - $count';
  }

  @override
  String get librarySortName => 'வரிசை: பெயர்';

  @override
  String get librarySortStatus => 'வரிசை: நிலை';

  @override
  String get librarySortSource => 'வரிசை: மூலம்';

  @override
  String get discoverSearchOrPasteHint =>
      'செயலிகளைத் தேடு அல்லது GitHub / GitLab / F-Droid இணைப்பை ஒட்டு';

  @override
  String get discoverDirectAddTitle =>
      'ஒட்டிய இணைப்பு அல்லது ID-இலிருந்து சேர்';

  @override
  String get discoverDirectAddAction => 'இப்போது சேர்';

  @override
  String get discoverScanInstalledApps => 'நிறுவிய செயலிகளை ஸ்கேன் செய்';

  @override
  String get discoverStarredTitle => 'நட்சத்திரமிட்ட களஞ்சியங்கள்';

  @override
  String get discoverStarredEmpty =>
      'நட்சத்திரமிட்ட களஞ்சியங்கள் எதுவும் இல்லை.';

  @override
  String get discoverStarredLoadMore => 'மேலும் ஏற்று';

  @override
  String get discoverStarredAdded => 'சேர்க்கப்பட்டது';

  @override
  String get discoverStarredAdd => 'சேர்';

  @override
  String discoverBindPatTitle(String provider) {
    return '$provider கணக்கை இணை (PAT)';
  }

  @override
  String get discoverBindPatBody =>
      'நட்சத்திரமிட்ட களஞ்சியங்களைப் பார்க்கவும் API வரம்பை உயர்த்தவும் படிக்க-மட்டும் PAT இணைக்கவும்.';

  @override
  String discoverBindPatRejectedBody(String provider) {
    return 'சேமித்த டோக்கன் $provider-ஆல் நிராகரிக்கப்பட்டது. புதிய படிக்க-மட்டும் PAT இணைக்கவும்.';
  }

  @override
  String get discoverBindPatButton => 'PAT இணை';

  @override
  String get discoverChangePatButton => 'PAT மாற்று';

  @override
  String discoverCreatePatLink(String provider) {
    return '$provider-இல் படிக்க-மட்டும் டோக்கன் உருவாக்கு';
  }

  @override
  String get discoverPatFieldLabel => 'தனிப்பட்ட அணுகல் டோக்கன் (PAT)';

  @override
  String get discoverGitlabHostLabel => 'GitLab முகவரி (விருப்பத்தேர்வு)';

  @override
  String get discoverGitlabHostHint => 'https://gitlab.com';

  @override
  String discoverPatSaved(String provider) {
    return '$provider டோக்கன் சேமிக்கப்பட்டது';
  }

  @override
  String get tokenScopesCheckButton => 'அனுமதிகளைப் பார்';

  @override
  String tokenScopesDialogTitle(String provider) {
    return '$provider டோக்கன் அனுமதிகள்';
  }

  @override
  String get tokenScopesInfoTooltip => 'மூல அனுமதி ID-களைக் காட்டு';

  @override
  String get tokenScopesRawIdsHeader => 'மூல அனுமதி ID-கள்';

  @override
  String get tokenScopesAccountLabel => 'கணக்கு';

  @override
  String get tokenScopesTokenNameLabel => 'டோக்கன் பெயர்';

  @override
  String get tokenScopesTokenKindLabel => 'டோக்கன் வகை';

  @override
  String get tokenScopesKindFineGrained => 'நுண்ணிய PAT';

  @override
  String get tokenScopesKindClassic => 'பாரம்பரிய PAT';

  @override
  String get tokenScopesKindGitlab => 'GitLab PAT';

  @override
  String get tokenScopesRateLimitLabel => 'API வரம்பு';

  @override
  String tokenScopesRateLimitValue(int remaining, int limit) {
    return '$remaining / $limit மீதமுள்ளது';
  }

  @override
  String get tokenScopesExpiresLabel => 'காலாவதி';

  @override
  String get tokenScopesStatusLabel => 'நிலை';

  @override
  String get tokenScopesStatusActive => 'செயலில்';

  @override
  String get tokenScopesStatusRevoked => 'ரத்து செய்யப்பட்டது';

  @override
  String get tokenScopesStatusInactive => 'செயலற்றது';

  @override
  String get tokenScopesPermissionsHeader => 'அனுமதிகள்';

  @override
  String get tokenScopesStarredAccessGranted =>
      'நட்சத்திரமிட்ட களஞ்சியங்களைப் படிக்கலாம் (சரிபார்க்கப்பட்டது)';

  @override
  String get tokenScopesStarredAccessDenied =>
      'நட்சத்திரமிட்ட களஞ்சிய அணுகல் வழங்கப்படவில்லை';

  @override
  String get tokenScopesNoRawIds =>
      'வெளிப்படையான OAuth Scope தலைப்புகள் இல்லை (நுண்ணிய டோக்கன்)';

  @override
  String get scopeDescReadApi => 'படிக்க-மட்டும் API அணுகல்';

  @override
  String get scopeDescApi => 'முழு API படிப்பு/எழுத்து அணுகல்';

  @override
  String get scopeDescReadUser => 'பயனர் விவரத்தைப் படி';

  @override
  String get scopeDescReadRepository => 'களஞ்சிய உள்ளடக்கத்தைப் படி';

  @override
  String get scopeDescReadRegistry => 'கன்டெய்னர் பதிவேட்டைப் படி';

  @override
  String get scopeDescRepo => 'பொது மற்றும் தனிப்பட்ட களஞ்சிய முழு கட்டுப்பாடு';

  @override
  String get scopeDescPublicRepo => 'பொது களஞ்சிய அணுகல்';

  @override
  String get scopeDescReadOrg => 'நிறுவன தகவலைப் படி';

  @override
  String get scopeDescReadPackages => 'தொகுப்புகளைப் படி';

  @override
  String get scopeDescStarringRead => 'நட்சத்திரமிட்ட களஞ்சியங்களைப் படி';

  @override
  String get scopeDescPublicReadOnly =>
      'பொது களஞ்சியங்களுக்கு படிக்க-மட்டும் அணுகல்';

  @override
  String get scopeDescOther => 'பிற அனுமதி';

  @override
  String get sourceGroupAppStores => 'செயலி அங்காடிகள்';

  @override
  String get sourceGroupCodeHosting => 'குறியீடு ஹோஸ்டிங்';

  @override
  String get copiedToClipboard => 'கிளிப்போர்டில் நகலெடுக்கப்பட்டது';

  @override
  String get checkUpdates => 'புதுப்பிப்புகளைச் சரிபார்';

  @override
  String get taskInstallOpenSettings => 'அமைப்புகளைத் திற';

  @override
  String get libraryEmptyTitle => 'கண்காணிக்கப்படும் செயலிகள் இல்லை';

  @override
  String get unsavedChangesTitle => 'சேமிக்காத மாற்றங்கள்';

  @override
  String get unsavedChangesBody => 'வெளியேறும் முன் மாற்றங்களைச் சேமிக்கவா?';

  @override
  String get unsavedChangesSaveAndLeave => 'சேமித்து வெளியேறு';

  @override
  String get unsavedChangesDiscardAndLeave => 'சேமிக்காமல் வெளியேறு';

  @override
  String get unsavedChangesKeepEditing => 'தொடர்ந்து திருத்து';

  @override
  String get sectionUnusedDependencies => 'Unused dependencies';

  @override
  String unusedDependenciesCount(int count) {
    return 'Unused dependencies ($count)';
  }

  @override
  String get unusedDependencySubtitle => 'இனி எந்தச் செயலிக்கும் தேவையில்லை';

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
    return 'நிறுவப்பட்ட எந்தச் செயலிக்கும் இனி தேவையில்லாத $count பயன்படுத்தப்படாத சார்புக் கூறுகள் நீக்கப்படும்.';
  }

  @override
  String uninstallDependencyDone(String name) {
    return 'Uninstalled $name';
  }

  @override
  String uninstallAllDone(int count) {
    return 'பயன்படுத்தப்படாத $count சார்புக் கூறுகள் நீக்கப்பட்டன';
  }

  @override
  String keepDependencyDone(String name) {
    return '$name கைமுறையாக நிறுவப்பட்டதாக வைத்திருக்கப்பட்டது';
  }

  @override
  String get detailDependencies => 'Dependencies';

  @override
  String get detailRequiredBy => 'Required by';

  @override
  String get autoInstalledDependencyBadge =>
      'சார்புக் கூறாகத் தானாக நிறுவப்பட்டது';

  @override
  String get keepAsManualAction => 'கைமுறையாக நிறுவப்பட்டதாக வைத்திருக்கவும்';

  @override
  String get dependencyMissing => 'Not installed';

  @override
  String get dependencyConflictTitle => 'Version dependency conflict';

  @override
  String get telegramSourceTitle => 'Telegram சேனல் மூலம்';

  @override
  String get telegramSourceSubtitle =>
      'Subscribe to public or joined private Telegram channels as software sources.';

  @override
  String get telegramModeMtprotoRecommended =>
      'MTProto பயன்முறை (பரிந்துரைக்கப்படுகிறது)';

  @override
  String get telegramModeAnonymousPublic => 'அநாமதேய பொது பயன்முறை';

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
  String get telegramSignOutButton => 'வெளியேறு';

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
    return '$platform மூலங்கள் ($count)';
  }

  @override
  String get sourcesAllPlatforms => 'மென்பொருள் மூலங்கள்';

  @override
  String get sourcesOtherPlatformRepositories =>
      'பிற தளங்களுக்கான களஞ்சியங்கள்';

  @override
  String get discoverPlatformFilter => 'தளத்தின்படி வடிகட்டு';

  @override
  String get discoverAllPlatforms => 'அனைத்து தளங்களும்';

  @override
  String get syspkgTitle => 'கணினி தொகுப்பு மேலாளர்கள்';

  @override
  String get syspkgDescription =>
      'நிறுவப்பட்ட மென்பொருளை உள்ளூர் தொகுப்பு தரவுத்தளங்களிலிருந்து நேரடியாகப் படித்து, நிர்வாகி அனுமதியின்றி புதுப்பிப்புகளைச் சரிபார்க்கிறது.';

  @override
  String get syspkgAllPlatforms => 'அனைத்து இயங்குதளங்களும்';

  @override
  String get syspkgDetected => 'கண்டறியப்பட்டது';

  @override
  String get syspkgNotDetected => 'கண்டறியப்படவில்லை';

  @override
  String get syspkgCheckUpdates => 'புதுப்பிப்புகளைச் சரிபார்';

  @override
  String get syspkgSearch => 'நிறுவப்பட்ட தொகுப்புகளைத் தேடு';

  @override
  String get syspkgUpdatesOnly => 'புதுப்பிப்புகள் மட்டும்';

  @override
  String get syspkgNoManagers =>
      'இந்தச் சாதனத்தில் தொகுப்பு மேலாளர்கள் எதுவும் கண்டறியப்படவில்லை.';

  @override
  String get syspkgEmpty => 'பொருந்தும் தொகுப்புகள் இல்லை.';

  @override
  String get syspkgInstall => 'நிறுவு';

  @override
  String get syspkgUpgrade => 'மேம்படுத்து';

  @override
  String get syspkgPackageName => 'தொகுப்பின் பெயர்';

  @override
  String get syspkgScopeUser => 'தற்போதைய பயனர்';

  @override
  String get syspkgScopeSystem => 'கணினி முழுவதும்';

  @override
  String get syspkgPermissionNotice =>
      'நிர்வாகி அனுமதியின்றி செயல்பாடு தொடங்கும். அனுமதி மறுக்கப்பட்டால், கணினி அனுமதியைக் கேட்கும்.';

  @override
  String syspkgInstallPackage(String package) {
    return '$package நிறுவு';
  }

  @override
  String syspkgUpgradePackage(String package) {
    return '$package மேம்படுத்து';
  }

  @override
  String syspkgSuccess(String package) {
    return '$package செயல்பாடு முடிந்தது.';
  }

  @override
  String syspkgSuccessElevated(String package, String method) {
    return '$method மூலம் அனுமதி பெற்று $package செயல்பாடு முடிந்தது.';
  }

  @override
  String syspkgFailed(String package) {
    return '$package செயல்பாடு தோல்வியடைந்தது.';
  }

  @override
  String syspkgVersionUpdate(String current, String latest) {
    return '$current → $latest';
  }

  @override
  String syspkgInstalledVersion(String current) {
    return 'நிறுவப்பட்டது: $current';
  }

  @override
  String get syspkgFreeBsdPorts => 'FreeBSD போர்ட்கள்';

  @override
  String get platformFreeBsd => 'FreeBSD';

  @override
  String get remoteHostsTitle => 'தொலை ஹோஸ்ட்கள்';

  @override
  String get remoteHostsSubtitle =>
      'SSH வழியாக மற்ற கணினிகளில் புதுப்பிப்புச் சரிபார்ப்பு, சார்புகள், பதிவிறக்கம், நிறுவல் கட்டளைகளை இயக்கு';

  @override
  String get remoteHostAdd => 'தொலை ஹோஸ்ட்டைச் சேர்';

  @override
  String get remoteHostEdit => 'தொலை ஹோஸ்ட்டைத் திருத்து';

  @override
  String get remoteHostDelete => 'தொலை ஹோஸ்ட்டை நீக்கு';

  @override
  String get remoteHostsEmpty => 'இன்னும் தொலை ஹோஸ்ட்கள் இல்லை';

  @override
  String get remoteHostLabel => 'பெயர்';

  @override
  String get remoteHostAddress => 'ஹோஸ்ட்';

  @override
  String get remoteHostPort => 'போர்ட்';

  @override
  String get remoteHostUser => 'பயனர்பெயர்';

  @override
  String get remoteHostCredential => 'SSH திறவுகோல்';

  @override
  String get remoteHostCredentialDefault =>
      'இயல்புநிலை SSH திறவுகோல்களும் முகவரும்';

  @override
  String get remoteShellCommand => 'தனிப்பயன் தொலை ஷெல் கட்டளை';

  @override
  String get remoteShellCommandHint =>
      'விருப்பத்தேர்வு. தொலை ஹோஸ்ட்டில் ஏதேனும் இயக்கும் எந்தக் கட்டளையும், எடுத்துக்காட்டு: tailscale ssh user@host';

  @override
  String get remoteHostCacheDir => 'தொலை தற்காலிக சேமிப்பு அடைவு';

  @override
  String get remoteHostCacheDirHint =>
      'விருப்பத்தேர்வு. தொலை கணினியின் தற்காலிக சேமிப்பு அடைவைப் பயன்படுத்த காலியாக விடு';

  @override
  String get remoteHostDataDir => 'தொலை getter தரவு அடைவு';

  @override
  String get remoteOperation => 'செயல்';

  @override
  String get remoteOpCheck => 'புதுப்பிப்புகளைச் சரிபார்';

  @override
  String get remoteOpDeps => 'சார்புகளைக் காட்டு';

  @override
  String get remoteOpDepclean => 'பயன்படுத்தாத சார்புகளை நீக்கு';

  @override
  String get remoteOpDownload => 'பதிவிறக்கு';

  @override
  String get remoteOpInstall => 'நிறுவு அல்லது மேம்படுத்து';

  @override
  String get remotePackageId => 'தொகுப்பு ID';

  @override
  String get remoteCustomArgs => 'தனிப்பயன் getter அளபுருக்கள்';

  @override
  String get remoteCustomArgsHint =>
      'விருப்பத்தேர்வு. தேர்ந்தெடுத்த செயலுக்குப் பதிலாகப் பயன்படும், எடுத்துக்காட்டு: app check category/package';

  @override
  String get remoteEphemeral =>
      'முடிந்ததும் தொலை ஹோஸ்ட்டிலிருந்து தற்காலிக getter-ஐ நீக்கு';

  @override
  String get remoteRun => 'தொலை ஹோஸ்ட்டில் இயக்கு';

  @override
  String get remoteResult => 'முடிவு';

  @override
  String get remoteSave => 'சேமி';

  @override
  String get remoteCancel => 'ரத்து';

  @override
  String get diagDownloadIntegrityFailed =>
      'பதிவிறக்கப்பட்ட கோப்பு ஒருமைப்பாட்டுச் சரிபார்ப்பில் தோல்வியடைந்து நீக்கப்பட்டது. மீண்டும் பதிவிறக்கவும்.';

  @override
  String get appimageTitle => 'AppImage';

  @override
  String get appimageDescription =>
      'இந்தக் கணினியில் உள்ள AppImage கோப்புகளைக் கண்காணித்து, அவற்றின் பதிப்பைப் பார்த்து, கோப்பை மாற்றுவதன் மூலம் புதுப்பிக்கலாம். நிர்வாகி அனுமதி தேவையில்லை.';

  @override
  String get appimageAdd => 'AppImage சேர்…';

  @override
  String get appimageFileTypeLabel => 'AppImage கோப்புகள்';

  @override
  String get appimageScan => 'மீண்டும் தேடு';

  @override
  String get appimageFound => 'இந்தக் கணினியில் கண்டறியப்பட்டவை';

  @override
  String appimageScannedFolders(String dirs) {
    return 'தேடிய கோப்புறைகள்: $dirs';
  }

  @override
  String get appimageNoFound =>
      'இந்தக் கோப்புறைகளில் புதிய AppImage கோப்புகள் இல்லை. எங்கிருந்தும் தேர்ந்தெடுக்க “AppImage சேர்…” ஐப் பயன்படுத்தவும்.';

  @override
  String get appimageAddFound => 'சேர்';

  @override
  String get appimageTracked => 'கண்காணிக்கப்படும் AppImage';

  @override
  String get appimageEmpty => 'இன்னும் AppImage எதுவும் கண்காணிக்கப்படவில்லை.';

  @override
  String appimageVersion(String version) {
    return 'பதிப்பு: $version';
  }

  @override
  String get appimageUnknownVersion => 'தெரியவில்லை';

  @override
  String appimageAdded(String name) {
    return '$name சேர்க்கப்பட்டது.';
  }

  @override
  String get appimageBindSource => 'மூலத்தைத் தேர்ந்தெடு';

  @override
  String appimageBoundTo(String source) {
    return 'மூலம்: $source';
  }

  @override
  String get appimageUnbound => 'இன்னும் மூலம் தேர்ந்தெடுக்கப்படவில்லை';

  @override
  String get appimageSuggested =>
      'இந்த AppImage இல் சேமிக்கப்பட்ட புதுப்பிப்புத் தகவலில் இருந்து நிரப்பப்பட்டது.';

  @override
  String get appimageSourceKind => 'மூல வகை';

  @override
  String get appimageKindGitea => 'Codeberg / Gitea / Forgejo';

  @override
  String get appimageKindPackage => 'சேர்க்கப்பட்ட மூலத்தில் உள்ள தொகுப்பு';

  @override
  String get appimageKindUrl => 'நேரடி பதிவிறக்க இணைப்பு';

  @override
  String get appimageOwner => 'உரிமையாளர்';

  @override
  String get appimageRepo => 'களஞ்சியம்';

  @override
  String get appimageApiBaseUrl => 'API அடிப்படை URL (விருப்பம்)';

  @override
  String get appimagePackageId => 'தொகுப்பு ID';

  @override
  String get appimageRepositoryId => 'மூல ID (விருப்பம்)';

  @override
  String get appimageUrl => '.AppImage பதிவிறக்க இணைப்பு';

  @override
  String get appimageInclude =>
      'கோப்புப் பெயர் வடிகட்டி (ரெகுலர் எக்ஸ்பிரஷன், விருப்பம்)';

  @override
  String get appimageSave => 'சேமி';

  @override
  String get appimageCancel => 'ரத்து';

  @override
  String get appimageUnbind => 'மூலத்தை நீக்கு';

  @override
  String get appimageCheck => 'புதுப்பிப்புகளைச் சரிபார்';

  @override
  String get appimageCheckAll => 'அனைத்து புதுப்பிப்புகளையும் சரிபார்';

  @override
  String get appimageUpdate => 'புதுப்பி';

  @override
  String get appimageRemove => 'கண்காணிப்பதை நிறுத்து';

  @override
  String appimageUpdateAvailable(String version) {
    return 'புதுப்பிப்பு உள்ளது: $version';
  }

  @override
  String get appimageUpToDate => 'புதுப்பித்த நிலையில் உள்ளது';

  @override
  String appimageUpdated(String version) {
    return '$version க்கு புதுப்பிக்கப்பட்டது.';
  }

  @override
  String get appimageNoMatchingAsset =>
      'இந்த கட்டமைப்புக்கான .AppImage மூலத்தில் இல்லை.';

  @override
  String get appimageNotWritable =>
      'இந்தக் கோப்பு உள்ள கோப்புறையில் எழுத முடியாது, எனவே அது மாற்றப்படவில்லை.';

  @override
  String get appImageInstallTitle => 'UpgradeAll ஐ நிறுவவா?';

  @override
  String get appImageInstallBody =>
      'நீங்கள் பதிவிறக்கிய கோப்பிலிருந்தே UpgradeAll இயங்குகிறது. உங்கள் பயனர் கணக்கிற்கு இதை நிறுவவா? இது உங்கள் தனிப்பட்ட செயலி கோப்புறையில் நகலெடுக்கப்பட்டு செயலி பட்டியில் சேர்க்கப்படும், பின்னர் தன்னைத்தானே புதுப்பித்துக்கொள்ளும். அசல் கோப்பு இருந்த இடத்திலேயே இருக்கும்.';

  @override
  String get appImageInstallAction => 'நிறுவு';

  @override
  String get appImageInstallNotNow => 'இப்போது வேண்டாம்';

  @override
  String get appImageInstallDontAskAgain => 'மீண்டும் கேட்க வேண்டாம்';

  @override
  String get appImageInstalledTitle => 'UpgradeAll நிறுவப்பட்டது';

  @override
  String get appImageInstalledBody =>
      'UpgradeAll உங்கள் தனிப்பட்ட செயலி கோப்புறையில் நகலெடுக்கப்பட்டு செயலி பட்டியில் சேர்க்கப்பட்டது. நிறுவப்பட்ட நகலை இப்போது திறக்கவா?';

  @override
  String get appImageInstalledLaunch => 'நிறுவப்பட்ட நகலைத் திற';

  @override
  String get appImageInstalledLater => 'இப்போது வேண்டாம்';

  @override
  String appImageInstallFailed(String error) {
    return 'UpgradeAll ஐ நிறுவ முடியவில்லை: $error';
  }

  @override
  String get appImageUninstall => 'நிறுவப்பட்ட நகலை அகற்று';

  @override
  String get appImageUninstallSubtitle =>
      'நிறுவப்பட்ட AppImage, அதன் செயலி பட்டி உள்ளீடு மற்றும் சின்னத்தை அகற்றும்';

  @override
  String get appImageUninstallBody =>
      'இது நிறுவப்பட்ட AppImage, அதன் செயலி பட்டி உள்ளீடு மற்றும் சின்னத்தை அகற்றும். நீங்கள் முதலில் பதிவிறக்கிய கோப்பு நீக்கப்படாது.';

  @override
  String get appImageUninstallAction => 'அகற்று';

  @override
  String get appImageUninstalled => 'நிறுவப்பட்ட UpgradeAll நகல் அகற்றப்பட்டது';

  @override
  String get appImageUpdatedRestart =>
      'UpgradeAll புதுப்பிக்கப்பட்டது. புதிய பதிப்பைப் பயன்படுத்த அதை மீண்டும் தொடங்கவும்.';

  @override
  String get appImageUpdateNotWritable =>
      'UpgradeAll இன் புதிய பதிப்பு உள்ளது, ஆனால் அது உள்ள கோப்புறையில் எழுத முடியாததால் அது மாற்றப்படவில்லை.';

  @override
  String get appImageUpdateVerificationFailed =>
      'பதிவிறக்கிய UpgradeAll புதுப்பிப்பு சரிபார்ப்பில் தோல்வியடைந்ததால் நிறுவப்படவில்லை.';

  @override
  String get syspkgRefreshMetadata => 'மூலங்களைப் புதுப்பி';

  @override
  String syspkgRefreshConfirmTitle(String manager) {
    return '$manager புதுப்பி';
  }

  @override
  String syspkgRefreshSuccess(String manager) {
    return '$manager மெட்டாடேட்டா புதுப்பிக்கப்பட்டது.';
  }

  @override
  String syspkgRefreshSuccessElevated(String manager, String method) {
    return '$method அனுமதியுடன் $manager மெட்டாடேட்டா புதுப்பிக்கப்பட்டது.';
  }

  @override
  String syspkgRefreshFailed(String manager) {
    return '$manager மெட்டாடேட்டா புதுப்பிப்பு தோல்வியடைந்தது.';
  }

  @override
  String get syspkgScopeInstalled => 'நிறுவப்பட்டவை';

  @override
  String get syspkgScopeAll => 'அனைத்தும்';

  @override
  String get syspkgSearchAll => 'கிடைக்கும் அனைத்து தொகுப்புகளையும் தேடு';

  @override
  String get syspkgSearchAllPrompt =>
      'கிடைக்கும் அனைத்து தொகுப்புகளையும் தேட ஒரு சொல்லை உள்ளிடவும்.';

  @override
  String get syspkgInstalledBadge => 'நிறுவப்பட்டது';

  @override
  String get settingsGetterDaemon => 'getter பின்னணி சேவை';

  @override
  String get getterDaemonAutoStart => 'getter ஐ தானாகத் தொடங்கு';

  @override
  String get getterDaemonAutoStartBody =>
      'getter பின்னணி சேவை இயங்காதபோது அதைத் தானாகத் தொடங்கும். இது getter இன் சொந்த daemon.auto_start அமைப்பு.';

  @override
  String get webuiPort => 'Web UI போர்ட்';

  @override
  String get webuiPortBody =>
      'UpgradeAll Web UI தொடக்கி பயன்படுத்தும் போர்ட். இயல்புநிலை: 6262.';

  @override
  String get webuiPortInvalid => '1 முதல் 65535 வரையிலான போர்ட்டை உள்ளிடவும்.';

  @override
  String get webuiPortUseDefault => 'இயல்புநிலையைப் பயன்படுத்து';

  @override
  String get getterDaemonNotRunning => 'getter பின்னணி சேவை இயங்கவில்லை';

  @override
  String get getterDaemonNotRunningBody =>
      'தானியங்கு தொடக்கம் முடக்கப்பட்டுள்ளது, மேலும் எந்த getter daemon உம் இயங்கவில்லை.';

  @override
  String get getterDaemonStartOnce => 'ஒருமுறை தொடங்கு';

  @override
  String get getterDaemonStartHint =>
      'நீங்களே getter daemon ஐ இயக்கலாம், அல்லது systemd அல்லது launchd போன்ற சேவை மேலாளரிடம் அதை இயங்க விடலாம்.';

  @override
  String getterDaemonStartFailed(String error) {
    return 'getter பின்னணி சேவையைத் தொடங்க முடியவில்லை: $error';
  }

  @override
  String get uninstallSelf => 'UpgradeAll-ஐ நிறுவல் நீக்கு';

  @override
  String get uninstallSelfSubtitle =>
      'இந்தச் சாதனத்திலிருந்து UpgradeAll-ஐ நீக்கும்';

  @override
  String get uninstallSelfTitle => 'UpgradeAll-ஐ நிறுவல் நீக்கவா?';

  @override
  String get uninstallSelfBody =>
      'UpgradeAll, அதன் தொடக்க மெனு மற்றும் டெஸ்க்டாப் குறுக்குவழிகளுடன் நீக்கப்படும். நீக்கத் தேர்ந்தெடுக்காதவரை உங்கள் தரவு வைத்திருக்கப்படும்.';

  @override
  String get uninstallSelfDeleteData => 'எனது தரவையும் நீக்கு';

  @override
  String get uninstallSelfKeepDataHint =>
      'அமைப்புகள், கண்காணிக்கப்படும் செயலிகள் மற்றும் பதிவிறக்கிய கோப்புகள்';

  @override
  String get uninstallSelfAction => 'நிறுவல் நீக்கு';

  @override
  String uninstallSelfFailed(String error) {
    return 'UpgradeAll-ஐ நிறுவல் நீக்க முடியவில்லை: $error';
  }

  @override
  String get windowsInstallTitle => 'UpgradeAll-ஐ நிறுவவா?';

  @override
  String get windowsInstallBody =>
      'UpgradeAll அதன் நிறுவல் இடத்திற்கு வெளியே இயங்குகிறது. உங்கள் பயனர் கணக்கிற்கு நிறுவவா? இது உங்கள் தனிப்பட்ட நிரல் கோப்புறையில் நிறுவப்பட்டு தொடக்க மெனுவில் சேர்க்கப்படும், பின்னர் தன்னைத்தானே புதுப்பித்துக்கொள்ளும். நிர்வாகி அனுமதிகள் தேவையில்லை.';

  @override
  String get windowsInstallAction => 'நிறுவு';

  @override
  String get windowsInstallNotNow => 'இப்போது வேண்டாம்';

  @override
  String get windowsInstallDontAskAgain => 'மீண்டும் கேட்காதே';

  @override
  String get windowsInstalling => 'UpgradeAll நிறுவியைப் பதிவிறக்குகிறது…';

  @override
  String windowsInstallFailed(String error) {
    return 'UpgradeAll-ஐ நிறுவ முடியவில்லை: $error';
  }

  @override
  String get windowsUpdatingRestart =>
      'UpgradeAll இப்போது மூடப்பட்டு புதுப்பிப்பை நிறுவும். புதுப்பிப்பு முடிந்ததும் மீண்டும் திறக்கும்.';

  @override
  String get windowsUpdateVerificationFailed =>
      'பதிவிறக்கிய UpgradeAll புதுப்பிப்பு சரிபார்ப்பில் தோல்வியடைந்ததால் நிறுவப்படவில்லை.';

  @override
  String get discoverStoreEmpty => 'இந்த ஸ்டோரில் இன்னும் செயலிகள் இல்லை.';

  @override
  String discoverPatSet(String provider) {
    return '$provider PAT அமைக்கப்பட்டுள்ளது';
  }

  @override
  String get discoverRemovePatButton => 'PAT-ஐ நீக்கு';

  @override
  String get discoverCategoryWindowsApps => 'Windows செயலிகள்';

  @override
  String get discoverCategoryMacosApps => 'macOS செயலிகள்';

  @override
  String platformPackageEscalatedNotice(String method) {
    return 'கணினி நிர்வாகி அனுமதியுடன் ($method) நிறைவடைந்தது.';
  }

  @override
  String get selfInstallManagedExternally =>
      'வெளிப்புற தொகுப்பு மேலாளரால் நிர்வகிக்கப்படுகிறது; சுய நிறுவல் முடக்கப்பட்டுள்ளது';

  @override
  String get uninstallSelfLinuxBody =>
      'UpgradeAll மற்றும் அதன் மெனு உள்ளீடும் சின்னமும் அகற்றப்படும். நீங்கள் நீக்கத் தேர்வுசெய்தாலன்றி உங்கள் தரவு வைக்கப்படும்.';

  @override
  String get uninstallSelfMacBody =>
      'UpgradeAll குப்பைக்கு நகர்த்தப்படும். நீங்கள் நீக்கத் தேர்வுசெய்தாலன்றி உங்கள் தரவு வைக்கப்படும்.';

  @override
  String get uninstallSelfAndroidBody =>
      'UpgradeAll நிறுவல் நீக்கப்படுவதற்கு முன் Android உங்கள் உறுதிப்படுத்தலைக் கேட்கும்.';

  @override
  String get uninstallSelfAndroidDataNote =>
      'அடுத்த திரையில், UpgradeAll இன் தரவை வைத்திருக்க வேண்டுமா என்பதை நீங்கள் தேர்வுசெய்யலாம்.';

  @override
  String get clearCache => 'தற்காலிக சேமிப்பை அழி';

  @override
  String clearCacheSubtitle(String size) {
    return 'தற்காலிக சேமிப்பு அளவு: $size';
  }

  @override
  String get clearCacheSubtitleUnknown =>
      'தற்காலிகக் கோப்புகள் பயன்படுத்தும் இடத்தை விடுவிக்கும்';

  @override
  String clearCacheDone(String size) {
    return 'தற்காலிக சேமிப்பு அழிக்கப்பட்டது. அளவு: $size';
  }

  @override
  String clearCacheFailed(String error) {
    return 'தற்காலிக சேமிப்பை அழிக்க முடியவில்லை: $error';
  }

  @override
  String get settingsTelemetry => 'கண்டறிதல் மற்றும் செயலிழப்பு அறிக்கைகள்';

  @override
  String get settingsTelemetryBody =>
      'UpgradeAll-ஐ மேம்படுத்த உதவ, பயன்பாட்டுத் தரவு, செயல்திறன் தரவு மற்றும் செயலிழப்பு அறிக்கைகளை அனுப்பவும்';

  @override
  String get settingsTelemetrySaveFailed =>
      'கண்டறிதல் மற்றும் செயலிழப்பு அறிக்கைகள் அமைப்பை மாற்ற முடியவில்லை';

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
