// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'UpgradeAll';

  @override
  String get navUpdates => 'Updates';

  @override
  String get navLibrary => 'Bibliothek';

  @override
  String get navTasks => 'Aufgaben';

  @override
  String get navSources => 'Quellen';

  @override
  String get settings => 'Einstellungen';

  @override
  String get addPackage => 'App hinzufügen';

  @override
  String updatesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Updates verfügbar',
      one: '1 Update verfügbar',
      zero: 'Alle Apps sind auf dem neuesten Stand',
    );
    return '$_temp0';
  }

  @override
  String get updateAll => 'Alle aktualisieren';

  @override
  String updateSelected(int count) {
    return 'Aktualisieren ($count)';
  }

  @override
  String get selectPackages => 'Apps auswählen';

  @override
  String get selectAll => 'Alle auswählen';

  @override
  String get cancelSelection => 'Auswahl abbrechen';

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ausgewählt',
      zero: 'Apps auswählen',
    );
    return '$_temp0';
  }

  @override
  String get needsPermissions => 'Benötigt Berechtigungen';

  @override
  String get needsPermissionsBody =>
      'Alle aktualisieren überspringt diese. Markieren Sie sie, um sie einzuschließen.';

  @override
  String permissionNew(String names) {
    return 'Neue Berechtigungen: $names';
  }

  @override
  String get freeNetworkPermission => 'Internetzugang für App-Skripte';

  @override
  String get autoSelected => 'Automatisch ausgewählt von Alle aktualisieren';

  @override
  String get checking => 'Wird geprüft…';

  @override
  String get queued => 'In der Warteschlange';

  @override
  String get downloading => 'Herunterladen';

  @override
  String get installing => 'Installieren';

  @override
  String get waitingUser => 'Installation bestätigen';

  @override
  String get done => 'Fertig';

  @override
  String get failed => 'Fehlgeschlagen';

  @override
  String get cancelled => 'Abgebrochen';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String progressBytes(String current, String total) {
    return '$current / $total';
  }

  @override
  String get checkForUpdates => 'Auf Updates prüfen';

  @override
  String get sectionAvailable => 'Verfügbare Updates';

  @override
  String get sectionPinned => 'Angeheftet';

  @override
  String get sectionAttention => 'Aufmerksamkeit erforderlich';

  @override
  String get sectionUpToDate => 'Auf dem neuesten Stand';

  @override
  String summaryNotInstalled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pakete nicht installiert',
      one: '1 Paket nicht installiert',
    );
    return '$_temp0';
  }

  @override
  String get updateStatusUnknown => 'Status unbekannt';

  @override
  String summaryUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pakete mit unbekanntem Status',
      one: '1 Paket mit unbekanntem Status',
    );
    return '$_temp0';
  }

  @override
  String showUpToDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zeige $count aktuelle Pakete',
      one: 'Zeige 1 aktuelles Paket',
    );
    return '$_temp0';
  }

  @override
  String get getterUnavailable => 'Ihre App-Liste konnte nicht geladen werden';

  @override
  String get startupDiagnostics => 'Startprobleme';

  @override
  String get setUpInstalledApps => 'Installierte Apps einrichten';

  @override
  String get setUpInstalledAppsBody =>
      'Wählen Sie installierte Apps aus, die von UpgradeAll verfolgt werden sollen';

  @override
  String get importLegacy => 'Aus UpgradeAll 0.x importieren';

  @override
  String get importLegacyBody =>
      'Verfolgte Apps wiederherstellen und Migrationsberichte überprüfen';

  @override
  String get legacyRecoveryNote =>
      'Ihre alte Datenbank und Einstellungen befinden sich noch auf diesem Gerät. Überprüfen Sie die Quellberechtigungen, melden Sie sich erneut an und geben Sie Ihr WebDAV-Passwort erneut ein. Automatische Installation und benutzerdefinierte Download-Einstellungen wurden nicht migriert.';

  @override
  String get searchPackages => 'Apps suchen';

  @override
  String get filterAll => 'Alle';

  @override
  String get filterUpdates => 'Updates';

  @override
  String get filterPinned => 'Angeheftet';

  @override
  String get filterNetwork => 'Netzwerk';

  @override
  String get filterNotInstalled => 'Nicht installiert';

  @override
  String get platformFilter => 'Plattform';

  @override
  String get platformOther => 'Andere';

  @override
  String get localDevice => 'Dieses Gerät';

  @override
  String get remoteDeviceOffline => 'Offline';

  @override
  String get libraryEmpty => 'Keine Apps gefunden';

  @override
  String get libraryEmptyBody =>
      'Versuchen Sie einen anderen Filter oder fügen Sie eine App hinzu.';

  @override
  String installedVersionLine(String installed, String latest) {
    return '$installed installiert • $latest verfügbar';
  }

  @override
  String upToDateLine(String installed) {
    return '$installed installiert • auf dem neuesten Stand';
  }

  @override
  String noCandidatesLine(String installed) {
    return '$installed installiert • keine neuere Version gefunden';
  }

  @override
  String get notInstalledLine => 'Nicht installiert';

  @override
  String get versionUnknown => 'unbekannt';

  @override
  String get statusAvailable => 'Update verfügbar';

  @override
  String get statusUpToDate => 'Auf dem neuesten Stand';

  @override
  String get statusNoCandidates => 'Keine neuere Version gefunden';

  @override
  String get statusNotInstalled => 'Nicht installiert';

  @override
  String pinnedTo(String version) {
    return 'Angeheftet an $version';
  }

  @override
  String get installedLabel => 'Installiert';

  @override
  String get latestLabel => 'Neueste';

  @override
  String get packageIdLabel => 'App-Paketname';

  @override
  String get detailChangelog => 'Neuigkeiten';

  @override
  String get detailVersions => 'Versionen';

  @override
  String get detailSources => 'Quellen';

  @override
  String get detailDiagnostics => 'Zu überprüfende Punkte';

  @override
  String get detailSecurity => 'Sicherheitshinweise';

  @override
  String get noAdvisories =>
      'Keine bekannten Hinweise für die installierte Version';

  @override
  String get networkAccessRequired => 'Netzwerkzugriff erforderlich';

  @override
  String get update => 'Aktualisieren';

  @override
  String get checkUpdate => 'Update prüfen';

  @override
  String get pinVersion => 'Version anheften';

  @override
  String get unpinVersion => 'Fixierung aufheben';

  @override
  String get pinDialogTitle => 'An eine Version anheften';

  @override
  String get pinDialogBody =>
      'UpgradeAll schlägt keine neueren Versionen vor als die, die Sie anheften.';

  @override
  String noUpdateTask(String status) {
    return 'Momentan ist kein Update erforderlich.';
  }

  @override
  String get selectPackage => 'Wählen Sie eine App, um Details zu sehen';

  @override
  String get tasksEmpty => 'Keine Aufgaben';

  @override
  String get tasksEmptyBody =>
      'Downloads und Installationen, die über Aktualisierungen gestartet wurden, erscheinen hier.';

  @override
  String get tasksUnavailable => 'Aufgaben sind momentan nicht verfügbar';

  @override
  String get tasksActive => 'Aktiv';

  @override
  String get tasksFinished => 'Abgeschlossen';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Fortsetzen';

  @override
  String get retry => 'Wiederholen';

  @override
  String get clearFinished => 'Abgeschlossene löschen';

  @override
  String get sourcesRepositories => 'App-Quellen';

  @override
  String get sourcesRepositoriesBody =>
      'Wenn dieselbe App aus mehreren Quellen stammt, gewinnt die oben aufgeführte Quelle.';

  @override
  String priority(int value) {
    return 'Priorität $value';
  }

  @override
  String get sourcesProviders => 'Quelltypen';

  @override
  String get sourcesProvidersBody =>
      'Die Arten von Websites und Diensten, die UpgradeAll nach Updates überprüfen kann.';

  @override
  String get sourcesGenerate => 'Apps automatisch hinzufügen';

  @override
  String get sourcesGenerateBody =>
      'Installierte Apps, F-Droid oder GitHub scannen und hinzufügen';

  @override
  String get repositoryLocal => 'Auf diesem Gerät hinzugefügt';

  @override
  String get repositoryOfficial => 'Offizieller App-Katalog';

  @override
  String get repositoryAutogen => 'Von Ihrem Gerät generiert';

  @override
  String get repositoryOther => 'Andere Quelle';

  @override
  String get loading => 'Wird geladen…';

  @override
  String get errorTitle => 'Etwas ist schiefgelaufen';

  @override
  String get settingsAppearance => 'Erscheinungsbild';

  @override
  String get themeMode => 'Thema';

  @override
  String get themeSystem => 'Systemstandard';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get dynamicColor => 'Dynamische Farbe';

  @override
  String get dynamicColorBody =>
      'Farben des Hintergrundbilds (Material You) verwenden, wenn die Plattform sie bereitstellt';

  @override
  String get language => 'Sprache';

  @override
  String get languageSystem => 'Systemstandard';

  @override
  String get settingsUpdates => 'Updates';

  @override
  String get backgroundChecks => 'Hintergrundprüfungen';

  @override
  String get backgroundChecksBody =>
      'Periodisch überprüft getrackte Apps auf Updates.';

  @override
  String get notifyUpdates => 'Über Updates benachrichtigen';

  @override
  String get settingsData => 'Daten & Migration';

  @override
  String get nodeIdTitle => 'Knoten-ID dieses Geräts';

  @override
  String get nodeIdEdit => 'UUID dieses Geräts anzeigen oder ändern';

  @override
  String get nodeIdRandom => 'Zufällige ID erzeugen';

  @override
  String get nodeIdConfirm => 'Bestätigen';

  @override
  String get nodeIdInvalid =>
      'Geben Sie eine gültige UUIDv4 ein oder erzeugen Sie eine zufällige ID.';

  @override
  String get nodeIdUnavailable =>
      'Die aktuelle ID konnte nicht gelesen werden. Bestätigen Sie eine neue ID, um sie zu ersetzen.';

  @override
  String get nodeIdError =>
      'Vorgang für die Knoten-ID fehlgeschlagen. Versuchen Sie es erneut.';

  @override
  String get nodeIdSaved => 'Knoten-ID gespeichert.';

  @override
  String get backupNodeIdNote =>
      'Sicherungen enthalten die Knoten-ID dieses Geräts. Sie können wählen, ob Sie die ID wiederherstellen möchten.';

  @override
  String get restoreNodeId => 'Knoten-ID wiederherstellen?';

  @override
  String get restoreNodeIdHelp => 'Wann sollte ich die ID wiederherstellen?';

  @override
  String get restoreNodeIdUse =>
      'Stellen Sie die ID nur wieder her, wenn Sie das alte Gerät ersetzen oder aus einer Sicherung wiederherstellen.';

  @override
  String get nodeIdWarning =>
      'Verwenden Sie nicht dieselbe ID auf zwei Geräten. Das kann zu unvorhersehbarem Verhalten führen.';

  @override
  String get restoreBackupTitle => 'Sicherung wiederherstellen?';

  @override
  String get restoreBackupAction => 'Wiederherstellen';

  @override
  String get restoreBackupBody =>
      'Die entsprechenden Getter-Konfigurationsdateien werden überschrieben. Dateien, die nicht in der Sicherung enthalten sind, bleiben erhalten.';

  @override
  String restoreBackupFiles(int count) {
    return 'Dateien: $count';
  }

  @override
  String get logs => 'Protokolle';

  @override
  String get logsEmpty => 'Noch keine Protokolle';

  @override
  String get settingsAbout => 'Über';

  @override
  String get aboutBody =>
      'Hält Ihre Apps auf dem neuesten Stand, wie es ein App-Store tut.';

  @override
  String get previewBadge => 'Vorschau';

  @override
  String get addPackageInputLabel => 'Link oder Paketname der App';

  @override
  String get addPackageInputHint =>
      'https://github.com/owner/repo · android/app/org.fdroid.fdroid';

  @override
  String addPackageDetected(String provider) {
    return 'Erkannte Quelle: $provider';
  }

  @override
  String get addPackageUnknown => 'Keine Quelle erkennt dies';

  @override
  String get addPackageContinue => 'Weiter';

  @override
  String get addPackageOtherWays => 'Andere Möglichkeiten zum Hinzufügen';

  @override
  String get addScanInstalled => 'Installierte Apps scannen';

  @override
  String get addScanInstalledBody =>
      'Apps auf diesem Gerät mit F-Droid und anderen Katalogen abgleichen';

  @override
  String get addFromGithub => 'Aus einem GitHub-Repository';

  @override
  String get addFromGithubBody => 'Releases von owner/repo verfolgen';

  @override
  String get devices => 'Geräte';

  @override
  String get devicesBody =>
      'Das Speichern einer Adresse stellt keine Verbindung zum Gerät her. Beim Entfernen der Adresse bleibt die Kopplung bestehen.';

  @override
  String get addDevice => 'Gerät hinzufügen';

  @override
  String get deviceInventory => 'Gespeichertes Inventar';

  @override
  String get deviceInventoryUnknown =>
      'Für dieses Gerät wurde noch kein Inventar gespeichert.';

  @override
  String get deviceInventoryEmpty => 'Das gespeicherte Inventar ist leer.';

  @override
  String get deviceInventoryError =>
      'Das gespeicherte Inventar konnte nicht gelesen werden.';

  @override
  String get deviceInventoryStale =>
      'Diese lokale Kopie ist möglicherweise veraltet.';

  @override
  String deviceInventoryCaptured(String time, int revision) {
    return 'Erfasst: $time · Revision $revision';
  }

  @override
  String deviceInventoryVersions(String installed, String latest) {
    return 'Installiert: $installed · Neueste Version: $latest';
  }

  @override
  String deviceInventoryEffective(String version) {
    return 'Installierte Version für den Vergleich: $version';
  }

  @override
  String get deviceUnpair => 'Entkoppeln';

  @override
  String get deviceUnpairWarning =>
      'Dieses Gerät entzieht dem anderen Gerät den Zugriff und beendet das Inventarabo. Gespeicherte Adressen werden standardmäßig gelöscht.';

  @override
  String get deviceUnpairKeepAddresses =>
      'Adressen für eine spätere Kopplung behalten';

  @override
  String get deviceSubscription => 'Inventarabo';

  @override
  String get deviceSubscriptionHint =>
      'Abonnieren Sie hier das Inventar des gekoppelten Geräts. Das andere Gerät muss den Zugriff separat erlauben. Beim Abbestellen bleibt die lokale Kopie erhalten.';

  @override
  String get deviceSubscribed => 'Abonniert';

  @override
  String get deviceNotSubscribed => 'Nicht abonniert';

  @override
  String get deviceSubscribe => 'Abonnieren';

  @override
  String get deviceUnsubscribe => 'Abbestellen';

  @override
  String get deviceSubscriptionError =>
      'Der Abostatus konnte nicht bestätigt werden. Öffnen Sie das Inventarabo erneut, um ihn zu prüfen.';

  @override
  String get devicePermissions => 'Geräteberechtigungen';

  @override
  String get devicePermissionsHint =>
      'Wählen Sie, was das gekoppelte Gerät hier tun darf. Entfernen Sie alle Häkchen, um die Kopplung ohne Zugriff beizubehalten.';

  @override
  String get devicePermissionsSaveError =>
      'Die Änderung konnte nicht bestätigt werden. Öffnen Sie die Geräteberechtigungen erneut, um die aktuellen Einstellungen zu prüfen.';

  @override
  String get peerReconcileTitle => 'Prüfintervall für Inventare';

  @override
  String get peerReconcileHint =>
      'Prüft abonnierte Inventare auf verbundenen Geräten. Diese Einstellung stellt keine Verbindung her.';

  @override
  String get peerReconcileSeconds => 'Intervall in Sekunden';

  @override
  String get peerReconcileOff =>
      'Geben Sie 0 ein, um regelmäßige Prüfungen auszuschalten. Beim Verbindungsaufbau und bei Änderungsmeldungen wird weiterhin geprüft.';

  @override
  String get peerReconcileInvalid =>
      'Geben Sie eine ganze Zahl zwischen 0 und 4294967295 ein.';

  @override
  String get peerReconcileError =>
      'Das Intervall konnte nicht bestätigt werden. Öffnen Sie diese Einstellung erneut, um den gespeicherten Wert zu prüfen.';

  @override
  String get pairingDefaults => 'Standardberechtigungen für die Kopplung';

  @override
  String get pairingSelection => 'Gerät und Berechtigungen prüfen';

  @override
  String get pairingDefaultsHint =>
      'Wählen Sie, welche Berechtigungen für neue Geräte vorausgewählt sind. Vorhandene Berechtigungen bleiben unverändert.';

  @override
  String get pairingSelectionHint =>
      'Vergleichen Sie beide Fingerabdrücke mit denen auf dem anderen Gerät. Wählen Sie, was das andere Gerät hier tun darf.';

  @override
  String get pairingLocalFingerprint => 'Dieses Gerät · SHA-256';

  @override
  String get pairingPeerFingerprint => 'Anderes Gerät · SHA-256';

  @override
  String get pairingScan => 'QR-Code scannen';

  @override
  String get pairingScanMatch =>
      'Der Fingerabdruck stimmt überein. Prüfe auch deinen Fingerabdruck auf dem anderen Gerät.';

  @override
  String get pairingScanMismatch =>
      'Der Code passt nicht zum Fingerabdruck des anderen Geräts. Bei unterschiedlichen Fingerabdrücken nicht koppeln.';

  @override
  String get pairingScanUnavailable =>
      'Kein Scanergebnis. Manuell prüfen oder erneut versuchen.';

  @override
  String get pairingVerified =>
      'Ich habe beide Fingerabdrücke auf dem anderen Gerät geprüft.';

  @override
  String get pairingInventory => 'App-Liste dieses Geräts lesen';

  @override
  String get pairingCache => 'Freigegebene Daten zwischenspeichern';

  @override
  String get pairingForward =>
      'Weiterleiten (nur zur Kompatibilität, für Routing nicht nötig)';

  @override
  String get pairingControl => 'Fernaktionen anfordern';

  @override
  String get pairingContinue => 'Kopplung bestätigen';

  @override
  String get pairingLoadError =>
      'Die Kopplungsberechtigungen konnten nicht geladen werden.';

  @override
  String get pairingSaveError =>
      'Die Standardberechtigungen konnten nicht gespeichert werden.';

  @override
  String get deviceName => 'Gerätename';

  @override
  String get deviceAddress => 'Adresse (host:port)';

  @override
  String get devicePair => 'Koppeln';

  @override
  String get deviceSaveLater => 'Nur Adresse speichern';

  @override
  String get editDevice => 'Gerät bearbeiten';

  @override
  String get devicePending => 'Nicht verfügbar · Kopplung ausstehend';

  @override
  String get devicePaired => 'Gekoppelt · Verbindungsstatus unbekannt';

  @override
  String get removeDeviceAddress => 'Adresse entfernen, Kopplung behalten';

  @override
  String get devicePairError =>
      'Kopplung nicht verfügbar. Nichts wurde gespeichert. Wählen Sie „Nur Adresse speichern“, um nur die Adresse zu behalten.';

  @override
  String get peerUnreachable =>
      'Gerät nicht erreichbar. Nichts wurde gespeichert. Wählen Sie „Nur Adresse speichern“, um nur die Adresse zu behalten.';

  @override
  String get deviceIdentityMismatch =>
      'Die Geräteidentität stimmt nicht überein. Prüfen Sie das Gerät und seinen Schlüssel.';

  @override
  String get deviceBindingMismatch =>
      'Die Kopplungsdaten stimmen nicht überein. Prüfen Sie beide Fingerabdrücke erneut auf beiden Geräten.';

  @override
  String get deviceUnconfirmed =>
      'Kopplung nicht bestätigt. Prüfen Sie beide Geräte, bevor Sie es erneut versuchen.';

  @override
  String get deviceInvalid =>
      'Prüfen Sie den Gerätenamen und die Adresse (host:port).';

  @override
  String get deviceLoadError => 'Die Geräteliste konnte nicht geladen werden.';

  @override
  String get deviceSaveError =>
      'Die Geräteänderungen konnten nicht gespeichert werden.';

  @override
  String get deviceRpcUrl => 'Geräteadresse';

  @override
  String get localEndpoint => 'Auf diesem Gerät';

  @override
  String get removeDevice => 'Gerät entfernen';

  @override
  String get add => 'Hinzufügen';

  @override
  String deviceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Geräte',
      one: '1 Gerät',
    );
    return '$_temp0';
  }

  @override
  String get grantAll => 'Alle gewähren';

  @override
  String get grantAllPending => 'Alle ausstehenden gewähren';

  @override
  String get authorizeAndUpdate => 'Autorisieren und aktualisieren';

  @override
  String get grantConfirmTitle => 'Diese Berechtigungen gewähren?';

  @override
  String get grantConfirmBody =>
      'Nichts wird gewährt, bis Sie bestätigen. Eingebaute Quellen sind nicht vorab autorisiert.';

  @override
  String get permissionGranted => 'Gewährt';

  @override
  String get permissionPending => 'Ausstehend';

  @override
  String revokePermission(String name) {
    return 'Entziehen $name';
  }

  @override
  String get grantBuiltinSources => 'Eingebaute Quellen gewähren';

  @override
  String get builtinSourcesBody =>
      'GitHub und F-Droid benötigen dieselbe Berechtigungserteilung wie jede andere Quelle. Sie sind nicht vorab autorisiert.';

  @override
  String get sourceRequestedPermissions => 'Angeforderte Berechtigungen';

  @override
  String get sourceKindBuiltin => 'Eingebaut';

  @override
  String get sourceKindExtra => 'Zusätzlich';

  @override
  String get settingsConfiguration => 'Erweiterte Einstellungen & Skripte';

  @override
  String get configurationTitle => 'Erweiterte Einstellungen';

  @override
  String get configurationBody =>
      'Update-Kanäle, Download-Einstellungen, App-Listen und benutzerdefinierte Skripte.';

  @override
  String get configRpcUnavailableTitle => 'Einstellungen sind nicht verfügbar';

  @override
  String get configRpcUnavailableBody =>
      'Verbinden Sie sich mit einem laufenden UpgradeAll-Dienst, um Einstellungen zu ändern, Skripte zu verwalten oder Quellen zu synchronisieren.';

  @override
  String get configModeSimple => 'Einfach';

  @override
  String get configModeAdvanced => 'Erweitert';

  @override
  String get configReadonly => 'Nur Lesen';

  @override
  String get configAdvancedCardTitle => 'Erweiterte Bearbeitung';

  @override
  String configAdvancedCardBody(String path) {
    return '$path wurde manuell angepasst, daher sind die einfachen Steuerelemente ausgeblendet, um Ihre Änderungen beizubehalten.';
  }

  @override
  String get configOpenRawFile => 'Im Editor öffnen';

  @override
  String get configOpenFile => 'Datei öffnen';

  @override
  String get configConflictBanner =>
      'Diese Datei wurde an einem anderen Ort geändert. Laden Sie sie neu, bevor Sie speichern.';

  @override
  String get configReload => 'Neu laden';

  @override
  String get configSave => 'Speichern';

  @override
  String configSaved(String path) {
    return 'Gespeichert $path';
  }

  @override
  String get configRawEditorSlice2bNote =>
      'Einfacher Texteditor, der Sie warnt, wenn die Datei woanders geändert wurde.';

  @override
  String get configValidationErrors => 'Probleme gefunden';

  @override
  String get configMakeConfSection => 'Allgemeine Update-Einstellungen';

  @override
  String get configFilesSection => 'Einstellungsdateien';

  @override
  String get configAcceptKeywords => 'Update-Kanäle';

  @override
  String get configFeatures => 'Zusätzliche Optionen';

  @override
  String get configFeatureLocked => 'Immer an';

  @override
  String get configMakeOpts => 'Parallele Downloads und Builds';

  @override
  String configMakeOptsOutOfRange(String raw, int max) {
    return 'Aktueller Wert $raw übersteigt das Maximum des Schiebereglers $max und wird unverändert beibehalten, bis Sie ihn ändern.';
  }

  @override
  String configMakeOptsCurrent(String raw) {
    return 'Aktuell: $raw';
  }

  @override
  String get configMirrors => 'Download-Spiegel';

  @override
  String get configAddMirror => 'Spiegel-URL hinzufügen';

  @override
  String get configProxySection => 'Proxy';

  @override
  String get configHttpProxy => 'HTTP-Proxy';

  @override
  String get configHttpsProxy => 'HTTPS-Proxy';

  @override
  String get configSaveProxy => 'Proxy speichern';

  @override
  String get configHooksTitle => 'Benutzerdefinierte Skripte';

  @override
  String get configHooksBody =>
      'Skripte, die automatisch zu bestimmten Zeitpunkten ausgeführt werden, z. B. nach dem Synchronisieren von Quellen oder der Installation einer App. Sie können ganze Dateien oder einzelne Schritte ein- und ausschalten.';

  @override
  String get configHooksExposedPhases =>
      'Zeitpunkte, zu denen Skripte ausgeführt werden können';

  @override
  String get configHooksEmpty => 'Noch keine benutzerdefinierten Skripte.';

  @override
  String get configHooksFileEnabled => 'Datei aktiviert';

  @override
  String get configHooksFileHidden => 'Ausgeschaltet';

  @override
  String get configHooksMayAbort => 'Kann den Vorgang stoppen';

  @override
  String get configEntriesEmpty => 'Noch nichts hier.';

  @override
  String get configAddAtom => 'App hinzufügen';

  @override
  String get configAddSet => 'Satz hinzufügen';

  @override
  String get configSetName => 'Satzname';

  @override
  String get configAtomLabel => 'App-Paketname (z. B. android/app/org.example)';

  @override
  String get configTags => 'Tags';

  @override
  String get configAddTag => 'Tag hinzufügen';

  @override
  String get configTagFavorite => 'Favorit';

  @override
  String get configNotes => 'Notizen';

  @override
  String get configEditNote => 'Notiz bearbeiten';

  @override
  String get configNoteHint => 'Leer lassen, um die Notiz zu entfernen';

  @override
  String configEntryVersion(String version) {
    return 'Version: $version';
  }

  @override
  String configEntryPinned(String version) {
    return 'Angeheftet: $version';
  }

  @override
  String get configMaskNotice =>
      'Ignorierte Apps werden beim Überprüfen auf Updates übersprungen. Dies ist getrennt vom Anheften einer Version.';

  @override
  String get configWorld => 'Verfolgte Apps';

  @override
  String get configWorldSets => 'App-Gruppen';

  @override
  String get configWorldSetsHint => 'Benannte Gruppen verfolgter Apps.';

  @override
  String get configRepoSync => 'Synchronisierungsquellen';

  @override
  String get configRepoSyncRunning => 'Quellen werden synchronisiert…';

  @override
  String configRepoSyncDone(int synced, int skipped, int failed) {
    return 'Synchronisiert $synced · Übersprungen $skipped · Fehlgeschlagen $failed';
  }

  @override
  String get configRepoSyncPartialFailure =>
      'Einige Quellen konnten nicht synchronisiert werden';

  @override
  String get configRepoSyncSynced => 'Synchronisiert';

  @override
  String get configRepoSyncSkipped => 'Übersprungen';

  @override
  String get configRepoSyncFailed => 'Fehlgeschlagen';

  @override
  String get configRepoSyncChanged => 'Geändert';

  @override
  String get configRepoSyncEmpty => 'Keine Quellen wurden synchronisiert.';

  @override
  String configLoadFailed(String error) {
    return 'Laden fehlgeschlagen: $error';
  }

  @override
  String get configClose => 'Schließen';

  @override
  String get configCancel => 'Abbrechen';

  @override
  String get configDelete => 'Löschen';

  @override
  String configLine(int line) {
    return 'Linie $line';
  }

  @override
  String configSavedFormatted(String path) {
    return 'Gespeichert und formatiert $path';
  }

  @override
  String get configEditorUndo => 'Rückgängig';

  @override
  String get configEditorRedo => 'Wiederholen';

  @override
  String get configEditorWrap => 'Umbrechen';

  @override
  String get configEditorComplete => 'Fertig';

  @override
  String get configEditorDocs => 'Dokumentation';

  @override
  String get configEditorCheck => 'Überprüfen';

  @override
  String get configEditorFormatOnSave => 'Formatieren (U8)';

  @override
  String get configEditorFormatOnSaveNote =>
      'Beim Speichern wird die Datei automatisch bereinigt (konsistente Einrückung, Anführungszeichen und Zeilenenden).';

  @override
  String get configEditorNoDiagnostics => 'Keine Probleme';

  @override
  String configEditorErrorCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fehler',
      one: '1 Fehler',
    );
    return '$_temp0';
  }

  @override
  String configEditorWarningCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Warnungen',
      one: '1 Warnung',
    );
    return '$_temp0';
  }

  @override
  String configEditorCursorPos(int line, int column) {
    return 'Ln $line, Spalte $column';
  }

  @override
  String get configEditorNoCompletions => 'Keine Vorschläge am Cursor.';

  @override
  String get configEditorNoHover => 'Keine Beschreibung für diesen Punkt.';

  @override
  String get configEditorHoverType => 'Typ';

  @override
  String get configEditorHoverDefault => 'Standard';

  @override
  String get configEditorHoverInvariants => 'Regeln';

  @override
  String get configEditorSyntaxLua => 'Skript';

  @override
  String get configEditorSyntaxIni => 'Einstellungsdatei';

  @override
  String get configEditorSyntaxDiff => 'Änderungen';

  @override
  String get configEditorSyntaxPortage => 'App-Liste';

  @override
  String get configEditorSyntaxPlain => 'Nur-Text';

  @override
  String get pending => 'Ausstehend…';

  @override
  String get preparing => 'Vorbereitung…';

  @override
  String get verifying => 'Überprüfung…';

  @override
  String get paused => 'Pausiert';

  @override
  String etaRemaining(String eta) {
    return '$eta übrig';
  }

  @override
  String get speedStalled => 'Warten auf Daten…';

  @override
  String get setupSectionTitle => 'Quellen-Einrichtung';

  @override
  String get setupSectionBody =>
      'Eingebaute und Drittanbieter-Quellen einrichten. Anmeldung ist optional, und gespeicherte Passwörter bleiben im sicheren Speicher dieses Geräts.';

  @override
  String get setupPrivacyNone => 'Kein Konto';

  @override
  String get setupPrivacyAnonymous => 'Anonym';

  @override
  String get setupPrivacyAccount => 'Konto';

  @override
  String get setupStateReady => 'Bereit';

  @override
  String get setupStateUnconfigured => 'Einrichtung erforderlich';

  @override
  String get setupStateNeedsReauth => 'Anmeldung erforderlich';

  @override
  String get setupStateRateLimited => 'Rate-Begrenzung';

  @override
  String get setupStateNeedsRoot => 'Root erforderlich';

  @override
  String get setupStateUnavailable => 'Nicht verfügbar';

  @override
  String get setupStateError => 'Fehler';

  @override
  String setupRetryAfter(int seconds) {
    return 'Erneut versuchen in ${seconds}s';
  }

  @override
  String get setupRecommended => 'Empfohlen';

  @override
  String get setupQuickStart => 'Aktivieren ohne Anmeldung';

  @override
  String get setupConfigure => 'Einrichten';

  @override
  String get setupSwitchMode => 'Anmeldemethode ändern';

  @override
  String get setupReset => 'Zurücksetzen';

  @override
  String setupResetConfirmTitle(String provider) {
    return 'Zurücksetzen $provider?';
  }

  @override
  String get setupResetConfirmBody =>
      'Löscht gespeicherte Anmeldedaten und setzt diese Quelle zurück.';

  @override
  String setupResetDone(String provider) {
    return '$provider zurücksetzen';
  }

  @override
  String setupQuickStartDone(String provider) {
    return '$provider ist bereit';
  }

  @override
  String get setupThirdPartyBadge => 'Drittanbieter';

  @override
  String get setupEmpty => 'Zurzeit können keine Quellen eingerichtet werden.';

  @override
  String setupLoadFailed(String error) {
    return 'Quelleinrichtung konnte nicht geladen werden: $error';
  }

  @override
  String setupStepRunning(String action) {
    return 'Läuft $action…';
  }

  @override
  String get setupStepRun => 'Ausführen';

  @override
  String get setupFieldRequired => 'Dieses Feld ist erforderlich.';

  @override
  String get setupFieldInvalidPattern =>
      'Wert entspricht nicht dem erforderlichen Format.';

  @override
  String get setupFieldHelpLink => 'Hilfelink';

  @override
  String get setupCopy => 'Kopieren';

  @override
  String get setupCopied => 'Kopiert';

  @override
  String get setupCopyUrl => 'URL kopieren';

  @override
  String get setupOpenWebSignIn => 'Anmeldung öffnen';

  @override
  String get setupWebLoginCancelled =>
      'Anmeldung wurde abgebrochen. Sie können es jederzeit erneut versuchen.';

  @override
  String get setupWebLoginUnavailable =>
      'In-App-WebView-Anmeldung ist auf diesem Host nicht verfügbar. Kopieren Sie die URL, um es extern abzuschließen, und fahren Sie dann fort.';

  @override
  String get setupDeviceCodeLabel => 'Verifizierungscode';

  @override
  String setupDeviceExpiresIn(int seconds) {
    return 'Läuft ab in ${seconds}s';
  }

  @override
  String setupDevicePollInterval(int seconds) {
    return 'Prüft alle ${seconds}s';
  }

  @override
  String get setupHostCapabilityOptional => 'Optional';

  @override
  String get setupHostCapabilityCheck => 'Dieses Gerät überprüfen';

  @override
  String get setupHostCapabilityGranted => 'Auf diesem Gerät verfügbar';

  @override
  String get setupHostCapabilityMissing => 'Auf diesem Gerät nicht verfügbar';

  @override
  String get setupChoiceRequired => 'Wählen Sie eine Option, um fortzufahren.';

  @override
  String get setupRetry => 'Wiederholen';

  @override
  String setupUseFallback(String mode) {
    return 'Wechseln zu $mode';
  }

  @override
  String get setupDone => 'Fertig';

  @override
  String get setupClose => 'Schließen';

  @override
  String get setupPreferences => 'Einstellungen';

  @override
  String get setupCapabilities => 'Funktionen';

  @override
  String get setupActiveMode => 'Aktuelle Anmeldemethode';

  @override
  String setupErrorCode(String code) {
    return 'Fehlercode: $code';
  }

  @override
  String get setupStoredSecretsNotice =>
      'Passwörter und Anmeldeschlüssel werden direkt in einem sicheren Speicher auf diesem Gerät abgelegt und niemals in unverschlüsselten Einstellungsdateien geschrieben.';

  @override
  String get setupRefresh => 'Aktualisieren';

  @override
  String get logsEmptyBody =>
      'Aktivitäten aus Update-Prüfungen, Downloads und Synchronisierungen werden hier angezeigt.';

  @override
  String get logsUnavailable =>
      'Aktivitätsprotokolle sind für diese Verbindung nicht verfügbar.';

  @override
  String get logsRefresh => 'Protokolle neu laden';

  @override
  String get logsTail => 'Neue Protokolle laden';

  @override
  String get logsCopy => 'Protokolle kopieren';

  @override
  String get logsClear => 'Protokolle löschen';

  @override
  String get logsClearConfirmTitle => 'Protokolle löschen?';

  @override
  String get logsClearConfirmBody =>
      'Dies entfernt jede im Speicher gespeicherte Protokollnachricht.';

  @override
  String get logsCancel => 'Abbrechen';

  @override
  String logsCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Protokollnachrichten',
      one: '1 Protokollnachricht',
    );
    return 'Gelöscht $_temp0';
  }

  @override
  String logsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Protokollnachrichten',
      one: '1 Protokollnachricht',
    );
    return 'Kopiert $_temp0';
  }

  @override
  String get logsLevelAll => 'Alle';

  @override
  String get logsLevelInfo => 'Info & höher';

  @override
  String get logsLevelWarn => 'Warnungen & Fehler';

  @override
  String get logsLevelError => 'Nur Fehler';

  @override
  String get logsSearchHint => 'Nach Ziel, Nachricht oder Feldern filtern';

  @override
  String logsStats(int buffered, int capacity) {
    return '$buffered von $capacity zwischengespeichert';
  }

  @override
  String logsDropped(int count) {
    return '$count seit der letzten Abfrage verworfen';
  }

  @override
  String get logsLoadFailed => 'Konnte Protokolle nicht laden';

  @override
  String get logsRetry => 'Wiederholen';

  @override
  String get logsNoMatch => 'Keine Protokolle passen zu den aktuellen Filtern';

  @override
  String get filterMagisk => 'Magisk';

  @override
  String get magiskTrackedHeader => 'Verfolgte Magisk-Module';

  @override
  String get magiskInstalledHeader => 'Nicht verfolgte installierte Module';

  @override
  String get magiskNoTracked => 'Keine verfolgten Magisk-Module.';

  @override
  String get magiskRefresh => 'Installierte Module aktualisieren';

  @override
  String get magiskUnavailableTitle => 'Installierte Module nicht verfügbar';

  @override
  String get magiskUnavailableBody =>
      'Installierte Magisk/KernelSU/APatch-Module können nur auf einem gerooteten Android-Gerät mit einem Modulmanager aufgelistet werden. Verfolgte Magisk-Module werden weiterhin oben angezeigt.';

  @override
  String get magiskInstalledEmpty => 'Es sind keine Magisk-Module installiert.';

  @override
  String get magiskAllInstalledTracked =>
      'Jedes installierte Modul wird bereits verfolgt.';

  @override
  String get magiskInstalledOnDevice => 'Installiert';

  @override
  String get magiskEnabled => 'Aktiviert';

  @override
  String get magiskDisabled => 'Deaktiviert';

  @override
  String get magiskPendingReboot => 'Ausstehender Neustart';

  @override
  String get magiskRemoveMarked => 'Zur Entfernung markiert';

  @override
  String get magiskNotTracked => 'Nicht verfolgt';

  @override
  String get trackingOptionsTitle => 'Update-Einstellungen';

  @override
  String get trackingUnavailable =>
      'Update-Einstellungen sind für diese Verbindung nicht verfügbar.';

  @override
  String get trackingLoadFailed => 'Konnte Update-Einstellungen nicht laden';

  @override
  String get trackingNotTracked =>
      'Diese App wird nicht verfolgt, daher hat sie keine Update-Einstellungen.';

  @override
  String trackingSaveFailed(String error) {
    return 'Konnte nicht speichern: $error';
  }

  @override
  String get trackingPinTitle => 'Aktuelle Version manuell festlegen';

  @override
  String get trackingPinBody =>
      'Wenn UpgradeAll die installierte Version dieser App nicht korrekt lesen kann, geben Sie die Version ein, die Sie derzeit haben. UpgradeAll wird diese beim Suchen nach Updates vergleichen. Dies verhindert Updates nicht.';

  @override
  String get trackingPinLabel => 'Aktuelle Version';

  @override
  String get trackingPinSet => 'Version speichern';

  @override
  String get trackingPinClear => 'Erkenntnisbasierte Version verwenden';

  @override
  String get trackingPinInvalid =>
      'Geben Sie eine Version ohne Leerzeichen ein.';

  @override
  String get trackingEntryMissing =>
      'Konnte nicht finden, wo diese App verfolgt wird.';

  @override
  String get trackingBetaTitle => 'Beta-Versionen einbeziehen';

  @override
  String get trackingBetaBody =>
      'Auch Beta-Versionen dieser App als Updates anbieten.';

  @override
  String get trackingPrereleaseTitle => 'Vorschauversionen einbeziehen';

  @override
  String get trackingPrereleaseBody =>
      'Biete auch Vorschau- (Pre-Release-) Versionen dieser App an. Beta- und Vorschauversionen werden separat ausgewählt.';

  @override
  String get trackingMaskTitle => 'Updates für diese App ignorieren';

  @override
  String get trackingMaskBody =>
      'Updates für diese App nicht mehr anbieten. Sie können dies jederzeit wieder aktivieren.';

  @override
  String get trackingMaskInherited =>
      'Updates für diese App werden aufgrund einer allgemeinen Regel ignoriert. Ändern Sie dies im Texteditor.';

  @override
  String get trackingTagsLabel => 'Tags';

  @override
  String get trackingTagsHelp => 'Tags durch Kommas trennen.';

  @override
  String get trackingNoteLabel => 'Hinweis';

  @override
  String get trackingSaveTagsNotes => 'Tags & Hinweis speichern';

  @override
  String get trackingOpenInEditor => 'Im Texteditor öffnen';

  @override
  String trackingAdvancedFile(String path) {
    return 'Die Einstellungen für $path wurden manuell angepasst';
  }

  @override
  String get trackingAdvancedBody =>
      'Einfache Steuerungen sind für manuell bearbeitete Einstellungen ausgeblendet. Ändern Sie diese im Texteditor.';

  @override
  String get discoverTitle => 'Apps entdecken';

  @override
  String get discoverReload => 'Neu laden';

  @override
  String get discoverSearchHint => 'Apps aus Ihren Quellen suchen';

  @override
  String get discoverCategoryCoolapk => 'CoolApk';

  @override
  String get discoverTrack => 'Verfolgen';

  @override
  String get discoverUntrack => 'Nicht mehr verfolgen';

  @override
  String get discoverTrackedBadge => 'Verfolgt';

  @override
  String discoverTracked(String name) {
    return 'Jetzt verfolgt $name';
  }

  @override
  String discoverUntracked(String name) {
    return 'Verfolgung gestoppt $name';
  }

  @override
  String discoverResultCount(int visible, int total) {
    return '$visible von $total Apps';
  }

  @override
  String get discoverNoMatches => 'Keine Apps gefunden';

  @override
  String get discoverEmptyTitle => 'Noch keine Apps aus Ihren Quellen';

  @override
  String get discoverEmptyBody =>
      'Fügen Sie die offizielle App-Quelle hinzu und synchronisieren Sie sie, um ihre Apps zu durchsuchen.';

  @override
  String get discoverEmptyConfiguredBody =>
      'Die offizielle Quelle ist eingerichtet, aber es wurden keine Apps gefunden. Synchronisiere sie, und lade dann neu.';

  @override
  String get discoverUnavailableTitle =>
      'Quellen können nicht durchsucht werden';

  @override
  String get discoverUnavailableBody =>
      'Diese Verbindung kann keine Apps von Ihren Quellen auflisten.';

  @override
  String get discoverLoadFailed =>
      'Apps konnten nicht von Ihren Quellen geladen werden';

  @override
  String get discoverOfficialTitle => 'Offizielle App-Quelle';

  @override
  String get discoverOfficialBody =>
      'Füge die offizielle UpgradeAll-App-Quelle (DUpdateSystem/UpgradeAll-rules) hinzu und synchronisiere sie.';

  @override
  String get discoverOfficialConfigured => 'Hinzugefügt';

  @override
  String get discoverOfficialAdd => 'Hinzufügen & synchronisieren';

  @override
  String get discoverOfficialSync => 'Synchronisieren';

  @override
  String discoverOfficialAdded(String alias) {
    return 'Hinzugefügt und synchronisiert $alias';
  }

  @override
  String discoverOfficialSynced(String alias) {
    return 'Synchronisiert $alias';
  }

  @override
  String discoverOfficialSyncFailed(String alias, String error) {
    return 'Synchronisation von $alias fehlgeschlagen: $error';
  }

  @override
  String get discoverRepoSynced => 'synchronisiert';

  @override
  String get discoverRepoNotSynced => 'nicht synchronisiert';

  @override
  String discoverRepoBranch(String branch) {
    return 'Zweig $branch';
  }

  @override
  String discoverRepoBranchMismatch(String actual, String expected) {
    return 'Diese Quelle ist aktiv $actual, aber sie ist auf Folgen eingestellt $expected. Synchronisiere, um zu wechseln.';
  }

  @override
  String discoverRepoPackageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Apps',
      one: '1 App',
    );
    return '$_temp0';
  }

  @override
  String discoverInvalidPackages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Apps konnten nicht gelesen werden',
      one: '1 App konnte nicht gelesen werden',
    );
    return '$_temp0';
  }

  @override
  String get authorizePermission => 'Autorisieren';

  @override
  String get permissionNameNetwork => 'Netzwerkzugriff';

  @override
  String permissionNameNetworkHost(String host) {
    return 'Netzwerkzugriff auf $host';
  }

  @override
  String permissionNameSource(String source) {
    return 'Quelle $source verwenden';
  }

  @override
  String permissionNameBridge(String bridge) {
    return 'Verwendung der $bridge Brücke';
  }

  @override
  String permissionNameOther(String id) {
    return 'Berechtigung $id';
  }

  @override
  String get permissionRequiredNetwork =>
      'Netzwerkzugriffsberechtigung erforderlich';

  @override
  String permissionRequiredNamed(String names) {
    return 'Berechtigung erforderlich: $names';
  }

  @override
  String get permissionRequiredGeneric => 'Berechtigung erforderlich';

  @override
  String permissionRequiredTapToAuthorize(String summary) {
    return '$summary. Tippen Sie auf Autorisieren, um es zu überprüfen und zu gewähren.';
  }

  @override
  String get permissionRequiredDetailBody =>
      'Dieses Paket kann nicht überprüft werden, bis Sie die fehlende Berechtigung gewähren. Nichts wird gewährt, bis Sie bestätigen.';

  @override
  String get authorizeAttention => 'Autorisieren';

  @override
  String get summaryNeedsIntervention => 'Handlung erforderlich';

  @override
  String summaryNeedsAttentionBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pakete erfordern Aufmerksamkeit',
      one: '1 Paket erfordert Aufmerksamkeit',
    );
    return '$_temp0';
  }

  @override
  String get autogenPasteUrlQuickFill => 'URL einfügen zum Schnellfüllen';

  @override
  String get autogenSupportedSources => 'Hinzufügen von';

  @override
  String get autogenGithubSource => 'GitHub-Projekt';

  @override
  String get autogenGitlabSource => 'GitLab-Projekt';

  @override
  String get autogenCodebergSource => 'Codeberg-Projekt';

  @override
  String get autogenGiteaSource => 'Gitea- / Forgejo-Projekt';

  @override
  String get autogenGitSource => 'Git-Repository (Tags / .zip)';

  @override
  String get autogenGitSourceBody =>
      'Tags im entfernten Git-Repository verfolgen und Quellcode als .zip-Archiv herunterladen';

  @override
  String get autogenGiteaHost => 'Gitea- / Forgejo-Host';

  @override
  String get autogenGitRemoteUrl => 'URL des entfernten Git-Repositorys';

  @override
  String get autogenGitRemoteUrlHelp =>
      'Unterstützt https://, http://, git://, ssh:// und git@host:owner/repo.git';

  @override
  String get autogenGitSourceIdOptional =>
      'Quell-ID für die SSH-Schlüsselbindung (optional)';

  @override
  String get autogenGitIsolatedSshKeys =>
      'Für diese Quelle nur isolierte SSH-Schlüssel verwenden';

  @override
  String autogenForgeSourceBody(String forge) {
    return 'Eine Android-App verfolgen, die veröffentlicht wurde in $forge Releases';
  }

  @override
  String get autogenInstalledSourceTitle => 'Apps auf diesem Gerät';

  @override
  String get autogenInstalledSourceBody =>
      'Installierte Apps finden, die UpgradeAll auf dem neuesten Stand halten kann, einschließlich Apps von F-Droid';

  @override
  String get autogenUrlLabel => 'Projekt-URL';

  @override
  String get autogenUrlNotMatched =>
      'Diese URL entspricht keinem GitHub- oder GitLab-Projekt';

  @override
  String autogenForgeFormDescription(String forge) {
    return 'Geben Sie das $forge Projekt und den Android-Paketnamen seiner App ein.';
  }

  @override
  String get autogenPickInstalledApp => 'Wählen Sie eine installierte App';

  @override
  String get autogenSearchInstalledApps => 'Nach App-Name oder Paket suchen';

  @override
  String get autogenIncludeSystemApps => 'System-Apps einbeziehen';

  @override
  String get autogenNoInstalledApps =>
      'Keine installierten Apps verfügbar. Sie können den Paketnamen manuell eingeben.';

  @override
  String autogenOwnerLabel(String forge) {
    return '$forge Eigentümer';
  }

  @override
  String autogenRepositoryLabel(String forge) {
    return '$forge Repository';
  }

  @override
  String get autogenCheckRepository => 'Überprüfen';

  @override
  String get autogenRepoChecking => 'Überprüfung…';

  @override
  String get autogenRepoExists => 'Repository existiert';

  @override
  String get autogenRepoNotFound => 'Repository nicht gefunden';

  @override
  String get autogenRepoCheckNeedsInput =>
      'Bitte zuerst den Besitzer und das Repository eingeben';

  @override
  String get autogenRepoCheckFailed =>
      'Repository konnte nicht überprüft werden';

  @override
  String get autogenGitlabHost =>
      'GitLab-Host (optional, für selbst gehostete)';

  @override
  String get autogenDisplayNameOptional => 'Anzeigename (optional)';

  @override
  String get autogenPreview => 'Vorschau';

  @override
  String get autogenInputIncomplete =>
      'Bitte den Besitzer, das Repository und den Android-Paketnamen eingeben.';

  @override
  String autogenPreviewSummary(int candidates, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      candidates,
      locale: localeName,
      other: '$candidates Apps zum Hinzufügen',
      one: '1 App zum Hinzufügen',
      zero: 'Keine neuen Apps zum Hinzufügen',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: ' · $skipped nicht hinzugefügt',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get backgroundLoading =>
      'Lade Einstellungen für Hintergrundüberprüfung…';

  @override
  String get backgroundAndroidOnly =>
      'Periodische Hintergrundüberprüfungen und Benachrichtigungen sind auf Android verfügbar.';

  @override
  String get backgroundInterval => 'Prüfintervall';

  @override
  String backgroundEveryHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Jede $hours Stunden',
      one: 'Jede Stunde',
    );
    return '$_temp0';
  }

  @override
  String get backgroundWifiOnly => 'Nur WLAN';

  @override
  String get backgroundWifiOnlyBody =>
      'Hintergrundüberprüfungen nur in unbeschränkten Netzwerken durchführen.';

  @override
  String get backgroundChargingOnly => 'Nur während des Ladevorgangs';

  @override
  String get backgroundNotify => 'Über Updates benachrichtigen';

  @override
  String get backgroundNotifyBody =>
      'Benachrichtigung anzeigen, wenn eine Hintergrundüberprüfung Updates findet.';

  @override
  String get backgroundNotifications => 'Benachrichtigungen';

  @override
  String get backgroundNotificationsAllowed => 'Erlaubt';

  @override
  String get backgroundNotificationsBlocked => 'Blockiert';

  @override
  String get backgroundNotificationsAllowedBody =>
      'UpgradeAll kann Update- und Download-Benachrichtigungen anzeigen.';

  @override
  String get backgroundNotificationsBlockedBody =>
      'Benachrichtigungen sind blockiert. Hintergrundüberprüfungen werden weiterhin durchgeführt, aber es wird keine Benachrichtigung angezeigt.';

  @override
  String get backgroundAllow => 'Zulassen';

  @override
  String get backgroundWaiting => 'Wartet…';

  @override
  String get backgroundRunNow => 'Jetzt prüfen';

  @override
  String get backgroundRunNowBody =>
      'Führen Sie eine einzelne Update-Prüfung im Hintergrund durch.';

  @override
  String get backgroundRunScheduled =>
      'Hintergrundprüfung geplant. Ergebnisse erscheinen als Benachrichtigung.';

  @override
  String get backgroundRunUnavailable =>
      'Hintergrundprüfungen sind auf dieser Plattform nicht verfügbar.';

  @override
  String backgroundLastCheck(int updates, int checked) {
    String _temp0 = intl.Intl.pluralLogic(
      updates,
      locale: localeName,
      other: 'Letzte Prüfung: $updates Updates',
      one: 'Letzte Prüfung: 1 Update',
      zero: 'Letzte Prüfung: keine Updates',
    );
    String _temp1 = intl.Intl.pluralLogic(
      checked,
      locale: localeName,
      other: '$checked Apps',
      one: '1 App',
    );
    return '$_temp0 in $_temp1';
  }

  @override
  String backgroundLastCheckFailed(String error) {
    return 'Letzte Prüfung fehlgeschlagen: $error';
  }

  @override
  String get installMethodTitle => 'So installieren Sie Apps';

  @override
  String get installMethodSystem => 'Systeminstallateur';

  @override
  String get installMethodShizuku => 'Shizuku';

  @override
  String get installMethodRoot => 'Root';

  @override
  String get installMethodSystemBody =>
      'Android fordert Sie auf, jede Installation zu bestätigen.';

  @override
  String get installMethodShizukuBody =>
      'Installiert ohne Bestätigungsklick, über die Shizuku-App. Root ist nicht erforderlich.';

  @override
  String get installMethodRootBody =>
      'Installiert stillschweigend mit Root-Zugang.';

  @override
  String get installShizukuNotReady =>
      'Shizuku ist ausgewählt, aber noch nicht bereit.';

  @override
  String installShizukuNotReadyDetail(String detail) {
    return 'Shizuku ist ausgewählt, aber noch nicht bereit: $detail';
  }

  @override
  String get installRootNotReady =>
      'Root ist ausgewählt, aber Root-Zugang ist nicht verfügbar. Installationen werden fehlschlagen, bis Root-Zugang gewährt wird.';

  @override
  String get installShizukuTitle => 'Shizuku';

  @override
  String get installRootTitle => 'Root-Zugang';

  @override
  String get installShizukuUnavailable =>
      'Shizuku-Status ist auf dieser Plattform nicht verfügbar.';

  @override
  String get installGrant => 'Gewähren';

  @override
  String get statusReady => 'Bereit';

  @override
  String get statusPermissionRequired => 'Berechtigung erforderlich';

  @override
  String get statusPermissionDenied => 'Berechtigung verweigert';

  @override
  String get statusNotRunning => 'Läuft nicht';

  @override
  String get statusAvailableLabel => 'Verfügbar';

  @override
  String get statusUnavailableLabel => 'Nicht verfügbar';

  @override
  String get shizukuReady => 'Shizuku ist bereit.';

  @override
  String get shizukuReadyRoot => 'Shizuku ist bereit (läuft mit Root-Rechten).';

  @override
  String get shizukuPermissionDenied =>
      'Shizuku-Berechtigung wurde verweigert. Erlaube UpgradeAll in der Shizuku-App.';

  @override
  String get shizukuPermissionRequired =>
      'Shizuku läuft. Gewähre UpgradeAll-Berechtigung, um mit Shizuku zu installieren.';

  @override
  String get shizukuNotRunning =>
      'Shizuku ist installiert, aber läuft nicht. Starte Shizuku und versuche es erneut.';

  @override
  String get shizukuNotInstalled => 'Shizuku ist nicht installiert.';

  @override
  String get installAutoDelete =>
      'Heruntergeladene Datei nach Installation löschen';

  @override
  String get installAutoDeleteBody =>
      'Nur heruntergeladene Installationsdateien, die von UpgradeAll im eigenen Download-Cache gespeichert wurden, werden entfernt, und nur nach einer erfolgreichen Installation.';

  @override
  String get deviceEdit => 'Gerät bearbeiten';

  @override
  String get deviceEditAction => 'Bearbeiten';

  @override
  String get deviceViewPackages => 'Apps ansehen';

  @override
  String get deviceAddressHelp =>
      'Host:Port eingeben, tcp://host:port oder http(s)://host:port';

  @override
  String get deviceTokenLabel => 'Zugriffspasswort (optional)';

  @override
  String get deviceTokenHelp =>
      'Nur erforderlich, wenn das andere Gerät ein Passwort benötigt. Sicher auf diesem Gerät gespeichert.';

  @override
  String get deviceTestConnection => 'Verbindung testen';

  @override
  String get deviceInvalidAddress =>
      'Geben Sie eine gültige Geräteadresse ein, zum Beispiel tcp://192.168.1.20:7420.';

  @override
  String get deviceNameRequired => 'Geben Sie einen Gerätenamen ein.';

  @override
  String deviceConnectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verfolgte Apps',
      one: '1 verfolgte App',
      zero: 'keine verfolgten Apps',
    );
    return 'Verbunden: $_temp0.';
  }

  @override
  String get discoverBrowse => 'Durchsuchen Sie Apps aus Quellen';

  @override
  String get discoverBrowseBody =>
      'Finden Sie Apps in den von Ihnen hinzugefügten Quellen und verfolgen Sie sie.';

  @override
  String get setupPermissionsGranted => 'Berechtigungen erteilt';

  @override
  String setupPermissionsPending(int count) {
    return '$count Berechtigungen ausstehend';
  }

  @override
  String deviceConnectedCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verfolgte Apps',
      one: '1 verfolgte App',
      zero: 'keine verfolgten Apps',
    );
    return 'Verbunden · $_temp0';
  }

  @override
  String deviceUnreachable(String reason) {
    return 'Verbindung konnte nicht hergestellt werden: $reason';
  }

  @override
  String deviceUnreachableShort(String reason) {
    return 'Verbindung konnte nicht hergestellt werden · $reason';
  }

  @override
  String get deviceUnknownError => 'unbekannter Fehler';

  @override
  String get deviceInvalidEndpointStatus => 'Ungültige Geräteadresse.';

  @override
  String get deviceNotTested => 'Noch nicht getestet.';

  @override
  String get deviceNoPackages => 'Keine verfolgten Apps auf diesem Gerät.';

  @override
  String get close => 'Schließen';

  @override
  String get save => 'Speichern';

  @override
  String get backupLocalSection => 'Sicherung in eine Datei';

  @override
  String get backupLocalBody =>
      'Speichert Ihre Einstellungen, Quellen, benutzerdefinierten Skripte und verfolgten Apps. Passwörter, Anmeldeschlüssel und andere Geheimnisse werden sicher auf diesem Gerät gespeichert und aus Sicherheitsgründen von Sicherungen ausgeschlossen.';

  @override
  String get backupExport => 'Backup exportieren';

  @override
  String get backupRestoreFile => 'Aus Datei wiederherstellen';

  @override
  String get backupNeedsService =>
      'Backup ist nicht verfügbar, weil der UpgradeAll-Dienst nicht verbunden ist.';

  @override
  String get restoreNeedsService =>
      'Wiederherstellen ist nicht verfügbar, da der UpgradeAll-Dienst nicht verbunden ist.';

  @override
  String get backupNothingToSave => 'Es gibt noch nichts zu sichern.';

  @override
  String backupReadFailed(String error) {
    return 'Ihre Einstellungen konnten nicht gelesen werden: $error';
  }

  @override
  String get backupExportCancelled => 'Export abgebrochen.';

  @override
  String get backupExportFailed => 'Export fehlgeschlagen.';

  @override
  String backupTextTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien',
      one: '1 Datei',
    );
    return 'Backup ($_temp0)';
  }

  @override
  String get backupTextNote =>
      'Eine Datei auszuwählen ist nur auf Android verfügbar. Kopieren Sie diesen Backup-Text und speichern Sie ihn an einem sicheren Ort.';

  @override
  String get backupPasteTitle => 'Backup einfügen';

  @override
  String get backupPasteHint =>
      'Fügen Sie den Inhalt einer UpgradeAll-Backup-Datei ein';

  @override
  String get continueAction => 'Weiter';

  @override
  String get restoreCancelled => 'Wiederherstellung abgebrochen.';

  @override
  String get restoreOpenFailed =>
      'Die Backup-Datei konnte nicht geöffnet werden.';

  @override
  String get restoreConfirmTitle => 'Backup wiederherstellen?';

  @override
  String restoreConfirmBody(String source, int count, String created) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien',
      one: '1 Datei',
    );
    return '$source enthält $_temp0$created.\n\nBeim Wiederherstellen werden die entsprechenden Einstellungen auf diesem Gerät ersetzt. Einstellungen, die nicht in der Sicherung enthalten sind, bleiben erhalten.';
  }

  @override
  String restoreCreatedAt(String date) {
    return ' (erstellt $date)';
  }

  @override
  String get restoreAction => 'Wiederherstellen';

  @override
  String get restoreSourceFile => 'Das Backup';

  @override
  String restoreSourceWebdav(String name) {
    return 'Das WebDAV-Backup $name';
  }

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien',
      one: '1 Datei',
    );
    return 'Wiederhergestellt $_temp0.';
  }

  @override
  String restorePartial(int restored, int failed, String details) {
    String _temp0 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored Dateien',
      one: '1 Datei',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed fehlgeschlagen',
      one: '1 fehlgeschlagen',
    );
    return 'Wiederhergestellt $_temp0, $_temp1: $details';
  }

  @override
  String get backupInvalidEmpty => 'Die Datei ist leer.';

  @override
  String get backupInvalidTooLarge => 'Die Backup-Datei ist zu groß.';

  @override
  String get backupInvalidJson =>
      'Dies ist kein gültiges UpgradeAll-Backup (die Datei ist beschädigt oder kein Backup).';

  @override
  String get backupInvalidFormat => 'Dies ist kein gültiges UpgradeAll-Backup.';

  @override
  String get backupInvalidNotBackup =>
      'Diese Datei ist kein UpgradeAll-Backup.';

  @override
  String backupInvalidVersion(String version) {
    return 'Dieses Backup wurde von einer neueren Version von UpgradeAll erstellt (Version $version). Aktualisieren Sie UpgradeAll und versuchen Sie es erneut.';
  }

  @override
  String get backupInvalidNoFiles => 'Das Backup enthält keine Dateiliste.';

  @override
  String get backupInvalidBadEntry => 'Das Backup enthält beschädigte Inhalte.';

  @override
  String get backupInvalidEntryFields =>
      'Das Backup enthält einen Teil ohne Pfad oder Inhalt.';

  @override
  String backupInvalidPath(String path) {
    return 'Das Backup enthält eine Datei, die nicht zu den UpgradeAll-Einstellungen gehört: $path';
  }

  @override
  String backupInvalidDuplicate(String path) {
    return 'Das Backup listet $path zweimal auf.';
  }

  @override
  String get backupInvalidEmptyFiles => 'Das Backup enthält keine Dateien.';

  @override
  String get webdavSection => 'WebDAV (Online-Speicher)';

  @override
  String get webdavUnavailable =>
      'WebDAV-Backup ist nur in der Android-App verfügbar.';

  @override
  String get webdavUrl => 'Serveradresse';

  @override
  String get webdavPath => 'Ordner auf dem Server (optional)';

  @override
  String get webdavFilename => 'Name der Backup-Datei';

  @override
  String get webdavUsername => 'Benutzername (optional)';

  @override
  String get webdavPassword => 'Passwort (optional)';

  @override
  String get webdavPasswordStored =>
      'Ein Passwort ist sicher auf diesem Gerät gespeichert. Lassen Sie es leer, um es zu behalten.';

  @override
  String get webdavPasswordNotStored => 'Sicher auf diesem Gerät gespeichert.';

  @override
  String get webdavRemovePassword => 'Gespeichertes Passwort entfernen';

  @override
  String get webdavUpload => 'Auf WebDAV sichern';

  @override
  String get webdavRestore => 'Von WebDAV wiederherstellen';

  @override
  String get webdavList => 'Sicherungen anzeigen';

  @override
  String get webdavSaved => 'WebDAV-Einstellungen gespeichert.';

  @override
  String get webdavPasswordRemoved => 'Gespeichertes WebDAV-Passwort entfernt.';

  @override
  String get webdavConnected => 'Mit dem WebDAV-Server verbunden.';

  @override
  String get webdavConnectFailed =>
      'Verbindung zum WebDAV-Server konnte nicht hergestellt werden.';

  @override
  String webdavUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien',
      one: '1 Datei',
    );
    return 'Sicherung hochgeladen ($_temp0).';
  }

  @override
  String get webdavUploadFailed => 'WebDAV-Upload fehlgeschlagen.';

  @override
  String get webdavDownloadFailed =>
      'Sicherung konnte nicht von WebDAV heruntergeladen werden.';

  @override
  String get webdavListFailed =>
      'WebDAV-Sicherungen konnten nicht aufgelistet werden.';

  @override
  String get webdavNoBackups => 'Keine Sicherungen im WebDAV-Ordner gefunden.';

  @override
  String webdavFoundBackups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sicherungen gefunden. Zum Wiederherstellen eine antippen.',
      one: '1 Sicherung gefunden. Zum Wiederherstellen antippen.',
    );
    return '$_temp0';
  }

  @override
  String get configFileMakeConf => 'Allgemeine Update-Einstellungen';

  @override
  String get configFileMakeConfBody =>
      'Update-Kanäle, zusätzliche Optionen, Spiegelserver und Proxies';

  @override
  String get configFileMakeGlobals => 'Standardeinstellungen';

  @override
  String get configFileMakeGlobalsBody =>
      'Eingebaute Standardwerte werden verwendet, wenn Sie eine Einstellung nicht geändert haben';

  @override
  String get configFileMakeDefaults => 'Standardeinstellungen';

  @override
  String get configFileMakeDefaultsBody =>
      'Standardwerte, die von den ausgewählten Standardeinstellungen bereitgestellt werden';

  @override
  String get configFileEnv => 'Umgebungseinstellungen';

  @override
  String get configFileEnvBody =>
      'Zusätzliche Einstellungen, die an Downloads und Skripte übergeben werden';

  @override
  String get configFileBashrc => 'Skripte installieren';

  @override
  String get configFileBashrcBody =>
      'Skripte, die ausgeführt werden, während eine App vorbereitet oder installiert wird';

  @override
  String get configFileEnvHook => 'Pro-App-Umgebungsskripte';

  @override
  String get configFileEnvHookBody =>
      'Skripte, die Einstellungen für bestimmte Apps ändern';

  @override
  String get configFilePostsync => 'Nach-Synchronisations-Skripte';

  @override
  String get configFilePostsyncBody =>
      'Skripte, die nach der Synchronisation von Quellen ausgeführt werden';

  @override
  String get configFileRepoPostsync =>
      'Quellen-spezifische Nach-Synchronisations-Skripte';

  @override
  String get configFileRepoPostsyncBody =>
      'Skripte, die eine Quelle ausführt, nachdem sie synchronisiert wurde';

  @override
  String get configFilePatch => 'Patches';

  @override
  String get configFilePatchBody =>
      'Benutzerdefinierte Änderungen, die vor der Installation auf Apps angewendet werden';

  @override
  String get configFilePackageMask => 'Ignorierte Apps';

  @override
  String get configFilePackageMaskBody =>
      'Apps und Versionen, die beim Überprüfen auf Updates übersprungen werden';

  @override
  String get configFilePackageUnmask => 'Nicht länger ignorierte Apps';

  @override
  String get configFilePackageUnmaskBody =>
      'Apps, die trotz einer allgemeinen Regel wieder Updates erhalten sollen';

  @override
  String get configFileAcceptKeywords => 'Pro-App-Update-Kanäle';

  @override
  String get configFileAcceptKeywordsBody =>
      'Welche Release-Kanäle jede App akzeptiert, z. B. Beta-Versionen';

  @override
  String get configFilePackageUse => 'Pro-App-Optionen';

  @override
  String get configFilePackageUseBody =>
      'Optionen, die nur für bestimmte Apps gelten';

  @override
  String get configFilePackageEnv => 'Pro-App-Einstellungen';

  @override
  String get configFilePackageEnvBody =>
      'Einstellungsdateien, die nur für bestimmte Apps verwendet werden';

  @override
  String get configFilePackageLicense => 'Pro-App-Lizenzen';

  @override
  String get configFilePackageLicenseBody =>
      'Welche Lizenzen für bestimmte Apps akzeptiert werden';

  @override
  String get configFileMirrors => 'Download-Spiegel';

  @override
  String get configFileMirrorsBody => 'Alternative Download-Server';

  @override
  String get configFileWorldBody => 'Die Apps, die UpgradeAll aktuell hält';

  @override
  String get configFileWorldSetsBody => 'Gruppen verfolgter Apps';

  @override
  String configFileSet(String name) {
    return 'App-Gruppe: $name';
  }

  @override
  String get configFileSetBody => 'Apps in dieser Gruppe';

  @override
  String get configFileReposConf => 'App-Quellen';

  @override
  String get configFileReposConfBody =>
      'Woher App-Listen heruntergeladen werden';

  @override
  String get configFilePermissions => 'Quellberechtigungen';

  @override
  String get configFilePermissionsBody =>
      'Welche Berechtigungen Sie für Quellen und Skripte erlaubt haben';

  @override
  String get configFileOther => 'Andere Einstellungsdatei';

  @override
  String get configKeywordStable => 'Stabile Versionen';

  @override
  String get configKeywordBeta => 'Beta-Versionen';

  @override
  String get configKeywordPrerelease => 'Vorschau-Versionen';

  @override
  String get configKeywordAll => 'Alle Kanäle';

  @override
  String get configFeatureUserpriv =>
      'Builds mit eingeschränkten Berechtigungen ausführen';

  @override
  String get configFeatureTest => 'App-Tests beim Erstellen ausführen';

  @override
  String get configFeatureUnknownWarn => 'Vor unbekannten Optionen warnen';

  @override
  String get hookPhasePkgPretend => 'Vor der Überprüfung einer Installation';

  @override
  String get hookPhasePkgSetup => 'Vor der Vorbereitung einer Installation';

  @override
  String get hookPhasePkgNofetch => 'Wenn ein Download fehlt';

  @override
  String get hookPhaseSrcUnpack => 'Beim Entpacken';

  @override
  String get hookPhaseSrcPrepare => 'Beim Vorbereiten von Dateien';

  @override
  String get hookPhaseSrcInstall => 'Beim Installieren von Dateien';

  @override
  String get hookPhasePkgPreinst => 'Kurz vor der Installation';

  @override
  String get hookPhasePkgPostinst => 'Kurz nach der Installation';

  @override
  String get hookPhasePostsync => 'Nach dem Synchronisieren der Quellen';

  @override
  String get hookPhaseRepoPostsync => 'Nach dem Synchronisieren einer Quelle';

  @override
  String hookErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fehler',
      one: '1 Fehler',
    );
    return '$_temp0';
  }

  @override
  String get diagSeverityError => 'Fehler';

  @override
  String get diagSeverityWarning => 'Warnung';

  @override
  String get diagSeverityInfo => 'Info';

  @override
  String diagPosition(int line, int column) {
    return 'Linie $line, Spalte $column';
  }

  @override
  String get configMessageUnknown =>
      'UpgradeAll meldete ein Problem mit dieser Datei.';

  @override
  String get cfgMsgConfigAcceptKeywordsDescription =>
      'Welche Release-Kanäle akzeptiert werden, z. B. stabile, Beta- oder Vorschauversionen.';

  @override
  String get cfgMsgConfigAcceptLicenseDescription =>
      'Welche Lizenzen akzeptiert werden.';

  @override
  String get cfgMsgConfigDistdirDescription =>
      'Ordner, in dem heruntergeladene Dateien gespeichert werden.';

  @override
  String get cfgMsgConfigEmergeDefaultOptsDescription =>
      'Standardoptionen, die bei der Installation verwendet werden.';

  @override
  String get cfgMsgConfigFeaturesDescription =>
      'Zusätzliche Optionen, die ändern, wie Installationen und Builds durchgeführt werden.';

  @override
  String get cfgMsgConfigFeaturesTestDescription =>
      'Die App-Tests während des Builds ausführen.';

  @override
  String get cfgMsgConfigFeaturesUnknownFeaturesWarnDescription =>
      'Warnen, wenn eine Option nicht erkannt wird.';

  @override
  String get cfgMsgConfigFeaturesUserprivDescription =>
      'Builds aus Sicherheitsgründen mit eingeschränkten Berechtigungen ausführen.';

  @override
  String get cfgMsgConfigGentooMirrorsDescription =>
      'Alternative Server, die für Downloads verwendet werden.';

  @override
  String get cfgMsgConfigMakeoptsDescription =>
      'Wie viele Jobs gleichzeitig ausgeführt werden können.';

  @override
  String get cfgMsgConfigNotesDescription =>
      'Eine persönliche Notiz, die einer verfolgten App angehängt ist.';

  @override
  String get cfgMsgConfigPortageLogdirDescription =>
      'Ordner, in dem Build-Protokolle gespeichert werden.';

  @override
  String get cfgMsgConfigPortageTmpdirDescription =>
      'Ordner, der für temporäre Dateien während des Builds verwendet wird.';

  @override
  String get cfgMsgConfigReposConfPriorityDescription =>
      'Wenn Quellen sich überschneiden, gewinnt die mit der höheren Priorität.';

  @override
  String get cfgMsgConfigReposConfSyncHooksOnlyOnChangeDescription =>
      'Nach-Synchronisations-Skripte nur ausführen, wenn sich die Quelle tatsächlich geändert hat.';

  @override
  String get cfgMsgConfigTagsDescription =>
      'Labels, die Sie an verfolgte Apps anhängen.';

  @override
  String get cfgMsgConfigUseDescription =>
      'Optionale Funktionen, die ein- oder ausgeschaltet werden können.';

  @override
  String get cfgMsgConfigUseOrderDescription =>
      'Die Reihenfolge, in der Funktionseinstellungen angewendet werden.';

  @override
  String get cfgMsgHookApiEapplyUserDescription =>
      'Wendet Ihre Patches auf eine App an.';

  @override
  String get cfgMsgHookApiGetterBuiltinDescription =>
      'Eingebaute Hilfsfunktionen für Skripte.';

  @override
  String get cfgMsgHookCtxAbortDescription => 'Stoppt den aktuellen Vorgang.';

  @override
  String get cfgMsgHookCtxHostHttpGetDescription =>
      'Lädt Inhalte von einer Webadresse herunter.';

  @override
  String get cfgMsgHookCtxLogDescription =>
      'Schreibt eine Nachricht ins Aktivitätsprotokoll.';

  @override
  String get cfgMsgHookCtxWorkDirDescription =>
      'Der Ordner, in dem das Skript arbeitet.';

  @override
  String get cfgMsgHookDisabledMarkerDescription =>
      'Markiert einen Skriptschritt als deaktiviert.';

  @override
  String get cfgMsgWorldPinVersionDescription =>
      'Eine Version, die Sie manuell eingegeben haben, um sie mit Updates zu vergleichen.';

  @override
  String get cfgMsgConfigDownloadAutoRetryMaxAttemptsDescription =>
      'Wie oft ein fehlgeschlagener Download erneut versucht wird.';

  @override
  String get cfgMsgConfigDownloadResumeDescription =>
      'Unterbrochene Downloads fortsetzen, anstatt neu zu starten.';

  @override
  String get cfgMsgConfigDownloadRetryBackoffMsDescription =>
      'Wie lange gewartet wird, bevor ein fehlgeschlagener Download erneut versucht wird.';

  @override
  String get cfgMsgConfigFetchcommandDescription =>
      'Benutzerdefinierter Befehl zum Herunterladen von Dateien.';

  @override
  String get cfgMsgConfigResumecommandDescription =>
      'Benutzerdefinierter Befehl zum Fortsetzen unterbrochener Downloads.';

  @override
  String get cfgMsgConfigHttpProxyDescription =>
      'Proxy-Server, der für HTTP-Downloads verwendet wird.';

  @override
  String get cfgMsgConfigHttpsProxyDescription =>
      'Proxy-Server, der für HTTPS-Downloads verwendet wird.';

  @override
  String get cfgMsgConfigMirrorsDescription => 'Alternative Download-Server.';

  @override
  String get cfgMsgConfigPackageAcceptKeywordsDescription =>
      'Freigabekanäle, die für bestimmte Apps akzeptiert werden.';

  @override
  String get cfgMsgConfigPackageEnvDescription =>
      'Einstellungen, die für bestimmte Apps verwendet werden.';

  @override
  String get cfgMsgConfigPackageLicenseDescription =>
      'Lizenzen, die für bestimmte Apps akzeptiert werden.';

  @override
  String get cfgMsgConfigPackageMaskDescription =>
      'Apps und Versionen, die beim Überprüfen auf Updates ignoriert werden.';

  @override
  String get cfgMsgConfigPackageUnmaskDescription =>
      'Apps, die erneut Updates erhalten.';

  @override
  String get cfgMsgConfigPackageUseDescription =>
      'Optionen für bestimmte Apps.';

  @override
  String get cfgMsgConfigPermissionsDescription =>
      'Berechtigungen, die für Quellen und Skripte erlaubt sind.';

  @override
  String get cfgMsgConfigReposConfDescription =>
      'Die App-Quellen, von denen UpgradeAll herunterlädt.';

  @override
  String get cfgMsgConfigReposConfAdvancedAttributesNote =>
      'Diese Quelle verwendet zusätzliche Einstellungen, die nur als Text bearbeitet werden können.';

  @override
  String get cfgMsgConfigReposConfBooleanDescription =>
      'Eine Ja/Nein-Einstellung.';

  @override
  String get cfgMsgConfigSetsDescription => 'Benannte Gruppen verfolgter Apps.';

  @override
  String get cfgMsgConfigWorldDescription =>
      'Die Apps, die UpgradeAll aktuell hält.';

  @override
  String get cfgMsgConfigWorldSetsDescription => 'Gruppen verfolgter Apps.';

  @override
  String get cfgMsgConfigAdvanced => 'Diese Datei wurde von Hand angepasst.';

  @override
  String get cfgMsgConfigAdvancedMember =>
      'Eine Datei in diesem Ordner wurde von Hand angepasst.';

  @override
  String get cfgMsgConfigAlwaysAdvancedHook =>
      'Skripte werden immer als Text bearbeitet.';

  @override
  String get cfgMsgConfigAlwaysAdvancedPatch =>
      'Patches werden immer als Text bearbeitet.';

  @override
  String get cfgMsgConfigConflict =>
      'Diese Datei wurde an einem anderen Ort geändert. Laden Sie sie neu, bevor Sie speichern.';

  @override
  String get cfgMsgConfigFeatureUnknown => 'Diese Option wird nicht erkannt.';

  @override
  String get cfgMsgConfigFeatureUserprivForced =>
      'Ausführen von Builds mit eingeschränkten Berechtigungen ist immer aktiviert.';

  @override
  String get cfgMsgConfigFeaturesUserprivLocked =>
      'Ausführen von Builds mit eingeschränkten Berechtigungen ist immer aktiviert.';

  @override
  String get cfgMsgConfigFormatVerificationFailed =>
      'Die Datei konnte nicht sicher aufgeräumt werden, daher wurde sie nicht verändert.';

  @override
  String get cfgMsgConfigInvalid => 'Diese Einstellung ist ungültig.';

  @override
  String get cfgMsgConfigInvalidMakeopts =>
      'Geben Sie eine Anzahl paralleler Jobs ein, zum Beispiel 4.';

  @override
  String get cfgMsgConfigInvalidParams => 'Die Anfrage war ungültig.';

  @override
  String get cfgMsgConfigInvalidPath => 'Dieser Dateipfad ist ungültig.';

  @override
  String get cfgMsgConfigInvalidValueType =>
      'Dieser Wert hat den falschen Typ.';

  @override
  String get cfgMsgConfigIoError =>
      'Die Datei konnte nicht gelesen oder geschrieben werden.';

  @override
  String get cfgMsgConfigLuaDisabled => 'Skripteinstellungen sind deaktiviert.';

  @override
  String get cfgMsgConfigMakeoptsNoTruncate =>
      'Ein Wert über dem maximalen Schieberegler wird so belassen, wie er ist.';

  @override
  String get cfgMsgConfigMissingPackageEnv =>
      'Eine von einer App verwendete Einstellungsdatei fehlt.';

  @override
  String get cfgMsgConfigPackageEnvUnreadable =>
      'Eine von einer App verwendete Einstellungsdatei konnte nicht gelesen werden.';

  @override
  String get cfgMsgConfigParseError =>
      'Die Datei enthält Text, der nicht verstanden werden konnte.';

  @override
  String get cfgMsgConfigReadonlyFile =>
      'Diese Datei kann nicht geändert werden.';

  @override
  String get cfgMsgConfigReadonlyVariable =>
      'Diese Einstellung kann nicht geändert werden.';

  @override
  String get cfgMsgConfigSymlinkRejected =>
      'Links zu anderen Dateien sind hier nicht erlaubt.';

  @override
  String get cfgMsgConfigSyntaxError =>
      'In dieser Datei befindet sich ein Schreibfehler.';

  @override
  String get cfgMsgConfigTextStateInvalid =>
      'Diese Liste enthält etwas, das nicht gelesen werden konnte.';

  @override
  String get cfgMsgConfigUnexpectedAssignment =>
      'Hier befindet sich eine unerwartete Einstellung.';

  @override
  String get cfgMsgConfigUnexpectedExpression =>
      'Hier befindet sich unerwarteter Inhalt.';

  @override
  String get cfgMsgConfigUnexpectedFileKind =>
      'Diese Datei ist nicht vom erwarteten Typ.';

  @override
  String get cfgMsgConfigUnexpectedSemicolon =>
      'Hier ist ein unerwartetes Semikolon.';

  @override
  String get cfgMsgConfigUnexpectedStatement =>
      'Hier ist eine unerwartete Anweisung.';

  @override
  String get cfgMsgConfigUnexpectedTarget =>
      'Dieses Element verweist auf etwas Unerwartetes.';

  @override
  String get cfgMsgConfigUnknownReposConfAttribute =>
      'Diese Quell-Einstellung wird nicht erkannt.';

  @override
  String get cfgMsgConfigUnknownVariable =>
      'Diese Einstellung wird nicht erkannt.';

  @override
  String get cfgMsgConfigUnsupportedPath =>
      'Diese Datei wird nicht unterstützt.';

  @override
  String get diagPermissionNetwork =>
      'Diese App benötigt Internetzugang, um nach Updates zu suchen. Erlaube den Netzwerkzugang für ihre Quelle.';

  @override
  String get diagPermissionGeneric =>
      'Diese App benötigt eine Berechtigung, die noch nicht gewährt wurde.';

  @override
  String get diagSourceNotFound =>
      'Die Update-Quelle konnte diese App nicht finden.';

  @override
  String get diagSourceHttpError =>
      'Die Update-Quelle konnte nicht erreicht werden oder gab einen Fehler zurück.';

  @override
  String get diagGeneric =>
      'UpgradeAll hat ein Problem beim Prüfen dieser App festgestellt.';

  @override
  String get channelStable => 'Stabil';

  @override
  String get channelBeta => 'Beta';

  @override
  String get channelPrerelease => 'Vorschau';

  @override
  String get severityCritical => 'Kritisch';

  @override
  String get severityHigh => 'Hoch';

  @override
  String get severityMedium => 'Mittel';

  @override
  String get severityLow => 'Niedrig';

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
  String get autogenTitle => 'Apps automatisch hinzufügen';

  @override
  String get autogenPreviewInstalled => 'Apps auf diesem Gerät finden';

  @override
  String get autogenRefreshFdroid => 'F-Droid-Katalog aktualisieren';

  @override
  String get autogenPreviewFdroid => 'Mit F-Droid abgleichen';

  @override
  String get autogenBridgeUnavailable =>
      'Das automatische Hinzufügen von Apps ist auf dieser Verbindung nicht verfügbar.';

  @override
  String get autogenWorking => 'Wird ausgeführt…';

  @override
  String autogenFdroidStatus(String source, int apps, int releases) {
    return 'F-Droid App-Liste ($source): $apps Apps, $releases Versionen';
  }

  @override
  String autogenCacheKey(String key) {
    return 'Gespeicherter Katalog: $key';
  }

  @override
  String autogenScanStats(int seen, int returned, int system, int self) {
    return 'Geprüft $seen Apps, behalten $returned, übersprungen $system System-Apps und UpgradeAll selbst ($self)';
  }

  @override
  String get autogenCandidates => 'Kann hinzugefügt werden';

  @override
  String get autogenSkipped => 'Übersprungen';

  @override
  String get autogenDiagnostics => 'Probleme';

  @override
  String get autogenGithubSection => 'Aus einem GitHub-Repository generieren';

  @override
  String get autogenGithubOwner => 'GitHub-Besitzer';

  @override
  String get autogenGithubRepo => 'GitHub-Repository';

  @override
  String get autogenAndroidPackage => 'Android-Paketname';

  @override
  String get autogenDisplayName => 'Anzeigename (optional)';

  @override
  String get autogenPreviewGithub => 'GitHub-App ansehen';

  @override
  String get autogenGithubIncomplete =>
      'Füllen Sie den Besitzer, das Repository und den Android-Paketnamen aus.';

  @override
  String get autogenFailed => 'Apps konnten nicht hinzugefügt werden.';

  @override
  String get autogenConfirmTitle => 'Diese Apps hinzufügen?';

  @override
  String autogenTargetRepo(String repo) {
    return 'Gespeichert unter: $repo';
  }

  @override
  String get apply => 'Hinzufügen';

  @override
  String get setupInstalledTitle => 'Installierte Apps einrichten';

  @override
  String setupPreviewUnavailable(String error) {
    return 'Konnte die Liste der installierten Apps nicht laden: $error';
  }

  @override
  String setupApplyFailed(String error) {
    return 'Konnte Ihre Auswahl nicht speichern: $error';
  }

  @override
  String get setupInstalledFallback => 'Auf diesem Gerät installiert';

  @override
  String get setupTrackSelected => 'Ausgewählte Apps verfolgen';

  @override
  String get setupApplying => 'Speichern…';

  @override
  String get migrationTitle => 'Von älterer Version importieren';

  @override
  String get migrationFailed => 'Import aus der alten Version fehlgeschlagen';

  @override
  String get migrationPreparing => 'Vorbereitung der alten App-Datenbank';

  @override
  String get migrationNoDatabase => 'Keine Daten der alten Version gefunden';

  @override
  String get migrationAlreadyDone =>
      'Die alte Version wurde bereits importiert';

  @override
  String migrationImported(int count) {
    return 'Altmigration importiert $count Datensätze';
  }

  @override
  String migrationTrackedAfter(int count) {
    return '$count verfolgte Apps nach dem Import';
  }

  @override
  String migrationMissingDefinition(String id) {
    return 'Keine App-Informationen gefunden für $id';
  }

  @override
  String get migrationStart => 'Import starten';

  @override
  String get migrationRunning => 'Importiere…';

  @override
  String get migrationBridgeUnavailable =>
      'Import aus der alten Version ist auf dieser Verbindung nicht verfügbar.';

  @override
  String get migrationReady =>
      'Übertragen Sie die Apps, die Sie in UpgradeAll 0.x verfolgt haben.';

  @override
  String get migrationReports => 'Importergebnisse';

  @override
  String migrationReportImported(String message, int count) {
    return '$message • importiert $count';
  }

  @override
  String migrationWarning(String message) {
    return 'Hinweis: $message';
  }

  @override
  String get taskInstallAndroidOnly =>
      'Die Installation ist nur in der Android-App verfügbar.';

  @override
  String get taskInstalling => 'Installiere…';

  @override
  String get taskChooseSaveLocation => 'Wähle aus, wo gespeichert werden soll…';

  @override
  String get taskOpening => 'Öffne…';

  @override
  String get taskMoreInstallOptions => 'Weitere Installationsoptionen';

  @override
  String get taskSaveTo => 'Speichern in…';

  @override
  String get taskOpenWith => 'Mit einer anderen App öffnen';

  @override
  String get taskWorking => 'Wird ausgeführt…';

  @override
  String get taskInstall => 'Installieren';

  @override
  String get taskSaved => 'Am gewählten Speicherort gespeichert.';

  @override
  String get taskModuleInstalled =>
      'Modul installiert. Starten Sie Ihr Gerät neu, um es zu aktivieren.';

  @override
  String get taskInstalled => 'Erfolgreich installiert.';

  @override
  String get taskOpened => 'Mit einer anderen App geöffnet.';

  @override
  String get taskSaveCancelled => 'Speichern abgebrochen.';

  @override
  String get taskInstallCancelled => 'Installation abgebrochen.';

  @override
  String get taskSaveFailed => 'Speichern fehlgeschlagen';

  @override
  String get taskOpenFailed => 'Öffnen fehlgeschlagen';

  @override
  String get taskInstallFailed => 'Installation fehlgeschlagen';

  @override
  String taskFailureDetail(String prefix, String detail) {
    return '$prefix: $detail';
  }

  @override
  String get show => 'Zeige';

  @override
  String get hide => 'Verbergen';

  @override
  String get serverUnreachable =>
      'Server kann nicht erreicht werden. Überprüfen Sie die Verbindung und versuchen Sie es erneut.';

  @override
  String get errorDetailHidden => 'Bitte versuchen Sie es erneut.';

  @override
  String get autogenSkipDuplicate =>
      'Diese App wurde mehr als einmal aufgeführt.';

  @override
  String get discoverInvalidReason =>
      'Die Informationen dieser App konnten nicht gelesen werden.';

  @override
  String get setupCapCheckUpdates => 'Auf Updates prüfen';

  @override
  String get setupCapDownload => 'Herunterladen';

  @override
  String get setupCapDownloadFree => 'Kostenlose Apps herunterladen';

  @override
  String get setupCapDownloadPaid => 'Kostenpflichtige Apps herunterladen';

  @override
  String get setupCapVersionHistory => 'Frühere Versionen ansehen';

  @override
  String get setupCapHigherRateLimit => 'Weniger Anforderungslimits';

  @override
  String get setupCapPrivateProjects => 'Auf private Projekte zugreifen';

  @override
  String get setupCapInstalledVersion => 'Installierte Version lesen';

  @override
  String get setupCapInstallModule => 'Module installieren';

  @override
  String get setupModeAnonymous => 'Ohne Anmeldung';

  @override
  String get setupModeAccount => 'Mit einem Konto angemeldet';

  @override
  String get setupModeToken => 'Zugriffsschlüssel';

  @override
  String get setupModeCookie => 'Anmeldung im Browser';

  @override
  String get setupModeWebLogin => 'Anmeldung im Web';

  @override
  String get setupModeDispenser => 'Gemeinsamer Anmeldedienst';

  @override
  String get setupModeRoot => 'Verwendet Root-Zugriff';

  @override
  String get setupModeFallback => 'Backup-Anmeldung';

  @override
  String get setupPrefDispenserUrl => 'Adresse des gemeinsamen Anmeldedienstes';

  @override
  String get autogenSourceCache => 'gespeicherte Kopie';

  @override
  String get autogenSourceRefreshed => 'gerade aktualisiert';

  @override
  String get autogenSourceStale => 'ältere gespeicherte Kopie';

  @override
  String get diagNotCheckedYet => 'Noch nicht geprüft';

  @override
  String get summaryNoTrackedApps => 'Noch keine Apps verfolgt';

  @override
  String get diagnosticDetails => 'Details';

  @override
  String get diagnosticCopyDetails => 'Details kopieren';

  @override
  String get backupTitle => 'Sichern & Wiederherstellen';

  @override
  String get backupEntryBody =>
      'Speichern Sie Ihre Einstellungen und verfolgten Apps in einer Datei oder auf einem WebDAV-Server, oder stellen Sie sie wieder her';

  @override
  String get permissionsTitle => 'Berechtigungen';

  @override
  String permissionsSummaryPending(int count) {
    return '$count wartet auf Ihre Genehmigung';
  }

  @override
  String permissionsSummaryAllGranted(int count) {
    return 'Alle $count erlaubt';
  }

  @override
  String get permissionsSummaryNone => 'Es muss nichts genehmigt werden';

  @override
  String get permissionsIntro =>
      'Quellen und App-Skripte fragen, bevor sie das Netzwerk nutzen oder ausgeführt werden. Erlauben Sie nur, was Sie vertrauen.';

  @override
  String get permissionsScriptsSection => 'App-Skripte';

  @override
  String get permissionsSourcesSection => 'Quellen';

  @override
  String get permissionAllowNetworkBody =>
      'Ermöglicht den Update-Skripten innerhalb von Apps, auf das Internet zuzugreifen. Ohne dies können diese Apps nicht nach neuen Versionen suchen.';

  @override
  String permissionConnectHost(String host) {
    return 'Verbinden mit $host';
  }

  @override
  String permissionUseSource(String name) {
    return 'Quelle $name verwenden';
  }

  @override
  String permissionInstallPackage(String package) {
    return 'Installieren $package';
  }

  @override
  String get permissionHookPostsync =>
      'Skripte nach der Synchronisierung ausführen';

  @override
  String get permissionHookRepoPostsync =>
      'Repository-Skripte nach der Synchronisierung ausführen';

  @override
  String permissionBridge(String name) {
    return 'Verbindung $name verwenden';
  }

  @override
  String get permissionGrantAction => 'Zulassen';

  @override
  String get permissionsEmpty => 'Es wurden keine Berechtigungen angefordert.';

  @override
  String devicesCount(int count) {
    return '$count Geräte';
  }

  @override
  String get settingsBackgroundNotifications =>
      'Hintergrund & Benachrichtigungen';

  @override
  String get settingsInstallation => 'Installation';

  @override
  String backgroundSummaryEvery(String state, int hours) {
    return '$state · jede $hours h';
  }

  @override
  String get backgroundSummaryOn => 'Ein';

  @override
  String get backgroundSummaryOff => 'Aus';

  @override
  String get backgroundSummaryAndroidOnly => 'Verfügbar auf Android';

  @override
  String get installerSystemName => 'Systeminstallateur';

  @override
  String get installerShizukuName => 'Shizuku';

  @override
  String get installerRootName => 'Root';

  @override
  String get permissionBannerGranted => 'Internetzugang erlaubt';

  @override
  String get permissionBannerManage => 'Tippen, um Berechtigungen zu verwalten';

  @override
  String get errorGeneric =>
      'Etwas ist schief gelaufen. Bitte versuchen Sie es erneut.';

  @override
  String errorRepositoryNotSynced(String repo) {
    return 'Das Repository $repo wurde noch nicht synchronisiert. Synchronisieren Sie es über Apps entdecken und versuchen Sie es dann erneut.';
  }

  @override
  String get errorRepositoryNotSyncedUnknown =>
      'Ein Repository wurde noch nicht synchronisiert. Synchronisieren Sie es über Apps entdecken und versuchen Sie es erneut.';

  @override
  String get errorRepoSyncGitUnavailable =>
      'Das Repository konnte nicht heruntergeladen werden, da Git auf diesem Gerät nicht verfügbar ist.';

  @override
  String get errorNetworkFailed =>
      'Das Netzwerk konnte nicht erreicht werden. Überprüfen Sie die Verbindung und versuchen Sie es erneut.';

  @override
  String get errorGithubRateLimited =>
      'GitHub-API-Ratenlimit erreicht. Fügen Sie ein GitHub-Token in Quellen hinzu oder versuchen Sie es später erneut.';

  @override
  String get errorSourceAuthRequired =>
      'Die Aktualisierungsquelle erfordert eine Authentifizierung. Überprüfen Sie ihr Konto oder Token in Quellen.';

  @override
  String get errorInvalidProxy =>
      'Die konfigurierte HTTP-Proxy-URL ist ungültig. Überprüfen Sie Ihre Proxy-Einstellungen.';

  @override
  String get errorTlsFailed =>
      'Sichere Verbindung (TLS/Zertifikat) fehlgeschlagen. Überprüfen Sie Ihr Netzwerk, Ihre Systemuhr oder TLS-Einstellungen.';

  @override
  String discoverSyncFailedBanner(String alias, String error) {
    return 'Konnte nicht synchronisieren $alias. $error';
  }

  @override
  String get discoverSyncFailedUnknown =>
      'Die Synchronisation wurde nicht abgeschlossen, daher wurden keine Apps heruntergeladen. Versuchen Sie es erneut.';

  @override
  String get autogenApply => 'Alle aufgeführten Apps hinzufügen';

  @override
  String autogenApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Apps hinzugefügt',
      one: '1 App hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String get autogenPackagesToWrite => 'Hinzuzufügende Apps:';

  @override
  String get autogenApplyAction => 'Hinzufügen';

  @override
  String autogenSkipCovered(String repo) {
    return 'Bereits bereitgestellt von $repo. Sie können dieser App stattdessen folgen.';
  }

  @override
  String get autogenSkipCoveredUnknown =>
      'Bereits von einer anderen Quelle bereitgestellt. Sie können diese App stattdessen verfolgen.';

  @override
  String get autogenSkipOther => 'Übersprungen';

  @override
  String get autogenOpenExisting => 'Öffnen';

  @override
  String get autogenTrackFailed =>
      'Konnte diese App nicht verfolgen. Versuchen Sie es erneut.';

  @override
  String get fdroidRefreshNeedsPermission =>
      'Das Aktualisieren des F-Droid-Katalogs erfordert die Berechtigung, F-Droid zu verwenden und eine Verbindung zu f-droid.org herzustellen.';

  @override
  String get autogenCandidatesTitle => 'Apps, die Sie hinzufügen können';

  @override
  String get webSignInTitle => 'Melden Sie sich bei UpgradeAll an';

  @override
  String get webSignInBody =>
      'Geben Sie den auf diesem Server festgelegten Zugangstoken ein.';

  @override
  String get webSignInTokenLabel => 'Zugangstoken';

  @override
  String get webSignInTokenHint => 'Fügen Sie Ihren Server-Token ein';

  @override
  String get webSignInTokenRequired =>
      'Bitte geben Sie den Server-Zugangstoken ein.';

  @override
  String get webSignInAction => 'Anmelden';

  @override
  String get webSignOutAction => 'Abmelden';

  @override
  String get statusUnknown => 'Unbekannt';

  @override
  String get statusUnknownLine => 'Installierte Version unbekannt';

  @override
  String unknownStatusWithLatestLine(String latest) {
    return 'Neueste $latest · installierte Version unbekannt';
  }

  @override
  String get sectionStatusUnknown => 'Status unbekannt';

  @override
  String statusUnknownSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pakete haben unbekannten Status',
      one: '1 Paket hat unbekannten Status',
    );
    return '$_temp0';
  }

  @override
  String get webStaleDataTitle => 'Gespeicherte Daten werden angezeigt';

  @override
  String webStaleDataBody(String error) {
    return 'Konnte nicht vom Server aktualisieren. Tippen Sie, um es erneut zu versuchen. $error';
  }

  @override
  String get webRetryAction => 'Wiederholen';

  @override
  String get webSignInUnauthorized =>
      'Dieser Token wurde nicht akzeptiert. Überprüfen Sie den auf dem Server festgelegten Zugangstoken.';

  @override
  String get webSignInForbidden =>
      'Dieser Server erlaubt keine Verbindungen von Ihrer Netzwerkadresse.';

  @override
  String get backupConfirmTitle => 'Backup wiederherstellen?';

  @override
  String backupConfirmBody(String source, int count, String created) {
    return '$source enthält $count Dateien$created.\n\nBeim Wiederherstellen werden die entsprechenden Einstellungsdateien auf diesem Gerät überschrieben. Dateien, die nicht in der Sicherung enthalten sind, bleiben erhalten.';
  }

  @override
  String backupConfirmCreated(String date) {
    return ' (erstellt $date)';
  }

  @override
  String backupConfirmLocalRecipes(int count) {
    return 'Lokale oder generierte Paketdateien: $count';
  }

  @override
  String get backupConfirmScriptsWarning =>
      'Warnung: Dieses Backup enthält Skripte, die innerhalb von UpgradeAll ausgeführt werden können:';

  @override
  String backupConfirmPermissions(int count) {
    return 'Berechtigungserteilungen in diesem Backup ($count):';
  }

  @override
  String get backupConfirmRestorePermissions =>
      'Auch diese Berechtigungserteilungen wiederherstellen';

  @override
  String get backupCancel => 'Abbrechen';

  @override
  String get backupRestoreAction => 'Wiederherstellen';

  @override
  String get backupSourceDefault => 'Das Backup';

  @override
  String backupWarningsTitle(int count) {
    return 'Hinweise ($count):';
  }

  @override
  String backupRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien',
      one: '1 Datei',
    );
    return 'Wiederhergestellt $_temp0.';
  }

  @override
  String backupRestoredSkipped(int count, String skipped) {
    return 'Wiederhergestellt $count Dateien. Übersprungen: $skipped.';
  }

  @override
  String backupSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien',
      one: '1 Datei',
    );
    return 'Backup gespeichert ($_temp0).';
  }

  @override
  String backupTooLarge(int limit) {
    return 'Das Backup ist zu groß, um gespeichert oder wiederhergestellt zu werden (Limit $limit MB).';
  }

  @override
  String get backupPermissionsNotRestored =>
      'Berechtigungserteilungen wurden nicht wiederhergestellt. Ihre aktuellen Berechtigungen auf diesem Gerät wurden beibehalten.';

  @override
  String get backupFilePermissions => 'Berechtigungserteilungen';

  @override
  String get backupFileSources => 'Quell-Einstellungen der App';

  @override
  String get backupFileTrackedApps => 'Verfolgte Apps';

  @override
  String backupWarningItem(String file, String message) {
    return '$file: $message';
  }

  @override
  String get backupKeptCredentials =>
      'Die auf diesem Gerät bereits gespeicherten Anmeldeinformationen wurden beibehalten.';

  @override
  String get backupRemovedCredentials =>
      'Anmeldeinformationen wurden entfernt, da Backups keine Geheimnisse enthalten. Möglicherweise müssen Sie sie nach der Wiederherstellung erneut eingeben.';

  @override
  String get backupPossibleSecret =>
      'Diese Datei kann ein geheimes Zugriffstoken enthalten. Bewahren Sie das Backup privat auf und verschieben Sie das Token in einen sicheren Speicher.';

  @override
  String get backupPortableSources =>
      'Den gespeicherten Speicherort einer App-Quelle angepasst, sodass dieses Backup auf einem anderen Gerät verwendet werden kann.';

  @override
  String get backupSkippedLink =>
      'Dieser Link zu einer anderen Datei oder einem anderen Ordner wurde nicht gesichert.';

  @override
  String get backupSkippedBinary =>
      'Diese Datei wurde nicht gesichert, weil sie keine Textdatei ist.';

  @override
  String get backupWarningUnknown =>
      'Es gab ein Problem mit einem Teil dieses Backups. Überprüfen Sie Ihre Backup- und Wiederherstellungseinstellungen.';

  @override
  String get backupUnknownDate => 'unbekanntes Datum';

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
      'Unbestätigte Installation bestätigen';

  @override
  String get taskInstallUnverifiedBody =>
      'Diese APK hat keine veröffentlichte Prüfsumme und wurde nicht als über HTTPS heruntergeladen verifiziert. Fahren Sie nur fort, wenn Sie der Quelle vertrauen.';

  @override
  String get taskInstallUnverifiedConfirm => 'Trotzdem installieren';

  @override
  String get taskInstallErrorUnverifiedConfirmationRequired =>
      'Eine Bestätigung ist erforderlich, da diese APK keine Prüfsumme hat und nicht über HTTPS verifiziert wurde.';

  @override
  String get taskInstallErrorPlanMissing =>
      'Dieser Download kann nicht direkt installiert werden. Verwenden Sie „Mit einer anderen App öffnen“ oder „Speichern unter…“.';

  @override
  String get taskInstallErrorSha256Mismatch =>
      'Die heruntergeladene Datei konnte nicht verifiziert werden. Bitte laden Sie sie erneut herunter.';

  @override
  String get taskInstallErrorArtifactMissing =>
      'Die heruntergeladene Datei ist nicht mehr verfügbar. Bitte laden Sie sie erneut herunter.';

  @override
  String get taskInstallErrorArtifactChanged =>
      'Die heruntergeladene Datei hat sich nach dem Herunterladen geändert. Bitte laden Sie sie erneut herunter.';

  @override
  String get taskInstallErrorTaskNotReady =>
      'Dieser Download wartet nicht mehr auf die Installation.';

  @override
  String get taskInstallErrorPermissionRequired =>
      'Erlauben Sie UpgradeAll, unbekannte Apps in den Systemeinstellungen zu installieren, und versuchen Sie es erneut.';

  @override
  String get taskInstallErrorPackageMismatch =>
      'Dieses APK stimmt nicht mit dem Paketnamen der verfolgten App überein und wurde blockiert.';

  @override
  String get taskInstallErrorInvalidArtifact =>
      'Die heruntergeladene Datei ist kein gültiges APK-Paket.';

  @override
  String get taskInstallErrorNoHandler =>
      'Keine App auf diesem Gerät kann diese Datei öffnen.';

  @override
  String get taskInstallErrorRootUnavailable =>
      'Root-Zugriff ist nicht verfügbar. Wählen Sie einen anderen Installer in den Einstellungen.';

  @override
  String get taskInstallErrorShizukuUnavailable =>
      'Shizuku ist nicht verfügbar oder nicht autorisiert. Öffnen Sie Shizuku oder wählen Sie einen anderen Installer in den Einstellungen.';

  @override
  String get taskOpenWithoutPlanTitle => 'Mit einer anderen App öffnen?';

  @override
  String get taskOpenWithoutPlanBody =>
      'UpgradeAll kann diese Datei nicht direkt installieren. Sie können versuchen, sie mit einer anderen App zu öffnen. Fahren Sie nur fort, wenn Sie der Quelle vertrauen.';

  @override
  String get taskOpenWithoutPlanConfirm => 'Mit einer anderen App öffnen';

  @override
  String get taskOpenCancelled => 'Öffnen abgebrochen.';

  @override
  String get taskInstallPermissionTitle =>
      'Erlauben Sie UpgradeAll, Apps zu installieren';

  @override
  String get taskInstallPermissionBody =>
      'Android benötigt Ihre Erlaubnis, bevor UpgradeAll Apps installieren kann. Öffnen Sie die Einstellungen und aktivieren Sie \"Von dieser Quelle zulassen\". Wenn Sie zurückkommen, wird die Installation fortgesetzt.';

  @override
  String get taskInstallOpenPermissionSettings => 'Einstellungen öffnen';

  @override
  String get taskInstallPermissionStillDenied =>
      'UpgradeAll darf noch keine Apps installieren. Sie können die Einstellungen erneut öffnen oder die Datei speichern.';

  @override
  String get taskInstallPermissionSettingsFailed =>
      'Android-Einstellungen konnten nicht geöffnet werden. Erlauben Sie UpgradeAll, unbekannte Apps in den Systemeinstellungen zu installieren, und versuchen Sie es erneut.';

  @override
  String get setupReviewPermissions => 'Berechtigungen überprüfen';

  @override
  String get downloadAction => 'Herunterladen';

  @override
  String updateCheckReadyToDownload(String version) {
    return 'Neueste Version $version ist bereit zum Herunterladen';
  }

  @override
  String get updateCheckDownloadReady =>
      'Ein Update ist zum Herunterladen bereit';

  @override
  String get updateCheckUpToDate => 'Bereits auf dem neuesten Stand';

  @override
  String get updateCheckNoCandidates =>
      'Keine herunterladbare Version gefunden';

  @override
  String permissionsRequiredCount(int count) {
    return '$count benötigte Berechtigungen';
  }

  @override
  String get submittedTask => 'Zu Ihren Aufgaben hinzugefügt.';

  @override
  String get permissionsGranted => 'Berechtigungen erlaubt';

  @override
  String updateChecksFailed(int failed, int total, String detail) {
    return 'Konnte nicht überprüft werden $failed von $total Apps. $detail';
  }

  @override
  String get installAvailability => 'Andere Möglichkeiten zur Installation';

  @override
  String get httpTimeoutTitle => 'Anforderungszeitüberschreitung';

  @override
  String get httpTimeoutBody =>
      'Wie lange auf eine Antwort einer Quelle gewartet werden soll. Versuchen Sie 60 Sekunden bei einer langsamen Verbindung.';

  @override
  String get httpTimeoutUnit => 's';

  @override
  String get httpTimeoutInvalid => 'Mindestens 1';

  @override
  String httpTimeoutSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get sourcesAccess => 'Berechtigungen & Geräte';

  @override
  String get webdavSaveFailed =>
      'Konnte die WebDAV-Einstellungen nicht speichern.';

  @override
  String get webSignInUnreachable =>
      'Konnte den Server nicht erreichen. Überprüfen Sie, ob er läuft, und versuchen Sie es erneut.';

  @override
  String get autogenPasteUrlBody =>
      'Füllen Sie das Formular mit einem GitHub- oder GitLab-Link aus';

  @override
  String get addPackageUnknownBody =>
      'Überprüfen Sie den Link oder fügen Sie die App unten auf eine andere Weise hinzu.';

  @override
  String get settingsNetworkTls => 'Server, Netzwerk & TLS';

  @override
  String get settingsNetworkTlsBody =>
      'Reihenfolge des Zertifikatvertrauens, benutzerdefinierte CA-Zertifikate und lokaler RPC-Server';

  @override
  String get networkTlsTitle => 'Server, Netzwerk & TLS';

  @override
  String get tlsSectionTitle => 'TLS & Zertifikate';

  @override
  String get tlsPriorityTitle => 'Reihenfolge des Zertifikatvertrauens';

  @override
  String get tlsPriorityBody =>
      'Wählen Sie, ob Sie den Zertifikaten des Betriebssystems (einschließlich privater CAs) oder zuerst integrierten Root-Zertifikaten vertrauen möchten.';

  @override
  String get tlsPrioritySystem => 'System zuerst';

  @override
  String get tlsPriorityBuiltin => 'Integriert zuerst';

  @override
  String get tlsExtraCaTitle => 'Benutzerdefinierte CA-Zertifikate';

  @override
  String get tlsExtraCaBody =>
      'Fügen Sie PEM- oder DER-Zertifikatdateipfade hinzu, die für HTTPS-Anfragen vertraut werden.';

  @override
  String get tlsExtraCaEmpty =>
      'Keine benutzerdefinierten CA-Zertifikate konfiguriert.';

  @override
  String get tlsExtraCaAdd => 'Zertifikatspfad hinzufügen';

  @override
  String get tlsExtraCaAddTitle =>
      'Benutzerdefiniertes CA-Zertifikat hinzufügen';

  @override
  String get tlsExtraCaPathLabel => 'Zertifikatdateipfad';

  @override
  String get tlsExtraCaPathHint => 'z.B. /etc/ssl/certs/meine-ca.pem';

  @override
  String get tlsExtraCaPathInvalid =>
      'Geben Sie einen gültigen Zertifikatdateipfad ein.';

  @override
  String get tlsSaveAction => 'TLS-Einstellungen speichern';

  @override
  String get tlsSaved => 'TLS-Einstellungen gespeichert.';

  @override
  String get serverSectionTitle => 'Lokaler RPC-Server';

  @override
  String get serverUnavailableNote =>
      'Die Steuerung des lokalen RPC-Servers ist nur verfügbar, wenn gegen eine lokale Getter-Instanz ausgeführt wird.';

  @override
  String serverStatusRunning(String address) {
    return 'Läuft auf $address';
  }

  @override
  String get serverStatusStopped => 'Gestoppt';

  @override
  String get serverStartAction => 'Start';

  @override
  String get serverStopAction => 'Stopp';

  @override
  String get serverExposeTitle => 'Im lokalen Netzwerk freigeben';

  @override
  String get serverExposeBody =>
      'Auf allen Netzwerkschnittstellen (0.0.0.0) lauschen, nicht nur auf localhost.';

  @override
  String get serverAdvancedToggle => 'Erweiterte Adresse & Token';

  @override
  String get serverBindLabel => 'Bind-Adresse (optional)';

  @override
  String get serverBindHint => '127.0.0.1:7420 oder 0.0.0.0:7420';

  @override
  String get serverBindInvalid =>
      'Geben Sie eine gültige Host:Port-Adresse ein (zum Beispiel 127.0.0.1:7420 oder [::1]:7420).';

  @override
  String get serverTokenLabel => 'Geteiltes Auth-Token (optional)';

  @override
  String get serverTokenHint =>
      'Leer lassen, um das aktuelle Token zu behalten';

  @override
  String get serverTokenConfigured =>
      'Ein geteiltes Auth-Token ist konfiguriert.';

  @override
  String get serverTokenClear => 'Token löschen';

  @override
  String get serverAllowlistTitle => 'Nach IP-Whitelist einschränken';

  @override
  String get serverAllowlistBody =>
      'RPC-Verbindungen nur von aufgelisteten IP-Adressen oder CIDR-Bereichen akzeptieren.';

  @override
  String get serverAllowlistEmpty =>
      'Es wurden noch keine erlaubten IPs hinzugefügt.';

  @override
  String get serverAllowlistAdd => 'IP oder Subnetz hinzufügen';

  @override
  String get serverAllowlistAddTitle => 'Erlaubte IP oder CIDR hinzufügen';

  @override
  String get serverAllowlistInputLabel => 'IP-Adresse oder CIDR';

  @override
  String get serverAllowlistInputHint => '192.168.1.0/24 oder 10.0.0.5';

  @override
  String get serverAllowlistInvalid =>
      'Geben Sie eine gültige IPv4-/IPv6-Adresse oder einen CIDR-Bereich ein.';

  @override
  String get serverSaveAction => 'Servereinstellungen speichern';

  @override
  String get serverSaved => 'Servereinstellungen gespeichert.';

  @override
  String get serverSavedRestartNote =>
      'Servereinstellungen gespeichert. Starten Sie den Server neu, um die Änderungen anzuwenden.';

  @override
  String get backupConfirmPreferences =>
      'Enthält App-Einstellungen (Thema, Sprache, Zeitüberschreitung). Passwörter und Tokens werden niemals einbezogen.';

  @override
  String get backupReplaceModeTitle => 'Bestehende Konfiguration ersetzen';

  @override
  String get backupReplaceModeBody =>
      'Entfernt lokale Konfigurationsdateien, die nicht in diesem Backup enthalten sind. Deaktivieren Sie dies, um sicher zu mergen.';

  @override
  String get backupReplaceConfirmTitle => 'Bestehende Konfiguration ersetzen?';

  @override
  String get backupReplaceConfirmBody =>
      'Dies wird lokale Konfigurationsdateien löschen, die im Backup nicht vorhanden sind. Passwörter und Tokens sind nicht betroffen. Fortfahren?';

  @override
  String get backupReplaceConfirmAction => 'Ersetzen und wiederherstellen';

  @override
  String backupRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Entfernt $count zusätzliche Dateien.',
      one: '1 zusätzliche Datei entfernt.',
    );
    return '$_temp0';
  }

  @override
  String get backupPreferencesRestored =>
      'App-Einstellungen wiederhergestellt.';

  @override
  String get webdavDesktopPasswordNote =>
      'Auf dem Desktop wird das WebDAV-Passwort für diese Sitzung im Speicher behalten und niemals in Backups einbezogen.';

  @override
  String get backupConfirmOtherPermission => 'Andere Berechtigung';

  @override
  String get readyToInstall => 'Bereit zur Installation';

  @override
  String get abiMismatchTitle => 'Falsche Paketarchitektur';

  @override
  String abiMismatchAndroid(String abi, String abis) {
    return 'Dieses UpgradeAll-Paket enthält die Getter-Bibliothek für die Architektur dieses Geräts nicht. Gerätearchitektur: $abi (unterstützt: $abis). Laden Sie die UpgradeAll-APK für ${abi}herunter, oder die universelle APK.';
  }

  @override
  String abiMismatchLinux(String arch) {
    return 'Dieses UpgradeAll-Paket entspricht nicht der Architektur dieses Geräts, daher kann Getter nicht gestartet werden. Gerätearchitektur: $arch. Laden Sie die UpgradeAll-$arch.AppImage herunter.';
  }

  @override
  String get discoverAppsAction => 'Apps entdecken';

  @override
  String get sourcesManagementTooltip => 'Quellen verwalten';

  @override
  String get libraryLastCheckedJustNow => 'Zuletzt geprüft: gerade eben';

  @override
  String libraryLastCheckedMinutes(int minutes) {
    return 'Zuletzt geprüft: vor $minutes Min.';
  }

  @override
  String libraryLastCheckedHours(int hours) {
    return 'Zuletzt geprüft: vor $hours Std.';
  }

  @override
  String get libraryLastCheckedNotYet => 'Noch nicht geprüft';

  @override
  String libraryInProgressHeader(int count) {
    return 'Laufend - $count';
  }

  @override
  String libraryUpdatesAvailableBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Updates verfügbar',
      one: '1 Update verfügbar',
    );
    return '$_temp0';
  }

  @override
  String libraryUpToDateHeader(int count) {
    return 'Aktuell - $count';
  }

  @override
  String libraryAllAppsHeader(int count) {
    return 'Apps - $count';
  }

  @override
  String libraryRecentTasksHeader(int count) {
    return 'Letzte Aufgaben - $count';
  }

  @override
  String get librarySortName => 'Sortieren: Name';

  @override
  String get librarySortStatus => 'Sortieren: Status';

  @override
  String get librarySortSource => 'Sortieren: Quelle';

  @override
  String get discoverSearchOrPasteHint =>
      'Apps suchen oder GitHub- / GitLab- / F-Droid-URL einfügen';

  @override
  String get discoverDirectAddTitle => 'Über eingefügte URL oder ID hinzufügen';

  @override
  String get discoverDirectAddAction => 'Jetzt hinzufügen';

  @override
  String get discoverScanInstalledApps => 'Installierte Apps scannen';

  @override
  String get discoverStarredTitle => 'Markierte Repositories';

  @override
  String get discoverStarredEmpty => 'Keine markierten Repositories gefunden.';

  @override
  String get discoverStarredLoadMore => 'Mehr laden';

  @override
  String get discoverStarredAdded => 'Hinzugefügt';

  @override
  String get discoverStarredAdd => 'Hinzufügen';

  @override
  String discoverBindPatTitle(String provider) {
    return '$provider-Konto verknüpfen (PAT)';
  }

  @override
  String get discoverBindPatBody =>
      'Verknüpfe ein schreibgeschütztes Personal Access Token, um markierte Repositories anzuzeigen und API-Limits zu erhöhen.';

  @override
  String discoverBindPatRejectedBody(String provider) {
    return 'Das gespeicherte Token wurde von $provider abgelehnt. Bitte ein neues schreibgeschütztes PAT verknüpfen.';
  }

  @override
  String get discoverBindPatButton => 'PAT verknüpfen';

  @override
  String get discoverChangePatButton => 'PAT aktualisieren';

  @override
  String discoverCreatePatLink(String provider) {
    return 'Schreibgeschütztes Token auf $provider erstellen';
  }

  @override
  String get discoverPatFieldLabel => 'Personal Access Token (PAT)';

  @override
  String get discoverGitlabHostLabel => 'GitLab-Host (optional)';

  @override
  String get discoverGitlabHostHint => 'https://gitlab.com';

  @override
  String discoverPatSaved(String provider) {
    return '$provider-Token gespeichert';
  }

  @override
  String get tokenScopesCheckButton => 'Berechtigungen prüfen';

  @override
  String tokenScopesDialogTitle(String provider) {
    return '$provider-Token-Berechtigungen';
  }

  @override
  String get tokenScopesInfoTooltip => 'Rohe Scope-IDs anzeigen';

  @override
  String get tokenScopesRawIdsHeader => 'Rohe Scope-IDs';

  @override
  String get tokenScopesAccountLabel => 'Konto';

  @override
  String get tokenScopesTokenNameLabel => 'Token-Name';

  @override
  String get tokenScopesTokenKindLabel => 'Token-Typ';

  @override
  String get tokenScopesKindFineGrained => 'Feingranulares PAT';

  @override
  String get tokenScopesKindClassic => 'Klassisches PAT';

  @override
  String get tokenScopesKindGitlab => 'GitLab-PAT';

  @override
  String get tokenScopesRateLimitLabel => 'API-Limit';

  @override
  String tokenScopesRateLimitValue(int remaining, int limit) {
    return '$remaining / $limit verbleibend';
  }

  @override
  String get tokenScopesExpiresLabel => 'Läuft ab';

  @override
  String get tokenScopesStatusLabel => 'Status';

  @override
  String get tokenScopesStatusActive => 'Aktiv';

  @override
  String get tokenScopesStatusRevoked => 'Widerrufen';

  @override
  String get tokenScopesStatusInactive => 'Inaktiv';

  @override
  String get tokenScopesPermissionsHeader => 'Berechtigungen';

  @override
  String get tokenScopesStarredAccessGranted =>
      'Markierte Repositories lesen (bestätigt)';

  @override
  String get tokenScopesStarredAccessDenied =>
      'Kein Zugriff auf markierte Repositories';

  @override
  String get tokenScopesNoRawIds =>
      'Keine expliziten OAuth-Scope-Header (feingranulares Token)';

  @override
  String get scopeDescReadApi => 'Schreibgeschützter API-Zugriff';

  @override
  String get scopeDescApi => 'Vollständiger API-Lese-/Schreibzugriff';

  @override
  String get scopeDescReadUser => 'Benutzerprofil lesen';

  @override
  String get scopeDescReadRepository => 'Repository-Inhalte lesen';

  @override
  String get scopeDescReadRegistry => 'Container-Registry lesen';

  @override
  String get scopeDescRepo =>
      'Vollzugriff auf öffentliche und private Repositories';

  @override
  String get scopeDescPublicRepo => 'Zugriff auf öffentliche Repositories';

  @override
  String get scopeDescReadOrg => 'Organisationsinfos lesen';

  @override
  String get scopeDescReadPackages => 'Pakete lesen';

  @override
  String get scopeDescStarringRead => 'Markierte Repositories lesen';

  @override
  String get scopeDescPublicReadOnly =>
      'Schreibgeschützter Zugriff auf öffentliche Repositories';

  @override
  String get scopeDescOther => 'Sonstige Berechtigung';

  @override
  String get sourceGroupAppStores => 'App-Stores';

  @override
  String get sourceGroupCodeHosting => 'Code-Hosting';

  @override
  String get copiedToClipboard => 'In die Zwischenablage kopiert';

  @override
  String get checkUpdates => 'Nach Updates suchen';

  @override
  String get taskInstallOpenSettings => 'Einstellungen öffnen';

  @override
  String get libraryEmptyTitle => 'Noch keine verfolgten Apps';

  @override
  String get unsavedChangesTitle => 'Ungespeicherte Änderungen';

  @override
  String get unsavedChangesBody =>
      'Möchtest du deine Änderungen vor dem Verlassen speichern?';

  @override
  String get unsavedChangesSaveAndLeave => 'Speichern & verlassen';

  @override
  String get unsavedChangesDiscardAndLeave => 'Verwerfen & verlassen';

  @override
  String get unsavedChangesKeepEditing => 'Weiter bearbeiten';

  @override
  String get sectionUnusedDependencies => 'Unused dependencies';

  @override
  String unusedDependenciesCount(int count) {
    return 'Unused dependencies ($count)';
  }

  @override
  String get unusedDependencySubtitle => 'Wird von keiner App mehr benötigt';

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
    return 'Dadurch werden $count ungenutzte Abhängigkeiten deinstalliert, die von keiner installierten App mehr benötigt werden.';
  }

  @override
  String uninstallDependencyDone(String name) {
    return 'Uninstalled $name';
  }

  @override
  String uninstallAllDone(int count) {
    return '$count ungenutzte Abhängigkeiten deinstalliert';
  }

  @override
  String keepDependencyDone(String name) {
    return '$name wurde als manuell installiert beibehalten';
  }

  @override
  String get detailDependencies => 'Dependencies';

  @override
  String get detailRequiredBy => 'Required by';

  @override
  String get autoInstalledDependencyBadge =>
      'Automatisch als Abhängigkeit installiert';

  @override
  String get keepAsManualAction => 'Als manuell installiert beibehalten';

  @override
  String get dependencyMissing => 'Not installed';

  @override
  String get dependencyConflictTitle => 'Version dependency conflict';

  @override
  String get telegramSourceTitle => 'Telegram-Kanal-Quelle';

  @override
  String get telegramSourceSubtitle =>
      'Subscribe to public or joined private Telegram channels as software sources.';

  @override
  String get telegramModeMtprotoRecommended => 'MTProto-Modus (Empfohlen)';

  @override
  String get telegramModeAnonymousPublic => 'Anonymer öffentlicher Modus';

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
  String get telegramSendCodeButton => 'Anmeldecode senden';

  @override
  String get telegramLoginCodeLabel => 'Telegram login code';

  @override
  String get telegramVerifyCodeButton => 'Code prüfen';

  @override
  String get telegramTwoFactorPasswordLabel => '2FA cloud password';

  @override
  String get telegramVerifyPasswordButton => '2FA-Passwort prüfen';

  @override
  String get telegramSignOutButton => 'Abmelden';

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
  String get telegramUnsavedKeepEditing => 'Weiter bearbeiten';

  @override
  String get telegramUnsavedDiscardAndExit => 'Verwerfen und verlassen';

  @override
  String sourcesPlatformGroup(String platform, int count) {
    return 'Quellen für $platform ($count)';
  }

  @override
  String get sourcesAllPlatforms => 'Softwarequellen';

  @override
  String get sourcesOtherPlatformRepositories =>
      'Repositorys für andere Plattformen';

  @override
  String get discoverPlatformFilter => 'Nach Plattform filtern';

  @override
  String get discoverAllPlatforms => 'Alle Plattformen';

  @override
  String get syspkgTitle => 'System-Paketverwaltungen';

  @override
  String get syspkgDescription =>
      'Liest installierte Software direkt aus lokalen Paketdatenbanken und sucht ohne Administratorrechte nach Updates.';

  @override
  String get syspkgAllPlatforms => 'Alle Plattformen';

  @override
  String get syspkgDetected => 'Erkannt';

  @override
  String get syspkgNotDetected => 'Nicht erkannt';

  @override
  String get syspkgCheckUpdates => 'Nach Updates suchen';

  @override
  String get syspkgSearch => 'Installierte Pakete suchen';

  @override
  String get syspkgUpdatesOnly => 'Nur Updates';

  @override
  String get syspkgNoManagers =>
      'Auf diesem Gerät wurde keine Paketverwaltung erkannt.';

  @override
  String get syspkgEmpty => 'Keine passenden Pakete.';

  @override
  String get syspkgInstall => 'Installieren';

  @override
  String get syspkgUpgrade => 'Aktualisieren';

  @override
  String get syspkgPackageName => 'Paketname';

  @override
  String get syspkgScopeUser => 'Aktueller Benutzer';

  @override
  String get syspkgScopeSystem => 'Systemweit';

  @override
  String get syspkgPermissionNotice =>
      'Der Vorgang startet ohne Administratorrechte. Wird der Zugriff verweigert, fordert das System eine Berechtigung an.';

  @override
  String syspkgInstallPackage(String package) {
    return '$package installieren';
  }

  @override
  String syspkgUpgradePackage(String package) {
    return '$package aktualisieren';
  }

  @override
  String syspkgSuccess(String package) {
    return 'Vorgang für $package abgeschlossen.';
  }

  @override
  String syspkgSuccessElevated(String package, String method) {
    return 'Vorgang für $package mit Berechtigung über $method abgeschlossen.';
  }

  @override
  String syspkgFailed(String package) {
    return 'Vorgang für $package fehlgeschlagen.';
  }

  @override
  String syspkgVersionUpdate(String current, String latest) {
    return '$current → $latest';
  }

  @override
  String syspkgInstalledVersion(String current) {
    return 'Installiert: $current';
  }

  @override
  String get syspkgFreeBsdPorts => 'FreeBSD-Ports';

  @override
  String get platformFreeBsd => 'FreeBSD';

  @override
  String get remoteHostsTitle => 'Remote-Hosts';

  @override
  String get remoteHostsSubtitle =>
      'Update-Prüfungen, Abhängigkeiten, Downloads und Installationen per SSH auf anderen Rechnern ausführen';

  @override
  String get remoteHostAdd => 'Remote-Host hinzufügen';

  @override
  String get remoteHostEdit => 'Remote-Host bearbeiten';

  @override
  String get remoteHostDelete => 'Remote-Host löschen';

  @override
  String get remoteHostsEmpty => 'Noch keine Remote-Hosts';

  @override
  String get remoteHostLabel => 'Name';

  @override
  String get remoteHostAddress => 'Host';

  @override
  String get remoteHostPort => 'Port';

  @override
  String get remoteHostUser => 'Benutzername';

  @override
  String get remoteHostCredential => 'SSH-Schlüssel';

  @override
  String get remoteHostCredentialDefault => 'Standard-SSH-Schlüssel und Agent';

  @override
  String get remoteShellCommand => 'Eigener Remote-Shell-Befehl';

  @override
  String get remoteShellCommandHint =>
      'Optional. Jeder Befehl, der etwas auf dem Remote-Host ausführt, zum Beispiel: tailscale ssh user@host';

  @override
  String get remoteHostCacheDir => 'Remote-Cache-Verzeichnis';

  @override
  String get remoteHostCacheDirHint =>
      'Optional. Leer lassen, um das Cache-Verzeichnis des Remote-Systems zu verwenden';

  @override
  String get remoteHostDataDir => 'Remote-Datenverzeichnis von getter';

  @override
  String get remoteOperation => 'Aktion';

  @override
  String get remoteOpCheck => 'Nach Updates suchen';

  @override
  String get remoteOpDeps => 'Abhängigkeiten anzeigen';

  @override
  String get remoteOpDepclean => 'Unbenutzte Abhängigkeiten entfernen';

  @override
  String get remoteOpDownload => 'Herunterladen';

  @override
  String get remoteOpInstall => 'Installieren oder aktualisieren';

  @override
  String get remotePackageId => 'Paket-ID';

  @override
  String get remoteCustomArgs => 'Eigene getter-Argumente';

  @override
  String get remoteCustomArgsHint =>
      'Optional. Ersetzt die Aktion, zum Beispiel: app check category/package';

  @override
  String get remoteEphemeral =>
      'Temporäres getter danach vom Remote-Host entfernen';

  @override
  String get remoteRun => 'Auf Remote-Host ausführen';

  @override
  String get remoteResult => 'Ergebnis';

  @override
  String get remoteSave => 'Speichern';

  @override
  String get remoteCancel => 'Abbrechen';

  @override
  String get diagDownloadIntegrityFailed =>
      'Die heruntergeladene Datei hat die Integritätsprüfung nicht bestanden und wurde verworfen. Bitte erneut herunterladen.';

  @override
  String get appimageTitle => 'AppImage';

  @override
  String get appimageDescription =>
      'AppImage-Dateien auf diesem Computer verfolgen, ihre Version sehen und sie durch Ersetzen der Datei aktualisieren. Dafür sind keine Administratorrechte nötig.';

  @override
  String get appimageAdd => 'AppImage hinzufügen…';

  @override
  String get appimageFileTypeLabel => 'AppImage-Dateien';

  @override
  String get appimageScan => 'Erneut suchen';

  @override
  String get appimageFound => 'Auf diesem Computer gefunden';

  @override
  String appimageScannedFolders(String dirs) {
    return 'Durchsuchte Ordner: $dirs';
  }

  @override
  String get appimageNoFound =>
      'In diesen Ordnern wurden keine neuen AppImage-Dateien gefunden. Mit „AppImage hinzufügen…“ lässt sich eine beliebige Datei auswählen.';

  @override
  String get appimageAddFound => 'Hinzufügen';

  @override
  String get appimageTracked => 'Verfolgte AppImages';

  @override
  String get appimageEmpty => 'Es werden noch keine AppImages verfolgt.';

  @override
  String appimageVersion(String version) {
    return 'Version: $version';
  }

  @override
  String get appimageUnknownVersion => 'Unbekannt';

  @override
  String appimageAdded(String name) {
    return '$name hinzugefügt.';
  }

  @override
  String get appimageBindSource => 'Quelle wählen';

  @override
  String appimageBoundTo(String source) {
    return 'Quelle: $source';
  }

  @override
  String get appimageUnbound => 'Noch keine Quelle gewählt';

  @override
  String get appimageSuggested =>
      'Aus den in dieser AppImage gespeicherten Update-Informationen übernommen.';

  @override
  String get appimageSourceKind => 'Quelltyp';

  @override
  String get appimageKindGitea => 'Codeberg / Gitea / Forgejo';

  @override
  String get appimageKindPackage => 'Paket in einer hinzugefügten Quelle';

  @override
  String get appimageKindUrl => 'Direkter Download-Link';

  @override
  String get appimageOwner => 'Eigentümer';

  @override
  String get appimageRepo => 'Repository';

  @override
  String get appimageApiBaseUrl => 'API-Basis-URL (optional)';

  @override
  String get appimagePackageId => 'Paket-ID';

  @override
  String get appimageRepositoryId => 'Quellen-ID (optional)';

  @override
  String get appimageUrl => 'Download-Link der .AppImage';

  @override
  String get appimageInclude =>
      'Dateinamensfilter (regulärer Ausdruck, optional)';

  @override
  String get appimageSave => 'Speichern';

  @override
  String get appimageCancel => 'Abbrechen';

  @override
  String get appimageUnbind => 'Quelle entfernen';

  @override
  String get appimageCheck => 'Nach Updates suchen';

  @override
  String get appimageCheckAll => 'Alle auf Updates prüfen';

  @override
  String get appimageUpdate => 'Aktualisieren';

  @override
  String get appimageRemove => 'Nicht mehr verfolgen';

  @override
  String appimageUpdateAvailable(String version) {
    return 'Update verfügbar: $version';
  }

  @override
  String get appimageUpToDate => 'Aktuell';

  @override
  String appimageUpdated(String version) {
    return 'Auf $version aktualisiert.';
  }

  @override
  String get appimageNoMatchingAsset =>
      'Die Quelle hat keine .AppImage für diese Architektur.';

  @override
  String get appimageNotWritable =>
      'Der Ordner dieser Datei ist nicht beschreibbar, daher wurde sie nicht ersetzt.';

  @override
  String get appImageInstallTitle => 'UpgradeAll installieren?';

  @override
  String get appImageInstallBody =>
      'UpgradeAll läuft direkt aus der heruntergeladenen Datei. Für Ihr Benutzerkonto installieren? Es wird in Ihren persönlichen Anwendungsordner kopiert, zum Anwendungsmenü hinzugefügt und kann sich dann selbst aktualisieren. Die ursprüngliche Datei bleibt, wo sie ist.';

  @override
  String get appImageInstallAction => 'Installieren';

  @override
  String get appImageInstallNotNow => 'Jetzt nicht';

  @override
  String get appImageInstallDontAskAgain => 'Nicht mehr fragen';

  @override
  String get appImageInstalledTitle => 'UpgradeAll ist installiert';

  @override
  String get appImageInstalledBody =>
      'UpgradeAll wurde in Ihren persönlichen Anwendungsordner kopiert und zum Anwendungsmenü hinzugefügt. Die installierte Kopie jetzt öffnen?';

  @override
  String get appImageInstalledLaunch => 'Installierte Kopie öffnen';

  @override
  String get appImageInstalledLater => 'Jetzt nicht';

  @override
  String appImageInstallFailed(String error) {
    return 'UpgradeAll konnte nicht installiert werden: $error';
  }

  @override
  String get appImageUninstall => 'Installierte Kopie entfernen';

  @override
  String get appImageUninstallSubtitle =>
      'Entfernt das installierte AppImage, seinen Eintrag im Anwendungsmenü und sein Symbol';

  @override
  String get appImageUninstallBody =>
      'Entfernt das installierte AppImage, seinen Eintrag im Anwendungsmenü und sein Symbol. Die ursprünglich heruntergeladene Datei wird nicht gelöscht.';

  @override
  String get appImageUninstallAction => 'Entfernen';

  @override
  String get appImageUninstalled =>
      'Die installierte Kopie von UpgradeAll wurde entfernt';

  @override
  String get appImageUpdatedRestart =>
      'UpgradeAll wurde aktualisiert. Starten Sie es neu, um die neue Version zu verwenden.';

  @override
  String get appImageUpdateNotWritable =>
      'Eine neue Version von UpgradeAll ist verfügbar, aber der Ordner, in dem es liegt, ist nicht beschreibbar, daher wurde es nicht ersetzt.';

  @override
  String get appImageUpdateVerificationFailed =>
      'Das heruntergeladene UpgradeAll-Update hat die Überprüfung nicht bestanden und wurde nicht installiert.';

  @override
  String get syspkgRefreshMetadata => 'Quellen aktualisieren';

  @override
  String syspkgRefreshConfirmTitle(String manager) {
    return '$manager aktualisieren';
  }

  @override
  String syspkgRefreshSuccess(String manager) {
    return 'Metadaten für $manager wurden aktualisiert.';
  }

  @override
  String syspkgRefreshSuccessElevated(String manager, String method) {
    return 'Metadaten für $manager wurden mit Autorisierung über $method aktualisiert.';
  }

  @override
  String syspkgRefreshFailed(String manager) {
    return 'Aktualisierung der Metadaten für $manager fehlgeschlagen.';
  }

  @override
  String get syspkgScopeInstalled => 'Installiert';

  @override
  String get syspkgScopeAll => 'Alle verfügbaren';

  @override
  String get syspkgSearchAll => 'Alle verfügbaren Pakete durchsuchen';

  @override
  String get syspkgSearchAllPrompt =>
      'Geben Sie ein Stichwort ein, um alle verfügbaren Pakete zu durchsuchen.';

  @override
  String get syspkgInstalledBadge => 'Installiert';

  @override
  String get settingsGetterDaemon => 'getter-Hintergrunddienst';

  @override
  String get getterDaemonAutoStart => 'getter automatisch starten';

  @override
  String get getterDaemonAutoStartBody =>
      'Startet den getter-Hintergrunddienst automatisch, wenn er nicht läuft. Dies ist getters eigene Einstellung daemon.auto_start.';

  @override
  String get webuiPort => 'Web-UI-Port';

  @override
  String get webuiPortBody =>
      'Port des UpgradeAll-Web-UI-Starters. Standard: 6262.';

  @override
  String get webuiPortInvalid => 'Gib einen Port von 1 bis 65535 ein.';

  @override
  String get webuiPortUseDefault => 'Standard verwenden';

  @override
  String get getterDaemonNotRunning => 'getter-Hintergrunddienst läuft nicht';

  @override
  String get getterDaemonNotRunningBody =>
      'Der automatische Start ist deaktiviert, und es läuft kein getter-Daemon.';

  @override
  String get getterDaemonStartOnce => 'Einmal starten';

  @override
  String get getterDaemonStartHint =>
      'Du kannst getter daemon auch selbst ausführen oder ihn von einem Dienstmanager wie systemd oder launchd betreiben lassen.';

  @override
  String getterDaemonStartFailed(String error) {
    return 'Der getter-Hintergrunddienst konnte nicht gestartet werden: $error';
  }

  @override
  String get uninstallSelf => 'UpgradeAll deinstallieren';

  @override
  String get uninstallSelfSubtitle => 'Entfernt UpgradeAll von diesem Gerät';

  @override
  String get uninstallSelfTitle => 'UpgradeAll deinstallieren?';

  @override
  String get uninstallSelfBody =>
      'UpgradeAll wird zusammen mit den Startmenü- und Desktop-Verknüpfungen entfernt. Ihre Daten bleiben erhalten, sofern Sie sie nicht löschen lassen.';

  @override
  String get uninstallSelfDeleteData => 'Auch meine Daten löschen';

  @override
  String get uninstallSelfKeepDataHint =>
      'Einstellungen, beobachtete Apps und heruntergeladene Dateien';

  @override
  String get uninstallSelfAction => 'Deinstallieren';

  @override
  String uninstallSelfFailed(String error) {
    return 'UpgradeAll konnte nicht deinstalliert werden: $error';
  }

  @override
  String get windowsInstallTitle => 'UpgradeAll installieren?';

  @override
  String get windowsInstallBody =>
      'UpgradeAll läuft außerhalb des Installationsorts. Für Ihr Benutzerkonto installieren? Es wird in Ihrem persönlichen Programmordner installiert, zum Startmenü hinzugefügt und kann sich dann selbst aktualisieren. Administratorrechte sind nicht erforderlich.';

  @override
  String get windowsInstallAction => 'Installieren';

  @override
  String get windowsInstallNotNow => 'Jetzt nicht';

  @override
  String get windowsInstallDontAskAgain => 'Nicht mehr fragen';

  @override
  String get windowsInstalling =>
      'Das UpgradeAll-Installationsprogramm wird heruntergeladen …';

  @override
  String windowsInstallFailed(String error) {
    return 'UpgradeAll konnte nicht installiert werden: $error';
  }

  @override
  String get windowsUpdatingRestart =>
      'UpgradeAll wird jetzt geschlossen und das Update installiert. Danach wird es wieder geöffnet.';

  @override
  String get windowsUpdateVerificationFailed =>
      'Das heruntergeladene UpgradeAll-Update hat die Überprüfung nicht bestanden und wurde nicht installiert.';

  @override
  String get discoverStoreEmpty => 'In diesem Store gibt es noch keine Apps.';

  @override
  String discoverPatSet(String provider) {
    return 'PAT für $provider ist eingerichtet';
  }

  @override
  String get discoverRemovePatButton => 'PAT entfernen';

  @override
  String get discoverCategoryWindowsApps => 'Windows-Apps';

  @override
  String get discoverCategoryMacosApps => 'macOS-Apps';

  @override
  String platformPackageEscalatedNotice(String method) {
    return 'Mit Systemadministrator-Berechtigung ($method) abgeschlossen.';
  }

  @override
  String get selfInstallManagedExternally =>
      'Wird von einem externen Paketmanager verwaltet; Selbstinstallation ist deaktiviert';

  @override
  String get uninstallSelfLinuxBody =>
      'UpgradeAll sowie sein Menüeintrag und sein Symbol werden entfernt. Ihre Daten bleiben erhalten, sofern Sie sie nicht löschen.';

  @override
  String get uninstallSelfMacBody =>
      'UpgradeAll wird in den Papierkorb bewegt. Ihre Daten bleiben erhalten, sofern Sie sie nicht löschen.';

  @override
  String get uninstallSelfAndroidBody =>
      'Android bittet Sie um eine Bestätigung, bevor UpgradeAll deinstalliert wird.';

  @override
  String get uninstallSelfAndroidDataNote =>
      'Im nächsten Bildschirm können Sie wählen, ob die Daten von UpgradeAll behalten werden.';

  @override
  String get clearCache => 'Cache leeren';

  @override
  String clearCacheSubtitle(String size) {
    return 'Cache-Größe: $size';
  }

  @override
  String get clearCacheSubtitleUnknown =>
      'Gibt von temporären Dateien belegten Speicher frei';

  @override
  String clearCacheDone(String size) {
    return 'Cache geleert. Cache-Größe: $size';
  }

  @override
  String clearCacheFailed(String error) {
    return 'Der Cache konnte nicht geleert werden: $error';
  }

  @override
  String get settingsTelemetry => 'Diagnose und Absturzberichte';

  @override
  String get settingsTelemetryBody =>
      'Nutzungs-, Leistungsdaten und Absturzberichte senden, um UpgradeAll zu verbessern';

  @override
  String get settingsTelemetrySaveFailed =>
      'Die Einstellung für Diagnose und Absturzberichte konnte nicht geändert werden';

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
