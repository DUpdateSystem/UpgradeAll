// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'UpgradeAll';

  @override
  String get navUpdates => 'Mises à jour';

  @override
  String get navLibrary => 'Bibliothèque';

  @override
  String get navTasks => 'Tâches';

  @override
  String get navSources => 'Sources';

  @override
  String get settings => 'Paramètres';

  @override
  String get addPackage => 'Ajouter une application';

  @override
  String updatesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mises à jour disponibles',
      one: '1 mise à jour disponible',
      zero: 'Toutes les applications sont à jour',
    );
    return '$_temp0';
  }

  @override
  String get updateAll => 'Tout mettre à jour';

  @override
  String updateSelected(int count) {
    return 'Mettre à jour ($count)';
  }

  @override
  String get selectPackages => 'Sélectionner des applications';

  @override
  String get selectAll => 'Tout sélectionner';

  @override
  String get cancelSelection => 'Annuler la sélection';

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sélectionné',
      zero: 'Sélectionner des applications',
    );
    return '$_temp0';
  }

  @override
  String get needsPermissions => 'Nécessite des autorisations';

  @override
  String get needsPermissionsBody =>
      'Tout mettre à jour les ignore. Cochez-les pour les inclure.';

  @override
  String permissionNew(String names) {
    return 'Nouvelles autorisations : $names';
  }

  @override
  String get freeNetworkPermission =>
      'Accès Internet pour les scripts d\'application';

  @override
  String get autoSelected =>
      'Sélectionné automatiquement par Tout mettre à jour';

  @override
  String get checking => 'Vérification…';

  @override
  String get queued => 'En file d\'attente';

  @override
  String get downloading => 'Téléchargement';

  @override
  String get installing => 'Installation';

  @override
  String get waitingUser => 'Confirmer l\'installation';

  @override
  String get done => 'Terminé';

  @override
  String get failed => 'Échec';

  @override
  String get cancelled => 'Annulé';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String progressBytes(String current, String total) {
    return '$current / $total';
  }

  @override
  String get checkForUpdates => 'Vérifier les mises à jour';

  @override
  String get sectionAvailable => 'Mises à jour disponibles';

  @override
  String get sectionPinned => 'Épinglé';

  @override
  String get sectionAttention => 'Nécessite une attention';

  @override
  String get sectionUpToDate => 'À jour';

  @override
  String summaryNotInstalled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paquets non installés',
      one: '1 paquet non installé',
    );
    return '$_temp0';
  }

  @override
  String get updateStatusUnknown => 'Statut inconnu';

  @override
  String summaryUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paquets avec un statut inconnu',
      one: '1 paquet avec un statut inconnu',
    );
    return '$_temp0';
  }

  @override
  String showUpToDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Afficher $count paquets à jour',
      one: 'Afficher 1 paquet à jour',
    );
    return '$_temp0';
  }

  @override
  String get getterUnavailable =>
      'Impossible de charger votre liste d\'applications';

  @override
  String get startupDiagnostics => 'Problèmes de démarrage';

  @override
  String get setUpInstalledApps => 'Configurer les applications installées';

  @override
  String get setUpInstalledAppsBody =>
      'Choisir les applications installées que UpgradeAll doit suivre';

  @override
  String get importLegacy => 'Importer depuis UpgradeAll 0.x';

  @override
  String get importLegacyBody =>
      'Restaurer les applications suivies et examiner les rapports de migration';

  @override
  String get legacyRecoveryNote =>
      'Votre ancienne base de données et vos préférences sont toujours sur cet appareil. Vérifiez les permissions de la source, connectez-vous à nouveau et saisissez votre mot de passe WebDAV. L\'installation automatique et les paramètres de téléchargement personnalisés n\'ont pas été migrés.';

  @override
  String get searchPackages => 'Rechercher des applications';

  @override
  String get filterAll => 'Tout';

  @override
  String get filterUpdates => 'Mises à jour';

  @override
  String get filterPinned => 'Épinglé';

  @override
  String get filterNetwork => 'Réseau';

  @override
  String get filterNotInstalled => 'Non installé';

  @override
  String get platformFilter => 'Plateforme';

  @override
  String get platformOther => 'Autre';

  @override
  String get localDevice => 'Cet appareil';

  @override
  String get remoteDeviceOffline => 'Hors ligne';

  @override
  String get libraryEmpty => 'Aucune application ne correspond';

  @override
  String get libraryEmptyBody =>
      'Essayez un autre filtre ou ajoutez une application.';

  @override
  String installedVersionLine(String installed, String latest) {
    return '$installed installé • $latest disponible';
  }

  @override
  String upToDateLine(String installed) {
    return '$installed installé • à jour';
  }

  @override
  String noCandidatesLine(String installed) {
    return '$installed installé • aucune version plus récente trouvée';
  }

  @override
  String get notInstalledLine => 'Non installé';

  @override
  String get versionUnknown => 'inconnu';

  @override
  String get statusAvailable => 'Mise à jour disponible';

  @override
  String get statusUpToDate => 'À jour';

  @override
  String get statusNoCandidates => 'Aucune version plus récente trouvée';

  @override
  String get statusNotInstalled => 'Non installé';

  @override
  String pinnedTo(String version) {
    return 'Épinglé à $version';
  }

  @override
  String get installedLabel => 'Installé';

  @override
  String get latestLabel => 'Dernier';

  @override
  String get packageIdLabel => 'Nom du paquet de l\'application';

  @override
  String get detailChangelog => 'Quoi de neuf';

  @override
  String get detailVersions => 'Versions';

  @override
  String get detailSources => 'Sources';

  @override
  String get detailDiagnostics => 'Choses à vérifier';

  @override
  String get detailSecurity => 'Avis de sécurité';

  @override
  String get noAdvisories => 'Aucun avis connu pour la version installée';

  @override
  String get networkAccessRequired => 'Accès réseau requis';

  @override
  String get update => 'Mettre à jour';

  @override
  String get checkUpdate => 'Vérifier la mise à jour';

  @override
  String get pinVersion => 'Épingler la version';

  @override
  String get unpinVersion => 'Désépingler';

  @override
  String get pinDialogTitle => 'Épingler à une version';

  @override
  String get pinDialogBody =>
      'UpgradeAll ne proposera pas de versions plus récentes que celle que vous épinglez.';

  @override
  String noUpdateTask(String status) {
    return 'Aucune mise à jour n\'est nécessaire pour le moment.';
  }

  @override
  String get selectPackage =>
      'Sélectionnez une application pour voir les détails';

  @override
  String get tasksEmpty => 'Aucune tâche';

  @override
  String get tasksEmptyBody =>
      'Les téléchargements et installations lancés depuis Mises à jour apparaissent ici.';

  @override
  String get tasksUnavailable =>
      'Les tâches ne sont pas disponibles pour le moment';

  @override
  String get tasksActive => 'Actif';

  @override
  String get tasksFinished => 'Terminé';

  @override
  String get cancel => 'Annuler';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Reprendre';

  @override
  String get retry => 'Réessayer';

  @override
  String get clearFinished => 'Effacer les terminés';

  @override
  String get sourcesRepositories => 'Sources d\'applications';

  @override
  String get sourcesRepositoriesBody =>
      'Lorsque la même application provient de plusieurs sources, la source listée en haut l\'emporte.';

  @override
  String priority(int value) {
    return 'Priorité $value';
  }

  @override
  String get sourcesProviders => 'Types de sources';

  @override
  String get sourcesProvidersBody =>
      'Les types de sites Web et de services que UpgradeAll peut vérifier pour les mises à jour.';

  @override
  String get sourcesGenerate => 'Ajouter des applications automatiquement';

  @override
  String get sourcesGenerateBody =>
      'Scanner les applications installées, F-Droid ou GitHub et les ajouter';

  @override
  String get repositoryLocal => 'Ajouté sur cet appareil';

  @override
  String get repositoryOfficial => 'Catalogue officiel d\'applications';

  @override
  String get repositoryAutogen => 'Généré depuis votre appareil';

  @override
  String get repositoryOther => 'Autre source';

  @override
  String get loading => 'Chargement…';

  @override
  String get errorTitle => 'Une erreur est survenue';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get themeMode => 'Thème';

  @override
  String get themeSystem => 'Suivre le système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get dynamicColor => 'Couleur dynamique';

  @override
  String get dynamicColorBody =>
      'Utiliser les couleurs du fond d\'écran (Material You) lorsque la plateforme les fournit';

  @override
  String get language => 'Langue';

  @override
  String get languageSystem => 'Suivre le système';

  @override
  String get settingsUpdates => 'Mises à jour';

  @override
  String get backgroundChecks => 'Vérifications en arrière-plan';

  @override
  String get backgroundChecksBody =>
      'Vérifier périodiquement les applications suivies pour les mises à jour.';

  @override
  String get notifyUpdates => 'Avertir des mises à jour';

  @override
  String get settingsData => 'Données et migration';

  @override
  String get nodeIdTitle => 'ID de nœud de cet appareil';

  @override
  String get nodeIdEdit => 'Afficher ou modifier l’UUID de cet appareil';

  @override
  String get nodeIdRandom => 'Générer un ID aléatoire';

  @override
  String get nodeIdConfirm => 'Confirmer';

  @override
  String get nodeIdInvalid =>
      'Saisissez un UUIDv4 valide ou générez un ID aléatoire.';

  @override
  String get nodeIdUnavailable =>
      'Impossible de lire l’ID actuel. Confirmez un nouvel ID pour le remplacer.';

  @override
  String get nodeIdError => 'Échec de l’opération sur l’ID de nœud. Réessayez.';

  @override
  String get nodeIdSaved => 'ID de nœud enregistré.';

  @override
  String get backupNodeIdNote =>
      'Les sauvegardes incluent l’ID de nœud de cet appareil. Sa restauration est facultative.';

  @override
  String get restoreNodeId => 'Restaurer l’ID de nœud ?';

  @override
  String get restoreNodeIdHelp => 'Quand restaurer l’ID ?';

  @override
  String get restoreNodeIdUse =>
      'Ne restaurez l’ID que si vous remplacez l’ancien appareil ou le restaurez à partir d’une sauvegarde.';

  @override
  String get nodeIdWarning =>
      'N’utilisez pas le même ID sur deux appareils. Cela peut entraîner un comportement imprévisible.';

  @override
  String get restoreBackupTitle => 'Restaurer la sauvegarde ?';

  @override
  String get restoreBackupAction => 'Restaurer';

  @override
  String get restoreBackupBody =>
      'Les fichiers de configuration de Getter correspondants seront écrasés. Les fichiers absents de la sauvegarde seront conservés.';

  @override
  String restoreBackupFiles(int count) {
    return 'Fichiers : $count';
  }

  @override
  String get logs => 'Journaux';

  @override
  String get logsEmpty => 'Pas de journaux pour le moment';

  @override
  String get settingsAbout => 'À propos';

  @override
  String get aboutBody =>
      'Garde vos applications à jour, comme le fait un magasin d\'applications.';

  @override
  String get previewBadge => 'Aperçu';

  @override
  String get addPackageInputLabel => 'Lien ou nom du paquet de l\'application';

  @override
  String get addPackageInputHint =>
      'https://github.com/owner/repo · android/app/org.fdroid.fdroid';

  @override
  String addPackageDetected(String provider) {
    return 'Source reconnue : $provider';
  }

  @override
  String get addPackageUnknown => 'Aucune source ne reconnaît cela';

  @override
  String get addPackageContinue => 'Continuer';

  @override
  String get addPackageOtherWays => 'Autres façons d\'ajouter';

  @override
  String get addScanInstalled => 'Scanner les applications installées';

  @override
  String get addScanInstalledBody =>
      'Comparer les applications sur cet appareil avec F-Droid et d\'autres catalogues';

  @override
  String get addFromGithub => 'Depuis un dépôt GitHub';

  @override
  String get addFromGithubBody => 'Suivre les versions de owner/repo';

  @override
  String get devices => 'Appareils';

  @override
  String get devicesBody =>
      'Enregistrer une adresse ne lance pas de connexion à l’appareil. Supprimer l’adresse ne rompt pas le jumelage.';

  @override
  String get addDevice => 'Ajouter un appareil';

  @override
  String get deviceInventory => 'Inventaire enregistré';

  @override
  String get deviceInventoryUnknown =>
      'Aucun inventaire enregistré pour cet appareil.';

  @override
  String get deviceInventoryEmpty => 'L’inventaire enregistré est vide.';

  @override
  String get deviceInventoryError =>
      'Impossible de lire l’inventaire enregistré.';

  @override
  String get deviceInventoryStale =>
      'Cette copie locale n’est peut-être plus à jour.';

  @override
  String deviceInventoryCaptured(String time, int revision) {
    return 'Relevé : $time · Révision $revision';
  }

  @override
  String deviceInventoryVersions(String installed, String latest) {
    return 'Version installée : $installed · Dernière version : $latest';
  }

  @override
  String deviceInventoryEffective(String version) {
    return 'Version installée retenue pour la comparaison : $version';
  }

  @override
  String get deviceUnpair => 'Déjumeler';

  @override
  String get deviceUnpairWarning =>
      'Cet appareil révoquera l’accès de l’autre appareil et mettra fin à l’abonnement à son inventaire. Les adresses enregistrées seront supprimées par défaut.';

  @override
  String get deviceUnpairKeepAddresses =>
      'Conserver les adresses pour un jumelage ultérieur';

  @override
  String get deviceSubscription => 'Abonnement à l’inventaire';

  @override
  String get deviceSubscriptionHint =>
      'Abonnez-vous ici pour demander l’inventaire de l’appareil jumelé. L’autre appareil doit autoriser l’accès séparément. Le désabonnement conserve toute copie locale existante.';

  @override
  String get deviceSubscribed => 'Abonnement actif';

  @override
  String get deviceNotSubscribed => 'Aucun abonnement';

  @override
  String get deviceSubscribe => 'S’abonner';

  @override
  String get deviceUnsubscribe => 'Se désabonner';

  @override
  String get deviceSubscriptionError =>
      'Impossible de confirmer l’état de l’abonnement. Rouvrez l’abonnement pour le vérifier.';

  @override
  String get devicePermissions => 'Autorisations de l’appareil';

  @override
  String get devicePermissionsHint =>
      'Choisissez ce que l’appareil jumelé peut faire ici. Décochez tout pour conserver le jumelage sans autoriser l’accès.';

  @override
  String get devicePermissionsSaveError =>
      'Impossible de confirmer la modification. Rouvrez les autorisations de l’appareil pour vérifier les réglages actuels.';

  @override
  String get peerReconcileTitle => 'Intervalle de vérification des inventaires';

  @override
  String get peerReconcileHint =>
      'Vérifie les inventaires auxquels vous êtes abonné sur les appareils connectés. Ce réglage ne lance aucune connexion.';

  @override
  String get peerReconcileSeconds => 'Intervalle en secondes';

  @override
  String get peerReconcileOff =>
      'Saisissez 0 pour désactiver les vérifications périodiques. Les vérifications à la connexion et à chaque notification de modification restent actives.';

  @override
  String get peerReconcileInvalid =>
      'Saisissez un entier compris entre 0 et 4294967295.';

  @override
  String get peerReconcileError =>
      'Impossible de confirmer l’intervalle. Rouvrez ce réglage pour vérifier la valeur enregistrée.';

  @override
  String get pairingDefaults => 'Autorisations de jumelage par défaut';

  @override
  String get pairingSelection => 'Vérifier l’appareil et les autorisations';

  @override
  String get pairingDefaultsHint =>
      'Choisissez les autorisations cochées par défaut pour les nouveaux appareils. Les autorisations existantes ne changent pas.';

  @override
  String get pairingSelectionHint =>
      'Comparez les deux empreintes avec celles de l’autre appareil. Choisissez ce que l’autre appareil peut faire ici.';

  @override
  String get pairingLocalFingerprint => 'Cet appareil · SHA-256';

  @override
  String get pairingPeerFingerprint => 'Autre appareil · SHA-256';

  @override
  String get pairingScan => 'Scanner le code QR';

  @override
  String get pairingScanMatch =>
      'L’empreinte de l’autre appareil correspond. Vérifiez aussi la vôtre sur cet appareil.';

  @override
  String get pairingScanMismatch =>
      'Ce code ne correspond pas à l’empreinte de l’autre appareil. Si les empreintes diffèrent, ne procédez pas à l’association.';

  @override
  String get pairingScanUnavailable =>
      'Aucun résultat. Vérifiez les empreintes manuellement ou réessayez.';

  @override
  String get pairingVerified =>
      'J’ai vérifié les deux empreintes sur l’autre appareil.';

  @override
  String get pairingInventory => 'Lire la liste des applis de cet appareil';

  @override
  String get pairingCache => 'Mettre en cache les données partagées';

  @override
  String get pairingForward =>
      'Relayer les données (compatibilité uniquement, inutile pour le routage)';

  @override
  String get pairingControl => 'Demander des actions à distance';

  @override
  String get pairingContinue => 'Confirmer le jumelage';

  @override
  String get pairingLoadError =>
      'Impossible de charger les autorisations de jumelage.';

  @override
  String get pairingSaveError =>
      'Impossible d’enregistrer les autorisations par défaut.';

  @override
  String get deviceName => 'Nom de l\'appareil';

  @override
  String get deviceAddress => 'Adresse (host:port)';

  @override
  String get devicePair => 'Jumeler';

  @override
  String get deviceSaveLater => 'Enregistrer l’adresse seule';

  @override
  String get editDevice => 'Modifier l’appareil';

  @override
  String get devicePending => 'Indisponible · Jumelage en attente';

  @override
  String get devicePaired => 'Jumelé · État de connexion inconnu';

  @override
  String get removeDeviceAddress => 'Supprimer l’adresse et garder le jumelage';

  @override
  String get devicePairError =>
      'Jumelage indisponible. Rien n’a été enregistré. Pour conserver uniquement l’adresse, choisissez « Enregistrer l’adresse seule ».';

  @override
  String get peerUnreachable =>
      'Appareil inaccessible. Rien n’a été enregistré. Pour conserver uniquement l’adresse, choisissez « Enregistrer l’adresse seule ».';

  @override
  String get deviceIdentityMismatch =>
      'L’identité de l’appareil ne correspond pas. Vérifiez l’appareil et sa clé.';

  @override
  String get deviceBindingMismatch =>
      'Les enregistrements de jumelage diffèrent. Vérifiez à nouveau les deux empreintes sur chaque appareil.';

  @override
  String get deviceUnconfirmed =>
      'Jumelage non confirmé. Vérifiez les deux appareils avant de réessayer.';

  @override
  String get deviceInvalid =>
      'Vérifiez le nom et l’adresse de l’appareil (host:port).';

  @override
  String get deviceLoadError => 'Impossible de charger la liste des appareils.';

  @override
  String get deviceSaveError =>
      'Impossible d’enregistrer les modifications apportées à l’appareil.';

  @override
  String get deviceRpcUrl => 'Adresse de l\'appareil';

  @override
  String get localEndpoint => 'Sur cet appareil';

  @override
  String get removeDevice => 'Supprimer l\'appareil';

  @override
  String get add => 'Ajouter';

  @override
  String deviceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count appareils',
      one: '1 appareil',
    );
    return '$_temp0';
  }

  @override
  String get grantAll => 'Tout accorder';

  @override
  String get grantAllPending => 'Tout accorder en attente';

  @override
  String get authorizeAndUpdate => 'Autoriser et mettre à jour';

  @override
  String get grantConfirmTitle => 'Accorder ces autorisations ?';

  @override
  String get grantConfirmBody =>
      'Rien n\'est accordé tant que vous ne confirmez pas. Les sources intégrées ne sont pas pré-autorisées.';

  @override
  String get permissionGranted => 'Accordé';

  @override
  String get permissionPending => 'En attente';

  @override
  String revokePermission(String name) {
    return 'Révoquer $name';
  }

  @override
  String get grantBuiltinSources => 'Accorder les sources intégrées';

  @override
  String get builtinSourcesBody =>
      'GitHub et F-Droid nécessitent la même autorisation que toute autre source. Ils ne sont pas pré-autorisés.';

  @override
  String get sourceRequestedPermissions => 'Autorisations demandées';

  @override
  String get sourceKindBuiltin => 'Intégré';

  @override
  String get sourceKindExtra => 'Supplémentaire';

  @override
  String get settingsConfiguration => 'Paramètres avancés et scripts';

  @override
  String get configurationTitle => 'Paramètres avancés';

  @override
  String get configurationBody =>
      'Canaux de mise à jour, paramètres de téléchargement, listes d\'applications et scripts personnalisés.';

  @override
  String get configRpcUnavailableTitle =>
      'Les paramètres ne sont pas disponibles';

  @override
  String get configRpcUnavailableBody =>
      'Connectez-vous à un service UpgradeAll en cours pour modifier les paramètres, gérer les scripts ou synchroniser les sources.';

  @override
  String get configModeSimple => 'Simple';

  @override
  String get configModeAdvanced => 'Avancé';

  @override
  String get configReadonly => 'Lecture seule';

  @override
  String get configAdvancedCardTitle => 'Édition avancée';

  @override
  String configAdvancedCardBody(String path) {
    return '$path a été personnalisé manuellement, donc les contrôles simples sont cachés pour préserver vos modifications.';
  }

  @override
  String get configOpenRawFile => 'Ouvrir dans l\'éditeur';

  @override
  String get configOpenFile => 'Ouvrir le fichier';

  @override
  String get configConflictBanner =>
      'Ce fichier a été modifié ailleurs. Rechargez-le avant de l\'enregistrer.';

  @override
  String get configReload => 'Recharger';

  @override
  String get configSave => 'Enregistrer';

  @override
  String configSaved(String path) {
    return 'Enregistré $path';
  }

  @override
  String get configRawEditorSlice2bNote =>
      'Éditeur de texte brut qui vous avertit si le fichier a été modifié ailleurs.';

  @override
  String get configValidationErrors => 'Problèmes détectés';

  @override
  String get configMakeConfSection => 'Paramètres généraux de mise à jour';

  @override
  String get configFilesSection => 'Fichiers de paramètres';

  @override
  String get configAcceptKeywords => 'Mettre à jour les canaux';

  @override
  String get configFeatures => 'Options supplémentaires';

  @override
  String get configFeatureLocked => 'Toujours activé';

  @override
  String get configMakeOpts => 'Téléchargements et constructions parallèles';

  @override
  String configMakeOptsOutOfRange(String raw, int max) {
    return 'Valeur actuelle $raw dépasse le maximum du curseur $max et est conservée intacte jusqu\'à ce que vous la modifiiez.';
  }

  @override
  String configMakeOptsCurrent(String raw) {
    return 'Actuel : $raw';
  }

  @override
  String get configMirrors => 'Miroirs de téléchargement';

  @override
  String get configAddMirror => 'Ajouter l\'URL du miroir';

  @override
  String get configProxySection => 'Proxy';

  @override
  String get configHttpProxy => 'Proxy HTTP';

  @override
  String get configHttpsProxy => 'Proxy HTTPS';

  @override
  String get configSaveProxy => 'Enregistrer le proxy';

  @override
  String get configHooksTitle => 'Scripts personnalisés';

  @override
  String get configHooksBody =>
      'Scripts qui s\'exécutent automatiquement à certains moments, comme après la synchronisation des sources ou l\'installation d\'une application. Vous pouvez activer ou désactiver des fichiers entiers ou des étapes individuelles.';

  @override
  String get configHooksExposedPhases =>
      'Moments où les scripts peuvent s\'exécuter';

  @override
  String get configHooksEmpty => 'Pas encore de scripts personnalisés.';

  @override
  String get configHooksFileEnabled => 'Fichier activé';

  @override
  String get configHooksFileHidden => 'Désactivé';

  @override
  String get configHooksMayAbort => 'Peut arrêter l\'opération';

  @override
  String get configEntriesEmpty => 'Rien ici pour le moment.';

  @override
  String get configAddAtom => 'Ajouter une application';

  @override
  String get configAddSet => 'Ajouter un ensemble';

  @override
  String get configSetName => 'Nom de l\'ensemble';

  @override
  String get configAtomLabel =>
      'Nom du paquet d\'application (par ex. android/app/org.example)';

  @override
  String get configTags => 'Étiquettes';

  @override
  String get configAddTag => 'Ajouter une étiquette';

  @override
  String get configTagFavorite => 'Favori';

  @override
  String get configNotes => 'Notes';

  @override
  String get configEditNote => 'Modifier la note';

  @override
  String get configNoteHint => 'Laisser vide pour supprimer la note';

  @override
  String configEntryVersion(String version) {
    return 'Version : $version';
  }

  @override
  String configEntryPinned(String version) {
    return 'Épinglé : $version';
  }

  @override
  String get configMaskNotice =>
      'Les applications ignorées sont sautées lors de la vérification des mises à jour. Cela est distinct de l’épinglage d’une version.';

  @override
  String get configWorld => 'Applications suivies';

  @override
  String get configWorldSets => 'Groupes d’applications';

  @override
  String get configWorldSetsHint => 'Groupes nommés d’applications suivies.';

  @override
  String get configRepoSync => 'Sources de synchronisation';

  @override
  String get configRepoSyncRunning => 'Synchronisation des sources…';

  @override
  String configRepoSyncDone(int synced, int skipped, int failed) {
    return 'Synchronisé $synced · Sauté $skipped · Échec $failed';
  }

  @override
  String get configRepoSyncPartialFailure =>
      'Certaines sources n’ont pas pu être synchronisées';

  @override
  String get configRepoSyncSynced => 'Synchronisé';

  @override
  String get configRepoSyncSkipped => 'Sauté';

  @override
  String get configRepoSyncFailed => 'Échec';

  @override
  String get configRepoSyncChanged => 'Modifié';

  @override
  String get configRepoSyncEmpty => 'Aucune source n’a été synchronisée.';

  @override
  String configLoadFailed(String error) {
    return 'Échec du chargement : $error';
  }

  @override
  String get configClose => 'Fermer';

  @override
  String get configCancel => 'Annuler';

  @override
  String get configDelete => 'Supprimer';

  @override
  String configLine(int line) {
    return 'Ligne $line';
  }

  @override
  String configSavedFormatted(String path) {
    return 'Enregistré et formaté $path';
  }

  @override
  String get configEditorUndo => 'Annuler';

  @override
  String get configEditorRedo => 'Rétablir';

  @override
  String get configEditorWrap => 'Retour à la ligne';

  @override
  String get configEditorComplete => 'Terminé';

  @override
  String get configEditorDocs => 'Docs';

  @override
  String get configEditorCheck => 'Vérifier';

  @override
  String get configEditorFormatOnSave => 'Format (U8)';

  @override
  String get configEditorFormatOnSaveNote =>
      'Lorsque vous enregistrez, le fichier est nettoyé automatiquement (indentation, guillemets et fins de ligne cohérents).';

  @override
  String get configEditorNoDiagnostics => 'Aucun problème';

  @override
  String configEditorErrorCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erreurs',
      one: '1 erreur',
    );
    return '$_temp0';
  }

  @override
  String configEditorWarningCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avertissements',
      one: '1 avertissement',
    );
    return '$_temp0';
  }

  @override
  String configEditorCursorPos(int line, int column) {
    return 'Ln $line, Col $column';
  }

  @override
  String get configEditorNoCompletions => 'Aucune suggestion au curseur.';

  @override
  String get configEditorNoHover => 'Aucune description pour cet emplacement.';

  @override
  String get configEditorHoverType => 'Type';

  @override
  String get configEditorHoverDefault => 'Par défaut';

  @override
  String get configEditorHoverInvariants => 'Règles';

  @override
  String get configEditorSyntaxLua => 'Script';

  @override
  String get configEditorSyntaxIni => 'Fichier de paramètres';

  @override
  String get configEditorSyntaxDiff => 'Modifications';

  @override
  String get configEditorSyntaxPortage => 'Liste des applications';

  @override
  String get configEditorSyntaxPlain => 'Texte brut';

  @override
  String get pending => 'En attente…';

  @override
  String get preparing => 'Préparation…';

  @override
  String get verifying => 'Vérification…';

  @override
  String get paused => 'En pause';

  @override
  String etaRemaining(String eta) {
    return '$eta restant';
  }

  @override
  String get speedStalled => 'En attente des données…';

  @override
  String get setupSectionTitle => 'Configuration de la source';

  @override
  String get setupSectionBody =>
      'Configurez les sources intégrées et tierces. La connexion est optionnelle, et les mots de passe enregistrés restent dans le stockage sécurisé de cet appareil.';

  @override
  String get setupPrivacyNone => 'Aucun compte';

  @override
  String get setupPrivacyAnonymous => 'Anonyme';

  @override
  String get setupPrivacyAccount => 'Compte';

  @override
  String get setupStateReady => 'Prêt';

  @override
  String get setupStateUnconfigured => 'Nécessite une configuration';

  @override
  String get setupStateNeedsReauth => 'Nécessite une connexion';

  @override
  String get setupStateRateLimited => 'Limité par taux';

  @override
  String get setupStateNeedsRoot => 'Nécessite un accès root';

  @override
  String get setupStateUnavailable => 'Indisponible';

  @override
  String get setupStateError => 'Erreur';

  @override
  String setupRetryAfter(int seconds) {
    return 'Réessayer dans ${seconds}s';
  }

  @override
  String get setupRecommended => 'Recommandé';

  @override
  String get setupQuickStart => 'Activer sans connexion';

  @override
  String get setupConfigure => 'Configurer';

  @override
  String get setupSwitchMode => 'Changer la méthode de connexion';

  @override
  String get setupReset => 'Réinitialiser';

  @override
  String setupResetConfirmTitle(String provider) {
    return 'Réinitialiser $provider?';
  }

  @override
  String get setupResetConfirmBody =>
      'Efface les informations de connexion enregistrées et réinitialise cette source.';

  @override
  String setupResetDone(String provider) {
    return '$provider réinitialiser';
  }

  @override
  String setupQuickStartDone(String provider) {
    return '$provider est prêt';
  }

  @override
  String get setupThirdPartyBadge => 'Tiers';

  @override
  String get setupEmpty =>
      'Aucune source ne peut être configurée pour le moment.';

  @override
  String setupLoadFailed(String error) {
    return 'Impossible de charger la configuration de la source : $error';
  }

  @override
  String setupStepRunning(String action) {
    return 'En cours d\'exécution $action…';
  }

  @override
  String get setupStepRun => 'Exécuter';

  @override
  String get setupFieldRequired => 'Ce champ est obligatoire.';

  @override
  String get setupFieldInvalidPattern =>
      'La valeur ne correspond pas au format requis.';

  @override
  String get setupFieldHelpLink => 'Lien d\'aide';

  @override
  String get setupCopy => 'Copier';

  @override
  String get setupCopied => 'Copié';

  @override
  String get setupCopyUrl => 'Copier l\'URL';

  @override
  String get setupOpenWebSignIn => 'Ouvrir la connexion';

  @override
  String get setupWebLoginCancelled =>
      'La connexion a été annulée. Vous pouvez réessayer à tout moment.';

  @override
  String get setupWebLoginUnavailable =>
      'La connexion via WebView intégré n\'est pas disponible sur cet hôte. Copiez l\'URL pour terminer à l\'extérieur, puis continuez.';

  @override
  String get setupDeviceCodeLabel => 'Code de vérification';

  @override
  String setupDeviceExpiresIn(int seconds) {
    return 'Expire dans ${seconds}s';
  }

  @override
  String setupDevicePollInterval(int seconds) {
    return 'Vérifie toutes les ${seconds}s';
  }

  @override
  String get setupHostCapabilityOptional => 'Facultatif';

  @override
  String get setupHostCapabilityCheck => 'Vérifier cet appareil';

  @override
  String get setupHostCapabilityGranted => 'Disponible sur cet appareil';

  @override
  String get setupHostCapabilityMissing => 'Non disponible sur cet appareil';

  @override
  String get setupChoiceRequired => 'Sélectionnez une option pour continuer.';

  @override
  String get setupRetry => 'Réessayer';

  @override
  String setupUseFallback(String mode) {
    return 'Passer à $mode';
  }

  @override
  String get setupDone => 'Terminé';

  @override
  String get setupClose => 'Fermer';

  @override
  String get setupPreferences => 'Préférences';

  @override
  String get setupCapabilities => 'Capacités';

  @override
  String get setupActiveMode => 'Méthode de connexion actuelle';

  @override
  String setupErrorCode(String code) {
    return 'Code d\'erreur : $code';
  }

  @override
  String get setupStoredSecretsNotice =>
      'Les mots de passe et les clés de connexion vont directement dans le stockage sécurisé de cet appareil et ne sont jamais écrits dans des fichiers de paramètres en clair.';

  @override
  String get setupRefresh => 'Actualiser';

  @override
  String get logsEmptyBody =>
      'L\'activité provenant des vérifications de mise à jour, des téléchargements et des synchronisations apparaît ici.';

  @override
  String get logsUnavailable =>
      'Les journaux d\'activité ne sont pas disponibles sur cette connexion.';

  @override
  String get logsRefresh => 'Recharger les journaux';

  @override
  String get logsTail => 'Charger de nouveaux journaux';

  @override
  String get logsCopy => 'Copier les journaux';

  @override
  String get logsClear => 'Effacer les journaux';

  @override
  String get logsClearConfirmTitle => 'Effacer les journaux ?';

  @override
  String get logsClearConfirmBody =>
      'Cela supprime tous les messages de journal stockés en mémoire.';

  @override
  String get logsCancel => 'Annuler';

  @override
  String logsCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages de journal',
      one: '1 message de journal',
    );
    return 'Effacé $_temp0';
  }

  @override
  String logsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages de journal',
      one: '1 message de journal',
    );
    return 'Copié $_temp0';
  }

  @override
  String get logsLevelAll => 'Tout';

  @override
  String get logsLevelInfo => 'Info et supérieur';

  @override
  String get logsLevelWarn => 'Avertissements et erreurs';

  @override
  String get logsLevelError => 'Erreurs uniquement';

  @override
  String get logsSearchHint => 'Filtrer par cible, message ou champs';

  @override
  String logsStats(int buffered, int capacity) {
    return '$buffered de $capacity en mémoire tampon';
  }

  @override
  String logsDropped(int count) {
    return '$count supprimé depuis le dernier relevé';
  }

  @override
  String get logsLoadFailed => 'Impossible de charger les journaux';

  @override
  String get logsRetry => 'Réessayer';

  @override
  String get logsNoMatch => 'Aucun journal ne correspond aux filtres actuels';

  @override
  String get filterMagisk => 'Magisk';

  @override
  String get magiskTrackedHeader => 'Modules Magisk suivis';

  @override
  String get magiskInstalledHeader => 'Modules installés non suivis';

  @override
  String get magiskNoTracked => 'Aucun module Magisk suivi.';

  @override
  String get magiskRefresh => 'Actualiser les modules installés';

  @override
  String get magiskUnavailableTitle => 'Modules installés indisponibles';

  @override
  String get magiskUnavailableBody =>
      'Les modules installés Magisk/KernelSU/APatch ne peuvent être listés que sur un appareil Android rooté avec un gestionnaire de modules. Les modules Magisk suivis sont toujours affichés ci-dessus.';

  @override
  String get magiskInstalledEmpty => 'Aucun module Magisk n\'est installé.';

  @override
  String get magiskAllInstalledTracked =>
      'Chaque module installé est déjà suivi.';

  @override
  String get magiskInstalledOnDevice => 'Installé';

  @override
  String get magiskEnabled => 'Activé';

  @override
  String get magiskDisabled => 'Désactivé';

  @override
  String get magiskPendingReboot => 'Redémarrage en attente';

  @override
  String get magiskRemoveMarked => 'Marqué pour suppression';

  @override
  String get magiskNotTracked => 'Non suivi';

  @override
  String get trackingOptionsTitle => 'Préférences de mise à jour';

  @override
  String get trackingUnavailable =>
      'Les préférences de mise à jour ne sont pas disponibles sur cette connexion.';

  @override
  String get trackingLoadFailed =>
      'Impossible de charger les préférences de mise à jour';

  @override
  String get trackingNotTracked =>
      'Cette application n\'est pas suivie, elle n\'a donc pas de préférences de mise à jour.';

  @override
  String trackingSaveFailed(String error) {
    return 'Impossible d\'enregistrer : $error';
  }

  @override
  String get trackingPinTitle => 'Définir manuellement la version actuelle';

  @override
  String get trackingPinBody =>
      'Si UpgradeAll ne peut pas lire correctement la version installée de cette application, saisissez la version que vous avez actuellement. UpgradeAll la comparera lors de la recherche de mises à jour. Cela n\'arrête pas les mises à jour.';

  @override
  String get trackingPinLabel => 'Version actuelle';

  @override
  String get trackingPinSet => 'Enregistrer la version';

  @override
  String get trackingPinClear => 'Utiliser la version détectée';

  @override
  String get trackingPinInvalid => 'Entrez une version sans espaces.';

  @override
  String get trackingEntryMissing =>
      'Impossible de trouver où cette application est suivie.';

  @override
  String get trackingBetaTitle => 'Inclure les versions bêta';

  @override
  String get trackingBetaBody =>
      'Proposer également les versions bêta de cette application comme mises à jour.';

  @override
  String get trackingPrereleaseTitle => 'Inclure les versions préliminaires';

  @override
  String get trackingPrereleaseBody =>
      'Proposez également des versions d\'aperçu (pré-version) de cette application. Les versions bêta et d\'aperçu sont choisies séparément.';

  @override
  String get trackingMaskTitle =>
      'Ignorer les mises à jour pour cette application';

  @override
  String get trackingMaskBody =>
      'Arrêter d\'offrir des mises à jour pour cette application. Vous pouvez réactiver cela à tout moment.';

  @override
  String get trackingMaskInherited =>
      'Les mises à jour pour cette application sont ignorées à cause d\'une règle générale. Modifiez-la dans l\'éditeur de texte.';

  @override
  String get trackingTagsLabel => 'Étiquettes';

  @override
  String get trackingTagsHelp => 'Séparez les étiquettes par des virgules.';

  @override
  String get trackingNoteLabel => 'Remarque';

  @override
  String get trackingSaveTagsNotes =>
      'Enregistrer les étiquettes et la remarque';

  @override
  String get trackingOpenInEditor => 'Ouvrir dans l\'éditeur de texte';

  @override
  String trackingAdvancedFile(String path) {
    return 'Les paramètres pour $path ont été personnalisés manuellement';
  }

  @override
  String get trackingAdvancedBody =>
      'Les contrôles simples sont masqués pour les paramètres édités manuellement. Modifiez-les dans l\'éditeur de texte.';

  @override
  String get discoverTitle => 'Découvrir les applications';

  @override
  String get discoverReload => 'Recharger';

  @override
  String get discoverSearchHint =>
      'Rechercher des applications à partir de vos sources';

  @override
  String get discoverCategoryCoolapk => 'CoolApk';

  @override
  String get discoverTrack => 'Suivre';

  @override
  String get discoverUntrack => 'Ne plus suivre';

  @override
  String get discoverTrackedBadge => 'Suivi';

  @override
  String discoverTracked(String name) {
    return 'Maintenant suivi $name';
  }

  @override
  String discoverUntracked(String name) {
    return 'Arrêt du suivi $name';
  }

  @override
  String discoverResultCount(int visible, int total) {
    return '$visible de $total applications';
  }

  @override
  String get discoverNoMatches => 'Aucune application ne correspond';

  @override
  String get discoverEmptyTitle =>
      'Aucune application de vos sources pour le moment';

  @override
  String get discoverEmptyBody =>
      'Ajouter et synchroniser la source d\'application officielle pour parcourir ses applications.';

  @override
  String get discoverEmptyConfiguredBody =>
      'La source officielle est configurée, mais aucune application n\'a été trouvée. Synchronisez-la, puis rechargez.';

  @override
  String get discoverUnavailableTitle => 'Impossible de parcourir les sources';

  @override
  String get discoverUnavailableBody =>
      'Cette connexion ne peut pas lister les applications de vos sources.';

  @override
  String get discoverLoadFailed =>
      'Impossible de charger les applications de vos sources';

  @override
  String get discoverOfficialTitle => 'Source d\'applications officielle';

  @override
  String get discoverOfficialBody =>
      'Ajoutez la source officielle de l\'application UpgradeAll (DUpdateSystem/UpgradeAll-rules) et synchronisez-la.';

  @override
  String get discoverOfficialConfigured => 'Ajouté';

  @override
  String get discoverOfficialAdd => 'Ajouter et synchroniser';

  @override
  String get discoverOfficialSync => 'Synchroniser';

  @override
  String discoverOfficialAdded(String alias) {
    return 'Ajouté et synchronisé $alias';
  }

  @override
  String discoverOfficialSynced(String alias) {
    return 'Synchronisé $alias';
  }

  @override
  String discoverOfficialSyncFailed(String alias, String error) {
    return 'Synchronisation de $alias échouée : $error';
  }

  @override
  String get discoverRepoSynced => 'synchronisé';

  @override
  String get discoverRepoNotSynced => 'non synchronisé';

  @override
  String discoverRepoBranch(String branch) {
    return 'branche $branch';
  }

  @override
  String discoverRepoBranchMismatch(String actual, String expected) {
    return 'Cette source est activée $actual, mais elle est configurée pour suivre $expected. Synchronisez pour changer.';
  }

  @override
  String discoverRepoPackageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count applications',
      one: '1 application',
    );
    return '$_temp0';
  }

  @override
  String discoverInvalidPackages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count applications n\'ont pas pu être lues',
      one: '1 application n\'a pas pu être lue',
    );
    return '$_temp0';
  }

  @override
  String get authorizePermission => 'Autoriser';

  @override
  String get permissionNameNetwork => 'Accès réseau';

  @override
  String permissionNameNetworkHost(String host) {
    return 'Accès réseau à $host';
  }

  @override
  String permissionNameSource(String source) {
    return 'Utiliser la source $source';
  }

  @override
  String permissionNameBridge(String bridge) {
    return 'Utilisation de la $bridge pont';
  }

  @override
  String permissionNameOther(String id) {
    return 'Autorisation $id';
  }

  @override
  String get permissionRequiredNetwork =>
      'Autorisation d\'accès réseau requise';

  @override
  String permissionRequiredNamed(String names) {
    return 'Autorisation requise : $names';
  }

  @override
  String get permissionRequiredGeneric => 'Autorisation requise';

  @override
  String permissionRequiredTapToAuthorize(String summary) {
    return '$summary. Appuyez sur Autoriser pour examiner et accorder cette permission.';
  }

  @override
  String get permissionRequiredDetailBody =>
      'Ce package ne peut pas être vérifié tant que vous n\'avez pas accordé la permission manquante. Rien n\'est accordé tant que vous n\'avez pas confirmé.';

  @override
  String get authorizeAttention => 'Autoriser';

  @override
  String get summaryNeedsIntervention => 'Action requise';

  @override
  String summaryNeedsAttentionBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paquets nécessitent une intervention',
      one: '1 package nécessite une attention',
    );
    return '$_temp0';
  }

  @override
  String get autogenPasteUrlQuickFill =>
      'Coller l\'URL pour remplissage rapide';

  @override
  String get autogenSupportedSources => 'Ajouter depuis';

  @override
  String get autogenGithubSource => 'Projet GitHub';

  @override
  String get autogenGitlabSource => 'Projet GitLab';

  @override
  String get autogenCodebergSource => 'Projet Codeberg';

  @override
  String get autogenGiteaSource => 'Projet Gitea / Forgejo';

  @override
  String get autogenGitSource => 'Dépôt Git (tags / .zip)';

  @override
  String get autogenGitSourceBody =>
      'Suivre les tags du dépôt Git distant et télécharger le code source dans une archive .zip';

  @override
  String get autogenGiteaHost => 'Hôte Gitea / Forgejo';

  @override
  String get autogenGitRemoteUrl => 'URL du dépôt Git distant';

  @override
  String get autogenGitRemoteUrlHelp =>
      'Compatible avec https://, http://, git://, ssh:// et git@host:owner/repo.git';

  @override
  String get autogenGitSourceIdOptional =>
      'ID de la source pour associer la clé SSH (optionnel)';

  @override
  String get autogenGitIsolatedSshKeys =>
      'Utiliser uniquement des clés SSH isolées pour cette source';

  @override
  String autogenForgeSourceBody(String forge) {
    return 'Suivre une application Android publiée dans $forge versions';
  }

  @override
  String get autogenInstalledSourceTitle => 'Applications sur cet appareil';

  @override
  String get autogenInstalledSourceBody =>
      'Trouver les applications installées que UpgradeAll peut maintenir à jour, y compris les applications de F-Droid';

  @override
  String get autogenUrlLabel => 'URL du projet';

  @override
  String get autogenUrlNotMatched =>
      'Cette URL ne correspond pas à un projet GitHub ou GitLab';

  @override
  String autogenForgeFormDescription(String forge) {
    return 'Entrez le $forge projet et le nom du package Android de son application.';
  }

  @override
  String get autogenPickInstalledApp => 'Choisissez une application installée';

  @override
  String get autogenSearchInstalledApps =>
      'Rechercher par nom d\'application ou package';

  @override
  String get autogenIncludeSystemApps => 'Inclure les applications système';

  @override
  String get autogenNoInstalledApps =>
      'Aucune application installée disponible. Vous pouvez saisir le nom du package manuellement.';

  @override
  String autogenOwnerLabel(String forge) {
    return '$forge propriétaire';
  }

  @override
  String autogenRepositoryLabel(String forge) {
    return '$forge dépôt';
  }

  @override
  String get autogenCheckRepository => 'Vérifier';

  @override
  String get autogenRepoChecking => 'Vérification…';

  @override
  String get autogenRepoExists => 'Le dépôt existe';

  @override
  String get autogenRepoNotFound => 'Dépôt introuvable';

  @override
  String get autogenRepoCheckNeedsInput =>
      'Entrez d\'abord le propriétaire et le dépôt';

  @override
  String get autogenRepoCheckFailed => 'Impossible de vérifier le dépôt';

  @override
  String get autogenGitlabHost =>
      'Hôte GitLab (optionnel, pour l\'auto-hébergement)';

  @override
  String get autogenDisplayNameOptional => 'Nom affiché (optionnel)';

  @override
  String get autogenPreview => 'Aperçu';

  @override
  String get autogenInputIncomplete =>
      'Entrez le propriétaire, le dépôt et le nom du package Android.';

  @override
  String autogenPreviewSummary(int candidates, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      candidates,
      locale: localeName,
      other: '$candidates applications à ajouter',
      one: '1 application à ajouter',
      zero: 'Aucune nouvelle application à ajouter',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: ' · $skipped non ajoutée',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get backgroundLoading =>
      'Chargement des paramètres de vérification en arrière-plan…';

  @override
  String get backgroundAndroidOnly =>
      'Les vérifications et notifications périodiques en arrière-plan sont disponibles sur Android.';

  @override
  String get backgroundInterval => 'Intervalle de vérification';

  @override
  String backgroundEveryHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Toutes les $hours heures',
      one: 'Toutes les heures',
    );
    return '$_temp0';
  }

  @override
  String get backgroundWifiOnly => 'Wi-Fi uniquement';

  @override
  String get backgroundWifiOnlyBody =>
      'Ne lancer les vérifications en arrière-plan que sur les réseaux non limités.';

  @override
  String get backgroundChargingOnly => 'Uniquement pendant la charge';

  @override
  String get backgroundNotify => 'Avertir des mises à jour';

  @override
  String get backgroundNotifyBody =>
      'Afficher une notification lorsqu\'une vérification en arrière-plan détecte des mises à jour.';

  @override
  String get backgroundNotifications => 'Notifications';

  @override
  String get backgroundNotificationsAllowed => 'Autorisé';

  @override
  String get backgroundNotificationsBlocked => 'Bloqué';

  @override
  String get backgroundNotificationsAllowedBody =>
      'UpgradeAll peut afficher les notifications de mise à jour et de téléchargement.';

  @override
  String get backgroundNotificationsBlockedBody =>
      'Les notifications sont bloquées. Les vérifications en arrière-plan continuent, mais aucune notification n\'est affichée.';

  @override
  String get backgroundAllow => 'Autoriser';

  @override
  String get backgroundWaiting => 'En attente…';

  @override
  String get backgroundRunNow => 'Vérifier maintenant';

  @override
  String get backgroundRunNowBody =>
      'Exécuter une vérification de mise à jour unique en arrière-plan.';

  @override
  String get backgroundRunScheduled =>
      'Vérification en arrière-plan programmée. Les résultats apparaissent sous forme de notification.';

  @override
  String get backgroundRunUnavailable =>
      'Les vérifications en arrière-plan ne sont pas disponibles sur cette plateforme.';

  @override
  String backgroundLastCheck(int updates, int checked) {
    String _temp0 = intl.Intl.pluralLogic(
      updates,
      locale: localeName,
      other: 'Dernière vérification : $updates mises à jour',
      one: 'Dernière vérification : 1 mise à jour',
      zero: 'Dernière vérification : pas de mises à jour',
    );
    String _temp1 = intl.Intl.pluralLogic(
      checked,
      locale: localeName,
      other: '$checked applications',
      one: '1 application',
    );
    return '$_temp0 dans $_temp1';
  }

  @override
  String backgroundLastCheckFailed(String error) {
    return 'La dernière vérification a échoué : $error';
  }

  @override
  String get installMethodTitle => 'Comment installer des applications';

  @override
  String get installMethodSystem => 'Installateur système';

  @override
  String get installMethodShizuku => 'Shizuku';

  @override
  String get installMethodRoot => 'Root';

  @override
  String get installMethodSystemBody =>
      'Android vous demande de confirmer chaque installation.';

  @override
  String get installMethodShizukuBody =>
      'Installe sans appuyer sur confirmer, en utilisant l\'application Shizuku. Pas de root nécessaire.';

  @override
  String get installMethodRootBody =>
      'Installe silencieusement en utilisant l\'accès root.';

  @override
  String get installShizukuNotReady =>
      'Shizuku est sélectionné, mais il n\'est pas encore prêt.';

  @override
  String installShizukuNotReadyDetail(String detail) {
    return 'Shizuku est sélectionné, mais il n\'est pas encore prêt : $detail';
  }

  @override
  String get installRootNotReady =>
      'Root est sélectionné, mais l\'accès root n\'est pas disponible. Les installations échoueront tant que l\'accès root n\'est pas accordé.';

  @override
  String get installShizukuTitle => 'Shizuku';

  @override
  String get installRootTitle => 'Accès root';

  @override
  String get installShizukuUnavailable =>
      'Le statut de Shizuku n\'est pas disponible sur cette plateforme.';

  @override
  String get installGrant => 'Accorder';

  @override
  String get statusReady => 'Prêt';

  @override
  String get statusPermissionRequired => 'Autorisation nécessaire';

  @override
  String get statusPermissionDenied => 'Autorisation refusée';

  @override
  String get statusNotRunning => 'Non en cours d\'exécution';

  @override
  String get statusAvailableLabel => 'Disponible';

  @override
  String get statusUnavailableLabel => 'Indisponible';

  @override
  String get shizukuReady => 'Shizuku est prêt.';

  @override
  String get shizukuReadyRoot =>
      'Shizuku est prêt (exécuté avec les droits root).';

  @override
  String get shizukuPermissionDenied =>
      'L\'autorisation Shizuku a été refusée. Autorisez UpgradeAll dans l\'application Shizuku.';

  @override
  String get shizukuPermissionRequired =>
      'Shizuku est en cours d\'exécution. Accordez l\'autorisation à UpgradeAll pour installer via Shizuku.';

  @override
  String get shizukuNotRunning =>
      'Shizuku est installé mais pas en cours d\'exécution. Démarrez Shizuku et réessayez.';

  @override
  String get shizukuNotInstalled => 'Shizuku n\'est pas installé.';

  @override
  String get installAutoDelete =>
      'Supprimer le fichier téléchargé après l\'installation';

  @override
  String get installAutoDeleteBody =>
      'Seuls les fichiers d\'installation téléchargés et enregistrés par UpgradeAll dans son propre cache de téléchargement sont supprimés, et seulement après une installation réussie.';

  @override
  String get deviceEdit => 'Modifier l\'appareil';

  @override
  String get deviceEditAction => 'Modifier';

  @override
  String get deviceViewPackages => 'Voir les applications';

  @override
  String get deviceAddressHelp =>
      'Entrez hôte:port, tcp://hôte:port ou http(s)://hôte:port';

  @override
  String get deviceTokenLabel => 'Mot de passe d\'accès (facultatif)';

  @override
  String get deviceTokenHelp =>
      'Nécessaire uniquement si l\'autre appareil requiert un mot de passe. Stocké en toute sécurité sur cet appareil.';

  @override
  String get deviceTestConnection => 'Tester la connexion';

  @override
  String get deviceInvalidAddress =>
      'Entrez une adresse de périphérique valide, par exemple tcp://192.168.1.20:7420.';

  @override
  String get deviceNameRequired => 'Entrez un nom de périphérique.';

  @override
  String deviceConnectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count applications suivies',
      one: '1 application suivie',
      zero: 'aucune application suivie',
    );
    return 'Connecté : $_temp0.';
  }

  @override
  String get discoverBrowse =>
      'Parcourir les applications à partir des sources';

  @override
  String get discoverBrowseBody =>
      'Trouvez des applications dans les sources que vous avez ajoutées et suivez-les.';

  @override
  String get setupPermissionsGranted => 'Autorisations accordées';

  @override
  String setupPermissionsPending(int count) {
    return '$count autorisations en attente';
  }

  @override
  String deviceConnectedCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count applications suivies',
      one: '1 application suivie',
      zero: 'aucune application suivie',
    );
    return 'Connecté · $_temp0';
  }

  @override
  String deviceUnreachable(String reason) {
    return 'Impossible de se connecter : $reason';
  }

  @override
  String deviceUnreachableShort(String reason) {
    return 'Impossible de se connecter · $reason';
  }

  @override
  String get deviceUnknownError => 'erreur inconnue';

  @override
  String get deviceInvalidEndpointStatus =>
      'Adresse de périphérique non valide.';

  @override
  String get deviceNotTested => 'Pas encore testé.';

  @override
  String get deviceNoPackages =>
      'Aucune application suivie sur ce périphérique.';

  @override
  String get close => 'Fermer';

  @override
  String get save => 'Enregistrer';

  @override
  String get backupLocalSection => 'Sauvegarder vers un fichier';

  @override
  String get backupLocalBody =>
      'Enregistre vos paramètres, sources, scripts personnalisés et applications suivies. Les mots de passe, clés de connexion et autres secrets sont conservés dans un stockage sécurisé sur ce périphérique et sont exclus des sauvegardes pour votre sécurité.';

  @override
  String get backupExport => 'Exporter la sauvegarde';

  @override
  String get backupRestoreFile => 'Restaurer à partir d\'un fichier';

  @override
  String get backupNeedsService =>
      'La sauvegarde n\'est pas disponible car le service UpgradeAll n\'est pas connecté.';

  @override
  String get restoreNeedsService =>
      'La restauration n\'est pas disponible car le service UpgradeAll n\'est pas connecté.';

  @override
  String get backupNothingToSave => 'Il n\'y a encore rien à sauvegarder.';

  @override
  String backupReadFailed(String error) {
    return 'Impossible de lire vos paramètres : $error';
  }

  @override
  String get backupExportCancelled => 'Exportation annulée.';

  @override
  String get backupExportFailed => 'Échec de l\'exportation.';

  @override
  String backupTextTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers',
      one: '1 fichier',
    );
    return 'Sauvegarde ($_temp0)';
  }

  @override
  String get backupTextNote =>
      'Choisir un fichier n\'est disponible que sur Android. Copiez ce texte de sauvegarde et enregistrez-le dans un endroit sûr.';

  @override
  String get backupPasteTitle => 'Coller la sauvegarde';

  @override
  String get backupPasteHint =>
      'Collez le contenu d\'un fichier de sauvegarde UpgradeAll';

  @override
  String get continueAction => 'Continuer';

  @override
  String get restoreCancelled => 'Restauration annulée.';

  @override
  String get restoreOpenFailed =>
      'Impossible d\'ouvrir le fichier de sauvegarde.';

  @override
  String get restoreConfirmTitle => 'Restaurer la sauvegarde ?';

  @override
  String restoreConfirmBody(String source, int count, String created) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers',
      one: '1 fichier',
    );
    return '$source contient $_temp0$created.\n\nLa restauration remplace les paramètres correspondants sur cet appareil. Les paramètres absents de la sauvegarde sont conservés.';
  }

  @override
  String restoreCreatedAt(String date) {
    return ' (créé $date)';
  }

  @override
  String get restoreAction => 'Restaurer';

  @override
  String get restoreSourceFile => 'La sauvegarde';

  @override
  String restoreSourceWebdav(String name) {
    return 'La sauvegarde WebDAV $name';
  }

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers',
      one: '1 fichier',
    );
    return 'Restauré $_temp0.';
  }

  @override
  String restorePartial(int restored, int failed, String details) {
    String _temp0 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored fichiers',
      one: '1 fichier',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed échec',
      one: '1 échec',
    );
    return 'Restauré $_temp0, $_temp1: $details';
  }

  @override
  String get backupInvalidEmpty => 'Le fichier est vide.';

  @override
  String get backupInvalidTooLarge =>
      'Le fichier de sauvegarde est trop volumineux.';

  @override
  String get backupInvalidJson =>
      'Ce n\'est pas une sauvegarde UpgradeAll valide (le fichier est endommagé ou n\'est pas une sauvegarde).';

  @override
  String get backupInvalidFormat =>
      'Ce n\'est pas une sauvegarde UpgradeAll valide.';

  @override
  String get backupInvalidNotBackup =>
      'Ce fichier n\'est pas une sauvegarde UpgradeAll.';

  @override
  String backupInvalidVersion(String version) {
    return 'Cette sauvegarde a été réalisée par une version plus récente d\'UpgradeAll (version $version). Mettez à jour UpgradeAll et réessayez.';
  }

  @override
  String get backupInvalidNoFiles =>
      'La sauvegarde n\'a pas de liste de fichiers.';

  @override
  String get backupInvalidBadEntry =>
      'La sauvegarde contient du contenu endommagé.';

  @override
  String get backupInvalidEntryFields =>
      'La sauvegarde contient une partie sans chemin ni contenu.';

  @override
  String backupInvalidPath(String path) {
    return 'La sauvegarde contient un fichier qui n\'appartient pas aux paramètres d\'UpgradeAll : $path';
  }

  @override
  String backupInvalidDuplicate(String path) {
    return 'La sauvegarde liste $path deux fois.';
  }

  @override
  String get backupInvalidEmptyFiles =>
      'La sauvegarde ne contient aucun fichier.';

  @override
  String get webdavSection => 'WebDAV (stockage en ligne)';

  @override
  String get webdavUnavailable =>
      'La sauvegarde WebDAV n\'est disponible que dans l\'application Android.';

  @override
  String get webdavUrl => 'Adresse du serveur';

  @override
  String get webdavPath => 'Dossier sur le serveur (facultatif)';

  @override
  String get webdavFilename => 'Nom du fichier de sauvegarde';

  @override
  String get webdavUsername => 'Nom d\'utilisateur (facultatif)';

  @override
  String get webdavPassword => 'Mot de passe (facultatif)';

  @override
  String get webdavPasswordStored =>
      'Un mot de passe est enregistré en toute sécurité sur cet appareil. Laissez vide pour le conserver.';

  @override
  String get webdavPasswordNotStored =>
      'Enregistré en toute sécurité sur cet appareil.';

  @override
  String get webdavRemovePassword => 'Supprimer le mot de passe enregistré';

  @override
  String get webdavUpload => 'Sauvegarder sur WebDAV';

  @override
  String get webdavRestore => 'Restaurer depuis WebDAV';

  @override
  String get webdavList => 'Afficher les sauvegardes';

  @override
  String get webdavSaved => 'Paramètres WebDAV enregistrés.';

  @override
  String get webdavPasswordRemoved =>
      'Mot de passe WebDAV enregistré supprimé.';

  @override
  String get webdavConnected => 'Connecté au serveur WebDAV.';

  @override
  String get webdavConnectFailed =>
      'Impossible de se connecter au serveur WebDAV.';

  @override
  String webdavUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers',
      one: '1 fichier',
    );
    return 'Sauvegarde envoyée vers WebDAV ($_temp0).';
  }

  @override
  String get webdavUploadFailed => 'Échec de l\'envoi vers WebDAV.';

  @override
  String get webdavDownloadFailed =>
      'Impossible de télécharger la sauvegarde depuis WebDAV.';

  @override
  String get webdavListFailed => 'Impossible de lister les sauvegardes WebDAV.';

  @override
  String get webdavNoBackups =>
      'Aucune sauvegarde trouvée dans le dossier WebDAV.';

  @override
  String webdavFoundBackups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count sauvegardes trouvées. Appuyez sur l’une pour la restaurer.',
      one: '1 sauvegarde trouvée. Appuyez dessus pour la restaurer.',
    );
    return '$_temp0';
  }

  @override
  String get configFileMakeConf => 'Paramètres généraux de mise à jour';

  @override
  String get configFileMakeConfBody =>
      'Mettre à jour les canaux, options supplémentaires, miroirs et proxys';

  @override
  String get configFileMakeGlobals => 'Paramètres par défaut';

  @override
  String get configFileMakeGlobalsBody =>
      'Paramètres intégrés utilisés lorsque vous n’avez pas modifié un paramètre';

  @override
  String get configFileMakeDefaults => 'Paramètres par défaut';

  @override
  String get configFileMakeDefaultsBody =>
      'Paramètres par défaut fournis par les paramètres par défaut sélectionnés';

  @override
  String get configFileEnv => 'Paramètres d’environnement';

  @override
  String get configFileEnvBody =>
      'Paramètres supplémentaires passés aux téléchargements et scripts';

  @override
  String get configFileBashrc => 'Installer des scripts';

  @override
  String get configFileBashrcBody =>
      'Scripts qui s\'exécutent pendant la préparation ou l\'installation d\'une application';

  @override
  String get configFileEnvHook => 'Scripts d\'environnement par application';

  @override
  String get configFileEnvHookBody =>
      'Scripts qui changent les paramètres pour des applications spécifiques';

  @override
  String get configFilePostsync => 'Scripts après la synchronisation';

  @override
  String get configFilePostsyncBody =>
      'Scripts qui s\'exécutent après la synchronisation des sources';

  @override
  String get configFileRepoPostsync =>
      'Scripts après la synchronisation spécifiques à une source';

  @override
  String get configFileRepoPostsyncBody =>
      'Scripts qu\'une source exécute après sa synchronisation';

  @override
  String get configFilePatch => 'Correctifs';

  @override
  String get configFilePatchBody =>
      'Modifications personnalisées appliquées aux applications avant l\'installation';

  @override
  String get configFilePackageMask => 'Applications ignorées';

  @override
  String get configFilePackageMaskBody =>
      'Applications et versions ignorées lors de la vérification des mises à jour';

  @override
  String get configFilePackageUnmask =>
      'Applications qui ne sont plus ignorées';

  @override
  String get configFilePackageUnmaskBody =>
      'Applications qui devraient recevoir de nouveau des mises à jour même si une règle générale les ignore';

  @override
  String get configFileAcceptKeywords =>
      'Canaux de mise à jour par application';

  @override
  String get configFileAcceptKeywordsBody =>
      'Quels canaux de publication chaque application accepte, tels que les versions bêta';

  @override
  String get configFilePackageUse => 'Options par application';

  @override
  String get configFilePackageUseBody =>
      'Options qui s\'appliquent uniquement à des applications spécifiques';

  @override
  String get configFilePackageEnv => 'Paramètres par application';

  @override
  String get configFilePackageEnvBody =>
      'Fichiers de paramètres utilisés uniquement pour des applications spécifiques';

  @override
  String get configFilePackageLicense => 'Licences par application';

  @override
  String get configFilePackageLicenseBody =>
      'Quelles licences sont acceptées pour des applications spécifiques';

  @override
  String get configFileMirrors => 'Miroirs de téléchargement';

  @override
  String get configFileMirrorsBody => 'Serveurs de téléchargement alternatifs';

  @override
  String get configFileWorldBody =>
      'Les applications qu\'UpgradeAll maintient à jour';

  @override
  String get configFileWorldSetsBody => 'Groupes d\'applications suivies';

  @override
  String configFileSet(String name) {
    return 'Groupe d\'applications : $name';
  }

  @override
  String get configFileSetBody => 'Applications dans ce groupe';

  @override
  String get configFileReposConf => 'Sources d\'applications';

  @override
  String get configFileReposConfBody =>
      'D\'où proviennent les listes d\'applications téléchargées';

  @override
  String get configFilePermissions => 'Permissions de la source';

  @override
  String get configFilePermissionsBody =>
      'Quelles permissions vous avez accordées aux sources et scripts';

  @override
  String get configFileOther => 'Autre fichier de paramètres';

  @override
  String get configKeywordStable => 'Versions stables';

  @override
  String get configKeywordBeta => 'Versions bêta';

  @override
  String get configKeywordPrerelease => 'Versions preview';

  @override
  String get configKeywordAll => 'Tous les canaux';

  @override
  String get configFeatureUserpriv =>
      'Exécuter les builds avec des permissions limitées';

  @override
  String get configFeatureTest =>
      'Exécuter les tests d\'applications lors de la compilation';

  @override
  String get configFeatureUnknownWarn =>
      'Avertir concernant les options inconnues';

  @override
  String get hookPhasePkgPretend => 'Avant de vérifier une installation';

  @override
  String get hookPhasePkgSetup => 'Avant de préparer une installation';

  @override
  String get hookPhasePkgNofetch => 'Lorsqu\'un téléchargement est manquant';

  @override
  String get hookPhaseSrcUnpack => 'Pendant le dépaquetage';

  @override
  String get hookPhaseSrcPrepare => 'Pendant la préparation des fichiers';

  @override
  String get hookPhaseSrcInstall => 'Pendant l\'installation des fichiers';

  @override
  String get hookPhasePkgPreinst => 'Juste avant l\'installation';

  @override
  String get hookPhasePkgPostinst => 'Juste après l\'installation';

  @override
  String get hookPhasePostsync => 'Après la synchronisation des sources';

  @override
  String get hookPhaseRepoPostsync => 'Après la synchronisation d\'une source';

  @override
  String hookErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count erreurs',
      one: '1 erreur',
    );
    return '$_temp0';
  }

  @override
  String get diagSeverityError => 'Erreur';

  @override
  String get diagSeverityWarning => 'Avertissement';

  @override
  String get diagSeverityInfo => 'Info';

  @override
  String diagPosition(int line, int column) {
    return 'Ligne $line, colonne $column';
  }

  @override
  String get configMessageUnknown =>
      'UpgradeAll a signalé un problème avec ce fichier.';

  @override
  String get cfgMsgConfigAcceptKeywordsDescription =>
      'Quels canaux de version accepter, tels que stable, bêta ou versions preview.';

  @override
  String get cfgMsgConfigAcceptLicenseDescription =>
      'Quelles licences sont acceptées.';

  @override
  String get cfgMsgConfigDistdirDescription =>
      'Dossier où les fichiers téléchargés sont stockés.';

  @override
  String get cfgMsgConfigEmergeDefaultOptsDescription =>
      'Options par défaut utilisées lors de l\'installation.';

  @override
  String get cfgMsgConfigFeaturesDescription =>
      'Options supplémentaires qui modifient le fonctionnement des installations et des compilations.';

  @override
  String get cfgMsgConfigFeaturesTestDescription =>
      'Exécuter les tests de l\'application lors de la compilation.';

  @override
  String get cfgMsgConfigFeaturesUnknownFeaturesWarnDescription =>
      'Avertir lorsqu\'une option n\'est pas reconnue.';

  @override
  String get cfgMsgConfigFeaturesUserprivDescription =>
      'Exécuter les compilations avec des permissions limitées pour la sécurité.';

  @override
  String get cfgMsgConfigGentooMirrorsDescription =>
      'Serveurs alternatifs utilisés pour les téléchargements.';

  @override
  String get cfgMsgConfigMakeoptsDescription =>
      'Combien de tâches peuvent s\'exécuter en même temps.';

  @override
  String get cfgMsgConfigNotesDescription =>
      'Une note personnelle jointe à une application suivie.';

  @override
  String get cfgMsgConfigPortageLogdirDescription =>
      'Dossier où les journaux de compilation sont stockés.';

  @override
  String get cfgMsgConfigPortageTmpdirDescription =>
      'Dossier utilisé pour les fichiers temporaires lors de la compilation.';

  @override
  String get cfgMsgConfigReposConfPriorityDescription =>
      'Lorsque les sources se chevauchent, celle avec la priorité la plus élevée l\'emporte.';

  @override
  String get cfgMsgConfigReposConfSyncHooksOnlyOnChangeDescription =>
      'Exécuter les scripts après synchronisation uniquement lorsque la source a réellement changé.';

  @override
  String get cfgMsgConfigTagsDescription =>
      'Étiquettes que vous attachez aux applications suivies.';

  @override
  String get cfgMsgConfigUseDescription =>
      'Fonctionnalités optionnelles à activer ou désactiver.';

  @override
  String get cfgMsgConfigUseOrderDescription =>
      'L\'ordre dans lequel les paramètres de fonctionnalités sont appliqués.';

  @override
  String get cfgMsgHookApiEapplyUserDescription =>
      'Applique vos correctifs à une application.';

  @override
  String get cfgMsgHookApiGetterBuiltinDescription =>
      'Fonctions d\'assistance intégrées pour les scripts.';

  @override
  String get cfgMsgHookCtxAbortDescription => 'Arrête l\'opération en cours.';

  @override
  String get cfgMsgHookCtxHostHttpGetDescription =>
      'Télécharge du contenu depuis une adresse web.';

  @override
  String get cfgMsgHookCtxLogDescription =>
      'Écrit un message dans le journal des activités.';

  @override
  String get cfgMsgHookCtxWorkDirDescription =>
      'Le dossier dans lequel le script travaille.';

  @override
  String get cfgMsgHookDisabledMarkerDescription =>
      'Marque une étape de script comme désactivée.';

  @override
  String get cfgMsgWorldPinVersionDescription =>
      'Une version que vous avez saisie manuellement pour comparer les mises à jour.';

  @override
  String get cfgMsgConfigDownloadAutoRetryMaxAttemptsDescription =>
      'Combien de fois un téléchargement échoué est retenté.';

  @override
  String get cfgMsgConfigDownloadResumeDescription =>
      'Continuer les téléchargements interrompus au lieu de recommencer.';

  @override
  String get cfgMsgConfigDownloadRetryBackoffMsDescription =>
      'Combien de temps attendre avant de retenter un téléchargement échoué.';

  @override
  String get cfgMsgConfigFetchcommandDescription =>
      'Commande personnalisée utilisée pour télécharger des fichiers.';

  @override
  String get cfgMsgConfigResumecommandDescription =>
      'Commande personnalisée utilisée pour continuer les téléchargements interrompus.';

  @override
  String get cfgMsgConfigHttpProxyDescription =>
      'Serveur proxy utilisé pour les téléchargements HTTP.';

  @override
  String get cfgMsgConfigHttpsProxyDescription =>
      'Serveur proxy utilisé pour les téléchargements HTTPS.';

  @override
  String get cfgMsgConfigMirrorsDescription =>
      'Serveurs de téléchargement alternatifs.';

  @override
  String get cfgMsgConfigPackageAcceptKeywordsDescription =>
      'Canaux de publication acceptés pour certaines applications.';

  @override
  String get cfgMsgConfigPackageEnvDescription =>
      'Paramètres utilisés pour certaines applications.';

  @override
  String get cfgMsgConfigPackageLicenseDescription =>
      'Licences acceptées pour certaines applications.';

  @override
  String get cfgMsgConfigPackageMaskDescription =>
      'Applications et versions ignorées lors de la vérification des mises à jour.';

  @override
  String get cfgMsgConfigPackageUnmaskDescription =>
      'Applications qui reçoivent à nouveau des mises à jour.';

  @override
  String get cfgMsgConfigPackageUseDescription =>
      'Options pour certaines applications.';

  @override
  String get cfgMsgConfigPermissionsDescription =>
      'Autorisations accordées pour les sources et scripts.';

  @override
  String get cfgMsgConfigReposConfDescription =>
      'Les sources de l\'application à partir desquelles UpgradeAll télécharge.';

  @override
  String get cfgMsgConfigReposConfAdvancedAttributesNote =>
      'Cette source utilise des paramètres supplémentaires qui ne peuvent être édités que sous forme de texte.';

  @override
  String get cfgMsgConfigReposConfBooleanDescription => 'Un paramètre oui/non.';

  @override
  String get cfgMsgConfigSetsDescription =>
      'Groupes nommés d’applications suivies.';

  @override
  String get cfgMsgConfigWorldDescription =>
      'Les applications qu\'UpgradeAll maintient à jour.';

  @override
  String get cfgMsgConfigWorldSetsDescription =>
      'Groupes d\'applications suivies.';

  @override
  String get cfgMsgConfigAdvanced =>
      'Ce fichier a été personnalisé manuellement.';

  @override
  String get cfgMsgConfigAdvancedMember =>
      'Un fichier dans ce dossier a été personnalisé manuellement.';

  @override
  String get cfgMsgConfigAlwaysAdvancedHook =>
      'Les scripts sont toujours édités sous forme de texte.';

  @override
  String get cfgMsgConfigAlwaysAdvancedPatch =>
      'Les correctifs sont toujours édités sous forme de texte.';

  @override
  String get cfgMsgConfigConflict =>
      'Ce fichier a été modifié ailleurs. Rechargez-le avant de l\'enregistrer.';

  @override
  String get cfgMsgConfigFeatureUnknown => 'Cette option n\'est pas reconnue.';

  @override
  String get cfgMsgConfigFeatureUserprivForced =>
      'L\'exécution de builds avec des permissions limitées est toujours activée.';

  @override
  String get cfgMsgConfigFeaturesUserprivLocked =>
      'L\'exécution de builds avec des permissions limitées est toujours activée.';

  @override
  String get cfgMsgConfigFormatVerificationFailed =>
      'Le fichier n\'a pas pu être rangé en toute sécurité, il n\'a donc pas été modifié.';

  @override
  String get cfgMsgConfigInvalid => 'Ce paramètre n\'est pas valide.';

  @override
  String get cfgMsgConfigInvalidMakeopts =>
      'Entrez un nombre de tâches parallèles, comme 4.';

  @override
  String get cfgMsgConfigInvalidParams => 'La requête n\'était pas valide.';

  @override
  String get cfgMsgConfigInvalidPath =>
      'Cet emplacement de fichier n\'est pas valide.';

  @override
  String get cfgMsgConfigInvalidValueType => 'Cette valeur a le mauvais type.';

  @override
  String get cfgMsgConfigIoError => 'Le fichier n\'a pas pu être lu ou écrit.';

  @override
  String get cfgMsgConfigLuaDisabled =>
      'Les paramètres du script sont désactivés.';

  @override
  String get cfgMsgConfigMakeoptsNoTruncate =>
      'Une valeur supérieure au maximum du curseur est conservée telle quelle.';

  @override
  String get cfgMsgConfigMissingPackageEnv =>
      'Un fichier de paramètres utilisé par une application est manquant.';

  @override
  String get cfgMsgConfigPackageEnvUnreadable =>
      'Un fichier de paramètres utilisé par une application n\'a pas pu être lu.';

  @override
  String get cfgMsgConfigParseError =>
      'Le fichier contient du texte qui n\'a pas pu être compris.';

  @override
  String get cfgMsgConfigReadonlyFile => 'Ce fichier ne peut pas être modifié.';

  @override
  String get cfgMsgConfigReadonlyVariable =>
      'Ce paramètre ne peut pas être modifié.';

  @override
  String get cfgMsgConfigSymlinkRejected =>
      'Les liens vers d\'autres fichiers ne sont pas autorisés ici.';

  @override
  String get cfgMsgConfigSyntaxError =>
      'Il y a une erreur d\'écriture dans ce fichier.';

  @override
  String get cfgMsgConfigTextStateInvalid =>
      'Cette liste contient quelque chose qui n\'a pas pu être lu.';

  @override
  String get cfgMsgConfigUnexpectedAssignment =>
      'Il y a un paramètre inattendu ici.';

  @override
  String get cfgMsgConfigUnexpectedExpression =>
      'Il y a un contenu inattendu ici.';

  @override
  String get cfgMsgConfigUnexpectedFileKind =>
      'Ce fichier n\'est pas du type attendu.';

  @override
  String get cfgMsgConfigUnexpectedSemicolon =>
      'Il y a un point-virgule inattendu ici.';

  @override
  String get cfgMsgConfigUnexpectedStatement =>
      'Il y a une instruction inattendue ici.';

  @override
  String get cfgMsgConfigUnexpectedTarget =>
      'Cet élément pointe vers quelque chose d\'inattendu.';

  @override
  String get cfgMsgConfigUnknownReposConfAttribute =>
      'Ce paramètre source n\'est pas reconnu.';

  @override
  String get cfgMsgConfigUnknownVariable => 'Ce paramètre n\'est pas reconnu.';

  @override
  String get cfgMsgConfigUnsupportedPath =>
      'Ce fichier n\'est pas pris en charge.';

  @override
  String get diagPermissionNetwork =>
      'Cette application a besoin d\'un accès à Internet pour vérifier les mises à jour. Autorisez l\'accès au réseau pour sa source.';

  @override
  String get diagPermissionGeneric =>
      'Cette application nécessite une autorisation qui n\'a pas encore été accordée.';

  @override
  String get diagSourceNotFound =>
      'La source de mise à jour n\'a pas pu trouver cette application.';

  @override
  String get diagSourceHttpError =>
      'La source de mise à jour n\'a pas pu être atteinte ou a renvoyé une erreur.';

  @override
  String get diagGeneric =>
      'UpgradeAll a remarqué un problème lors de la vérification de cette application.';

  @override
  String get channelStable => 'Stable';

  @override
  String get channelBeta => 'Beta';

  @override
  String get channelPrerelease => 'Aperçu';

  @override
  String get severityCritical => 'Critique';

  @override
  String get severityHigh => 'Élevé';

  @override
  String get severityMedium => 'Moyen';

  @override
  String get severityLow => 'Faible';

  @override
  String get logLevelTrace => 'TRACE';

  @override
  String get logLevelDebug => 'DEBUG';

  @override
  String get logLevelInfo => 'INFO';

  @override
  String get logLevelWarn => 'WARN';

  @override
  String get logLevelError => 'ERREUR';

  @override
  String get autogenTitle => 'Ajouter des applications automatiquement';

  @override
  String get autogenPreviewInstalled =>
      'Trouver des applications sur cet appareil';

  @override
  String get autogenRefreshFdroid => 'Actualiser le catalogue F-Droid';

  @override
  String get autogenPreviewFdroid => 'Correspondre avec F-Droid';

  @override
  String get autogenBridgeUnavailable =>
      'L\'ajout automatique d\'applications n\'est pas disponible sur cette connexion.';

  @override
  String get autogenWorking => 'Travail en cours…';

  @override
  String autogenFdroidStatus(String source, int apps, int releases) {
    return 'Liste des applications F-Droid ($source): $apps applications, $releases versions';
  }

  @override
  String autogenCacheKey(String key) {
    return 'Catalogue sauvegardé : $key';
  }

  @override
  String autogenScanStats(int seen, int returned, int system, int self) {
    return 'Vérifié $seen applications, conservées $returned, ignorées $system applications système et UpgradeAll lui-même ($self)';
  }

  @override
  String get autogenCandidates => 'Peut être ajouté';

  @override
  String get autogenSkipped => 'Sauté';

  @override
  String get autogenDiagnostics => 'Problèmes';

  @override
  String get autogenGithubSection => 'Générer à partir d\'un dépôt GitHub';

  @override
  String get autogenGithubOwner => 'Propriétaire GitHub';

  @override
  String get autogenGithubRepo => 'Dépôt GitHub';

  @override
  String get autogenAndroidPackage => 'Nom du package Android';

  @override
  String get autogenDisplayName => 'Nom affiché (optionnel)';

  @override
  String get autogenPreviewGithub => 'Prévisualiser l\'application GitHub';

  @override
  String get autogenGithubIncomplete =>
      'Remplissez le propriétaire, le dépôt et le nom du package Android.';

  @override
  String get autogenFailed => 'Impossible d\'ajouter des applications.';

  @override
  String get autogenConfirmTitle => 'Ajouter ces applications ?';

  @override
  String autogenTargetRepo(String repo) {
    return 'Sauvegardé dans : $repo';
  }

  @override
  String get apply => 'Ajouter';

  @override
  String get setupInstalledTitle => 'Configurer les applications installées';

  @override
  String setupPreviewUnavailable(String error) {
    return 'Impossible de charger la liste des applications installées : $error';
  }

  @override
  String setupApplyFailed(String error) {
    return 'Impossible de sauvegarder votre sélection : $error';
  }

  @override
  String get setupInstalledFallback => 'Installé sur cet appareil';

  @override
  String get setupTrackSelected => 'Suivre les applications sélectionnées';

  @override
  String get setupApplying => 'Sauvegarde…';

  @override
  String get migrationTitle => 'Importer depuis l\'ancienne version';

  @override
  String get migrationFailed =>
      'L\'importation depuis l\'ancienne version a échoué';

  @override
  String get migrationPreparing =>
      'Préparation de l\'ancienne base de données des applications';

  @override
  String get migrationNoDatabase =>
      'Aucune donnée de l\'ancienne version trouvée';

  @override
  String get migrationAlreadyDone => 'L\'ancienne version a déjà été importée';

  @override
  String migrationImported(int count) {
    return 'Migration héritée importée $count enregistrements';
  }

  @override
  String migrationTrackedAfter(int count) {
    return '$count applications suivies après l\'importation';
  }

  @override
  String migrationMissingDefinition(String id) {
    return 'Aucune information d\'application trouvée pour $id';
  }

  @override
  String get migrationStart => 'Démarrer l\'importation';

  @override
  String get migrationRunning => 'Importation en cours…';

  @override
  String get migrationBridgeUnavailable =>
      'L\'importation depuis l\'ancienne version n\'est pas disponible sur cette connexion.';

  @override
  String get migrationReady =>
      'Apportez les applications que vous suiviez dans UpgradeAll 0.x.';

  @override
  String get migrationReports => 'Résultats de l\'importation';

  @override
  String migrationReportImported(String message, int count) {
    return '$message • importé $count';
  }

  @override
  String migrationWarning(String message) {
    return 'Remarque : $message';
  }

  @override
  String get taskInstallAndroidOnly =>
      'L\'installation est disponible uniquement dans l\'application Android.';

  @override
  String get taskInstalling => 'Installation en cours…';

  @override
  String get taskChooseSaveLocation => 'Choisissez où enregistrer…';

  @override
  String get taskOpening => 'Ouverture…';

  @override
  String get taskMoreInstallOptions => 'Plus d\'options d\'installation';

  @override
  String get taskSaveTo => 'Enregistrer dans…';

  @override
  String get taskOpenWith => 'Ouvrir avec une autre application';

  @override
  String get taskWorking => 'Travail en cours…';

  @override
  String get taskInstall => 'Installer';

  @override
  String get taskSaved => 'Enregistré à l\'emplacement choisi.';

  @override
  String get taskModuleInstalled =>
      'Module installé. Redémarrez votre appareil pour l\'activer.';

  @override
  String get taskInstalled => 'Installé avec succès.';

  @override
  String get taskOpened => 'Ouvert avec une autre application.';

  @override
  String get taskSaveCancelled => 'Enregistrement annulé.';

  @override
  String get taskInstallCancelled => 'Installation annulée.';

  @override
  String get taskSaveFailed => 'Échec de l\'enregistrement';

  @override
  String get taskOpenFailed => 'Échec de l\'ouverture';

  @override
  String get taskInstallFailed => 'Échec de l\'installation';

  @override
  String taskFailureDetail(String prefix, String detail) {
    return '$prefix: $detail';
  }

  @override
  String get show => 'Afficher';

  @override
  String get hide => 'Cacher';

  @override
  String get serverUnreachable =>
      'Impossible de joindre le serveur. Vérifiez la connexion et réessayez.';

  @override
  String get errorDetailHidden => 'Veuillez réessayer.';

  @override
  String get autogenSkipDuplicate =>
      'Cette application a été listée plus d\'une fois.';

  @override
  String get discoverInvalidReason =>
      'Les informations de cette application n\'ont pas pu être lues.';

  @override
  String get setupCapCheckUpdates => 'Vérifier les mises à jour';

  @override
  String get setupCapDownload => 'Télécharger';

  @override
  String get setupCapDownloadFree => 'Télécharger des applications gratuites';

  @override
  String get setupCapDownloadPaid => 'Télécharger des applications payantes';

  @override
  String get setupCapVersionHistory => 'Voir les versions précédentes';

  @override
  String get setupCapHigherRateLimit => 'Limites de requêtes moins strictes';

  @override
  String get setupCapPrivateProjects => 'Accéder aux projets privés';

  @override
  String get setupCapInstalledVersion => 'Lire la version installée';

  @override
  String get setupCapInstallModule => 'Installer des modules';

  @override
  String get setupModeAnonymous => 'Sans se connecter';

  @override
  String get setupModeAccount => 'Connecté avec un compte';

  @override
  String get setupModeToken => 'Clé d\'accès';

  @override
  String get setupModeCookie => 'Connexion via navigateur';

  @override
  String get setupModeWebLogin => 'Connexion Web';

  @override
  String get setupModeDispenser => 'Service de connexion partagé';

  @override
  String get setupModeRoot => 'Utilise l\'accès root';

  @override
  String get setupModeFallback => 'Connexion de sauvegarde';

  @override
  String get setupPrefDispenserUrl => 'Adresse du service de connexion partagé';

  @override
  String get autogenSourceCache => 'copie sauvegardée';

  @override
  String get autogenSourceRefreshed => 'vient d\'être mis à jour';

  @override
  String get autogenSourceStale => 'ancienne copie sauvegardée';

  @override
  String get diagNotCheckedYet => 'Pas encore vérifié';

  @override
  String get summaryNoTrackedApps => 'Aucune application suivie pour le moment';

  @override
  String get diagnosticDetails => 'Détails';

  @override
  String get diagnosticCopyDetails => 'Copier les détails';

  @override
  String get backupTitle => 'Sauvegarder & restaurer';

  @override
  String get backupEntryBody =>
      'Enregistrez vos paramètres et applications suivies dans un fichier ou sur un serveur WebDAV, ou restaurez-les';

  @override
  String get permissionsTitle => 'Autorisations';

  @override
  String permissionsSummaryPending(int count) {
    return '$count en attente de votre approbation';
  }

  @override
  String permissionsSummaryAllGranted(int count) {
    return 'Tout $count autorisé';
  }

  @override
  String get permissionsSummaryNone => 'Rien n\'a besoin d\'approbation';

  @override
  String get permissionsIntro =>
      'Les sources et les scripts d\'application demandent avant d\'utiliser le réseau ou de s\'exécuter. Autorisez uniquement ce en quoi vous avez confiance.';

  @override
  String get permissionsScriptsSection => 'Scripts d\'application';

  @override
  String get permissionsSourcesSection => 'Sources';

  @override
  String get permissionAllowNetworkBody =>
      'Permet aux scripts de mise à jour à l\'intérieur des applications d\'accéder à Internet. Sans cela, ces applications ne peuvent pas vérifier les nouvelles versions.';

  @override
  String permissionConnectHost(String host) {
    return 'Se connecter à $host';
  }

  @override
  String permissionUseSource(String name) {
    return 'Utiliser la source $name';
  }

  @override
  String permissionInstallPackage(String package) {
    return 'Installer $package';
  }

  @override
  String get permissionHookPostsync =>
      'Exécuter les scripts après la synchronisation';

  @override
  String get permissionHookRepoPostsync =>
      'Exécuter les scripts du dépôt après la synchronisation';

  @override
  String permissionBridge(String name) {
    return 'Utiliser la connexion $name';
  }

  @override
  String get permissionGrantAction => 'Autoriser';

  @override
  String get permissionsEmpty => 'Aucune autorisation n\'a été demandée.';

  @override
  String devicesCount(int count) {
    return '$count appareils';
  }

  @override
  String get settingsBackgroundNotifications => 'Arrière-plan & notifications';

  @override
  String get settingsInstallation => 'Installation';

  @override
  String backgroundSummaryEvery(String state, int hours) {
    return '$state · chaque $hours h';
  }

  @override
  String get backgroundSummaryOn => 'Activé';

  @override
  String get backgroundSummaryOff => 'Désactivé';

  @override
  String get backgroundSummaryAndroidOnly => 'Disponible sur Android';

  @override
  String get installerSystemName => 'Installateur système';

  @override
  String get installerShizukuName => 'Shizuku';

  @override
  String get installerRootName => 'Root';

  @override
  String get permissionBannerGranted => 'Accès Internet autorisé';

  @override
  String get permissionBannerManage => 'Appuyez pour gérer les autorisations';

  @override
  String get errorGeneric => 'Une erreur est survenue. Veuillez réessayer.';

  @override
  String errorRepositoryNotSynced(String repo) {
    return 'Le dépôt $repo n\'a pas encore été synchronisé. Synchronisez-le depuis Découvrir les applications, puis réessayez.';
  }

  @override
  String get errorRepositoryNotSyncedUnknown =>
      'Un dépôt n\'a pas encore été synchronisé. Synchronisez-le depuis Découvrir les applications, puis réessayez.';

  @override
  String get errorRepoSyncGitUnavailable =>
      'Le dépôt n\'a pas pu être téléchargé car Git n\'est pas disponible sur cet appareil.';

  @override
  String get errorNetworkFailed =>
      'Impossible d\'atteindre le réseau. Vérifiez la connexion et réessayez.';

  @override
  String get errorGithubRateLimited =>
      'Limite de taux de l\'API GitHub atteinte. Ajoutez un jeton GitHub dans Sources ou réessayez plus tard.';

  @override
  String get errorSourceAuthRequired =>
      'La source de mise à jour nécessite une authentification. Vérifiez son compte ou son jeton dans Sources.';

  @override
  String get errorInvalidProxy =>
      'L\'URL du proxy HTTP configuré est invalide. Vérifiez vos paramètres de proxy.';

  @override
  String get errorTlsFailed =>
      'Connexion sécurisée (TLS/certificat) échouée. Vérifiez votre réseau, l\'horloge du système ou les paramètres TLS.';

  @override
  String discoverSyncFailedBanner(String alias, String error) {
    return 'Impossible de synchroniser $alias. $error';
  }

  @override
  String get discoverSyncFailedUnknown =>
      'La synchronisation n\'a pas été terminée, donc aucune application n\'a été téléchargée. Réessayez.';

  @override
  String get autogenApply => 'Ajouter toutes les applications listées';

  @override
  String autogenApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count applications ajoutées',
      one: '1 application ajoutée',
    );
    return '$_temp0';
  }

  @override
  String get autogenPackagesToWrite => 'Applications à ajouter :';

  @override
  String get autogenApplyAction => 'Ajouter';

  @override
  String autogenSkipCovered(String repo) {
    return 'Déjà fourni par $repo. Vous pouvez suivre cette application à la place.';
  }

  @override
  String get autogenSkipCoveredUnknown =>
      'Déjà fourni par une autre source. Vous pouvez suivre cette application à la place.';

  @override
  String get autogenSkipOther => 'Sauté';

  @override
  String get autogenOpenExisting => 'Ouvrir';

  @override
  String get autogenTrackFailed =>
      'Impossible de suivre cette application. Réessayez.';

  @override
  String get fdroidRefreshNeedsPermission =>
      'Actualiser le catalogue F-Droid nécessite l\'autorisation d\'utiliser F-Droid et de se connecter à f-droid.org.';

  @override
  String get autogenCandidatesTitle => 'Applications que vous pouvez ajouter';

  @override
  String get webSignInTitle => 'Connectez-vous à UpgradeAll';

  @override
  String get webSignInBody => 'Entrez le jeton d\'accès défini sur ce serveur.';

  @override
  String get webSignInTokenLabel => 'Jeton d\'accès';

  @override
  String get webSignInTokenHint => 'Collez le jeton de votre serveur';

  @override
  String get webSignInTokenRequired =>
      'Veuillez entrer le jeton d\'accès du serveur.';

  @override
  String get webSignInAction => 'Se connecter';

  @override
  String get webSignOutAction => 'Se déconnecter';

  @override
  String get statusUnknown => 'Inconnu';

  @override
  String get statusUnknownLine => 'Version installée inconnue';

  @override
  String unknownStatusWithLatestLine(String latest) {
    return 'Dernier $latest · version installée inconnue';
  }

  @override
  String get sectionStatusUnknown => 'Statut inconnu';

  @override
  String statusUnknownSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paquets ont un statut inconnu',
      one: '1 paquet a un statut inconnu',
    );
    return '$_temp0';
  }

  @override
  String get webStaleDataTitle => 'Affichage des données enregistrées';

  @override
  String webStaleDataBody(String error) {
    return 'Impossible de rafraîchir depuis le serveur. Touchez pour réessayer. $error';
  }

  @override
  String get webRetryAction => 'Réessayer';

  @override
  String get webSignInUnauthorized =>
      'Ce jeton n\'a pas été accepté. Vérifiez le jeton d\'accès configuré sur le serveur.';

  @override
  String get webSignInForbidden =>
      'Ce serveur n\'autorise pas les connexions depuis votre adresse réseau.';

  @override
  String get backupConfirmTitle => 'Restaurer la sauvegarde ?';

  @override
  String backupConfirmBody(String source, int count, String created) {
    return '$source contient $count fichiers$created.\n\nLa restauration écrase les fichiers de paramètres correspondants sur cet appareil. Les fichiers absents de la sauvegarde sont conservés.';
  }

  @override
  String backupConfirmCreated(String date) {
    return ' (créé $date)';
  }

  @override
  String backupConfirmLocalRecipes(int count) {
    return 'Fichiers de package locaux ou générés : $count';
  }

  @override
  String get backupConfirmScriptsWarning =>
      'Attention : cette sauvegarde inclut des scripts qui peuvent s\'exécuter dans UpgradeAll :';

  @override
  String backupConfirmPermissions(int count) {
    return 'Autorisations accordées dans cette sauvegarde ($count):';
  }

  @override
  String get backupConfirmRestorePermissions =>
      'Restaurer également ces autorisations accordées';

  @override
  String get backupCancel => 'Annuler';

  @override
  String get backupRestoreAction => 'Restaurer';

  @override
  String get backupSourceDefault => 'La sauvegarde';

  @override
  String backupWarningsTitle(int count) {
    return 'Notes ($count):';
  }

  @override
  String backupRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers',
      one: '1 fichier',
    );
    return 'Restauré $_temp0.';
  }

  @override
  String backupRestoredSkipped(int count, String skipped) {
    return 'Restauré $count fichiers. Ignorés : $skipped.';
  }

  @override
  String backupSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fichiers',
      one: '1 fichier',
    );
    return 'Sauvegarde enregistrée ($_temp0).';
  }

  @override
  String backupTooLarge(int limit) {
    return 'La sauvegarde est trop volumineuse pour être enregistrée ou restaurée (limite $limit Mo).';
  }

  @override
  String get backupPermissionsNotRestored =>
      'Les autorisations accordées n\'ont pas été restaurées. Vos autorisations actuelles sur cet appareil ont été conservées.';

  @override
  String get backupFilePermissions => 'Autorisations accordées';

  @override
  String get backupFileSources => 'Paramètres de source de l\'application';

  @override
  String get backupFileTrackedApps => 'Applications suivies';

  @override
  String backupWarningItem(String file, String message) {
    return '$file: $message';
  }

  @override
  String get backupKeptCredentials =>
      'Les identifiants de connexion déjà enregistrés sur cet appareil ont été conservés.';

  @override
  String get backupRemovedCredentials =>
      'Les identifiants de connexion ont été supprimés car les sauvegardes n\'incluent pas les secrets. Vous devrez peut-être les saisir à nouveau après la restauration.';

  @override
  String get backupPossibleSecret =>
      'Ce fichier peut contenir un jeton d\'accès secret. Gardez la sauvegarde privée et déplacez le jeton vers un stockage sécurisé.';

  @override
  String get backupPortableSources =>
      'L\'emplacement enregistré d\'une source d\'application a été ajusté afin que cette sauvegarde puisse être utilisée sur un autre appareil.';

  @override
  String get backupSkippedLink =>
      'Ce lien vers un autre fichier ou dossier n\'a pas été sauvegardé.';

  @override
  String get backupSkippedBinary =>
      'Ce fichier n\'a pas été sauvegardé car ce n\'est pas un fichier texte.';

  @override
  String get backupWarningUnknown =>
      'Il y a eu un problème avec une partie de cette sauvegarde. Vérifiez vos paramètres de sauvegarde et de restauration.';

  @override
  String get backupUnknownDate => 'date inconnue';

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
      'Confirmer l\'installation non vérifiée';

  @override
  String get taskInstallUnverifiedBody =>
      'Cet APK n\'a pas de somme de contrôle publiée et n\'a pas été vérifié comme téléchargé via HTTPS. Continuez uniquement si vous faites confiance à la source.';

  @override
  String get taskInstallUnverifiedConfirm => 'Installer malgré tout';

  @override
  String get taskInstallErrorUnverifiedConfirmationRequired =>
      'Une confirmation est requise car cet APK n\'a pas de somme de contrôle et n\'a pas été vérifié via HTTPS.';

  @override
  String get taskInstallErrorPlanMissing =>
      'Ce téléchargement ne peut pas être installé directement. Utilisez « Ouvrir avec une autre application » ou « Enregistrer dans… ».';

  @override
  String get taskInstallErrorSha256Mismatch =>
      'Le fichier téléchargé a échoué à la vérification. Veuillez le télécharger à nouveau.';

  @override
  String get taskInstallErrorArtifactMissing =>
      'Le fichier téléchargé n\'est plus disponible. Veuillez le télécharger à nouveau.';

  @override
  String get taskInstallErrorArtifactChanged =>
      'Le fichier téléchargé a changé après le téléchargement. Veuillez le télécharger à nouveau.';

  @override
  String get taskInstallErrorTaskNotReady =>
      'Ce téléchargement n\'attend plus l\'installation.';

  @override
  String get taskInstallErrorPermissionRequired =>
      'Autorisez UpgradeAll à installer des applications inconnues dans les paramètres système, puis réessayez.';

  @override
  String get taskInstallErrorPackageMismatch =>
      'Cet APK ne correspond pas au nom du package de l\'application suivie et a été bloqué.';

  @override
  String get taskInstallErrorInvalidArtifact =>
      'Le fichier téléchargé n\'est pas un package APK valide.';

  @override
  String get taskInstallErrorNoHandler =>
      'Aucune application sur cet appareil ne peut ouvrir ce fichier.';

  @override
  String get taskInstallErrorRootUnavailable =>
      'L\'accès root n\'est pas disponible. Choisissez un autre installateur dans les paramètres.';

  @override
  String get taskInstallErrorShizukuUnavailable =>
      'Shizuku n\'est pas disponible ou n\'est pas autorisé. Ouvrez Shizuku ou choisissez un autre installateur dans les paramètres.';

  @override
  String get taskOpenWithoutPlanTitle => 'Ouvrir avec une autre application ?';

  @override
  String get taskOpenWithoutPlanBody =>
      'UpgradeAll ne peut pas installer ce fichier directement. Vous pouvez essayer de l\'ouvrir avec une autre application. Continuez uniquement si vous faites confiance à la source.';

  @override
  String get taskOpenWithoutPlanConfirm => 'Ouvrir avec une autre application';

  @override
  String get taskOpenCancelled => 'Ouverture annulée.';

  @override
  String get taskInstallPermissionTitle =>
      'Autorisez UpgradeAll à installer des applications';

  @override
  String get taskInstallPermissionBody =>
      'Android a besoin de votre autorisation avant qu\'UpgradeAll puisse installer des applications. Ouvrez les paramètres et activez \"Autoriser depuis cette source\". Lorsque vous revenez, l\'installation se poursuivra.';

  @override
  String get taskInstallOpenPermissionSettings => 'Ouvrir les paramètres';

  @override
  String get taskInstallPermissionStillDenied =>
      'UpgradeAll n\'est toujours pas autorisé à installer des applications. Vous pouvez rouvrir les paramètres ou enregistrer le fichier.';

  @override
  String get taskInstallPermissionSettingsFailed =>
      'Impossible d\'ouvrir les paramètres Android. Autorisez UpgradeAll à installer des applications inconnues dans les paramètres système, puis réessayez.';

  @override
  String get setupReviewPermissions => 'Examiner les autorisations';

  @override
  String get downloadAction => 'Télécharger';

  @override
  String updateCheckReadyToDownload(String version) {
    return 'Dernière version $version est prêt à être téléchargé';
  }

  @override
  String get updateCheckDownloadReady =>
      'Une mise à jour est prête à être téléchargée';

  @override
  String get updateCheckUpToDate => 'Déjà à jour';

  @override
  String get updateCheckNoCandidates => 'Aucune version téléchargeable trouvée';

  @override
  String permissionsRequiredCount(int count) {
    return '$count autorisations requises';
  }

  @override
  String get submittedTask => 'Ajouté à vos tâches.';

  @override
  String get permissionsGranted => 'Autorisations accordées';

  @override
  String updateChecksFailed(int failed, int total, String detail) {
    return 'Impossible de vérifier $failed de $total applications. $detail';
  }

  @override
  String get installAvailability => 'Autres façons d’installer';

  @override
  String get httpTimeoutTitle => 'Délai de requête dépassé';

  @override
  String get httpTimeoutBody =>
      'Combien de temps attendre qu\'une source réponde. Essayez 60 secondes sur une connexion lente.';

  @override
  String get httpTimeoutUnit => 's';

  @override
  String get httpTimeoutInvalid => 'Au moins 1';

  @override
  String httpTimeoutSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get sourcesAccess => 'Autorisations & appareils';

  @override
  String get webdavSaveFailed =>
      'Impossible d\'enregistrer les paramètres WebDAV.';

  @override
  String get webSignInUnreachable =>
      'Impossible d\'atteindre le serveur. Vérifiez qu\'il fonctionne et réessayez.';

  @override
  String get autogenPasteUrlBody =>
      'Remplissez le formulaire à partir d\'un lien GitHub ou GitLab';

  @override
  String get addPackageUnknownBody =>
      'Vérifiez le lien, ou ajoutez l\'application d\'une autre manière ci-dessous.';

  @override
  String get settingsNetworkTls => 'Serveur, réseau et TLS';

  @override
  String get settingsNetworkTlsBody =>
      'Ordre de confiance des certificats, certificats CA personnalisés et serveur RPC local';

  @override
  String get networkTlsTitle => 'Serveur, réseau et TLS';

  @override
  String get tlsSectionTitle => 'TLS et certificats';

  @override
  String get tlsPriorityTitle => 'Ordre de confiance des certificats';

  @override
  String get tlsPriorityBody =>
      'Choisissez si vous voulez faire confiance d\'abord aux certificats du système d\'exploitation (y compris les CA privées) ou aux certificats racine intégrés.';

  @override
  String get tlsPrioritySystem => 'Système d\'abord';

  @override
  String get tlsPriorityBuiltin => 'Intégré d\'abord';

  @override
  String get tlsExtraCaTitle => 'Certificats CA personnalisés';

  @override
  String get tlsExtraCaBody =>
      'Ajoutez les chemins des fichiers de certificats PEM ou DER de confiance pour les requêtes HTTPS.';

  @override
  String get tlsExtraCaEmpty => 'Aucun certificat CA personnalisé configuré.';

  @override
  String get tlsExtraCaAdd => 'Ajouter le chemin du certificat';

  @override
  String get tlsExtraCaAddTitle => 'Ajouter un certificat CA personnalisé';

  @override
  String get tlsExtraCaPathLabel => 'Chemin du fichier de certificat';

  @override
  String get tlsExtraCaPathHint => 'ex. /etc/ssl/certs/my-ca.pem';

  @override
  String get tlsExtraCaPathInvalid =>
      'Entrez un chemin de fichier de certificat valide.';

  @override
  String get tlsSaveAction => 'Enregistrer les paramètres TLS';

  @override
  String get tlsSaved => 'Paramètres TLS enregistrés.';

  @override
  String get serverSectionTitle => 'Serveur RPC local';

  @override
  String get serverUnavailableNote =>
      'Les contrôles du serveur RPC local ne sont disponibles que lors de l\'exécution sur une instance locale de getter.';

  @override
  String serverStatusRunning(String address) {
    return 'En cours d\'exécution sur $address';
  }

  @override
  String get serverStatusStopped => 'Arrêté';

  @override
  String get serverStartAction => 'Démarrer';

  @override
  String get serverStopAction => 'Arrêter';

  @override
  String get serverExposeTitle => 'Exposer sur le réseau local';

  @override
  String get serverExposeBody =>
      'Écouter sur toutes les interfaces réseau (0.0.0.0) au lieu de seulement localhost.';

  @override
  String get serverAdvancedToggle => 'Adresse avancée et jeton';

  @override
  String get serverBindLabel => 'Adresse de liaison (optionnelle)';

  @override
  String get serverBindHint => '127.0.0.1:7420 ou 0.0.0.0:7420';

  @override
  String get serverBindInvalid =>
      'Entrez une adresse hôte:port valide (par exemple 127.0.0.1:7420 ou [::1]:7420).';

  @override
  String get serverTokenLabel =>
      'Jeton d\'authentification partagé (optionnel)';

  @override
  String get serverTokenHint => 'Laisser vide pour conserver le jeton actuel';

  @override
  String get serverTokenConfigured =>
      'Un jeton d\'authentification partagé est configuré.';

  @override
  String get serverTokenClear => 'Effacer le jeton';

  @override
  String get serverAllowlistTitle => 'Restreindre par liste blanche d\'IP';

  @override
  String get serverAllowlistBody =>
      'N\'accepter que les connexions RPC provenant des adresses IP ou des plages CIDR listées.';

  @override
  String get serverAllowlistEmpty =>
      'Aucune IP autorisée ajoutée pour le moment.';

  @override
  String get serverAllowlistAdd => 'Ajouter une IP ou un sous-réseau';

  @override
  String get serverAllowlistAddTitle => 'Ajouter une IP ou un CIDR autorisé';

  @override
  String get serverAllowlistInputLabel => 'Adresse IP ou CIDR';

  @override
  String get serverAllowlistInputHint => '192.168.1.0/24 ou 10.0.0.5';

  @override
  String get serverAllowlistInvalid =>
      'Entrez une adresse IPv4/IPv6 valide ou une plage CIDR.';

  @override
  String get serverSaveAction => 'Enregistrer les paramètres du serveur';

  @override
  String get serverSaved => 'Paramètres du serveur enregistrés.';

  @override
  String get serverSavedRestartNote =>
      'Paramètres du serveur enregistrés. Redémarrez le serveur pour appliquer les modifications.';

  @override
  String get backupConfirmPreferences =>
      'Comprend les préférences de l\'application (thème, langue, délai d\'attente). Les mots de passe et les jetons ne sont jamais inclus.';

  @override
  String get backupReplaceModeTitle => 'Remplacer la configuration existante';

  @override
  String get backupReplaceModeBody =>
      'Supprime les fichiers de configuration locaux qui ne sont pas dans cette sauvegarde. Laissez décoché pour fusionner en toute sécurité.';

  @override
  String get backupReplaceConfirmTitle =>
      'Remplacer la configuration existante ?';

  @override
  String get backupReplaceConfirmBody =>
      'Cela supprimera les fichiers de configuration locaux qui ne sont pas présents dans la sauvegarde. Les mots de passe et les jetons ne sont pas affectés. Continuer ?';

  @override
  String get backupReplaceConfirmAction => 'Remplacer et restaurer';

  @override
  String backupRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Supprimé $count fichiers supplémentaires.',
      one: '1 fichier supplémentaire supprimé.',
    );
    return '$_temp0';
  }

  @override
  String get backupPreferencesRestored =>
      'Préférences de l\'application restaurées.';

  @override
  String get webdavDesktopPasswordNote =>
      'Sur le bureau, le mot de passe WebDAV est conservé en mémoire pour cette session et n\'est jamais inclus dans les sauvegardes.';

  @override
  String get backupConfirmOtherPermission => 'Autre permission';

  @override
  String get readyToInstall => 'Prêt à installer';

  @override
  String get abiMismatchTitle => 'Architecture de package incorrecte';

  @override
  String abiMismatchAndroid(String abi, String abis) {
    return 'Ce package UpgradeAll ne contient pas la bibliothèque getter pour l\'architecture de cet appareil. Architecture de l\'appareil : $abi (pris en charge : $abis). Téléchargez l\'APK UpgradeAll pour $abi, ou l\'APK universel.';
  }

  @override
  String abiMismatchLinux(String arch) {
    return 'Ce package UpgradeAll ne correspond pas à l\'architecture de cet appareil, donc getter ne peut pas démarrer. Architecture de l\'appareil : $arch. Téléchargez l\'UpgradeAll-$arch.AppImage.';
  }

  @override
  String get discoverAppsAction => 'Découvrir des apps';

  @override
  String get sourcesManagementTooltip => 'Gérer les sources';

  @override
  String get libraryLastCheckedJustNow =>
      'Dernière vérification : à l\'instant';

  @override
  String libraryLastCheckedMinutes(int minutes) {
    return 'Dernière vérification : il y a $minutes min';
  }

  @override
  String libraryLastCheckedHours(int hours) {
    return 'Dernière vérification : il y a $hours h';
  }

  @override
  String get libraryLastCheckedNotYet => 'Pas encore vérifié';

  @override
  String libraryInProgressHeader(int count) {
    return 'En cours - $count';
  }

  @override
  String libraryUpdatesAvailableBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mises à jour disponibles',
      one: '1 mise à jour disponible',
    );
    return '$_temp0';
  }

  @override
  String libraryUpToDateHeader(int count) {
    return 'À jour - $count';
  }

  @override
  String libraryAllAppsHeader(int count) {
    return 'Applications - $count';
  }

  @override
  String libraryRecentTasksHeader(int count) {
    return 'Tâches récentes - $count';
  }

  @override
  String get librarySortName => 'Trier : Nom';

  @override
  String get librarySortStatus => 'Trier : État';

  @override
  String get librarySortSource => 'Trier : Source';

  @override
  String get discoverSearchOrPasteHint =>
      'Rechercher ou coller une URL GitHub / GitLab / F-Droid';

  @override
  String get discoverDirectAddTitle => 'Ajouter depuis une URL ou un ID collé';

  @override
  String get discoverDirectAddAction => 'Ajouter maintenant';

  @override
  String get discoverScanInstalledApps => 'Analyser les apps installées';

  @override
  String get discoverStarredTitle => 'Dépôts favoris';

  @override
  String get discoverStarredEmpty => 'Aucun dépôt favori trouvé.';

  @override
  String get discoverStarredLoadMore => 'Charger plus';

  @override
  String get discoverStarredAdded => 'Ajouté';

  @override
  String get discoverStarredAdd => 'Ajouter';

  @override
  String discoverBindPatTitle(String provider) {
    return 'Associer le compte $provider (PAT)';
  }

  @override
  String get discoverBindPatBody =>
      'Associez un jeton personnel en lecture seule pour parcourir vos dépôts favoris et augmenter les quotas API.';

  @override
  String discoverBindPatRejectedBody(String provider) {
    return 'Le jeton enregistré a été rejeté par $provider. Associez un nouveau PAT en lecture seule.';
  }

  @override
  String get discoverBindPatButton => 'Associer un PAT';

  @override
  String get discoverChangePatButton => 'Mettre à jour le PAT';

  @override
  String discoverCreatePatLink(String provider) {
    return 'Créer un jeton en lecture seule sur $provider';
  }

  @override
  String get discoverPatFieldLabel => 'Jeton d\'accès personnel (PAT)';

  @override
  String get discoverGitlabHostLabel => 'Hôte GitLab (facultatif)';

  @override
  String get discoverGitlabHostHint => 'https://gitlab.com';

  @override
  String discoverPatSaved(String provider) {
    return 'Jeton $provider enregistré';
  }

  @override
  String get tokenScopesCheckButton => 'Voir les autorisations';

  @override
  String tokenScopesDialogTitle(String provider) {
    return 'Autorisations du jeton $provider';
  }

  @override
  String get tokenScopesInfoTooltip => 'Afficher les IDs bruts';

  @override
  String get tokenScopesRawIdsHeader => 'IDs de portée bruts';

  @override
  String get tokenScopesAccountLabel => 'Compte';

  @override
  String get tokenScopesTokenNameLabel => 'Nom du jeton';

  @override
  String get tokenScopesTokenKindLabel => 'Type de jeton';

  @override
  String get tokenScopesKindFineGrained => 'PAT granulaire';

  @override
  String get tokenScopesKindClassic => 'PAT classique';

  @override
  String get tokenScopesKindGitlab => 'PAT GitLab';

  @override
  String get tokenScopesRateLimitLabel => 'Quota API';

  @override
  String tokenScopesRateLimitValue(int remaining, int limit) {
    return '$remaining / $limit restants';
  }

  @override
  String get tokenScopesExpiresLabel => 'Expire le';

  @override
  String get tokenScopesStatusLabel => 'État';

  @override
  String get tokenScopesStatusActive => 'Actif';

  @override
  String get tokenScopesStatusRevoked => 'Révoqué';

  @override
  String get tokenScopesStatusInactive => 'Inactif';

  @override
  String get tokenScopesPermissionsHeader => 'Autorisations';

  @override
  String get tokenScopesStarredAccessGranted =>
      'Lire les dépôts favoris (vérifié)';

  @override
  String get tokenScopesStarredAccessDenied =>
      'Accès aux dépôts favoris non accordé';

  @override
  String get tokenScopesNoRawIds =>
      'Aucun en-tête OAuth Scope explicite (jeton granulaire)';

  @override
  String get scopeDescReadApi => 'Accès API en lecture seule';

  @override
  String get scopeDescApi => 'Accès API complet lecture/écriture';

  @override
  String get scopeDescReadUser => 'Lire le profil utilisateur';

  @override
  String get scopeDescReadRepository => 'Lire le contenu du dépôt';

  @override
  String get scopeDescReadRegistry => 'Lire le registre de conteneurs';

  @override
  String get scopeDescRepo => 'Contrôle complet des dépôts publics et privés';

  @override
  String get scopeDescPublicRepo => 'Accès aux dépôts publics';

  @override
  String get scopeDescReadOrg => 'Lire les infos de l\'organisation';

  @override
  String get scopeDescReadPackages => 'Lire les paquets';

  @override
  String get scopeDescStarringRead => 'Lire les dépôts favoris';

  @override
  String get scopeDescPublicReadOnly =>
      'Accès en lecture seule aux dépôts publics';

  @override
  String get scopeDescOther => 'Autre autorisation';

  @override
  String get sourceGroupAppStores => 'Boutiques d\'apps';

  @override
  String get sourceGroupCodeHosting => 'Hébergement de code';

  @override
  String get copiedToClipboard => 'Copié dans le presse-papiers';

  @override
  String get checkUpdates => 'Vérifier les mises à jour';

  @override
  String get taskInstallOpenSettings => 'Ouvrir les paramètres';

  @override
  String get libraryEmptyTitle => 'Aucune application suivie';

  @override
  String get unsavedChangesTitle => 'Modifications non enregistrées';

  @override
  String get unsavedChangesBody =>
      'Voulez-vous enregistrer vos modifications avant de quitter ?';

  @override
  String get unsavedChangesSaveAndLeave => 'Enregistrer et quitter';

  @override
  String get unsavedChangesDiscardAndLeave => 'Ignorer et quitter';

  @override
  String get unsavedChangesKeepEditing => 'Continuer l\'édition';

  @override
  String get sectionUnusedDependencies => 'Unused dependencies';

  @override
  String unusedDependenciesCount(int count) {
    return 'Unused dependencies ($count)';
  }

  @override
  String get unusedDependencySubtitle =>
      'Plus aucune application n’en a besoin';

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
    return 'Cette action désinstallera $count dépendances inutilisées dont aucune application installée n’a plus besoin.';
  }

  @override
  String uninstallDependencyDone(String name) {
    return 'Uninstalled $name';
  }

  @override
  String uninstallAllDone(int count) {
    return 'Dépendances inutilisées désinstallées : $count';
  }

  @override
  String keepDependencyDone(String name) {
    return '$name a été conservé comme installé manuellement';
  }

  @override
  String get detailDependencies => 'Dependencies';

  @override
  String get detailRequiredBy => 'Required by';

  @override
  String get autoInstalledDependencyBadge =>
      'Installé automatiquement comme dépendance';

  @override
  String get keepAsManualAction => 'Conserver comme installé manuellement';

  @override
  String get dependencyMissing => 'Not installed';

  @override
  String get dependencyConflictTitle => 'Version dependency conflict';

  @override
  String get telegramSourceTitle => 'Source de canal Telegram';

  @override
  String get telegramSourceSubtitle =>
      'Subscribe to public or joined private Telegram channels as software sources.';

  @override
  String get telegramModeMtprotoRecommended => 'Mode MTProto (Recommandé)';

  @override
  String get telegramModeAnonymousPublic => 'Mode public anonyme';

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
  String get telegramSendCodeButton => 'Envoyer le code';

  @override
  String get telegramLoginCodeLabel => 'Telegram login code';

  @override
  String get telegramVerifyCodeButton => 'Vérifier le code';

  @override
  String get telegramTwoFactorPasswordLabel => '2FA cloud password';

  @override
  String get telegramVerifyPasswordButton => 'Vérifier le mot de passe 2FA';

  @override
  String get telegramSignOutButton => 'Se déconnecter';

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
  String get telegramUnsavedKeepEditing => 'Continuer l\'édition';

  @override
  String get telegramUnsavedDiscardAndExit => 'Ignorer et quitter';

  @override
  String sourcesPlatformGroup(String platform, int count) {
    return 'Sources pour $platform ($count)';
  }

  @override
  String get sourcesAllPlatforms => 'Sources de logiciels';

  @override
  String get sourcesOtherPlatformRepositories =>
      'Dépôts pour d’autres plateformes';

  @override
  String get discoverPlatformFilter => 'Filtrer par plateforme';

  @override
  String get discoverAllPlatforms => 'Toutes les plateformes';

  @override
  String get syspkgTitle => 'Gestionnaires de paquets système';

  @override
  String get syspkgDescription =>
      'Lit les logiciels installés directement dans les bases de données locales et recherche des mises à jour sans droits d’administrateur.';

  @override
  String get syspkgAllPlatforms => 'Toutes les plateformes';

  @override
  String get syspkgDetected => 'Détecté';

  @override
  String get syspkgNotDetected => 'Non détecté';

  @override
  String get syspkgCheckUpdates => 'Rechercher des mises à jour';

  @override
  String get syspkgSearch => 'Rechercher des paquets installés';

  @override
  String get syspkgUpdatesOnly => 'Mises à jour uniquement';

  @override
  String get syspkgNoManagers =>
      'Aucun gestionnaire de paquets détecté sur cet appareil.';

  @override
  String get syspkgEmpty => 'Aucun paquet correspondant.';

  @override
  String get syspkgInstall => 'Installer';

  @override
  String get syspkgUpgrade => 'Mettre à jour';

  @override
  String get syspkgPackageName => 'Nom du paquet';

  @override
  String get syspkgScopeUser => 'Utilisateur actuel';

  @override
  String get syspkgScopeSystem => 'Tout le système';

  @override
  String get syspkgPermissionNotice =>
      'L’opération commence sans droits d’administrateur. Si l’accès est refusé, le système demandera une autorisation.';

  @override
  String syspkgInstallPackage(String package) {
    return 'Installer $package';
  }

  @override
  String syspkgUpgradePackage(String package) {
    return 'Mettre à jour $package';
  }

  @override
  String syspkgSuccess(String package) {
    return 'Opération terminée pour $package.';
  }

  @override
  String syspkgSuccessElevated(String package, String method) {
    return 'Opération terminée pour $package avec une autorisation via $method.';
  }

  @override
  String syspkgFailed(String package) {
    return 'Échec de l’opération pour $package.';
  }

  @override
  String syspkgVersionUpdate(String current, String latest) {
    return '$current → $latest';
  }

  @override
  String syspkgInstalledVersion(String current) {
    return 'Installé : $current';
  }

  @override
  String get syspkgFreeBsdPorts => 'Ports FreeBSD';

  @override
  String get platformFreeBsd => 'FreeBSD';

  @override
  String get remoteHostsTitle => 'Hôtes distants';

  @override
  String get remoteHostsSubtitle =>
      'Lancer des vérifications de mise à jour, les dépendances, les téléchargements et les installations sur d\'autres machines via SSH';

  @override
  String get remoteHostAdd => 'Ajouter un hôte distant';

  @override
  String get remoteHostEdit => 'Modifier l\'hôte distant';

  @override
  String get remoteHostDelete => 'Supprimer l\'hôte distant';

  @override
  String get remoteHostsEmpty => 'Aucun hôte distant pour le moment';

  @override
  String get remoteHostLabel => 'Nom';

  @override
  String get remoteHostAddress => 'Hôte';

  @override
  String get remoteHostPort => 'Port';

  @override
  String get remoteHostUser => 'Nom d\'utilisateur';

  @override
  String get remoteHostCredential => 'Clé SSH';

  @override
  String get remoteHostCredentialDefault => 'Clés SSH et agent par défaut';

  @override
  String get remoteShellCommand => 'Commande shell distante personnalisée';

  @override
  String get remoteShellCommandHint =>
      'Facultatif. Toute commande qui exécute quelque chose sur l\'hôte distant, par exemple : tailscale ssh user@host';

  @override
  String get remoteHostCacheDir => 'Dossier de cache distant';

  @override
  String get remoteHostCacheDirHint =>
      'Facultatif. Laissez vide pour utiliser le dossier de cache du système distant';

  @override
  String get remoteHostDataDir => 'Dossier de données getter distant';

  @override
  String get remoteOperation => 'Opération';

  @override
  String get remoteOpCheck => 'Vérifier les mises à jour';

  @override
  String get remoteOpDeps => 'Afficher les dépendances';

  @override
  String get remoteOpDepclean => 'Nettoyer les dépendances inutilisées';

  @override
  String get remoteOpDownload => 'Télécharger';

  @override
  String get remoteOpInstall => 'Installer ou mettre à jour';

  @override
  String get remotePackageId => 'ID du paquet';

  @override
  String get remoteCustomArgs => 'Arguments getter personnalisés';

  @override
  String get remoteCustomArgsHint =>
      'Facultatif. Remplace l\'opération, par exemple : app check category/package';

  @override
  String get remoteEphemeral =>
      'Supprimer ensuite le getter temporaire de l\'hôte distant';

  @override
  String get remoteRun => 'Exécuter sur l\'hôte distant';

  @override
  String get remoteResult => 'Résultat';

  @override
  String get remoteSave => 'Enregistrer';

  @override
  String get remoteCancel => 'Annuler';

  @override
  String get diagDownloadIntegrityFailed =>
      'Le fichier téléchargé a échoué à la vérification d’intégrité et a été supprimé. Veuillez relancer le téléchargement.';

  @override
  String get appimageTitle => 'AppImage';

  @override
  String get appimageDescription =>
      'Suivez les fichiers AppImage de cet ordinateur, consultez leur version et mettez-les à jour en remplaçant le fichier. Aucun droit administrateur n’est nécessaire.';

  @override
  String get appimageAdd => 'Ajouter une AppImage…';

  @override
  String get appimageFileTypeLabel => 'Fichiers AppImage';

  @override
  String get appimageScan => 'Rechercher à nouveau';

  @override
  String get appimageFound => 'Trouvées sur cet ordinateur';

  @override
  String appimageScannedFolders(String dirs) {
    return 'Dossiers analysés : $dirs';
  }

  @override
  String get appimageNoFound =>
      'Aucun nouveau fichier AppImage trouvé dans ces dossiers. Utilisez « Ajouter une AppImage… » pour en choisir un ailleurs.';

  @override
  String get appimageAddFound => 'Ajouter';

  @override
  String get appimageTracked => 'AppImages suivies';

  @override
  String get appimageEmpty => 'Aucune AppImage suivie pour le moment.';

  @override
  String appimageVersion(String version) {
    return 'Version : $version';
  }

  @override
  String get appimageUnknownVersion => 'Inconnue';

  @override
  String appimageAdded(String name) {
    return '$name ajoutée.';
  }

  @override
  String get appimageBindSource => 'Choisir la source';

  @override
  String appimageBoundTo(String source) {
    return 'Source : $source';
  }

  @override
  String get appimageUnbound => 'Aucune source choisie';

  @override
  String get appimageSuggested =>
      'Rempli à partir des informations de mise à jour contenues dans cette AppImage.';

  @override
  String get appimageSourceKind => 'Type de source';

  @override
  String get appimageKindGitea => 'Codeberg / Gitea / Forgejo';

  @override
  String get appimageKindPackage => 'Paquet d’une source ajoutée';

  @override
  String get appimageKindUrl => 'Lien de téléchargement direct';

  @override
  String get appimageOwner => 'Propriétaire';

  @override
  String get appimageRepo => 'Dépôt';

  @override
  String get appimageApiBaseUrl => 'URL de base de l’API (facultatif)';

  @override
  String get appimagePackageId => 'ID du paquet';

  @override
  String get appimageRepositoryId => 'ID de la source (facultatif)';

  @override
  String get appimageUrl => 'Lien de téléchargement du .AppImage';

  @override
  String get appimageInclude =>
      'Filtre de nom de fichier (expression régulière, facultatif)';

  @override
  String get appimageSave => 'Enregistrer';

  @override
  String get appimageCancel => 'Annuler';

  @override
  String get appimageUnbind => 'Retirer la source';

  @override
  String get appimageCheck => 'Rechercher des mises à jour';

  @override
  String get appimageCheckAll => 'Tout vérifier';

  @override
  String get appimageUpdate => 'Mettre à jour';

  @override
  String get appimageRemove => 'Ne plus suivre';

  @override
  String appimageUpdateAvailable(String version) {
    return 'Mise à jour disponible : $version';
  }

  @override
  String get appimageUpToDate => 'À jour';

  @override
  String appimageUpdated(String version) {
    return 'Mise à jour vers $version.';
  }

  @override
  String get appimageNoMatchingAsset =>
      'La source ne contient aucun .AppImage pour cette architecture.';

  @override
  String get appimageNotWritable =>
      'Le dossier de ce fichier n’est pas accessible en écriture, il n’a donc pas été remplacé.';

  @override
  String get appImageInstallTitle => 'Installer UpgradeAll ?';

  @override
  String get appImageInstallBody =>
      'Vous exécutez UpgradeAll directement depuis le fichier téléchargé. L\'installer pour votre compte utilisateur ? Il sera copié dans votre dossier personnel d\'applications, ajouté au menu des applications et pourra ensuite se mettre à jour lui-même. Le fichier d\'origine reste où il est.';

  @override
  String get appImageInstallAction => 'Installer';

  @override
  String get appImageInstallNotNow => 'Pas maintenant';

  @override
  String get appImageInstallDontAskAgain => 'Ne plus demander';

  @override
  String get appImageInstalledTitle => 'UpgradeAll est installé';

  @override
  String get appImageInstalledBody =>
      'UpgradeAll a été copié dans votre dossier personnel d\'applications et ajouté au menu des applications. Ouvrir la copie installée maintenant ?';

  @override
  String get appImageInstalledLaunch => 'Ouvrir la copie installée';

  @override
  String get appImageInstalledLater => 'Pas maintenant';

  @override
  String appImageInstallFailed(String error) {
    return 'Impossible d\'installer UpgradeAll : $error';
  }

  @override
  String get appImageUninstall => 'Supprimer la copie installée';

  @override
  String get appImageUninstallSubtitle =>
      'Supprime l\'AppImage installée, son entrée du menu des applications et son icône';

  @override
  String get appImageUninstallBody =>
      'Cela supprime l\'AppImage installée, son entrée du menu des applications et son icône. Le fichier téléchargé à l\'origine n\'est pas supprimé.';

  @override
  String get appImageUninstallAction => 'Supprimer';

  @override
  String get appImageUninstalled =>
      'La copie installée d\'UpgradeAll a été supprimée';

  @override
  String get appImageUpdatedRestart =>
      'UpgradeAll a été mis à jour. Redémarrez-le pour utiliser la nouvelle version.';

  @override
  String get appImageUpdateNotWritable =>
      'Une nouvelle version d\'UpgradeAll est disponible, mais le dossier qui la contient n\'est pas accessible en écriture, elle n\'a donc pas été remplacée.';

  @override
  String get appImageUpdateVerificationFailed =>
      'La mise à jour d\'UpgradeAll téléchargée a échoué à la vérification et n\'a pas été installée.';

  @override
  String get syspkgRefreshMetadata => 'Actualiser les dépôts';

  @override
  String syspkgRefreshConfirmTitle(String manager) {
    return 'Actualiser $manager';
  }

  @override
  String syspkgRefreshSuccess(String manager) {
    return 'Les métadonnées de $manager ont été actualisées.';
  }

  @override
  String syspkgRefreshSuccessElevated(String manager, String method) {
    return 'Les métadonnées de $manager ont été actualisées avec autorisation via $method.';
  }

  @override
  String syspkgRefreshFailed(String manager) {
    return 'Échec de l\'actualisation des métadonnées de $manager.';
  }

  @override
  String get syspkgScopeInstalled => 'Installés';

  @override
  String get syspkgScopeAll => 'Tous disponibles';

  @override
  String get syspkgSearchAll => 'Rechercher tous les paquets disponibles';

  @override
  String get syspkgSearchAllPrompt =>
      'Saisissez un mot-clé pour rechercher tous les paquets disponibles.';

  @override
  String get syspkgInstalledBadge => 'Installé';

  @override
  String get settingsGetterDaemon => 'Service d\'arrière-plan getter';

  @override
  String get getterDaemonAutoStart => 'Démarrer getter automatiquement';

  @override
  String get getterDaemonAutoStartBody =>
      'Démarre automatiquement le service d\'arrière-plan getter lorsqu\'il n\'est pas en cours d\'exécution. Il s\'agit du paramètre daemon.auto_start de getter.';

  @override
  String get webuiPort => 'Port de l\'interface web';

  @override
  String get webuiPortBody =>
      'Port utilisé par le lanceur de l\'interface web d\'UpgradeAll. Par défaut : 6262.';

  @override
  String get webuiPortInvalid => 'Saisissez un port compris entre 1 et 65535.';

  @override
  String get webuiPortUseDefault => 'Utiliser la valeur par défaut';

  @override
  String get getterDaemonNotRunning =>
      'Le service d\'arrière-plan getter n\'est pas en cours d\'exécution';

  @override
  String get getterDaemonNotRunningBody =>
      'Le démarrage automatique est désactivé et aucun démon getter n\'est en cours d\'exécution.';

  @override
  String get getterDaemonStartOnce => 'Démarrer une fois';

  @override
  String get getterDaemonStartHint =>
      'Vous pouvez aussi exécuter getter daemon vous-même ou le confier à un gestionnaire de services comme systemd ou launchd.';

  @override
  String getterDaemonStartFailed(String error) {
    return 'Impossible de démarrer le service d\'arrière-plan getter : $error';
  }

  @override
  String get uninstallSelf => 'Désinstaller UpgradeAll';

  @override
  String get uninstallSelfSubtitle => 'Supprime UpgradeAll de cet appareil';

  @override
  String get uninstallSelfTitle => 'Désinstaller UpgradeAll ?';

  @override
  String get uninstallSelfBody =>
      'UpgradeAll sera supprimé, ainsi que ses raccourcis du menu Démarrer et du Bureau. Vos données sont conservées, sauf si vous choisissez de les supprimer.';

  @override
  String get uninstallSelfDeleteData => 'Supprimer aussi mes données';

  @override
  String get uninstallSelfKeepDataHint =>
      'Paramètres, applications suivies et fichiers téléchargés';

  @override
  String get uninstallSelfAction => 'Désinstaller';

  @override
  String uninstallSelfFailed(String error) {
    return 'Impossible de désinstaller UpgradeAll : $error';
  }

  @override
  String get windowsInstallTitle => 'Installer UpgradeAll ?';

  @override
  String get windowsInstallBody =>
      'Vous exécutez UpgradeAll en dehors de son emplacement d\'installation. L\'installer pour votre compte d\'utilisateur ? Il sera installé dans votre dossier de programmes personnel et ajouté au menu Démarrer, et pourra ensuite se mettre à jour tout seul. Aucun droit d\'administrateur n\'est nécessaire.';

  @override
  String get windowsInstallAction => 'Installer';

  @override
  String get windowsInstallNotNow => 'Pas maintenant';

  @override
  String get windowsInstallDontAskAgain => 'Ne plus demander';

  @override
  String get windowsInstalling =>
      'Téléchargement du programme d\'installation d\'UpgradeAll…';

  @override
  String windowsInstallFailed(String error) {
    return 'Impossible d\'installer UpgradeAll : $error';
  }

  @override
  String get windowsUpdatingRestart =>
      'UpgradeAll va se fermer et installer la mise à jour. Il se rouvrira une fois la mise à jour terminée.';

  @override
  String get windowsUpdateVerificationFailed =>
      'La mise à jour d\'UpgradeAll téléchargée a échoué à la vérification et n\'a pas été installée.';

  @override
  String get discoverStoreEmpty =>
      'Cette boutique ne contient pas encore d’applications.';

  @override
  String discoverPatSet(String provider) {
    return 'Le PAT $provider est configuré';
  }

  @override
  String get discoverRemovePatButton => 'Supprimer le PAT';

  @override
  String get discoverCategoryWindowsApps => 'Applications Windows';

  @override
  String get discoverCategoryMacosApps => 'Applications macOS';

  @override
  String platformPackageEscalatedNotice(String method) {
    return 'Terminé avec l\'autorisation d\'administrateur système ($method).';
  }

  @override
  String get selfInstallManagedExternally =>
      'Géré par un gestionnaire de paquets externe ; l’auto-installation est désactivée';

  @override
  String get uninstallSelfLinuxBody =>
      'UpgradeAll, son entrée de menu et son icône seront supprimés. Vos données sont conservées sauf si vous choisissez de les supprimer.';

  @override
  String get uninstallSelfMacBody =>
      'UpgradeAll sera placé dans la corbeille. Vos données sont conservées sauf si vous choisissez de les supprimer.';

  @override
  String get uninstallSelfAndroidBody =>
      'Android vous demandera de confirmer avant de désinstaller UpgradeAll.';

  @override
  String get uninstallSelfAndroidDataNote =>
      'Sur l\'écran suivant, Android vous permet de choisir si les données d\'UpgradeAll doivent être conservées.';

  @override
  String get clearCache => 'Vider le cache';

  @override
  String clearCacheSubtitle(String size) {
    return 'Taille du cache : $size';
  }

  @override
  String get clearCacheSubtitleUnknown =>
      'Libère l\'espace utilisé par les fichiers temporaires';

  @override
  String clearCacheDone(String size) {
    return 'Cache vidé. Taille du cache : $size';
  }

  @override
  String clearCacheFailed(String error) {
    return 'Impossible de vider le cache : $error';
  }

  @override
  String get settingsTelemetry => 'Diagnostics et rapports de plantage';

  @override
  String get settingsTelemetryBody =>
      'Envoyer des données d’utilisation et de performances ainsi que des rapports de plantage pour améliorer UpgradeAll';

  @override
  String get settingsTelemetrySaveFailed =>
      'Impossible de modifier le réglage des diagnostics et des rapports de plantage';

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
