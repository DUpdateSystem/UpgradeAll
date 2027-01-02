// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'UpgradeAll';

  @override
  String get navUpdates => 'Aggiornamenti';

  @override
  String get navLibrary => 'Libreria';

  @override
  String get navTasks => 'Attività';

  @override
  String get navSources => 'Sorgenti';

  @override
  String get settings => 'Impostazioni';

  @override
  String get addPackage => 'Aggiungi app';

  @override
  String updatesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aggiornamenti disponibili',
      one: '1 aggiornamento disponibile',
      zero: 'Tutte le app sono aggiornate',
    );
    return '$_temp0';
  }

  @override
  String get updateAll => 'Aggiorna tutto';

  @override
  String updateSelected(int count) {
    return 'Aggiorna ($count)';
  }

  @override
  String get selectPackages => 'Seleziona app';

  @override
  String get selectAll => 'Seleziona tutto';

  @override
  String get cancelSelection => 'Annulla selezione';

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count selezionato',
      zero: 'Seleziona app',
    );
    return '$_temp0';
  }

  @override
  String get needsPermissions => 'Richiede permessi';

  @override
  String get needsPermissionsBody =>
      'Aggiorna tutto salta questi. Selezionali per includerli.';

  @override
  String permissionNew(String names) {
    return 'Nuovi permessi: $names';
  }

  @override
  String get freeNetworkPermission => 'Accesso a Internet per script delle app';

  @override
  String get autoSelected => 'Selezionato automaticamente da Aggiorna tutto';

  @override
  String get checking => 'Controllo in corso…';

  @override
  String get queued => 'In coda';

  @override
  String get downloading => 'Download in corso';

  @override
  String get installing => 'Installazione in corso';

  @override
  String get waitingUser => 'Conferma installazione';

  @override
  String get done => 'Fatto';

  @override
  String get failed => 'Fallito';

  @override
  String get cancelled => 'Annullato';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String progressBytes(String current, String total) {
    return '$current / $total';
  }

  @override
  String get checkForUpdates => 'Controlla aggiornamenti';

  @override
  String get sectionAvailable => 'Aggiornamenti disponibili';

  @override
  String get sectionPinned => 'Fissato';

  @override
  String get sectionAttention => 'Richiede attenzione';

  @override
  String get sectionUpToDate => 'Aggiornato';

  @override
  String summaryNotInstalled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pacchetti non installati',
      one: '1 pacchetto non installato',
    );
    return '$_temp0';
  }

  @override
  String get updateStatusUnknown => 'Stato sconosciuto';

  @override
  String summaryUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pacchetti con stato sconosciuto',
      one: '1 pacchetto con stato sconosciuto',
    );
    return '$_temp0';
  }

  @override
  String showUpToDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostra $count pacchetti aggiornati',
      one: 'Mostra 1 pacchetto aggiornato',
    );
    return '$_temp0';
  }

  @override
  String get getterUnavailable => 'Impossibile caricare la tua lista di app';

  @override
  String get startupDiagnostics => 'Problemi di avvio';

  @override
  String get setUpInstalledApps => 'Configura le app installate';

  @override
  String get setUpInstalledAppsBody =>
      'Scegli le app installate da tracciare con UpgradeAll';

  @override
  String get importLegacy => 'Importa da UpgradeAll 0.x';

  @override
  String get importLegacyBody =>
      'Ripristina le app tracciate e rivedi i rapporti di migrazione';

  @override
  String get legacyRecoveryNote =>
      'Il tuo vecchio database e le preferenze sono ancora su questo dispositivo. Controlla le autorizzazioni della sorgente, effettua nuovamente l\'accesso e reinserisci la password WebDAV. L\'installazione automatica e le impostazioni di download personalizzate non sono state migrate.';

  @override
  String get searchPackages => 'Cerca app';

  @override
  String get filterAll => 'Tutte';

  @override
  String get filterUpdates => 'Aggiornamenti';

  @override
  String get filterPinned => 'Fissato';

  @override
  String get filterNetwork => 'Rete';

  @override
  String get filterNotInstalled => 'Non installata';

  @override
  String get platformFilter => 'Piattaforma';

  @override
  String get platformOther => 'Altro';

  @override
  String get localDevice => 'Questo dispositivo';

  @override
  String get remoteDeviceOffline => 'Offline';

  @override
  String get libraryEmpty => 'Nessuna app corrisponde';

  @override
  String get libraryEmptyBody => 'Prova un altro filtro o aggiungi un\'app.';

  @override
  String installedVersionLine(String installed, String latest) {
    return '$installed installata • $latest disponibile';
  }

  @override
  String upToDateLine(String installed) {
    return '$installed installata • aggiornata';
  }

  @override
  String noCandidatesLine(String installed) {
    return '$installed installata • nessuna versione più recente trovata';
  }

  @override
  String get notInstalledLine => 'Non installata';

  @override
  String get versionUnknown => 'sconosciuto';

  @override
  String get statusAvailable => 'Aggiornamento disponibile';

  @override
  String get statusUpToDate => 'Aggiornato';

  @override
  String get statusNoCandidates => 'Nessuna versione più recente trovata';

  @override
  String get statusNotInstalled => 'Non installata';

  @override
  String pinnedTo(String version) {
    return 'Fissato a $version';
  }

  @override
  String get installedLabel => 'Installato';

  @override
  String get latestLabel => 'Ultimo';

  @override
  String get packageIdLabel => 'Nome del pacchetto dell\'app';

  @override
  String get detailChangelog => 'Novità';

  @override
  String get detailVersions => 'Versioni';

  @override
  String get detailSources => 'Sorgenti';

  @override
  String get detailDiagnostics => 'Cose da controllare';

  @override
  String get detailSecurity => 'Avvisi di sicurezza';

  @override
  String get noAdvisories => 'Nessun avviso noto per la versione installata';

  @override
  String get networkAccessRequired => 'Accesso alla rete richiesto';

  @override
  String get update => 'Aggiorna';

  @override
  String get checkUpdate => 'Controlla aggiornamenti';

  @override
  String get pinVersion => 'Blocca versione';

  @override
  String get unpinVersion => 'Sblocca';

  @override
  String get pinDialogTitle => 'Blocca a una versione';

  @override
  String get pinDialogBody =>
      'UpgradeAll non suggerirà versioni più recenti di quella che blocchi.';

  @override
  String noUpdateTask(String status) {
    return 'Nessun aggiornamento necessario al momento.';
  }

  @override
  String get selectPackage => 'Seleziona un\'app per vedere i dettagli';

  @override
  String get tasksEmpty => 'Nessun task';

  @override
  String get tasksEmptyBody =>
      'Download e installazioni avviate dagli aggiornamenti appaiono qui.';

  @override
  String get tasksUnavailable => 'I task non sono disponibili al momento';

  @override
  String get tasksActive => 'Attivo';

  @override
  String get tasksFinished => 'Completato';

  @override
  String get cancel => 'Annulla';

  @override
  String get pause => 'Pausa';

  @override
  String get resume => 'Riprendi';

  @override
  String get retry => 'Riprova';

  @override
  String get clearFinished => 'Cancella completati';

  @override
  String get sourcesRepositories => 'Fonti delle app';

  @override
  String get sourcesRepositoriesBody =>
      'Quando la stessa app proviene da più fonti, vince la fonte elencata più in alto.';

  @override
  String priority(int value) {
    return 'Priorità $value';
  }

  @override
  String get sourcesProviders => 'Tipi di fonte';

  @override
  String get sourcesProvidersBody =>
      'I tipi di siti web e servizi che UpgradeAll può controllare per aggiornamenti.';

  @override
  String get sourcesGenerate => 'Aggiungi app automaticamente';

  @override
  String get sourcesGenerateBody =>
      'Scansiona le app installate, F-Droid o GitHub e aggiungile';

  @override
  String get repositoryLocal => 'Aggiunto su questo dispositivo';

  @override
  String get repositoryOfficial => 'Catalogo app ufficiale';

  @override
  String get repositoryAutogen => 'Generato dal tuo dispositivo';

  @override
  String get repositoryOther => 'Altra fonte';

  @override
  String get loading => 'Caricamento in corso…';

  @override
  String get errorTitle => 'Qualcosa è andato storto';

  @override
  String get settingsAppearance => 'Aspetto';

  @override
  String get themeMode => 'Tema';

  @override
  String get themeSystem => 'Segui il sistema';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get dynamicColor => 'Colore dinamico';

  @override
  String get dynamicColorBody =>
      'Usa i colori dello sfondo (Material You) quando la piattaforma li fornisce';

  @override
  String get language => 'Lingua';

  @override
  String get languageSystem => 'Segui il sistema';

  @override
  String get settingsUpdates => 'Aggiornamenti';

  @override
  String get backgroundChecks => 'Controlli in background';

  @override
  String get backgroundChecksBody =>
      'Controlla periodicamente le app monitorate per aggiornamenti.';

  @override
  String get notifyUpdates => 'Notifica sugli aggiornamenti';

  @override
  String get settingsData => 'Dati e migrazione';

  @override
  String get nodeIdTitle => 'ID nodo di questo dispositivo';

  @override
  String get nodeIdEdit => 'Visualizza o modifica l’UUID di questo dispositivo';

  @override
  String get nodeIdRandom => 'Genera ID casuale';

  @override
  String get nodeIdConfirm => 'Conferma';

  @override
  String get nodeIdInvalid =>
      'Inserisci un UUIDv4 valido o genera un ID casuale.';

  @override
  String get nodeIdUnavailable =>
      'Impossibile leggere l’ID attuale. Conferma un nuovo ID per sostituirlo.';

  @override
  String get nodeIdError => 'Operazione sull’ID nodo non riuscita. Riprova.';

  @override
  String get nodeIdSaved => 'ID nodo salvato.';

  @override
  String get backupNodeIdNote =>
      'I backup includono l’ID nodo di questo dispositivo. Puoi scegliere se ripristinarlo.';

  @override
  String get restoreNodeId => 'Ripristinare l’ID nodo?';

  @override
  String get restoreNodeIdHelp => 'Quando conviene ripristinare l’ID?';

  @override
  String get restoreNodeIdUse =>
      'Ripristina l’ID solo se sostituisci il vecchio dispositivo o lo ripristini da un backup.';

  @override
  String get nodeIdWarning =>
      'Non usare lo stesso ID su due dispositivi. Potrebbe causare comportamenti imprevedibili.';

  @override
  String get restoreBackupTitle => 'Ripristinare il backup?';

  @override
  String get restoreBackupAction => 'Ripristina';

  @override
  String get restoreBackupBody =>
      'I file di configurazione di Getter corrispondenti verranno sovrascritti. I file non inclusi nel backup verranno conservati.';

  @override
  String restoreBackupFiles(int count) {
    return '$count file';
  }

  @override
  String get logs => 'Log';

  @override
  String get logsEmpty => 'Nessun log ancora';

  @override
  String get settingsAbout => 'Informazioni';

  @override
  String get aboutBody =>
      'Mantiene le tue app aggiornate, come fa uno store di app.';

  @override
  String get previewBadge => 'Anteprima';

  @override
  String get addPackageInputLabel => 'Link o nome pacchetto app';

  @override
  String get addPackageInputHint =>
      'https://github.com/owner/repo · android/app/org.fdroid.fdroid';

  @override
  String addPackageDetected(String provider) {
    return 'Fonte riconosciuta: $provider';
  }

  @override
  String get addPackageUnknown => 'Nessuna fonte riconosce questo';

  @override
  String get addPackageContinue => 'Continua';

  @override
  String get addPackageOtherWays => 'Altri modi per aggiungere';

  @override
  String get addScanInstalled => 'Scansiona le app installate';

  @override
  String get addScanInstalledBody =>
      'Confronta le app su questo dispositivo con F-Droid e altri cataloghi';

  @override
  String get addFromGithub => 'Da un repository GitHub';

  @override
  String get addFromGithubBody => 'Monitora le release di owner/repo';

  @override
  String get devices => 'Dispositivi';

  @override
  String get devicesBody =>
      'Salvare un indirizzo non avvia la connessione al dispositivo. Rimuoverlo non annulla l’abbinamento.';

  @override
  String get addDevice => 'Aggiungi dispositivo';

  @override
  String get deviceInventory => 'Inventario salvato';

  @override
  String get deviceInventoryUnknown =>
      'Nessun inventario salvato per questo dispositivo.';

  @override
  String get deviceInventoryEmpty => 'L’inventario salvato è vuoto.';

  @override
  String get deviceInventoryError =>
      'Impossibile leggere l’inventario salvato.';

  @override
  String get deviceInventoryStale =>
      'Questa copia locale potrebbe non essere aggiornata.';

  @override
  String deviceInventoryCaptured(String time, int revision) {
    return 'Rilevamento: $time · Revisione $revision';
  }

  @override
  String deviceInventoryVersions(String installed, String latest) {
    return 'Versione installata: $installed · Ultima versione: $latest';
  }

  @override
  String deviceInventoryEffective(String version) {
    return 'Versione installata usata per il confronto: $version';
  }

  @override
  String get deviceUnpair => 'Annulla abbinamento';

  @override
  String get deviceUnpairWarning =>
      'Questo dispositivo revocherà l’accesso all’altro dispositivo e annullerà l’iscrizione al suo inventario. Per impostazione predefinita, gli indirizzi salvati verranno rimossi.';

  @override
  String get deviceUnpairKeepAddresses =>
      'Mantieni gli indirizzi come dispositivi in attesa di abbinamento';

  @override
  String get deviceSubscription => 'Iscrizione all’inventario';

  @override
  String get deviceSubscriptionHint =>
      'Iscriviti da qui per richiedere l’inventario del dispositivo abbinato. L’altro dispositivo deve autorizzare l’accesso separatamente. Se annulli l’iscrizione, la copia locale viene conservata.';

  @override
  String get deviceSubscribed => 'Iscrizione attiva';

  @override
  String get deviceNotSubscribed => 'Nessuna iscrizione';

  @override
  String get deviceSubscribe => 'Iscriviti';

  @override
  String get deviceUnsubscribe => 'Annulla iscrizione';

  @override
  String get deviceSubscriptionError =>
      'Impossibile confermare lo stato dell’iscrizione. Riapri l’iscrizione per verificarlo.';

  @override
  String get devicePermissions => 'Autorizzazioni del dispositivo';

  @override
  String get devicePermissionsHint =>
      'Scegli cosa può fare qui il dispositivo abbinato. Deseleziona tutto per mantenere l’abbinamento senza consentire l’accesso.';

  @override
  String get devicePermissionsSaveError =>
      'Impossibile confermare la modifica. Riapri le autorizzazioni del dispositivo per verificare le impostazioni attuali.';

  @override
  String get peerReconcileTitle => 'Intervallo di verifica degli inventari';

  @override
  String get peerReconcileHint =>
      'Verifica gli inventari a cui sei iscritto sui dispositivi connessi. Questa impostazione non avvia alcuna connessione.';

  @override
  String get peerReconcileSeconds => 'Intervallo in secondi';

  @override
  String get peerReconcileOff =>
      'Inserisci 0 per disattivare le verifiche periodiche. Le verifiche alla connessione e alla ricezione di notifiche di modifica restano attive.';

  @override
  String get peerReconcileInvalid =>
      'Inserisci un numero intero da 0 a 4294967295.';

  @override
  String get peerReconcileError =>
      'Impossibile confermare l’intervallo. Riapri questa impostazione per verificare il valore salvato.';

  @override
  String get pairingDefaults => 'Autorizzazioni di abbinamento predefinite';

  @override
  String get pairingSelection => 'Verifica dispositivo e autorizzazioni';

  @override
  String get pairingDefaultsHint =>
      'Scegli le autorizzazioni preselezionate per i nuovi dispositivi. Le autorizzazioni esistenti non cambiano.';

  @override
  String get pairingSelectionHint =>
      'Confronta entrambe le impronte con quelle sull’altro dispositivo. Scegli cosa può fare qui l’altro dispositivo.';

  @override
  String get pairingLocalFingerprint => 'Questo dispositivo · SHA-256';

  @override
  String get pairingPeerFingerprint => 'Altro dispositivo · SHA-256';

  @override
  String get pairingScan => 'Scansiona codice QR';

  @override
  String get pairingScanMatch =>
      'L’impronta dell’altro dispositivo corrisponde. Controlla anche la tua su quel dispositivo.';

  @override
  String get pairingScanMismatch =>
      'Il codice non corrisponde all’impronta dell’altro dispositivo. Se le impronte differiscono, non associare i dispositivi.';

  @override
  String get pairingScanUnavailable =>
      'Nessun risultato. Verifica manualmente o riprova.';

  @override
  String get pairingVerified =>
      'Ho verificato entrambe le impronte sull’altro dispositivo.';

  @override
  String get pairingInventory =>
      'Leggere l’elenco delle app di questo dispositivo';

  @override
  String get pairingCache => 'Memorizzare nella cache i dati condivisi';

  @override
  String get pairingForward =>
      'Inoltrare i dati (solo per compatibilità, non serve per l’instradamento)';

  @override
  String get pairingControl => 'Richiedere azioni da remoto';

  @override
  String get pairingContinue => 'Conferma abbinamento';

  @override
  String get pairingLoadError =>
      'Impossibile caricare le autorizzazioni di abbinamento.';

  @override
  String get pairingSaveError =>
      'Impossibile salvare le autorizzazioni predefinite.';

  @override
  String get deviceName => 'Nome dispositivo';

  @override
  String get deviceAddress => 'Indirizzo (host:port)';

  @override
  String get devicePair => 'Abbina';

  @override
  String get deviceSaveLater => 'Salva solo l’indirizzo';

  @override
  String get editDevice => 'Modifica dispositivo';

  @override
  String get devicePending => 'Non disponibile · In attesa di abbinamento';

  @override
  String get devicePaired => 'Abbinato · Stato della connessione sconosciuto';

  @override
  String get removeDeviceAddress => 'Rimuovi indirizzo e mantieni abbinamento';

  @override
  String get devicePairError =>
      'Abbinamento non disponibile. Non è stato salvato nulla. Per conservare solo l’indirizzo, scegli «Salva solo l’indirizzo».';

  @override
  String get peerUnreachable =>
      'Dispositivo non raggiungibile. Non è stato salvato nulla. Per conservare solo l’indirizzo, scegli «Salva solo l’indirizzo».';

  @override
  String get deviceIdentityMismatch =>
      'L’identità del dispositivo non corrisponde. Verifica il dispositivo e la relativa chiave.';

  @override
  String get deviceBindingMismatch =>
      'I dati di abbinamento non corrispondono. Verifica di nuovo entrambe le impronte su entrambi i dispositivi.';

  @override
  String get deviceUnconfirmed =>
      'Abbinamento non confermato. Verifica entrambi i dispositivi prima di riprovare.';

  @override
  String get deviceInvalid =>
      'Verifica il nome e l’indirizzo del dispositivo (host:port).';

  @override
  String get deviceLoadError =>
      'Impossibile caricare l’elenco dei dispositivi.';

  @override
  String get deviceSaveError =>
      'Impossibile salvare le modifiche al dispositivo.';

  @override
  String get deviceRpcUrl => 'Indirizzo dispositivo';

  @override
  String get localEndpoint => 'Su questo dispositivo';

  @override
  String get removeDevice => 'Rimuovi dispositivo';

  @override
  String get add => 'Aggiungi';

  @override
  String deviceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dispositivi',
      one: '1 dispositivo',
    );
    return '$_temp0';
  }

  @override
  String get grantAll => 'Concedi tutto';

  @override
  String get grantAllPending => 'Concedi tutto in sospeso';

  @override
  String get authorizeAndUpdate => 'Autorizza e aggiorna';

  @override
  String get grantConfirmTitle => 'Concedere questi permessi?';

  @override
  String get grantConfirmBody =>
      'Nulla viene concesso fino a conferma. Le fonti integrate non sono pre-autorizzate.';

  @override
  String get permissionGranted => 'Concesso';

  @override
  String get permissionPending => 'In sospeso';

  @override
  String revokePermission(String name) {
    return 'Revoca $name';
  }

  @override
  String get grantBuiltinSources => 'Concedi fonti integrate';

  @override
  String get builtinSourcesBody =>
      'GitHub e F-Droid necessitano dello stesso permesso di concessione di qualsiasi altra fonte. Non sono pre-autorizzati.';

  @override
  String get sourceRequestedPermissions => 'Permessi richiesti';

  @override
  String get sourceKindBuiltin => 'Integrato';

  @override
  String get sourceKindExtra => 'Extra';

  @override
  String get settingsConfiguration => 'Impostazioni avanzate e script';

  @override
  String get configurationTitle => 'Impostazioni avanzate';

  @override
  String get configurationBody =>
      'Canali di aggiornamento, impostazioni di download, liste di app e script personalizzati.';

  @override
  String get configRpcUnavailableTitle =>
      'Le impostazioni non sono disponibili';

  @override
  String get configRpcUnavailableBody =>
      'Connettiti a un servizio UpgradeAll in esecuzione per modificare le impostazioni, gestire gli script o sincronizzare le fonti.';

  @override
  String get configModeSimple => 'Semplice';

  @override
  String get configModeAdvanced => 'Avanzato';

  @override
  String get configReadonly => 'Sola lettura';

  @override
  String get configAdvancedCardTitle => 'Modifica avanzata';

  @override
  String configAdvancedCardBody(String path) {
    return '$path è stato personalizzato manualmente, quindi i controlli semplici sono nascosti per mantenere intatte le tue modifiche.';
  }

  @override
  String get configOpenRawFile => 'Apri nell\'editor';

  @override
  String get configOpenFile => 'Apri file';

  @override
  String get configConflictBanner =>
      'Questo file è stato modificato altrove. Ricaricalo prima di salvare.';

  @override
  String get configReload => 'Ricarica';

  @override
  String get configSave => 'Salva';

  @override
  String configSaved(String path) {
    return 'Salvato $path';
  }

  @override
  String get configRawEditorSlice2bNote =>
      'Editor di testo semplice che ti avvisa se il file è stato modificato altrove.';

  @override
  String get configValidationErrors => 'Problemi riscontrati';

  @override
  String get configMakeConfSection => 'Impostazioni generali di aggiornamento';

  @override
  String get configFilesSection => 'File di impostazioni';

  @override
  String get configAcceptKeywords => 'Canali di aggiornamento';

  @override
  String get configFeatures => 'Opzioni extra';

  @override
  String get configFeatureLocked => 'Sempre attivo';

  @override
  String get configMakeOpts => 'Download e compilazioni paralleli';

  @override
  String configMakeOptsOutOfRange(String raw, int max) {
    return 'Valore corrente $raw supera il valore massimo del cursore $max ed è preservato intatto fino a quando non lo cambi.';
  }

  @override
  String configMakeOptsCurrent(String raw) {
    return 'Corrente: $raw';
  }

  @override
  String get configMirrors => 'Mirror di download';

  @override
  String get configAddMirror => 'Aggiungi URL mirror';

  @override
  String get configProxySection => 'Proxy';

  @override
  String get configHttpProxy => 'Proxy HTTP';

  @override
  String get configHttpsProxy => 'Proxy HTTPS';

  @override
  String get configSaveProxy => 'Salva proxy';

  @override
  String get configHooksTitle => 'Script personalizzati';

  @override
  String get configHooksBody =>
      'Script che vengono eseguiti automaticamente in determinati momenti, come dopo la sincronizzazione delle sorgenti o l\'installazione di un\'app. Puoi attivare o disattivare interi file o singoli passaggi.';

  @override
  String get configHooksExposedPhases =>
      'Momenti in cui gli script possono essere eseguiti';

  @override
  String get configHooksEmpty => 'Nessuno script personalizzato ancora.';

  @override
  String get configHooksFileEnabled => 'File abilitato';

  @override
  String get configHooksFileHidden => 'Disattivato';

  @override
  String get configHooksMayAbort => 'Può interrompere l\'operazione';

  @override
  String get configEntriesEmpty => 'Nulla qui ancora.';

  @override
  String get configAddAtom => 'Aggiungi app';

  @override
  String get configAddSet => 'Aggiungi set';

  @override
  String get configSetName => 'Nome del set';

  @override
  String get configAtomLabel =>
      'Nome del pacchetto dell\'app (es. android/app/org.example)';

  @override
  String get configTags => 'Tag';

  @override
  String get configAddTag => 'Aggiungi tag';

  @override
  String get configTagFavorite => 'Preferito';

  @override
  String get configNotes => 'Note';

  @override
  String get configEditNote => 'Modifica nota';

  @override
  String get configNoteHint => 'Lascia vuoto per rimuovere la nota';

  @override
  String configEntryVersion(String version) {
    return 'Versione: $version';
  }

  @override
  String configEntryPinned(String version) {
    return 'Fissato: $version';
  }

  @override
  String get configMaskNotice =>
      'Le app ignorate vengono saltate durante il controllo degli aggiornamenti. Questo è separato dal fissare una versione.';

  @override
  String get configWorld => 'App monitorate';

  @override
  String get configWorldSets => 'Gruppi di app';

  @override
  String get configWorldSetsHint => 'Gruppi nominati di app monitorate.';

  @override
  String get configRepoSync => 'Origini di sincronizzazione';

  @override
  String get configRepoSyncRunning => 'Sincronizzazione delle origini…';

  @override
  String configRepoSyncDone(int synced, int skipped, int failed) {
    return 'Sincronizzato $synced · Saltato $skipped · Fallito $failed';
  }

  @override
  String get configRepoSyncPartialFailure =>
      'Alcune origini non sono riuscite a sincronizzarsi';

  @override
  String get configRepoSyncSynced => 'Sincronizzato';

  @override
  String get configRepoSyncSkipped => 'Saltato';

  @override
  String get configRepoSyncFailed => 'Fallito';

  @override
  String get configRepoSyncChanged => 'Modificato';

  @override
  String get configRepoSyncEmpty => 'Nessuna origine è stata sincronizzata.';

  @override
  String configLoadFailed(String error) {
    return 'Impossibile caricare: $error';
  }

  @override
  String get configClose => 'Chiudi';

  @override
  String get configCancel => 'Annulla';

  @override
  String get configDelete => 'Elimina';

  @override
  String configLine(int line) {
    return 'Linea $line';
  }

  @override
  String configSavedFormatted(String path) {
    return 'Salvato e formattato $path';
  }

  @override
  String get configEditorUndo => 'Annulla';

  @override
  String get configEditorRedo => 'Ripristina';

  @override
  String get configEditorWrap => 'A capo';

  @override
  String get configEditorComplete => 'Completa';

  @override
  String get configEditorDocs => 'Documenti';

  @override
  String get configEditorCheck => 'Controlla';

  @override
  String get configEditorFormatOnSave => 'Format (U8)';

  @override
  String get configEditorFormatOnSaveNote =>
      'Quando salvi, il file viene sistemato automaticamente (indentazione, virgolette e fine linea coerenti).';

  @override
  String get configEditorNoDiagnostics => 'Nessun problema';

  @override
  String configEditorErrorCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errori',
      one: '1 errore',
    );
    return '$_temp0';
  }

  @override
  String configEditorWarningCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avvisi',
      one: '1 avviso',
    );
    return '$_temp0';
  }

  @override
  String configEditorCursorPos(int line, int column) {
    return 'Ln $line, Col $column';
  }

  @override
  String get configEditorNoCompletions => 'Nessun suggerimento al cursore.';

  @override
  String get configEditorNoHover => 'Nessuna descrizione per questo punto.';

  @override
  String get configEditorHoverType => 'Tipo';

  @override
  String get configEditorHoverDefault => 'Predefinito';

  @override
  String get configEditorHoverInvariants => 'Regole';

  @override
  String get configEditorSyntaxLua => 'Script';

  @override
  String get configEditorSyntaxIni => 'File delle impostazioni';

  @override
  String get configEditorSyntaxDiff => 'Modifiche';

  @override
  String get configEditorSyntaxPortage => 'Elenco app';

  @override
  String get configEditorSyntaxPlain => 'Testo semplice';

  @override
  String get pending => 'In attesa…';

  @override
  String get preparing => 'Preparazione…';

  @override
  String get verifying => 'Verifica…';

  @override
  String get paused => 'In pausa';

  @override
  String etaRemaining(String eta) {
    return '$eta rimasto';
  }

  @override
  String get speedStalled => 'In attesa di dati…';

  @override
  String get setupSectionTitle => 'Configurazione sorgente';

  @override
  String get setupSectionBody =>
      'Configura sorgenti integrate e di terze parti. Effettuare l\'accesso è opzionale e le password salvate rimangono in un archivio sicuro su questo dispositivo.';

  @override
  String get setupPrivacyNone => 'Nessun account';

  @override
  String get setupPrivacyAnonymous => 'Anonimo';

  @override
  String get setupPrivacyAccount => 'Account';

  @override
  String get setupStateReady => 'Pronto';

  @override
  String get setupStateUnconfigured => 'Richiede configurazione';

  @override
  String get setupStateNeedsReauth => 'Richiede accesso';

  @override
  String get setupStateRateLimited => 'Limite di velocità';

  @override
  String get setupStateNeedsRoot => 'Richiede root';

  @override
  String get setupStateUnavailable => 'Non disponibile';

  @override
  String get setupStateError => 'Errore';

  @override
  String setupRetryAfter(int seconds) {
    return 'Riprova tra ${seconds}s';
  }

  @override
  String get setupRecommended => 'Consigliato';

  @override
  String get setupQuickStart => 'Abilita senza accesso';

  @override
  String get setupConfigure => 'Configura';

  @override
  String get setupSwitchMode => 'Cambia metodo di accesso';

  @override
  String get setupReset => 'Reimposta';

  @override
  String setupResetConfirmTitle(String provider) {
    return 'Reimposta $provider?';
  }

  @override
  String get setupResetConfirmBody =>
      'Cancella i dettagli di accesso salvati e reimposta questa sorgente.';

  @override
  String setupResetDone(String provider) {
    return '$provider reimposta';
  }

  @override
  String setupQuickStartDone(String provider) {
    return '$provider è pronto';
  }

  @override
  String get setupThirdPartyBadge => 'Di terze parti';

  @override
  String get setupEmpty =>
      'Nessuna sorgente può essere configurata al momento.';

  @override
  String setupLoadFailed(String error) {
    return 'Impossibile caricare la configurazione sorgente: $error';
  }

  @override
  String setupStepRunning(String action) {
    return 'In esecuzione $action…';
  }

  @override
  String get setupStepRun => 'Esegui';

  @override
  String get setupFieldRequired => 'Questo campo è obbligatorio.';

  @override
  String get setupFieldInvalidPattern =>
      'Il valore non corrisponde al formato richiesto.';

  @override
  String get setupFieldHelpLink => 'Link di aiuto';

  @override
  String get setupCopy => 'Copia';

  @override
  String get setupCopied => 'Copiato';

  @override
  String get setupCopyUrl => 'Copia URL';

  @override
  String get setupOpenWebSignIn => 'Apri accesso';

  @override
  String get setupWebLoginCancelled =>
      'L\'accesso è stato annullato. Puoi riprovare in qualsiasi momento.';

  @override
  String get setupWebLoginUnavailable =>
      'Il login tramite WebView in-app non è disponibile su questo host. Copia l\'URL per completare esternamente, quindi continua.';

  @override
  String get setupDeviceCodeLabel => 'Codice di verifica';

  @override
  String setupDeviceExpiresIn(int seconds) {
    return 'Scade in ${seconds}s';
  }

  @override
  String setupDevicePollInterval(int seconds) {
    return 'Controlla ogni ${seconds}s';
  }

  @override
  String get setupHostCapabilityOptional => 'Opzionale';

  @override
  String get setupHostCapabilityCheck => 'Controlla questo dispositivo';

  @override
  String get setupHostCapabilityGranted => 'Disponibile su questo dispositivo';

  @override
  String get setupHostCapabilityMissing =>
      'Non disponibile su questo dispositivo';

  @override
  String get setupChoiceRequired => 'Seleziona un\'opzione per continuare.';

  @override
  String get setupRetry => 'Riprova';

  @override
  String setupUseFallback(String mode) {
    return 'Passa a $mode';
  }

  @override
  String get setupDone => 'Fatto';

  @override
  String get setupClose => 'Chiudi';

  @override
  String get setupPreferences => 'Preferenze';

  @override
  String get setupCapabilities => 'Capacità';

  @override
  String get setupActiveMode => 'Metodo di accesso corrente';

  @override
  String setupErrorCode(String code) {
    return 'Codice errore: $code';
  }

  @override
  String get setupStoredSecretsNotice =>
      'Le password e le chiavi di accesso vanno direttamente nello storage sicuro su questo dispositivo e non vengono mai scritte nei file di impostazioni in chiaro.';

  @override
  String get setupRefresh => 'Aggiorna';

  @override
  String get logsEmptyBody =>
      'L\'attività di controlli aggiornamenti, download e sincronizzazioni appare qui.';

  @override
  String get logsUnavailable =>
      'I registri delle attività non sono disponibili su questa connessione.';

  @override
  String get logsRefresh => 'Ricarica registri';

  @override
  String get logsTail => 'Carica nuovi log';

  @override
  String get logsCopy => 'Copia log';

  @override
  String get logsClear => 'Cancella log';

  @override
  String get logsClearConfirmTitle => 'Cancella log?';

  @override
  String get logsClearConfirmBody =>
      'Questo rimuove tutti i messaggi di log memorizzati in memoria.';

  @override
  String get logsCancel => 'Annulla';

  @override
  String logsCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messaggi di log',
      one: '1 messaggio di log',
    );
    return 'Cancellato $_temp0';
  }

  @override
  String logsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messaggi di log',
      one: '1 messaggio di log',
    );
    return 'Copiato $_temp0';
  }

  @override
  String get logsLevelAll => 'Tutte';

  @override
  String get logsLevelInfo => 'Info e superiori';

  @override
  String get logsLevelWarn => 'Avvisi ed errori';

  @override
  String get logsLevelError => 'Solo errori';

  @override
  String get logsSearchHint => 'Filtra per destinazione, messaggio o campi';

  @override
  String logsStats(int buffered, int capacity) {
    return '$buffered di $capacity in memoria tampone';
  }

  @override
  String logsDropped(int count) {
    return '$count scartati dall\'ultimo controllo';
  }

  @override
  String get logsLoadFailed => 'Impossibile caricare i log';

  @override
  String get logsRetry => 'Riprova';

  @override
  String get logsNoMatch => 'Nessun log corrisponde ai filtri attuali';

  @override
  String get filterMagisk => 'Magisk';

  @override
  String get magiskTrackedHeader => 'Moduli Magisk monitorati';

  @override
  String get magiskInstalledHeader => 'Moduli installati non monitorati';

  @override
  String get magiskNoTracked => 'Nessun modulo Magisk monitorato.';

  @override
  String get magiskRefresh => 'Aggiorna moduli installati';

  @override
  String get magiskUnavailableTitle => 'Moduli installati non disponibili';

  @override
  String get magiskUnavailableBody =>
      'I moduli installati Magisk/KernelSU/APatch possono essere elencati solo su un dispositivo Android con root con un gestore di moduli. I moduli Magisk monitorati vengono comunque mostrati sopra.';

  @override
  String get magiskInstalledEmpty => 'Nessun modulo Magisk è installato.';

  @override
  String get magiskAllInstalledTracked =>
      'Ogni modulo installato è già monitorato.';

  @override
  String get magiskInstalledOnDevice => 'Installato';

  @override
  String get magiskEnabled => 'Abilitato';

  @override
  String get magiskDisabled => 'Disabilitato';

  @override
  String get magiskPendingReboot => 'In attesa di riavvio';

  @override
  String get magiskRemoveMarked => 'Segnata per la rimozione';

  @override
  String get magiskNotTracked => 'Non tracciata';

  @override
  String get trackingOptionsTitle => 'Preferenze di aggiornamento';

  @override
  String get trackingUnavailable =>
      'Le preferenze di aggiornamento non sono disponibili su questa connessione.';

  @override
  String get trackingLoadFailed =>
      'Impossibile caricare le preferenze di aggiornamento';

  @override
  String get trackingNotTracked =>
      'Questa app non è tracciata, quindi non ha preferenze di aggiornamento.';

  @override
  String trackingSaveFailed(String error) {
    return 'Impossibile salvare: $error';
  }

  @override
  String get trackingPinTitle => 'Imposta manualmente la versione corrente';

  @override
  String get trackingPinBody =>
      'Se UpgradeAll non riesce a leggere correttamente la versione installata di questa app, inserisci la versione che possiedi attualmente. UpgradeAll la confronterà durante la ricerca degli aggiornamenti. Questo non blocca gli aggiornamenti.';

  @override
  String get trackingPinLabel => 'Versione corrente';

  @override
  String get trackingPinSet => 'Salva versione';

  @override
  String get trackingPinClear => 'Usa la versione rilevata';

  @override
  String get trackingPinInvalid => 'Inserisci una versione senza spazi.';

  @override
  String get trackingEntryMissing =>
      'Impossibile trovare dove questa app è tracciata.';

  @override
  String get trackingBetaTitle => 'Includi versioni beta';

  @override
  String get trackingBetaBody =>
      'Offri anche versioni beta di questa app come aggiornamenti.';

  @override
  String get trackingPrereleaseTitle => 'Includi versioni preview';

  @override
  String get trackingPrereleaseBody =>
      'Offri anche versioni di anteprima (pre-release) di questa app. Le versioni beta e di anteprima sono scelte separatamente.';

  @override
  String get trackingMaskTitle => 'Ignora aggiornamenti per questa app';

  @override
  String get trackingMaskBody =>
      'Interrompi offerta di aggiornamenti per questa app. Puoi riattivarlo in qualsiasi momento.';

  @override
  String get trackingMaskInherited =>
      'Gli aggiornamenti per questa app sono ignorati a causa di una regola generale. Cambiala nell\'editor di testo.';

  @override
  String get trackingTagsLabel => 'Tag';

  @override
  String get trackingTagsHelp => 'Separa i tag con le virgole.';

  @override
  String get trackingNoteLabel => 'Nota';

  @override
  String get trackingSaveTagsNotes => 'Salva tag e nota';

  @override
  String get trackingOpenInEditor => 'Apri nell\'editor di testo';

  @override
  String trackingAdvancedFile(String path) {
    return 'Le impostazioni per $path sono state personalizzate manualmente';
  }

  @override
  String get trackingAdvancedBody =>
      'I controlli semplici sono nascosti per le impostazioni modificate a mano. Modificali nell\'editor di testo.';

  @override
  String get discoverTitle => 'Scopri app';

  @override
  String get discoverReload => 'Ricarica';

  @override
  String get discoverSearchHint => 'Cerca app dalle tue fonti';

  @override
  String get discoverCategoryCoolapk => 'CoolApk';

  @override
  String get discoverTrack => 'Segui';

  @override
  String get discoverUntrack => 'Non seguire';

  @override
  String get discoverTrackedBadge => 'Seguito';

  @override
  String discoverTracked(String name) {
    return 'Ora seguendo $name';
  }

  @override
  String discoverUntracked(String name) {
    return 'Interrotto seguendo $name';
  }

  @override
  String discoverResultCount(int visible, int total) {
    return '$visible di $total app';
  }

  @override
  String get discoverNoMatches => 'Nessuna app corrisponde';

  @override
  String get discoverEmptyTitle => 'Nessuna app dalle tue fonti ancora';

  @override
  String get discoverEmptyBody =>
      'Aggiungi e sincronizza la fonte ufficiale delle app per sfogliare le sue app.';

  @override
  String get discoverEmptyConfiguredBody =>
      'La fonte ufficiale è stata impostata, ma non sono state trovate app. Sincronizzala, poi ricarica.';

  @override
  String get discoverUnavailableTitle => 'Impossibile sfogliare le fonti';

  @override
  String get discoverUnavailableBody =>
      'Questa connessione non può elencare le app dalle tue fonti.';

  @override
  String get discoverLoadFailed =>
      'Impossibile caricare le app dalle tue fonti';

  @override
  String get discoverOfficialTitle => 'Fonte app ufficiale';

  @override
  String get discoverOfficialBody =>
      'Aggiungi la fonte ufficiale dell\'app UpgradeAll (DUpdateSystem/UpgradeAll-rules) e sincronizzala.';

  @override
  String get discoverOfficialConfigured => 'Aggiunto';

  @override
  String get discoverOfficialAdd => 'Aggiungi & sincronizza';

  @override
  String get discoverOfficialSync => 'Sincronizza';

  @override
  String discoverOfficialAdded(String alias) {
    return 'Aggiunto e sincronizzato $alias';
  }

  @override
  String discoverOfficialSynced(String alias) {
    return 'Sincronizzato $alias';
  }

  @override
  String discoverOfficialSyncFailed(String alias, String error) {
    return 'Sincronizzazione di $alias fallita: $error';
  }

  @override
  String get discoverRepoSynced => 'sincronizzato';

  @override
  String get discoverRepoNotSynced => 'non sincronizzato';

  @override
  String discoverRepoBranch(String branch) {
    return 'ramo $branch';
  }

  @override
  String discoverRepoBranchMismatch(String actual, String expected) {
    return 'Questa fonte è attiva $actual, ma è impostata per seguire $expected. Sincronizza per cambiare.';
  }

  @override
  String discoverRepoPackageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count app',
      one: '1 app',
    );
    return '$_temp0';
  }

  @override
  String discoverInvalidPackages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Impossibile leggere $count app',
      one: 'Impossibile leggere 1 app',
    );
    return '$_temp0';
  }

  @override
  String get authorizePermission => 'Autorizza';

  @override
  String get permissionNameNetwork => 'Accesso alla rete';

  @override
  String permissionNameNetworkHost(String host) {
    return 'Accesso alla rete a $host';
  }

  @override
  String permissionNameSource(String source) {
    return 'Usare la fonte $source';
  }

  @override
  String permissionNameBridge(String bridge) {
    return 'Uso del $bridge bridge';
  }

  @override
  String permissionNameOther(String id) {
    return 'Permesso $id';
  }

  @override
  String get permissionRequiredNetwork =>
      'È richiesto il permesso di accesso alla rete';

  @override
  String permissionRequiredNamed(String names) {
    return 'Permesso richiesto: $names';
  }

  @override
  String get permissionRequiredGeneric => 'Permesso richiesto';

  @override
  String permissionRequiredTapToAuthorize(String summary) {
    return '$summary. Tocca Autorizza per esaminarlo e concederlo.';
  }

  @override
  String get permissionRequiredDetailBody =>
      'Questo pacchetto non può essere controllato fino a quando non concedi il permesso mancante. Nulla è concesso finché non confermi.';

  @override
  String get authorizeAttention => 'Autorizza';

  @override
  String get summaryNeedsIntervention => 'Azione richiesta';

  @override
  String summaryNeedsAttentionBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pacchetti necessitano attenzione',
      one: '1 pacchetto necessita attenzione',
    );
    return '$_temp0';
  }

  @override
  String get autogenPasteUrlQuickFill => 'Incolla URL per compilazione rapida';

  @override
  String get autogenSupportedSources => 'Aggiungi da';

  @override
  String get autogenGithubSource => 'Progetto GitHub';

  @override
  String get autogenGitlabSource => 'Progetto GitLab';

  @override
  String get autogenCodebergSource => 'Progetto Codeberg';

  @override
  String get autogenGiteaSource => 'Progetto Gitea / Forgejo';

  @override
  String get autogenGitSource => 'Repository Git (tag / .zip)';

  @override
  String get autogenGitSourceBody =>
      'Segui i tag del repository Git remoto e scarica il codice sorgente come archivio .zip';

  @override
  String get autogenGiteaHost => 'Host Gitea / Forgejo';

  @override
  String get autogenGitRemoteUrl => 'URL del repository Git remoto';

  @override
  String get autogenGitRemoteUrlHelp =>
      'Supporta https://, http://, git://, ssh:// e git@host:owner/repo.git';

  @override
  String get autogenGitSourceIdOptional =>
      'ID della sorgente per associare la chiave SSH (facoltativo)';

  @override
  String get autogenGitIsolatedSshKeys =>
      'Usa solo chiavi SSH isolate per questa sorgente';

  @override
  String autogenForgeSourceBody(String forge) {
    return 'Traccia un\'app Android pubblicata in $forge rilasci';
  }

  @override
  String get autogenInstalledSourceTitle => 'App su questo dispositivo';

  @override
  String get autogenInstalledSourceBody =>
      'Trova app installate che UpgradeAll può mantenere aggiornate, comprese le app provenienti da F-Droid';

  @override
  String get autogenUrlLabel => 'URL del progetto';

  @override
  String get autogenUrlNotMatched =>
      'Questo URL non corrisponde a un progetto GitHub o GitLab';

  @override
  String autogenForgeFormDescription(String forge) {
    return 'Inserisci il $forge progetto e il nome del pacchetto Android della sua app.';
  }

  @override
  String get autogenPickInstalledApp => 'Scegli un\'app installata';

  @override
  String get autogenSearchInstalledApps => 'Cerca per nome app o pacchetto';

  @override
  String get autogenIncludeSystemApps => 'Includi app di sistema';

  @override
  String get autogenNoInstalledApps =>
      'Nessuna app installata disponibile. Puoi digitare manualmente il nome del pacchetto.';

  @override
  String autogenOwnerLabel(String forge) {
    return '$forge proprietario';
  }

  @override
  String autogenRepositoryLabel(String forge) {
    return '$forge repository';
  }

  @override
  String get autogenCheckRepository => 'Controlla';

  @override
  String get autogenRepoChecking => 'Controllo in corso…';

  @override
  String get autogenRepoExists => 'Il repository esiste';

  @override
  String get autogenRepoNotFound => 'Repository non trovato';

  @override
  String get autogenRepoCheckNeedsInput =>
      'Inserisci prima il proprietario e il repository';

  @override
  String get autogenRepoCheckFailed => 'Impossibile controllare il repository';

  @override
  String get autogenGitlabHost =>
      'Host GitLab (opzionale, per host self-hosted)';

  @override
  String get autogenDisplayNameOptional => 'Nome da visualizzare (opzionale)';

  @override
  String get autogenPreview => 'Anteprima';

  @override
  String get autogenInputIncomplete =>
      'Inserisci il proprietario, il repository e il nome del pacchetto Android.';

  @override
  String autogenPreviewSummary(int candidates, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      candidates,
      locale: localeName,
      other: '$candidates app da aggiungere',
      one: '1 app da aggiungere',
      zero: 'Nessuna nuova app da aggiungere',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: ' · $skipped non aggiunto',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get backgroundLoading =>
      'Caricamento impostazioni del controllo in background…';

  @override
  String get backgroundAndroidOnly =>
      'Controlli in background periodici e notifiche sono disponibili su Android.';

  @override
  String get backgroundInterval => 'Intervallo di controllo';

  @override
  String backgroundEveryHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Ogni $hours ore',
      one: 'Ogni ora',
    );
    return '$_temp0';
  }

  @override
  String get backgroundWifiOnly => 'Solo Wi-Fi';

  @override
  String get backgroundWifiOnlyBody =>
      'Esegui i controlli in background solo su reti senza limiti.';

  @override
  String get backgroundChargingOnly => 'Solo durante la ricarica';

  @override
  String get backgroundNotify => 'Notifica sugli aggiornamenti';

  @override
  String get backgroundNotifyBody =>
      'Mostra una notifica quando un controllo in background trova aggiornamenti.';

  @override
  String get backgroundNotifications => 'Notifiche';

  @override
  String get backgroundNotificationsAllowed => 'Consentite';

  @override
  String get backgroundNotificationsBlocked => 'Bloccate';

  @override
  String get backgroundNotificationsAllowedBody =>
      'UpgradeAll può mostrare notifiche di aggiornamento e download.';

  @override
  String get backgroundNotificationsBlockedBody =>
      'Le notifiche sono bloccate. I controlli in background continuano a funzionare, ma non viene mostrata alcuna notifica.';

  @override
  String get backgroundAllow => 'Consenti';

  @override
  String get backgroundWaiting => 'Attendere…';

  @override
  String get backgroundRunNow => 'Controlla ora';

  @override
  String get backgroundRunNowBody =>
      'Esegui un controllo aggiornamenti singolo in background.';

  @override
  String get backgroundRunScheduled =>
      'Controllo in background programmato. I risultati appariranno come notifica.';

  @override
  String get backgroundRunUnavailable =>
      'I controlli in background non sono disponibili su questa piattaforma.';

  @override
  String backgroundLastCheck(int updates, int checked) {
    String _temp0 = intl.Intl.pluralLogic(
      updates,
      locale: localeName,
      other: 'Ultimo controllo: $updates aggiornamenti',
      one: 'Ultimo controllo: 1 aggiornamento',
      zero: 'Ultimo controllo: nessun aggiornamento',
    );
    String _temp1 = intl.Intl.pluralLogic(
      checked,
      locale: localeName,
      other: '$checked app',
      one: '1 app',
    );
    return '$_temp0 in $_temp1';
  }

  @override
  String backgroundLastCheckFailed(String error) {
    return 'Ultimo controllo fallito: $error';
  }

  @override
  String get installMethodTitle => 'Come installare le app';

  @override
  String get installMethodSystem => 'Installatore di sistema';

  @override
  String get installMethodShizuku => 'Shizuku';

  @override
  String get installMethodRoot => 'Root';

  @override
  String get installMethodSystemBody =>
      'Android ti chiede di confermare ogni installazione.';

  @override
  String get installMethodShizukuBody =>
      'Installa senza toccare conferma, usando l\'app Shizuku. Non serve root.';

  @override
  String get installMethodRootBody =>
      'Installa silenziosamente utilizzando i permessi di root.';

  @override
  String get installShizukuNotReady =>
      'Shizuku è selezionato, ma non è ancora pronto.';

  @override
  String installShizukuNotReadyDetail(String detail) {
    return 'Shizuku è selezionato, ma non è ancora pronto: $detail';
  }

  @override
  String get installRootNotReady =>
      'Root è selezionato, ma l\'accesso root non è disponibile. Le installazioni falliranno finché l\'accesso root non sarà concesso.';

  @override
  String get installShizukuTitle => 'Shizuku';

  @override
  String get installRootTitle => 'Accesso root';

  @override
  String get installShizukuUnavailable =>
      'Lo stato di Shizuku non è disponibile su questa piattaforma.';

  @override
  String get installGrant => 'Concedi';

  @override
  String get statusReady => 'Pronto';

  @override
  String get statusPermissionRequired => 'Permesso necessario';

  @override
  String get statusPermissionDenied => 'Permesso negato';

  @override
  String get statusNotRunning => 'Non in esecuzione';

  @override
  String get statusAvailableLabel => 'Disponibile';

  @override
  String get statusUnavailableLabel => 'Non disponibile';

  @override
  String get shizukuReady => 'Shizuku è pronto.';

  @override
  String get shizukuReadyRoot => 'Shizuku è pronto (in esecuzione con root).';

  @override
  String get shizukuPermissionDenied =>
      'Il permesso di Shizuku è stato negato. Consenti UpgradeAll nell\'app Shizuku.';

  @override
  String get shizukuPermissionRequired =>
      'Shizuku è in esecuzione. Concedi il permesso a UpgradeAll per installare con Shizuku.';

  @override
  String get shizukuNotRunning =>
      'Shizuku è installato ma non in esecuzione. Avvia Shizuku e riprova.';

  @override
  String get shizukuNotInstalled => 'Shizuku non è installato.';

  @override
  String get installAutoDelete =>
      'Elimina il file scaricato dopo l\'installazione';

  @override
  String get installAutoDeleteBody =>
      'Vengono rimossi solo i file di installazione scaricati salvati da UpgradeAll nella propria cache di download, e solo dopo un\'installazione riuscita.';

  @override
  String get deviceEdit => 'Modifica dispositivo';

  @override
  String get deviceEditAction => 'Modifica';

  @override
  String get deviceViewPackages => 'Visualizza app';

  @override
  String get deviceAddressHelp =>
      'Inserisci host:porta, tcp://host:porta o http(s)://host:porta';

  @override
  String get deviceTokenLabel => 'Password di accesso (opzionale)';

  @override
  String get deviceTokenHelp =>
      'Necessaria solo se l\'altro dispositivo richiede una password. Memorizzata in modo sicuro su questo dispositivo.';

  @override
  String get deviceTestConnection => 'Test connessione';

  @override
  String get deviceInvalidAddress =>
      'Inserisci un indirizzo dispositivo valido, ad esempio tcp://192.168.1.20:7420.';

  @override
  String get deviceNameRequired => 'Inserisci un nome dispositivo.';

  @override
  String deviceConnectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count app monitorate',
      one: '1 app monitorata',
      zero: 'nessuna app monitorata',
    );
    return 'Connesso: $_temp0.';
  }

  @override
  String get discoverBrowse => 'Sfoglia app dalle sorgenti';

  @override
  String get discoverBrowseBody =>
      'Trova app nelle sorgenti che hai aggiunto e monitorale.';

  @override
  String get setupPermissionsGranted => 'Permessi concessi';

  @override
  String setupPermissionsPending(int count) {
    return '$count permessi in sospeso';
  }

  @override
  String deviceConnectedCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count app monitorate',
      one: '1 app monitorata',
      zero: 'nessuna app monitorata',
    );
    return 'Connesso · $_temp0';
  }

  @override
  String deviceUnreachable(String reason) {
    return 'Connessione non riuscita: $reason';
  }

  @override
  String deviceUnreachableShort(String reason) {
    return 'Connessione non riuscita · $reason';
  }

  @override
  String get deviceUnknownError => 'errore sconosciuto';

  @override
  String get deviceInvalidEndpointStatus => 'Indirizzo dispositivo non valido.';

  @override
  String get deviceNotTested => 'Non ancora testato.';

  @override
  String get deviceNoPackages =>
      'Nessuna app monitorata su questo dispositivo.';

  @override
  String get close => 'Chiudi';

  @override
  String get save => 'Salva';

  @override
  String get backupLocalSection => 'Backup su file';

  @override
  String get backupLocalBody =>
      'Salva le tue impostazioni, le sorgenti, gli script personalizzati e le app monitorate. Password, chiavi di accesso e altri segreti sono conservati in modo sicuro su questo dispositivo e sono esclusi dai backup per la tua sicurezza.';

  @override
  String get backupExport => 'Esporta backup';

  @override
  String get backupRestoreFile => 'Ripristina da file';

  @override
  String get backupNeedsService =>
      'Il backup non è disponibile perché il servizio UpgradeAll non è connesso.';

  @override
  String get restoreNeedsService =>
      'Il ripristino non è disponibile perché il servizio UpgradeAll non è connesso.';

  @override
  String get backupNothingToSave =>
      'Non c\'è ancora niente da eseguire il backup.';

  @override
  String backupReadFailed(String error) {
    return 'Impossibile leggere le tue impostazioni: $error';
  }

  @override
  String get backupExportCancelled => 'Esportazione annullata.';

  @override
  String get backupExportFailed => 'Esportazione fallita.';

  @override
  String backupTextTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file',
      one: '1 file',
    );
    return 'Backup ($_temp0)';
  }

  @override
  String get backupTextNote =>
      'Scegliere un file è disponibile solo su Android. Copia questo testo di backup e salvalo in un luogo sicuro.';

  @override
  String get backupPasteTitle => 'Incolla backup';

  @override
  String get backupPasteHint =>
      'Incolla il contenuto di un file di backup di UpgradeAll';

  @override
  String get continueAction => 'Continua';

  @override
  String get restoreCancelled => 'Ripristino annullato.';

  @override
  String get restoreOpenFailed => 'Impossibile aprire il file di backup.';

  @override
  String get restoreConfirmTitle => 'Ripristinare il backup?';

  @override
  String restoreConfirmBody(String source, int count, String created) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file',
      one: '1 file',
    );
    return '$source contiene $_temp0$created.\n\nIl ripristino sostituisce le impostazioni corrispondenti su questo dispositivo. Le impostazioni non presenti nel backup vengono mantenute.';
  }

  @override
  String restoreCreatedAt(String date) {
    return ' (creato $date)';
  }

  @override
  String get restoreAction => 'Ripristina';

  @override
  String get restoreSourceFile => 'Il backup';

  @override
  String restoreSourceWebdav(String name) {
    return 'Il backup WebDAV $name';
  }

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file',
      one: '1 file',
    );
    return 'Ripristinato $_temp0.';
  }

  @override
  String restorePartial(int restored, int failed, String details) {
    String _temp0 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored file',
      one: '1 file',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed fallito',
      one: '1 fallito',
    );
    return 'Ripristinato $_temp0, $_temp1: $details';
  }

  @override
  String get backupInvalidEmpty => 'Il file è vuoto.';

  @override
  String get backupInvalidTooLarge => 'Il file di backup è troppo grande.';

  @override
  String get backupInvalidJson =>
      'Questo non è un backup valido di UpgradeAll (il file è danneggiato o non è un backup).';

  @override
  String get backupInvalidFormat =>
      'Questo non è un backup valido di UpgradeAll.';

  @override
  String get backupInvalidNotBackup =>
      'Questo file non è un backup di UpgradeAll.';

  @override
  String backupInvalidVersion(String version) {
    return 'Questo backup è stato creato da una versione più recente di UpgradeAll (versione $version). Aggiorna UpgradeAll e riprova.';
  }

  @override
  String get backupInvalidNoFiles =>
      'Il backup non contiene l\'elenco dei file.';

  @override
  String get backupInvalidBadEntry =>
      'Il backup contiene contenuto danneggiato.';

  @override
  String get backupInvalidEntryFields =>
      'Il backup contiene una parte senza percorso o contenuto.';

  @override
  String backupInvalidPath(String path) {
    return 'Il backup contiene un file che non appartiene alle impostazioni di UpgradeAll: $path';
  }

  @override
  String backupInvalidDuplicate(String path) {
    return 'Il backup elenca $path due volte.';
  }

  @override
  String get backupInvalidEmptyFiles => 'Il backup non contiene file.';

  @override
  String get webdavSection => 'WebDAV (archiviazione online)';

  @override
  String get webdavUnavailable =>
      'Il backup WebDAV è disponibile solo nell\'app Android.';

  @override
  String get webdavUrl => 'Indirizzo del server';

  @override
  String get webdavPath => 'Cartella sul server (opzionale)';

  @override
  String get webdavFilename => 'Nome del file di backup';

  @override
  String get webdavUsername => 'Nome utente (opzionale)';

  @override
  String get webdavPassword => 'Password (opzionale)';

  @override
  String get webdavPasswordStored =>
      'Una password è salvata in modo sicuro su questo dispositivo. Lascia vuoto per mantenerla.';

  @override
  String get webdavPasswordNotStored =>
      'Salvato in modo sicuro su questo dispositivo.';

  @override
  String get webdavRemovePassword => 'Rimuovi la password salvata';

  @override
  String get webdavUpload => 'Esegui il backup su WebDAV';

  @override
  String get webdavRestore => 'Ripristina da WebDAV';

  @override
  String get webdavList => 'Mostra backup';

  @override
  String get webdavSaved => 'Impostazioni WebDAV salvate.';

  @override
  String get webdavPasswordRemoved => 'Password WebDAV salvata rimossa.';

  @override
  String get webdavConnected => 'Connesso al server WebDAV.';

  @override
  String get webdavConnectFailed => 'Impossibile connettersi al server WebDAV.';

  @override
  String webdavUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file',
      one: '1 file',
    );
    return 'Backup caricato ($_temp0).';
  }

  @override
  String get webdavUploadFailed => 'Caricamento WebDAV fallito.';

  @override
  String get webdavDownloadFailed =>
      'Impossibile scaricare il backup da WebDAV.';

  @override
  String get webdavListFailed => 'Impossibile elencare i backup WebDAV.';

  @override
  String get webdavNoBackups => 'Nessun backup trovato nella cartella WebDAV.';

  @override
  String webdavFoundBackups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count backup trovati. Tocca uno per ripristinarlo.',
      one: '1 backup trovato. Toccalo per ripristinarlo.',
    );
    return '$_temp0';
  }

  @override
  String get configFileMakeConf => 'Impostazioni generali di aggiornamento';

  @override
  String get configFileMakeConfBody =>
      'Aggiorna canali, opzioni extra, mirror e proxy';

  @override
  String get configFileMakeGlobals => 'Impostazioni predefinite';

  @override
  String get configFileMakeGlobalsBody =>
      'Predefiniti integrati utilizzati quando non hai modificato un\'impostazione';

  @override
  String get configFileMakeDefaults => 'Impostazioni predefinite';

  @override
  String get configFileMakeDefaultsBody =>
      'Predefiniti forniti dalle impostazioni predefinite selezionate';

  @override
  String get configFileEnv => 'Impostazioni dell\'ambiente';

  @override
  String get configFileEnvBody =>
      'Impostazioni extra passate a download e script';

  @override
  String get configFileBashrc => 'Installa script';

  @override
  String get configFileBashrcBody =>
      'Script che vengono eseguiti mentre un\'app viene preparata o installata';

  @override
  String get configFileEnvHook => 'Script ambientali per app';

  @override
  String get configFileEnvHookBody =>
      'Script che modificano le impostazioni per app specifiche';

  @override
  String get configFilePostsync => 'Script post-sincronizzazione';

  @override
  String get configFilePostsyncBody =>
      'Script che vengono eseguiti dopo che le sorgenti sono state sincronizzate';

  @override
  String get configFileRepoPostsync =>
      'Script post-sincronizzazione specifici per sorgente';

  @override
  String get configFileRepoPostsyncBody =>
      'Script che una sorgente esegue dopo essere stata sincronizzata';

  @override
  String get configFilePatch => 'Patch';

  @override
  String get configFilePatchBody =>
      'Modifiche personalizzate applicate alle app prima dell\'installazione';

  @override
  String get configFilePackageMask => 'App ignorate';

  @override
  String get configFilePackageMaskBody =>
      'App e versioni che vengono saltate durante il controllo degli aggiornamenti';

  @override
  String get configFilePackageUnmask => 'App non più ignorate';

  @override
  String get configFilePackageUnmaskBody =>
      'App che dovrebbero ricevere aggiornamenti di nuovo anche se una regola generale le ignora';

  @override
  String get configFileAcceptKeywords =>
      'Canali di aggiornamento per singola app';

  @override
  String get configFileAcceptKeywordsBody =>
      'Quali canali di rilascio ogni app accetta, come le versioni beta';

  @override
  String get configFilePackageUse => 'Opzioni per singola app';

  @override
  String get configFilePackageUseBody =>
      'Opzioni che si applicano solo ad app specifiche';

  @override
  String get configFilePackageEnv => 'Impostazioni per singola app';

  @override
  String get configFilePackageEnvBody =>
      'File di impostazioni utilizzati solo per app specifiche';

  @override
  String get configFilePackageLicense => 'Licenze per singola app';

  @override
  String get configFilePackageLicenseBody =>
      'Quali licenze sono accettate per app specifiche';

  @override
  String get configFileMirrors => 'Mirror di download';

  @override
  String get configFileMirrorsBody => 'Server di download alternativi';

  @override
  String get configFileWorldBody => 'Le app che UpgradeAll mantiene aggiornate';

  @override
  String get configFileWorldSetsBody => 'Gruppi di app monitorate';

  @override
  String configFileSet(String name) {
    return 'Gruppo di app: $name';
  }

  @override
  String get configFileSetBody => 'App in questo gruppo';

  @override
  String get configFileReposConf => 'Fonti delle app';

  @override
  String get configFileReposConfBody =>
      'Da dove vengono scaricate le liste di app';

  @override
  String get configFilePermissions => 'Permessi delle fonti';

  @override
  String get configFilePermissionsBody =>
      'Quali permessi hai consentito per fonti e script';

  @override
  String get configFileOther => 'Altro file di impostazioni';

  @override
  String get configKeywordStable => 'Versioni stabili';

  @override
  String get configKeywordBeta => 'Versioni beta';

  @override
  String get configKeywordPrerelease => 'Versioni anteprima';

  @override
  String get configKeywordAll => 'Tutti i canali';

  @override
  String get configFeatureUserpriv => 'Esegui build con permessi limitati';

  @override
  String get configFeatureTest => 'Esegui test dell\'app durante la build';

  @override
  String get configFeatureUnknownWarn => 'Avvisa sulle opzioni sconosciute';

  @override
  String get hookPhasePkgPretend => 'Prima di controllare un\'installazione';

  @override
  String get hookPhasePkgSetup => 'Prima di preparare un\'installazione';

  @override
  String get hookPhasePkgNofetch => 'Quando manca un download';

  @override
  String get hookPhaseSrcUnpack => 'Durante l\'estrazione';

  @override
  String get hookPhaseSrcPrepare => 'Durante la preparazione dei file';

  @override
  String get hookPhaseSrcInstall => 'Durante l\'installazione dei file';

  @override
  String get hookPhasePkgPreinst => 'Subito prima dell\'installazione';

  @override
  String get hookPhasePkgPostinst => 'Subito dopo l\'installazione';

  @override
  String get hookPhasePostsync => 'Dopo la sincronizzazione delle fonti';

  @override
  String get hookPhaseRepoPostsync => 'Dopo la sincronizzazione di una fonte';

  @override
  String hookErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errori',
      one: '1 errore',
    );
    return '$_temp0';
  }

  @override
  String get diagSeverityError => 'Errore';

  @override
  String get diagSeverityWarning => 'Avviso';

  @override
  String get diagSeverityInfo => 'Info';

  @override
  String diagPosition(int line, int column) {
    return 'Linea $line, colonna $column';
  }

  @override
  String get configMessageUnknown =>
      'UpgradeAll ha segnalato un problema con questo file.';

  @override
  String get cfgMsgConfigAcceptKeywordsDescription =>
      'Quali canali di rilascio accettare, come versioni stabili, beta o anteprima.';

  @override
  String get cfgMsgConfigAcceptLicenseDescription =>
      'Quali licenze sono accettate.';

  @override
  String get cfgMsgConfigDistdirDescription =>
      'Cartella in cui vengono memorizzati i file scaricati.';

  @override
  String get cfgMsgConfigEmergeDefaultOptsDescription =>
      'Opzioni predefinite utilizzate durante l\'installazione.';

  @override
  String get cfgMsgConfigFeaturesDescription =>
      'Opzioni extra che modificano il modo in cui le installazioni e le compilazioni vengono eseguite.';

  @override
  String get cfgMsgConfigFeaturesTestDescription =>
      'Eseguire i test dell\'app durante la compilazione.';

  @override
  String get cfgMsgConfigFeaturesUnknownFeaturesWarnDescription =>
      'Avvisa quando un\'opzione non è riconosciuta.';

  @override
  String get cfgMsgConfigFeaturesUserprivDescription =>
      'Eseguire le compilazioni con permessi limitati per sicurezza.';

  @override
  String get cfgMsgConfigGentooMirrorsDescription =>
      'Server alternativi utilizzati per i download.';

  @override
  String get cfgMsgConfigMakeoptsDescription =>
      'Quanti job possono essere eseguiti contemporaneamente.';

  @override
  String get cfgMsgConfigNotesDescription =>
      'Una nota personale allegata a un\'app monitorata.';

  @override
  String get cfgMsgConfigPortageLogdirDescription =>
      'Cartella in cui vengono memorizzati i log di compilazione.';

  @override
  String get cfgMsgConfigPortageTmpdirDescription =>
      'Cartella utilizzata per i file temporanei durante la compilazione.';

  @override
  String get cfgMsgConfigReposConfPriorityDescription =>
      'Quando le fonti si sovrappongono, vince quella con la priorità più alta.';

  @override
  String get cfgMsgConfigReposConfSyncHooksOnlyOnChangeDescription =>
      'Eseguire gli script post-sincronizzazione solo quando la fonte è effettivamente cambiata.';

  @override
  String get cfgMsgConfigTagsDescription =>
      'Etichette che si applicano alle app monitorate.';

  @override
  String get cfgMsgConfigUseDescription =>
      'Funzioni facoltative da attivare o disattivare.';

  @override
  String get cfgMsgConfigUseOrderDescription =>
      'L\'ordine in cui vengono applicate le impostazioni delle funzioni.';

  @override
  String get cfgMsgHookApiEapplyUserDescription =>
      'Applica le tue patch a un\'app.';

  @override
  String get cfgMsgHookApiGetterBuiltinDescription =>
      'Funzioni di supporto integrate per gli script.';

  @override
  String get cfgMsgHookCtxAbortDescription =>
      'Interrompe l\'operazione corrente.';

  @override
  String get cfgMsgHookCtxHostHttpGetDescription =>
      'Scarica contenuti da un indirizzo web.';

  @override
  String get cfgMsgHookCtxLogDescription =>
      'Scrive un messaggio nel registro delle attività.';

  @override
  String get cfgMsgHookCtxWorkDirDescription =>
      'La cartella in cui lo script sta lavorando.';

  @override
  String get cfgMsgHookDisabledMarkerDescription =>
      'Segna un passaggio dello script come disattivato.';

  @override
  String get cfgMsgWorldPinVersionDescription =>
      'Una versione inserita manualmente per confrontarla con gli aggiornamenti.';

  @override
  String get cfgMsgConfigDownloadAutoRetryMaxAttemptsDescription =>
      'Quante volte viene ripetuto un download fallito.';

  @override
  String get cfgMsgConfigDownloadResumeDescription =>
      'Continua i download interrotti invece di ricominciare da capo.';

  @override
  String get cfgMsgConfigDownloadRetryBackoffMsDescription =>
      'Quanto tempo attendere prima di riprovare un download fallito.';

  @override
  String get cfgMsgConfigFetchcommandDescription =>
      'Comando personalizzato usato per scaricare file.';

  @override
  String get cfgMsgConfigResumecommandDescription =>
      'Comando personalizzato usato per continuare i download interrotti.';

  @override
  String get cfgMsgConfigHttpProxyDescription =>
      'Server proxy utilizzato per i download HTTP.';

  @override
  String get cfgMsgConfigHttpsProxyDescription =>
      'Server proxy utilizzato per i download HTTPS.';

  @override
  String get cfgMsgConfigMirrorsDescription =>
      'Server di download alternativi.';

  @override
  String get cfgMsgConfigPackageAcceptKeywordsDescription =>
      'Canali di rilascio accettati per app specifiche.';

  @override
  String get cfgMsgConfigPackageEnvDescription =>
      'Impostazioni utilizzate per app specifiche.';

  @override
  String get cfgMsgConfigPackageLicenseDescription =>
      'Licenze accettate per app specifiche.';

  @override
  String get cfgMsgConfigPackageMaskDescription =>
      'App e versioni ignorate durante il controllo aggiornamenti.';

  @override
  String get cfgMsgConfigPackageUnmaskDescription =>
      'App che ricevono nuovamente aggiornamenti.';

  @override
  String get cfgMsgConfigPackageUseDescription => 'Opzioni per app specifiche.';

  @override
  String get cfgMsgConfigPermissionsDescription =>
      'Permessi consentiti per fonti e script.';

  @override
  String get cfgMsgConfigReposConfDescription =>
      'Le fonti dell\'app da cui UpgradeAll scarica.';

  @override
  String get cfgMsgConfigReposConfAdvancedAttributesNote =>
      'Questa fonte utilizza impostazioni extra modificabili solo come testo.';

  @override
  String get cfgMsgConfigReposConfBooleanDescription =>
      'Un\'impostazione sì/no.';

  @override
  String get cfgMsgConfigSetsDescription =>
      'Gruppi nominati di app monitorate.';

  @override
  String get cfgMsgConfigWorldDescription =>
      'Le app che UpgradeAll mantiene aggiornate.';

  @override
  String get cfgMsgConfigWorldSetsDescription => 'Gruppi di app tracciate.';

  @override
  String get cfgMsgConfigAdvanced =>
      'Questo file è stato personalizzato a mano.';

  @override
  String get cfgMsgConfigAdvancedMember =>
      'Un file in questa cartella è stato personalizzato a mano.';

  @override
  String get cfgMsgConfigAlwaysAdvancedHook =>
      'Gli script vengono sempre modificati come testo.';

  @override
  String get cfgMsgConfigAlwaysAdvancedPatch =>
      'Le patch vengono sempre modificate come testo.';

  @override
  String get cfgMsgConfigConflict =>
      'Questo file è stato modificato altrove. Ricaricalo prima di salvare.';

  @override
  String get cfgMsgConfigFeatureUnknown => 'Questa opzione non è riconosciuta.';

  @override
  String get cfgMsgConfigFeatureUserprivForced =>
      'L\'esecuzione di build con permessi limitati è sempre attiva.';

  @override
  String get cfgMsgConfigFeaturesUserprivLocked =>
      'L\'esecuzione di build con permessi limitati è sempre attiva.';

  @override
  String get cfgMsgConfigFormatVerificationFailed =>
      'Il file non poteva essere ripulito in sicurezza, quindi non è stato modificato.';

  @override
  String get cfgMsgConfigInvalid => 'Questa impostazione non è valida.';

  @override
  String get cfgMsgConfigInvalidMakeopts =>
      'Inserisci un numero di lavori paralleli, come 4.';

  @override
  String get cfgMsgConfigInvalidParams => 'La richiesta non era valida.';

  @override
  String get cfgMsgConfigInvalidPath =>
      'Questa posizione del file non è valida.';

  @override
  String get cfgMsgConfigInvalidValueType =>
      'Questo valore ha il tipo sbagliato.';

  @override
  String get cfgMsgConfigIoError =>
      'Il file non poteva essere letto o scritto.';

  @override
  String get cfgMsgConfigLuaDisabled =>
      'Le impostazioni degli script sono disattivate.';

  @override
  String get cfgMsgConfigMakeoptsNoTruncate =>
      'Un valore superiore al massimo del cursore viene mantenuto così com\'è.';

  @override
  String get cfgMsgConfigMissingPackageEnv =>
      'Mancante un file di impostazioni utilizzato da un\'app.';

  @override
  String get cfgMsgConfigPackageEnvUnreadable =>
      'Non è stato possibile leggere un file di impostazioni utilizzato da un\'app.';

  @override
  String get cfgMsgConfigParseError =>
      'Il file contiene testo che non poteva essere compreso.';

  @override
  String get cfgMsgConfigReadonlyFile =>
      'Questo file non può essere modificato.';

  @override
  String get cfgMsgConfigReadonlyVariable =>
      'Questa impostazione non può essere modificata.';

  @override
  String get cfgMsgConfigSymlinkRejected =>
      'I collegamenti ad altri file non sono consentiti qui.';

  @override
  String get cfgMsgConfigSyntaxError =>
      'C\'è un errore di scrittura in questo file.';

  @override
  String get cfgMsgConfigTextStateInvalid =>
      'Questa lista contiene qualcosa che non poteva essere letto.';

  @override
  String get cfgMsgConfigUnexpectedAssignment =>
      'C\'è un\'impostazione imprevista qui.';

  @override
  String get cfgMsgConfigUnexpectedExpression =>
      'C\'è contenuto imprevisto qui.';

  @override
  String get cfgMsgConfigUnexpectedFileKind =>
      'Questo file non è del tipo previsto.';

  @override
  String get cfgMsgConfigUnexpectedSemicolon =>
      'C\'è un punto e virgola inatteso qui.';

  @override
  String get cfgMsgConfigUnexpectedStatement =>
      'C\'è un\'istruzione inattesa qui.';

  @override
  String get cfgMsgConfigUnexpectedTarget =>
      'Questo elemento punta a qualcosa di inatteso.';

  @override
  String get cfgMsgConfigUnknownReposConfAttribute =>
      'Questa impostazione di origine non è riconosciuta.';

  @override
  String get cfgMsgConfigUnknownVariable =>
      'Questa impostazione non è riconosciuta.';

  @override
  String get cfgMsgConfigUnsupportedPath => 'Questo file non è supportato.';

  @override
  String get diagPermissionNetwork =>
      'Questa app ha bisogno di accesso a Internet per controllare gli aggiornamenti. Consenti l\'accesso alla rete per la sua origine.';

  @override
  String get diagPermissionGeneric =>
      'Questa app richiede un permesso che non è ancora stato concesso.';

  @override
  String get diagSourceNotFound =>
      'La fonte di aggiornamento non ha trovato questa app.';

  @override
  String get diagSourceHttpError =>
      'La fonte di aggiornamento non è raggiungibile o ha restituito un errore.';

  @override
  String get diagGeneric =>
      'UpgradeAll ha notato un problema durante il controllo di questa app.';

  @override
  String get channelStable => 'Stabile';

  @override
  String get channelBeta => 'Beta';

  @override
  String get channelPrerelease => 'Anteprima';

  @override
  String get severityCritical => 'Critico';

  @override
  String get severityHigh => 'Alto';

  @override
  String get severityMedium => 'Medio';

  @override
  String get severityLow => 'Basso';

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
  String get autogenTitle => 'Aggiungi app automaticamente';

  @override
  String get autogenPreviewInstalled => 'Trova app su questo dispositivo';

  @override
  String get autogenRefreshFdroid => 'Aggiorna il catalogo F-Droid';

  @override
  String get autogenPreviewFdroid => 'Confronta con F-Droid';

  @override
  String get autogenBridgeUnavailable =>
      'Aggiungere app automaticamente non è disponibile su questa connessione.';

  @override
  String get autogenWorking => 'In lavorazione…';

  @override
  String autogenFdroidStatus(String source, int apps, int releases) {
    return 'Lista app F-Droid ($source): $apps app, $releases versioni';
  }

  @override
  String autogenCacheKey(String key) {
    return 'Catalogo salvato: $key';
  }

  @override
  String autogenScanStats(int seen, int returned, int system, int self) {
    return 'Controllato $seen app, mantenute $returned, saltate $system app di sistema e UpgradeAll stesso ($self)';
  }

  @override
  String get autogenCandidates => 'Può essere aggiunto';

  @override
  String get autogenSkipped => 'Saltato';

  @override
  String get autogenDiagnostics => 'Problemi';

  @override
  String get autogenGithubSection => 'Genera da un repository GitHub';

  @override
  String get autogenGithubOwner => 'Proprietario GitHub';

  @override
  String get autogenGithubRepo => 'Repository GitHub';

  @override
  String get autogenAndroidPackage => 'Nome pacchetto Android';

  @override
  String get autogenDisplayName => 'Nome da visualizzare (opzionale)';

  @override
  String get autogenPreviewGithub => 'Anteprima app GitHub';

  @override
  String get autogenGithubIncomplete =>
      'Compila proprietario, repository e nome pacchetto Android.';

  @override
  String get autogenFailed => 'Impossibile aggiungere app.';

  @override
  String get autogenConfirmTitle => 'Aggiungere queste app?';

  @override
  String autogenTargetRepo(String repo) {
    return 'Salvato in: $repo';
  }

  @override
  String get apply => 'Aggiungi';

  @override
  String get setupInstalledTitle => 'Configura le app installate';

  @override
  String setupPreviewUnavailable(String error) {
    return 'Impossibile caricare la lista delle app installate: $error';
  }

  @override
  String setupApplyFailed(String error) {
    return 'Impossibile salvare la selezione: $error';
  }

  @override
  String get setupInstalledFallback => 'Installato su questo dispositivo';

  @override
  String get setupTrackSelected => 'Traccia app selezionate';

  @override
  String get setupApplying => 'Salvataggio…';

  @override
  String get migrationTitle => 'Importa dalla vecchia versione';

  @override
  String get migrationFailed => 'Importazione dalla vecchia versione fallita';

  @override
  String get migrationPreparing =>
      'Preparazione del database delle vecchie app';

  @override
  String get migrationNoDatabase =>
      'Nessun dato della vecchia versione trovato';

  @override
  String get migrationAlreadyDone =>
      'La vecchia versione è già stata importata';

  @override
  String migrationImported(int count) {
    return 'Migrazione legacy importata $count record';
  }

  @override
  String migrationTrackedAfter(int count) {
    return '$count app tracciate dopo l\'importazione';
  }

  @override
  String migrationMissingDefinition(String id) {
    return 'Nessuna informazione sull\'app trovata per $id';
  }

  @override
  String get migrationStart => 'Avvia importazione';

  @override
  String get migrationRunning => 'Importazione in corso…';

  @override
  String get migrationBridgeUnavailable =>
      'L\'importazione dalla vecchia versione non è disponibile su questa connessione.';

  @override
  String get migrationReady =>
      'Porta con te le app che tracciavi in UpgradeAll 0.x.';

  @override
  String get migrationReports => 'Risultati importazione';

  @override
  String migrationReportImported(String message, int count) {
    return '$message • importato $count';
  }

  @override
  String migrationWarning(String message) {
    return 'Nota: $message';
  }

  @override
  String get taskInstallAndroidOnly =>
      'L\'installazione è disponibile solo nell\'app Android.';

  @override
  String get taskInstalling => 'Installazione in corso…';

  @override
  String get taskChooseSaveLocation => 'Scegli dove salvare…';

  @override
  String get taskOpening => 'Apertura…';

  @override
  String get taskMoreInstallOptions => 'Altre opzioni di installazione';

  @override
  String get taskSaveTo => 'Salva in…';

  @override
  String get taskOpenWith => 'Apri con un\'altra app';

  @override
  String get taskWorking => 'In lavorazione…';

  @override
  String get taskInstall => 'Installa';

  @override
  String get taskSaved => 'Salvato nella posizione scelta.';

  @override
  String get taskModuleInstalled =>
      'Modulo installato. Riavvia il dispositivo per attivarlo.';

  @override
  String get taskInstalled => 'Installato con successo.';

  @override
  String get taskOpened => 'Aperto con un\'altra app.';

  @override
  String get taskSaveCancelled => 'Salvataggio annullato.';

  @override
  String get taskInstallCancelled => 'Installazione annullata.';

  @override
  String get taskSaveFailed => 'Salvataggio fallito';

  @override
  String get taskOpenFailed => 'Apertura fallita';

  @override
  String get taskInstallFailed => 'Installazione fallita';

  @override
  String taskFailureDetail(String prefix, String detail) {
    return '$prefix: $detail';
  }

  @override
  String get show => 'Mostra';

  @override
  String get hide => 'Nascondi';

  @override
  String get serverUnreachable =>
      'Impossibile raggiungere il server. Controlla la connessione e riprova.';

  @override
  String get errorDetailHidden => 'Per favore riprova.';

  @override
  String get autogenSkipDuplicate =>
      'Questa app è stata elencata più di una volta.';

  @override
  String get discoverInvalidReason =>
      'Non è stato possibile leggere le informazioni di questa app.';

  @override
  String get setupCapCheckUpdates => 'Controlla aggiornamenti';

  @override
  String get setupCapDownload => 'Scarica';

  @override
  String get setupCapDownloadFree => 'Scarica app gratuite';

  @override
  String get setupCapDownloadPaid => 'Scarica app a pagamento';

  @override
  String get setupCapVersionHistory => 'Vedi versioni precedenti';

  @override
  String get setupCapHigherRateLimit => 'Limiti di richiesta ridotti';

  @override
  String get setupCapPrivateProjects => 'Accedi a progetti privati';

  @override
  String get setupCapInstalledVersion => 'Leggi la versione installata';

  @override
  String get setupCapInstallModule => 'Installa moduli';

  @override
  String get setupModeAnonymous => 'Senza effettuare l\'accesso';

  @override
  String get setupModeAccount => 'Accesso effettuato con un account';

  @override
  String get setupModeToken => 'Chiave di accesso';

  @override
  String get setupModeCookie => 'Accesso tramite browser';

  @override
  String get setupModeWebLogin => 'Accesso Web';

  @override
  String get setupModeDispenser => 'Servizio di accesso condiviso';

  @override
  String get setupModeRoot => 'Utilizza l\'accesso root';

  @override
  String get setupModeFallback => 'Backup dell\'accesso';

  @override
  String get setupPrefDispenserUrl =>
      'Indirizzo del servizio di accesso condiviso';

  @override
  String get autogenSourceCache => 'copia salvata';

  @override
  String get autogenSourceRefreshed => 'appena aggiornato';

  @override
  String get autogenSourceStale => 'copia salvata precedente';

  @override
  String get diagNotCheckedYet => 'Non ancora verificato';

  @override
  String get summaryNoTrackedApps => 'Nessuna app tracciata ancora';

  @override
  String get diagnosticDetails => 'Dettagli';

  @override
  String get diagnosticCopyDetails => 'Copia dettagli';

  @override
  String get backupTitle => 'Backup e ripristino';

  @override
  String get backupEntryBody =>
      'Salva le tue impostazioni e le app tracciate in un file o su un server WebDAV, o ripristinale';

  @override
  String get permissionsTitle => 'Autorizzazioni';

  @override
  String permissionsSummaryPending(int count) {
    return '$count in attesa della tua approvazione';
  }

  @override
  String permissionsSummaryAllGranted(int count) {
    return 'Tutte $count consentito';
  }

  @override
  String get permissionsSummaryNone => 'Non è necessaria alcuna approvazione';

  @override
  String get permissionsIntro =>
      'Le fonti e gli script delle app chiedono il permesso prima di usare la rete o di eseguire. Consenti solo ciò di cui ti fidi.';

  @override
  String get permissionsScriptsSection => 'Script delle app';

  @override
  String get permissionsSourcesSection => 'Sorgenti';

  @override
  String get permissionAllowNetworkBody =>
      'Consente agli script di aggiornamento all\'interno delle app di raggiungere Internet. Senza di esso, quelle app non possono controllare nuove versioni.';

  @override
  String permissionConnectHost(String host) {
    return 'Connetti a $host';
  }

  @override
  String permissionUseSource(String name) {
    return 'Usa la fonte $name';
  }

  @override
  String permissionInstallPackage(String package) {
    return 'Installa $package';
  }

  @override
  String get permissionHookPostsync =>
      'Esegui gli script dopo la sincronizzazione';

  @override
  String get permissionHookRepoPostsync =>
      'Esegui gli script del repository dopo la sincronizzazione';

  @override
  String permissionBridge(String name) {
    return 'Usa la connessione $name';
  }

  @override
  String get permissionGrantAction => 'Consenti';

  @override
  String get permissionsEmpty => 'Nessuna autorizzazione è stata richiesta.';

  @override
  String devicesCount(int count) {
    return '$count dispositivi';
  }

  @override
  String get settingsBackgroundNotifications => 'Sfondo e notifiche';

  @override
  String get settingsInstallation => 'Installazione';

  @override
  String backgroundSummaryEvery(String state, int hours) {
    return '$state · ogni $hours h';
  }

  @override
  String get backgroundSummaryOn => 'Attivo';

  @override
  String get backgroundSummaryOff => 'Disattivo';

  @override
  String get backgroundSummaryAndroidOnly => 'Disponibile su Android';

  @override
  String get installerSystemName => 'Installatore di sistema';

  @override
  String get installerShizukuName => 'Shizuku';

  @override
  String get installerRootName => 'Root';

  @override
  String get permissionBannerGranted => 'Accesso a Internet consentito';

  @override
  String get permissionBannerManage => 'Tocca per gestire le autorizzazioni';

  @override
  String get errorGeneric => 'Qualcosa è andato storto. Per favore riprova.';

  @override
  String errorRepositoryNotSynced(String repo) {
    return 'Il repository $repo non è ancora stato sincronizzato. Sincronizzalo da Scopri app, poi riprova.';
  }

  @override
  String get errorRepositoryNotSyncedUnknown =>
      'Un repository non è ancora stato sincronizzato. Sincronizzalo da Scopri app, poi riprova.';

  @override
  String get errorRepoSyncGitUnavailable =>
      'Impossibile scaricare il repository perché Git non è disponibile su questo dispositivo.';

  @override
  String get errorNetworkFailed =>
      'Impossibile raggiungere la rete. Controlla la connessione e riprova.';

  @override
  String get errorGithubRateLimited =>
      'Limite di richieste API di GitHub raggiunto. Aggiungi un token GitHub in Origini o riprova più tardi.';

  @override
  String get errorSourceAuthRequired =>
      'La fonte di aggiornamento richiede autenticazione. Controlla il suo account o token in Origini.';

  @override
  String get errorInvalidProxy =>
      'L\'URL del proxy HTTP configurato non è valido. Controlla le impostazioni del proxy.';

  @override
  String get errorTlsFailed =>
      'Connessione sicura (TLS/certificato) fallita. Controlla la rete, l\'orologio di sistema o le impostazioni TLS.';

  @override
  String discoverSyncFailedBanner(String alias, String error) {
    return 'Impossibile sincronizzare $alias. $error';
  }

  @override
  String get discoverSyncFailedUnknown =>
      'La sincronizzazione non è stata completata, quindi nessuna app è stata scaricata. Riprova.';

  @override
  String get autogenApply => 'Aggiungi tutte le app elencate';

  @override
  String autogenApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count app aggiunte',
      one: '1 app aggiunta',
    );
    return '$_temp0';
  }

  @override
  String get autogenPackagesToWrite => 'App da aggiungere:';

  @override
  String get autogenApplyAction => 'Aggiungi';

  @override
  String autogenSkipCovered(String repo) {
    return 'Già fornito da $repo. Puoi invece seguire quell\'app.';
  }

  @override
  String get autogenSkipCoveredUnknown =>
      'Già fornito da un\'altra fonte. Puoi tracciare invece quell\'app.';

  @override
  String get autogenSkipOther => 'Saltato';

  @override
  String get autogenOpenExisting => 'Apri';

  @override
  String get autogenTrackFailed => 'Impossibile tracciare questa app. Riprova.';

  @override
  String get fdroidRefreshNeedsPermission =>
      'Aggiornare il catalogo F-Droid necessita del permesso di usare F-Droid e connettersi a f-droid.org.';

  @override
  String get autogenCandidatesTitle => 'App che puoi aggiungere';

  @override
  String get webSignInTitle => 'Accedi a UpgradeAll';

  @override
  String get webSignInBody =>
      'Inserisci il token di accesso impostato su questo server.';

  @override
  String get webSignInTokenLabel => 'Token di accesso';

  @override
  String get webSignInTokenHint => 'Incolla il token del tuo server';

  @override
  String get webSignInTokenRequired =>
      'Inserisci il token di accesso del server.';

  @override
  String get webSignInAction => 'Accedi';

  @override
  String get webSignOutAction => 'Disconnettiti';

  @override
  String get statusUnknown => 'Sconosciuto';

  @override
  String get statusUnknownLine => 'Versione installata sconosciuta';

  @override
  String unknownStatusWithLatestLine(String latest) {
    return 'Ultimo $latest · versione installata sconosciuta';
  }

  @override
  String get sectionStatusUnknown => 'Stato sconosciuto';

  @override
  String statusUnknownSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pacchetti hanno stato sconosciuto',
      one: '1 pacchetto ha stato sconosciuto',
    );
    return '$_temp0';
  }

  @override
  String get webStaleDataTitle => 'Mostrando i dati salvati';

  @override
  String webStaleDataBody(String error) {
    return 'Impossibile aggiornare dal server. Tocca per riprovare. $error';
  }

  @override
  String get webRetryAction => 'Riprova';

  @override
  String get webSignInUnauthorized =>
      'Quel token non è stato accettato. Controlla il token di accesso impostato sul server.';

  @override
  String get webSignInForbidden =>
      'Questo server non consente connessioni dal tuo indirizzo di rete.';

  @override
  String get backupConfirmTitle => 'Ripristinare il backup?';

  @override
  String backupConfirmBody(String source, int count, String created) {
    return '$source contiene $count file$created.\n\nIl ripristino sovrascrive i file di impostazioni corrispondenti su questo dispositivo. I file non presenti nel backup vengono mantenuti.';
  }

  @override
  String backupConfirmCreated(String date) {
    return ' (creato $date)';
  }

  @override
  String backupConfirmLocalRecipes(int count) {
    return 'File di pacchetto locali o generati: $count';
  }

  @override
  String get backupConfirmScriptsWarning =>
      'Avviso: questo backup include script che possono essere eseguiti all\'interno di UpgradeAll:';

  @override
  String backupConfirmPermissions(int count) {
    return 'Concessioni di autorizzazioni in questo backup ($count):';
  }

  @override
  String get backupConfirmRestorePermissions =>
      'Ripristina anche queste concessioni di autorizzazioni';

  @override
  String get backupCancel => 'Annulla';

  @override
  String get backupRestoreAction => 'Ripristina';

  @override
  String get backupSourceDefault => 'Il backup';

  @override
  String backupWarningsTitle(int count) {
    return 'Note ($count):';
  }

  @override
  String backupRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file',
      one: '1 file',
    );
    return 'Ripristinato $_temp0.';
  }

  @override
  String backupRestoredSkipped(int count, String skipped) {
    return 'Ripristinato $count file. Saltati: $skipped.';
  }

  @override
  String backupSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file',
      one: '1 file',
    );
    return 'Backup salvato ($_temp0).';
  }

  @override
  String backupTooLarge(int limit) {
    return 'Il backup è troppo grande per essere salvato o ripristinato (limite $limit MB).';
  }

  @override
  String get backupPermissionsNotRestored =>
      'Le concessioni di autorizzazione non sono state ripristinate. Le autorizzazioni correnti su questo dispositivo sono state mantenute.';

  @override
  String get backupFilePermissions => 'Concessioni di autorizzazioni';

  @override
  String get backupFileSources => 'Impostazioni dell\'origine dell\'app';

  @override
  String get backupFileTrackedApps => 'App monitorate';

  @override
  String backupWarningItem(String file, String message) {
    return '$file: $message';
  }

  @override
  String get backupKeptCredentials =>
      'Sono state mantenute le credenziali di accesso già salvate su questo dispositivo.';

  @override
  String get backupRemovedCredentials =>
      'Credenziali di accesso rimosse perché i backup non includono segreti. Potrebbe essere necessario inserirle di nuovo dopo il ripristino.';

  @override
  String get backupPossibleSecret =>
      'Questo file potrebbe contenere un token di accesso segreto. Mantieni il backup privato e sposta il token in un archivio sicuro.';

  @override
  String get backupPortableSources =>
      'Posizione salvata di un\'app modificata in modo che questo backup possa essere utilizzato su un altro dispositivo.';

  @override
  String get backupSkippedLink =>
      'Questo collegamento a un altro file o cartella non è stato salvato.';

  @override
  String get backupSkippedBinary =>
      'Questo file non è stato salvato perché non è un file di testo.';

  @override
  String get backupWarningUnknown =>
      'C\'è stato un problema con parte di questo backup. Controlla le impostazioni di backup e ripristino.';

  @override
  String get backupUnknownDate => 'data sconosciuta';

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
      'Conferma installazione non verificata';

  @override
  String get taskInstallUnverifiedBody =>
      'Questo APK non ha checksum pubblicato e non è stato verificato come scaricato via HTTPS. Continua solo se ti fidi della fonte.';

  @override
  String get taskInstallUnverifiedConfirm => 'Installa comunque';

  @override
  String get taskInstallErrorUnverifiedConfirmationRequired =>
      'È richiesta conferma perché questo APK non ha checksum e non è stato verificato tramite HTTPS.';

  @override
  String get taskInstallErrorPlanMissing =>
      'Questo download non può essere installato direttamente. Usa “Apri con un\'altra app” o “Salva in…”.';

  @override
  String get taskInstallErrorSha256Mismatch =>
      'Il file scaricato non ha superato la verifica. Per favore scaricalo di nuovo.';

  @override
  String get taskInstallErrorArtifactMissing =>
      'Il file scaricato non è più disponibile. Per favore scaricalo di nuovo.';

  @override
  String get taskInstallErrorArtifactChanged =>
      'Il file scaricato è cambiato dopo il download. Si prega di scaricarlo di nuovo.';

  @override
  String get taskInstallErrorTaskNotReady =>
      'Questo download non è più in attesa di installazione.';

  @override
  String get taskInstallErrorPermissionRequired =>
      'Consenti a UpgradeAll di installare app sconosciute nelle impostazioni di sistema, quindi riprova.';

  @override
  String get taskInstallErrorPackageMismatch =>
      'Questo APK non corrisponde al nome del pacchetto dell\'app monitorata ed è stato bloccato.';

  @override
  String get taskInstallErrorInvalidArtifact =>
      'Il file scaricato non è un pacchetto APK valido.';

  @override
  String get taskInstallErrorNoHandler =>
      'Nessuna app su questo dispositivo può aprire questo file.';

  @override
  String get taskInstallErrorRootUnavailable =>
      'L\'accesso root non è disponibile. Scegli un altro installatore nelle Impostazioni.';

  @override
  String get taskInstallErrorShizukuUnavailable =>
      'Shizuku non è disponibile o non autorizzato. Apri Shizuku o scegli un altro installatore nelle Impostazioni.';

  @override
  String get taskOpenWithoutPlanTitle => 'Aprire con un\'altra app?';

  @override
  String get taskOpenWithoutPlanBody =>
      'UpgradeAll non può installare questo file direttamente. Puoi provare ad aprirlo con un\'altra app. Continua solo se ti fidi della fonte.';

  @override
  String get taskOpenWithoutPlanConfirm => 'Apri con un\'altra app';

  @override
  String get taskOpenCancelled => 'Apertura annullata.';

  @override
  String get taskInstallPermissionTitle =>
      'Consenti a UpgradeAll di installare app';

  @override
  String get taskInstallPermissionBody =>
      'Android ha bisogno del tuo permesso prima che UpgradeAll possa installare app. Apri le impostazioni e attiva \"Consenti da questa fonte\". Quando tornerai, l\'installazione continuerà.';

  @override
  String get taskInstallOpenPermissionSettings => 'Apri le impostazioni';

  @override
  String get taskInstallPermissionStillDenied =>
      'UpgradeAll non è ancora autorizzato a installare app. Puoi aprire di nuovo le impostazioni o salvare il file.';

  @override
  String get taskInstallPermissionSettingsFailed =>
      'Impossibile aprire le impostazioni di Android. Consenti a UpgradeAll di installare app da fonti sconosciute nelle impostazioni di sistema, poi riprova.';

  @override
  String get setupReviewPermissions => 'Rivedi i permessi';

  @override
  String get downloadAction => 'Scarica';

  @override
  String updateCheckReadyToDownload(String version) {
    return 'Versione più recente $version è pronta per il download';
  }

  @override
  String get updateCheckDownloadReady =>
      'Un aggiornamento è pronto per il download';

  @override
  String get updateCheckUpToDate => 'Già aggiornato';

  @override
  String get updateCheckNoCandidates => 'Nessuna versione scaricabile trovata';

  @override
  String permissionsRequiredCount(int count) {
    return '$count permessi richiesti';
  }

  @override
  String get submittedTask => 'Aggiunto ai tuoi compiti.';

  @override
  String get permissionsGranted => 'Permessi concessi';

  @override
  String updateChecksFailed(int failed, int total, String detail) {
    return 'Impossibile controllare $failed di $total app. $detail';
  }

  @override
  String get installAvailability => 'Altri modi per installare';

  @override
  String get httpTimeoutTitle => 'Timeout della richiesta';

  @override
  String get httpTimeoutBody =>
      'Quanto tempo aspettare che una fonte risponda. Prova 60 secondi su una connessione lenta.';

  @override
  String get httpTimeoutUnit => 's';

  @override
  String get httpTimeoutInvalid => 'Almeno 1';

  @override
  String httpTimeoutSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get sourcesAccess => 'Permessi e dispositivi';

  @override
  String get webdavSaveFailed => 'Impossibile salvare le impostazioni WebDAV.';

  @override
  String get webSignInUnreachable =>
      'Impossibile raggiungere il server. Controlla che sia in esecuzione e riprova.';

  @override
  String get autogenPasteUrlBody =>
      'Compila il modulo da un link GitHub o GitLab';

  @override
  String get addPackageUnknownBody =>
      'Controlla il link o aggiungi l\'app in un altro modo qui sotto.';

  @override
  String get settingsNetworkTls => 'Server, rete e TLS';

  @override
  String get settingsNetworkTlsBody =>
      'Ordine di fiducia dei certificati, certificati CA personalizzati e server RPC locale';

  @override
  String get networkTlsTitle => 'Server, rete e TLS';

  @override
  String get tlsSectionTitle => 'TLS e certificati';

  @override
  String get tlsPriorityTitle => 'Ordine di fiducia dei certificati';

  @override
  String get tlsPriorityBody =>
      'Scegli se fidarti prima dei certificati del sistema operativo (incluse le CA private) o dei certificati root integrati.';

  @override
  String get tlsPrioritySystem => 'Sistema prima';

  @override
  String get tlsPriorityBuiltin => 'Integrati prima';

  @override
  String get tlsExtraCaTitle => 'Certificati CA personalizzati';

  @override
  String get tlsExtraCaBody =>
      'Aggiungi i percorsi dei file dei certificati PEM o DER fidati per le richieste HTTPS.';

  @override
  String get tlsExtraCaEmpty =>
      'Nessun certificato CA personalizzato configurato.';

  @override
  String get tlsExtraCaAdd => 'Aggiungi percorso del certificato';

  @override
  String get tlsExtraCaAddTitle => 'Aggiungi certificato CA personalizzato';

  @override
  String get tlsExtraCaPathLabel => 'Percorso del file del certificato';

  @override
  String get tlsExtraCaPathHint => 'es. /etc/ssl/certs/my-ca.pem';

  @override
  String get tlsExtraCaPathInvalid =>
      'Inserisci un percorso file del certificato valido.';

  @override
  String get tlsSaveAction => 'Salva le impostazioni TLS';

  @override
  String get tlsSaved => 'Impostazioni TLS salvate.';

  @override
  String get serverSectionTitle => 'Server RPC locale';

  @override
  String get serverUnavailableNote =>
      'I controlli del server RPC locale sono disponibili solo quando si esegue contro un\'istanza getter locale.';

  @override
  String serverStatusRunning(String address) {
    return 'In esecuzione su $address';
  }

  @override
  String get serverStatusStopped => 'Arrestato';

  @override
  String get serverStartAction => 'Avvia';

  @override
  String get serverStopAction => 'Ferma';

  @override
  String get serverExposeTitle => 'Esporre sulla rete locale';

  @override
  String get serverExposeBody =>
      'Ascolta su tutte le interfacce di rete (0.0.0.0) invece che solo su localhost.';

  @override
  String get serverAdvancedToggle => 'Indirizzo avanzato e token';

  @override
  String get serverBindLabel => 'Indirizzo di binding (opzionale)';

  @override
  String get serverBindHint => '127.0.0.1:7420 o 0.0.0.0:7420';

  @override
  String get serverBindInvalid =>
      'Inserisci un indirizzo host:port valido (ad esempio 127.0.0.1:7420 o [::1]:7420).';

  @override
  String get serverTokenLabel =>
      'Token di autenticazione condiviso (opzionale)';

  @override
  String get serverTokenHint => 'Lascia vuoto per mantenere il token corrente';

  @override
  String get serverTokenConfigured =>
      'È configurato un token di autenticazione condiviso.';

  @override
  String get serverTokenClear => 'Cancella token';

  @override
  String get serverAllowlistTitle => 'Restringi tramite lista di IP consentiti';

  @override
  String get serverAllowlistBody =>
      'Accetta solo connessioni RPC dagli indirizzi IP o dagli intervalli CIDR elencati.';

  @override
  String get serverAllowlistEmpty => 'Nessun IP consentito aggiunto ancora.';

  @override
  String get serverAllowlistAdd => 'Aggiungi IP o subnet';

  @override
  String get serverAllowlistAddTitle => 'Aggiungi IP o CIDR consentito';

  @override
  String get serverAllowlistInputLabel => 'Indirizzo IP o CIDR';

  @override
  String get serverAllowlistInputHint => '192.168.1.0/24 o 10.0.0.5';

  @override
  String get serverAllowlistInvalid =>
      'Inserisci un indirizzo IPv4/IPv6 valido o un intervallo CIDR.';

  @override
  String get serverSaveAction => 'Salva le impostazioni del server';

  @override
  String get serverSaved => 'Impostazioni del server salvate.';

  @override
  String get serverSavedRestartNote =>
      'Impostazioni del server salvate. Riavvia il server per applicare le modifiche.';

  @override
  String get backupConfirmPreferences =>
      'Include le preferenze dell\'app (tema, lingua, timeout). Password e token non sono mai inclusi.';

  @override
  String get backupReplaceModeTitle =>
      'Sostituisci la configurazione esistente';

  @override
  String get backupReplaceModeBody =>
      'Rimuove i file di configurazione locali che non sono in questo backup. Lascia disattivato per unire in sicurezza.';

  @override
  String get backupReplaceConfirmTitle =>
      'Sostituire la configurazione esistente?';

  @override
  String get backupReplaceConfirmBody =>
      'Questo eliminerà i file di configurazione locali che non sono presenti nel backup. Password e token non sono interessati. Continuare?';

  @override
  String get backupReplaceConfirmAction => 'Sostituisci e ripristina';

  @override
  String backupRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rimosso $count file extra.',
      one: '1 file extra rimosso.',
    );
    return '$_temp0';
  }

  @override
  String get backupPreferencesRestored => 'Preferenze dell\'app ripristinate.';

  @override
  String get webdavDesktopPasswordNote =>
      'Su desktop, la password WebDAV viene mantenuta in memoria per questa sessione e non viene mai inclusa nei backup.';

  @override
  String get backupConfirmOtherPermission => 'Altra autorizzazione';

  @override
  String get readyToInstall => 'Pronto per l\'installazione';

  @override
  String get abiMismatchTitle => 'Architettura del pacchetto errata';

  @override
  String abiMismatchAndroid(String abi, String abis) {
    return 'Questo pacchetto UpgradeAll non contiene la libreria getter per l\'architettura di questo dispositivo. Architettura del dispositivo: $abi (supportato: $abis). Scarica l\'APK di UpgradeAll per $abi, oppure l\'APK universale.';
  }

  @override
  String abiMismatchLinux(String arch) {
    return 'Questo pacchetto UpgradeAll non corrisponde all\'architettura di questo dispositivo, quindi il getter non può avviarsi. Architettura del dispositivo: $arch. Scarica l\'UpgradeAll-$arch.AppImage.';
  }

  @override
  String get discoverAppsAction => 'Scopri app';

  @override
  String get sourcesManagementTooltip => 'Gestisci fonti';

  @override
  String get libraryLastCheckedJustNow => 'Ultimo controllo: adesso';

  @override
  String libraryLastCheckedMinutes(int minutes) {
    return 'Ultimo controllo: $minutes min fa';
  }

  @override
  String libraryLastCheckedHours(int hours) {
    return 'Ultimo controllo: $hours h fa';
  }

  @override
  String get libraryLastCheckedNotYet => 'Non ancora controllato';

  @override
  String libraryInProgressHeader(int count) {
    return 'In corso - $count';
  }

  @override
  String libraryUpdatesAvailableBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aggiornamenti disponibili',
      one: '1 aggiornamento disponibile',
    );
    return '$_temp0';
  }

  @override
  String libraryUpToDateHeader(int count) {
    return 'Aggiornate - $count';
  }

  @override
  String libraryAllAppsHeader(int count) {
    return 'App - $count';
  }

  @override
  String libraryRecentTasksHeader(int count) {
    return 'Attività recenti - $count';
  }

  @override
  String get librarySortName => 'Ordina: Nome';

  @override
  String get librarySortStatus => 'Ordina: Stato';

  @override
  String get librarySortSource => 'Ordina: Fonte';

  @override
  String get discoverSearchOrPasteHint =>
      'Cerca app o incolla un URL GitHub / GitLab / F-Droid';

  @override
  String get discoverDirectAddTitle => 'Aggiungi da URL o ID incollato';

  @override
  String get discoverDirectAddAction => 'Aggiungi ora';

  @override
  String get discoverScanInstalledApps => 'Scansiona app installate';

  @override
  String get discoverStarredTitle => 'Repository preferiti';

  @override
  String get discoverStarredEmpty => 'Nessun repository preferito trovato.';

  @override
  String get discoverStarredLoadMore => 'Carica altri';

  @override
  String get discoverStarredAdded => 'Aggiunto';

  @override
  String get discoverStarredAdd => 'Aggiungi';

  @override
  String discoverBindPatTitle(String provider) {
    return 'Collega account $provider (PAT)';
  }

  @override
  String get discoverBindPatBody =>
      'Collega un token di accesso personale in sola lettura per sfogliare i preferiti e aumentare i limiti API.';

  @override
  String discoverBindPatRejectedBody(String provider) {
    return 'Il token salvato è stato rifiutato da $provider. Collega un nuovo PAT in sola lettura.';
  }

  @override
  String get discoverBindPatButton => 'Collega PAT';

  @override
  String get discoverChangePatButton => 'Aggiorna PAT';

  @override
  String discoverCreatePatLink(String provider) {
    return 'Crea token in sola lettura su $provider';
  }

  @override
  String get discoverPatFieldLabel => 'Token di accesso personale (PAT)';

  @override
  String get discoverGitlabHostLabel => 'Host GitLab (opzionale)';

  @override
  String get discoverGitlabHostHint => 'https://gitlab.com';

  @override
  String discoverPatSaved(String provider) {
    return 'Token $provider salvato';
  }

  @override
  String get tokenScopesCheckButton => 'Controlla permessi';

  @override
  String tokenScopesDialogTitle(String provider) {
    return 'Permessi token $provider';
  }

  @override
  String get tokenScopesInfoTooltip => 'Mostra ID permessi grezzi';

  @override
  String get tokenScopesRawIdsHeader => 'ID permessi grezzi';

  @override
  String get tokenScopesAccountLabel => 'Account';

  @override
  String get tokenScopesTokenNameLabel => 'Nome token';

  @override
  String get tokenScopesTokenKindLabel => 'Tipo token';

  @override
  String get tokenScopesKindFineGrained => 'PAT granulare';

  @override
  String get tokenScopesKindClassic => 'PAT classico';

  @override
  String get tokenScopesKindGitlab => 'PAT GitLab';

  @override
  String get tokenScopesRateLimitLabel => 'Limite API';

  @override
  String tokenScopesRateLimitValue(int remaining, int limit) {
    return '$remaining / $limit rimanenti';
  }

  @override
  String get tokenScopesExpiresLabel => 'Scadenza';

  @override
  String get tokenScopesStatusLabel => 'Stato';

  @override
  String get tokenScopesStatusActive => 'Attivo';

  @override
  String get tokenScopesStatusRevoked => 'Revocato';

  @override
  String get tokenScopesStatusInactive => 'Inattivo';

  @override
  String get tokenScopesPermissionsHeader => 'Permessi';

  @override
  String get tokenScopesStarredAccessGranted =>
      'Lettura repository preferiti (verificato)';

  @override
  String get tokenScopesStarredAccessDenied =>
      'Accesso ai repository preferiti non concesso';

  @override
  String get tokenScopesNoRawIds =>
      'Nessuna intestazione OAuth Scope esplicita (token granulare)';

  @override
  String get scopeDescReadApi => 'Accesso API in sola lettura';

  @override
  String get scopeDescApi => 'Accesso API completo in lettura/scrittura';

  @override
  String get scopeDescReadUser => 'Leggi profilo utente';

  @override
  String get scopeDescReadRepository => 'Leggi contenuti del repository';

  @override
  String get scopeDescReadRegistry => 'Leggi registro container';

  @override
  String get scopeDescRepo =>
      'Controllo completo di repository pubblici e privati';

  @override
  String get scopeDescPublicRepo => 'Accesso ai repository pubblici';

  @override
  String get scopeDescReadOrg => 'Leggi info organizzazione';

  @override
  String get scopeDescReadPackages => 'Leggi pacchetti';

  @override
  String get scopeDescStarringRead => 'Leggi repository preferiti';

  @override
  String get scopeDescPublicReadOnly =>
      'Accesso in sola lettura ai repository pubblici';

  @override
  String get scopeDescOther => 'Altro permesso';

  @override
  String get sourceGroupAppStores => 'Store di app';

  @override
  String get sourceGroupCodeHosting => 'Hosting codice';

  @override
  String get copiedToClipboard => 'Copiato negli appunti';

  @override
  String get checkUpdates => 'Controlla aggiornamenti';

  @override
  String get taskInstallOpenSettings => 'Apri impostazioni';

  @override
  String get libraryEmptyTitle => 'Nessuna app monitorata';

  @override
  String get unsavedChangesTitle => 'Modifiche non salvate';

  @override
  String get unsavedChangesBody => 'Vuoi salvare le modifiche prima di uscire?';

  @override
  String get unsavedChangesSaveAndLeave => 'Salva ed esci';

  @override
  String get unsavedChangesDiscardAndLeave => 'Scarta ed esci';

  @override
  String get unsavedChangesKeepEditing => 'Continua a modificare';

  @override
  String get sectionUnusedDependencies => 'Unused dependencies';

  @override
  String unusedDependenciesCount(int count) {
    return 'Unused dependencies ($count)';
  }

  @override
  String get unusedDependencySubtitle => 'Nessuna app ne ha più bisogno';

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
    return 'Verranno disinstallate $count dipendenze inutilizzate che non servono più a nessuna app installata.';
  }

  @override
  String uninstallDependencyDone(String name) {
    return 'Uninstalled $name';
  }

  @override
  String uninstallAllDone(int count) {
    return 'Dipendenze inutilizzate disinstallate: $count';
  }

  @override
  String keepDependencyDone(String name) {
    return '$name mantenuto come installato manualmente';
  }

  @override
  String get detailDependencies => 'Dependencies';

  @override
  String get detailRequiredBy => 'Required by';

  @override
  String get autoInstalledDependencyBadge =>
      'Installato automaticamente come dipendenza';

  @override
  String get keepAsManualAction => 'Mantieni come installato manualmente';

  @override
  String get dependencyMissing => 'Not installed';

  @override
  String get dependencyConflictTitle => 'Version dependency conflict';

  @override
  String get telegramSourceTitle => 'Sorgente canale Telegram';

  @override
  String get telegramSourceSubtitle =>
      'Subscribe to public or joined private Telegram channels as software sources.';

  @override
  String get telegramModeMtprotoRecommended => 'Modalità MTProto (Consigliata)';

  @override
  String get telegramModeAnonymousPublic => 'Modalità pubblica anonima';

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
  String get telegramSignOutButton => 'Disconnetti';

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
    return 'Sorgenti per $platform ($count)';
  }

  @override
  String get sourcesAllPlatforms => 'Sorgenti software';

  @override
  String get sourcesOtherPlatformRepositories =>
      'Repository per altre piattaforme';

  @override
  String get discoverPlatformFilter => 'Filtra per piattaforma';

  @override
  String get discoverAllPlatforms => 'Tutte le piattaforme';

  @override
  String get syspkgTitle => 'Gestori di pacchetti di sistema';

  @override
  String get syspkgDescription =>
      'Legge il software installato direttamente dai database locali e cerca aggiornamenti senza privilegi di amministratore.';

  @override
  String get syspkgAllPlatforms => 'Tutte le piattaforme';

  @override
  String get syspkgDetected => 'Rilevato';

  @override
  String get syspkgNotDetected => 'Non rilevato';

  @override
  String get syspkgCheckUpdates => 'Cerca aggiornamenti';

  @override
  String get syspkgSearch => 'Cerca pacchetti installati';

  @override
  String get syspkgUpdatesOnly => 'Solo aggiornamenti';

  @override
  String get syspkgNoManagers =>
      'Nessun gestore di pacchetti rilevato su questo dispositivo.';

  @override
  String get syspkgEmpty => 'Nessun pacchetto corrispondente.';

  @override
  String get syspkgInstall => 'Installa';

  @override
  String get syspkgUpgrade => 'Aggiorna';

  @override
  String get syspkgPackageName => 'Nome del pacchetto';

  @override
  String get syspkgScopeUser => 'Utente corrente';

  @override
  String get syspkgScopeSystem => 'Tutto il sistema';

  @override
  String get syspkgPermissionNotice =>
      'L\'operazione inizia senza privilegi di amministratore. Se l\'autorizzazione viene negata, il sistema richiederà l\'autorizzazione.';

  @override
  String syspkgInstallPackage(String package) {
    return 'Installa $package';
  }

  @override
  String syspkgUpgradePackage(String package) {
    return 'Aggiorna $package';
  }

  @override
  String syspkgSuccess(String package) {
    return 'Operazione completata per $package.';
  }

  @override
  String syspkgSuccessElevated(String package, String method) {
    return 'Operazione completata per $package con autorizzazione tramite $method.';
  }

  @override
  String syspkgFailed(String package) {
    return 'Operazione non riuscita per $package.';
  }

  @override
  String syspkgVersionUpdate(String current, String latest) {
    return '$current → $latest';
  }

  @override
  String syspkgInstalledVersion(String current) {
    return 'Installato: $current';
  }

  @override
  String get syspkgFreeBsdPorts => 'Port di FreeBSD';

  @override
  String get platformFreeBsd => 'FreeBSD';

  @override
  String get remoteHostsTitle => 'Host remoti';

  @override
  String get remoteHostsSubtitle =>
      'Controlla aggiornamenti ed esegui dipendenze, download e installazioni su altri computer tramite SSH';

  @override
  String get remoteHostAdd => 'Aggiungi host remoto';

  @override
  String get remoteHostEdit => 'Modifica host remoto';

  @override
  String get remoteHostDelete => 'Elimina host remoto';

  @override
  String get remoteHostsEmpty => 'Nessun host remoto';

  @override
  String get remoteHostLabel => 'Nome';

  @override
  String get remoteHostAddress => 'Host';

  @override
  String get remoteHostPort => 'Porta';

  @override
  String get remoteHostUser => 'Nome utente';

  @override
  String get remoteHostCredential => 'Chiave SSH';

  @override
  String get remoteHostCredentialDefault => 'Chiavi SSH e agente predefiniti';

  @override
  String get remoteShellCommand => 'Comando shell remoto personalizzato';

  @override
  String get remoteShellCommandHint =>
      'Facoltativo. Qualsiasi comando che esegue qualcosa sull\'host remoto, ad esempio: tailscale ssh user@host';

  @override
  String get remoteHostCacheDir => 'Cartella cache remota';

  @override
  String get remoteHostCacheDirHint =>
      'Facoltativo. Lascia vuoto per usare la cartella cache del sistema remoto';

  @override
  String get remoteHostDataDir => 'Cartella dati getter remota';

  @override
  String get remoteOperation => 'Operazione';

  @override
  String get remoteOpCheck => 'Controlla aggiornamenti';

  @override
  String get remoteOpDeps => 'Mostra dipendenze';

  @override
  String get remoteOpDepclean => 'Rimuovi dipendenze inutilizzate';

  @override
  String get remoteOpDownload => 'Scarica';

  @override
  String get remoteOpInstall => 'Installa o aggiorna';

  @override
  String get remotePackageId => 'ID pacchetto';

  @override
  String get remoteCustomArgs => 'Argomenti getter personalizzati';

  @override
  String get remoteCustomArgsHint =>
      'Facoltativo. Sostituisce l\'operazione, ad esempio: app check category/package';

  @override
  String get remoteEphemeral =>
      'Rimuovi poi il getter temporaneo dall\'host remoto';

  @override
  String get remoteRun => 'Esegui sull\'host remoto';

  @override
  String get remoteResult => 'Risultato';

  @override
  String get remoteSave => 'Salva';

  @override
  String get remoteCancel => 'Annulla';

  @override
  String get diagDownloadIntegrityFailed =>
      'Il file scaricato non ha superato la verifica di integrità ed è stato eliminato. Riprova a scaricarlo.';

  @override
  String get appimageTitle => 'AppImage';

  @override
  String get appimageDescription =>
      'Tieni traccia dei file AppImage su questo computer, vedi la loro versione e aggiornali sostituendo il file. Non servono diritti di amministratore.';

  @override
  String get appimageAdd => 'Aggiungi AppImage…';

  @override
  String get appimageFileTypeLabel => 'File AppImage';

  @override
  String get appimageScan => 'Cerca di nuovo';

  @override
  String get appimageFound => 'Trovati su questo computer';

  @override
  String appimageScannedFolders(String dirs) {
    return 'Cartelle controllate: $dirs';
  }

  @override
  String get appimageNoFound =>
      'Nessun nuovo file AppImage trovato in queste cartelle. Usa “Aggiungi AppImage…” per sceglierne uno ovunque.';

  @override
  String get appimageAddFound => 'Aggiungi';

  @override
  String get appimageTracked => 'AppImage seguite';

  @override
  String get appimageEmpty => 'Nessuna AppImage seguita per ora.';

  @override
  String appimageVersion(String version) {
    return 'Versione: $version';
  }

  @override
  String get appimageUnknownVersion => 'Sconosciuta';

  @override
  String appimageAdded(String name) {
    return '$name aggiunta.';
  }

  @override
  String get appimageBindSource => 'Scegli origine';

  @override
  String appimageBoundTo(String source) {
    return 'Origine: $source';
  }

  @override
  String get appimageUnbound => 'Nessuna origine scelta';

  @override
  String get appimageSuggested =>
      'Compilato dalle informazioni di aggiornamento salvate in questa AppImage.';

  @override
  String get appimageSourceKind => 'Tipo di origine';

  @override
  String get appimageKindGitea => 'Codeberg / Gitea / Forgejo';

  @override
  String get appimageKindPackage => 'Pacchetto in un’origine aggiunta';

  @override
  String get appimageKindUrl => 'Link di download diretto';

  @override
  String get appimageOwner => 'Proprietario';

  @override
  String get appimageRepo => 'Repository';

  @override
  String get appimageApiBaseUrl => 'URL di base API (facoltativo)';

  @override
  String get appimagePackageId => 'ID pacchetto';

  @override
  String get appimageRepositoryId => 'ID origine (facoltativo)';

  @override
  String get appimageUrl => 'Link di download del .AppImage';

  @override
  String get appimageInclude =>
      'Filtro nome file (espressione regolare, facoltativo)';

  @override
  String get appimageSave => 'Salva';

  @override
  String get appimageCancel => 'Annulla';

  @override
  String get appimageUnbind => 'Rimuovi origine';

  @override
  String get appimageCheck => 'Controlla aggiornamenti';

  @override
  String get appimageCheckAll => 'Controlla tutti gli aggiornamenti';

  @override
  String get appimageUpdate => 'Aggiorna';

  @override
  String get appimageRemove => 'Non seguire più';

  @override
  String appimageUpdateAvailable(String version) {
    return 'Aggiornamento disponibile: $version';
  }

  @override
  String get appimageUpToDate => 'Aggiornata';

  @override
  String appimageUpdated(String version) {
    return 'Aggiornata a $version.';
  }

  @override
  String get appimageNoMatchingAsset =>
      'L’origine non ha alcun .AppImage per questa architettura.';

  @override
  String get appimageNotWritable =>
      'La cartella di questo file non è scrivibile, quindi non è stato sostituito.';

  @override
  String get appImageInstallTitle => 'Installare UpgradeAll?';

  @override
  String get appImageInstallBody =>
      'Stai eseguendo UpgradeAll direttamente dal file scaricato. Vuoi installarlo per il tuo account utente? Verrà copiato nella tua cartella personale delle applicazioni, aggiunto al menu delle applicazioni e potrà aggiornarsi da solo. Il file originale resta dov\'è.';

  @override
  String get appImageInstallAction => 'Installa';

  @override
  String get appImageInstallNotNow => 'Non ora';

  @override
  String get appImageInstallDontAskAgain => 'Non chiedere più';

  @override
  String get appImageInstalledTitle => 'UpgradeAll è installato';

  @override
  String get appImageInstalledBody =>
      'UpgradeAll è stato copiato nella tua cartella personale delle applicazioni e aggiunto al menu delle applicazioni. Aprire ora la copia installata?';

  @override
  String get appImageInstalledLaunch => 'Apri la copia installata';

  @override
  String get appImageInstalledLater => 'Non ora';

  @override
  String appImageInstallFailed(String error) {
    return 'Impossibile installare UpgradeAll: $error';
  }

  @override
  String get appImageUninstall => 'Rimuovi la copia installata';

  @override
  String get appImageUninstallSubtitle =>
      'Rimuove l\'AppImage installata, la sua voce nel menu delle applicazioni e la sua icona';

  @override
  String get appImageUninstallBody =>
      'Rimuove l\'AppImage installata, la sua voce nel menu delle applicazioni e la sua icona. Il file scaricato in origine non viene eliminato.';

  @override
  String get appImageUninstallAction => 'Rimuovi';

  @override
  String get appImageUninstalled =>
      'La copia installata di UpgradeAll è stata rimossa';

  @override
  String get appImageUpdatedRestart =>
      'UpgradeAll è stato aggiornato. Riavvialo per usare la nuova versione.';

  @override
  String get appImageUpdateNotWritable =>
      'È disponibile una nuova versione di UpgradeAll, ma la cartella che lo contiene non è scrivibile, quindi non è stato sostituito.';

  @override
  String get appImageUpdateVerificationFailed =>
      'L\'aggiornamento di UpgradeAll scaricato non ha superato la verifica e non è stato installato.';

  @override
  String get syspkgRefreshMetadata => 'Aggiorna sorgenti';

  @override
  String syspkgRefreshConfirmTitle(String manager) {
    return 'Aggiorna $manager';
  }

  @override
  String syspkgRefreshSuccess(String manager) {
    return 'Metadati di $manager aggiornati.';
  }

  @override
  String syspkgRefreshSuccessElevated(String manager, String method) {
    return 'Metadati di $manager aggiornati con autorizzazione tramite $method.';
  }

  @override
  String syspkgRefreshFailed(String manager) {
    return 'Aggiornamento dei metadati di $manager non riuscito.';
  }

  @override
  String get syspkgScopeInstalled => 'Installati';

  @override
  String get syspkgScopeAll => 'Tutti disponibili';

  @override
  String get syspkgSearchAll => 'Cerca tutti i pacchetti disponibili';

  @override
  String get syspkgSearchAllPrompt =>
      'Inserisci una parola chiave per cercare tutti i pacchetti disponibili.';

  @override
  String get syspkgInstalledBadge => 'Installato';

  @override
  String get settingsGetterDaemon => 'Servizio in background di getter';

  @override
  String get getterDaemonAutoStart => 'Avvia getter automaticamente';

  @override
  String get getterDaemonAutoStartBody =>
      'Avvia automaticamente il servizio in background di getter quando non è in esecuzione. È l\'impostazione daemon.auto_start di getter.';

  @override
  String get webuiPort => 'Porta dell\'interfaccia web';

  @override
  String get webuiPortBody =>
      'Porta usata dall\'avvio dell\'interfaccia web di UpgradeAll. Predefinita: 6262.';

  @override
  String get webuiPortInvalid => 'Inserisci una porta da 1 a 65535.';

  @override
  String get webuiPortUseDefault => 'Usa predefinita';

  @override
  String get getterDaemonNotRunning =>
      'Il servizio in background di getter non è in esecuzione';

  @override
  String get getterDaemonNotRunningBody =>
      'L\'avvio automatico è disattivato e nessun daemon di getter è in esecuzione.';

  @override
  String get getterDaemonStartOnce => 'Avvia una volta';

  @override
  String get getterDaemonStartHint =>
      'Puoi anche eseguire getter daemon manualmente o affidarlo a un gestore di servizi come systemd o launchd.';

  @override
  String getterDaemonStartFailed(String error) {
    return 'Impossibile avviare il servizio in background di getter: $error';
  }

  @override
  String get uninstallSelf => 'Disinstalla UpgradeAll';

  @override
  String get uninstallSelfSubtitle =>
      'Rimuove UpgradeAll da questo dispositivo';

  @override
  String get uninstallSelfTitle => 'Disinstallare UpgradeAll?';

  @override
  String get uninstallSelfBody =>
      'UpgradeAll verrà rimosso, insieme ai collegamenti nel menu Start e sul desktop. I tuoi dati vengono conservati, a meno che tu non scelga di eliminarli.';

  @override
  String get uninstallSelfDeleteData => 'Elimina anche i miei dati';

  @override
  String get uninstallSelfKeepDataHint =>
      'Impostazioni, app monitorate e file scaricati';

  @override
  String get uninstallSelfAction => 'Disinstalla';

  @override
  String uninstallSelfFailed(String error) {
    return 'Impossibile disinstallare UpgradeAll: $error';
  }

  @override
  String get windowsInstallTitle => 'Installare UpgradeAll?';

  @override
  String get windowsInstallBody =>
      'Stai eseguendo UpgradeAll da una posizione diversa da quella di installazione. Installarlo per il tuo account utente? Verrà installato nella tua cartella programmi personale e aggiunto al menu Start, e potrà poi aggiornarsi da solo. Non servono diritti di amministratore.';

  @override
  String get windowsInstallAction => 'Installa';

  @override
  String get windowsInstallNotNow => 'Non ora';

  @override
  String get windowsInstallDontAskAgain => 'Non chiedere più';

  @override
  String get windowsInstalling =>
      'Download del programma di installazione di UpgradeAll…';

  @override
  String windowsInstallFailed(String error) {
    return 'Impossibile installare UpgradeAll: $error';
  }

  @override
  String get windowsUpdatingRestart =>
      'UpgradeAll verrà chiuso e installerà l\'aggiornamento. Si riaprirà al termine dell\'aggiornamento.';

  @override
  String get windowsUpdateVerificationFailed =>
      'L\'aggiornamento di UpgradeAll scaricato non ha superato la verifica e non è stato installato.';

  @override
  String get discoverStoreEmpty => 'Questo store non contiene ancora app.';

  @override
  String discoverPatSet(String provider) {
    return 'Il PAT di $provider è impostato';
  }

  @override
  String get discoverRemovePatButton => 'Rimuovi PAT';

  @override
  String get discoverCategoryWindowsApps => 'App Windows';

  @override
  String get discoverCategoryMacosApps => 'App macOS';

  @override
  String platformPackageEscalatedNotice(String method) {
    return 'Completato con autorizzazione di amministratore di sistema ($method).';
  }

  @override
  String get selfInstallManagedExternally =>
      'Gestito da un gestore di pacchetti esterno; l\'installazione automatica è disattivata';

  @override
  String get uninstallSelfLinuxBody =>
      'UpgradeAll, la sua voce di menu e la sua icona verranno rimossi. I tuoi dati vengono conservati a meno che tu non scelga di eliminarli.';

  @override
  String get uninstallSelfMacBody =>
      'UpgradeAll verrà spostato nel Cestino. I tuoi dati vengono conservati a meno che tu non scelga di eliminarli.';

  @override
  String get uninstallSelfAndroidBody =>
      'Android ti chiederà una conferma prima di disinstallare UpgradeAll.';

  @override
  String get uninstallSelfAndroidDataNote =>
      'Nella schermata successiva puoi scegliere se conservare i dati di UpgradeAll.';

  @override
  String get clearCache => 'Svuota cache';

  @override
  String clearCacheSubtitle(String size) {
    return 'Dimensione della cache: $size';
  }

  @override
  String get clearCacheSubtitleUnknown =>
      'Libera lo spazio usato dai file temporanei';

  @override
  String clearCacheDone(String size) {
    return 'Cache svuotata. Dimensione della cache: $size';
  }

  @override
  String clearCacheFailed(String error) {
    return 'Impossibile svuotare la cache: $error';
  }

  @override
  String get settingsTelemetry =>
      'Diagnostica e segnalazioni di arresti anomali';

  @override
  String get settingsTelemetryBody =>
      'Invia dati di utilizzo, dati sulle prestazioni e segnalazioni di arresti anomali per migliorare UpgradeAll';

  @override
  String get settingsTelemetrySaveFailed =>
      'Impossibile modificare l’impostazione di diagnostica e segnalazioni di arresti anomali';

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
