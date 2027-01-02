// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'UpgradeAll';

  @override
  String get navUpdates => 'Actualizaciones';

  @override
  String get navLibrary => 'Biblioteca';

  @override
  String get navTasks => 'Tareas';

  @override
  String get navSources => 'Fuentes';

  @override
  String get settings => 'Configuración';

  @override
  String get addPackage => 'Añadir aplicación';

  @override
  String updatesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actualizaciones disponibles',
      one: '1 actualización disponible',
      zero: 'Todas las aplicaciones están actualizadas',
    );
    return '$_temp0';
  }

  @override
  String get updateAll => 'Actualizar todo';

  @override
  String updateSelected(int count) {
    return 'Actualizar ($count)';
  }

  @override
  String get selectPackages => 'Seleccionar aplicaciones';

  @override
  String get selectAll => 'Seleccionar todo';

  @override
  String get cancelSelection => 'Cancelar selección';

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seleccionado',
      zero: 'Seleccionar aplicaciones',
    );
    return '$_temp0';
  }

  @override
  String get needsPermissions => 'Necesita permisos';

  @override
  String get needsPermissionsBody =>
      'Actualizar todo omite estos. Marque para incluirlos.';

  @override
  String permissionNew(String names) {
    return 'Nuevos permisos: $names';
  }

  @override
  String get freeNetworkPermission =>
      'Acceso a Internet para scripts de la aplicación';

  @override
  String get autoSelected => 'Seleccionado automáticamente por Actualizar todo';

  @override
  String get checking => 'Comprobando…';

  @override
  String get queued => 'En cola';

  @override
  String get downloading => 'Descargando';

  @override
  String get installing => 'Instalando';

  @override
  String get waitingUser => 'Confirmar instalación';

  @override
  String get done => 'Hecho';

  @override
  String get failed => 'Fallido';

  @override
  String get cancelled => 'Cancelado';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String progressBytes(String current, String total) {
    return '$current / $total';
  }

  @override
  String get checkForUpdates => 'Buscar actualizaciones';

  @override
  String get sectionAvailable => 'Actualizaciones disponibles';

  @override
  String get sectionPinned => 'Fijado';

  @override
  String get sectionAttention => 'Necesita atención';

  @override
  String get sectionUpToDate => 'Actualizado';

  @override
  String summaryNotInstalled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paquetes no instalados',
      one: '1 paquete no instalado',
    );
    return '$_temp0';
  }

  @override
  String get updateStatusUnknown => 'Estado desconocido';

  @override
  String summaryUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paquetes con estado desconocido',
      one: '1 paquete con estado desconocido',
    );
    return '$_temp0';
  }

  @override
  String showUpToDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Mostrar $count paquetes actualizados',
      one: 'Mostrar 1 paquete actualizado',
    );
    return '$_temp0';
  }

  @override
  String get getterUnavailable => 'No se pudo cargar tu lista de aplicaciones';

  @override
  String get startupDiagnostics => 'Problemas de inicio';

  @override
  String get setUpInstalledApps => 'Configurar aplicaciones instaladas';

  @override
  String get setUpInstalledAppsBody =>
      'Elegir aplicaciones instaladas para que UpgradeAll las rastree';

  @override
  String get importLegacy => 'Importar desde UpgradeAll 0.x';

  @override
  String get importLegacyBody =>
      'Restaurar aplicaciones rastreadas y revisar informes de migración';

  @override
  String get legacyRecoveryNote =>
      'Tu antigua base de datos y preferencias aún están en este dispositivo. Revisa los permisos de las fuentes, inicia sesión nuevamente y vuelve a introducir tu contraseña de WebDAV. La instalación automática y la configuración personalizada de descargas no se migraron.';

  @override
  String get searchPackages => 'Buscar aplicaciones';

  @override
  String get filterAll => 'Todas';

  @override
  String get filterUpdates => 'Actualizaciones';

  @override
  String get filterPinned => 'Fijado';

  @override
  String get filterNetwork => 'Red';

  @override
  String get filterNotInstalled => 'No instalada';

  @override
  String get platformFilter => 'Plataforma';

  @override
  String get platformOther => 'Otro';

  @override
  String get localDevice => 'Este dispositivo';

  @override
  String get remoteDeviceOffline => 'Sin conexión';

  @override
  String get libraryEmpty => 'Ninguna aplicación coincide';

  @override
  String get libraryEmptyBody => 'Prueba otro filtro o agrega una aplicación.';

  @override
  String installedVersionLine(String installed, String latest) {
    return '$installed instalada • $latest disponible';
  }

  @override
  String upToDateLine(String installed) {
    return '$installed instalada • actualizada';
  }

  @override
  String noCandidatesLine(String installed) {
    return '$installed instalada • no se encontró una versión más reciente';
  }

  @override
  String get notInstalledLine => 'No instalada';

  @override
  String get versionUnknown => 'desconocido';

  @override
  String get statusAvailable => 'Actualización disponible';

  @override
  String get statusUpToDate => 'Actualizado';

  @override
  String get statusNoCandidates => 'No se encontró una versión más reciente';

  @override
  String get statusNotInstalled => 'No instalada';

  @override
  String pinnedTo(String version) {
    return 'Fijado a $version';
  }

  @override
  String get installedLabel => 'Instalado';

  @override
  String get latestLabel => 'Último';

  @override
  String get packageIdLabel => 'Nombre del paquete de la aplicación';

  @override
  String get detailChangelog => 'Novedades';

  @override
  String get detailVersions => 'Versiones';

  @override
  String get detailSources => 'Fuentes';

  @override
  String get detailDiagnostics => 'Cosas para revisar';

  @override
  String get detailSecurity => 'Avisos de seguridad';

  @override
  String get noAdvisories =>
      'No hay avisos conocidos para la versión instalada';

  @override
  String get networkAccessRequired => 'Se requiere acceso a la red';

  @override
  String get update => 'Actualizar';

  @override
  String get checkUpdate => 'Verificar actualización';

  @override
  String get pinVersion => 'Fijar versión';

  @override
  String get unpinVersion => 'Desfijar';

  @override
  String get pinDialogTitle => 'Fijar a una versión';

  @override
  String get pinDialogBody =>
      'UpgradeAll no sugerirá versiones más recientes que la que fijas.';

  @override
  String noUpdateTask(String status) {
    return 'No se necesita actualización en este momento.';
  }

  @override
  String get selectPackage => 'Selecciona una aplicación para ver detalles';

  @override
  String get tasksEmpty => 'No hay tareas';

  @override
  String get tasksEmptyBody =>
      'Las descargas e instalaciones iniciadas desde Actualizaciones aparecen aquí.';

  @override
  String get tasksUnavailable =>
      'Las tareas no están disponibles en este momento';

  @override
  String get tasksActive => 'Activo';

  @override
  String get tasksFinished => 'Finalizado';

  @override
  String get cancel => 'Cancelar';

  @override
  String get pause => 'Pausar';

  @override
  String get resume => 'Reanudar';

  @override
  String get retry => 'Reintentar';

  @override
  String get clearFinished => 'Borrar finalizados';

  @override
  String get sourcesRepositories => 'Fuentes de la aplicación';

  @override
  String get sourcesRepositoriesBody =>
      'Cuando la misma aplicación proviene de varias fuentes, la fuente listada más arriba gana.';

  @override
  String priority(int value) {
    return 'Prioridad $value';
  }

  @override
  String get sourcesProviders => 'Tipos de fuente';

  @override
  String get sourcesProvidersBody =>
      'Los tipos de sitios web y servicios que UpgradeAll puede verificar para actualizaciones.';

  @override
  String get sourcesGenerate => 'Agregar aplicaciones automáticamente';

  @override
  String get sourcesGenerateBody =>
      'Escanear aplicaciones instaladas, F-Droid o GitHub y agregarlas';

  @override
  String get repositoryLocal => 'Agregado en este dispositivo';

  @override
  String get repositoryOfficial => 'Catálogo oficial de aplicaciones';

  @override
  String get repositoryAutogen => 'Generado desde tu dispositivo';

  @override
  String get repositoryOther => 'Otra fuente';

  @override
  String get loading => 'Cargando…';

  @override
  String get errorTitle => 'Algo salió mal';

  @override
  String get settingsAppearance => 'Apariencia';

  @override
  String get themeMode => 'Tema';

  @override
  String get themeSystem => 'Seguir el sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get dynamicColor => 'Color dinámico';

  @override
  String get dynamicColorBody =>
      'Usar los colores del fondo de pantalla (Material You) cuando la plataforma los proporcione';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystem => 'Seguir el sistema';

  @override
  String get settingsUpdates => 'Actualizaciones';

  @override
  String get backgroundChecks => 'Comprobaciones en segundo plano';

  @override
  String get backgroundChecksBody =>
      'Comprobar periódicamente las aplicaciones rastreadas para actualizaciones.';

  @override
  String get notifyUpdates => 'Notificar sobre actualizaciones';

  @override
  String get settingsData => 'Datos y migración';

  @override
  String get nodeIdTitle => 'ID de nodo de este dispositivo';

  @override
  String get nodeIdEdit => 'Ver o cambiar el UUID de este dispositivo';

  @override
  String get nodeIdRandom => 'Generar ID aleatorio';

  @override
  String get nodeIdConfirm => 'Confirmar';

  @override
  String get nodeIdInvalid =>
      'Introduce un UUIDv4 válido o genera un ID aleatorio.';

  @override
  String get nodeIdUnavailable =>
      'No se pudo leer el ID actual. Confirma un nuevo ID para sustituirlo.';

  @override
  String get nodeIdError =>
      'Falló la operación con el ID de nodo. Vuelve a intentarlo.';

  @override
  String get nodeIdSaved => 'ID de nodo guardado.';

  @override
  String get backupNodeIdNote =>
      'Las copias de seguridad incluyen el ID de nodo de este dispositivo. Puedes elegir si restaurarlo.';

  @override
  String get restoreNodeId => '¿Restaurar el ID de nodo?';

  @override
  String get restoreNodeIdHelp => '¿Cuándo debo restaurar el ID?';

  @override
  String get restoreNodeIdUse =>
      'Restaura el ID solo si sustituyes el dispositivo anterior o lo restauras desde una copia de seguridad.';

  @override
  String get nodeIdWarning =>
      'No uses el mismo ID en dos dispositivos. Podría provocar un comportamiento imprevisible.';

  @override
  String get restoreBackupTitle => '¿Restaurar la copia de seguridad?';

  @override
  String get restoreBackupAction => 'Restaurar';

  @override
  String get restoreBackupBody =>
      'Se sobrescribirán los archivos de configuración de Getter correspondientes. Se conservarán los archivos que no estén en la copia de seguridad.';

  @override
  String restoreBackupFiles(int count) {
    return 'Archivos: $count';
  }

  @override
  String get logs => 'Registros';

  @override
  String get logsEmpty => 'Aún no hay registros';

  @override
  String get settingsAbout => 'Acerca de';

  @override
  String get aboutBody =>
      'Mantiene tus aplicaciones actualizadas, como lo hace una tienda de aplicaciones.';

  @override
  String get previewBadge => 'Vista previa';

  @override
  String get addPackageInputLabel =>
      'Enlace o nombre del paquete de la aplicación';

  @override
  String get addPackageInputHint =>
      'https://github.com/owner/repo · android/app/org.fdroid.fdroid';

  @override
  String addPackageDetected(String provider) {
    return 'Fuente reconocida: $provider';
  }

  @override
  String get addPackageUnknown => 'Ninguna fuente reconoce esto';

  @override
  String get addPackageContinue => 'Continuar';

  @override
  String get addPackageOtherWays => 'Otras formas de agregar';

  @override
  String get addScanInstalled => 'Escanear aplicaciones instaladas';

  @override
  String get addScanInstalledBody =>
      'Comparar las aplicaciones de este dispositivo con F-Droid y otros catálogos';

  @override
  String get addFromGithub => 'Desde un repositorio de GitHub';

  @override
  String get addFromGithubBody => 'Rastrear versiones de owner/repo';

  @override
  String get devices => 'Dispositivos';

  @override
  String get devicesBody =>
      'Guardar una dirección no inicia una conexión con el dispositivo. Eliminarla no anula la vinculación.';

  @override
  String get addDevice => 'Agregar dispositivo';

  @override
  String get deviceInventory => 'Inventario guardado';

  @override
  String get deviceInventoryUnknown =>
      'No hay ningún inventario guardado para este dispositivo.';

  @override
  String get deviceInventoryEmpty => 'El inventario guardado está vacío.';

  @override
  String get deviceInventoryError => 'No se pudo leer el inventario guardado.';

  @override
  String get deviceInventoryStale =>
      'Es posible que esta copia local esté desactualizada.';

  @override
  String deviceInventoryCaptured(String time, int revision) {
    return 'Captura: $time · Revisión $revision';
  }

  @override
  String deviceInventoryVersions(String installed, String latest) {
    return 'Versión instalada: $installed · Última versión: $latest';
  }

  @override
  String deviceInventoryEffective(String version) {
    return 'Versión instalada usada para comparar: $version';
  }

  @override
  String get deviceUnpair => 'Desvincular';

  @override
  String get deviceUnpairWarning =>
      'Este dispositivo revocará el acceso del otro dispositivo y cancelará la suscripción al inventario. Las direcciones guardadas se eliminarán de forma predeterminada.';

  @override
  String get deviceUnpairKeepAddresses =>
      'Conservar las direcciones como dispositivos pendientes de vinculación';

  @override
  String get deviceSubscription => 'Suscripción al inventario';

  @override
  String get deviceSubscriptionHint =>
      'Suscríbete aquí para solicitar el inventario del dispositivo vinculado. El otro dispositivo debe autorizar el acceso por separado. Si cancelas la suscripción, se conservará la copia local.';

  @override
  String get deviceSubscribed => 'Suscripción activa';

  @override
  String get deviceNotSubscribed => 'Sin suscripción';

  @override
  String get deviceSubscribe => 'Suscribirse';

  @override
  String get deviceUnsubscribe => 'Cancelar suscripción';

  @override
  String get deviceSubscriptionError =>
      'No se pudo confirmar el estado de la suscripción. Vuelve a abrir la suscripción para comprobarlo.';

  @override
  String get devicePermissions => 'Permisos del dispositivo';

  @override
  String get devicePermissionsHint =>
      'Elige qué puede hacer aquí el dispositivo vinculado. Desmarca todo para mantener la vinculación sin permitir el acceso.';

  @override
  String get devicePermissionsSaveError =>
      'No se pudo confirmar el cambio. Vuelve a abrir los permisos del dispositivo para comprobar la configuración actual.';

  @override
  String get peerReconcileTitle => 'Intervalo de comprobación de inventarios';

  @override
  String get peerReconcileHint =>
      'Comprueba los inventarios a los que te has suscrito en los dispositivos conectados. Este ajuste no inicia ninguna conexión.';

  @override
  String get peerReconcileSeconds => 'Intervalo en segundos';

  @override
  String get peerReconcileOff =>
      'Introduce 0 para desactivar las comprobaciones periódicas. Se seguirá comprobando el inventario al conectar y al recibir avisos de cambios.';

  @override
  String get peerReconcileInvalid =>
      'Introduce un número entero entre 0 y 4294967295.';

  @override
  String get peerReconcileError =>
      'No se pudo confirmar el intervalo. Vuelve a abrir este ajuste para comprobar el valor guardado.';

  @override
  String get pairingDefaults => 'Permisos de vinculación predeterminados';

  @override
  String get pairingSelection => 'Verificar dispositivo y permisos';

  @override
  String get pairingDefaultsHint =>
      'Elige qué permisos se marcarán por defecto para los dispositivos nuevos. Los permisos actuales no cambiarán.';

  @override
  String get pairingSelectionHint =>
      'Compara ambas huellas con las del otro dispositivo. Elige qué puede hacer aquí el otro dispositivo.';

  @override
  String get pairingLocalFingerprint => 'Este dispositivo · SHA-256';

  @override
  String get pairingPeerFingerprint => 'Otro dispositivo · SHA-256';

  @override
  String get pairingScan => 'Escanear código QR';

  @override
  String get pairingScanMatch =>
      'La huella del otro dispositivo coincide. Comprueba también la tuya en ese dispositivo.';

  @override
  String get pairingScanMismatch =>
      'El código no coincide con la huella del otro dispositivo. No los vincules si las huellas son distintas.';

  @override
  String get pairingScanUnavailable =>
      'Sin resultado. Comprueba las huellas manualmente o vuelve a intentarlo.';

  @override
  String get pairingVerified =>
      'He comprobado ambas huellas en el otro dispositivo.';

  @override
  String get pairingInventory =>
      'Leer la lista de aplicaciones de este dispositivo';

  @override
  String get pairingCache => 'Guardar en caché los datos compartidos';

  @override
  String get pairingForward =>
      'Reenviar datos (solo por compatibilidad, no se requiere para el enrutamiento)';

  @override
  String get pairingControl => 'Solicitar acciones remotas';

  @override
  String get pairingContinue => 'Confirmar vinculación';

  @override
  String get pairingLoadError =>
      'No se pudieron cargar los permisos de vinculación.';

  @override
  String get pairingSaveError =>
      'No se pudieron guardar los permisos predeterminados.';

  @override
  String get deviceName => 'Nombre del dispositivo';

  @override
  String get deviceAddress => 'Dirección (host:port)';

  @override
  String get devicePair => 'Vincular';

  @override
  String get deviceSaveLater => 'Guardar solo la dirección';

  @override
  String get editDevice => 'Editar dispositivo';

  @override
  String get devicePending => 'No disponible · Vinculación pendiente';

  @override
  String get devicePaired => 'Vinculado · Estado de conexión desconocido';

  @override
  String get removeDeviceAddress =>
      'Eliminar la dirección y mantener la vinculación';

  @override
  String get devicePairError =>
      'La vinculación no está disponible. No se guardó nada. Para conservar solo la dirección, elige «Guardar solo la dirección».';

  @override
  String get peerUnreachable =>
      'No se pudo contactar con el dispositivo. No se guardó nada. Para conservar solo la dirección, elige «Guardar solo la dirección».';

  @override
  String get deviceIdentityMismatch =>
      'La identidad del dispositivo no coincide. Comprueba el dispositivo y su clave.';

  @override
  String get deviceBindingMismatch =>
      'Los registros de vinculación no coinciden. Vuelve a comprobar ambas huellas en los dos dispositivos.';

  @override
  String get deviceUnconfirmed =>
      'No se confirmó la vinculación. Comprueba ambos dispositivos antes de volver a intentarlo.';

  @override
  String get deviceInvalid =>
      'Comprueba el nombre y la dirección del dispositivo (host:port).';

  @override
  String get deviceLoadError => 'No se pudo cargar la lista de dispositivos.';

  @override
  String get deviceSaveError =>
      'No se pudieron guardar los cambios del dispositivo.';

  @override
  String get deviceRpcUrl => 'Dirección del dispositivo';

  @override
  String get localEndpoint => 'En este dispositivo';

  @override
  String get removeDevice => 'Eliminar dispositivo';

  @override
  String get add => 'Agregar';

  @override
  String deviceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dispositivos',
      one: '1 dispositivo',
    );
    return '$_temp0';
  }

  @override
  String get grantAll => 'Conceder todo';

  @override
  String get grantAllPending => 'Conceder todos los pendientes';

  @override
  String get authorizeAndUpdate => 'Autorizar y actualizar';

  @override
  String get grantConfirmTitle => '¿Conceder estos permisos?';

  @override
  String get grantConfirmBody =>
      'Nada se concede hasta que confirmes. Las fuentes integradas no están preautorizadas.';

  @override
  String get permissionGranted => 'Concedido';

  @override
  String get permissionPending => 'Pendiente';

  @override
  String revokePermission(String name) {
    return 'Revocar $name';
  }

  @override
  String get grantBuiltinSources => 'Conceder fuentes integradas';

  @override
  String get builtinSourcesBody =>
      'GitHub y F-Droid necesitan la misma concesión de permisos que cualquier otra fuente. No están preautorizados.';

  @override
  String get sourceRequestedPermissions => 'Permisos solicitados';

  @override
  String get sourceKindBuiltin => 'Integrado';

  @override
  String get sourceKindExtra => 'Extra';

  @override
  String get settingsConfiguration => 'Configuración avanzada y scripts';

  @override
  String get configurationTitle => 'Configuración avanzada';

  @override
  String get configurationBody =>
      'Canales de actualización, configuración de descargas, listas de aplicaciones y scripts personalizados.';

  @override
  String get configRpcUnavailableTitle => 'Configuración no disponible';

  @override
  String get configRpcUnavailableBody =>
      'Conéctese a un servicio UpgradeAll en funcionamiento para cambiar la configuración, administrar scripts o sincronizar fuentes.';

  @override
  String get configModeSimple => 'Simple';

  @override
  String get configModeAdvanced => 'Avanzado';

  @override
  String get configReadonly => 'Solo lectura';

  @override
  String get configAdvancedCardTitle => 'Edición avanzada';

  @override
  String configAdvancedCardBody(String path) {
    return '$path ha sido personalizado a mano, por lo que los controles simples están ocultos para mantener sus cambios intactos.';
  }

  @override
  String get configOpenRawFile => 'Abrir en editor';

  @override
  String get configOpenFile => 'Abrir archivo';

  @override
  String get configConflictBanner =>
      'Este archivo se cambió en otro lugar. Recárguelo antes de guardar.';

  @override
  String get configReload => 'Recargar';

  @override
  String get configSave => 'Guardar';

  @override
  String configSaved(String path) {
    return 'Guardado $path';
  }

  @override
  String get configRawEditorSlice2bNote =>
      'Editor de texto plano que le advierte si el archivo cambió en otro lugar.';

  @override
  String get configValidationErrors => 'Problemas encontrados';

  @override
  String get configMakeConfSection => 'Configuración general de actualización';

  @override
  String get configFilesSection => 'Archivos de configuración';

  @override
  String get configAcceptKeywords => 'Canales de actualización';

  @override
  String get configFeatures => 'Opciones adicionales';

  @override
  String get configFeatureLocked => 'Siempre activado';

  @override
  String get configMakeOpts => 'Descargas y compilaciones paralelas';

  @override
  String configMakeOptsOutOfRange(String raw, int max) {
    return 'Valor actual $raw supera el máximo del deslizador $max y se conserva sin cambios hasta que lo modifiques.';
  }

  @override
  String configMakeOptsCurrent(String raw) {
    return 'Actual: $raw';
  }

  @override
  String get configMirrors => 'Espejos de descarga';

  @override
  String get configAddMirror => 'Agregar URL del espejo';

  @override
  String get configProxySection => 'Proxy';

  @override
  String get configHttpProxy => 'Proxy HTTP';

  @override
  String get configHttpsProxy => 'Proxy HTTPS';

  @override
  String get configSaveProxy => 'Guardar proxy';

  @override
  String get configHooksTitle => 'Scripts personalizados';

  @override
  String get configHooksBody =>
      'Scripts que se ejecutan automáticamente en ciertos momentos, como después de sincronizar fuentes o instalar una aplicación. Puedes activar o desactivar archivos completos o pasos individuales.';

  @override
  String get configHooksExposedPhases =>
      'Momentos en los que los scripts pueden ejecutarse';

  @override
  String get configHooksEmpty => 'Aún no hay scripts personalizados.';

  @override
  String get configHooksFileEnabled => 'Archivo activado';

  @override
  String get configHooksFileHidden => 'Desactivado';

  @override
  String get configHooksMayAbort => 'Puede detener la operación';

  @override
  String get configEntriesEmpty => 'Nada aquí todavía.';

  @override
  String get configAddAtom => 'Añadir aplicación';

  @override
  String get configAddSet => 'Agregar conjunto';

  @override
  String get configSetName => 'Nombre del conjunto';

  @override
  String get configAtomLabel =>
      'Nombre del paquete de la aplicación (por ejemplo, android/app/org.example)';

  @override
  String get configTags => 'Etiquetas';

  @override
  String get configAddTag => 'Agregar etiqueta';

  @override
  String get configTagFavorite => 'Favorito';

  @override
  String get configNotes => 'Notas';

  @override
  String get configEditNote => 'Editar nota';

  @override
  String get configNoteHint => 'Dejar vacío para eliminar la nota';

  @override
  String configEntryVersion(String version) {
    return 'Versión: $version';
  }

  @override
  String configEntryPinned(String version) {
    return 'Fijado: $version';
  }

  @override
  String get configMaskNotice =>
      'Las aplicaciones ignoradas se omiten al buscar actualizaciones. Esto es independiente de fijar una versión.';

  @override
  String get configWorld => 'Aplicaciones rastreadas';

  @override
  String get configWorldSets => 'Grupos de aplicaciones';

  @override
  String get configWorldSetsHint =>
      'Grupos nombrados de aplicaciones rastreadas.';

  @override
  String get configRepoSync => 'Fuentes de sincronización';

  @override
  String get configRepoSyncRunning => 'Sincronizando fuentes…';

  @override
  String configRepoSyncDone(int synced, int skipped, int failed) {
    return 'Sincronizado $synced · Omitido $skipped · Fallido $failed';
  }

  @override
  String get configRepoSyncPartialFailure =>
      'Algunas fuentes no se pudieron sincronizar';

  @override
  String get configRepoSyncSynced => 'Sincronizado';

  @override
  String get configRepoSyncSkipped => 'Omitido';

  @override
  String get configRepoSyncFailed => 'Fallido';

  @override
  String get configRepoSyncChanged => 'Cambiado';

  @override
  String get configRepoSyncEmpty => 'No se sincronizaron fuentes.';

  @override
  String configLoadFailed(String error) {
    return 'Error al cargar: $error';
  }

  @override
  String get configClose => 'Cerrar';

  @override
  String get configCancel => 'Cancelar';

  @override
  String get configDelete => 'Eliminar';

  @override
  String configLine(int line) {
    return 'Línea $line';
  }

  @override
  String configSavedFormatted(String path) {
    return 'Guardado y formateado $path';
  }

  @override
  String get configEditorUndo => 'Deshacer';

  @override
  String get configEditorRedo => 'Rehacer';

  @override
  String get configEditorWrap => 'Ajustar';

  @override
  String get configEditorComplete => 'Completo';

  @override
  String get configEditorDocs => 'Documentos';

  @override
  String get configEditorCheck => 'Verificar';

  @override
  String get configEditorFormatOnSave => 'Formato (U8)';

  @override
  String get configEditorFormatOnSaveNote =>
      'Al guardar, el archivo se organiza automáticamente (indentación, comillas y finales de línea consistentes).';

  @override
  String get configEditorNoDiagnostics => 'Sin problemas';

  @override
  String configEditorErrorCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errores',
      one: '1 error',
    );
    return '$_temp0';
  }

  @override
  String configEditorWarningCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count advertencias',
      one: '1 advertencia',
    );
    return '$_temp0';
  }

  @override
  String configEditorCursorPos(int line, int column) {
    return 'Ln $line, Col $column';
  }

  @override
  String get configEditorNoCompletions => 'No hay sugerencias en el cursor.';

  @override
  String get configEditorNoHover => 'No hay descripción para este punto.';

  @override
  String get configEditorHoverType => 'Tipo';

  @override
  String get configEditorHoverDefault => 'Predeterminado';

  @override
  String get configEditorHoverInvariants => 'Reglas';

  @override
  String get configEditorSyntaxLua => 'Script';

  @override
  String get configEditorSyntaxIni => 'Archivo de configuración';

  @override
  String get configEditorSyntaxDiff => 'Cambios';

  @override
  String get configEditorSyntaxPortage => 'Lista de aplicaciones';

  @override
  String get configEditorSyntaxPlain => 'Texto plano';

  @override
  String get pending => 'Pendiente…';

  @override
  String get preparing => 'Preparando…';

  @override
  String get verifying => 'Verificando…';

  @override
  String get paused => 'Pausado';

  @override
  String etaRemaining(String eta) {
    return '$eta restante';
  }

  @override
  String get speedStalled => 'Esperando datos…';

  @override
  String get setupSectionTitle => 'Configuración de fuente';

  @override
  String get setupSectionBody =>
      'Configura fuentes integradas y de terceros. Iniciar sesión es opcional, y las contraseñas guardadas permanecen en almacenamiento seguro en este dispositivo.';

  @override
  String get setupPrivacyNone => 'Sin cuenta';

  @override
  String get setupPrivacyAnonymous => 'Anónimo';

  @override
  String get setupPrivacyAccount => 'Cuenta';

  @override
  String get setupStateReady => 'Listo';

  @override
  String get setupStateUnconfigured => 'Necesita configuración';

  @override
  String get setupStateNeedsReauth => 'Necesita iniciar sesión';

  @override
  String get setupStateRateLimited => 'Límite de velocidad alcanzado';

  @override
  String get setupStateNeedsRoot => 'Necesita root';

  @override
  String get setupStateUnavailable => 'No disponible';

  @override
  String get setupStateError => 'Error';

  @override
  String setupRetryAfter(int seconds) {
    return 'Reintentar en ${seconds}s';
  }

  @override
  String get setupRecommended => 'Recomendado';

  @override
  String get setupQuickStart => 'Habilitar sin iniciar sesión';

  @override
  String get setupConfigure => 'Configurar';

  @override
  String get setupSwitchMode => 'Cambiar método de inicio de sesión';

  @override
  String get setupReset => 'Restablecer';

  @override
  String setupResetConfirmTitle(String provider) {
    return 'Restablecer $provider?';
  }

  @override
  String get setupResetConfirmBody =>
      'Borra los detalles de inicio de sesión guardados y restablece esta fuente.';

  @override
  String setupResetDone(String provider) {
    return '$provider restablecer';
  }

  @override
  String setupQuickStartDone(String provider) {
    return '$provider está listo';
  }

  @override
  String get setupThirdPartyBadge => 'De terceros';

  @override
  String get setupEmpty => 'Ninguna fuente puede configurarse en este momento.';

  @override
  String setupLoadFailed(String error) {
    return 'No se pudo cargar la configuración de la fuente: $error';
  }

  @override
  String setupStepRunning(String action) {
    return 'En ejecución $action…';
  }

  @override
  String get setupStepRun => 'Ejecutar';

  @override
  String get setupFieldRequired => 'Este campo es obligatorio.';

  @override
  String get setupFieldInvalidPattern =>
      'El valor no coincide con el formato requerido.';

  @override
  String get setupFieldHelpLink => 'Enlace de ayuda';

  @override
  String get setupCopy => 'Copiar';

  @override
  String get setupCopied => 'Copiado';

  @override
  String get setupCopyUrl => 'Copiar URL';

  @override
  String get setupOpenWebSignIn => 'Abrir inicio de sesión';

  @override
  String get setupWebLoginCancelled =>
      'El inicio de sesión fue cancelado. Puedes intentarlo de nuevo en cualquier momento.';

  @override
  String get setupWebLoginUnavailable =>
      'El inicio de sesión en WebView dentro de la aplicación no está disponible en este host. Copia la URL para finalizar externamente y luego continúa.';

  @override
  String get setupDeviceCodeLabel => 'Código de verificación';

  @override
  String setupDeviceExpiresIn(int seconds) {
    return 'Expira en ${seconds}s';
  }

  @override
  String setupDevicePollInterval(int seconds) {
    return 'Comprueba cada ${seconds}s';
  }

  @override
  String get setupHostCapabilityOptional => 'Opcional';

  @override
  String get setupHostCapabilityCheck => 'Verificar este dispositivo';

  @override
  String get setupHostCapabilityGranted => 'Disponible en este dispositivo';

  @override
  String get setupHostCapabilityMissing => 'No disponible en este dispositivo';

  @override
  String get setupChoiceRequired => 'Selecciona una opción para continuar.';

  @override
  String get setupRetry => 'Reintentar';

  @override
  String setupUseFallback(String mode) {
    return 'Cambiar a $mode';
  }

  @override
  String get setupDone => 'Hecho';

  @override
  String get setupClose => 'Cerrar';

  @override
  String get setupPreferences => 'Preferencias';

  @override
  String get setupCapabilities => 'Capacidades';

  @override
  String get setupActiveMode => 'Método de inicio de sesión actual';

  @override
  String setupErrorCode(String code) {
    return 'Código de error: $code';
  }

  @override
  String get setupStoredSecretsNotice =>
      'Las contraseñas y claves de inicio de sesión van directamente al almacenamiento seguro en este dispositivo y nunca se escriben en archivos de configuración simples.';

  @override
  String get setupRefresh => 'Actualizar';

  @override
  String get logsEmptyBody =>
      'La actividad de comprobaciones de actualización, descargas y sincronizaciones aparece aquí.';

  @override
  String get logsUnavailable =>
      'Los registros de actividad no están disponibles en esta conexión.';

  @override
  String get logsRefresh => 'Recargar registros';

  @override
  String get logsTail => 'Cargar nuevos registros';

  @override
  String get logsCopy => 'Copiar registros';

  @override
  String get logsClear => 'Borrar registros';

  @override
  String get logsClearConfirmTitle => '¿Borrar registros?';

  @override
  String get logsClearConfirmBody =>
      'Esto elimina todos los mensajes de registro almacenados en la memoria.';

  @override
  String get logsCancel => 'Cancelar';

  @override
  String logsCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensajes de registro',
      one: '1 mensaje de registro',
    );
    return 'Borrado $_temp0';
  }

  @override
  String logsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mensajes de registro',
      one: '1 mensaje de registro',
    );
    return 'Copiado $_temp0';
  }

  @override
  String get logsLevelAll => 'Todas';

  @override
  String get logsLevelInfo => 'Información y superior';

  @override
  String get logsLevelWarn => 'Advertencias y errores';

  @override
  String get logsLevelError => 'Solo errores';

  @override
  String get logsSearchHint => 'Filtrar por destino, mensaje o campos';

  @override
  String logsStats(int buffered, int capacity) {
    return '$buffered de $capacity en búfer';
  }

  @override
  String logsDropped(int count) {
    return '$count descartados desde la última consulta';
  }

  @override
  String get logsLoadFailed => 'No se pudieron cargar los registros';

  @override
  String get logsRetry => 'Reintentar';

  @override
  String get logsNoMatch => 'Ningún registro coincide con los filtros actuales';

  @override
  String get filterMagisk => 'Magisk';

  @override
  String get magiskTrackedHeader => 'Módulos de Magisk rastreados';

  @override
  String get magiskInstalledHeader => 'Módulos instalados no rastreados';

  @override
  String get magiskNoTracked => 'No hay módulos de Magisk rastreados.';

  @override
  String get magiskRefresh => 'Actualizar módulos instalados';

  @override
  String get magiskUnavailableTitle => 'Módulos instalados no disponibles';

  @override
  String get magiskUnavailableBody =>
      'Los módulos instalados de Magisk/KernelSU/APatch solo se pueden listar en un dispositivo Android rooteado con un administrador de módulos. Los módulos de Magisk rastreados aún se muestran arriba.';

  @override
  String get magiskInstalledEmpty => 'No hay módulos de Magisk instalados.';

  @override
  String get magiskAllInstalledTracked =>
      'Todos los módulos instalados ya están rastreados.';

  @override
  String get magiskInstalledOnDevice => 'Instalado';

  @override
  String get magiskEnabled => 'Habilitado';

  @override
  String get magiskDisabled => 'Deshabilitado';

  @override
  String get magiskPendingReboot => 'Reinicio pendiente';

  @override
  String get magiskRemoveMarked => 'Marcado para eliminación';

  @override
  String get magiskNotTracked => 'No rastreado';

  @override
  String get trackingOptionsTitle => 'Preferencias de actualización';

  @override
  String get trackingUnavailable =>
      'Las preferencias de actualización no están disponibles en esta conexión.';

  @override
  String get trackingLoadFailed =>
      'No se pudieron cargar las preferencias de actualización';

  @override
  String get trackingNotTracked =>
      'Esta aplicación no está siendo rastreada, por lo que no tiene preferencias de actualización.';

  @override
  String trackingSaveFailed(String error) {
    return 'No se pudo guardar: $error';
  }

  @override
  String get trackingPinTitle => 'Establecer la versión actual manualmente';

  @override
  String get trackingPinBody =>
      'Si UpgradeAll no puede leer correctamente la versión instalada de esta aplicación, ingrese la versión que tiene ahora. UpgradeAll la comparará al buscar actualizaciones. Esto no detiene las actualizaciones.';

  @override
  String get trackingPinLabel => 'Versión actual';

  @override
  String get trackingPinSet => 'Guardar versión';

  @override
  String get trackingPinClear => 'Usar versión detectada';

  @override
  String get trackingPinInvalid => 'Ingrese una versión sin espacios.';

  @override
  String get trackingEntryMissing =>
      'No se pudo encontrar dónde se rastrea esta aplicación.';

  @override
  String get trackingBetaTitle => 'Incluir versiones beta';

  @override
  String get trackingBetaBody =>
      'También ofrecer versiones beta de esta aplicación como actualizaciones.';

  @override
  String get trackingPrereleaseTitle => 'Incluir versiones de vista previa';

  @override
  String get trackingPrereleaseBody =>
      'También ofrecer versiones preliminares (pre-lanzamiento) de esta aplicación. Las versiones beta y preliminares se eligen por separado.';

  @override
  String get trackingMaskTitle => 'Ignorar actualizaciones de esta aplicación';

  @override
  String get trackingMaskBody =>
      'Dejar de ofrecer actualizaciones para esta aplicación. Puedes activarlo nuevamente en cualquier momento.';

  @override
  String get trackingMaskInherited =>
      'Las actualizaciones de esta aplicación se ignoran debido a una regla general. Cámbiala en el editor de texto.';

  @override
  String get trackingTagsLabel => 'Etiquetas';

  @override
  String get trackingTagsHelp => 'Separe las etiquetas con comas.';

  @override
  String get trackingNoteLabel => 'Nota';

  @override
  String get trackingSaveTagsNotes => 'Guardar etiquetas y nota';

  @override
  String get trackingOpenInEditor => 'Abrir en el editor de texto';

  @override
  String trackingAdvancedFile(String path) {
    return 'La configuración de $path fue personalizada manualmente';
  }

  @override
  String get trackingAdvancedBody =>
      'Los controles simples están ocultos para configuraciones editadas a mano. Cámbialos en el editor de texto.';

  @override
  String get discoverTitle => 'Descubrir aplicaciones';

  @override
  String get discoverReload => 'Recargar';

  @override
  String get discoverSearchHint => 'Buscar aplicaciones de tus fuentes';

  @override
  String get discoverCategoryCoolapk => 'CoolApk';

  @override
  String get discoverTrack => 'Rastrear';

  @override
  String get discoverUntrack => 'Dejar de rastrear';

  @override
  String get discoverTrackedBadge => 'Rastreado';

  @override
  String discoverTracked(String name) {
    return 'Ahora rastreando $name';
  }

  @override
  String discoverUntracked(String name) {
    return 'Se dejó de rastrear $name';
  }

  @override
  String discoverResultCount(int visible, int total) {
    return '$visible de $total aplicaciones';
  }

  @override
  String get discoverNoMatches => 'Ninguna aplicación coincide';

  @override
  String get discoverEmptyTitle => 'Aún no hay aplicaciones de tus fuentes';

  @override
  String get discoverEmptyBody =>
      'Agrega y sincroniza la fuente oficial de aplicaciones para explorar sus aplicaciones.';

  @override
  String get discoverEmptyConfiguredBody =>
      'La fuente oficial está configurada, pero no se encontraron aplicaciones. Sincronízala y luego recarga.';

  @override
  String get discoverUnavailableTitle => 'No se pueden explorar las fuentes';

  @override
  String get discoverUnavailableBody =>
      'Esta conexión no puede listar aplicaciones de tus fuentes.';

  @override
  String get discoverLoadFailed =>
      'No se pudieron cargar aplicaciones de tus fuentes';

  @override
  String get discoverOfficialTitle => 'Fuente oficial de aplicaciones';

  @override
  String get discoverOfficialBody =>
      'Agrega la fuente oficial de la aplicación UpgradeAll (DUpdateSystem/UpgradeAll-rules) y sincronízala.';

  @override
  String get discoverOfficialConfigured => 'Agregado';

  @override
  String get discoverOfficialAdd => 'Agregar y sincronizar';

  @override
  String get discoverOfficialSync => 'Sincronizar';

  @override
  String discoverOfficialAdded(String alias) {
    return 'Agregado y sincronizado $alias';
  }

  @override
  String discoverOfficialSynced(String alias) {
    return 'Sincronizado $alias';
  }

  @override
  String discoverOfficialSyncFailed(String alias, String error) {
    return 'Sincronización de $alias fallida: $error';
  }

  @override
  String get discoverRepoSynced => 'sincronizado';

  @override
  String get discoverRepoNotSynced => 'no sincronizado';

  @override
  String discoverRepoBranch(String branch) {
    return 'rama $branch';
  }

  @override
  String discoverRepoBranchMismatch(String actual, String expected) {
    return 'Esta fuente está activa $actual, pero está configurada para seguir $expected. Sincroniza para cambiar.';
  }

  @override
  String discoverRepoPackageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aplicaciones',
      one: '1 aplicación',
    );
    return '$_temp0';
  }

  @override
  String discoverInvalidPackages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'No se pudieron leer $count aplicaciones',
      one: 'No se pudo leer 1 aplicación',
    );
    return '$_temp0';
  }

  @override
  String get authorizePermission => 'Autorizar';

  @override
  String get permissionNameNetwork => 'Acceso a la red';

  @override
  String permissionNameNetworkHost(String host) {
    return 'Acceso a la red a $host';
  }

  @override
  String permissionNameSource(String source) {
    return 'Usar la fuente $source';
  }

  @override
  String permissionNameBridge(String bridge) {
    return 'Uso de la $bridge puente';
  }

  @override
  String permissionNameOther(String id) {
    return 'Permiso $id';
  }

  @override
  String get permissionRequiredNetwork =>
      'Se requiere permiso de acceso a la red';

  @override
  String permissionRequiredNamed(String names) {
    return 'Permiso requerido: $names';
  }

  @override
  String get permissionRequiredGeneric => 'Permiso requerido';

  @override
  String permissionRequiredTapToAuthorize(String summary) {
    return '$summary. Toque Autorizar para revisar y concederlo.';
  }

  @override
  String get permissionRequiredDetailBody =>
      'Este paquete no se puede verificar hasta que otorgue el permiso faltante. Nada se concede hasta que confirme.';

  @override
  String get authorizeAttention => 'Autorizar';

  @override
  String get summaryNeedsIntervention => 'Acción requerida';

  @override
  String summaryNeedsAttentionBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paquetes necesitan atención',
      one: '1 paquete necesita atención',
    );
    return '$_temp0';
  }

  @override
  String get autogenPasteUrlQuickFill =>
      'Pegue URL para autocompletar rápidamente';

  @override
  String get autogenSupportedSources => 'Agregar desde';

  @override
  String get autogenGithubSource => 'proyecto de GitHub';

  @override
  String get autogenGitlabSource => 'proyecto de GitLab';

  @override
  String get autogenCodebergSource => 'proyecto de Codeberg';

  @override
  String get autogenGiteaSource => 'Proyecto de Gitea / Forgejo';

  @override
  String get autogenGitSource => 'Repositorio Git (etiquetas / .zip)';

  @override
  String get autogenGitSourceBody =>
      'Seguir las etiquetas del repositorio Git remoto y descargar el código fuente en un archivo .zip';

  @override
  String get autogenGiteaHost => 'Host de Gitea / Forgejo';

  @override
  String get autogenGitRemoteUrl => 'URL del repositorio Git remoto';

  @override
  String get autogenGitRemoteUrlHelp =>
      'Compatible con https://, http://, git://, ssh:// y git@host:owner/repo.git';

  @override
  String get autogenGitSourceIdOptional =>
      'ID de la fuente para vincular la clave SSH (opcional)';

  @override
  String get autogenGitIsolatedSshKeys =>
      'Usar solo claves SSH aisladas para esta fuente';

  @override
  String autogenForgeSourceBody(String forge) {
    return 'Rastrear una aplicación de Android publicada en $forge versiones';
  }

  @override
  String get autogenInstalledSourceTitle => 'Aplicaciones en este dispositivo';

  @override
  String get autogenInstalledSourceBody =>
      'Encuentre aplicaciones instaladas que UpgradeAll pueda mantener actualizadas, incluidas las aplicaciones de F-Droid';

  @override
  String get autogenUrlLabel => 'URL del proyecto';

  @override
  String get autogenUrlNotMatched =>
      'Esta URL no coincide con un proyecto de GitHub o GitLab';

  @override
  String autogenForgeFormDescription(String forge) {
    return 'Ingrese el $forge proyecto y el nombre del paquete Android de su aplicación.';
  }

  @override
  String get autogenPickInstalledApp => 'Elegir una aplicación instalada';

  @override
  String get autogenSearchInstalledApps =>
      'Buscar por nombre de aplicación o paquete';

  @override
  String get autogenIncludeSystemApps => 'Incluir aplicaciones del sistema';

  @override
  String get autogenNoInstalledApps =>
      'No hay aplicaciones instaladas disponibles. Puede escribir el nombre del paquete manualmente.';

  @override
  String autogenOwnerLabel(String forge) {
    return '$forge propietario';
  }

  @override
  String autogenRepositoryLabel(String forge) {
    return '$forge repositorio';
  }

  @override
  String get autogenCheckRepository => 'Verificar';

  @override
  String get autogenRepoChecking => 'Comprobando…';

  @override
  String get autogenRepoExists => 'El repositorio existe';

  @override
  String get autogenRepoNotFound => 'Repositorio no encontrado';

  @override
  String get autogenRepoCheckNeedsInput =>
      'Ingrese primero el propietario y el repositorio';

  @override
  String get autogenRepoCheckFailed => 'No se pudo comprobar el repositorio';

  @override
  String get autogenGitlabHost => 'Host de GitLab (opcional, para autoalojado)';

  @override
  String get autogenDisplayNameOptional => 'Nombre para mostrar (opcional)';

  @override
  String get autogenPreview => 'Vista previa';

  @override
  String get autogenInputIncomplete =>
      'Ingrese el propietario, el repositorio y el nombre del paquete de Android.';

  @override
  String autogenPreviewSummary(int candidates, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      candidates,
      locale: localeName,
      other: '$candidates aplicaciones para agregar',
      one: '1 aplicación para agregar',
      zero: 'No hay nuevas aplicaciones para agregar',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: ' · $skipped no agregado',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get backgroundLoading =>
      'Cargando configuraciones de verificación en segundo plano…';

  @override
  String get backgroundAndroidOnly =>
      'Verificaciones periódicas en segundo plano y notificaciones están disponibles en Android.';

  @override
  String get backgroundInterval => 'Intervalo de verificación';

  @override
  String backgroundEveryHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Cada $hours horas',
      one: 'Cada hora',
    );
    return '$_temp0';
  }

  @override
  String get backgroundWifiOnly => 'Solo Wi-Fi';

  @override
  String get backgroundWifiOnlyBody =>
      'Ejecutar verificaciones en segundo plano solo en redes sin límite de datos.';

  @override
  String get backgroundChargingOnly => 'Solo mientras se carga';

  @override
  String get backgroundNotify => 'Notificar sobre actualizaciones';

  @override
  String get backgroundNotifyBody =>
      'Mostrar una notificación cuando una verificación en segundo plano encuentre actualizaciones.';

  @override
  String get backgroundNotifications => 'Notificaciones';

  @override
  String get backgroundNotificationsAllowed => 'Permitidas';

  @override
  String get backgroundNotificationsBlocked => 'Bloqueadas';

  @override
  String get backgroundNotificationsAllowedBody =>
      'UpgradeAll puede mostrar notificaciones de actualización y descarga.';

  @override
  String get backgroundNotificationsBlockedBody =>
      'Las notificaciones están bloqueadas. Las verificaciones en segundo plano aún se ejecutan, pero no se muestra ninguna notificación.';

  @override
  String get backgroundAllow => 'Permitir';

  @override
  String get backgroundWaiting => 'Esperando…';

  @override
  String get backgroundRunNow => 'Comprobar ahora';

  @override
  String get backgroundRunNowBody =>
      'Ejecutar una única comprobación de actualización en segundo plano.';

  @override
  String get backgroundRunScheduled =>
      'Comprobación en segundo plano programada. Los resultados aparecen como una notificación.';

  @override
  String get backgroundRunUnavailable =>
      'Las comprobaciones en segundo plano no están disponibles en esta plataforma.';

  @override
  String backgroundLastCheck(int updates, int checked) {
    String _temp0 = intl.Intl.pluralLogic(
      updates,
      locale: localeName,
      other: 'Última comprobación: $updates actualizaciones',
      one: 'Última comprobación: 1 actualización',
      zero: 'Última comprobación: sin actualizaciones',
    );
    String _temp1 = intl.Intl.pluralLogic(
      checked,
      locale: localeName,
      other: '$checked aplicaciones',
      one: '1 aplicación',
    );
    return '$_temp0 en $_temp1';
  }

  @override
  String backgroundLastCheckFailed(String error) {
    return 'La última comprobación falló: $error';
  }

  @override
  String get installMethodTitle => 'Cómo instalar aplicaciones';

  @override
  String get installMethodSystem => 'Instalador del sistema';

  @override
  String get installMethodShizuku => 'Shizuku';

  @override
  String get installMethodRoot => 'Root';

  @override
  String get installMethodSystemBody =>
      'Android te solicita confirmar cada instalación.';

  @override
  String get installMethodShizukuBody =>
      'Instala sin tocar confirmar, usando la aplicación Shizuku. No se necesita root.';

  @override
  String get installMethodRootBody =>
      'Instala silenciosamente usando acceso root.';

  @override
  String get installShizukuNotReady =>
      'Shizuku está seleccionado, pero aún no está listo.';

  @override
  String installShizukuNotReadyDetail(String detail) {
    return 'Shizuku está seleccionado, pero aún no está listo: $detail';
  }

  @override
  String get installRootNotReady =>
      'Root está seleccionado, pero el acceso root no está disponible. Las instalaciones fallarán hasta que se conceda el acceso root.';

  @override
  String get installShizukuTitle => 'Shizuku';

  @override
  String get installRootTitle => 'Acceso root';

  @override
  String get installShizukuUnavailable =>
      'El estado de Shizuku no está disponible en esta plataforma.';

  @override
  String get installGrant => 'Conceder';

  @override
  String get statusReady => 'Listo';

  @override
  String get statusPermissionRequired => 'Se necesita permiso';

  @override
  String get statusPermissionDenied => 'Permiso denegado';

  @override
  String get statusNotRunning => 'No se está ejecutando';

  @override
  String get statusAvailableLabel => 'Disponible';

  @override
  String get statusUnavailableLabel => 'No disponible';

  @override
  String get shizukuReady => 'Shizuku está listo.';

  @override
  String get shizukuReadyRoot => 'Shizuku está listo (ejecutándose con root).';

  @override
  String get shizukuPermissionDenied =>
      'El permiso de Shizuku fue denegado. Permite UpgradeAll en la aplicación Shizuku.';

  @override
  String get shizukuPermissionRequired =>
      'Shizuku se está ejecutando. Concede permiso a UpgradeAll para instalar con Shizuku.';

  @override
  String get shizukuNotRunning =>
      'Shizuku está instalado pero no se está ejecutando. Inicia Shizuku y vuelve a intentarlo.';

  @override
  String get shizukuNotInstalled => 'Shizuku no está instalado.';

  @override
  String get installAutoDelete =>
      'Eliminar archivo descargado después de la instalación';

  @override
  String get installAutoDeleteBody =>
      'Solo se eliminan los archivos de instalación descargados guardados por UpgradeAll en su propia caché de descargas, y solo después de una instalación exitosa.';

  @override
  String get deviceEdit => 'Editar dispositivo';

  @override
  String get deviceEditAction => 'Editar';

  @override
  String get deviceViewPackages => 'Ver aplicaciones';

  @override
  String get deviceAddressHelp =>
      'Introduce host:puerto, tcp://host:puerto o http(s)://host:puerto';

  @override
  String get deviceTokenLabel => 'Contraseña de acceso (opcional)';

  @override
  String get deviceTokenHelp =>
      'Solo es necesario si el otro dispositivo requiere una contraseña. Se almacena de forma segura en este dispositivo.';

  @override
  String get deviceTestConnection => 'Probar conexión';

  @override
  String get deviceInvalidAddress =>
      'Introduzca una dirección de dispositivo válida, por ejemplo tcp://192.168.1.20:7420.';

  @override
  String get deviceNameRequired => 'Ingrese un nombre de dispositivo.';

  @override
  String deviceConnectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aplicaciones rastreadas',
      one: '1 aplicación rastreada',
      zero: 'ninguna aplicación rastreada',
    );
    return 'Conectado: $_temp0.';
  }

  @override
  String get discoverBrowse => 'Examinar aplicaciones de fuentes';

  @override
  String get discoverBrowseBody =>
      'Encuentra aplicaciones en las fuentes que ha agregado y rastrea ellas.';

  @override
  String get setupPermissionsGranted => 'Permisos otorgados';

  @override
  String setupPermissionsPending(int count) {
    return '$count permisos pendientes';
  }

  @override
  String deviceConnectedCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aplicaciones rastreadas',
      one: '1 aplicación rastreada',
      zero: 'ninguna aplicación rastreada',
    );
    return 'Conectado · $_temp0';
  }

  @override
  String deviceUnreachable(String reason) {
    return 'No se pudo conectar: $reason';
  }

  @override
  String deviceUnreachableShort(String reason) {
    return 'No se pudo conectar · $reason';
  }

  @override
  String get deviceUnknownError => 'error desconocido';

  @override
  String get deviceInvalidEndpointStatus =>
      'Dirección de dispositivo inválida.';

  @override
  String get deviceNotTested => 'Aún no probado.';

  @override
  String get deviceNoPackages =>
      'No hay aplicaciones rastreadas en este dispositivo.';

  @override
  String get close => 'Cerrar';

  @override
  String get save => 'Guardar';

  @override
  String get backupLocalSection => 'Copia de seguridad a un archivo';

  @override
  String get backupLocalBody =>
      'Guarda sus configuraciones, fuentes, scripts personalizados y aplicaciones rastreadas. Las contraseñas, claves de inicio de sesión y otros secretos se mantienen en almacenamiento seguro en este dispositivo y se omiten de las copias de seguridad por su seguridad.';

  @override
  String get backupExport => 'Exportar copia de seguridad';

  @override
  String get backupRestoreFile => 'Restaurar desde archivo';

  @override
  String get backupNeedsService =>
      'La copia de seguridad no está disponible porque el servicio UpgradeAll no está conectado.';

  @override
  String get restoreNeedsService =>
      'La restauración no está disponible porque el servicio UpgradeAll no está conectado.';

  @override
  String get backupNothingToSave => 'No hay nada que respaldar aún.';

  @override
  String backupReadFailed(String error) {
    return 'No se pudieron leer sus configuraciones: $error';
  }

  @override
  String get backupExportCancelled => 'Exportación cancelada.';

  @override
  String get backupExportFailed => 'Exportación fallida.';

  @override
  String backupTextTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos',
      one: '1 archivo',
    );
    return 'Respaldo ($_temp0)';
  }

  @override
  String get backupTextNote =>
      'Elegir un archivo solo está disponible en Android. Copie este texto de respaldo y guárdelo en un lugar seguro.';

  @override
  String get backupPasteTitle => 'Pegar respaldo';

  @override
  String get backupPasteHint =>
      'Pegue el contenido de un archivo de respaldo de UpgradeAll';

  @override
  String get continueAction => 'Continuar';

  @override
  String get restoreCancelled => 'Restauración cancelada.';

  @override
  String get restoreOpenFailed => 'No se pudo abrir el archivo de respaldo.';

  @override
  String get restoreConfirmTitle => '¿Restaurar respaldo?';

  @override
  String restoreConfirmBody(String source, int count, String created) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos',
      one: '1 archivo',
    );
    return '$source contiene $_temp0$created.\n\nAl restaurar se reemplazan los ajustes correspondientes de este dispositivo. Los ajustes que no estén en la copia de seguridad se conservan.';
  }

  @override
  String restoreCreatedAt(String date) {
    return ' (creado $date)';
  }

  @override
  String get restoreAction => 'Restaurar';

  @override
  String get restoreSourceFile => 'El respaldo';

  @override
  String restoreSourceWebdav(String name) {
    return 'El respaldo WebDAV $name';
  }

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos',
      one: '1 archivo',
    );
    return 'Restaurado $_temp0.';
  }

  @override
  String restorePartial(int restored, int failed, String details) {
    String _temp0 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored archivos',
      one: '1 archivo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed fallido',
      one: '1 fallido',
    );
    return 'Restaurado $_temp0, $_temp1: $details';
  }

  @override
  String get backupInvalidEmpty => 'El archivo está vacío.';

  @override
  String get backupInvalidTooLarge =>
      'El archivo de respaldo es demasiado grande.';

  @override
  String get backupInvalidJson =>
      'Esta no es una copia de seguridad válida de UpgradeAll (el archivo está dañado o no es una copia de seguridad).';

  @override
  String get backupInvalidFormat =>
      'Esta no es una copia de seguridad válida de UpgradeAll.';

  @override
  String get backupInvalidNotBackup =>
      'Este archivo no es una copia de seguridad de UpgradeAll.';

  @override
  String backupInvalidVersion(String version) {
    return 'Esta copia de seguridad fue hecha por una versión más reciente de UpgradeAll (versión $version). Actualiza UpgradeAll y vuelve a intentarlo.';
  }

  @override
  String get backupInvalidNoFiles =>
      'La copia de seguridad no tiene lista de archivos.';

  @override
  String get backupInvalidBadEntry =>
      'La copia de seguridad contiene contenido dañado.';

  @override
  String get backupInvalidEntryFields =>
      'La copia de seguridad contiene una parte sin ruta o contenido.';

  @override
  String backupInvalidPath(String path) {
    return 'La copia de seguridad contiene un archivo que no pertenece a la configuración de UpgradeAll: $path';
  }

  @override
  String backupInvalidDuplicate(String path) {
    return 'La copia de seguridad lista $path dos veces.';
  }

  @override
  String get backupInvalidEmptyFiles =>
      'La copia de seguridad no contiene archivos.';

  @override
  String get webdavSection => 'WebDAV (almacenamiento en línea)';

  @override
  String get webdavUnavailable =>
      'La copia de seguridad de WebDAV solo está disponible en la aplicación de Android.';

  @override
  String get webdavUrl => 'Dirección del servidor';

  @override
  String get webdavPath => 'Carpeta en el servidor (opcional)';

  @override
  String get webdavFilename => 'Nombre del archivo de la copia de seguridad';

  @override
  String get webdavUsername => 'Nombre de usuario (opcional)';

  @override
  String get webdavPassword => 'Contraseña (opcional)';

  @override
  String get webdavPasswordStored =>
      'Una contraseña está guardada de forma segura en este dispositivo. Déjalo vacío para conservarla.';

  @override
  String get webdavPasswordNotStored =>
      'Guardado de forma segura en este dispositivo.';

  @override
  String get webdavRemovePassword => 'Eliminar contraseña guardada';

  @override
  String get webdavUpload => 'Hacer copia de seguridad en WebDAV';

  @override
  String get webdavRestore => 'Restaurar desde WebDAV';

  @override
  String get webdavList => 'Mostrar copias de seguridad';

  @override
  String get webdavSaved => 'Configuración de WebDAV guardada.';

  @override
  String get webdavPasswordRemoved =>
      'Contraseña de WebDAV guardada eliminada.';

  @override
  String get webdavConnected => 'Conectado al servidor WebDAV.';

  @override
  String get webdavConnectFailed => 'No se pudo conectar al servidor WebDAV.';

  @override
  String webdavUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos',
      one: '1 archivo',
    );
    return 'Copia de seguridad subida ($_temp0).';
  }

  @override
  String get webdavUploadFailed => 'La subida a WebDAV falló.';

  @override
  String get webdavDownloadFailed =>
      'No se pudo descargar la copia de seguridad de WebDAV.';

  @override
  String get webdavListFailed =>
      'No se pudieron listar las copias de seguridad de WebDAV.';

  @override
  String get webdavNoBackups =>
      'No se encontraron copias de seguridad en la carpeta de WebDAV.';

  @override
  String webdavFoundBackups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count copias de seguridad encontradas. Toca una para restaurarla.',
      one: '1 copia de seguridad encontrada. Tócala para restaurarla.',
    );
    return '$_temp0';
  }

  @override
  String get configFileMakeConf => 'Configuración general de actualización';

  @override
  String get configFileMakeConfBody =>
      'Actualizar canales, opciones adicionales, espejos y proxies';

  @override
  String get configFileMakeGlobals => 'Configuración predeterminada';

  @override
  String get configFileMakeGlobalsBody =>
      'Valores predeterminados integrados usados cuando no has cambiado una configuración';

  @override
  String get configFileMakeDefaults => 'Configuración predeterminada';

  @override
  String get configFileMakeDefaultsBody =>
      'Valores predeterminados suministrados por la configuración predeterminada seleccionada';

  @override
  String get configFileEnv => 'Configuración del entorno';

  @override
  String get configFileEnvBody =>
      'Configuración adicional pasada a descargas y scripts';

  @override
  String get configFileBashrc => 'Instalar scripts';

  @override
  String get configFileBashrcBody =>
      'Scripts que se ejecutan mientras se prepara o instala una aplicación';

  @override
  String get configFileEnvHook => 'Scripts de entorno por aplicación';

  @override
  String get configFileEnvHookBody =>
      'Scripts que cambian configuraciones para aplicaciones específicas';

  @override
  String get configFilePostsync => 'Scripts después de la sincronización';

  @override
  String get configFilePostsyncBody =>
      'Scripts que se ejecutan después de que se sincronizan las fuentes';

  @override
  String get configFileRepoPostsync =>
      'Scripts específicos de la fuente después de la sincronización';

  @override
  String get configFileRepoPostsyncBody =>
      'Scripts que una fuente ejecuta después de que se sincroniza';

  @override
  String get configFilePatch => 'Parches';

  @override
  String get configFilePatchBody =>
      'Cambios personalizados aplicados a las aplicaciones antes de instalar';

  @override
  String get configFilePackageMask => 'Aplicaciones ignoradas';

  @override
  String get configFilePackageMaskBody =>
      'Aplicaciones y versiones que se omiten al buscar actualizaciones';

  @override
  String get configFilePackageUnmask => 'Aplicaciones que ya no se ignoran';

  @override
  String get configFilePackageUnmaskBody =>
      'Aplicaciones que deberían recibir actualizaciones nuevamente incluso si una regla general las ignora';

  @override
  String get configFileAcceptKeywords =>
      'Canales de actualización por aplicación';

  @override
  String get configFileAcceptKeywordsBody =>
      'Qué canales de lanzamiento acepta cada aplicación, como versiones beta';

  @override
  String get configFilePackageUse => 'Opciones por aplicación';

  @override
  String get configFilePackageUseBody =>
      'Opciones que se aplican solo a aplicaciones específicas';

  @override
  String get configFilePackageEnv => 'Configuraciones por aplicación';

  @override
  String get configFilePackageEnvBody =>
      'Archivos de configuración usados solo para aplicaciones específicas';

  @override
  String get configFilePackageLicense => 'Licencias por aplicación';

  @override
  String get configFilePackageLicenseBody =>
      'Qué licencias se aceptan para aplicaciones específicas';

  @override
  String get configFileMirrors => 'Espejos de descarga';

  @override
  String get configFileMirrorsBody => 'Servidores de descarga alternativos';

  @override
  String get configFileWorldBody =>
      'Las aplicaciones que UpgradeAll mantiene actualizadas';

  @override
  String get configFileWorldSetsBody => 'Grupos de aplicaciones rastreadas';

  @override
  String configFileSet(String name) {
    return 'Grupo de aplicaciones: $name';
  }

  @override
  String get configFileSetBody => 'Aplicaciones en este grupo';

  @override
  String get configFileReposConf => 'Fuentes de la aplicación';

  @override
  String get configFileReposConfBody =>
      'De dónde se descargan las listas de aplicaciones';

  @override
  String get configFilePermissions => 'Permisos de la fuente';

  @override
  String get configFilePermissionsBody =>
      'Qué permisos has permitido para fuentes y scripts';

  @override
  String get configFileOther => 'Otro archivo de configuración';

  @override
  String get configKeywordStable => 'Versiones estables';

  @override
  String get configKeywordBeta => 'Versiones beta';

  @override
  String get configKeywordPrerelease => 'Versiones preliminares';

  @override
  String get configKeywordAll => 'Todos los canales';

  @override
  String get configFeatureUserpriv =>
      'Ejecutar compilaciones con permisos limitados';

  @override
  String get configFeatureTest =>
      'Ejecutar pruebas de la aplicación al compilar';

  @override
  String get configFeatureUnknownWarn => 'Advertir sobre opciones desconocidas';

  @override
  String get hookPhasePkgPretend => 'Antes de comprobar una instalación';

  @override
  String get hookPhasePkgSetup => 'Antes de preparar una instalación';

  @override
  String get hookPhasePkgNofetch => 'Cuando falta una descarga';

  @override
  String get hookPhaseSrcUnpack => 'Mientras se desempaqueta';

  @override
  String get hookPhaseSrcPrepare => 'Mientras se preparan los archivos';

  @override
  String get hookPhaseSrcInstall => 'Mientras se instalan los archivos';

  @override
  String get hookPhasePkgPreinst => 'Justo antes de instalar';

  @override
  String get hookPhasePkgPostinst => 'Justo después de instalar';

  @override
  String get hookPhasePostsync => 'Después de sincronizar las fuentes';

  @override
  String get hookPhaseRepoPostsync => 'Después de sincronizar una fuente';

  @override
  String hookErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errores',
      one: '1 error',
    );
    return '$_temp0';
  }

  @override
  String get diagSeverityError => 'Error';

  @override
  String get diagSeverityWarning => 'Advertencia';

  @override
  String get diagSeverityInfo => 'Información';

  @override
  String diagPosition(int line, int column) {
    return 'Línea $line, columna $column';
  }

  @override
  String get configMessageUnknown =>
      'UpgradeAll informó un problema con este archivo.';

  @override
  String get cfgMsgConfigAcceptKeywordsDescription =>
      'Qué canales de lanzamiento aceptar, como versiones estables, beta o preliminares.';

  @override
  String get cfgMsgConfigAcceptLicenseDescription =>
      'Qué licencias son aceptadas.';

  @override
  String get cfgMsgConfigDistdirDescription =>
      'Carpeta donde se almacenan los archivos descargados.';

  @override
  String get cfgMsgConfigEmergeDefaultOptsDescription =>
      'Opciones predeterminadas utilizadas al instalar.';

  @override
  String get cfgMsgConfigFeaturesDescription =>
      'Opciones adicionales que cambian cómo se ejecutan las instalaciones y compilaciones.';

  @override
  String get cfgMsgConfigFeaturesTestDescription =>
      'Ejecutar las pruebas de la aplicación mientras se construye.';

  @override
  String get cfgMsgConfigFeaturesUnknownFeaturesWarnDescription =>
      'Advertir cuando una opción no es reconocida.';

  @override
  String get cfgMsgConfigFeaturesUserprivDescription =>
      'Ejecutar compilaciones con permisos limitados por seguridad.';

  @override
  String get cfgMsgConfigGentooMirrorsDescription =>
      'Servidores alternativos utilizados para descargas.';

  @override
  String get cfgMsgConfigMakeoptsDescription =>
      'Cuántos trabajos pueden ejecutarse al mismo tiempo.';

  @override
  String get cfgMsgConfigNotesDescription =>
      'Una nota personal adjunta a una aplicación rastreada.';

  @override
  String get cfgMsgConfigPortageLogdirDescription =>
      'Carpeta donde se almacenan los registros de compilación.';

  @override
  String get cfgMsgConfigPortageTmpdirDescription =>
      'Carpeta utilizada para archivos temporales mientras se construye.';

  @override
  String get cfgMsgConfigReposConfPriorityDescription =>
      'Cuando las fuentes se superponen, prevalece la que tiene mayor prioridad.';

  @override
  String get cfgMsgConfigReposConfSyncHooksOnlyOnChangeDescription =>
      'Ejecutar scripts después de la sincronización solo cuando la fuente realmente cambió.';

  @override
  String get cfgMsgConfigTagsDescription =>
      'Etiquetas que adjuntas a las aplicaciones rastreadas.';

  @override
  String get cfgMsgConfigUseDescription =>
      'Funciones opcionales para activar o desactivar.';

  @override
  String get cfgMsgConfigUseOrderDescription =>
      'El orden en el que se aplican los ajustes de funciones.';

  @override
  String get cfgMsgHookApiEapplyUserDescription =>
      'Aplica tus parches a una aplicación.';

  @override
  String get cfgMsgHookApiGetterBuiltinDescription =>
      'Funciones auxiliares integradas para scripts.';

  @override
  String get cfgMsgHookCtxAbortDescription => 'Detiene la operación actual.';

  @override
  String get cfgMsgHookCtxHostHttpGetDescription =>
      'Descarga contenido desde una dirección web.';

  @override
  String get cfgMsgHookCtxLogDescription =>
      'Escribe un mensaje en el registro de actividades.';

  @override
  String get cfgMsgHookCtxWorkDirDescription =>
      'La carpeta en la que el script está trabajando.';

  @override
  String get cfgMsgHookDisabledMarkerDescription =>
      'Marca un paso del script como desactivado.';

  @override
  String get cfgMsgWorldPinVersionDescription =>
      'Una versión que ingresaste manualmente para comparar con actualizaciones.';

  @override
  String get cfgMsgConfigDownloadAutoRetryMaxAttemptsDescription =>
      'Cuántas veces se vuelve a intentar una descarga fallida.';

  @override
  String get cfgMsgConfigDownloadResumeDescription =>
      'Continuar descargas interrumpidas en lugar de empezar de nuevo.';

  @override
  String get cfgMsgConfigDownloadRetryBackoffMsDescription =>
      'Cuánto tiempo esperar antes de reintentar una descarga fallida.';

  @override
  String get cfgMsgConfigFetchcommandDescription =>
      'Comando personalizado usado para descargar archivos.';

  @override
  String get cfgMsgConfigResumecommandDescription =>
      'Comando personalizado usado para continuar descargas interrumpidas.';

  @override
  String get cfgMsgConfigHttpProxyDescription =>
      'Servidor proxy usado para descargas HTTP.';

  @override
  String get cfgMsgConfigHttpsProxyDescription =>
      'Servidor proxy usado para descargas HTTPS.';

  @override
  String get cfgMsgConfigMirrorsDescription =>
      'Servidores de descarga alternativos.';

  @override
  String get cfgMsgConfigPackageAcceptKeywordsDescription =>
      'Canales de lanzamiento aceptados para aplicaciones específicas.';

  @override
  String get cfgMsgConfigPackageEnvDescription =>
      'Configuraciones usadas para aplicaciones específicas.';

  @override
  String get cfgMsgConfigPackageLicenseDescription =>
      'Licencias aceptadas para aplicaciones específicas.';

  @override
  String get cfgMsgConfigPackageMaskDescription =>
      'Aplicaciones y versiones que se ignoran al buscar actualizaciones.';

  @override
  String get cfgMsgConfigPackageUnmaskDescription =>
      'Aplicaciones que vuelven a recibir actualizaciones.';

  @override
  String get cfgMsgConfigPackageUseDescription =>
      'Opciones para aplicaciones específicas.';

  @override
  String get cfgMsgConfigPermissionsDescription =>
      'Permisos permitidos para fuentes y scripts.';

  @override
  String get cfgMsgConfigReposConfDescription =>
      'Las fuentes de la aplicación de las que UpgradeAll descarga.';

  @override
  String get cfgMsgConfigReposConfAdvancedAttributesNote =>
      'Esta fuente usa configuraciones adicionales que solo pueden editarse como texto.';

  @override
  String get cfgMsgConfigReposConfBooleanDescription =>
      'Una configuración de sí/no.';

  @override
  String get cfgMsgConfigSetsDescription =>
      'Grupos nombrados de aplicaciones rastreadas.';

  @override
  String get cfgMsgConfigWorldDescription =>
      'Las aplicaciones que UpgradeAll mantiene actualizadas.';

  @override
  String get cfgMsgConfigWorldSetsDescription =>
      'Grupos de aplicaciones rastreadas.';

  @override
  String get cfgMsgConfigAdvanced => 'Este archivo fue personalizado a mano.';

  @override
  String get cfgMsgConfigAdvancedMember =>
      'Un archivo en esta carpeta fue personalizado a mano.';

  @override
  String get cfgMsgConfigAlwaysAdvancedHook =>
      'Los scripts siempre se editan como texto.';

  @override
  String get cfgMsgConfigAlwaysAdvancedPatch =>
      'Los parches siempre se editan como texto.';

  @override
  String get cfgMsgConfigConflict =>
      'Este archivo se cambió en otro lugar. Recárguelo antes de guardar.';

  @override
  String get cfgMsgConfigFeatureUnknown => 'Esta opción no es reconocida.';

  @override
  String get cfgMsgConfigFeatureUserprivForced =>
      'Ejecutar compilaciones con permisos limitados siempre está activado.';

  @override
  String get cfgMsgConfigFeaturesUserprivLocked =>
      'Ejecutar compilaciones con permisos limitados siempre está activado.';

  @override
  String get cfgMsgConfigFormatVerificationFailed =>
      'El archivo no se pudo ordenar de manera segura, por lo que no se cambió.';

  @override
  String get cfgMsgConfigInvalid => 'Esta configuración no es válida.';

  @override
  String get cfgMsgConfigInvalidMakeopts =>
      'Introduzca un número de trabajos paralelos, como 4.';

  @override
  String get cfgMsgConfigInvalidParams => 'La solicitud no es válida.';

  @override
  String get cfgMsgConfigInvalidPath =>
      'Esta ubicación de archivo no es válida.';

  @override
  String get cfgMsgConfigInvalidValueType =>
      'Este valor tiene el tipo incorrecto.';

  @override
  String get cfgMsgConfigIoError => 'El archivo no se pudo leer ni escribir.';

  @override
  String get cfgMsgConfigLuaDisabled =>
      'La configuración del script está desactivada.';

  @override
  String get cfgMsgConfigMakeoptsNoTruncate =>
      'Un valor por encima del máximo del control deslizante se mantiene tal como está.';

  @override
  String get cfgMsgConfigMissingPackageEnv =>
      'Falta un archivo de configuración usado por una aplicación.';

  @override
  String get cfgMsgConfigPackageEnvUnreadable =>
      'No se pudo leer un archivo de configuración usado por una aplicación.';

  @override
  String get cfgMsgConfigParseError =>
      'El archivo contiene texto que no se pudo entender.';

  @override
  String get cfgMsgConfigReadonlyFile => 'Este archivo no se puede cambiar.';

  @override
  String get cfgMsgConfigReadonlyVariable =>
      'Esta configuración no se puede cambiar.';

  @override
  String get cfgMsgConfigSymlinkRejected =>
      'No se permiten enlaces a otros archivos aquí.';

  @override
  String get cfgMsgConfigSyntaxError =>
      'Hay un error de escritura en este archivo.';

  @override
  String get cfgMsgConfigTextStateInvalid =>
      'Esta lista contiene algo que no se pudo leer.';

  @override
  String get cfgMsgConfigUnexpectedAssignment =>
      'Hay una configuración inesperada aquí.';

  @override
  String get cfgMsgConfigUnexpectedExpression =>
      'Hay contenido inesperado aquí.';

  @override
  String get cfgMsgConfigUnexpectedFileKind =>
      'Este archivo no es del tipo esperado.';

  @override
  String get cfgMsgConfigUnexpectedSemicolon =>
      'Hay un punto y coma inesperado aquí.';

  @override
  String get cfgMsgConfigUnexpectedStatement =>
      'Hay una instrucción inesperada aquí.';

  @override
  String get cfgMsgConfigUnexpectedTarget =>
      'Este elemento apunta a algo inesperado.';

  @override
  String get cfgMsgConfigUnknownReposConfAttribute =>
      'Esta configuración de la fuente no es reconocida.';

  @override
  String get cfgMsgConfigUnknownVariable =>
      'Esta configuración no es reconocida.';

  @override
  String get cfgMsgConfigUnsupportedPath => 'Este archivo no es compatible.';

  @override
  String get diagPermissionNetwork =>
      'Esta aplicación necesita acceso a internet para buscar actualizaciones. Permitir acceso a la red para su fuente.';

  @override
  String get diagPermissionGeneric =>
      'Esta aplicación necesita un permiso que aún no ha sido concedido.';

  @override
  String get diagSourceNotFound =>
      'La fuente de actualización no pudo encontrar esta aplicación.';

  @override
  String get diagSourceHttpError =>
      'No se pudo acceder a la fuente de actualización o devolvió un error.';

  @override
  String get diagGeneric =>
      'UpgradeAll detectó un problema al revisar esta aplicación.';

  @override
  String get channelStable => 'Estable';

  @override
  String get channelBeta => 'Beta';

  @override
  String get channelPrerelease => 'Vista previa';

  @override
  String get severityCritical => 'Crítico';

  @override
  String get severityHigh => 'Alto';

  @override
  String get severityMedium => 'Medio';

  @override
  String get severityLow => 'Bajo';

  @override
  String get logLevelTrace => 'RASTREO';

  @override
  String get logLevelDebug => 'DEPURACIÓN';

  @override
  String get logLevelInfo => 'INFORMACIÓN';

  @override
  String get logLevelWarn => 'ADVERTENCIA';

  @override
  String get logLevelError => 'ERROR';

  @override
  String get autogenTitle => 'Agregar aplicaciones automáticamente';

  @override
  String get autogenPreviewInstalled =>
      'Buscar aplicaciones en este dispositivo';

  @override
  String get autogenRefreshFdroid => 'Actualizar catálogo de F-Droid';

  @override
  String get autogenPreviewFdroid => 'Coincidir con F-Droid';

  @override
  String get autogenBridgeUnavailable =>
      'Agregar aplicaciones automáticamente no está disponible en esta conexión.';

  @override
  String get autogenWorking => 'Trabajando…';

  @override
  String autogenFdroidStatus(String source, int apps, int releases) {
    return 'Lista de aplicaciones F-Droid ($source): $apps aplicaciones, $releases versiones';
  }

  @override
  String autogenCacheKey(String key) {
    return 'Catálogo guardado: $key';
  }

  @override
  String autogenScanStats(int seen, int returned, int system, int self) {
    return 'Comprobado $seen aplicaciones, conservadas $returned, omitidas $system aplicaciones del sistema y UpgradeAll en sí ($self)';
  }

  @override
  String get autogenCandidates => 'Se pueden agregar';

  @override
  String get autogenSkipped => 'Omitido';

  @override
  String get autogenDiagnostics => 'Problemas';

  @override
  String get autogenGithubSection => 'Generar desde un repositorio de GitHub';

  @override
  String get autogenGithubOwner => 'Propietario de GitHub';

  @override
  String get autogenGithubRepo => 'Repositorio de GitHub';

  @override
  String get autogenAndroidPackage => 'Nombre del paquete de Android';

  @override
  String get autogenDisplayName => 'Nombre para mostrar (opcional)';

  @override
  String get autogenPreviewGithub => 'Vista previa de la aplicación de GitHub';

  @override
  String get autogenGithubIncomplete =>
      'Rellena el propietario, el repositorio y el nombre del paquete de Android.';

  @override
  String get autogenFailed => 'No se pudieron agregar aplicaciones.';

  @override
  String get autogenConfirmTitle => '¿Agregar estas aplicaciones?';

  @override
  String autogenTargetRepo(String repo) {
    return 'Guardado en: $repo';
  }

  @override
  String get apply => 'Agregar';

  @override
  String get setupInstalledTitle => 'Configurar aplicaciones instaladas';

  @override
  String setupPreviewUnavailable(String error) {
    return 'No se pudo cargar la lista de aplicaciones instaladas: $error';
  }

  @override
  String setupApplyFailed(String error) {
    return 'No se pudo guardar su selección: $error';
  }

  @override
  String get setupInstalledFallback => 'Instalado en este dispositivo';

  @override
  String get setupTrackSelected => 'Rastrear aplicaciones seleccionadas';

  @override
  String get setupApplying => 'Guardando…';

  @override
  String get migrationTitle => 'Importar desde la versión anterior';

  @override
  String get migrationFailed =>
      'La importación desde la versión anterior falló';

  @override
  String get migrationPreparing =>
      'Preparando la base de datos de la aplicación antigua';

  @override
  String get migrationNoDatabase =>
      'No se encontraron datos de la versión anterior';

  @override
  String get migrationAlreadyDone => 'La versión antigua ya fue importada';

  @override
  String migrationImported(int count) {
    return 'Migración heredada importada $count registros';
  }

  @override
  String migrationTrackedAfter(int count) {
    return '$count aplicaciones rastreadas después de la importación';
  }

  @override
  String migrationMissingDefinition(String id) {
    return 'No se encontró información de la aplicación para $id';
  }

  @override
  String get migrationStart => 'Iniciar importación';

  @override
  String get migrationRunning => 'Importando…';

  @override
  String get migrationBridgeUnavailable =>
      'La importación desde la versión antigua no está disponible en esta conexión.';

  @override
  String get migrationReady =>
      'Trae las aplicaciones que rastreaste en UpgradeAll 0.x.';

  @override
  String get migrationReports => 'Resultados de la importación';

  @override
  String migrationReportImported(String message, int count) {
    return '$message • importado $count';
  }

  @override
  String migrationWarning(String message) {
    return 'Nota: $message';
  }

  @override
  String get taskInstallAndroidOnly =>
      'La instalación solo está disponible en la aplicación de Android.';

  @override
  String get taskInstalling => 'Instalando…';

  @override
  String get taskChooseSaveLocation => 'Elige dónde guardar…';

  @override
  String get taskOpening => 'Abriendo…';

  @override
  String get taskMoreInstallOptions => 'Más opciones de instalación';

  @override
  String get taskSaveTo => 'Guardar en…';

  @override
  String get taskOpenWith => 'Abrir con otra aplicación';

  @override
  String get taskWorking => 'Trabajando…';

  @override
  String get taskInstall => 'Instalar';

  @override
  String get taskSaved => 'Guardado en la ubicación elegida.';

  @override
  String get taskModuleInstalled =>
      'Módulo instalado. Reinicia tu dispositivo para activarlo.';

  @override
  String get taskInstalled => 'Instalado con éxito.';

  @override
  String get taskOpened => 'Abierto con otra aplicación.';

  @override
  String get taskSaveCancelled => 'Guardado cancelado.';

  @override
  String get taskInstallCancelled => 'Instalación cancelada.';

  @override
  String get taskSaveFailed => 'Falló el guardado';

  @override
  String get taskOpenFailed => 'Falló la apertura';

  @override
  String get taskInstallFailed => 'Falló la instalación';

  @override
  String taskFailureDetail(String prefix, String detail) {
    return '$prefix: $detail';
  }

  @override
  String get show => 'Mostrar';

  @override
  String get hide => 'Ocultar';

  @override
  String get serverUnreachable =>
      'No se puede conectar al servidor. Verifique la conexión y vuelva a intentarlo.';

  @override
  String get errorDetailHidden => 'Por favor, intente de nuevo.';

  @override
  String get autogenSkipDuplicate =>
      'Esta aplicación fue listada más de una vez.';

  @override
  String get discoverInvalidReason =>
      'No se pudo leer la información de esta aplicación.';

  @override
  String get setupCapCheckUpdates => 'Buscar actualizaciones';

  @override
  String get setupCapDownload => 'Descargar';

  @override
  String get setupCapDownloadFree => 'Descargar aplicaciones gratuitas';

  @override
  String get setupCapDownloadPaid => 'Descargar aplicaciones de pago';

  @override
  String get setupCapVersionHistory => 'Ver versiones anteriores';

  @override
  String get setupCapHigherRateLimit => 'Menos límites de solicitudes';

  @override
  String get setupCapPrivateProjects => 'Acceder a proyectos privados';

  @override
  String get setupCapInstalledVersion => 'Leer la versión instalada';

  @override
  String get setupCapInstallModule => 'Instalar módulos';

  @override
  String get setupModeAnonymous => 'Sin iniciar sesión';

  @override
  String get setupModeAccount => 'Sesión iniciada con una cuenta';

  @override
  String get setupModeToken => 'Clave de acceso';

  @override
  String get setupModeCookie => 'Inicio de sesión en el navegador';

  @override
  String get setupModeWebLogin => 'Inicio de sesión web';

  @override
  String get setupModeDispenser => 'Servicio de inicio de sesión compartido';

  @override
  String get setupModeRoot => 'Usa acceso root';

  @override
  String get setupModeFallback => 'Inicio de sesión de respaldo';

  @override
  String get setupPrefDispenserUrl =>
      'Dirección del servicio de inicio de sesión compartido';

  @override
  String get autogenSourceCache => 'copia guardada';

  @override
  String get autogenSourceRefreshed => 'recién actualizado';

  @override
  String get autogenSourceStale => 'copia guardada más antigua';

  @override
  String get diagNotCheckedYet => 'Aún no verificado';

  @override
  String get summaryNoTrackedApps => 'Aún no se han rastreado aplicaciones';

  @override
  String get diagnosticDetails => 'Detalles';

  @override
  String get diagnosticCopyDetails => 'Copiar detalles';

  @override
  String get backupTitle => 'Copia de seguridad y restauración';

  @override
  String get backupEntryBody =>
      'Guarde su configuración y aplicaciones rastreadas en un archivo o en un servidor WebDAV, o restáurelas';

  @override
  String get permissionsTitle => 'Permisos';

  @override
  String permissionsSummaryPending(int count) {
    return '$count esperando tu aprobación';
  }

  @override
  String permissionsSummaryAllGranted(int count) {
    return 'Todas $count permitido';
  }

  @override
  String get permissionsSummaryNone => 'No se necesita aprobación';

  @override
  String get permissionsIntro =>
      'Las fuentes y los scripts de la app piden permiso antes de usar la red o ejecutarse. Permite solo lo que confíes.';

  @override
  String get permissionsScriptsSection => 'Scripts de la app';

  @override
  String get permissionsSourcesSection => 'Fuentes';

  @override
  String get permissionAllowNetworkBody =>
      'Permite que los scripts de actualización dentro de las apps accedan a internet. Sin esto, esas apps no pueden buscar nuevas versiones.';

  @override
  String permissionConnectHost(String host) {
    return 'Conectar a $host';
  }

  @override
  String permissionUseSource(String name) {
    return 'Usar la fuente $name';
  }

  @override
  String permissionInstallPackage(String package) {
    return 'Instalar $package';
  }

  @override
  String get permissionHookPostsync =>
      'Ejecutar scripts después de sincronizar';

  @override
  String get permissionHookRepoPostsync =>
      'Ejecutar scripts del repositorio después de sincronizar';

  @override
  String permissionBridge(String name) {
    return 'Usar la conexión $name';
  }

  @override
  String get permissionGrantAction => 'Permitir';

  @override
  String get permissionsEmpty => 'No se han solicitado permisos.';

  @override
  String devicesCount(int count) {
    return '$count dispositivos';
  }

  @override
  String get settingsBackgroundNotifications => 'Fondo y notificaciones';

  @override
  String get settingsInstallation => 'Instalación';

  @override
  String backgroundSummaryEvery(String state, int hours) {
    return '$state · cada $hours h';
  }

  @override
  String get backgroundSummaryOn => 'Activado';

  @override
  String get backgroundSummaryOff => 'Desactivado';

  @override
  String get backgroundSummaryAndroidOnly => 'Disponible en Android';

  @override
  String get installerSystemName => 'Instalador del sistema';

  @override
  String get installerShizukuName => 'Shizuku';

  @override
  String get installerRootName => 'Root';

  @override
  String get permissionBannerGranted => 'Acceso a internet permitido';

  @override
  String get permissionBannerManage => 'Toca para administrar permisos';

  @override
  String get errorGeneric => 'Algo salió mal. Por favor, inténtalo de nuevo.';

  @override
  String errorRepositoryNotSynced(String repo) {
    return 'El repositorio $repo aún no se ha sincronizado. Sincronízalo desde Descubrir aplicaciones y luego inténtalo de nuevo.';
  }

  @override
  String get errorRepositoryNotSyncedUnknown =>
      'Un repositorio aún no ha sido sincronizado. Sincrónicalo desde Descubrir aplicaciones y luego intenta de nuevo.';

  @override
  String get errorRepoSyncGitUnavailable =>
      'No se pudo descargar el repositorio porque Git no está disponible en este dispositivo.';

  @override
  String get errorNetworkFailed =>
      'No se pudo conectar a la red. Verifica la conexión e intenta de nuevo.';

  @override
  String get errorGithubRateLimited =>
      'Se alcanzó el límite de la API de GitHub. Agrega un token de GitHub en Fuentes o intenta más tarde.';

  @override
  String get errorSourceAuthRequired =>
      'La fuente de actualización requiere autenticación. Verifica su cuenta o token en Fuentes.';

  @override
  String get errorInvalidProxy =>
      'La URL del proxy HTTP configurada no es válida. Verifica la configuración del proxy.';

  @override
  String get errorTlsFailed =>
      'La conexión segura (TLS/certificado) falló. Verifica tu red, reloj del sistema o configuración TLS.';

  @override
  String discoverSyncFailedBanner(String alias, String error) {
    return 'No se pudo sincronizar $alias. $error';
  }

  @override
  String get discoverSyncFailedUnknown =>
      'La sincronización no terminó, por lo que no se descargaron aplicaciones. Intenta de nuevo.';

  @override
  String get autogenApply => 'Agregar todas las apps listadas';

  @override
  String autogenApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count apps agregadas',
      one: '1 app agregada',
    );
    return '$_temp0';
  }

  @override
  String get autogenPackagesToWrite => 'Apps por agregar:';

  @override
  String get autogenApplyAction => 'Agregar';

  @override
  String autogenSkipCovered(String repo) {
    return 'Ya proporcionado por $repo. Puedes rastrear esa app en su lugar.';
  }

  @override
  String get autogenSkipCoveredUnknown =>
      'Ya proporcionado por otra fuente. Puedes rastrear esa aplicación en su lugar.';

  @override
  String get autogenSkipOther => 'Omitido';

  @override
  String get autogenOpenExisting => 'Abrir';

  @override
  String get autogenTrackFailed =>
      'No se pudo rastrear esta aplicación. Inténtalo de nuevo.';

  @override
  String get fdroidRefreshNeedsPermission =>
      'Actualizar el catálogo de F-Droid necesita permiso para usar F-Droid y conectarse a f-droid.org.';

  @override
  String get autogenCandidatesTitle => 'Aplicaciones que puedes agregar';

  @override
  String get webSignInTitle => 'Iniciar sesión en UpgradeAll';

  @override
  String get webSignInBody =>
      'Ingresa el token de acceso configurado en este servidor.';

  @override
  String get webSignInTokenLabel => 'Token de acceso';

  @override
  String get webSignInTokenHint => 'Pega tu token del servidor';

  @override
  String get webSignInTokenRequired =>
      'Por favor ingresa el token de acceso del servidor.';

  @override
  String get webSignInAction => 'Iniciar sesión';

  @override
  String get webSignOutAction => 'Cerrar sesión';

  @override
  String get statusUnknown => 'Desconocido';

  @override
  String get statusUnknownLine => 'Versión instalada desconocida';

  @override
  String unknownStatusWithLatestLine(String latest) {
    return 'Último $latest · versión instalada desconocida';
  }

  @override
  String get sectionStatusUnknown => 'Estado desconocido';

  @override
  String statusUnknownSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paquetes tienen estado desconocido',
      one: '1 paquete tiene estado desconocido',
    );
    return '$_temp0';
  }

  @override
  String get webStaleDataTitle => 'Mostrando datos guardados';

  @override
  String webStaleDataBody(String error) {
    return 'No se pudo actualizar desde el servidor. Toca para intentar nuevamente. $error';
  }

  @override
  String get webRetryAction => 'Reintentar';

  @override
  String get webSignInUnauthorized =>
      'Ese token no fue aceptado. Verifica el token de acceso configurado en el servidor.';

  @override
  String get webSignInForbidden =>
      'Este servidor no permite conexiones desde tu dirección de red.';

  @override
  String get backupConfirmTitle => '¿Restaurar respaldo?';

  @override
  String backupConfirmBody(String source, int count, String created) {
    return '$source contiene $count archivos$created.\n\nAl restaurar se sobrescriben los archivos de ajustes correspondientes de este dispositivo. Los archivos que no estén en la copia de seguridad se conservan.';
  }

  @override
  String backupConfirmCreated(String date) {
    return ' (creado $date)';
  }

  @override
  String backupConfirmLocalRecipes(int count) {
    return 'Archivos de paquete locales o generados: $count';
  }

  @override
  String get backupConfirmScriptsWarning =>
      'Advertencia: esta copia de seguridad incluye scripts que pueden ejecutarse dentro de UpgradeAll:';

  @override
  String backupConfirmPermissions(int count) {
    return 'Concesiones de permisos en esta copia de seguridad ($count):';
  }

  @override
  String get backupConfirmRestorePermissions =>
      'Restaurar también estas concesiones de permisos';

  @override
  String get backupCancel => 'Cancelar';

  @override
  String get backupRestoreAction => 'Restaurar';

  @override
  String get backupSourceDefault => 'El respaldo';

  @override
  String backupWarningsTitle(int count) {
    return 'Notas ($count):';
  }

  @override
  String backupRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos',
      one: '1 archivo',
    );
    return 'Restaurado $_temp0.';
  }

  @override
  String backupRestoredSkipped(int count, String skipped) {
    return 'Restaurado $count archivos. Omitidos: $skipped.';
  }

  @override
  String backupSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos',
      one: '1 archivo',
    );
    return 'Copia de seguridad guardada ($_temp0).';
  }

  @override
  String backupTooLarge(int limit) {
    return 'La copia de seguridad es demasiado grande para guardar o restaurar (límite $limit MB).';
  }

  @override
  String get backupPermissionsNotRestored =>
      'No se restauraron las concesiones de permisos. Se conservaron los permisos actuales en este dispositivo.';

  @override
  String get backupFilePermissions => 'Concesiones de permisos';

  @override
  String get backupFileSources => 'Configuración de la fuente de la aplicación';

  @override
  String get backupFileTrackedApps => 'Aplicaciones rastreadas';

  @override
  String backupWarningItem(String file, String message) {
    return '$file: $message';
  }

  @override
  String get backupKeptCredentials =>
      'Se conservaron las credenciales de inicio de sesión ya guardadas en este dispositivo.';

  @override
  String get backupRemovedCredentials =>
      'Se eliminaron las credenciales de inicio de sesión porque las copias de seguridad no incluyen secretos. Es posible que necesite ingresarlas nuevamente después de restaurar.';

  @override
  String get backupPossibleSecret =>
      'Este archivo puede contener un token de acceso secreto. Mantenga la copia de seguridad privada y traslade el token a un almacenamiento seguro.';

  @override
  String get backupPortableSources =>
      'Se ajustó la ubicación guardada de una fuente de aplicación para que esta copia de seguridad pueda usarse en otro dispositivo.';

  @override
  String get backupSkippedLink =>
      'Este enlace a otro archivo o carpeta no se respaldó.';

  @override
  String get backupSkippedBinary =>
      'Este archivo no se respaldó porque no es un archivo de texto.';

  @override
  String get backupWarningUnknown =>
      'Hubo un problema con parte de esta copia de seguridad. Verifica tu configuración de copia de seguridad y restauración.';

  @override
  String get backupUnknownDate => 'fecha desconocida';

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
      'Confirmar instalación no verificada';

  @override
  String get taskInstallUnverifiedBody =>
      'Este APK no tiene suma de verificación publicada y no se verificó su descarga a través de HTTPS. Continúa solo si confías en la fuente.';

  @override
  String get taskInstallUnverifiedConfirm => 'Instalar de todas formas';

  @override
  String get taskInstallErrorUnverifiedConfirmationRequired =>
      'Se requiere confirmación porque este APK no tiene suma de verificación y no se verificó por HTTPS.';

  @override
  String get taskInstallErrorPlanMissing =>
      'Esta descarga no se puede instalar directamente. Usa “Abrir con otra aplicación” o “Guardar en…”.';

  @override
  String get taskInstallErrorSha256Mismatch =>
      'El archivo descargado no pasó la verificación. Por favor, descárgalo nuevamente.';

  @override
  String get taskInstallErrorArtifactMissing =>
      'El archivo descargado ya no está disponible. Por favor, descárgalo nuevamente.';

  @override
  String get taskInstallErrorArtifactChanged =>
      'El archivo descargado cambió después de la descarga. Por favor, descárgalo de nuevo.';

  @override
  String get taskInstallErrorTaskNotReady =>
      'Esta descarga ya no está esperando para la instalación.';

  @override
  String get taskInstallErrorPermissionRequired =>
      'Permite que UpgradeAll instale aplicaciones desconocidas en la configuración del sistema y vuelve a intentarlo.';

  @override
  String get taskInstallErrorPackageMismatch =>
      'Este APK no coincide con el nombre del paquete de la aplicación rastreada y fue bloqueado.';

  @override
  String get taskInstallErrorInvalidArtifact =>
      'El archivo descargado no es un paquete APK válido.';

  @override
  String get taskInstallErrorNoHandler =>
      'Ninguna aplicación en este dispositivo puede abrir este archivo.';

  @override
  String get taskInstallErrorRootUnavailable =>
      'El acceso root no está disponible. Elige otro instalador en Configuración.';

  @override
  String get taskInstallErrorShizukuUnavailable =>
      'Shizuku no está disponible o no está autorizado. Abre Shizuku o elige otro instalador en Configuración.';

  @override
  String get taskOpenWithoutPlanTitle => '¿Abrir con otra aplicación?';

  @override
  String get taskOpenWithoutPlanBody =>
      'UpgradeAll no puede instalar este archivo directamente. Puedes intentar abrirlo con otra aplicación. Solo continua si confías en la fuente.';

  @override
  String get taskOpenWithoutPlanConfirm => 'Abrir con otra aplicación';

  @override
  String get taskOpenCancelled => 'Apertura cancelada.';

  @override
  String get taskInstallPermissionTitle =>
      'Permitir que UpgradeAll instale aplicaciones';

  @override
  String get taskInstallPermissionBody =>
      'Android necesita tu permiso antes de que UpgradeAll pueda instalar aplicaciones. Abre configuraciones y activa \"Permitir desde esta fuente\". Cuando regreses, la instalación continuará.';

  @override
  String get taskInstallOpenPermissionSettings => 'Abrir configuraciones';

  @override
  String get taskInstallPermissionStillDenied =>
      'UpgradeAll aún no tiene permiso para instalar aplicaciones. Puedes abrir configuraciones nuevamente o guardar el archivo.';

  @override
  String get taskInstallPermissionSettingsFailed =>
      'No se pudo abrir la configuración de Android. Permite que UpgradeAll instale aplicaciones desconocidas en la configuración del sistema y vuelve a intentarlo.';

  @override
  String get setupReviewPermissions => 'Revisar permisos';

  @override
  String get downloadAction => 'Descargar';

  @override
  String updateCheckReadyToDownload(String version) {
    return 'Última versión $version está listo para descargar';
  }

  @override
  String get updateCheckDownloadReady =>
      'Una actualización está lista para descargar';

  @override
  String get updateCheckUpToDate => 'Ya está actualizado';

  @override
  String get updateCheckNoCandidates => 'No se encontró versión descargable';

  @override
  String permissionsRequiredCount(int count) {
    return '$count permisos requeridos';
  }

  @override
  String get submittedTask => 'Añadido a tus tareas.';

  @override
  String get permissionsGranted => 'Permisos permitidos';

  @override
  String updateChecksFailed(int failed, int total, String detail) {
    return 'No se pudo verificar $failed de $total aplicaciones. $detail';
  }

  @override
  String get installAvailability => 'Otras formas de instalar';

  @override
  String get httpTimeoutTitle => 'Tiempo de espera agotado';

  @override
  String get httpTimeoutBody =>
      'Cuánto esperar a que una fuente responda. Intenta 60 segundos en una conexión lenta.';

  @override
  String get httpTimeoutUnit => 's';

  @override
  String get httpTimeoutInvalid => 'Al menos 1';

  @override
  String httpTimeoutSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get sourcesAccess => 'Permisos y dispositivos';

  @override
  String get webdavSaveFailed =>
      'No se pudieron guardar los ajustes de WebDAV.';

  @override
  String get webSignInUnreachable =>
      'No se pudo conectar con el servidor. Verifique que esté en funcionamiento y vuelva a intentarlo.';

  @override
  String get autogenPasteUrlBody =>
      'Complete el formulario desde un enlace de GitHub o GitLab.';

  @override
  String get addPackageUnknownBody =>
      'Verifique el enlace o agregue la aplicación de otra manera a continuación.';

  @override
  String get settingsNetworkTls => 'Servidor, red y TLS';

  @override
  String get settingsNetworkTlsBody =>
      'Orden de confianza de certificados, certificados CA personalizados y servidor RPC local';

  @override
  String get networkTlsTitle => 'Servidor, red y TLS';

  @override
  String get tlsSectionTitle => 'TLS y certificados';

  @override
  String get tlsPriorityTitle => 'Orden de confianza de certificados';

  @override
  String get tlsPriorityBody =>
      'Elija si confiar primero en los certificados del sistema operativo (incluyendo CAs privadas) o en los certificados raíz incorporados.';

  @override
  String get tlsPrioritySystem => 'Sistema primero';

  @override
  String get tlsPriorityBuiltin => 'Incorporados primero';

  @override
  String get tlsExtraCaTitle => 'Certificados CA personalizados';

  @override
  String get tlsExtraCaBody =>
      'Agregue rutas de archivos de certificados PEM o DER confiables para solicitudes HTTPS.';

  @override
  String get tlsExtraCaEmpty =>
      'No hay certificados CA personalizados configurados.';

  @override
  String get tlsExtraCaAdd => 'Agregar ruta de certificado';

  @override
  String get tlsExtraCaAddTitle => 'Agregar certificado CA personalizado';

  @override
  String get tlsExtraCaPathLabel => 'Ruta del archivo de certificado';

  @override
  String get tlsExtraCaPathHint => 'por ejemplo, /etc/ssl/certs/my-ca.pem';

  @override
  String get tlsExtraCaPathInvalid =>
      'Ingrese una ruta de archivo de certificado válida.';

  @override
  String get tlsSaveAction => 'Guardar ajustes de TLS';

  @override
  String get tlsSaved => 'Configuración TLS guardada.';

  @override
  String get serverSectionTitle => 'Servidor RPC local';

  @override
  String get serverUnavailableNote =>
      'Los controles del servidor RPC local solo están disponibles cuando se ejecuta contra una instancia local de getter.';

  @override
  String serverStatusRunning(String address) {
    return 'Ejecutando en $address';
  }

  @override
  String get serverStatusStopped => 'Detenido';

  @override
  String get serverStartAction => 'Iniciar';

  @override
  String get serverStopAction => 'Detener';

  @override
  String get serverExposeTitle => 'Exponer en la red local';

  @override
  String get serverExposeBody =>
      'Escuchar en todas las interfaces de red (0.0.0.0) en lugar de solo localhost.';

  @override
  String get serverAdvancedToggle => 'Dirección avanzada y token';

  @override
  String get serverBindLabel => 'Dirección de enlace (opcional)';

  @override
  String get serverBindHint => '127.0.0.1:7420 o 0.0.0.0:7420';

  @override
  String get serverBindInvalid =>
      'Introduzca una dirección host:puerto válida (por ejemplo, 127.0.0.1:7420 o [::1]:7420).';

  @override
  String get serverTokenLabel => 'Token de autenticación compartido (opcional)';

  @override
  String get serverTokenHint => 'Dejar vacío para mantener el token actual';

  @override
  String get serverTokenConfigured =>
      'Se ha configurado un token de autenticación compartido.';

  @override
  String get serverTokenClear => 'Borrar token';

  @override
  String get serverAllowlistTitle => 'Restringir por lista de IPs permitidas';

  @override
  String get serverAllowlistBody =>
      'Aceptar solo conexiones RPC desde direcciones IP o rangos CIDR listados.';

  @override
  String get serverAllowlistEmpty => 'Aún no se han agregado IPs permitidas.';

  @override
  String get serverAllowlistAdd => 'Agregar IP o subred';

  @override
  String get serverAllowlistAddTitle => 'Agregar IP o CIDR permitido';

  @override
  String get serverAllowlistInputLabel => 'Dirección IP o CIDR';

  @override
  String get serverAllowlistInputHint => '192.168.1.0/24 o 10.0.0.5';

  @override
  String get serverAllowlistInvalid =>
      'Introduzca una dirección IPv4/IPv6 válida o un rango CIDR.';

  @override
  String get serverSaveAction => 'Guardar configuración del servidor';

  @override
  String get serverSaved => 'Configuración del servidor guardada.';

  @override
  String get serverSavedRestartNote =>
      'Configuración del servidor guardada. Reinicie el servidor para aplicar los cambios.';

  @override
  String get backupConfirmPreferences =>
      'Incluye preferencias de la aplicación (tema, idioma, tiempo de espera). Las contraseñas y los tokens nunca se incluyen.';

  @override
  String get backupReplaceModeTitle => 'Reemplazar configuración existente';

  @override
  String get backupReplaceModeBody =>
      'Elimina archivos de configuración local que no están en esta copia de seguridad. Déjelo desmarcado para combinar de manera segura.';

  @override
  String get backupReplaceConfirmTitle =>
      '¿Reemplazar configuración existente?';

  @override
  String get backupReplaceConfirmBody =>
      'Esto eliminará los archivos de configuración locales que no estén presentes en la copia de seguridad. Las contraseñas y los tokens no se ven afectados. ¿Continuar?';

  @override
  String get backupReplaceConfirmAction => 'Reemplazar y restaurar';

  @override
  String backupRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eliminado $count archivos extra.',
      one: 'Se eliminó 1 archivo extra.',
    );
    return '$_temp0';
  }

  @override
  String get backupPreferencesRestored =>
      'Preferencias de la aplicación restauradas.';

  @override
  String get webdavDesktopPasswordNote =>
      'En el escritorio, la contraseña de WebDAV se mantiene en la memoria para esta sesión y nunca se incluye en las copias de seguridad.';

  @override
  String get backupConfirmOtherPermission => 'Otro permiso';

  @override
  String get readyToInstall => 'Listo para instalar';

  @override
  String get abiMismatchTitle => 'Arquitectura de paquete incorrecta';

  @override
  String abiMismatchAndroid(String abi, String abis) {
    return 'Este paquete UpgradeAll no contiene la biblioteca getter para la arquitectura de este dispositivo. Arquitectura del dispositivo: $abi (compatible: $abis). Descargue el APK de UpgradeAll para $abi, o el APK universal.';
  }

  @override
  String abiMismatchLinux(String arch) {
    return 'Este paquete UpgradeAll no coincide con la arquitectura de este dispositivo, por lo que getter no puede iniciarse. Arquitectura del dispositivo: $arch. Descargue el UpgradeAll-$arch.AppImage.';
  }

  @override
  String get discoverAppsAction => 'Descubrir apps';

  @override
  String get sourcesManagementTooltip => 'Gestionar fuentes';

  @override
  String get libraryLastCheckedJustNow => 'Última comprobación: ahora mismo';

  @override
  String libraryLastCheckedMinutes(int minutes) {
    return 'Última comprobación: hace $minutes min';
  }

  @override
  String libraryLastCheckedHours(int hours) {
    return 'Última comprobación: hace $hours h';
  }

  @override
  String get libraryLastCheckedNotYet => 'Aún sin comprobar';

  @override
  String libraryInProgressHeader(int count) {
    return 'En curso - $count';
  }

  @override
  String libraryUpdatesAvailableBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actualizaciones disponibles',
      one: '1 actualización disponible',
    );
    return '$_temp0';
  }

  @override
  String libraryUpToDateHeader(int count) {
    return 'Al día - $count';
  }

  @override
  String libraryAllAppsHeader(int count) {
    return 'Apps - $count';
  }

  @override
  String libraryRecentTasksHeader(int count) {
    return 'Tareas recientes - $count';
  }

  @override
  String get librarySortName => 'Orden: Nombre';

  @override
  String get librarySortStatus => 'Orden: Estado';

  @override
  String get librarySortSource => 'Orden: Fuente';

  @override
  String get discoverSearchOrPasteHint =>
      'Buscar apps o pegar una URL de GitHub / GitLab / F-Droid';

  @override
  String get discoverDirectAddTitle => 'Añadir desde URL o ID pegado';

  @override
  String get discoverDirectAddAction => 'Añadir ahora';

  @override
  String get discoverScanInstalledApps => 'Escanear apps instaladas';

  @override
  String get discoverStarredTitle => 'Repositorios destacados';

  @override
  String get discoverStarredEmpty =>
      'No se encontraron repositorios destacados.';

  @override
  String get discoverStarredLoadMore => 'Cargar más';

  @override
  String get discoverStarredAdded => 'Añadido';

  @override
  String get discoverStarredAdd => 'Añadir';

  @override
  String discoverBindPatTitle(String provider) {
    return 'Vincular cuenta de $provider (PAT)';
  }

  @override
  String get discoverBindPatBody =>
      'Vincula un token de acceso personal de solo lectura para explorar repositorios destacados y ampliar los límites de API.';

  @override
  String discoverBindPatRejectedBody(String provider) {
    return 'El token guardado fue rechazado por $provider. Vincula un nuevo PAT de solo lectura para continuar.';
  }

  @override
  String get discoverBindPatButton => 'Vincular PAT';

  @override
  String get discoverChangePatButton => 'Actualizar PAT';

  @override
  String discoverCreatePatLink(String provider) {
    return 'Crear token de solo lectura en $provider';
  }

  @override
  String get discoverPatFieldLabel => 'Token de acceso personal (PAT)';

  @override
  String get discoverGitlabHostLabel => 'Servidor GitLab (opcional)';

  @override
  String get discoverGitlabHostHint => 'https://gitlab.com';

  @override
  String discoverPatSaved(String provider) {
    return 'Token de $provider guardado';
  }

  @override
  String get tokenScopesCheckButton => 'Ver permisos';

  @override
  String tokenScopesDialogTitle(String provider) {
    return 'Permisos del token de $provider';
  }

  @override
  String get tokenScopesInfoTooltip => 'Mostrar IDs de permisos sin procesar';

  @override
  String get tokenScopesRawIdsHeader => 'IDs de permisos sin procesar';

  @override
  String get tokenScopesAccountLabel => 'Cuenta';

  @override
  String get tokenScopesTokenNameLabel => 'Nombre del token';

  @override
  String get tokenScopesTokenKindLabel => 'Tipo de token';

  @override
  String get tokenScopesKindFineGrained => 'PAT granular';

  @override
  String get tokenScopesKindClassic => 'PAT clásico';

  @override
  String get tokenScopesKindGitlab => 'PAT de GitLab';

  @override
  String get tokenScopesRateLimitLabel => 'Límite de API';

  @override
  String tokenScopesRateLimitValue(int remaining, int limit) {
    return '$remaining / $limit restantes';
  }

  @override
  String get tokenScopesExpiresLabel => 'Caduca';

  @override
  String get tokenScopesStatusLabel => 'Estado';

  @override
  String get tokenScopesStatusActive => 'Activo';

  @override
  String get tokenScopesStatusRevoked => 'Revocado';

  @override
  String get tokenScopesStatusInactive => 'Inactivo';

  @override
  String get tokenScopesPermissionsHeader => 'Permisos';

  @override
  String get tokenScopesStarredAccessGranted =>
      'Leer repositorios destacados (verificado)';

  @override
  String get tokenScopesStarredAccessDenied =>
      'Sin permiso para leer repositorios destacados';

  @override
  String get tokenScopesNoRawIds =>
      'Sin encabezados OAuth Scope explícitos (token granular)';

  @override
  String get scopeDescReadApi => 'Acceso de solo lectura a la API';

  @override
  String get scopeDescApi => 'Acceso completo de lectura/escritura a la API';

  @override
  String get scopeDescReadUser => 'Leer perfil de usuario';

  @override
  String get scopeDescReadRepository => 'Leer contenido del repositorio';

  @override
  String get scopeDescReadRegistry => 'Leer registro de contenedores';

  @override
  String get scopeDescRepo =>
      'Control total de repositorios públicos y privados';

  @override
  String get scopeDescPublicRepo => 'Acceso a repositorios públicos';

  @override
  String get scopeDescReadOrg => 'Leer información de la organización';

  @override
  String get scopeDescReadPackages => 'Leer paquetes';

  @override
  String get scopeDescStarringRead => 'Leer repositorios destacados';

  @override
  String get scopeDescPublicReadOnly =>
      'Acceso de solo lectura a repositorios públicos';

  @override
  String get scopeDescOther => 'Otro permiso';

  @override
  String get sourceGroupAppStores => 'Tiendas de apps';

  @override
  String get sourceGroupCodeHosting => 'Alojamiento de código';

  @override
  String get copiedToClipboard => 'Copiado al portapapeles';

  @override
  String get checkUpdates => 'Buscar actualizaciones';

  @override
  String get taskInstallOpenSettings => 'Abrir ajustes';

  @override
  String get libraryEmptyTitle => 'Aún no hay apps rastreadas';

  @override
  String get unsavedChangesTitle => 'Cambios sin guardar';

  @override
  String get unsavedChangesBody =>
      '¿Quieres guardar tus cambios antes de salir?';

  @override
  String get unsavedChangesSaveAndLeave => 'Guardar y salir';

  @override
  String get unsavedChangesDiscardAndLeave => 'Descartar y salir';

  @override
  String get unsavedChangesKeepEditing => 'Seguir editando';

  @override
  String get sectionUnusedDependencies => 'Unused dependencies';

  @override
  String unusedDependenciesCount(int count) {
    return 'Unused dependencies ($count)';
  }

  @override
  String get unusedDependencySubtitle => 'Ninguna aplicación lo necesita ya';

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
    return 'Esto desinstalará $count dependencias sin usar que ya no necesita ninguna aplicación instalada.';
  }

  @override
  String uninstallDependencyDone(String name) {
    return 'Uninstalled $name';
  }

  @override
  String uninstallAllDone(int count) {
    return 'Dependencias sin usar desinstaladas: $count';
  }

  @override
  String keepDependencyDone(String name) {
    return 'Se conservó $name como instalado manualmente';
  }

  @override
  String get detailDependencies => 'Dependencies';

  @override
  String get detailRequiredBy => 'Required by';

  @override
  String get autoInstalledDependencyBadge =>
      'Instalado automáticamente como dependencia';

  @override
  String get keepAsManualAction => 'Conservar como instalado manualmente';

  @override
  String get dependencyMissing => 'Not installed';

  @override
  String get dependencyConflictTitle => 'Version dependency conflict';

  @override
  String get telegramSourceTitle => 'Fuente de canal de Telegram';

  @override
  String get telegramSourceSubtitle =>
      'Subscribe to public or joined private Telegram channels as software sources.';

  @override
  String get telegramModeMtprotoRecommended => 'Modo MTProto (Recomendado)';

  @override
  String get telegramModeAnonymousPublic => 'Modo público anónimo';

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
  String get telegramSendCodeButton => 'Enviar código';

  @override
  String get telegramLoginCodeLabel => 'Telegram login code';

  @override
  String get telegramVerifyCodeButton => 'Verificar código';

  @override
  String get telegramTwoFactorPasswordLabel => '2FA cloud password';

  @override
  String get telegramVerifyPasswordButton => 'Verificar contraseña 2FA';

  @override
  String get telegramSignOutButton => 'Cerrar sesión';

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
  String get telegramUnsavedKeepEditing => 'Seguir editando';

  @override
  String get telegramUnsavedDiscardAndExit => 'Descartar y salir';

  @override
  String sourcesPlatformGroup(String platform, int count) {
    return 'Fuentes para $platform ($count)';
  }

  @override
  String get sourcesAllPlatforms => 'Fuentes de software';

  @override
  String get sourcesOtherPlatformRepositories =>
      'Repositorios para otras plataformas';

  @override
  String get discoverPlatformFilter => 'Filtrar por plataforma';

  @override
  String get discoverAllPlatforms => 'Todas las plataformas';

  @override
  String get syspkgTitle => 'Gestores de paquetes del sistema';

  @override
  String get syspkgDescription =>
      'Lee el software instalado directamente de las bases de datos locales y busca actualizaciones sin privilegios de administrador.';

  @override
  String get syspkgAllPlatforms => 'Todas las plataformas';

  @override
  String get syspkgDetected => 'Detectado';

  @override
  String get syspkgNotDetected => 'No detectado';

  @override
  String get syspkgCheckUpdates => 'Buscar actualizaciones';

  @override
  String get syspkgSearch => 'Buscar paquetes instalados';

  @override
  String get syspkgUpdatesOnly => 'Solo actualizaciones';

  @override
  String get syspkgNoManagers =>
      'No se detectaron gestores de paquetes en este dispositivo.';

  @override
  String get syspkgEmpty => 'No hay paquetes coincidentes.';

  @override
  String get syspkgInstall => 'Instalar';

  @override
  String get syspkgUpgrade => 'Actualizar';

  @override
  String get syspkgPackageName => 'Nombre del paquete';

  @override
  String get syspkgScopeUser => 'Usuario actual';

  @override
  String get syspkgScopeSystem => 'Todo el sistema';

  @override
  String get syspkgPermissionNotice =>
      'La operación comienza sin privilegios de administrador. Si se deniega el permiso, el sistema solicitará autorización.';

  @override
  String syspkgInstallPackage(String package) {
    return 'Instalar $package';
  }

  @override
  String syspkgUpgradePackage(String package) {
    return 'Actualizar $package';
  }

  @override
  String syspkgSuccess(String package) {
    return 'Se completó la operación para $package.';
  }

  @override
  String syspkgSuccessElevated(String package, String method) {
    return 'Se completó la operación para $package con autorización mediante $method.';
  }

  @override
  String syspkgFailed(String package) {
    return 'Error en la operación para $package.';
  }

  @override
  String syspkgVersionUpdate(String current, String latest) {
    return '$current → $latest';
  }

  @override
  String syspkgInstalledVersion(String current) {
    return 'Instalado: $current';
  }

  @override
  String get syspkgFreeBsdPorts => 'Ports de FreeBSD';

  @override
  String get platformFreeBsd => 'FreeBSD';

  @override
  String get remoteHostsTitle => 'Equipos remotos';

  @override
  String get remoteHostsSubtitle =>
      'Busca actualizaciones y ejecuta dependencias, descargas e instalaciones en otros equipos por SSH';

  @override
  String get remoteHostAdd => 'Añadir equipo remoto';

  @override
  String get remoteHostEdit => 'Editar equipo remoto';

  @override
  String get remoteHostDelete => 'Eliminar equipo remoto';

  @override
  String get remoteHostsEmpty => 'Todavía no hay equipos remotos';

  @override
  String get remoteHostLabel => 'Nombre';

  @override
  String get remoteHostAddress => 'Equipo';

  @override
  String get remoteHostPort => 'Puerto';

  @override
  String get remoteHostUser => 'Usuario';

  @override
  String get remoteHostCredential => 'Clave SSH';

  @override
  String get remoteHostCredentialDefault =>
      'Claves SSH y agente predeterminados';

  @override
  String get remoteShellCommand => 'Comando de shell remoto personalizado';

  @override
  String get remoteShellCommandHint =>
      'Opcional. Cualquier comando que ejecute algo en el equipo remoto, por ejemplo: tailscale ssh user@host';

  @override
  String get remoteHostCacheDir => 'Directorio de caché remoto';

  @override
  String get remoteHostCacheDirHint =>
      'Opcional. Déjalo vacío para usar el directorio de caché del sistema remoto';

  @override
  String get remoteHostDataDir => 'Directorio de datos de getter remoto';

  @override
  String get remoteOperation => 'Operación';

  @override
  String get remoteOpCheck => 'Buscar actualizaciones';

  @override
  String get remoteOpDeps => 'Ver dependencias';

  @override
  String get remoteOpDepclean => 'Limpiar dependencias sin usar';

  @override
  String get remoteOpDownload => 'Descargar';

  @override
  String get remoteOpInstall => 'Instalar o actualizar';

  @override
  String get remotePackageId => 'ID del paquete';

  @override
  String get remoteCustomArgs => 'Argumentos personalizados de getter';

  @override
  String get remoteCustomArgsHint =>
      'Opcional. Sustituye a la operación, por ejemplo: app check category/package';

  @override
  String get remoteEphemeral =>
      'Eliminar después el getter temporal del equipo remoto';

  @override
  String get remoteRun => 'Ejecutar en el equipo remoto';

  @override
  String get remoteResult => 'Resultado';

  @override
  String get remoteSave => 'Guardar';

  @override
  String get remoteCancel => 'Cancelar';

  @override
  String get diagDownloadIntegrityFailed =>
      'El archivo descargado no superó la verificación de integridad y se descartó. Vuelve a intentar la descarga.';

  @override
  String get appimageTitle => 'AppImage';

  @override
  String get appimageDescription =>
      'Sigue los archivos AppImage de este equipo, consulta su versión y actualízalos reemplazando el archivo. No se necesitan permisos de administrador.';

  @override
  String get appimageAdd => 'Añadir AppImage…';

  @override
  String get appimageFileTypeLabel => 'Archivos AppImage';

  @override
  String get appimageScan => 'Buscar de nuevo';

  @override
  String get appimageFound => 'Encontrados en este equipo';

  @override
  String appimageScannedFolders(String dirs) {
    return 'Carpetas revisadas: $dirs';
  }

  @override
  String get appimageNoFound =>
      'No se encontraron archivos AppImage nuevos en estas carpetas. Usa «Añadir AppImage…» para elegir uno en cualquier ubicación.';

  @override
  String get appimageAddFound => 'Añadir';

  @override
  String get appimageTracked => 'AppImages seguidas';

  @override
  String get appimageEmpty => 'Todavía no se sigue ninguna AppImage.';

  @override
  String appimageVersion(String version) {
    return 'Versión: $version';
  }

  @override
  String get appimageUnknownVersion => 'Desconocida';

  @override
  String appimageAdded(String name) {
    return 'Se añadió $name.';
  }

  @override
  String get appimageBindSource => 'Elegir fuente';

  @override
  String appimageBoundTo(String source) {
    return 'Fuente: $source';
  }

  @override
  String get appimageUnbound => 'Aún no se ha elegido una fuente';

  @override
  String get appimageSuggested =>
      'Completado con la información de actualización guardada en esta AppImage.';

  @override
  String get appimageSourceKind => 'Tipo de fuente';

  @override
  String get appimageKindGitea => 'Codeberg / Gitea / Forgejo';

  @override
  String get appimageKindPackage => 'Paquete de una fuente añadida';

  @override
  String get appimageKindUrl => 'Enlace de descarga directa';

  @override
  String get appimageOwner => 'Propietario';

  @override
  String get appimageRepo => 'Repositorio';

  @override
  String get appimageApiBaseUrl => 'URL base de la API (opcional)';

  @override
  String get appimagePackageId => 'ID del paquete';

  @override
  String get appimageRepositoryId => 'ID de la fuente (opcional)';

  @override
  String get appimageUrl => 'Enlace de descarga del .AppImage';

  @override
  String get appimageInclude =>
      'Filtro de nombre de archivo (expresión regular, opcional)';

  @override
  String get appimageSave => 'Guardar';

  @override
  String get appimageCancel => 'Cancelar';

  @override
  String get appimageUnbind => 'Quitar fuente';

  @override
  String get appimageCheck => 'Buscar actualizaciones';

  @override
  String get appimageCheckAll => 'Buscar actualizaciones de todo';

  @override
  String get appimageUpdate => 'Actualizar';

  @override
  String get appimageRemove => 'Dejar de seguir';

  @override
  String appimageUpdateAvailable(String version) {
    return 'Actualización disponible: $version';
  }

  @override
  String get appimageUpToDate => 'Actualizado';

  @override
  String appimageUpdated(String version) {
    return 'Actualizado a $version.';
  }

  @override
  String get appimageNoMatchingAsset =>
      'La fuente no tiene ningún .AppImage para esta arquitectura.';

  @override
  String get appimageNotWritable =>
      'La carpeta de este archivo no permite escritura, así que no se reemplazó.';

  @override
  String get appImageInstallTitle => '¿Instalar UpgradeAll?';

  @override
  String get appImageInstallBody =>
      'Estás ejecutando UpgradeAll directamente desde el archivo descargado. ¿Quieres instalarlo para tu cuenta de usuario? Se copiará a tu carpeta personal de aplicaciones, se añadirá al menú de aplicaciones y podrá actualizarse solo. El archivo original se queda donde está.';

  @override
  String get appImageInstallAction => 'Instalar';

  @override
  String get appImageInstallNotNow => 'Ahora no';

  @override
  String get appImageInstallDontAskAgain => 'No volver a preguntar';

  @override
  String get appImageInstalledTitle => 'UpgradeAll está instalado';

  @override
  String get appImageInstalledBody =>
      'UpgradeAll se copió a tu carpeta personal de aplicaciones y se añadió al menú de aplicaciones. ¿Abrir ahora la copia instalada?';

  @override
  String get appImageInstalledLaunch => 'Abrir la copia instalada';

  @override
  String get appImageInstalledLater => 'Ahora no';

  @override
  String appImageInstallFailed(String error) {
    return 'No se pudo instalar UpgradeAll: $error';
  }

  @override
  String get appImageUninstall => 'Quitar la copia instalada';

  @override
  String get appImageUninstallSubtitle =>
      'Quita el AppImage instalado, su entrada del menú de aplicaciones y su icono';

  @override
  String get appImageUninstallBody =>
      'Esto quita el AppImage instalado, su entrada del menú de aplicaciones y su icono. El archivo que descargaste originalmente no se borra.';

  @override
  String get appImageUninstallAction => 'Quitar';

  @override
  String get appImageUninstalled => 'Se quitó la copia instalada de UpgradeAll';

  @override
  String get appImageUpdatedRestart =>
      'UpgradeAll se actualizó. Reinícialo para usar la nueva versión.';

  @override
  String get appImageUpdateNotWritable =>
      'Hay una nueva versión de UpgradeAll, pero la carpeta donde está no permite escritura, así que no se reemplazó.';

  @override
  String get appImageUpdateVerificationFailed =>
      'La actualización de UpgradeAll descargada no pasó la verificación y no se instaló.';

  @override
  String get syspkgRefreshMetadata => 'Sincronizar fuentes';

  @override
  String syspkgRefreshConfirmTitle(String manager) {
    return 'Sincronizar $manager';
  }

  @override
  String syspkgRefreshSuccess(String manager) {
    return 'Se sincronizaron los metadatos de $manager.';
  }

  @override
  String syspkgRefreshSuccessElevated(String manager, String method) {
    return 'Se sincronizaron los metadatos de $manager con autorización mediante $method.';
  }

  @override
  String syspkgRefreshFailed(String manager) {
    return 'No se pudieron sincronizar los metadatos de $manager.';
  }

  @override
  String get syspkgScopeInstalled => 'Instalados';

  @override
  String get syspkgScopeAll => 'Todos disponibles';

  @override
  String get syspkgSearchAll => 'Buscar todos los paquetes disponibles';

  @override
  String get syspkgSearchAllPrompt =>
      'Introduce una palabra clave para buscar todos los paquetes disponibles.';

  @override
  String get syspkgInstalledBadge => 'Instalado';

  @override
  String get settingsGetterDaemon => 'Servicio en segundo plano de getter';

  @override
  String get getterDaemonAutoStart => 'Iniciar getter automáticamente';

  @override
  String get getterDaemonAutoStartBody =>
      'Inicia automáticamente el servicio en segundo plano de getter cuando no está en ejecución. Es el propio ajuste daemon.auto_start de getter.';

  @override
  String get webuiPort => 'Puerto de la interfaz web';

  @override
  String get webuiPortBody =>
      'Puerto que usa el lanzador de la interfaz web de UpgradeAll. Predeterminado: 6262.';

  @override
  String get webuiPortInvalid => 'Introduce un puerto entre 1 y 65535.';

  @override
  String get webuiPortUseDefault => 'Usar predeterminado';

  @override
  String get getterDaemonNotRunning =>
      'El servicio en segundo plano de getter no está en ejecución';

  @override
  String get getterDaemonNotRunningBody =>
      'El inicio automático está desactivado y no hay ningún daemon de getter en ejecución.';

  @override
  String get getterDaemonStartOnce => 'Iniciar una vez';

  @override
  String get getterDaemonStartHint =>
      'También puedes ejecutar getter daemon tú mismo o dejar que un gestor de servicios como systemd o launchd lo mantenga en ejecución.';

  @override
  String getterDaemonStartFailed(String error) {
    return 'No se pudo iniciar el servicio en segundo plano de getter: $error';
  }

  @override
  String get uninstallSelf => 'Desinstalar UpgradeAll';

  @override
  String get uninstallSelfSubtitle => 'Quita UpgradeAll de este dispositivo';

  @override
  String get uninstallSelfTitle => '¿Desinstalar UpgradeAll?';

  @override
  String get uninstallSelfBody =>
      'Se quitará UpgradeAll, junto con sus accesos directos del menú Inicio y del escritorio. Tus datos se conservan a menos que elijas borrarlos.';

  @override
  String get uninstallSelfDeleteData => 'Borrar también mis datos';

  @override
  String get uninstallSelfKeepDataHint =>
      'Ajustes, aplicaciones seguidas y archivos descargados';

  @override
  String get uninstallSelfAction => 'Desinstalar';

  @override
  String uninstallSelfFailed(String error) {
    return 'No se pudo desinstalar UpgradeAll: $error';
  }

  @override
  String get windowsInstallTitle => '¿Instalar UpgradeAll?';

  @override
  String get windowsInstallBody =>
      'Estás ejecutando UpgradeAll fuera de su ubicación de instalación. ¿Instalarlo para tu cuenta de usuario? Se instalará en tu carpeta personal de programas y se añadirá al menú Inicio, y después podrá actualizarse solo. No se necesitan permisos de administrador.';

  @override
  String get windowsInstallAction => 'Instalar';

  @override
  String get windowsInstallNotNow => 'Ahora no';

  @override
  String get windowsInstallDontAskAgain => 'No volver a preguntar';

  @override
  String get windowsInstalling => 'Descargando el instalador de UpgradeAll…';

  @override
  String windowsInstallFailed(String error) {
    return 'No se pudo instalar UpgradeAll: $error';
  }

  @override
  String get windowsUpdatingRestart =>
      'UpgradeAll se cerrará ahora e instalará la actualización. Se abrirá de nuevo cuando termine.';

  @override
  String get windowsUpdateVerificationFailed =>
      'La actualización de UpgradeAll descargada no pasó la verificación y no se instaló.';

  @override
  String get discoverStoreEmpty => 'Esta tienda aún no tiene aplicaciones.';

  @override
  String discoverPatSet(String provider) {
    return 'El PAT de $provider está configurado';
  }

  @override
  String get discoverRemovePatButton => 'Quitar PAT';

  @override
  String get discoverCategoryWindowsApps => 'Aplicaciones de Windows';

  @override
  String get discoverCategoryMacosApps => 'Aplicaciones de macOS';

  @override
  String platformPackageEscalatedNotice(String method) {
    return 'Completado con autorización de administrador del sistema ($method).';
  }

  @override
  String get selfInstallManagedExternally =>
      'Gestionado por un gestor de paquetes externo; la autoinstalación está desactivada';

  @override
  String get uninstallSelfLinuxBody =>
      'Se eliminarán UpgradeAll, su entrada de menú y su icono. Tus datos se conservarán a menos que elijas eliminarlos.';

  @override
  String get uninstallSelfMacBody =>
      'UpgradeAll se moverá a la Papelera. Tus datos se conservarán a menos que elijas eliminarlos.';

  @override
  String get uninstallSelfAndroidBody =>
      'Android te pedirá confirmación antes de desinstalar UpgradeAll.';

  @override
  String get uninstallSelfAndroidDataNote =>
      'En la siguiente pantalla, Android te permite elegir si conservar los datos de UpgradeAll.';

  @override
  String get clearCache => 'Borrar caché';

  @override
  String clearCacheSubtitle(String size) {
    return 'Tamaño de la caché: $size';
  }

  @override
  String get clearCacheSubtitleUnknown =>
      'Libera el espacio usado por archivos temporales';

  @override
  String clearCacheDone(String size) {
    return 'Caché borrada. Tamaño de la caché: $size';
  }

  @override
  String clearCacheFailed(String error) {
    return 'No se pudo borrar la caché: $error';
  }

  @override
  String get settingsTelemetry => 'Diagnósticos e informes de fallos';

  @override
  String get settingsTelemetryBody =>
      'Envía datos de uso, datos de rendimiento e informes de fallos para ayudar a mejorar UpgradeAll';

  @override
  String get settingsTelemetrySaveFailed =>
      'No se pudo cambiar la configuración de diagnósticos e informes de fallos';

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
