// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get appTitle => 'UpgradeAll';

  @override
  String get navUpdates => 'Aktualizace';

  @override
  String get navLibrary => 'Knihovna';

  @override
  String get navTasks => 'Úkoly';

  @override
  String get navSources => 'Zdroje';

  @override
  String get settings => 'Nastavení';

  @override
  String get addPackage => 'Přidat aplikaci';

  @override
  String updatesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'K dispozici je $count aktualizací',
      many: 'K dispozici je $count aktualizace',
      few: 'K dispozici jsou $count aktualizace',
      one: 'K dispozici je 1 aktualizace',
      zero: 'Všechny aplikace jsou aktuální',
    );
    return '$_temp0';
  }

  @override
  String get updateAll => 'Aktualizovat vše';

  @override
  String updateSelected(int count) {
    return 'Aktualizovat ($count)';
  }

  @override
  String get selectPackages => 'Vybrat aplikace';

  @override
  String get selectAll => 'Vybrat vše';

  @override
  String get cancelSelection => 'Zrušit výběr';

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vybráno',
      zero: 'Vybrat aplikace',
    );
    return '$_temp0';
  }

  @override
  String get needsPermissions => 'Vyžaduje oprávnění';

  @override
  String get needsPermissionsBody =>
      'Aktualizace vše přeskočí tyto. Zaškrtněte je pro zahrnutí.';

  @override
  String permissionNew(String names) {
    return 'Nová oprávnění: $names';
  }

  @override
  String get freeNetworkPermission =>
      'Přístup k internetu pro skripty aplikace';

  @override
  String get autoSelected => 'Automaticky vybráno funkcí Aktualizovat vše';

  @override
  String get checking => 'Kontrola…';

  @override
  String get queued => 'Ve frontě';

  @override
  String get downloading => 'Stahování';

  @override
  String get installing => 'Instalace';

  @override
  String get waitingUser => 'Potvrdit instalaci';

  @override
  String get done => 'Hotovo';

  @override
  String get failed => 'Nepodařilo se';

  @override
  String get cancelled => 'Zrušeno';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String progressBytes(String current, String total) {
    return '$current / $total';
  }

  @override
  String get checkForUpdates => 'Zkontrolovat aktualizace';

  @override
  String get sectionAvailable => 'Dostupné aktualizace';

  @override
  String get sectionPinned => 'Připnuto';

  @override
  String get sectionAttention => 'Vyžaduje pozornost';

  @override
  String get sectionUpToDate => 'Aktuální';

  @override
  String summaryNotInstalled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count balíčků není nainstalováno',
      many: '$count balíčku není nainstalováno',
      few: '$count balíčky nejsou nainstalovány',
      one: '1 balíček není nainstalován',
    );
    return '$_temp0';
  }

  @override
  String get updateStatusUnknown => 'Stav neznámý';

  @override
  String summaryUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count balíčků s neznámým stavem',
      many: '$count balíčku s neznámým stavem',
      few: '$count balíčky s neznámým stavem',
      one: '1 balíček s neznámým stavem',
    );
    return '$_temp0';
  }

  @override
  String showUpToDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zobrazit $count aktuálních balíčků',
      many: 'Zobrazit $count aktuálního balíčku',
      few: 'Zobrazit $count aktuální balíčky',
      one: 'Zobrazit 1 aktuální balíček',
    );
    return '$_temp0';
  }

  @override
  String get getterUnavailable => 'Nepodařilo se načíst seznam vašich aplikací';

  @override
  String get startupDiagnostics => 'Problémy se spuštěním';

  @override
  String get setUpInstalledApps => 'Nastavit nainstalované aplikace';

  @override
  String get setUpInstalledAppsBody =>
      'Vyberte nainstalované aplikace, které má UpgradeAll sledovat';

  @override
  String get importLegacy => 'Importovat z UpgradeAll 0.x';

  @override
  String get importLegacyBody =>
      'Obnovit sledované aplikace a zkontrolovat migrační zprávy';

  @override
  String get legacyRecoveryNote =>
      'Vaše stará databáze a předvolby jsou stále na tomto zařízení. Zkontrolujte oprávnění zdroje, znovu se přihlaste a zadejte znovu své heslo WebDAV. Automatická instalace a vlastní nastavení stahování nebyly migrovány.';

  @override
  String get searchPackages => 'Hledat aplikace';

  @override
  String get filterAll => 'Vše';

  @override
  String get filterUpdates => 'Aktualizace';

  @override
  String get filterPinned => 'Připnuto';

  @override
  String get filterNetwork => 'Síť';

  @override
  String get filterNotInstalled => 'Nenainstalováno';

  @override
  String get platformFilter => 'Platforma';

  @override
  String get platformOther => 'Ostatní';

  @override
  String get localDevice => 'Toto zařízení';

  @override
  String get remoteDeviceOffline => 'Offline';

  @override
  String get libraryEmpty => 'Žádné aplikace neodpovídají';

  @override
  String get libraryEmptyBody => 'Zkuste jiný filtr nebo přidejte aplikaci.';

  @override
  String installedVersionLine(String installed, String latest) {
    return '$installed nainstalováno • $latest k dispozici';
  }

  @override
  String upToDateLine(String installed) {
    return '$installed nainstalováno • aktuální';
  }

  @override
  String noCandidatesLine(String installed) {
    return '$installed nainstalováno • nebyla nalezena novější verze';
  }

  @override
  String get notInstalledLine => 'Nenainstalováno';

  @override
  String get versionUnknown => 'neznámé';

  @override
  String get statusAvailable => 'Aktualizace dostupná';

  @override
  String get statusUpToDate => 'Aktuální';

  @override
  String get statusNoCandidates => 'Nebyla nalezena novější verze';

  @override
  String get statusNotInstalled => 'Nenainstalováno';

  @override
  String pinnedTo(String version) {
    return 'Připnuto k $version';
  }

  @override
  String get installedLabel => 'Nainstalováno';

  @override
  String get latestLabel => 'Nejnovější';

  @override
  String get packageIdLabel => 'Název balíčku aplikace';

  @override
  String get detailChangelog => 'Co je nového';

  @override
  String get detailVersions => 'Verze';

  @override
  String get detailSources => 'Zdroje';

  @override
  String get detailDiagnostics => 'Věci ke kontrole';

  @override
  String get detailSecurity => 'Bezpečnostní oznámení';

  @override
  String get noAdvisories =>
      'Pro nainstalovanou verzi nejsou známy žádné oznámení';

  @override
  String get networkAccessRequired => 'Vyžaduje připojení k síti';

  @override
  String get update => 'Aktualizovat';

  @override
  String get checkUpdate => 'Zkontrolovat aktualizaci';

  @override
  String get pinVersion => 'Připnout verzi';

  @override
  String get unpinVersion => 'Odpnout';

  @override
  String get pinDialogTitle => 'Připnout na verzi';

  @override
  String get pinDialogBody =>
      'UpgradeAll nebude navrhovat verze novější než ta, kterou připnete.';

  @override
  String noUpdateTask(String status) {
    return 'Momentálně není potřeba žádná aktualizace.';
  }

  @override
  String get selectPackage => 'Vyberte aplikaci pro zobrazení podrobností';

  @override
  String get tasksEmpty => 'Žádné úkoly';

  @override
  String get tasksEmptyBody =>
      'Stahování a instalace zahájené z Aktualizací se zobrazí zde.';

  @override
  String get tasksUnavailable => 'Úkoly nejsou momentálně k dispozici';

  @override
  String get tasksActive => 'Aktivní';

  @override
  String get tasksFinished => 'Dokončeno';

  @override
  String get cancel => 'Zrušit';

  @override
  String get pause => 'Pozastavit';

  @override
  String get resume => 'Pokračovat';

  @override
  String get retry => 'Zkusit znovu';

  @override
  String get clearFinished => 'Vymazat dokončené';

  @override
  String get sourcesRepositories => 'Zdroje aplikace';

  @override
  String get sourcesRepositoriesBody =>
      'Pokud stejná aplikace pochází z několika zdrojů, vyhrává zdroj uvedený výše.';

  @override
  String priority(int value) {
    return 'Priorita $value';
  }

  @override
  String get sourcesProviders => 'Typy zdrojů';

  @override
  String get sourcesProvidersBody =>
      'Druhy webových stránek a služeb, které může UpgradeAll kontrolovat na aktualizace.';

  @override
  String get sourcesGenerate => 'Přidat aplikace automaticky';

  @override
  String get sourcesGenerateBody =>
      'Prohledat nainstalované aplikace, F-Droid nebo GitHub a přidat je';

  @override
  String get repositoryLocal => 'Přidáno na tomto zařízení';

  @override
  String get repositoryOfficial => 'Oficiální katalog aplikací';

  @override
  String get repositoryAutogen => 'Generováno z vašeho zařízení';

  @override
  String get repositoryOther => 'Jiný zdroj';

  @override
  String get loading => 'Načítání…';

  @override
  String get errorTitle => 'Něco se pokazilo';

  @override
  String get settingsAppearance => 'Vzhled';

  @override
  String get themeMode => 'Téma';

  @override
  String get themeSystem => 'Následovat systém';

  @override
  String get themeLight => 'Světlé';

  @override
  String get themeDark => 'Tmavé';

  @override
  String get dynamicColor => 'Dynamická barva';

  @override
  String get dynamicColorBody =>
      'Použít barvy tapety (Material You), pokud je platforma poskytuje';

  @override
  String get language => 'Jazyk';

  @override
  String get languageSystem => 'Následovat systém';

  @override
  String get settingsUpdates => 'Aktualizace';

  @override
  String get backgroundChecks => 'Kontroly na pozadí';

  @override
  String get backgroundChecksBody =>
      'Pravidelně kontrolovat sledované aplikace na aktualizace.';

  @override
  String get notifyUpdates => 'Oznámit o aktualizacích';

  @override
  String get settingsData => 'Data a migrace';

  @override
  String get nodeIdTitle => 'ID uzlu tohoto zařízení';

  @override
  String get nodeIdEdit => 'Zobrazit nebo změnit UUID tohoto zařízení';

  @override
  String get nodeIdRandom => 'Vygenerovat náhodné ID';

  @override
  String get nodeIdConfirm => 'Potvrdit';

  @override
  String get nodeIdInvalid =>
      'Zadejte platné UUIDv4 nebo vygenerujte náhodné ID.';

  @override
  String get nodeIdUnavailable =>
      'Aktuální ID se nepodařilo přečíst. Potvrzením nového ID ho nahradíte.';

  @override
  String get nodeIdError => 'Operace s ID uzlu se nezdařila. Zkuste to znovu.';

  @override
  String get nodeIdSaved => 'ID uzlu bylo uloženo.';

  @override
  String get backupNodeIdNote =>
      'Zálohy obsahují ID uzlu tohoto zařízení. Jeho obnovení je volitelné.';

  @override
  String get restoreNodeId => 'Obnovit ID uzlu?';

  @override
  String get restoreNodeIdHelp => 'Kdy mám ID obnovit?';

  @override
  String get restoreNodeIdUse =>
      'ID obnovte jen při výměně původního zařízení nebo při jeho obnově ze zálohy.';

  @override
  String get nodeIdWarning =>
      'Nepoužívejte stejné ID na dvou zařízeních. Mohou se pak chovat nepředvídatelně.';

  @override
  String get restoreBackupTitle => 'Obnovit ze zálohy?';

  @override
  String get restoreBackupAction => 'Obnovit';

  @override
  String get restoreBackupBody =>
      'Odpovídající konfigurační soubory aplikace Getter se přepíšou. Soubory, které v záloze nejsou, zůstanou zachovány.';

  @override
  String restoreBackupFiles(int count) {
    return 'Počet souborů: $count';
  }

  @override
  String get logs => 'Záznamy';

  @override
  String get logsEmpty => 'Žádné záznamy zatím';

  @override
  String get settingsAbout => 'O aplikaci';

  @override
  String get aboutBody =>
      'Udržuje vaše aplikace aktuální, jako to dělá obchod s aplikacemi.';

  @override
  String get previewBadge => 'Náhled';

  @override
  String get addPackageInputLabel => 'Odkaz nebo název balíčku aplikace';

  @override
  String get addPackageInputHint =>
      'https://github.com/owner/repo · android/app/org.fdroid.fdroid';

  @override
  String addPackageDetected(String provider) {
    return 'Rozpoznaný zdroj: $provider';
  }

  @override
  String get addPackageUnknown => 'Žádný zdroj to nerozpoznává';

  @override
  String get addPackageContinue => 'Pokračovat';

  @override
  String get addPackageOtherWays => 'Další způsoby přidání';

  @override
  String get addScanInstalled => 'Prohledat nainstalované aplikace';

  @override
  String get addScanInstalledBody =>
      'Porovnat aplikace na tomto zařízení s F-Droid a dalšími katalogy';

  @override
  String get addFromGithub => 'Z repozitáře GitHub';

  @override
  String get addFromGithubBody => 'Sledovat vydání owner/repo';

  @override
  String get devices => 'Zařízení';

  @override
  String get devicesBody =>
      'Uložením adresy se k zařízení nepřipojíte. Odebráním adresy se spárování nezruší.';

  @override
  String get addDevice => 'Přidat zařízení';

  @override
  String get deviceInventory => 'Uložený seznam aplikací';

  @override
  String get deviceInventoryUnknown =>
      'Pro toto zařízení zatím není uložen žádný seznam aplikací.';

  @override
  String get deviceInventoryEmpty => 'Uložený seznam aplikací je prázdný.';

  @override
  String get deviceInventoryError =>
      'Uložený seznam aplikací se nepodařilo přečíst.';

  @override
  String get deviceInventoryStale =>
      'Tato místní kopie už nemusí být aktuální.';

  @override
  String deviceInventoryCaptured(String time, int revision) {
    return 'Čas pořízení: $time · Revize $revision';
  }

  @override
  String deviceInventoryVersions(String installed, String latest) {
    return 'Nainstalovaná verze: $installed · Nejnovější: $latest';
  }

  @override
  String deviceInventoryEffective(String version) {
    return 'Nainstalovaná verze pro porovnání: $version';
  }

  @override
  String get deviceUnpair => 'Zrušit párování';

  @override
  String get deviceUnpairWarning =>
      'Toto zařízení zruší přístup druhého zařízení a odběr jeho seznamu aplikací. Ve výchozím nastavení se uložené adresy odstraní.';

  @override
  String get deviceUnpairKeepAddresses =>
      'Ponechat adresy jako zařízení čekající na spárování';

  @override
  String get deviceSubscription => 'Odběr seznamu aplikací';

  @override
  String get deviceSubscriptionHint =>
      'Zapnutím odběru zde požádáte spárované zařízení o seznam aplikací. Na druhém zařízení je nutné přístup zvlášť povolit. Po zrušení odběru zůstane místní kopie zachována.';

  @override
  String get deviceSubscribed => 'Odběr zapnutý';

  @override
  String get deviceNotSubscribed => 'Odběr vypnutý';

  @override
  String get deviceSubscribe => 'Odebírat';

  @override
  String get deviceUnsubscribe => 'Zrušit odběr';

  @override
  String get deviceSubscriptionError =>
      'Stav odběru se nepodařilo ověřit. Zkontrolujte ho znovu otevřením nastavení odběru.';

  @override
  String get devicePermissions => 'Oprávnění zařízení';

  @override
  String get devicePermissionsHint =>
      'Vyberte, co zde smí spárované zařízení dělat. Zrušením všech zaškrtnutí mu odeberete přístup, ale zachováte spárování.';

  @override
  String get devicePermissionsSaveError =>
      'Změnu se nepodařilo ověřit. Znovu otevřete oprávnění zařízení a zkontrolujte aktuální nastavení.';

  @override
  String get peerReconcileTitle => 'Interval kontroly seznamů aplikací';

  @override
  String get peerReconcileHint =>
      'Pravidelně kontrolovat odebírané seznamy aplikací na připojených zařízeních. Toto nastavení nenavazuje spojení.';

  @override
  String get peerReconcileSeconds => 'Interval v sekundách';

  @override
  String get peerReconcileOff =>
      'Zadáním 0 vypnete pravidelné kontroly. Při připojení a po oznámení o změně se seznamy zkontrolují i nadále.';

  @override
  String get peerReconcileInvalid => 'Zadejte celé číslo od 0 do 4294967295.';

  @override
  String get peerReconcileError =>
      'Interval se nepodařilo ověřit. Znovu otevřete toto nastavení a zkontrolujte uloženou hodnotu.';

  @override
  String get pairingDefaults => 'Výchozí oprávnění při párování';

  @override
  String get pairingSelection => 'Ověření zařízení a oprávnění';

  @override
  String get pairingDefaultsHint =>
      'Vyberte, která oprávnění budou u nových zařízení předem zaškrtnutá. Stávající oprávnění se nezmění.';

  @override
  String get pairingSelectionHint =>
      'Porovnejte oba otisky s údaji na druhém zařízení. Vyberte, co zde druhé zařízení smí dělat.';

  @override
  String get pairingLocalFingerprint => 'Toto zařízení · SHA-256';

  @override
  String get pairingPeerFingerprint => 'Druhé zařízení · SHA-256';

  @override
  String get pairingScan => 'Naskenovat QR kód';

  @override
  String get pairingScanMatch =>
      'Otisk druhého zařízení souhlasí. Na druhém zařízení ověřte také svůj otisk.';

  @override
  String get pairingScanMismatch =>
      'Kód neodpovídá otisku druhého zařízení. Pokud se otisky liší, zařízení nepárujte.';

  @override
  String get pairingScanUnavailable =>
      'Skenování bez výsledku. Ověřte otisky ručně nebo to zkuste znovu.';

  @override
  String get pairingVerified =>
      'Potvrzuji kontrolu obou otisků na druhém zařízení.';

  @override
  String get pairingInventory => 'Číst seznam aplikací na tomto zařízení';

  @override
  String get pairingCache => 'Ukládat sdílená data do mezipaměti';

  @override
  String get pairingForward =>
      'Přeposílat data (jen pro kompatibilitu, pro směrování není třeba)';

  @override
  String get pairingControl => 'Žádat o vzdálené provedení akcí';

  @override
  String get pairingContinue => 'Potvrdit spárování';

  @override
  String get pairingLoadError => 'Oprávnění pro párování se nepodařilo načíst.';

  @override
  String get pairingSaveError => 'Výchozí oprávnění se nepodařilo uložit.';

  @override
  String get deviceName => 'Název zařízení';

  @override
  String get deviceAddress => 'Adresa (host:port)';

  @override
  String get devicePair => 'Spárovat';

  @override
  String get deviceSaveLater => 'Uložit jen adresu';

  @override
  String get editDevice => 'Upravit zařízení';

  @override
  String get devicePending => 'Nedostupné · Čeká na spárování';

  @override
  String get devicePaired => 'Spárováno · Stav připojení neznámý';

  @override
  String get removeDeviceAddress => 'Odebrat adresu a zachovat spárování';

  @override
  String get devicePairError =>
      'Párování není dostupné. Nic se neuložilo. Chcete-li zachovat pouze adresu, vyberte „Uložit jen adresu“.';

  @override
  String get peerUnreachable =>
      'K zařízení se nepodařilo připojit. Nic se neuložilo. Chcete-li zachovat pouze adresu, vyberte „Uložit jen adresu“.';

  @override
  String get deviceIdentityMismatch =>
      'Identita zařízení nesouhlasí. Zkontrolujte zařízení a jeho klíč.';

  @override
  String get deviceBindingMismatch =>
      'Záznamy o párování se liší. Na obou zařízeních znovu ověřte oba otisky.';

  @override
  String get deviceUnconfirmed =>
      'Spárování nebylo potvrzeno. Před dalším pokusem zkontrolujte obě zařízení.';

  @override
  String get deviceInvalid =>
      'Zkontrolujte název a adresu zařízení (host:port).';

  @override
  String get deviceLoadError => 'Seznam zařízení se nepodařilo načíst.';

  @override
  String get deviceSaveError =>
      'Změny nastavení zařízení se nepodařilo uložit.';

  @override
  String get deviceRpcUrl => 'Adresa zařízení';

  @override
  String get localEndpoint => 'Na tomto zařízení';

  @override
  String get removeDevice => 'Odebrat zařízení';

  @override
  String get add => 'Přidat';

  @override
  String deviceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zařízení',
      one: '1 zařízení',
    );
    return '$_temp0';
  }

  @override
  String get grantAll => 'Udělit vše';

  @override
  String get grantAllPending => 'Udělit všechny čekající';

  @override
  String get authorizeAndUpdate => 'Autorizovat a aktualizovat';

  @override
  String get grantConfirmTitle => 'Udělit tato oprávnění?';

  @override
  String get grantConfirmBody =>
      'Nic nebude uděleno, dokud nepotvrdíte. Vestavěné zdroje nejsou předem autorizovány.';

  @override
  String get permissionGranted => 'Uděleno';

  @override
  String get permissionPending => 'Čeká';

  @override
  String revokePermission(String name) {
    return 'Odvolat $name';
  }

  @override
  String get grantBuiltinSources => 'Udělit vestavěným zdrojům';

  @override
  String get builtinSourcesBody =>
      'GitHub a F-Droid potřebují stejné udělení oprávnění jako jakýkoli jiný zdroj. Není jim předem uděleno povolení.';

  @override
  String get sourceRequestedPermissions => 'Požadovaná oprávnění';

  @override
  String get sourceKindBuiltin => 'Vestavěné';

  @override
  String get sourceKindExtra => 'Další';

  @override
  String get settingsConfiguration => 'Pokročilá nastavení a skripty';

  @override
  String get configurationTitle => 'Pokročilá nastavení';

  @override
  String get configurationBody =>
      'Kanály aktualizací, nastavení stahování, seznamy aplikací a vlastní skripty.';

  @override
  String get configRpcUnavailableTitle => 'Nastavení nejsou k dispozici';

  @override
  String get configRpcUnavailableBody =>
      'Připojte se k běžící službě UpgradeAll pro změnu nastavení, správu skriptů nebo synchronizaci zdrojů.';

  @override
  String get configModeSimple => 'Jednoduché';

  @override
  String get configModeAdvanced => 'Pokročilé';

  @override
  String get configReadonly => 'Pouze pro čtení';

  @override
  String get configAdvancedCardTitle => 'Pokročilé úpravy';

  @override
  String configAdvancedCardBody(String path) {
    return '$path byl upraven ručně, takže jednoduché ovládací prvky jsou skryty, aby byly vaše změny zachovány.';
  }

  @override
  String get configOpenRawFile => 'Otevřít v editoru';

  @override
  String get configOpenFile => 'Otevřít soubor';

  @override
  String get configConflictBanner =>
      'Tento soubor byl změněn jinde. Před uložením jej znovu načtěte.';

  @override
  String get configReload => 'Znovu načíst';

  @override
  String get configSave => 'Uložit';

  @override
  String configSaved(String path) {
    return 'Uloženo $path';
  }

  @override
  String get configRawEditorSlice2bNote =>
      'Editor prostého textu, který vás upozorní, pokud byl soubor změněn jinde.';

  @override
  String get configValidationErrors => 'Nalezené problémy';

  @override
  String get configMakeConfSection => 'Obecná nastavení aktualizace';

  @override
  String get configFilesSection => 'Konfigurační soubory';

  @override
  String get configAcceptKeywords => 'Aktualizační kanály';

  @override
  String get configFeatures => 'Další možnosti';

  @override
  String get configFeatureLocked => 'Vždy zapnuto';

  @override
  String get configMakeOpts => 'Paralelní stahování a sestavování';

  @override
  String configMakeOptsOutOfRange(String raw, int max) {
    return 'Aktuální hodnota $raw překračuje maximální hodnotu posuvníku $max a zůstane nedotčena, dokud ji nezměníte.';
  }

  @override
  String configMakeOptsCurrent(String raw) {
    return 'Aktuální: $raw';
  }

  @override
  String get configMirrors => 'Zrcadla ke stažení';

  @override
  String get configAddMirror => 'Přidat URL zrcadla';

  @override
  String get configProxySection => 'Proxy';

  @override
  String get configHttpProxy => 'HTTP proxy';

  @override
  String get configHttpsProxy => 'HTTPS proxy';

  @override
  String get configSaveProxy => 'Uložit proxy';

  @override
  String get configHooksTitle => 'Vlastní skripty';

  @override
  String get configHooksBody =>
      'Skripty, které se spouštějí automaticky při určitých okamžicích, například po synchronizaci zdrojů nebo instalaci aplikace. Můžete zapínat nebo vypínat celé soubory či jednotlivé kroky.';

  @override
  String get configHooksExposedPhases => 'Okamžiky, kdy lze skripty spustit';

  @override
  String get configHooksEmpty => 'Žádné vlastní skripty zatím.';

  @override
  String get configHooksFileEnabled => 'Soubor povolen';

  @override
  String get configHooksFileHidden => 'Vypnuto';

  @override
  String get configHooksMayAbort => 'Může zastavit operaci';

  @override
  String get configEntriesEmpty => 'Zatím zde nic není.';

  @override
  String get configAddAtom => 'Přidat aplikaci';

  @override
  String get configAddSet => 'Přidat sadu';

  @override
  String get configSetName => 'Název sady';

  @override
  String get configAtomLabel =>
      'Název balíčku aplikace (např. android/app/org.example)';

  @override
  String get configTags => 'Štítky';

  @override
  String get configAddTag => 'Přidat štítek';

  @override
  String get configTagFavorite => 'Oblíbené';

  @override
  String get configNotes => 'Poznámky';

  @override
  String get configEditNote => 'Upravit poznámku';

  @override
  String get configNoteHint => 'Nechat prázdné pro odstranění poznámky';

  @override
  String configEntryVersion(String version) {
    return 'Verze: $version';
  }

  @override
  String configEntryPinned(String version) {
    return 'Připnuté: $version';
  }

  @override
  String get configMaskNotice =>
      'Ignorované aplikace jsou přeskočeny při kontrole aktualizací. To je oddělené od připnutí verze.';

  @override
  String get configWorld => 'Sledované aplikace';

  @override
  String get configWorldSets => 'Skupiny aplikací';

  @override
  String get configWorldSetsHint => 'Pojmenované skupiny sledovaných aplikací.';

  @override
  String get configRepoSync => 'Zdrojové synchronizace';

  @override
  String get configRepoSyncRunning => 'Probíhá synchronizace zdrojů…';

  @override
  String configRepoSyncDone(int synced, int skipped, int failed) {
    return 'Synchronizováno $synced · Přeskočeno $skipped · Selhalo $failed';
  }

  @override
  String get configRepoSyncPartialFailure =>
      'Některé zdroje se nepodařilo synchronizovat';

  @override
  String get configRepoSyncSynced => 'Synchronizováno';

  @override
  String get configRepoSyncSkipped => 'Přeskočeno';

  @override
  String get configRepoSyncFailed => 'Nepodařilo se';

  @override
  String get configRepoSyncChanged => 'Změněno';

  @override
  String get configRepoSyncEmpty => 'Žádné zdroje nebyly synchronizovány.';

  @override
  String configLoadFailed(String error) {
    return 'Nepodařilo se načíst: $error';
  }

  @override
  String get configClose => 'Zavřít';

  @override
  String get configCancel => 'Zrušit';

  @override
  String get configDelete => 'Odstranit';

  @override
  String configLine(int line) {
    return 'Řádek $line';
  }

  @override
  String configSavedFormatted(String path) {
    return 'Uloženo a naformátováno $path';
  }

  @override
  String get configEditorUndo => 'Zpět';

  @override
  String get configEditorRedo => 'Znovu';

  @override
  String get configEditorWrap => 'Zalomení';

  @override
  String get configEditorComplete => 'Dokončit';

  @override
  String get configEditorDocs => 'Dokumentace';

  @override
  String get configEditorCheck => 'Zkontrolovat';

  @override
  String get configEditorFormatOnSave => 'Formátovat (U8)';

  @override
  String get configEditorFormatOnSaveNote =>
      'Při ukládání je soubor automaticky upraven (konzistentní odsazení, uvozovky a konce řádků).';

  @override
  String get configEditorNoDiagnostics => 'Žádné problémy';

  @override
  String configEditorErrorCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chyb',
      many: '$count chyby',
      few: '$count chyby',
      one: '1 chyba',
    );
    return '$_temp0';
  }

  @override
  String configEditorWarningCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count varování',
      one: '1 varování',
    );
    return '$_temp0';
  }

  @override
  String configEditorCursorPos(int line, int column) {
    return 'Řádek $line, Sloupec $column';
  }

  @override
  String get configEditorNoCompletions => 'Žádné návrhy na kurzoru.';

  @override
  String get configEditorNoHover => 'Pro toto místo není žádný popis.';

  @override
  String get configEditorHoverType => 'Typ';

  @override
  String get configEditorHoverDefault => 'Výchozí';

  @override
  String get configEditorHoverInvariants => 'Pravidla';

  @override
  String get configEditorSyntaxLua => 'Skript';

  @override
  String get configEditorSyntaxIni => 'Soubor nastavení';

  @override
  String get configEditorSyntaxDiff => 'Změny';

  @override
  String get configEditorSyntaxPortage => 'Seznam aplikací';

  @override
  String get configEditorSyntaxPlain => 'Prostý text';

  @override
  String get pending => 'Čeká se…';

  @override
  String get preparing => 'Připravuji…';

  @override
  String get verifying => 'Ověřování…';

  @override
  String get paused => 'Pozastaveno';

  @override
  String etaRemaining(String eta) {
    return '$eta zbývá';
  }

  @override
  String get speedStalled => 'Čekání na data…';

  @override
  String get setupSectionTitle => 'Nastavení zdroje';

  @override
  String get setupSectionBody =>
      'Nastavte vestavěné a externí zdroje. Přihlášení je volitelné a uložená hesla zůstanou bezpečně uložená na tomto zařízení.';

  @override
  String get setupPrivacyNone => 'Žádný účet';

  @override
  String get setupPrivacyAnonymous => 'Anonymní';

  @override
  String get setupPrivacyAccount => 'Účet';

  @override
  String get setupStateReady => 'Připraveno';

  @override
  String get setupStateUnconfigured => 'Vyžaduje nastavení';

  @override
  String get setupStateNeedsReauth => 'Vyžaduje přihlášení';

  @override
  String get setupStateRateLimited => 'Omezeno';

  @override
  String get setupStateNeedsRoot => 'Vyžaduje root';

  @override
  String get setupStateUnavailable => 'Nedostupné';

  @override
  String get setupStateError => 'Chyba';

  @override
  String setupRetryAfter(int seconds) {
    return 'Zkusit znovu za ${seconds}s';
  }

  @override
  String get setupRecommended => 'Doporučeno';

  @override
  String get setupQuickStart => 'Povolit bez přihlášení';

  @override
  String get setupConfigure => 'Nastavit';

  @override
  String get setupSwitchMode => 'Změnit způsob přihlášení';

  @override
  String get setupReset => 'Resetovat';

  @override
  String setupResetConfirmTitle(String provider) {
    return 'Resetovat $provider?';
  }

  @override
  String get setupResetConfirmBody =>
      'Vymaže uložené přihlašovací údaje a resetuje tento zdroj.';

  @override
  String setupResetDone(String provider) {
    return '$provider resetovat';
  }

  @override
  String setupQuickStartDone(String provider) {
    return '$provider je připraven';
  }

  @override
  String get setupThirdPartyBadge => 'Externí';

  @override
  String get setupEmpty => 'Žádné zdroje nelze momentálně nastavit.';

  @override
  String setupLoadFailed(String error) {
    return 'Nelze načíst nastavení zdroje: $error';
  }

  @override
  String setupStepRunning(String action) {
    return 'Běží $action…';
  }

  @override
  String get setupStepRun => 'Spustit';

  @override
  String get setupFieldRequired => 'Toto pole je povinné.';

  @override
  String get setupFieldInvalidPattern =>
      'Hodnota neodpovídá požadovanému formátu.';

  @override
  String get setupFieldHelpLink => 'Odkaz na nápovědu';

  @override
  String get setupCopy => 'Kopírovat';

  @override
  String get setupCopied => 'Zkopírováno';

  @override
  String get setupCopyUrl => 'Kopírovat URL';

  @override
  String get setupOpenWebSignIn => 'Otevřít přihlášení';

  @override
  String get setupWebLoginCancelled =>
      'Přihlášení bylo zrušeno. Můžete to zkusit znovu kdykoli.';

  @override
  String get setupWebLoginUnavailable =>
      'Přihlášení pomocí WebView v aplikaci není na tomto hostiteli dostupné. Zkopírujte URL a dokončete externě, potom pokračujte.';

  @override
  String get setupDeviceCodeLabel => 'Ověřovací kód';

  @override
  String setupDeviceExpiresIn(int seconds) {
    return 'Platnost vyprší za ${seconds}s';
  }

  @override
  String setupDevicePollInterval(int seconds) {
    return 'Kontroluje každých ${seconds}s';
  }

  @override
  String get setupHostCapabilityOptional => 'Volitelné';

  @override
  String get setupHostCapabilityCheck => 'Ověřit toto zařízení';

  @override
  String get setupHostCapabilityGranted => 'Dostupné na tomto zařízení';

  @override
  String get setupHostCapabilityMissing => 'Nedostupné na tomto zařízení';

  @override
  String get setupChoiceRequired => 'Vyberte možnost pro pokračování.';

  @override
  String get setupRetry => 'Zkusit znovu';

  @override
  String setupUseFallback(String mode) {
    return 'Přepnout na $mode';
  }

  @override
  String get setupDone => 'Hotovo';

  @override
  String get setupClose => 'Zavřít';

  @override
  String get setupPreferences => 'Předvolby';

  @override
  String get setupCapabilities => 'Funkce';

  @override
  String get setupActiveMode => 'Aktuální způsob přihlášení';

  @override
  String setupErrorCode(String code) {
    return 'Chybový kód: $code';
  }

  @override
  String get setupStoredSecretsNotice =>
      'Hesla a přihlašovací klíče jsou ukládány přímo do zabezpečeného úložiště na tomto zařízení a nikdy nejsou zapisovány do prostých souborů nastavení.';

  @override
  String get setupRefresh => 'Aktualizovat';

  @override
  String get logsEmptyBody =>
      'Aktivita z kontrol aktualizací, stahování a synchronizace se zobrazuje zde.';

  @override
  String get logsUnavailable =>
      'Pro tuto připojení nejsou dostupné protokoly aktivit.';

  @override
  String get logsRefresh => 'Znovu načíst protokoly';

  @override
  String get logsTail => 'Načíst nové záznamy';

  @override
  String get logsCopy => 'Kopírovat záznamy';

  @override
  String get logsClear => 'Vymazat záznamy';

  @override
  String get logsClearConfirmTitle => 'Vymazat záznamy?';

  @override
  String get logsClearConfirmBody =>
      'Tímto se odstraní všechny zprávy záznamů uložené v paměti.';

  @override
  String get logsCancel => 'Zrušit';

  @override
  String logsCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zpráv protokolu',
      many: '$count zprávy protokolu',
      few: '$count zprávy protokolu',
      one: '1 zpráva protokolu',
    );
    return 'Vymazáno: $_temp0';
  }

  @override
  String logsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zpráv protokolu',
      many: '$count zprávy protokolu',
      few: '$count zprávy protokolu',
      one: '1 zpráva protokolu',
    );
    return 'Zkopírováno: $_temp0';
  }

  @override
  String get logsLevelAll => 'Vše';

  @override
  String get logsLevelInfo => 'Informace a výše';

  @override
  String get logsLevelWarn => 'Varování a chyby';

  @override
  String get logsLevelError => 'Pouze chyby';

  @override
  String get logsSearchHint => 'Filtrovat podle cíle, zprávy nebo polí';

  @override
  String logsStats(int buffered, int capacity) {
    return '$buffered z $capacity zvýrazněné';
  }

  @override
  String logsDropped(int count) {
    return '$count zahozeno od posledního sledování';
  }

  @override
  String get logsLoadFailed => 'Nepodařilo se načíst záznamy';

  @override
  String get logsRetry => 'Zkusit znovu';

  @override
  String get logsNoMatch => 'Žádné záznamy neodpovídají aktuálním filtrům';

  @override
  String get filterMagisk => 'Magisk';

  @override
  String get magiskTrackedHeader => 'Sledované moduly Magisk';

  @override
  String get magiskInstalledHeader => 'Nainstalované moduly nejsou sledovány';

  @override
  String get magiskNoTracked => 'Žádné sledované moduly Magisk.';

  @override
  String get magiskRefresh => 'Aktualizovat nainstalované moduly';

  @override
  String get magiskUnavailableTitle => 'Nainstalované moduly nejsou dostupné';

  @override
  String get magiskUnavailableBody =>
      'Nainstalované moduly Magisk/KernelSU/APatch lze zobrazit pouze na rootovaném zařízení Android s modulem správce. Sledované moduly Magisk jsou stále zobrazeny výše.';

  @override
  String get magiskInstalledEmpty =>
      'Žádné moduly Magisk nejsou nainstalovány.';

  @override
  String get magiskAllInstalledTracked =>
      'Každý nainstalovaný modul je již sledován.';

  @override
  String get magiskInstalledOnDevice => 'Nainstalováno';

  @override
  String get magiskEnabled => 'Povoleno';

  @override
  String get magiskDisabled => 'Zakázáno';

  @override
  String get magiskPendingReboot => 'Čeká na restart';

  @override
  String get magiskRemoveMarked => 'Označeno k odstranění';

  @override
  String get magiskNotTracked => 'Není sledováno';

  @override
  String get trackingOptionsTitle => 'Aktualizační nastavení';

  @override
  String get trackingUnavailable =>
      'Nastavení aktualizací není na tomto připojení dostupné.';

  @override
  String get trackingLoadFailed => 'Nepodařilo se načíst nastavení aktualizací';

  @override
  String get trackingNotTracked =>
      'Tato aplikace není sledována, takže nemá nastavení aktualizací.';

  @override
  String trackingSaveFailed(String error) {
    return 'Nepodařilo se uložit: $error';
  }

  @override
  String get trackingPinTitle => 'Nastavit aktuální verzi ručně';

  @override
  String get trackingPinBody =>
      'Pokud UpgradeAll nemůže správně přečíst nainstalovanou verzi této aplikace, zadejte verzi, kterou máte nyní. UpgradeAll ji porovná při hledání aktualizací. Toto neblokuje aktualizace.';

  @override
  String get trackingPinLabel => 'Aktuální verze';

  @override
  String get trackingPinSet => 'Uložit verzi';

  @override
  String get trackingPinClear => 'Použít zjištěnou verzi';

  @override
  String get trackingPinInvalid => 'Zadejte verzi bez mezer.';

  @override
  String get trackingEntryMissing =>
      'Nepodařilo se najít, kde je tato aplikace sledována.';

  @override
  String get trackingBetaTitle => 'Zahrnout betaverze';

  @override
  String get trackingBetaBody =>
      'Nabízet také betaverze této aplikace jako aktualizace.';

  @override
  String get trackingPrereleaseTitle => 'Zahrnout preview verze';

  @override
  String get trackingPrereleaseBody =>
      'Také nabízejte náhledové (předběžné) verze této aplikace. Beta a náhledové verze jsou vybírány zvlášť.';

  @override
  String get trackingMaskTitle => 'Ignorovat aktualizace pro tuto aplikaci';

  @override
  String get trackingMaskBody =>
      'Přestat nabízet aktualizace pro tuto aplikaci. Můžete to kdykoli znova zapnout.';

  @override
  String get trackingMaskInherited =>
      'Aktualizace pro tuto aplikaci jsou ignorovány kvůli obecné pravidlu. Změňte to v textovém editoru.';

  @override
  String get trackingTagsLabel => 'Štítky';

  @override
  String get trackingTagsHelp => 'Oddělujte značky čárkami.';

  @override
  String get trackingNoteLabel => 'Poznámka';

  @override
  String get trackingSaveTagsNotes => 'Uložit značky a poznámku';

  @override
  String get trackingOpenInEditor => 'Otevřít v textovém editoru';

  @override
  String trackingAdvancedFile(String path) {
    return 'Nastavení pro $path byla upravena ručně';
  }

  @override
  String get trackingAdvancedBody =>
      'Jednoduché ovládací prvky jsou skryty pro ručně upravená nastavení. Změňte je v textovém editoru.';

  @override
  String get discoverTitle => 'Objevovat aplikace';

  @override
  String get discoverReload => 'Znovu načíst';

  @override
  String get discoverSearchHint => 'Hledat aplikace ze svých zdrojů';

  @override
  String get discoverCategoryCoolapk => 'CoolApk';

  @override
  String get discoverTrack => 'Sledovat';

  @override
  String get discoverUntrack => 'Přestat sledovat';

  @override
  String get discoverTrackedBadge => 'Sledováno';

  @override
  String discoverTracked(String name) {
    return 'Nyní sledováno $name';
  }

  @override
  String discoverUntracked(String name) {
    return 'Přestalo se sledovat $name';
  }

  @override
  String discoverResultCount(int visible, int total) {
    return '$visible z $total aplikace';
  }

  @override
  String get discoverNoMatches => 'Žádné aplikace neodpovídají';

  @override
  String get discoverEmptyTitle => 'Žádné aplikace z vašich zdrojů zatím';

  @override
  String get discoverEmptyBody =>
      'Přidejte a synchronizujte oficiální zdroj aplikací pro prohlížení jeho aplikací.';

  @override
  String get discoverEmptyConfiguredBody =>
      'Oficiální zdroj je nastaven, ale nebyly nalezeny žádné aplikace. Synchronizujte ho a poté načtěte znovu.';

  @override
  String get discoverUnavailableTitle => 'Nelze procházet zdroje';

  @override
  String get discoverUnavailableBody =>
      'Toto připojení nemůže zobrazit seznam aplikací z vašich zdrojů.';

  @override
  String get discoverLoadFailed =>
      'Nepodařilo se načíst aplikace z vašich zdrojů';

  @override
  String get discoverOfficialTitle => 'Oficiální zdroj aplikací';

  @override
  String get discoverOfficialBody =>
      'Přidejte oficiální zdroj aplikace UpgradeAll (DUpdateSystem/UpgradeAll-rules) a synchronizujte ho.';

  @override
  String get discoverOfficialConfigured => 'Přidáno';

  @override
  String get discoverOfficialAdd => 'Přidat a synchronizovat';

  @override
  String get discoverOfficialSync => 'Synchronizovat';

  @override
  String discoverOfficialAdded(String alias) {
    return 'Přidáno a synchronizováno $alias';
  }

  @override
  String discoverOfficialSynced(String alias) {
    return 'Synchronizováno $alias';
  }

  @override
  String discoverOfficialSyncFailed(String alias, String error) {
    return 'Synchronizace $alias selhala: $error';
  }

  @override
  String get discoverRepoSynced => 'synchronizováno';

  @override
  String get discoverRepoNotSynced => 'nesynchronizováno';

  @override
  String discoverRepoBranch(String branch) {
    return 'větev $branch';
  }

  @override
  String discoverRepoBranchMismatch(String actual, String expected) {
    return 'Tento zdroj je zapnutý $actual, ale je nastaven na sledování $expected. Synchronizujte pro přepnutí.';
  }

  @override
  String discoverRepoPackageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aplikací',
      many: '$count aplikace',
      few: '$count aplikace',
      one: '1 aplikace',
    );
    return '$_temp0';
  }

  @override
  String discoverInvalidPackages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aplikací se nepodařilo načíst',
      many: '$count aplikace se nepodařilo načíst',
      few: '$count aplikace se nepodařilo načíst',
      one: '1 aplikaci se nepodařilo načíst',
    );
    return '$_temp0';
  }

  @override
  String get authorizePermission => 'Autorizovat';

  @override
  String get permissionNameNetwork => 'Přístup k síti';

  @override
  String permissionNameNetworkHost(String host) {
    return 'Přístup k síti k $host';
  }

  @override
  String permissionNameSource(String source) {
    return 'Použít zdroj $source';
  }

  @override
  String permissionNameBridge(String bridge) {
    return 'Použití $bridge můstek';
  }

  @override
  String permissionNameOther(String id) {
    return 'Oprávnění $id';
  }

  @override
  String get permissionRequiredNetwork =>
      'Vyžaduje se oprávnění k přístupu k síti';

  @override
  String permissionRequiredNamed(String names) {
    return 'Vyžaduje se oprávnění: $names';
  }

  @override
  String get permissionRequiredGeneric => 'Vyžaduje se oprávnění';

  @override
  String permissionRequiredTapToAuthorize(String summary) {
    return '$summary. Klepněte na Autorizovat pro zobrazení a udělení oprávnění.';
  }

  @override
  String get permissionRequiredDetailBody =>
      'Tento balíček nelze zkontrolovat, dokud neudělíte chybějící oprávnění. Nic není uděleno, dokud nepotvrdíte.';

  @override
  String get authorizeAttention => 'Autorizovat';

  @override
  String get summaryNeedsIntervention => 'Vyžaduje se akce';

  @override
  String summaryNeedsAttentionBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count balíčků vyžaduje pozornost',
      many: '$count balíčku vyžaduje pozornost',
      few: '$count balíčky vyžadují pozornost',
      one: '1 balíček vyžaduje pozornost',
    );
    return '$_temp0';
  }

  @override
  String get autogenPasteUrlQuickFill => 'Vložte URL pro rychlé vyplnění';

  @override
  String get autogenSupportedSources => 'Přidat z';

  @override
  String get autogenGithubSource => 'Projekt GitHub';

  @override
  String get autogenGitlabSource => 'Projekt GitLab';

  @override
  String get autogenCodebergSource => 'Projekt na Codebergu';

  @override
  String get autogenGiteaSource => 'Projekt na Gitea / Forgejo';

  @override
  String get autogenGitSource => 'Repozitář Git (tagy / .zip)';

  @override
  String get autogenGitSourceBody =>
      'Sledovat tagy ve vzdáleném repozitáři Git a stahovat zdrojový kód jako archiv .zip';

  @override
  String get autogenGiteaHost => 'Hostitel Gitea / Forgejo';

  @override
  String get autogenGitRemoteUrl => 'URL vzdáleného repozitáře Git';

  @override
  String get autogenGitRemoteUrlHelp =>
      'Podporuje https://, http://, git://, ssh:// a git@host:owner/repo.git';

  @override
  String get autogenGitSourceIdOptional =>
      'ID zdroje pro přiřazení klíče SSH (volitelné)';

  @override
  String get autogenGitIsolatedSshKeys =>
      'Pro tento zdroj používat pouze izolované klíče SSH';

  @override
  String autogenForgeSourceBody(String forge) {
    return 'Sledovat aplikaci pro Android publikovanou v $forge vydání';
  }

  @override
  String get autogenInstalledSourceTitle => 'Aplikace na tomto zařízení';

  @override
  String get autogenInstalledSourceBody =>
      'Najít nainstalované aplikace, které může UpgradeAll udržovat aktuální, včetně aplikací z F-Droid';

  @override
  String get autogenUrlLabel => 'URL projektu';

  @override
  String get autogenUrlNotMatched =>
      'Tato URL neodpovídá projektu na GitHubu nebo GitLabu';

  @override
  String autogenForgeFormDescription(String forge) {
    return 'Zadejte $forge projekt a název balíčku Android jeho aplikace.';
  }

  @override
  String get autogenPickInstalledApp => 'Vyberte nainstalovanou aplikaci';

  @override
  String get autogenSearchInstalledApps =>
      'Hledat podle názvu aplikace nebo balíčku';

  @override
  String get autogenIncludeSystemApps => 'Zahrnout systémové aplikace';

  @override
  String get autogenNoInstalledApps =>
      'Žádné nainstalované aplikace nejsou k dispozici. Název balíčku můžete zadat ručně.';

  @override
  String autogenOwnerLabel(String forge) {
    return '$forge vlastník';
  }

  @override
  String autogenRepositoryLabel(String forge) {
    return '$forge repozitář';
  }

  @override
  String get autogenCheckRepository => 'Zkontrolovat';

  @override
  String get autogenRepoChecking => 'Kontrola…';

  @override
  String get autogenRepoExists => 'Repozitář existuje';

  @override
  String get autogenRepoNotFound => 'Úložiště nenalezeno';

  @override
  String get autogenRepoCheckNeedsInput =>
      'Nejprve zadejte vlastníka a úložiště';

  @override
  String get autogenRepoCheckFailed => 'Nelze ověřit úložiště';

  @override
  String get autogenGitlabHost =>
      'Hostitel GitLab (volitelné, pro vlastní hosting)';

  @override
  String get autogenDisplayNameOptional => 'Zobrazované jméno (volitelné)';

  @override
  String get autogenPreview => 'Náhled';

  @override
  String get autogenInputIncomplete =>
      'Zadejte vlastníka, úložiště a název balíčku Android.';

  @override
  String autogenPreviewSummary(int candidates, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      candidates,
      locale: localeName,
      other: '$candidates aplikací k přidání',
      many: '$candidates aplikace k přidání',
      few: '$candidates aplikace k přidání',
      one: '1 aplikace k přidání',
      zero: 'Žádné nové aplikace k přidání',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: ' · $skipped nepřidáno',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get backgroundLoading => 'Načítání nastavení kontroly na pozadí…';

  @override
  String get backgroundAndroidOnly =>
      'Pravidelné kontroly na pozadí a oznámení jsou k dispozici na Androidu.';

  @override
  String get backgroundInterval => 'Interval kontroly';

  @override
  String backgroundEveryHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Každých $hours hodin',
      many: 'Každých $hours hodiny',
      few: 'Každé $hours hodiny',
      one: 'Každou hodinu',
    );
    return '$_temp0';
  }

  @override
  String get backgroundWifiOnly => 'Pouze Wi-Fi';

  @override
  String get backgroundWifiOnlyBody =>
      'Spouštět kontroly na pozadí pouze na nesmluvních sítích.';

  @override
  String get backgroundChargingOnly => 'Jen při nabíjení';

  @override
  String get backgroundNotify => 'Oznámit o aktualizacích';

  @override
  String get backgroundNotifyBody =>
      'Zobrazit oznámení, když kontrola na pozadí nalezne aktualizace.';

  @override
  String get backgroundNotifications => 'Oznámení';

  @override
  String get backgroundNotificationsAllowed => 'Povolené';

  @override
  String get backgroundNotificationsBlocked => 'Blokované';

  @override
  String get backgroundNotificationsAllowedBody =>
      'UpgradeAll může zobrazovat oznámení o aktualizacích a stahování.';

  @override
  String get backgroundNotificationsBlockedBody =>
      'Oznámení jsou blokována. Kontroly na pozadí stále běží, ale žádné oznámení se nezobrazí.';

  @override
  String get backgroundAllow => 'Povolit';

  @override
  String get backgroundWaiting => 'Čekání…';

  @override
  String get backgroundRunNow => 'Zkontrolovat nyní';

  @override
  String get backgroundRunNowBody =>
      'Proveďte jedinou kontrolu aktualizací na pozadí.';

  @override
  String get backgroundRunScheduled =>
      'Kontrola na pozadí naplánována. Výsledky se zobrazí jako oznámení.';

  @override
  String get backgroundRunUnavailable =>
      'Kontroly na pozadí nejsou na této platformě k dispozici.';

  @override
  String backgroundLastCheck(int updates, int checked) {
    String _temp0 = intl.Intl.pluralLogic(
      updates,
      locale: localeName,
      other: 'Poslední kontrola: $updates aktualizací',
      many: 'Poslední kontrola: $updates aktualizace',
      few: 'Poslední kontrola: $updates aktualizace',
      one: 'Poslední kontrola: 1 aktualizace',
      zero: 'Poslední kontrola: žádné aktualizace',
    );
    String _temp1 = intl.Intl.pluralLogic(
      checked,
      locale: localeName,
      other: '$checked aplikacích',
      many: '$checked aplikace',
      few: '$checked aplikacích',
      one: '1 aplikaci',
    );
    return '$_temp0 v $_temp1';
  }

  @override
  String backgroundLastCheckFailed(String error) {
    return 'Poslední kontrola selhala: $error';
  }

  @override
  String get installMethodTitle => 'Jak nainstalovat aplikace';

  @override
  String get installMethodSystem => 'Systémový instalátor';

  @override
  String get installMethodShizuku => 'Shizuku';

  @override
  String get installMethodRoot => 'Root';

  @override
  String get installMethodSystemBody =>
      'Android vás požádá o potvrzení každé instalace.';

  @override
  String get installMethodShizukuBody =>
      'Instaluje bez potřeby potvrzení, pomocí aplikace Shizuku. Root není potřeba.';

  @override
  String get installMethodRootBody => 'Instaluje tiše pomocí root přístupu.';

  @override
  String get installShizukuNotReady =>
      'Shizuku je vybráno, ale ještě není připraveno.';

  @override
  String installShizukuNotReadyDetail(String detail) {
    return 'Shizuku je vybráno, ale ještě není připraveno: $detail';
  }

  @override
  String get installRootNotReady =>
      'Root je vybráno, ale root přístup není k dispozici. Instalace selžou, dokud nebude root přístup udělen.';

  @override
  String get installShizukuTitle => 'Shizuku';

  @override
  String get installRootTitle => 'Root přístup';

  @override
  String get installShizukuUnavailable =>
      'Stav Shizuku není na této platformě k dispozici.';

  @override
  String get installGrant => 'Udělit';

  @override
  String get statusReady => 'Připraveno';

  @override
  String get statusPermissionRequired => 'Povolení potřebné';

  @override
  String get statusPermissionDenied => 'Povolení odepřeno';

  @override
  String get statusNotRunning => 'Neběží';

  @override
  String get statusAvailableLabel => 'K dispozici';

  @override
  String get statusUnavailableLabel => 'Nedostupné';

  @override
  String get shizukuReady => 'Shizuku je připraven.';

  @override
  String get shizukuReadyRoot =>
      'Shizuku je připraven (běží s root oprávněním).';

  @override
  String get shizukuPermissionDenied =>
      'Povolení Shizuku bylo odepřeno. Povolit UpgradeAll v aplikaci Shizuku.';

  @override
  String get shizukuPermissionRequired =>
      'Shizuku běží. Udělit oprávnění UpgradeAll k instalaci přes Shizuku.';

  @override
  String get shizukuNotRunning =>
      'Shizuku je nainstalován, ale neběží. Spusťte Shizuku a zkuste to znovu.';

  @override
  String get shizukuNotInstalled => 'Shizuku není nainstalován.';

  @override
  String get installAutoDelete => 'Smazat stažený soubor po instalaci';

  @override
  String get installAutoDeleteBody =>
      'Jsou odstraněny pouze stažené instalační soubory uložené aplikací UpgradeAll v její vlastní mezipaměti stahování a pouze po úspěšné instalaci.';

  @override
  String get deviceEdit => 'Upravit zařízení';

  @override
  String get deviceEditAction => 'Upravit';

  @override
  String get deviceViewPackages => 'Zobrazit aplikace';

  @override
  String get deviceAddressHelp =>
      'Zadejte hostitel:port, tcp://hostitel:port nebo http(s)://hostitel:port';

  @override
  String get deviceTokenLabel => 'Přístupové heslo (volitelné)';

  @override
  String get deviceTokenHelp =>
      'Potřebné pouze, pokud druhé zařízení vyžaduje heslo. Bezpečně uloženo na tomto zařízení.';

  @override
  String get deviceTestConnection => 'Otestovat připojení';

  @override
  String get deviceInvalidAddress =>
      'Zadejte platnou adresu zařízení, například tcp://192.168.1.20:7420.';

  @override
  String get deviceNameRequired => 'Zadejte název zařízení.';

  @override
  String deviceConnectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sledovaných aplikací',
      many: '$count sledované aplikace',
      few: '$count sledované aplikace',
      one: '1 sledovaná aplikace',
      zero: 'žádné sledované aplikace',
    );
    return 'Připojeno: $_temp0.';
  }

  @override
  String get discoverBrowse => 'Procházet aplikace ze zdrojů';

  @override
  String get discoverBrowseBody =>
      'Najděte aplikace ve zdrojích, které jste přidali, a sledujte je.';

  @override
  String get setupPermissionsGranted => 'Oprávnění udělena';

  @override
  String setupPermissionsPending(int count) {
    return '$count oprávnění čekají';
  }

  @override
  String deviceConnectedCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sledovaných aplikací',
      many: '$count sledované aplikace',
      few: '$count sledované aplikace',
      one: '1 sledovaná aplikace',
      zero: 'žádné sledované aplikace',
    );
    return 'Připojeno · $_temp0';
  }

  @override
  String deviceUnreachable(String reason) {
    return 'Nepodařilo se připojit: $reason';
  }

  @override
  String deviceUnreachableShort(String reason) {
    return 'Nepodařilo se připojit · $reason';
  }

  @override
  String get deviceUnknownError => 'neznámá chyba';

  @override
  String get deviceInvalidEndpointStatus => 'Neplatná adresa zařízení.';

  @override
  String get deviceNotTested => 'Ještě netestováno.';

  @override
  String get deviceNoPackages => 'Na tomto zařízení nejsou sledované aplikace.';

  @override
  String get close => 'Zavřít';

  @override
  String get save => 'Uložit';

  @override
  String get backupLocalSection => 'Zálohujte do souboru';

  @override
  String get backupLocalBody =>
      'Uloží vaše nastavení, zdroje, vlastní skripty a sledované aplikace. Hesla, přihlašovací klíče a jiné tajné údaje jsou uchovávány v zabezpečeném úložišti na tomto zařízení a pro vaši bezpečnost nejsou zahrnuta do záloh.';

  @override
  String get backupExport => 'Exportovat zálohu';

  @override
  String get backupRestoreFile => 'Obnovit ze souboru';

  @override
  String get backupNeedsService =>
      'Záloha není k dispozici, protože služba UpgradeAll není připojena.';

  @override
  String get restoreNeedsService =>
      'Obnovení není k dispozici, protože služba UpgradeAll není připojena.';

  @override
  String get backupNothingToSave => 'Zatím není nic k zálohování.';

  @override
  String backupReadFailed(String error) {
    return 'Nepodařilo se přečíst vaše nastavení: $error';
  }

  @override
  String get backupExportCancelled => 'Export zrušen.';

  @override
  String get backupExportFailed => 'Export selhal.';

  @override
  String backupTextTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count souborů',
      many: '$count souboru',
      few: '$count soubory',
      one: '1 soubor',
    );
    return 'Záloha ($_temp0)';
  }

  @override
  String get backupTextNote =>
      'Výběr souboru je k dispozici pouze na Androidu. Zkopírujte tento text zálohy a uložte jej na bezpečné místo.';

  @override
  String get backupPasteTitle => 'Vložit zálohu';

  @override
  String get backupPasteHint => 'Vložte obsah souboru zálohy UpgradeAll';

  @override
  String get continueAction => 'Pokračovat';

  @override
  String get restoreCancelled => 'Obnovení zrušeno.';

  @override
  String get restoreOpenFailed => 'Nepodařilo se otevřít soubor zálohy.';

  @override
  String get restoreConfirmTitle => 'Obnovit zálohu?';

  @override
  String restoreConfirmBody(String source, int count, String created) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count souborů',
      many: '$count souboru',
      few: '$count soubory',
      one: '1 soubor',
    );
    return '$source obsahuje $_temp0$created.\n\nObnovení nahradí odpovídající nastavení v tomto zařízení. Nastavení, která v záloze nejsou, zůstanou zachována.';
  }

  @override
  String restoreCreatedAt(String date) {
    return ' (vytvořeno $date)';
  }

  @override
  String get restoreAction => 'Obnovit';

  @override
  String get restoreSourceFile => 'Záloha';

  @override
  String restoreSourceWebdav(String name) {
    return 'WebDAV záloha $name';
  }

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count souborů',
      many: '$count souboru',
      few: '$count soubory',
      one: '1 soubor',
    );
    return 'Obnoveno: $_temp0.';
  }

  @override
  String restorePartial(int restored, int failed, String details) {
    String _temp0 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored souborů',
      many: '$restored souboru',
      few: '$restored soubory',
      one: '1 soubor',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed se nezdařilo',
      many: '$failed se nezdařilo',
      few: '$failed se nezdařily',
      one: '1 se nezdařil',
    );
    return 'Obnoveno: $_temp0, $_temp1: $details';
  }

  @override
  String get backupInvalidEmpty => 'Soubor je prázdný.';

  @override
  String get backupInvalidTooLarge => 'Soubor zálohy je příliš velký.';

  @override
  String get backupInvalidJson =>
      'Toto není platná záloha UpgradeAll (soubor je poškozený nebo není zálohou).';

  @override
  String get backupInvalidFormat => 'Toto není platná záloha UpgradeAll.';

  @override
  String get backupInvalidNotBackup => 'Tento soubor není zálohou UpgradeAll.';

  @override
  String backupInvalidVersion(String version) {
    return 'Tato záloha byla vytvořena novější verzí UpgradeAll (verze $version). Aktualizujte UpgradeAll a zkuste to znovu.';
  }

  @override
  String get backupInvalidNoFiles => 'Záloha neobsahuje seznam souborů.';

  @override
  String get backupInvalidBadEntry => 'Záloha obsahuje poškozený obsah.';

  @override
  String get backupInvalidEntryFields =>
      'Záloha obsahuje část bez cesty nebo obsahu.';

  @override
  String backupInvalidPath(String path) {
    return 'Záloha obsahuje soubor, který nepatří do nastavení UpgradeAll: $path';
  }

  @override
  String backupInvalidDuplicate(String path) {
    return 'Záloha uvádí $path dvakrát.';
  }

  @override
  String get backupInvalidEmptyFiles => 'Záloha neobsahuje žádné soubory.';

  @override
  String get webdavSection => 'WebDAV (online úložiště)';

  @override
  String get webdavUnavailable =>
      'Záloha WebDAV je k dispozici pouze v aplikaci pro Android.';

  @override
  String get webdavUrl => 'Adresa serveru';

  @override
  String get webdavPath => 'Složka na serveru (volitelné)';

  @override
  String get webdavFilename => 'Název souboru zálohy';

  @override
  String get webdavUsername => 'Uživatelské jméno (volitelné)';

  @override
  String get webdavPassword => 'Heslo (volitelné)';

  @override
  String get webdavPasswordStored =>
      'Heslo je bezpečně uloženo na tomto zařízení. Nechte prázdné pro jeho zachování.';

  @override
  String get webdavPasswordNotStored => 'Bezpečně uloženo na tomto zařízení.';

  @override
  String get webdavRemovePassword => 'Odstranit uložené heslo';

  @override
  String get webdavUpload => 'Zálohovat na WebDAV';

  @override
  String get webdavRestore => 'Obnovit z WebDAV';

  @override
  String get webdavList => 'Zobrazit zálohy';

  @override
  String get webdavSaved => 'Nastavení WebDAV uloženo.';

  @override
  String get webdavPasswordRemoved => 'Uložené heslo WebDAV odstraněno.';

  @override
  String get webdavConnected => 'Připojeno k serveru WebDAV.';

  @override
  String get webdavConnectFailed => 'Nepodařilo se připojit k serveru WebDAV.';

  @override
  String webdavUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count souborů',
      many: '$count souboru',
      few: '$count soubory',
      one: '1 soubor',
    );
    return 'Záloha nahrána ($_temp0).';
  }

  @override
  String get webdavUploadFailed => 'Nahrávání na WebDAV selhalo.';

  @override
  String get webdavDownloadFailed => 'Nepodařilo se stáhnout zálohu z WebDAV.';

  @override
  String get webdavListFailed => 'Nepodařilo se vypsat zálohy na WebDAV.';

  @override
  String get webdavNoBackups => 'V složce WebDAV nebyly nalezeny žádné zálohy.';

  @override
  String webdavFoundBackups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bylo nalezeno $count záloh. Klepněte na jednu pro obnovení.',
      many: 'Bylo nalezeno $count zálohy. Klepněte na jednu pro obnovení.',
      few: 'Byly nalezeny $count zálohy. Klepněte na jednu pro obnovení.',
      one: 'Byla nalezena 1 záloha. Klepněte na ni pro obnovení.',
    );
    return '$_temp0';
  }

  @override
  String get configFileMakeConf => 'Obecná nastavení aktualizace';

  @override
  String get configFileMakeConfBody =>
      'Aktualizovat kanály, další možnosti, zrcadla a proxy';

  @override
  String get configFileMakeGlobals => 'Výchozí nastavení';

  @override
  String get configFileMakeGlobalsBody =>
      'Vestavěné výchozí hodnoty použité, když jste nenastavili žádnou hodnotu';

  @override
  String get configFileMakeDefaults => 'Výchozí nastavení';

  @override
  String get configFileMakeDefaultsBody =>
      'Výchozí hodnoty dodané vybraným výchozím nastavením';

  @override
  String get configFileEnv => 'Nastavení prostředí';

  @override
  String get configFileEnvBody =>
      'Další nastavení předaná stahování a skriptům';

  @override
  String get configFileBashrc => 'Instalovat skripty';

  @override
  String get configFileBashrcBody =>
      'Skripty, které se spouštějí při přípravě nebo instalaci aplikace';

  @override
  String get configFileEnvHook => 'Skripty prostředí pro jednotlivé aplikace';

  @override
  String get configFileEnvHookBody =>
      'Skripty, které mění nastavení konkrétních aplikací';

  @override
  String get configFilePostsync => 'Skripty po synchronizaci';

  @override
  String get configFilePostsyncBody =>
      'Skripty, které se spouštějí po synchronizaci zdrojů';

  @override
  String get configFileRepoPostsync =>
      'Skripty po synchronizaci specifické pro zdroj';

  @override
  String get configFileRepoPostsyncBody =>
      'Skripty, které spouští zdroj po jeho synchronizaci';

  @override
  String get configFilePatch => 'Opravy';

  @override
  String get configFilePatchBody =>
      'Vlastní změny aplikované na aplikace před instalací';

  @override
  String get configFilePackageMask => 'Ignorované aplikace';

  @override
  String get configFilePackageMaskBody =>
      'Aplikace a verze, které se přeskočí při kontrole aktualizací';

  @override
  String get configFilePackageUnmask => 'Aplikace, které již nejsou ignorovány';

  @override
  String get configFilePackageUnmaskBody =>
      'Aplikace, které by měly dostávat aktualizace, i když je obecné pravidlo ignoruje';

  @override
  String get configFileAcceptKeywords =>
      'Aktualizační kanály pro jednotlivé aplikace';

  @override
  String get configFileAcceptKeywordsBody =>
      'Které vydavatelské kanály každá aplikace přijímá, například beta verze';

  @override
  String get configFilePackageUse => 'Možnosti pro jednotlivé aplikace';

  @override
  String get configFilePackageUseBody =>
      'Možnosti platné pouze pro konkrétní aplikace';

  @override
  String get configFilePackageEnv => 'Nastavení pro jednotlivé aplikace';

  @override
  String get configFilePackageEnvBody =>
      'Konfigurační soubory použité pouze pro konkrétní aplikace';

  @override
  String get configFilePackageLicense => 'Licence pro jednotlivé aplikace';

  @override
  String get configFilePackageLicenseBody =>
      'Které licence jsou přijímány pro konkrétní aplikace';

  @override
  String get configFileMirrors => 'Zrcadla ke stažení';

  @override
  String get configFileMirrorsBody => 'Alternativní servery ke stažení';

  @override
  String get configFileWorldBody =>
      'Aplikace, které UpgradeAll udržuje aktuální';

  @override
  String get configFileWorldSetsBody => 'Skupiny sledovaných aplikací';

  @override
  String configFileSet(String name) {
    return 'Skupina aplikací: $name';
  }

  @override
  String get configFileSetBody => 'Aplikace v této skupině';

  @override
  String get configFileReposConf => 'Zdroje aplikace';

  @override
  String get configFileReposConfBody => 'Odkud se stahují seznamy aplikací';

  @override
  String get configFilePermissions => 'Povolení zdrojů';

  @override
  String get configFilePermissionsBody =>
      'Která povolení jste udělili pro zdroje a skripty';

  @override
  String get configFileOther => 'Jiný konfigurační soubor';

  @override
  String get configKeywordStable => 'Stabilní verze';

  @override
  String get configKeywordBeta => 'Beta verze';

  @override
  String get configKeywordPrerelease => 'Náhledové verze';

  @override
  String get configKeywordAll => 'Všechny kanály';

  @override
  String get configFeatureUserpriv => 'Spouštět sestavení s omezenými právy';

  @override
  String get configFeatureTest => 'Spouštět testy aplikací při sestavování';

  @override
  String get configFeatureUnknownWarn => 'Varovat před neznámými možnostmi';

  @override
  String get hookPhasePkgPretend => 'Před kontrolou instalace';

  @override
  String get hookPhasePkgSetup => 'Před přípravou instalace';

  @override
  String get hookPhasePkgNofetch => 'Když chybí stahování';

  @override
  String get hookPhaseSrcUnpack => 'Při rozbalování';

  @override
  String get hookPhaseSrcPrepare => 'Při přípravě souborů';

  @override
  String get hookPhaseSrcInstall => 'Při instalaci souborů';

  @override
  String get hookPhasePkgPreinst => 'Těsně před instalací';

  @override
  String get hookPhasePkgPostinst => 'Těsně po instalaci';

  @override
  String get hookPhasePostsync => 'Po synchronizaci zdrojů';

  @override
  String get hookPhaseRepoPostsync => 'Po synchronizaci zdroje';

  @override
  String hookErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chyb',
      many: '$count chyby',
      few: '$count chyby',
      one: '1 chyba',
    );
    return '$_temp0';
  }

  @override
  String get diagSeverityError => 'Chyba';

  @override
  String get diagSeverityWarning => 'Upozornění';

  @override
  String get diagSeverityInfo => 'Informace';

  @override
  String diagPosition(int line, int column) {
    return 'Řádek $line, sloupec $column';
  }

  @override
  String get configMessageUnknown =>
      'UpgradeAll nahlásil problém s tímto souborem.';

  @override
  String get cfgMsgConfigAcceptKeywordsDescription =>
      'Které distribuční kanály přijmout, například stabilní, beta nebo preview verze.';

  @override
  String get cfgMsgConfigAcceptLicenseDescription =>
      'Které licence jsou přijímány.';

  @override
  String get cfgMsgConfigDistdirDescription =>
      'Složka, kam se ukládají stažené soubory.';

  @override
  String get cfgMsgConfigEmergeDefaultOptsDescription =>
      'Výchozí možnosti používané při instalaci.';

  @override
  String get cfgMsgConfigFeaturesDescription =>
      'Další možnosti, které mění, jak probíhá instalace a kompilace.';

  @override
  String get cfgMsgConfigFeaturesTestDescription =>
      'Spustit testy aplikace během kompilace.';

  @override
  String get cfgMsgConfigFeaturesUnknownFeaturesWarnDescription =>
      'Varovat, když možnost není rozpoznána.';

  @override
  String get cfgMsgConfigFeaturesUserprivDescription =>
      'Spouštět kompilace s omezenými oprávněními pro bezpečnost.';

  @override
  String get cfgMsgConfigGentooMirrorsDescription =>
      'Alternativní servery používané pro stahování.';

  @override
  String get cfgMsgConfigMakeoptsDescription =>
      'Kolik úloh může běžet současně.';

  @override
  String get cfgMsgConfigNotesDescription =>
      'Osobní poznámka připojená k sledované aplikaci.';

  @override
  String get cfgMsgConfigPortageLogdirDescription =>
      'Složka, kde jsou ukládány logy kompilace.';

  @override
  String get cfgMsgConfigPortageTmpdirDescription =>
      'Složka používaná pro dočasné soubory během kompilace.';

  @override
  String get cfgMsgConfigReposConfPriorityDescription =>
      'Když se zdroje překrývají, vyhrává ten s vyšší prioritou.';

  @override
  String get cfgMsgConfigReposConfSyncHooksOnlyOnChangeDescription =>
      'Spouštět skripty po synchronizaci pouze tehdy, když se zdroj skutečně změnil.';

  @override
  String get cfgMsgConfigTagsDescription =>
      'Štítky, které připojujete k sledovaným aplikacím.';

  @override
  String get cfgMsgConfigUseDescription =>
      'Volitelné funkce, které lze zapnout nebo vypnout.';

  @override
  String get cfgMsgConfigUseOrderDescription =>
      'Pořadí, ve kterém se nastavují funkce.';

  @override
  String get cfgMsgHookApiEapplyUserDescription =>
      'Aplikuje vaše záplaty na aplikaci.';

  @override
  String get cfgMsgHookApiGetterBuiltinDescription =>
      'Vestavěné pomocné funkce pro skripty.';

  @override
  String get cfgMsgHookCtxAbortDescription => 'Zastaví aktuální operaci.';

  @override
  String get cfgMsgHookCtxHostHttpGetDescription =>
      'Stáhne obsah z webové adresy.';

  @override
  String get cfgMsgHookCtxLogDescription =>
      'Zapíše zprávu do protokolu činnosti.';

  @override
  String get cfgMsgHookCtxWorkDirDescription =>
      'Složka, ve které skript pracuje.';

  @override
  String get cfgMsgHookDisabledMarkerDescription =>
      'Označí krok skriptu jako vypnutý.';

  @override
  String get cfgMsgWorldPinVersionDescription =>
      'Verze, kterou jste zadali ručně pro porovnání aktualizací.';

  @override
  String get cfgMsgConfigDownloadAutoRetryMaxAttemptsDescription =>
      'Kolikrát se opakuje selhané stahování.';

  @override
  String get cfgMsgConfigDownloadResumeDescription =>
      'Pokračovat v přerušených stahováních místo restartování.';

  @override
  String get cfgMsgConfigDownloadRetryBackoffMsDescription =>
      'Jak dlouho čekat před opakováním selhaného stahování.';

  @override
  String get cfgMsgConfigFetchcommandDescription =>
      'Vlastní příkaz používaný ke stahování souborů.';

  @override
  String get cfgMsgConfigResumecommandDescription =>
      'Vlastní příkaz používaný k pokračování přerušených stahování.';

  @override
  String get cfgMsgConfigHttpProxyDescription =>
      'Proxy server používaný pro stahování přes HTTP.';

  @override
  String get cfgMsgConfigHttpsProxyDescription =>
      'Proxy server používaný pro stahování přes HTTPS.';

  @override
  String get cfgMsgConfigMirrorsDescription =>
      'Alternativní servery ke stahování.';

  @override
  String get cfgMsgConfigPackageAcceptKeywordsDescription =>
      'Kanály vydání povolené pro konkrétní aplikace.';

  @override
  String get cfgMsgConfigPackageEnvDescription =>
      'Nastavení používaná pro konkrétní aplikace.';

  @override
  String get cfgMsgConfigPackageLicenseDescription =>
      'Licence akceptované pro konkrétní aplikace.';

  @override
  String get cfgMsgConfigPackageMaskDescription =>
      'Aplikace a verze ignorované při kontrole aktualizací.';

  @override
  String get cfgMsgConfigPackageUnmaskDescription =>
      'Aplikace, které opět obdrží aktualizace.';

  @override
  String get cfgMsgConfigPackageUseDescription =>
      'Možnosti pro konkrétní aplikace.';

  @override
  String get cfgMsgConfigPermissionsDescription =>
      'Povolená oprávnění pro zdroje a skripty.';

  @override
  String get cfgMsgConfigReposConfDescription =>
      'Zdroje aplikace, ze kterých UpgradeAll stahuje.';

  @override
  String get cfgMsgConfigReposConfAdvancedAttributesNote =>
      'Tento zdroj používá extra nastavení, která lze upravovat pouze jako text.';

  @override
  String get cfgMsgConfigReposConfBooleanDescription => 'Nastavení ano/ne.';

  @override
  String get cfgMsgConfigSetsDescription =>
      'Pojmenované skupiny sledovaných aplikací.';

  @override
  String get cfgMsgConfigWorldDescription =>
      'Aplikace, které UpgradeAll udržuje aktuální.';

  @override
  String get cfgMsgConfigWorldSetsDescription =>
      'Skupiny sledovaných aplikací.';

  @override
  String get cfgMsgConfigAdvanced => 'Tento soubor byl přizpůsoben ručně.';

  @override
  String get cfgMsgConfigAdvancedMember =>
      'Soubor v této složce byl přizpůsoben ručně.';

  @override
  String get cfgMsgConfigAlwaysAdvancedHook =>
      'Skripty jsou vždy upravovány jako text.';

  @override
  String get cfgMsgConfigAlwaysAdvancedPatch =>
      'Záplaty jsou vždy upravovány jako text.';

  @override
  String get cfgMsgConfigConflict =>
      'Tento soubor byl změněn jinde. Před uložením jej znovu načtěte.';

  @override
  String get cfgMsgConfigFeatureUnknown => 'Tato možnost není rozpoznána.';

  @override
  String get cfgMsgConfigFeatureUserprivForced =>
      'Spouštění sestavení s omezenými oprávněními je vždy zapnuto.';

  @override
  String get cfgMsgConfigFeaturesUserprivLocked =>
      'Spouštění sestavení s omezenými oprávněními je vždy zapnuto.';

  @override
  String get cfgMsgConfigFormatVerificationFailed =>
      'Soubor nemohl být bezpečně upraven, takže nebyl změněn.';

  @override
  String get cfgMsgConfigInvalid => 'Toto nastavení není platné.';

  @override
  String get cfgMsgConfigInvalidMakeopts =>
      'Zadejte počet paralelních úloh, například 4.';

  @override
  String get cfgMsgConfigInvalidParams => 'Požadavek nebyl platný.';

  @override
  String get cfgMsgConfigInvalidPath => 'Toto umístění souboru není platné.';

  @override
  String get cfgMsgConfigInvalidValueType => 'Tato hodnota má nesprávný typ.';

  @override
  String get cfgMsgConfigIoError => 'Soubor nelze přečíst ani zapisovat.';

  @override
  String get cfgMsgConfigLuaDisabled => 'Nastavení skriptu jsou vypnuta.';

  @override
  String get cfgMsgConfigMakeoptsNoTruncate =>
      'Hodnota nad maximem posuvníku je zachována tak, jak je.';

  @override
  String get cfgMsgConfigMissingPackageEnv =>
      'Chybí soubor s nastavením používaný aplikací.';

  @override
  String get cfgMsgConfigPackageEnvUnreadable =>
      'Soubor s nastavením používaný aplikací nelze přečíst.';

  @override
  String get cfgMsgConfigParseError =>
      'Soubor obsahuje text, kterému nebylo možné porozumět.';

  @override
  String get cfgMsgConfigReadonlyFile => 'Tento soubor nelze změnit.';

  @override
  String get cfgMsgConfigReadonlyVariable => 'Toto nastavení nelze změnit.';

  @override
  String get cfgMsgConfigSymlinkRejected =>
      'Odkazy na jiné soubory zde nejsou povoleny.';

  @override
  String get cfgMsgConfigSyntaxError => 'V tomto souboru je chyba při zápisu.';

  @override
  String get cfgMsgConfigTextStateInvalid =>
      'Tento seznam obsahuje něco, co nelze přečíst.';

  @override
  String get cfgMsgConfigUnexpectedAssignment =>
      'Zde je neočekávané nastavení.';

  @override
  String get cfgMsgConfigUnexpectedExpression => 'Zde je neočekávaný obsah.';

  @override
  String get cfgMsgConfigUnexpectedFileKind =>
      'Tento soubor není očekávaného typu.';

  @override
  String get cfgMsgConfigUnexpectedSemicolon => 'Zde je neočekávaný středník.';

  @override
  String get cfgMsgConfigUnexpectedStatement => 'Zde je neočekávaný příkaz.';

  @override
  String get cfgMsgConfigUnexpectedTarget =>
      'Tato položka odkazuje na něco neočekávaného.';

  @override
  String get cfgMsgConfigUnknownReposConfAttribute =>
      'Toto nastavení zdroje není rozpoznáno.';

  @override
  String get cfgMsgConfigUnknownVariable => 'Toto nastavení není rozpoznáno.';

  @override
  String get cfgMsgConfigUnsupportedPath => 'Tento soubor není podporován.';

  @override
  String get diagPermissionNetwork =>
      'Tato aplikace potřebuje přístup k internetu, aby mohla kontrolovat aktualizace. Povolit přístup k síti pro její zdroj.';

  @override
  String get diagPermissionGeneric =>
      'Tato aplikace potřebuje oprávnění, které dosud nebylo uděleno.';

  @override
  String get diagSourceNotFound =>
      'Zdroj aktualizace tuto aplikaci nemohl najít.';

  @override
  String get diagSourceHttpError =>
      'Nebylo možné se připojit ke zdroji aktualizace nebo došlo k chybě.';

  @override
  String get diagGeneric =>
      'UpgradeAll zaznamenal problém při kontrole této aplikace.';

  @override
  String get channelStable => 'Stabilní';

  @override
  String get channelBeta => 'Beta';

  @override
  String get channelPrerelease => 'Náhled';

  @override
  String get severityCritical => 'Kritické';

  @override
  String get severityHigh => 'Vysoké';

  @override
  String get severityMedium => 'Střední';

  @override
  String get severityLow => 'Nízké';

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
  String get autogenTitle => 'Přidat aplikace automaticky';

  @override
  String get autogenPreviewInstalled => 'Najít aplikace na tomto zařízení';

  @override
  String get autogenRefreshFdroid => 'Aktualizovat katalog F-Droid';

  @override
  String get autogenPreviewFdroid => 'Porovnat s F-Droid';

  @override
  String get autogenBridgeUnavailable =>
      'Automatické přidávání aplikací není na tomto připojení dostupné.';

  @override
  String get autogenWorking => 'Pracuji…';

  @override
  String autogenFdroidStatus(String source, int apps, int releases) {
    return 'Seznam aplikací F-Droid ($source): $apps aplikace, $releases verze';
  }

  @override
  String autogenCacheKey(String key) {
    return 'Uložený katalog: $key';
  }

  @override
  String autogenScanStats(int seen, int returned, int system, int self) {
    return 'Zkontrolováno $seen aplikace, zachováno $returned, přeskočeno $system systémové aplikace a samotné UpgradeAll ($self)';
  }

  @override
  String get autogenCandidates => 'Lze přidat';

  @override
  String get autogenSkipped => 'Přeskočeno';

  @override
  String get autogenDiagnostics => 'Problémy';

  @override
  String get autogenGithubSection => 'Generovat z GitHub úložiště';

  @override
  String get autogenGithubOwner => 'Vlastník GitHub';

  @override
  String get autogenGithubRepo => 'GitHub úložiště';

  @override
  String get autogenAndroidPackage => 'Název balíčku Android';

  @override
  String get autogenDisplayName => 'Zobrazované jméno (volitelné)';

  @override
  String get autogenPreviewGithub => 'Náhled GitHub aplikace';

  @override
  String get autogenGithubIncomplete =>
      'Vyplňte vlastníka, úložiště a název balíčku Android.';

  @override
  String get autogenFailed => 'Nepodařilo se přidat aplikace.';

  @override
  String get autogenConfirmTitle => 'Přidat tyto aplikace?';

  @override
  String autogenTargetRepo(String repo) {
    return 'Uloženo do: $repo';
  }

  @override
  String get apply => 'Přidat';

  @override
  String get setupInstalledTitle => 'Nastavit nainstalované aplikace';

  @override
  String setupPreviewUnavailable(String error) {
    return 'Nepodařilo se načíst seznam nainstalovaných aplikací: $error';
  }

  @override
  String setupApplyFailed(String error) {
    return 'Nepodařilo se uložit váš výběr: $error';
  }

  @override
  String get setupInstalledFallback => 'Nainstalováno na tomto zařízení';

  @override
  String get setupTrackSelected => 'Sledovat vybrané aplikace';

  @override
  String get setupApplying => 'Ukládám…';

  @override
  String get migrationTitle => 'Importovat ze staré verze';

  @override
  String get migrationFailed => 'Import ze staré verze selhal';

  @override
  String get migrationPreparing => 'Připravuji starou databázi aplikací';

  @override
  String get migrationNoDatabase => 'Nebyla nalezena data ze staré verze';

  @override
  String get migrationAlreadyDone => 'Starší verze již byla importována';

  @override
  String migrationImported(int count) {
    return 'Import dědictví dokončen $count záznamy';
  }

  @override
  String migrationTrackedAfter(int count) {
    return '$count sledované aplikace po importu';
  }

  @override
  String migrationMissingDefinition(String id) {
    return 'Nebyly nalezeny informace o aplikaci pro $id';
  }

  @override
  String get migrationStart => 'Spustit import';

  @override
  String get migrationRunning => 'Probíhá import…';

  @override
  String get migrationBridgeUnavailable =>
      'Import ze starší verze není na tomto připojení dostupný.';

  @override
  String get migrationReady =>
      'Přeneste aplikace, které jste sledovali v UpgradeAll 0.x.';

  @override
  String get migrationReports => 'Výsledky importu';

  @override
  String migrationReportImported(String message, int count) {
    return '$message • importováno $count';
  }

  @override
  String migrationWarning(String message) {
    return 'Poznámka: $message';
  }

  @override
  String get taskInstallAndroidOnly =>
      'Instalace je dostupná pouze v aplikaci pro Android.';

  @override
  String get taskInstalling => 'Instalace…';

  @override
  String get taskChooseSaveLocation => 'Vyberte, kam uložit…';

  @override
  String get taskOpening => 'Otevírání…';

  @override
  String get taskMoreInstallOptions => 'Další možnosti instalace';

  @override
  String get taskSaveTo => 'Uložit do…';

  @override
  String get taskOpenWith => 'Otevřít jinou aplikací';

  @override
  String get taskWorking => 'Pracuji…';

  @override
  String get taskInstall => 'Instalovat';

  @override
  String get taskSaved => 'Uloženo do zvoleného umístění.';

  @override
  String get taskModuleInstalled =>
      'Modul nainstalován. Restartujte zařízení pro aktivaci.';

  @override
  String get taskInstalled => 'Úspěšně nainstalováno.';

  @override
  String get taskOpened => 'Otevřeno jinou aplikací.';

  @override
  String get taskSaveCancelled => 'Uložení zrušeno.';

  @override
  String get taskInstallCancelled => 'Instalace zrušena.';

  @override
  String get taskSaveFailed => 'Uložení se nezdařilo';

  @override
  String get taskOpenFailed => 'Otevření se nezdařilo';

  @override
  String get taskInstallFailed => 'Instalace se nezdařila';

  @override
  String taskFailureDetail(String prefix, String detail) {
    return '$prefix: $detail';
  }

  @override
  String get show => 'Zobrazit';

  @override
  String get hide => 'Skrýt';

  @override
  String get serverUnreachable =>
      'Nelze se připojit k serveru. Zkontrolujte připojení a zkuste to znovu.';

  @override
  String get errorDetailHidden => 'Zkuste to prosím znovu.';

  @override
  String get autogenSkipDuplicate =>
      'Tato aplikace byla uvedena více než jednou.';

  @override
  String get discoverInvalidReason => 'Informace o této aplikaci nelze načíst.';

  @override
  String get setupCapCheckUpdates => 'Zkontrolovat aktualizace';

  @override
  String get setupCapDownload => 'Stáhnout';

  @override
  String get setupCapDownloadFree => 'Stáhnout bezplatné aplikace';

  @override
  String get setupCapDownloadPaid => 'Stáhnout placené aplikace';

  @override
  String get setupCapVersionHistory => 'Zobrazit předchozí verze';

  @override
  String get setupCapHigherRateLimit => 'Méně omezení požadavků';

  @override
  String get setupCapPrivateProjects => 'Přístup k soukromým projektům';

  @override
  String get setupCapInstalledVersion => 'Číst nainstalovanou verzi';

  @override
  String get setupCapInstallModule => 'Instalovat moduly';

  @override
  String get setupModeAnonymous => 'Bez přihlášení';

  @override
  String get setupModeAccount => 'Přihlášeno účtem';

  @override
  String get setupModeToken => 'Přístupový klíč';

  @override
  String get setupModeCookie => 'Přihlášení pomocí prohlížeče';

  @override
  String get setupModeWebLogin => 'Webové přihlášení';

  @override
  String get setupModeDispenser => 'Sdílená služba přihlášení';

  @override
  String get setupModeRoot => 'Používá přístup root';

  @override
  String get setupModeFallback => 'Záložní přihlášení';

  @override
  String get setupPrefDispenserUrl => 'Adresa sdílené služby přihlášení';

  @override
  String get autogenSourceCache => 'uložená kopie';

  @override
  String get autogenSourceRefreshed => 'právě aktualizováno';

  @override
  String get autogenSourceStale => 'starší uložená kopie';

  @override
  String get diagNotCheckedYet => 'Ještě nekontrolováno';

  @override
  String get summaryNoTrackedApps => 'Zatím žádné sledované aplikace';

  @override
  String get diagnosticDetails => 'Podrobnosti';

  @override
  String get diagnosticCopyDetails => 'Kopírovat podrobnosti';

  @override
  String get backupTitle => 'Zálohovat a obnovit';

  @override
  String get backupEntryBody =>
      'Uložte svá nastavení a sledované aplikace do souboru nebo na server WebDAV, nebo je obnovte';

  @override
  String get permissionsTitle => 'Oprávnění';

  @override
  String permissionsSummaryPending(int count) {
    return '$count čeká na vaše schválení';
  }

  @override
  String permissionsSummaryAllGranted(int count) {
    return 'Vše $count povoleno';
  }

  @override
  String get permissionsSummaryNone => 'Není potřeba žádné schválení';

  @override
  String get permissionsIntro =>
      'Zdroje a skripty aplikací se ptají, než použijí síť nebo spustí kód. Povolte pouze to, čemu důvěřujete.';

  @override
  String get permissionsScriptsSection => 'Skripty aplikací';

  @override
  String get permissionsSourcesSection => 'Zdroje';

  @override
  String get permissionAllowNetworkBody =>
      'Umožňuje aktualizačním skriptům uvnitř aplikací přístup na internet. Bez toho tyto aplikace nemohou kontrolovat nové verze.';

  @override
  String permissionConnectHost(String host) {
    return 'Připojit k $host';
  }

  @override
  String permissionUseSource(String name) {
    return 'Použít zdroj $name';
  }

  @override
  String permissionInstallPackage(String package) {
    return 'Instalovat $package';
  }

  @override
  String get permissionHookPostsync => 'Spouštět skripty po synchronizaci';

  @override
  String get permissionHookRepoPostsync =>
      'Spouštět skripty úložiště po synchronizaci';

  @override
  String permissionBridge(String name) {
    return 'Použít připojení $name';
  }

  @override
  String get permissionGrantAction => 'Povolit';

  @override
  String get permissionsEmpty => 'Nebyla požadována žádná oprávnění.';

  @override
  String devicesCount(int count) {
    return '$count zařízení';
  }

  @override
  String get settingsBackgroundNotifications => 'Pozadí a oznámení';

  @override
  String get settingsInstallation => 'Instalace';

  @override
  String backgroundSummaryEvery(String state, int hours) {
    return '$state · každý $hours h';
  }

  @override
  String get backgroundSummaryOn => 'Zapnuto';

  @override
  String get backgroundSummaryOff => 'Vypnuto';

  @override
  String get backgroundSummaryAndroidOnly => 'Dostupné na Androidu';

  @override
  String get installerSystemName => 'Systémový instalátor';

  @override
  String get installerShizukuName => 'Shizuku';

  @override
  String get installerRootName => 'Root';

  @override
  String get permissionBannerGranted => 'Přístup k internetu povolen';

  @override
  String get permissionBannerManage => 'Klepněte pro správu oprávnění';

  @override
  String get errorGeneric => 'Něco se pokazilo. Zkuste to prosím znovu.';

  @override
  String errorRepositoryNotSynced(String repo) {
    return 'Úložiště $repo ještě nebylo synchronizováno. Synchronizujte jej z Objevovat aplikace a poté to zkuste znovu.';
  }

  @override
  String get errorRepositoryNotSyncedUnknown =>
      'Úložiště ještě nebylo synchronizováno. Synchronizujte ho z Objevovat aplikace a pak to zkuste znovu.';

  @override
  String get errorRepoSyncGitUnavailable =>
      'Úložiště nelze stáhnout, protože Git není na tomto zařízení dostupný.';

  @override
  String get errorNetworkFailed =>
      'Nepodařilo se se připojit k síti. Zkontrolujte připojení a zkuste to znovu.';

  @override
  String get errorGithubRateLimited =>
      'Byl dosažen limit API GitHubu. Přidejte token GitHub v Zdroje nebo to zkuste později.';

  @override
  String get errorSourceAuthRequired =>
      'Zdroj aktualizace vyžaduje autentizaci. Zkontrolujte jeho účet nebo token v Zdroje.';

  @override
  String get errorInvalidProxy =>
      'Konfigurovaná URL HTTP proxy je neplatná. Zkontrolujte nastavení proxy.';

  @override
  String get errorTlsFailed =>
      'Bezpečné připojení (TLS/certifikát) selhalo. Zkontrolujte síť, systémové hodiny nebo nastavení TLS.';

  @override
  String discoverSyncFailedBanner(String alias, String error) {
    return 'Nepodařilo se synchronizovat $alias. $error';
  }

  @override
  String get discoverSyncFailedUnknown =>
      'Synchronizace nebyla dokončena, takže žádné aplikace nebyly staženy. Zkuste to znovu.';

  @override
  String get autogenApply => 'Přidat všechny uvedené aplikace';

  @override
  String autogenApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Přidáno $count aplikací',
      many: 'Přidáno $count aplikace',
      few: 'Přidány $count aplikace',
      one: 'Přidána 1 aplikace',
    );
    return '$_temp0';
  }

  @override
  String get autogenPackagesToWrite => 'Aplikace k přidání:';

  @override
  String get autogenApplyAction => 'Přidat';

  @override
  String autogenSkipCovered(String repo) {
    return 'Již poskytuje $repo. Můžete místo toho sledovat tuto aplikaci.';
  }

  @override
  String get autogenSkipCoveredUnknown =>
      'Již poskytl jiný zdroj. Můžete sledovat tuto aplikaci místo toho.';

  @override
  String get autogenSkipOther => 'Přeskočeno';

  @override
  String get autogenOpenExisting => 'Otevřít';

  @override
  String get autogenTrackFailed =>
      'Nepodařilo se sledovat tuto aplikaci. Zkuste to znovu.';

  @override
  String get fdroidRefreshNeedsPermission =>
      'Obnovení katalogu F-Droid vyžaduje povolení používat F-Droid a připojit se na f-droid.org.';

  @override
  String get autogenCandidatesTitle => 'Aplikace, které můžete přidat';

  @override
  String get webSignInTitle => 'Přihlásit se do UpgradeAll';

  @override
  String get webSignInBody =>
      'Zadejte přístupový token nastavený na tomto serveru.';

  @override
  String get webSignInTokenLabel => 'Přístupový token';

  @override
  String get webSignInTokenHint => 'Vložte token serveru';

  @override
  String get webSignInTokenRequired =>
      'Zadejte prosím přístupový token serveru.';

  @override
  String get webSignInAction => 'Přihlásit se';

  @override
  String get webSignOutAction => 'Odhlásit se';

  @override
  String get statusUnknown => 'Neznámé';

  @override
  String get statusUnknownLine => 'Nainstalovaná verze neznámá';

  @override
  String unknownStatusWithLatestLine(String latest) {
    return 'Nejnovější $latest · Nainstalovaná verze neznámá';
  }

  @override
  String get sectionStatusUnknown => 'Stav neznámý';

  @override
  String statusUnknownSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count balíčků má neznámý stav',
      many: '$count balíčku má neznámý stav',
      few: '$count balíčky mají neznámý stav',
      one: '1 balíček má neznámý stav',
    );
    return '$_temp0';
  }

  @override
  String get webStaleDataTitle => 'Zobrazení uložených dat';

  @override
  String webStaleDataBody(String error) {
    return 'Nepodařilo se obnovit ze serveru. Klepněte pro opakování. $error';
  }

  @override
  String get webRetryAction => 'Zkusit znovu';

  @override
  String get webSignInUnauthorized =>
      'Tento token nebyl přijat. Zkontrolujte přístupový token nastavený na serveru.';

  @override
  String get webSignInForbidden =>
      'Tento server neumožňuje připojení z vaší síťové adresy.';

  @override
  String get backupConfirmTitle => 'Obnovit zálohu?';

  @override
  String backupConfirmBody(String source, int count, String created) {
    return '$source obsahuje $count souborů$created.\n\nObnovení přepíše odpovídající soubory nastavení v tomto zařízení. Soubory, které v záloze nejsou, zůstanou zachovány.';
  }

  @override
  String backupConfirmCreated(String date) {
    return ' (vytvořeno $date)';
  }

  @override
  String backupConfirmLocalRecipes(int count) {
    return 'Lokální nebo generované soubory balíčků: $count';
  }

  @override
  String get backupConfirmScriptsWarning =>
      'Varování: tato záloha obsahuje skripty, které se mohou spustit v UpgradeAll:';

  @override
  String backupConfirmPermissions(int count) {
    return 'Udělená oprávnění v této záloze ($count):';
  }

  @override
  String get backupConfirmRestorePermissions =>
      'Také obnovit tato udělená oprávnění';

  @override
  String get backupCancel => 'Zrušit';

  @override
  String get backupRestoreAction => 'Obnovit';

  @override
  String get backupSourceDefault => 'Záloha';

  @override
  String backupWarningsTitle(int count) {
    return 'Poznámky ($count):';
  }

  @override
  String backupRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count souborů',
      many: '$count souboru',
      few: '$count soubory',
      one: '1 soubor',
    );
    return 'Obnoveno: $_temp0.';
  }

  @override
  String backupRestoredSkipped(int count, String skipped) {
    return 'Obnoveno $count soubory. Přeskočeno: $skipped.';
  }

  @override
  String backupSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count souborů',
      many: '$count souboru',
      few: '$count soubory',
      one: '1 soubor',
    );
    return 'Záloha uložena ($_temp0).';
  }

  @override
  String backupTooLarge(int limit) {
    return 'Záloha je příliš velká k uložení nebo obnovení (limit $limit MB).';
  }

  @override
  String get backupPermissionsNotRestored =>
      'Udělená oprávnění nebyla obnovena. Vaše současná oprávnění na tomto zařízení byla zachována.';

  @override
  String get backupFilePermissions => 'Udělená oprávnění';

  @override
  String get backupFileSources => 'Nastavení zdroje aplikace';

  @override
  String get backupFileTrackedApps => 'Sledované aplikace';

  @override
  String backupWarningItem(String file, String message) {
    return '$file: $message';
  }

  @override
  String get backupKeptCredentials =>
      'Zachovány přihlašovací údaje již uložené na tomto zařízení.';

  @override
  String get backupRemovedCredentials =>
      'Přihlašovací údaje odstraněny, protože zálohy neobsahují tajné údaje. Po obnovení je možná budete muset zadat znovu.';

  @override
  String get backupPossibleSecret =>
      'Tento soubor může obsahovat tajný přístupový token. Uchovejte zálohu v soukromí a přesuňte token do bezpečného úložiště.';

  @override
  String get backupPortableSources =>
      'Upravené uložené umístění zdroje aplikace, aby byla tato záloha použitelná na jiném zařízení.';

  @override
  String get backupSkippedLink =>
      'Tento odkaz na jiný soubor nebo složku nebyl zálohován.';

  @override
  String get backupSkippedBinary =>
      'Tento soubor nebyl zálohován, protože není textovým souborem.';

  @override
  String get backupWarningUnknown =>
      'Nastal problém s částí této zálohy. Zkontrolujte nastavení zálohování a obnovení.';

  @override
  String get backupUnknownDate => 'neznámé datum';

  @override
  String backupDateTime(String date, String time) {
    return '$date, $time';
  }

  @override
  String get backupListSeparator => ', ';

  @override
  String get backupSentenceSeparator => ' ';

  @override
  String get taskInstallUnverifiedTitle => 'Potvrdit neověřenou instalaci';

  @override
  String get taskInstallUnverifiedBody =>
      'Tento APK nemá zveřejněný kontrolní součet a nebyl ověřen při stahování přes HTTPS. Pokračujte jen pokud důvěřujete zdroji.';

  @override
  String get taskInstallUnverifiedConfirm => 'Instalovat přesto';

  @override
  String get taskInstallErrorUnverifiedConfirmationRequired =>
      'Vyžaduje se potvrzení, protože tento APK nemá kontrolní součet a nebyl ověřen přes HTTPS.';

  @override
  String get taskInstallErrorPlanMissing =>
      'Tento stažený soubor nelze nainstalovat přímo. Použijte „Otevřít jinou aplikací“ nebo „Uložit do…“.';

  @override
  String get taskInstallErrorSha256Mismatch =>
      'Stažený soubor neprošel ověřením. Prosím stáhněte jej znovu.';

  @override
  String get taskInstallErrorArtifactMissing =>
      'Stažený soubor již není dostupný. Prosím stáhněte jej znovu.';

  @override
  String get taskInstallErrorArtifactChanged =>
      'Stažený soubor se po stažení změnil. Prosím, stáhněte ho znovu.';

  @override
  String get taskInstallErrorTaskNotReady =>
      'Tento soubor už nečeká na instalaci.';

  @override
  String get taskInstallErrorPermissionRequired =>
      'Povolte UpgradeAll instalovat neznámé aplikace v nastavení systému a zkuste to znovu.';

  @override
  String get taskInstallErrorPackageMismatch =>
      'Tento APK neodpovídá názvu balíčku sledované aplikace a byl zablokován.';

  @override
  String get taskInstallErrorInvalidArtifact =>
      'Stažený soubor není platný balíček APK.';

  @override
  String get taskInstallErrorNoHandler =>
      'Žádná aplikace na tomto zařízení nemůže tento soubor otevřít.';

  @override
  String get taskInstallErrorRootUnavailable =>
      'Root přístup není k dispozici. Vyberte jiný instalátor v Nastavení.';

  @override
  String get taskInstallErrorShizukuUnavailable =>
      'Shizuku není k dispozici nebo není autorizován. Otevřete Shizuku nebo vyberte jiný instalátor v Nastavení.';

  @override
  String get taskOpenWithoutPlanTitle => 'Otevřít jinou aplikací?';

  @override
  String get taskOpenWithoutPlanBody =>
      'UpgradeAll nemůže tento soubor nainstalovat přímo. Můžete ho zkusit otevřít jinou aplikací. Pokračujte jen pokud důvěřujete zdroji.';

  @override
  String get taskOpenWithoutPlanConfirm => 'Otevřít jinou aplikací';

  @override
  String get taskOpenCancelled => 'Otevírání zrušeno.';

  @override
  String get taskInstallPermissionTitle =>
      'Povolte UpgradeAll instalovat aplikace';

  @override
  String get taskInstallPermissionBody =>
      'Android potřebuje vaše povolení, než může UpgradeAll instalovat aplikace. Otevřete nastavení a zapněte „Povolit z tohoto zdroje“. Po návratu bude instalace pokračovat.';

  @override
  String get taskInstallOpenPermissionSettings => 'Otevřít nastavení';

  @override
  String get taskInstallPermissionStillDenied =>
      'UpgradeAll stále nemá povolení instalovat aplikace. Můžete znovu otevřít nastavení nebo uložit soubor.';

  @override
  String get taskInstallPermissionSettingsFailed =>
      'Nepodařilo se otevřít nastavení Androidu. Povolit UpgradeAll instalovat neznámé aplikace v nastavení systému a pak to zkuste znovu.';

  @override
  String get setupReviewPermissions => 'Zkontrolovat oprávnění';

  @override
  String get downloadAction => 'Stáhnout';

  @override
  String updateCheckReadyToDownload(String version) {
    return 'Nejnovější verze $version je připravena ke stažení';
  }

  @override
  String get updateCheckDownloadReady => 'Aktualizace je připravena ke stažení';

  @override
  String get updateCheckUpToDate => 'Již aktualizováno';

  @override
  String get updateCheckNoCandidates => 'Nenalezena žádná verze ke stažení';

  @override
  String permissionsRequiredCount(int count) {
    return '$count požadovaná oprávnění';
  }

  @override
  String get submittedTask => 'Přidáno do vašich úkolů.';

  @override
  String get permissionsGranted => 'Oprávnění povolena';

  @override
  String updateChecksFailed(int failed, int total, String detail) {
    return 'Nepodařilo se zkontrolovat $failed z $total aplikace. $detail';
  }

  @override
  String get installAvailability => 'Jiné způsoby instalace';

  @override
  String get httpTimeoutTitle => 'Vypršel časový limit požadavku';

  @override
  String get httpTimeoutBody =>
      'Jak dlouho čekat, než zdroj odpoví. Na pomalém připojení zkuste 60 sekund.';

  @override
  String get httpTimeoutUnit => 's';

  @override
  String get httpTimeoutInvalid => 'Alespoň 1';

  @override
  String httpTimeoutSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get sourcesAccess => 'Oprávnění a zařízení';

  @override
  String get webdavSaveFailed => 'Nepodařilo se uložit nastavení WebDAV.';

  @override
  String get webSignInUnreachable =>
      'Nelze se připojit k serveru. Zkontrolujte, zda běží, a zkuste to znovu.';

  @override
  String get autogenPasteUrlBody =>
      'Vyplňte formulář z odkazu na GitHub nebo GitLab';

  @override
  String get addPackageUnknownBody =>
      'Zkontrolujte odkaz nebo přidejte aplikaci jiným způsobem níže.';

  @override
  String get settingsNetworkTls => 'Server, síť a TLS';

  @override
  String get settingsNetworkTlsBody =>
      'Pořadí důvěry k certifikátům, vlastní certifikáty CA a místní RPC server';

  @override
  String get networkTlsTitle => 'Server, síť a TLS';

  @override
  String get tlsSectionTitle => 'TLS a certifikáty';

  @override
  String get tlsPriorityTitle => 'Pořadí důvěry k certifikátům';

  @override
  String get tlsPriorityBody =>
      'Zvolte, zda důvěřovat nejprve certifikátům operačního systému (včetně soukromých CA) nebo vestavěným kořenovým certifikátům.';

  @override
  String get tlsPrioritySystem => 'Nejprve systém';

  @override
  String get tlsPriorityBuiltin => 'Nejprve vestavěné';

  @override
  String get tlsExtraCaTitle => 'Vlastní certifikáty CA';

  @override
  String get tlsExtraCaBody =>
      'Přidejte cesty k souborům certifikátů PEM nebo DER, kterým se důvěřuje pro HTTPS požadavky.';

  @override
  String get tlsExtraCaEmpty =>
      'Žádné vlastní certifikáty CA nejsou nastavené.';

  @override
  String get tlsExtraCaAdd => 'Přidat cestu certifikátu';

  @override
  String get tlsExtraCaAddTitle => 'Přidat vlastní certifikát CA';

  @override
  String get tlsExtraCaPathLabel => 'Cesta k souboru certifikátu';

  @override
  String get tlsExtraCaPathHint => 'např. /etc/ssl/certs/my-ca.pem';

  @override
  String get tlsExtraCaPathInvalid =>
      'Zadejte platnou cestu k souboru certifikátu.';

  @override
  String get tlsSaveAction => 'Uložit nastavení TLS';

  @override
  String get tlsSaved => 'Nastavení TLS uloženo.';

  @override
  String get serverSectionTitle => 'Lokální RPC server';

  @override
  String get serverUnavailableNote =>
      'Ovládací prvky lokálního RPC serveru jsou dostupné pouze při spuštění vůči lokální instanci getteru.';

  @override
  String serverStatusRunning(String address) {
    return 'Běží na $address';
  }

  @override
  String get serverStatusStopped => 'Zastaveno';

  @override
  String get serverStartAction => 'Spustit';

  @override
  String get serverStopAction => 'Zastavit';

  @override
  String get serverExposeTitle => 'Zpřístupnit v lokální síti';

  @override
  String get serverExposeBody =>
      'Naslouchat na všech síťových rozhraních (0.0.0.0) místo pouze localhostu.';

  @override
  String get serverAdvancedToggle => 'Pokročilá adresa a token';

  @override
  String get serverBindLabel => 'Adresa pro propojení (volitelně)';

  @override
  String get serverBindHint => '127.0.0.1:7420 nebo 0.0.0.0:7420';

  @override
  String get serverBindInvalid =>
      'Zadejte platnou adresu host:port (například 127.0.0.1:7420 nebo [::1]:7420).';

  @override
  String get serverTokenLabel => 'Sdílený autentizační token (volitelně)';

  @override
  String get serverTokenHint =>
      'Nechat prázdné pro zachování aktuálního tokenu';

  @override
  String get serverTokenConfigured =>
      'Sdílený autentizační token je nakonfigurován.';

  @override
  String get serverTokenClear => 'Vymazat token';

  @override
  String get serverAllowlistTitle => 'Omezit podle povolených IP';

  @override
  String get serverAllowlistBody =>
      'Přijímat RPC připojení pouze z uvedených IP adres nebo rozsahů CIDR.';

  @override
  String get serverAllowlistEmpty => 'Žádné povolené IP ještě nebyly přidány.';

  @override
  String get serverAllowlistAdd => 'Přidat IP nebo podsíť';

  @override
  String get serverAllowlistAddTitle => 'Přidat povolené IP nebo CIDR';

  @override
  String get serverAllowlistInputLabel => 'IP adresa nebo CIDR';

  @override
  String get serverAllowlistInputHint => '192.168.1.0/24 nebo 10.0.0.5';

  @override
  String get serverAllowlistInvalid =>
      'Zadejte platnou adresu IPv4/IPv6 nebo rozsah CIDR.';

  @override
  String get serverSaveAction => 'Uložit nastavení serveru';

  @override
  String get serverSaved => 'Nastavení serveru uloženo.';

  @override
  String get serverSavedRestartNote =>
      'Nastavení serveru uloženo. Pro aplikaci změn restartujte server.';

  @override
  String get backupConfirmPreferences =>
      'Zahrnuje předvolby aplikace (téma, jazyk, časový limit). Hesla a tokeny nejsou nikdy zahrnuty.';

  @override
  String get backupReplaceModeTitle => 'Nahradit stávající konfiguraci';

  @override
  String get backupReplaceModeBody =>
      'Odstraní místní konfigurační soubory, které nejsou v této záloze. Nechte nezaškrtnuto pro bezpečné sloučení.';

  @override
  String get backupReplaceConfirmTitle => 'Nahradit stávající konfiguraci?';

  @override
  String get backupReplaceConfirmBody =>
      'Toto odstraní místní konfigurační soubory, které nejsou přítomny v záloze. Hesla a tokeny nebudou ovlivněny. Pokračovat?';

  @override
  String get backupReplaceConfirmAction => 'Nahradit a obnovit';

  @override
  String backupRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Odstraněno $count nadbytečných souborů.',
      many: 'Odstraněno $count nadbytečného souboru.',
      few: 'Odstraněny $count nadbytečné soubory.',
      one: 'Odstraněn 1 nadbytečný soubor.',
    );
    return '$_temp0';
  }

  @override
  String get backupPreferencesRestored => 'Předvolby aplikace obnoveny.';

  @override
  String get webdavDesktopPasswordNote =>
      'Na ploše je heslo WebDAVu uchováváno v paměti pro tuto relaci a nikdy není zahrnuto v zálohách.';

  @override
  String get backupConfirmOtherPermission => 'Ostatní oprávnění';

  @override
  String get readyToInstall => 'Připraveno k instalaci';

  @override
  String get abiMismatchTitle => 'Nesprávná architektura balíčku';

  @override
  String abiMismatchAndroid(String abi, String abis) {
    return 'Tento balíček UpgradeAll neobsahuje knihovnu getter pro architekturu tohoto zařízení. Architektura zařízení: $abi (podporováno: $abis). Stáhněte si APK UpgradeAll pro $abi, nebo univerzální APK.';
  }

  @override
  String abiMismatchLinux(String arch) {
    return 'Tento balíček UpgradeAll neodpovídá architektuře tohoto zařízení, takže getter nemůže být spuštěn. Architektura zařízení: $arch. Stáhněte si UpgradeAll-$arch.AppImage.';
  }

  @override
  String get discoverAppsAction => 'Objevit aplikace';

  @override
  String get sourcesManagementTooltip => 'Spravovat zdroje';

  @override
  String get libraryLastCheckedJustNow => 'Naposledy zkontrolováno: právě teď';

  @override
  String libraryLastCheckedMinutes(int minutes) {
    return 'Naposledy zkontrolováno: před $minutes min';
  }

  @override
  String libraryLastCheckedHours(int hours) {
    return 'Naposledy zkontrolováno: před $hours h';
  }

  @override
  String get libraryLastCheckedNotYet => 'Zatím nezkontrolováno';

  @override
  String libraryInProgressHeader(int count) {
    return 'Probíhá - $count';
  }

  @override
  String libraryUpdatesAvailableBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dostupných $count aktualizací',
      one: 'Dostupná 1 aktualizace',
    );
    return '$_temp0';
  }

  @override
  String libraryUpToDateHeader(int count) {
    return 'Aktuální - $count';
  }

  @override
  String libraryAllAppsHeader(int count) {
    return 'Aplikace - $count';
  }

  @override
  String libraryRecentTasksHeader(int count) {
    return 'Nedávné úlohy - $count';
  }

  @override
  String get librarySortName => 'Řazení: Název';

  @override
  String get librarySortStatus => 'Řazení: Stav';

  @override
  String get librarySortSource => 'Řazení: Zdroj';

  @override
  String get discoverSearchOrPasteHint =>
      'Hledat aplikace nebo vložit URL GitHub / GitLab / F-Droid';

  @override
  String get discoverDirectAddTitle => 'Přidat z vložené URL nebo ID';

  @override
  String get discoverDirectAddAction => 'Přidat nyní';

  @override
  String get discoverScanInstalledApps => 'Prohledat nainstalované aplikace';

  @override
  String get discoverStarredTitle => 'Oblíbené repozitáře';

  @override
  String get discoverStarredEmpty =>
      'Nebyly nalezeny žádné oblíbené repozitáře.';

  @override
  String get discoverStarredLoadMore => 'Načíst další';

  @override
  String get discoverStarredAdded => 'Přidáno';

  @override
  String get discoverStarredAdd => 'Přidat';

  @override
  String discoverBindPatTitle(String provider) {
    return 'Propojit účet $provider (PAT)';
  }

  @override
  String get discoverBindPatBody =>
      'Propojte osobní token jen pro čtení pro procházení oblíbených repozitářů a vyšší limity API.';

  @override
  String discoverBindPatRejectedBody(String provider) {
    return 'Uložený token byl službou $provider zamítnut. Propojte prosím nový PAT jen pro čtení.';
  }

  @override
  String get discoverBindPatButton => 'Propojit PAT';

  @override
  String get discoverChangePatButton => 'Aktualizovat PAT';

  @override
  String discoverCreatePatLink(String provider) {
    return 'Vytvořit token jen pro čtení na $provider';
  }

  @override
  String get discoverPatFieldLabel => 'Osobní přístupový token (PAT)';

  @override
  String get discoverGitlabHostLabel => 'Server GitLab (volitelné)';

  @override
  String get discoverGitlabHostHint => 'https://gitlab.com';

  @override
  String discoverPatSaved(String provider) {
    return 'Token pro $provider uložen';
  }

  @override
  String get tokenScopesCheckButton => 'Zkontrolovat oprávnění';

  @override
  String tokenScopesDialogTitle(String provider) {
    return 'Oprávnění tokenu $provider';
  }

  @override
  String get tokenScopesInfoTooltip => 'Zobrazit surová ID rozsahů';

  @override
  String get tokenScopesRawIdsHeader => 'Surová ID rozsahů';

  @override
  String get tokenScopesAccountLabel => 'Účet';

  @override
  String get tokenScopesTokenNameLabel => 'Název tokenu';

  @override
  String get tokenScopesTokenKindLabel => 'Typ tokenu';

  @override
  String get tokenScopesKindFineGrained => 'Podrobný PAT';

  @override
  String get tokenScopesKindClassic => 'Klasický PAT';

  @override
  String get tokenScopesKindGitlab => 'GitLab PAT';

  @override
  String get tokenScopesRateLimitLabel => 'Limit API';

  @override
  String tokenScopesRateLimitValue(int remaining, int limit) {
    return 'Zbývá $remaining / $limit';
  }

  @override
  String get tokenScopesExpiresLabel => 'Vyprší';

  @override
  String get tokenScopesStatusLabel => 'Stav';

  @override
  String get tokenScopesStatusActive => 'Aktivní';

  @override
  String get tokenScopesStatusRevoked => 'Odvolaný';

  @override
  String get tokenScopesStatusInactive => 'Neaktivní';

  @override
  String get tokenScopesPermissionsHeader => 'Oprávnění';

  @override
  String get tokenScopesStarredAccessGranted =>
      'Čtení oblíbených repozitářů (ověřeno)';

  @override
  String get tokenScopesStarredAccessDenied =>
      'Přístup k oblíbeným repozitářům není udělen';

  @override
  String get tokenScopesNoRawIds =>
      'Žádné explicitní hlavičky OAuth Scope (podrobný token)';

  @override
  String get scopeDescReadApi => 'Přístup k API jen pro čtení';

  @override
  String get scopeDescApi => 'Plný přístup k API (čtení/zápis)';

  @override
  String get scopeDescReadUser => 'Číst profil uživatele';

  @override
  String get scopeDescReadRepository => 'Číst obsah repozitáře';

  @override
  String get scopeDescReadRegistry => 'Číst registr kontejnerů';

  @override
  String get scopeDescRepo =>
      'Plná kontrola nad veřejnými i soukromými repozitáři';

  @override
  String get scopeDescPublicRepo => 'Přístup k veřejným repozitářům';

  @override
  String get scopeDescReadOrg => 'Číst informace o organizaci';

  @override
  String get scopeDescReadPackages => 'Číst balíčky';

  @override
  String get scopeDescStarringRead => 'Číst oblíbené repozitáře';

  @override
  String get scopeDescPublicReadOnly =>
      'Přístup jen pro čtení k veřejným repozitářům';

  @override
  String get scopeDescOther => 'Jiné oprávnění';

  @override
  String get sourceGroupAppStores => 'Obchody s aplikacemi';

  @override
  String get sourceGroupCodeHosting => 'Hosting kódu';

  @override
  String get copiedToClipboard => 'Zkopírováno do schránky';

  @override
  String get checkUpdates => 'Zkontrolovat aktualizace';

  @override
  String get taskInstallOpenSettings => 'Otevřít nastavení';

  @override
  String get libraryEmptyTitle => 'Zatím žádné sledované aplikace';

  @override
  String get unsavedChangesTitle => 'Neuložené změny';

  @override
  String get unsavedChangesBody => 'Chcete své změny před odchodem uložit?';

  @override
  String get unsavedChangesSaveAndLeave => 'Uložit a odejít';

  @override
  String get unsavedChangesDiscardAndLeave => 'Zahodit a odejít';

  @override
  String get unsavedChangesKeepEditing => 'Pokračovat v úpravách';

  @override
  String get sectionUnusedDependencies => 'Unused dependencies';

  @override
  String unusedDependenciesCount(int count) {
    return 'Unused dependencies ($count)';
  }

  @override
  String get unusedDependencySubtitle =>
      'Žádná aplikace už tuto závislost nepotřebuje';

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
    return 'Tímto odinstalujete nepoužívané závislosti ($count), které už žádná nainstalovaná aplikace nepotřebuje.';
  }

  @override
  String uninstallDependencyDone(String name) {
    return 'Uninstalled $name';
  }

  @override
  String uninstallAllDone(int count) {
    return 'Odinstalované nepoužívané závislosti: $count';
  }

  @override
  String keepDependencyDone(String name) {
    return '$name bylo zachováno jako ručně nainstalované';
  }

  @override
  String get detailDependencies => 'Dependencies';

  @override
  String get detailRequiredBy => 'Required by';

  @override
  String get autoInstalledDependencyBadge =>
      'Automaticky nainstalováno jako závislost';

  @override
  String get keepAsManualAction => 'Zachovat jako ručně nainstalované';

  @override
  String get dependencyMissing => 'Not installed';

  @override
  String get dependencyConflictTitle => 'Version dependency conflict';

  @override
  String get telegramSourceTitle => 'Zdroj kanálu Telegram';

  @override
  String get telegramSourceSubtitle =>
      'Subscribe to public or joined private Telegram channels as software sources.';

  @override
  String get telegramModeMtprotoRecommended => 'Režim MTProto (Doporučeno)';

  @override
  String get telegramModeAnonymousPublic => 'Anonymní veřejný režim';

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
  String get telegramSignOutButton => 'Odhlásit se';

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
    return 'Zdroje pro $platform ($count)';
  }

  @override
  String get sourcesAllPlatforms => 'Softwarové zdroje';

  @override
  String get sourcesOtherPlatformRepositories =>
      'Repozitáře pro jiné platformy';

  @override
  String get discoverPlatformFilter => 'Filtrovat podle platformy';

  @override
  String get discoverAllPlatforms => 'Všechny platformy';

  @override
  String get syspkgTitle => 'Systémoví správci balíčků';

  @override
  String get syspkgDescription =>
      'Načítá nainstalovaný software přímo z místních databází balíčků a kontroluje aktualizace bez oprávnění správce.';

  @override
  String get syspkgAllPlatforms => 'Všechny platformy';

  @override
  String get syspkgDetected => 'Zjištěno';

  @override
  String get syspkgNotDetected => 'Nezjištěno';

  @override
  String get syspkgCheckUpdates => 'Zkontrolovat aktualizace';

  @override
  String get syspkgSearch => 'Hledat nainstalované balíčky';

  @override
  String get syspkgUpdatesOnly => 'Pouze aktualizace';

  @override
  String get syspkgNoManagers =>
      'V tomto zařízení nebyli zjištěni žádní správci balíčků.';

  @override
  String get syspkgEmpty => 'Žádné odpovídající balíčky.';

  @override
  String get syspkgInstall => 'Instalovat';

  @override
  String get syspkgUpgrade => 'Aktualizovat';

  @override
  String get syspkgPackageName => 'Název balíčku';

  @override
  String get syspkgScopeUser => 'Aktuální uživatel';

  @override
  String get syspkgScopeSystem => 'Celý systém';

  @override
  String get syspkgPermissionNotice =>
      'Operace se spustí bez oprávnění správce. Pokud bude přístup odepřen, systém požádá o autorizaci.';

  @override
  String syspkgInstallPackage(String package) {
    return 'Instalovat $package';
  }

  @override
  String syspkgUpgradePackage(String package) {
    return 'Aktualizovat $package';
  }

  @override
  String syspkgSuccess(String package) {
    return 'Operace pro $package byla dokončena.';
  }

  @override
  String syspkgSuccessElevated(String package, String method) {
    return 'Operace pro $package byla dokončena s autorizací přes $method.';
  }

  @override
  String syspkgFailed(String package) {
    return 'Operace pro $package se nezdařila.';
  }

  @override
  String syspkgVersionUpdate(String current, String latest) {
    return '$current → $latest';
  }

  @override
  String syspkgInstalledVersion(String current) {
    return 'Nainstalováno: $current';
  }

  @override
  String get syspkgFreeBsdPorts => 'Porty FreeBSD';

  @override
  String get platformFreeBsd => 'FreeBSD';

  @override
  String get remoteHostsTitle => 'Vzdálení hostitelé';

  @override
  String get remoteHostsSubtitle =>
      'Kontrola aktualizací, závislosti, stahování a instalace na jiných počítačích přes SSH';

  @override
  String get remoteHostAdd => 'Přidat vzdáleného hostitele';

  @override
  String get remoteHostEdit => 'Upravit vzdáleného hostitele';

  @override
  String get remoteHostDelete => 'Odstranit vzdáleného hostitele';

  @override
  String get remoteHostsEmpty => 'Zatím žádní vzdálení hostitelé';

  @override
  String get remoteHostLabel => 'Název';

  @override
  String get remoteHostAddress => 'Hostitel';

  @override
  String get remoteHostPort => 'Port';

  @override
  String get remoteHostUser => 'Uživatelské jméno';

  @override
  String get remoteHostCredential => 'Klíč SSH';

  @override
  String get remoteHostCredentialDefault => 'Výchozí klíče SSH a agent';

  @override
  String get remoteShellCommand => 'Vlastní příkaz vzdáleného shellu';

  @override
  String get remoteShellCommandHint =>
      'Volitelné. Jakýkoli příkaz, který něco spustí na vzdáleném hostiteli, například: tailscale ssh user@host';

  @override
  String get remoteHostCacheDir => 'Vzdálený adresář mezipaměti';

  @override
  String get remoteHostCacheDirHint =>
      'Volitelné. Nechte prázdné pro použití adresáře mezipaměti vzdáleného systému';

  @override
  String get remoteHostDataDir => 'Vzdálený datový adresář getteru';

  @override
  String get remoteOperation => 'Operace';

  @override
  String get remoteOpCheck => 'Zkontrolovat aktualizace';

  @override
  String get remoteOpDeps => 'Zobrazit závislosti';

  @override
  String get remoteOpDepclean => 'Odstranit nepoužívané závislosti';

  @override
  String get remoteOpDownload => 'Stáhnout';

  @override
  String get remoteOpInstall => 'Nainstalovat nebo aktualizovat';

  @override
  String get remotePackageId => 'ID balíčku';

  @override
  String get remoteCustomArgs => 'Vlastní argumenty getteru';

  @override
  String get remoteCustomArgsHint =>
      'Volitelné. Nahradí operaci, například: app check category/package';

  @override
  String get remoteEphemeral =>
      'Poté odstranit dočasný getter ze vzdáleného hostitele';

  @override
  String get remoteRun => 'Spustit na vzdáleném hostiteli';

  @override
  String get remoteResult => 'Výsledek';

  @override
  String get remoteSave => 'Uložit';

  @override
  String get remoteCancel => 'Zrušit';

  @override
  String get diagDownloadIntegrityFailed =>
      'Stažený soubor neprošel ověřením integrity a byl odstraněn. Zkuste stahování zopakovat.';

  @override
  String get appimageTitle => 'AppImage';

  @override
  String get appimageDescription =>
      'Sledujte soubory AppImage v tomto počítači, zobrazte jejich verzi a aktualizujte je nahrazením souboru. Nejsou potřeba práva správce.';

  @override
  String get appimageAdd => 'Přidat AppImage…';

  @override
  String get appimageFileTypeLabel => 'Soubory AppImage';

  @override
  String get appimageScan => 'Znovu vyhledat';

  @override
  String get appimageFound => 'Nalezeno v tomto počítači';

  @override
  String appimageScannedFolders(String dirs) {
    return 'Prohledané složky: $dirs';
  }

  @override
  String get appimageNoFound =>
      'V těchto složkách nebyly nalezeny žádné nové soubory AppImage. Pomocí „Přidat AppImage…“ vyberete soubor kdekoli.';

  @override
  String get appimageAddFound => 'Přidat';

  @override
  String get appimageTracked => 'Sledované AppImage';

  @override
  String get appimageEmpty => 'Zatím nejsou sledovány žádné AppImage.';

  @override
  String appimageVersion(String version) {
    return 'Verze: $version';
  }

  @override
  String get appimageUnknownVersion => 'Neznámá';

  @override
  String appimageAdded(String name) {
    return 'Přidáno: $name.';
  }

  @override
  String get appimageBindSource => 'Vybrat zdroj';

  @override
  String appimageBoundTo(String source) {
    return 'Zdroj: $source';
  }

  @override
  String get appimageUnbound => 'Zdroj zatím není vybrán';

  @override
  String get appimageSuggested =>
      'Vyplněno podle informací o aktualizaci uložených v této AppImage.';

  @override
  String get appimageSourceKind => 'Typ zdroje';

  @override
  String get appimageKindGitea => 'Codeberg / Gitea / Forgejo';

  @override
  String get appimageKindPackage => 'Balíček v přidaném zdroji';

  @override
  String get appimageKindUrl => 'Přímý odkaz ke stažení';

  @override
  String get appimageOwner => 'Vlastník';

  @override
  String get appimageRepo => 'Repozitář';

  @override
  String get appimageApiBaseUrl => 'Základní URL API (volitelné)';

  @override
  String get appimagePackageId => 'ID balíčku';

  @override
  String get appimageRepositoryId => 'ID zdroje (volitelné)';

  @override
  String get appimageUrl => 'Odkaz ke stažení .AppImage';

  @override
  String get appimageInclude =>
      'Filtr názvu souboru (regulární výraz, volitelné)';

  @override
  String get appimageSave => 'Uložit';

  @override
  String get appimageCancel => 'Zrušit';

  @override
  String get appimageUnbind => 'Odebrat zdroj';

  @override
  String get appimageCheck => 'Zkontrolovat aktualizace';

  @override
  String get appimageCheckAll => 'Zkontrolovat aktualizace všech';

  @override
  String get appimageUpdate => 'Aktualizovat';

  @override
  String get appimageRemove => 'Přestat sledovat';

  @override
  String appimageUpdateAvailable(String version) {
    return 'Dostupná aktualizace: $version';
  }

  @override
  String get appimageUpToDate => 'Aktuální';

  @override
  String appimageUpdated(String version) {
    return 'Aktualizováno na $version.';
  }

  @override
  String get appimageNoMatchingAsset =>
      'Zdroj nemá žádný .AppImage pro tuto architekturu.';

  @override
  String get appimageNotWritable =>
      'Složka s tímto souborem není zapisovatelná, proto nebyl nahrazen.';

  @override
  String get appImageInstallTitle => 'Nainstalovat UpgradeAll?';

  @override
  String get appImageInstallBody =>
      'UpgradeAll běží přímo ze staženého souboru. Chcete ho nainstalovat pro svůj uživatelský účet? Zkopíruje se do vaší osobní složky aplikací, přidá se do nabídky aplikací a bude se moci sám aktualizovat. Původní soubor zůstane na svém místě.';

  @override
  String get appImageInstallAction => 'Nainstalovat';

  @override
  String get appImageInstallNotNow => 'Teď ne';

  @override
  String get appImageInstallDontAskAgain => 'Znovu se neptat';

  @override
  String get appImageInstalledTitle => 'UpgradeAll je nainstalován';

  @override
  String get appImageInstalledBody =>
      'UpgradeAll byl zkopírován do vaší osobní složky aplikací a přidán do nabídky aplikací. Otevřít nyní nainstalovanou kopii?';

  @override
  String get appImageInstalledLaunch => 'Otevřít nainstalovanou kopii';

  @override
  String get appImageInstalledLater => 'Teď ne';

  @override
  String appImageInstallFailed(String error) {
    return 'UpgradeAll se nepodařilo nainstalovat: $error';
  }

  @override
  String get appImageUninstall => 'Odebrat nainstalovanou kopii';

  @override
  String get appImageUninstallSubtitle =>
      'Odebere nainstalovaný AppImage, jeho položku v nabídce aplikací a ikonu';

  @override
  String get appImageUninstallBody =>
      'Odebere nainstalovaný AppImage, jeho položku v nabídce aplikací a ikonu. Původně stažený soubor se nesmaže.';

  @override
  String get appImageUninstallAction => 'Odebrat';

  @override
  String get appImageUninstalled =>
      'Nainstalovaná kopie UpgradeAll byla odebrána';

  @override
  String get appImageUpdatedRestart =>
      'UpgradeAll byl aktualizován. Novou verzi použijete po restartu.';

  @override
  String get appImageUpdateNotWritable =>
      'Je dostupná nová verze UpgradeAll, ale složka, ve které se nachází, není zapisovatelná, takže nebyla nahrazena.';

  @override
  String get appImageUpdateVerificationFailed =>
      'Stažená aktualizace UpgradeAll neprošla ověřením a nebyla nainstalována.';

  @override
  String get syspkgRefreshMetadata => 'Obnovit zdroje';

  @override
  String syspkgRefreshConfirmTitle(String manager) {
    return 'Obnovit $manager';
  }

  @override
  String syspkgRefreshSuccess(String manager) {
    return 'Metadata pro $manager byla obnovena.';
  }

  @override
  String syspkgRefreshSuccessElevated(String manager, String method) {
    return 'Metadata pro $manager byla obnovena s oprávněním přes $method.';
  }

  @override
  String syspkgRefreshFailed(String manager) {
    return 'Obnovení metadat pro $manager se nezdařilo.';
  }

  @override
  String get syspkgScopeInstalled => 'Nainstalované';

  @override
  String get syspkgScopeAll => 'Všechny dostupné';

  @override
  String get syspkgSearchAll => 'Hledat všechny dostupné balíčky';

  @override
  String get syspkgSearchAllPrompt =>
      'Zadejte klíčové slovo pro vyhledání dostupných balíčků.';

  @override
  String get syspkgInstalledBadge => 'Nainstalováno';

  @override
  String get settingsGetterDaemon => 'Služba getter na pozadí';

  @override
  String get getterDaemonAutoStart => 'Automaticky spouštět getter';

  @override
  String get getterDaemonAutoStartBody =>
      'Automaticky spustí službu getter na pozadí, když neběží. Jde o vlastní nastavení getteru daemon.auto_start.';

  @override
  String get webuiPort => 'Port webového rozhraní';

  @override
  String get webuiPortBody =>
      'Port používaný spouštěčem webového rozhraní UpgradeAll. Výchozí: 6262.';

  @override
  String get webuiPortInvalid => 'Zadejte port od 1 do 65535.';

  @override
  String get webuiPortUseDefault => 'Použít výchozí';

  @override
  String get getterDaemonNotRunning => 'Služba getter na pozadí neběží';

  @override
  String get getterDaemonNotRunningBody =>
      'Automatické spouštění je vypnuté a žádný daemon getteru neběží.';

  @override
  String get getterDaemonStartOnce => 'Spustit jednou';

  @override
  String get getterDaemonStartHint =>
      'Můžete také sami spustit getter daemon nebo jej nechat běžet pomocí správce služeb, jako je systemd nebo launchd.';

  @override
  String getterDaemonStartFailed(String error) {
    return 'Službu getter na pozadí se nepodařilo spustit: $error';
  }

  @override
  String get uninstallSelf => 'Odinstalovat UpgradeAll';

  @override
  String get uninstallSelfSubtitle => 'Odebere UpgradeAll z tohoto zařízení';

  @override
  String get uninstallSelfTitle => 'Odinstalovat UpgradeAll?';

  @override
  String get uninstallSelfBody =>
      'UpgradeAll bude odebrán spolu se zástupci v nabídce Start a na ploše. Vaše data zůstanou zachována, pokud je nevyberete ke smazání.';

  @override
  String get uninstallSelfDeleteData => 'Smazat také moje data';

  @override
  String get uninstallSelfKeepDataHint =>
      'Nastavení, sledované aplikace a stažené soubory';

  @override
  String get uninstallSelfAction => 'Odinstalovat';

  @override
  String uninstallSelfFailed(String error) {
    return 'UpgradeAll se nepodařilo odinstalovat: $error';
  }

  @override
  String get windowsInstallTitle => 'Nainstalovat UpgradeAll?';

  @override
  String get windowsInstallBody =>
      'UpgradeAll běží mimo umístění, kam byl nainstalován. Nainstalovat ho pro váš uživatelský účet? Bude nainstalován do vaší osobní složky programů, přidán do nabídky Start a poté se bude moci sám aktualizovat. Nejsou potřeba oprávnění správce.';

  @override
  String get windowsInstallAction => 'Nainstalovat';

  @override
  String get windowsInstallNotNow => 'Teď ne';

  @override
  String get windowsInstallDontAskAgain => 'Už se neptat';

  @override
  String get windowsInstalling => 'Stahuje se instalační program UpgradeAll…';

  @override
  String windowsInstallFailed(String error) {
    return 'UpgradeAll se nepodařilo nainstalovat: $error';
  }

  @override
  String get windowsUpdatingRestart =>
      'UpgradeAll se nyní zavře a nainstaluje aktualizaci. Po dokončení se znovu otevře.';

  @override
  String get windowsUpdateVerificationFailed =>
      'Stažená aktualizace UpgradeAll neprošla ověřením a nebyla nainstalována.';

  @override
  String get discoverStoreEmpty =>
      'V tomto obchodě zatím nejsou žádné aplikace.';

  @override
  String discoverPatSet(String provider) {
    return 'PAT pro $provider je nastaven';
  }

  @override
  String get discoverRemovePatButton => 'Odebrat PAT';

  @override
  String get discoverCategoryWindowsApps => 'Aplikace Windows';

  @override
  String get discoverCategoryMacosApps => 'Aplikace macOS';

  @override
  String platformPackageEscalatedNotice(String method) {
    return 'Dokončeno se systémovým oprávněním správce ($method).';
  }

  @override
  String get selfInstallManagedExternally =>
      'Spravováno externím správcem balíčků; samoinstalace je zakázána';

  @override
  String get uninstallSelfLinuxBody =>
      'UpgradeAll a jeho položka v nabídce a ikona budou odstraněny. Vaše data zůstanou zachována, pokud je neodstraníte.';

  @override
  String get uninstallSelfMacBody =>
      'UpgradeAll bude přesunut do Koše. Vaše data zůstanou zachována, pokud je neodstraníte.';

  @override
  String get uninstallSelfAndroidBody =>
      'Android vás před odinstalací UpgradeAll požádá o potvrzení.';

  @override
  String get uninstallSelfAndroidDataNote =>
      'Na další obrazovce můžete zvolit, zda se mají data aplikace UpgradeAll zachovat.';

  @override
  String get clearCache => 'Vymazat mezipaměť';

  @override
  String clearCacheSubtitle(String size) {
    return 'Velikost mezipaměti: $size';
  }

  @override
  String get clearCacheSubtitleUnknown =>
      'Uvolní místo zabrané dočasnými soubory';

  @override
  String clearCacheDone(String size) {
    return 'Mezipaměť vymazána. Velikost mezipaměti: $size';
  }

  @override
  String clearCacheFailed(String error) {
    return 'Mezipaměť se nepodařilo vymazat: $error';
  }

  @override
  String get settingsTelemetry => 'Diagnostika a hlášení o pádech';

  @override
  String get settingsTelemetryBody =>
      'Odesílat údaje o používání, výkonu a pádech, které pomáhají zlepšovat UpgradeAll';

  @override
  String get settingsTelemetrySaveFailed =>
      'Nastavení diagnostiky a hlášení o pádech se nepodařilo změnit';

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
