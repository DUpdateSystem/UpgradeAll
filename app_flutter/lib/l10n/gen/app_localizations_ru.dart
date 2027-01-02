// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'UpgradeAll';

  @override
  String get navUpdates => 'Обновления';

  @override
  String get navLibrary => 'Библиотека';

  @override
  String get navTasks => 'Задачи';

  @override
  String get navSources => 'Источники';

  @override
  String get settings => 'Настройки';

  @override
  String get addPackage => 'Добавить приложение';

  @override
  String updatesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Доступно $count обновления',
      many: 'Доступно $count обновлений',
      few: 'Доступно $count обновления',
      one: 'Доступно $count обновление',
      zero: 'Все приложения обновлены',
    );
    return '$_temp0';
  }

  @override
  String get updateAll => 'Обновить все';

  @override
  String updateSelected(int count) {
    return 'Обновить ($count)';
  }

  @override
  String get selectPackages => 'Выбрать приложения';

  @override
  String get selectAll => 'Выбрать все';

  @override
  String get cancelSelection => 'Отменить выбор';

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count выбрано',
      zero: 'Выбрать приложения',
    );
    return '$_temp0';
  }

  @override
  String get needsPermissions => 'Требуются разрешения';

  @override
  String get needsPermissionsBody =>
      'Обновление всех пропускает их. Отметьте их, чтобы включить.';

  @override
  String permissionNew(String names) {
    return 'Новые разрешения: $names';
  }

  @override
  String get freeNetworkPermission =>
      'Доступ к интернету для скриптов приложения';

  @override
  String get autoSelected => 'Автовыбор при обновлении всего';

  @override
  String get checking => 'Проверка…';

  @override
  String get queued => 'В очереди';

  @override
  String get downloading => 'Загрузка';

  @override
  String get installing => 'Установка';

  @override
  String get waitingUser => 'Подтвердить установку';

  @override
  String get done => 'Готово';

  @override
  String get failed => 'Сбой';

  @override
  String get cancelled => 'Отменено';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String progressBytes(String current, String total) {
    return '$current / $total';
  }

  @override
  String get checkForUpdates => 'Проверить обновления';

  @override
  String get sectionAvailable => 'Доступные обновления';

  @override
  String get sectionPinned => 'Закреплено';

  @override
  String get sectionAttention => 'Требуется внимание';

  @override
  String get sectionUpToDate => 'Обновлено';

  @override
  String summaryNotInstalled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пакета не установлено',
      many: '$count пакетов не установлено',
      few: '$count пакета не установлены',
      one: '$count пакет не установлен',
    );
    return '$_temp0';
  }

  @override
  String get updateStatusUnknown => 'Статус неизвестен';

  @override
  String summaryUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пакета с неизвестным статусом',
      many: '$count пакетов с неизвестным статусом',
      few: '$count пакета с неизвестным статусом',
      one: '$count пакет с неизвестным статусом',
    );
    return '$_temp0';
  }

  @override
  String showUpToDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Показать $count актуального пакета',
      many: 'Показать $count актуальных пакетов',
      few: 'Показать $count актуальных пакета',
      one: 'Показать $count актуальный пакет',
    );
    return '$_temp0';
  }

  @override
  String get getterUnavailable =>
      'Не удалось загрузить список ваших приложений';

  @override
  String get startupDiagnostics => 'Проблемы при запуске';

  @override
  String get setUpInstalledApps => 'Настроить установленные приложения';

  @override
  String get setUpInstalledAppsBody =>
      'Выберите установленные приложения для отслеживания UpgradeAll';

  @override
  String get importLegacy => 'Импорт из UpgradeAll 0.x';

  @override
  String get importLegacyBody =>
      'Восстановить отслеживаемые приложения и просмотреть отчеты о миграции';

  @override
  String get legacyRecoveryNote =>
      'Ваша старая база данных и настройки по-прежнему находятся на этом устройстве. Проверьте разрешения источника, войдите снова и введите пароль WebDAV. Автоматическая установка и пользовательские настройки загрузки не были перенесены.';

  @override
  String get searchPackages => 'Поиск приложений';

  @override
  String get filterAll => 'Все';

  @override
  String get filterUpdates => 'Обновления';

  @override
  String get filterPinned => 'Закреплено';

  @override
  String get filterNetwork => 'Сеть';

  @override
  String get filterNotInstalled => 'Не установлено';

  @override
  String get platformFilter => 'Платформа';

  @override
  String get platformOther => 'Другое';

  @override
  String get localDevice => 'Это устройство';

  @override
  String get remoteDeviceOffline => 'В офлайне';

  @override
  String get libraryEmpty => 'Приложения не найдены';

  @override
  String get libraryEmptyBody =>
      'Попробуйте другой фильтр или добавьте приложение.';

  @override
  String installedVersionLine(String installed, String latest) {
    return '$installed установлено • $latest доступно';
  }

  @override
  String upToDateLine(String installed) {
    return '$installed установлено • актуально';
  }

  @override
  String noCandidatesLine(String installed) {
    return '$installed установлено • новая версия не найдена';
  }

  @override
  String get notInstalledLine => 'Не установлено';

  @override
  String get versionUnknown => 'неизвестно';

  @override
  String get statusAvailable => 'Доступно обновление';

  @override
  String get statusUpToDate => 'Обновлено';

  @override
  String get statusNoCandidates => 'Новая версия не найдена';

  @override
  String get statusNotInstalled => 'Не установлено';

  @override
  String pinnedTo(String version) {
    return 'Закреплено $version';
  }

  @override
  String get installedLabel => 'Установлено';

  @override
  String get latestLabel => 'Последняя';

  @override
  String get packageIdLabel => 'Имя пакета приложения';

  @override
  String get detailChangelog => 'Что нового';

  @override
  String get detailVersions => 'Версии';

  @override
  String get detailSources => 'Источники';

  @override
  String get detailDiagnostics => 'Вещи, которые нужно проверить';

  @override
  String get detailSecurity => 'Уведомления о безопасности';

  @override
  String get noAdvisories =>
      'Установленной версии известные уведомления отсутствуют';

  @override
  String get networkAccessRequired => 'Требуется доступ к сети';

  @override
  String get update => 'Обновить';

  @override
  String get checkUpdate => 'Проверить обновление';

  @override
  String get pinVersion => 'Закрепить версию';

  @override
  String get unpinVersion => 'Открепить';

  @override
  String get pinDialogTitle => 'Закрепить за версией';

  @override
  String get pinDialogBody =>
      'UpgradeAll не будет предлагать версии новее той, которую вы закрепили.';

  @override
  String noUpdateTask(String status) {
    return 'Обновление сейчас не требуется.';
  }

  @override
  String get selectPackage => 'Выберите приложение, чтобы увидеть детали';

  @override
  String get tasksEmpty => 'Задачи отсутствуют';

  @override
  String get tasksEmptyBody =>
      'Загрузки и установки, начатые из Обновлений, появляются здесь.';

  @override
  String get tasksUnavailable => 'Задачи сейчас недоступны';

  @override
  String get tasksActive => 'Активно';

  @override
  String get tasksFinished => 'Завершено';

  @override
  String get cancel => 'Отмена';

  @override
  String get pause => 'Пауза';

  @override
  String get resume => 'Продолжить';

  @override
  String get retry => 'Повторить';

  @override
  String get clearFinished => 'Очистить завершенные';

  @override
  String get sourcesRepositories => 'Источники приложений';

  @override
  String get sourcesRepositoriesBody =>
      'Если одно и то же приложение поступает из нескольких источников, побеждает источник, указанный выше.';

  @override
  String priority(int value) {
    return 'Приоритет $value';
  }

  @override
  String get sourcesProviders => 'Типы источника';

  @override
  String get sourcesProvidersBody =>
      'Типы веб-сайтов и сервисов, для которых UpgradeAll может проверять обновления.';

  @override
  String get sourcesGenerate => 'Добавлять приложения автоматически';

  @override
  String get sourcesGenerateBody =>
      'Сканировать установленные приложения, F-Droid или GitHub и добавлять их';

  @override
  String get repositoryLocal => 'Добавлено на этом устройстве';

  @override
  String get repositoryOfficial => 'Официальный каталог приложений';

  @override
  String get repositoryAutogen => 'Сгенерировано с вашего устройства';

  @override
  String get repositoryOther => 'Другой источник';

  @override
  String get loading => 'Загрузка…';

  @override
  String get errorTitle => 'Что-то пошло не так';

  @override
  String get settingsAppearance => 'Внешний вид';

  @override
  String get themeMode => 'Тема';

  @override
  String get themeSystem => 'Следовать системе';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get dynamicColor => 'Динамический цвет';

  @override
  String get dynamicColorBody =>
      'Использовать цвета обоев (Material You), когда платформа их предоставляет';

  @override
  String get language => 'Язык';

  @override
  String get languageSystem => 'Следовать системе';

  @override
  String get settingsUpdates => 'Обновления';

  @override
  String get backgroundChecks => 'Проверка в фоновом режиме';

  @override
  String get backgroundChecksBody =>
      'Периодически проверять отслеживаемые приложения на обновления.';

  @override
  String get notifyUpdates => 'Уведомлять об обновлениях';

  @override
  String get settingsData => 'Данные и миграция';

  @override
  String get nodeIdTitle => 'ID узла этого устройства';

  @override
  String get nodeIdEdit => 'Посмотреть или изменить UUID этого устройства';

  @override
  String get nodeIdRandom => 'Создать случайный ID';

  @override
  String get nodeIdConfirm => 'Подтвердить';

  @override
  String get nodeIdInvalid =>
      'Введите корректный UUIDv4 или создайте случайный ID.';

  @override
  String get nodeIdUnavailable =>
      'Не удалось прочитать текущий ID. Чтобы заменить его, подтвердите новый ID.';

  @override
  String get nodeIdError =>
      'Не удалось выполнить операцию с ID узла. Повторите попытку.';

  @override
  String get nodeIdSaved => 'ID узла сохранён.';

  @override
  String get backupNodeIdNote =>
      'Резервные копии содержат ID узла этого устройства. Восстанавливать его необязательно.';

  @override
  String get restoreNodeId => 'Восстановить ID узла?';

  @override
  String get restoreNodeIdHelp => 'Когда нужно восстанавливать ID?';

  @override
  String get restoreNodeIdUse =>
      'Восстанавливайте ID только при замене старого устройства или его восстановлении из резервной копии.';

  @override
  String get nodeIdWarning =>
      'Не используйте один ID на двух устройствах. Это может привести к непредсказуемым сбоям в работе.';

  @override
  String get restoreBackupTitle => 'Восстановить из резервной копии?';

  @override
  String get restoreBackupAction => 'Восстановить';

  @override
  String get restoreBackupBody =>
      'Соответствующие файлы конфигурации Getter будут перезаписаны. Файлы, которых нет в резервной копии, сохранятся.';

  @override
  String restoreBackupFiles(int count) {
    return 'Файлов: $count';
  }

  @override
  String get logs => 'Журналы';

  @override
  String get logsEmpty => 'Журналов пока нет';

  @override
  String get settingsAbout => 'О приложении';

  @override
  String get aboutBody =>
      'Поддерживает ваши приложения в актуальном состоянии, как это делает магазин приложений.';

  @override
  String get previewBadge => 'Предварительный просмотр';

  @override
  String get addPackageInputLabel => 'Ссылка или название пакета приложения';

  @override
  String get addPackageInputHint =>
      'https://github.com/owner/repo · android/app/org.fdroid.fdroid';

  @override
  String addPackageDetected(String provider) {
    return 'Распознанный источник: $provider';
  }

  @override
  String get addPackageUnknown => 'Этот источник не распознан';

  @override
  String get addPackageContinue => 'Продолжить';

  @override
  String get addPackageOtherWays => 'Другие способы добавления';

  @override
  String get addScanInstalled => 'Сканировать установленные приложения';

  @override
  String get addScanInstalledBody =>
      'Сравнить приложения на этом устройстве с F-Droid и другими каталогами';

  @override
  String get addFromGithub => 'Из репозитория GitHub';

  @override
  String get addFromGithubBody => 'Отслеживать релизы owner/repo';

  @override
  String get devices => 'Устройства';

  @override
  String get devicesBody =>
      'При сохранении адреса подключение к устройству не устанавливается. При удалении адреса сопряжение сохраняется.';

  @override
  String get addDevice => 'Добавить устройство';

  @override
  String get deviceInventory => 'Сохранённый список приложений';

  @override
  String get deviceInventoryUnknown =>
      'Список приложений этого устройства ещё не сохранён.';

  @override
  String get deviceInventoryEmpty => 'Сохранённый список приложений пуст.';

  @override
  String get deviceInventoryError =>
      'Не удалось прочитать сохранённый список приложений.';

  @override
  String get deviceInventoryStale =>
      'Эта локальная копия может быть устаревшей.';

  @override
  String deviceInventoryCaptured(String time, int revision) {
    return 'Время сбора: $time · Редакция $revision';
  }

  @override
  String deviceInventoryVersions(String installed, String latest) {
    return 'Установлена: $installed · Последняя: $latest';
  }

  @override
  String deviceInventoryEffective(String version) {
    return 'Установленная версия для сравнения: $version';
  }

  @override
  String get deviceUnpair => 'Отменить сопряжение';

  @override
  String get deviceUnpairWarning =>
      'Это устройство отзовёт доступ у другого устройства и отменит подписку на его список приложений. По умолчанию сохранённые адреса будут удалены.';

  @override
  String get deviceUnpairKeepAddresses =>
      'Сохранить адреса в списке устройств, ожидающих сопряжения';

  @override
  String get deviceSubscription => 'Подписка на список приложений';

  @override
  String get deviceSubscriptionHint =>
      'Оформите подписку здесь, чтобы запросить список приложений сопряжённого устройства. На другом устройстве нужно отдельно разрешить доступ. При отмене подписки локальная копия сохранится.';

  @override
  String get deviceSubscribed => 'Подписка оформлена';

  @override
  String get deviceNotSubscribed => 'Нет подписки';

  @override
  String get deviceSubscribe => 'Подписаться';

  @override
  String get deviceUnsubscribe => 'Отписаться';

  @override
  String get deviceSubscriptionError =>
      'Не удалось подтвердить статус подписки. Снова откройте настройки подписки и проверьте статус.';

  @override
  String get devicePermissions => 'Разрешения устройства';

  @override
  String get devicePermissionsHint =>
      'Выберите, что сопряжённое устройство может делать на этом устройстве. Снимите все флажки, чтобы закрыть доступ, сохранив сопряжение.';

  @override
  String get devicePermissionsSaveError =>
      'Не удалось подтвердить изменение. Снова откройте разрешения устройства и проверьте текущие настройки.';

  @override
  String get peerReconcileTitle => 'Интервал сверки списков приложений';

  @override
  String get peerReconcileHint =>
      'Периодически сверять списки приложений, на которые вы подписаны, на подключённых устройствах. Эта настройка не инициирует подключение.';

  @override
  String get peerReconcileSeconds => 'Интервал в секундах';

  @override
  String get peerReconcileOff =>
      'Введите 0, чтобы отключить периодическую сверку. Сверка при подключении и получении уведомлений об изменениях продолжится.';

  @override
  String get peerReconcileInvalid => 'Введите целое число от 0 до 4294967295.';

  @override
  String get peerReconcileError =>
      'Не удалось подтвердить интервал. Снова откройте эту настройку и проверьте сохранённое значение.';

  @override
  String get pairingDefaults => 'Разрешения по умолчанию при сопряжении';

  @override
  String get pairingSelection => 'Проверка устройства и разрешений';

  @override
  String get pairingDefaultsHint =>
      'Выберите разрешения, которые будут отмечены по умолчанию для новых устройств. Действующие разрешения не изменятся.';

  @override
  String get pairingSelectionHint =>
      'Сверьте оба отпечатка с данными на другом устройстве. Выберите, что другое устройство может делать на этом устройстве.';

  @override
  String get pairingLocalFingerprint => 'Это устройство · SHA-256';

  @override
  String get pairingPeerFingerprint => 'Другое устройство · SHA-256';

  @override
  String get pairingScan => 'Сканировать QR-код';

  @override
  String get pairingScanMatch =>
      'Отпечаток другого устройства совпадает. Проверьте на нём и свой отпечаток.';

  @override
  String get pairingScanMismatch =>
      'Код не совпадает с отпечатком другого устройства. Если отпечатки различаются, не выполняйте сопряжение.';

  @override
  String get pairingScanUnavailable =>
      'Нет результата. Сверьте отпечатки вручную или повторите попытку.';

  @override
  String get pairingVerified =>
      'Подтверждаю, что оба отпечатка сверены на другом устройстве.';

  @override
  String get pairingInventory => 'Читать список приложений этого устройства';

  @override
  String get pairingCache => 'Кешировать общие данные';

  @override
  String get pairingForward =>
      'Пересылать данные (только для совместимости, для маршрутизации не требуется)';

  @override
  String get pairingControl => 'Запрашивать удалённое выполнение действий';

  @override
  String get pairingContinue => 'Подтвердить сопряжение';

  @override
  String get pairingLoadError =>
      'Не удалось загрузить разрешения для сопряжения.';

  @override
  String get pairingSaveError =>
      'Не удалось сохранить разрешения по умолчанию.';

  @override
  String get deviceName => 'Имя устройства';

  @override
  String get deviceAddress => 'Адрес (host:port)';

  @override
  String get devicePair => 'Создать пару';

  @override
  String get deviceSaveLater => 'Сохранить только адрес';

  @override
  String get editDevice => 'Изменить устройство';

  @override
  String get devicePending => 'Недоступно · Ожидание сопряжения';

  @override
  String get devicePaired => 'Сопряжено · Состояние подключения неизвестно';

  @override
  String get removeDeviceAddress => 'Удалить адрес и сохранить сопряжение';

  @override
  String get devicePairError =>
      'Сопряжение недоступно. Ничего не сохранено. Чтобы сохранить только адрес, выберите «Сохранить только адрес».';

  @override
  String get peerUnreachable =>
      'Не удалось связаться с устройством. Ничего не сохранено. Чтобы сохранить только адрес, выберите «Сохранить только адрес».';

  @override
  String get deviceIdentityMismatch =>
      'Идентификационные данные устройства не совпадают. Проверьте устройство и его ключ.';

  @override
  String get deviceBindingMismatch =>
      'Записи о сопряжении не совпадают. Ещё раз сверьте оба отпечатка на каждом устройстве.';

  @override
  String get deviceUnconfirmed =>
      'Сопряжение не подтверждено. Перед повторной попыткой проверьте оба устройства.';

  @override
  String get deviceInvalid => 'Проверьте имя и адрес устройства (host:port).';

  @override
  String get deviceLoadError => 'Не удалось загрузить список устройств.';

  @override
  String get deviceSaveError =>
      'Не удалось сохранить изменения настроек устройства.';

  @override
  String get deviceRpcUrl => 'Адрес устройства';

  @override
  String get localEndpoint => 'На этом устройстве';

  @override
  String get removeDevice => 'Удалить устройство';

  @override
  String get add => 'Добавить';

  @override
  String deviceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count устройства',
      many: '$count устройств',
      few: '$count устройства',
      one: '$count устройство',
    );
    return '$_temp0';
  }

  @override
  String get grantAll => 'Предоставить все';

  @override
  String get grantAllPending => 'Предоставить все ожидающие';

  @override
  String get authorizeAndUpdate => 'Авторизовать и обновить';

  @override
  String get grantConfirmTitle => 'Предоставить эти разрешения?';

  @override
  String get grantConfirmBody =>
      'Ничего не предоставлено до подтверждения. Встроенные источники не авторизованы заранее.';

  @override
  String get permissionGranted => 'Предоставлено';

  @override
  String get permissionPending => 'В ожидании';

  @override
  String revokePermission(String name) {
    return 'Отозвать $name';
  }

  @override
  String get grantBuiltinSources => 'Предоставить встроенные источники';

  @override
  String get builtinSourcesBody =>
      'GitHub и F-Droid требуют того же разрешения, что и любой другой источник. Они не являются предварительно авторизованными.';

  @override
  String get sourceRequestedPermissions => 'Запрашиваемые разрешения';

  @override
  String get sourceKindBuiltin => 'Встроенные';

  @override
  String get sourceKindExtra => 'Дополнительно';

  @override
  String get settingsConfiguration => 'Расширенные настройки и скрипты';

  @override
  String get configurationTitle => 'Расширенные настройки';

  @override
  String get configurationBody =>
      'Каналы обновлений, настройки загрузки, списки приложений и пользовательские скрипты.';

  @override
  String get configRpcUnavailableTitle => 'Настройки недоступны';

  @override
  String get configRpcUnavailableBody =>
      'Подключитесь к работающему сервису UpgradeAll, чтобы изменить настройки, управлять скриптами или синхронизировать источники.';

  @override
  String get configModeSimple => 'Простой';

  @override
  String get configModeAdvanced => 'Расширенный';

  @override
  String get configReadonly => 'Только чтение';

  @override
  String get configAdvancedCardTitle => 'Расширенное редактирование';

  @override
  String configAdvancedCardBody(String path) {
    return '$path был изменен вручную, поэтому простые элементы управления скрыты, чтобы сохранить ваши изменения.';
  }

  @override
  String get configOpenRawFile => 'Открыть в редакторе';

  @override
  String get configOpenFile => 'Открыть файл';

  @override
  String get configConflictBanner =>
      'Этот файл был изменен где-то еще. Перезагрузите его перед сохранением.';

  @override
  String get configReload => 'Перезагрузить';

  @override
  String get configSave => 'Сохранить';

  @override
  String configSaved(String path) {
    return 'Сохранено $path';
  }

  @override
  String get configRawEditorSlice2bNote =>
      'Редактор обычного текста, который предупреждает вас, если файл был изменен в другом месте.';

  @override
  String get configValidationErrors => 'Обнаружены проблемы';

  @override
  String get configMakeConfSection => 'Общие настройки обновлений';

  @override
  String get configFilesSection => 'Файлы настроек';

  @override
  String get configAcceptKeywords => 'Каналы обновлений';

  @override
  String get configFeatures => 'Дополнительные параметры';

  @override
  String get configFeatureLocked => 'Всегда включено';

  @override
  String get configMakeOpts => 'Параллельные загрузки и сборки';

  @override
  String configMakeOptsOutOfRange(String raw, int max) {
    return 'Текущее значение $raw превышает максимум ползунка $max и сохраняется без изменений, пока вы его не поменяете.';
  }

  @override
  String configMakeOptsCurrent(String raw) {
    return 'Текущее: $raw';
  }

  @override
  String get configMirrors => 'Зеркала загрузки';

  @override
  String get configAddMirror => 'Добавить URL зеркала';

  @override
  String get configProxySection => 'Прокси';

  @override
  String get configHttpProxy => 'HTTP прокси';

  @override
  String get configHttpsProxy => 'HTTPS прокси';

  @override
  String get configSaveProxy => 'Сохранить прокси';

  @override
  String get configHooksTitle => 'Пользовательские скрипты';

  @override
  String get configHooksBody =>
      'Скрипты, которые выполняются автоматически в определенные моменты, например после синхронизации исходников или установки приложения. Вы можете включать и выключать целые файлы или отдельные шаги.';

  @override
  String get configHooksExposedPhases =>
      'Моменты, когда скрипты могут выполняться';

  @override
  String get configHooksEmpty => 'Пользовательских скриптов пока нет.';

  @override
  String get configHooksFileEnabled => 'Файл включен';

  @override
  String get configHooksFileHidden => 'Выключено';

  @override
  String get configHooksMayAbort => 'Может остановить операцию';

  @override
  String get configEntriesEmpty => 'Здесь пока ничего нет.';

  @override
  String get configAddAtom => 'Добавить приложение';

  @override
  String get configAddSet => 'Добавить набор';

  @override
  String get configSetName => 'Название набора';

  @override
  String get configAtomLabel =>
      'Название пакета приложения (например, android/app/org.example)';

  @override
  String get configTags => 'Теги';

  @override
  String get configAddTag => 'Добавить тег';

  @override
  String get configTagFavorite => 'Избранное';

  @override
  String get configNotes => 'Заметки';

  @override
  String get configEditNote => 'Редактировать заметку';

  @override
  String get configNoteHint => 'Оставьте пустым, чтобы удалить заметку';

  @override
  String configEntryVersion(String version) {
    return 'Версия: $version';
  }

  @override
  String configEntryPinned(String version) {
    return 'Закреплено: $version';
  }

  @override
  String get configMaskNotice =>
      'Игнорируемые приложения пропускаются при проверке обновлений. Это отличается от закрепления версии.';

  @override
  String get configWorld => 'Отслеживаемые приложения';

  @override
  String get configWorldSets => 'Группы приложений';

  @override
  String get configWorldSetsHint =>
      'Именованные группы отслеживаемых приложений.';

  @override
  String get configRepoSync => 'Источники синхронизации';

  @override
  String get configRepoSyncRunning => 'Синхронизация источников…';

  @override
  String configRepoSyncDone(int synced, int skipped, int failed) {
    return 'Синхронизировано $synced · Пропущено $skipped · Не удалось $failed';
  }

  @override
  String get configRepoSyncPartialFailure =>
      'Не удалось синхронизировать некоторые источники';

  @override
  String get configRepoSyncSynced => 'Синхронизировано';

  @override
  String get configRepoSyncSkipped => 'Пропущено';

  @override
  String get configRepoSyncFailed => 'Сбой';

  @override
  String get configRepoSyncChanged => 'Изменено';

  @override
  String get configRepoSyncEmpty => 'Источники не были синхронизированы.';

  @override
  String configLoadFailed(String error) {
    return 'Не удалось загрузить: $error';
  }

  @override
  String get configClose => 'Закрыть';

  @override
  String get configCancel => 'Отмена';

  @override
  String get configDelete => 'Удалить';

  @override
  String configLine(int line) {
    return 'Линия $line';
  }

  @override
  String configSavedFormatted(String path) {
    return 'Сохранено и отформатировано $path';
  }

  @override
  String get configEditorUndo => 'Отменить';

  @override
  String get configEditorRedo => 'Повторить';

  @override
  String get configEditorWrap => 'Перенос по словам';

  @override
  String get configEditorComplete => 'Завершено';

  @override
  String get configEditorDocs => 'Документы';

  @override
  String get configEditorCheck => 'Проверить';

  @override
  String get configEditorFormatOnSave => 'Формат (U8)';

  @override
  String get configEditorFormatOnSaveNote =>
      'При сохранении файл автоматически упорядочивается (последовательные отступы, кавычки и окончания строк).';

  @override
  String get configEditorNoDiagnostics => 'Без проблем';

  @override
  String configEditorErrorCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ошибки',
      many: '$count ошибок',
      few: '$count ошибки',
      one: '$count ошибка',
    );
    return '$_temp0';
  }

  @override
  String configEditorWarningCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count предупреждения',
      many: '$count предупреждений',
      few: '$count предупреждения',
      one: '$count предупреждение',
    );
    return '$_temp0';
  }

  @override
  String configEditorCursorPos(int line, int column) {
    return 'Стр $line, Столб $column';
  }

  @override
  String get configEditorNoCompletions => 'Нет предложений для курсора.';

  @override
  String get configEditorNoHover => 'Нет описания для этого места.';

  @override
  String get configEditorHoverType => 'Тип';

  @override
  String get configEditorHoverDefault => 'По умолчанию';

  @override
  String get configEditorHoverInvariants => 'Правила';

  @override
  String get configEditorSyntaxLua => 'Скрипт';

  @override
  String get configEditorSyntaxIni => 'Файл настроек';

  @override
  String get configEditorSyntaxDiff => 'Изменения';

  @override
  String get configEditorSyntaxPortage => 'Список приложений';

  @override
  String get configEditorSyntaxPlain => 'Обычный текст';

  @override
  String get pending => 'В ожидании…';

  @override
  String get preparing => 'Подготовка…';

  @override
  String get verifying => 'Проверка…';

  @override
  String get paused => 'Приостановлено';

  @override
  String etaRemaining(String eta) {
    return '$eta осталось';
  }

  @override
  String get speedStalled => 'Ожидание данных…';

  @override
  String get setupSectionTitle => 'Настройка источника';

  @override
  String get setupSectionBody =>
      'Настройте встроенные и сторонние источники. Вход в систему необязателен, а сохранённые пароли остаются в защищённом хранилище на этом устройстве.';

  @override
  String get setupPrivacyNone => 'Нет аккаунта';

  @override
  String get setupPrivacyAnonymous => 'Анонимный';

  @override
  String get setupPrivacyAccount => 'Аккаунт';

  @override
  String get setupStateReady => 'Готово';

  @override
  String get setupStateUnconfigured => 'Требуется настройка';

  @override
  String get setupStateNeedsReauth => 'Требуется вход';

  @override
  String get setupStateRateLimited => 'Ограничение по скорости';

  @override
  String get setupStateNeedsRoot => 'Требуются права root';

  @override
  String get setupStateUnavailable => 'Недоступно';

  @override
  String get setupStateError => 'Ошибка';

  @override
  String setupRetryAfter(int seconds) {
    return 'Повторить через $secondsс';
  }

  @override
  String get setupRecommended => 'Рекомендуется';

  @override
  String get setupQuickStart => 'Включить без входа';

  @override
  String get setupConfigure => 'Настроить';

  @override
  String get setupSwitchMode => 'Изменить метод входа';

  @override
  String get setupReset => 'Сбросить';

  @override
  String setupResetConfirmTitle(String provider) {
    return 'Сбросить $provider?';
  }

  @override
  String get setupResetConfirmBody =>
      'Очищает сохранённые данные входа и сбрасывает этот источник.';

  @override
  String setupResetDone(String provider) {
    return '$provider сброс';
  }

  @override
  String setupQuickStartDone(String provider) {
    return '$provider готов';
  }

  @override
  String get setupThirdPartyBadge => 'Сторонний';

  @override
  String get setupEmpty => 'Сейчас нельзя настроить источники.';

  @override
  String setupLoadFailed(String error) {
    return 'Не удалось загрузить настройку источника: $error';
  }

  @override
  String setupStepRunning(String action) {
    return 'В работе $action…';
  }

  @override
  String get setupStepRun => 'Запустить';

  @override
  String get setupFieldRequired => 'Это поле обязательно.';

  @override
  String get setupFieldInvalidPattern =>
      'Значение не соответствует требуемому формату.';

  @override
  String get setupFieldHelpLink => 'Ссылка на помощь';

  @override
  String get setupCopy => 'Копировать';

  @override
  String get setupCopied => 'Скопировано';

  @override
  String get setupCopyUrl => 'Копировать URL';

  @override
  String get setupOpenWebSignIn => 'Открыть вход в систему';

  @override
  String get setupWebLoginCancelled =>
      'Вход в систему был отменён. Вы можете попробовать снова в любое время.';

  @override
  String get setupWebLoginUnavailable =>
      'Внутриприложенный WebView для входа недоступен на этом хосте. Скопируйте URL, чтобы завершить вручную, затем продолжите.';

  @override
  String get setupDeviceCodeLabel => 'Код подтверждения';

  @override
  String setupDeviceExpiresIn(int seconds) {
    return 'Истекает через $secondsс';
  }

  @override
  String setupDevicePollInterval(int seconds) {
    return 'Проверяет каждые $secondsс';
  }

  @override
  String get setupHostCapabilityOptional => 'Необязательно';

  @override
  String get setupHostCapabilityCheck => 'Проверить это устройство';

  @override
  String get setupHostCapabilityGranted => 'Доступно на этом устройстве';

  @override
  String get setupHostCapabilityMissing => 'Недоступно на этом устройстве';

  @override
  String get setupChoiceRequired => 'Выберите вариант для продолжения.';

  @override
  String get setupRetry => 'Повторить';

  @override
  String setupUseFallback(String mode) {
    return 'Переключиться на $mode';
  }

  @override
  String get setupDone => 'Готово';

  @override
  String get setupClose => 'Закрыть';

  @override
  String get setupPreferences => 'Настройки';

  @override
  String get setupCapabilities => 'Возможности';

  @override
  String get setupActiveMode => 'Текущий способ входа';

  @override
  String setupErrorCode(String code) {
    return 'Код ошибки: $code';
  }

  @override
  String get setupStoredSecretsNotice =>
      'Пароли и ключи для входа напрямую сохраняются в защищённое хранилище этого устройства и никогда не записываются в обычные файлы настроек.';

  @override
  String get setupRefresh => 'Обновить';

  @override
  String get logsEmptyBody =>
      'Здесь отображается активность при проверках обновлений, загрузках и синхронизации.';

  @override
  String get logsUnavailable =>
      'Журналы активности недоступны на этом подключении.';

  @override
  String get logsRefresh => 'Перезагрузить журналы';

  @override
  String get logsTail => 'Загрузить новые логи';

  @override
  String get logsCopy => 'Копировать логи';

  @override
  String get logsClear => 'Очистить логи';

  @override
  String get logsClearConfirmTitle => 'Очистить логи?';

  @override
  String get logsClearConfirmBody =>
      'Это удаляет все сообщения лога, хранящиеся в памяти.';

  @override
  String get logsCancel => 'Отмена';

  @override
  String logsCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count сообщения журнала',
      many: '$count сообщений журнала',
      few: '$count сообщения журнала',
      one: '$count сообщение журнала',
    );
    return 'Очищено: $_temp0';
  }

  @override
  String logsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count сообщения журнала',
      many: '$count сообщений журнала',
      few: '$count сообщения журнала',
      one: '$count сообщение журнала',
    );
    return 'Скопировано: $_temp0';
  }

  @override
  String get logsLevelAll => 'Все';

  @override
  String get logsLevelInfo => 'Информация и выше';

  @override
  String get logsLevelWarn => 'Предупреждения и ошибки';

  @override
  String get logsLevelError => 'Только ошибки';

  @override
  String get logsSearchHint => 'Фильтровать по цели, сообщению или полям';

  @override
  String logsStats(int buffered, int capacity) {
    return '$buffered из $capacity буферизованных';
  }

  @override
  String logsDropped(int count) {
    return '$count сброшено с последнего опроса';
  }

  @override
  String get logsLoadFailed => 'Не удалось загрузить логи';

  @override
  String get logsRetry => 'Повторить';

  @override
  String get logsNoMatch =>
      'Логи, соответствующие текущим фильтрам, отсутствуют';

  @override
  String get filterMagisk => 'Magisk';

  @override
  String get magiskTrackedHeader => 'Отслеживаемые модули Magisk';

  @override
  String get magiskInstalledHeader => 'Установленные модули не отслеживаются';

  @override
  String get magiskNoTracked => 'Отслеживаемые модули Magisk отсутствуют.';

  @override
  String get magiskRefresh => 'Обновить установленные модули';

  @override
  String get magiskUnavailableTitle => 'Установленные модули недоступны';

  @override
  String get magiskUnavailableBody =>
      'Установленные модули Magisk/KernelSU/APatch могут быть перечислены только на рутированном устройстве Android с менеджером модулей. Отслеживаемые модули Magisk по-прежнему отображаются выше.';

  @override
  String get magiskInstalledEmpty => 'Модули Magisk не установлены.';

  @override
  String get magiskAllInstalledTracked =>
      'Каждый установленный модуль уже отслеживается.';

  @override
  String get magiskInstalledOnDevice => 'Установлено';

  @override
  String get magiskEnabled => 'Включено';

  @override
  String get magiskDisabled => 'Выключено';

  @override
  String get magiskPendingReboot => 'Требуется перезагрузка';

  @override
  String get magiskRemoveMarked => 'Отмечено для удаления';

  @override
  String get magiskNotTracked => 'Не отслеживается';

  @override
  String get trackingOptionsTitle => 'Настройки обновлений';

  @override
  String get trackingUnavailable =>
      'Настройки обновлений недоступны на этом соединении.';

  @override
  String get trackingLoadFailed => 'Не удалось загрузить настройки обновлений';

  @override
  String get trackingNotTracked =>
      'Это приложение не отслеживается, поэтому у него нет настроек обновлений.';

  @override
  String trackingSaveFailed(String error) {
    return 'Не удалось сохранить: $error';
  }

  @override
  String get trackingPinTitle => 'Установить текущую версию вручную';

  @override
  String get trackingPinBody =>
      'Если UpgradeAll не может корректно определить установленную версию этого приложения, введите версию, которую у вас есть сейчас. UpgradeAll будет сравнивать с ней при поиске обновлений. Это не останавливает обновления.';

  @override
  String get trackingPinLabel => 'Текущая версия';

  @override
  String get trackingPinSet => 'Сохранить версию';

  @override
  String get trackingPinClear => 'Использовать обнаруженную версию';

  @override
  String get trackingPinInvalid => 'Введите версию без пробелов.';

  @override
  String get trackingEntryMissing =>
      'Не удалось найти, где отслеживается это приложение.';

  @override
  String get trackingBetaTitle => 'Включать бета-версии';

  @override
  String get trackingBetaBody =>
      'Также предлагать бета-версии этого приложения как обновления.';

  @override
  String get trackingPrereleaseTitle => 'Включать предварительные версии';

  @override
  String get trackingPrereleaseBody =>
      'Также предлагать предварительные (pre-release) версии этого приложения. Бета- и предварительные версии выбираются отдельно.';

  @override
  String get trackingMaskTitle =>
      'Игнорировать обновления для этого приложения';

  @override
  String get trackingMaskBody =>
      'Прекратить предлагать обновления для этого приложения. Вы можете снова включить это в любое время.';

  @override
  String get trackingMaskInherited =>
      'Обновления для этого приложения игнорируются из-за общего правила. Измените его в текстовом редакторе.';

  @override
  String get trackingTagsLabel => 'Теги';

  @override
  String get trackingTagsHelp => 'Разделяйте теги запятыми.';

  @override
  String get trackingNoteLabel => 'Примечание';

  @override
  String get trackingSaveTagsNotes => 'Сохранить теги и примечание';

  @override
  String get trackingOpenInEditor => 'Открыть в текстовом редакторе';

  @override
  String trackingAdvancedFile(String path) {
    return 'Настройки для $path были настроены вручную';
  }

  @override
  String get trackingAdvancedBody =>
      'Простые элементы управления скрыты для настроек, редактированных вручную. Измените их в текстовом редакторе.';

  @override
  String get discoverTitle => 'Найти приложения';

  @override
  String get discoverReload => 'Перезагрузить';

  @override
  String get discoverSearchHint => 'Искать приложения из ваших источников';

  @override
  String get discoverCategoryCoolapk => 'CoolApk';

  @override
  String get discoverTrack => 'Отслеживать';

  @override
  String get discoverUntrack => 'Прекратить отслеживание';

  @override
  String get discoverTrackedBadge => 'Отслеживаемые';

  @override
  String discoverTracked(String name) {
    return 'Сейчас отслеживаются $name';
  }

  @override
  String discoverUntracked(String name) {
    return 'Отслеживание прекращено $name';
  }

  @override
  String discoverResultCount(int visible, int total) {
    return '$visible из $total приложения';
  }

  @override
  String get discoverNoMatches => 'Приложения не найдены';

  @override
  String get discoverEmptyTitle => 'Пока нет приложений из ваших источников';

  @override
  String get discoverEmptyBody =>
      'Добавьте и синхронизируйте официальный источник приложений, чтобы просматривать его приложения.';

  @override
  String get discoverEmptyConfiguredBody =>
      'Официальный источник настроен, но приложения не найдены. Синхронизируйте его, а затем перезагрузите.';

  @override
  String get discoverUnavailableTitle => 'Невозможно просматривать источники';

  @override
  String get discoverUnavailableBody =>
      'Это соединение не может перечислить приложения из ваших источников.';

  @override
  String get discoverLoadFailed =>
      'Не удалось загрузить приложения из ваших источников';

  @override
  String get discoverOfficialTitle => 'Официальный источник приложений';

  @override
  String get discoverOfficialBody =>
      'Добавьте официальный источник приложений UpgradeAll (DUpdateSystem/UpgradeAll-rules) и синхронизируйте его.';

  @override
  String get discoverOfficialConfigured => 'Добавлено';

  @override
  String get discoverOfficialAdd => 'Добавить и синхронизировать';

  @override
  String get discoverOfficialSync => 'Синхронизация';

  @override
  String discoverOfficialAdded(String alias) {
    return 'Добавлено и синхронизировано $alias';
  }

  @override
  String discoverOfficialSynced(String alias) {
    return 'Синхронизировано $alias';
  }

  @override
  String discoverOfficialSyncFailed(String alias, String error) {
    return 'Синхронизация $alias не удалась: $error';
  }

  @override
  String get discoverRepoSynced => 'синхронизировано';

  @override
  String get discoverRepoNotSynced => 'не синхронизировано';

  @override
  String discoverRepoBranch(String branch) {
    return 'ветка $branch';
  }

  @override
  String discoverRepoBranchMismatch(String actual, String expected) {
    return 'Этот источник включен $actual, но он настроен на следование $expected. Синхронизируйте, чтобы переключить.';
  }

  @override
  String discoverRepoPackageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count приложения',
      many: '$count приложений',
      few: '$count приложения',
      one: '$count приложение',
    );
    return '$_temp0';
  }

  @override
  String discoverInvalidPackages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось прочитать $count приложения',
      many: 'Не удалось прочитать $count приложений',
      few: 'Не удалось прочитать $count приложения',
      one: 'Не удалось прочитать $count приложение',
    );
    return '$_temp0';
  }

  @override
  String get authorizePermission => 'Авторизовать';

  @override
  String get permissionNameNetwork => 'Доступ к сети';

  @override
  String permissionNameNetworkHost(String host) {
    return 'Доступ к сети для $host';
  }

  @override
  String permissionNameSource(String source) {
    return 'Использовать источник $source';
  }

  @override
  String permissionNameBridge(String bridge) {
    return 'Использование $bridge мост';
  }

  @override
  String permissionNameOther(String id) {
    return 'Разрешение $id';
  }

  @override
  String get permissionRequiredNetwork =>
      'Требуется разрешение на доступ к сети';

  @override
  String permissionRequiredNamed(String names) {
    return 'Требуется разрешение: $names';
  }

  @override
  String get permissionRequiredGeneric => 'Требуется разрешение';

  @override
  String permissionRequiredTapToAuthorize(String summary) {
    return '$summary. Нажмите Разрешить, чтобы просмотреть и предоставить доступ.';
  }

  @override
  String get permissionRequiredDetailBody =>
      'Этот пакет не может быть проверен, пока вы не предоставите недостающие разрешения. Ничего не предоставлено, пока вы не подтвердите.';

  @override
  String get authorizeAttention => 'Авторизовать';

  @override
  String get summaryNeedsIntervention => 'Требуется действие';

  @override
  String summaryNeedsAttentionBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пакета требуют внимания',
      many: '$count пакетов требуют внимания',
      few: '$count пакета требуют внимания',
      one: '$count пакет требует внимания',
    );
    return '$_temp0';
  }

  @override
  String get autogenPasteUrlQuickFill => 'Вставьте URL для быстрого заполнения';

  @override
  String get autogenSupportedSources => 'Добавить из';

  @override
  String get autogenGithubSource => 'Проект GitHub';

  @override
  String get autogenGitlabSource => 'Проект GitLab';

  @override
  String get autogenCodebergSource => 'Проект Codeberg';

  @override
  String get autogenGiteaSource => 'Проект Gitea / Forgejo';

  @override
  String get autogenGitSource => 'Репозиторий Git (теги / .zip)';

  @override
  String get autogenGitSourceBody =>
      'Отслеживать теги удалённого репозитория Git и скачивать исходный код в архиве .zip';

  @override
  String get autogenGiteaHost => 'Хост Gitea / Forgejo';

  @override
  String get autogenGitRemoteUrl => 'URL удалённого репозитория Git';

  @override
  String get autogenGitRemoteUrlHelp =>
      'Поддерживаются https://, http://, git://, ssh:// и git@host:owner/repo.git';

  @override
  String get autogenGitSourceIdOptional =>
      'ID источника для привязки ключа SSH (необязательно)';

  @override
  String get autogenGitIsolatedSshKeys =>
      'Использовать для этого источника только изолированные ключи SSH';

  @override
  String autogenForgeSourceBody(String forge) {
    return 'Отслеживать Android-приложение, опубликованное в $forge релизах';
  }

  @override
  String get autogenInstalledSourceTitle => 'Приложения на этом устройстве';

  @override
  String get autogenInstalledSourceBody =>
      'Найти установленные приложения, которые UpgradeAll может обновлять, включая приложения с F-Droid';

  @override
  String get autogenUrlLabel => 'URL проекта';

  @override
  String get autogenUrlNotMatched =>
      'Этот URL не соответствует проекту GitHub или GitLab';

  @override
  String autogenForgeFormDescription(String forge) {
    return 'Введите $forge проект и имя пакета Android его приложения.';
  }

  @override
  String get autogenPickInstalledApp => 'Выберите установленное приложение';

  @override
  String get autogenSearchInstalledApps =>
      'Искать по имени приложения или пакету';

  @override
  String get autogenIncludeSystemApps => 'Включать системные приложения';

  @override
  String get autogenNoInstalledApps =>
      'Нет доступных установленных приложений. Вы можете ввести имя пакета вручную.';

  @override
  String autogenOwnerLabel(String forge) {
    return '$forge владелец';
  }

  @override
  String autogenRepositoryLabel(String forge) {
    return '$forge репозиторий';
  }

  @override
  String get autogenCheckRepository => 'Проверить';

  @override
  String get autogenRepoChecking => 'Проверка…';

  @override
  String get autogenRepoExists => 'Репозиторий существует';

  @override
  String get autogenRepoNotFound => 'Репозиторий не найден';

  @override
  String get autogenRepoCheckNeedsInput =>
      'Сначала введите владельца и репозиторий';

  @override
  String get autogenRepoCheckFailed => 'Не удалось проверить репозиторий';

  @override
  String get autogenGitlabHost =>
      'Хост GitLab (необязательно, для самостоятельно размещённых серверов)';

  @override
  String get autogenDisplayNameOptional => 'Отображаемое имя (необязательно)';

  @override
  String get autogenPreview => 'Предварительный просмотр';

  @override
  String get autogenInputIncomplete =>
      'Введите владельца, репозиторий и имя пакета Android.';

  @override
  String autogenPreviewSummary(int candidates, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      candidates,
      locale: localeName,
      other: '$candidates приложения для добавления',
      many: '$candidates приложений для добавления',
      few: '$candidates приложения для добавления',
      one: '$candidates приложение для добавления',
      zero: 'Нет новых приложений для добавления',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: ' · $skipped не добавлено',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get backgroundLoading => 'Загрузка настроек фоновой проверки…';

  @override
  String get backgroundAndroidOnly =>
      'Периодические фоновые проверки и уведомления доступны на Android.';

  @override
  String get backgroundInterval => 'Интервал проверки';

  @override
  String backgroundEveryHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Каждые $hours часа',
      many: 'Каждые $hours часов',
      few: 'Каждые $hours часа',
      one: 'Каждый $hours час',
    );
    return '$_temp0';
  }

  @override
  String get backgroundWifiOnly => 'Только Wi-Fi';

  @override
  String get backgroundWifiOnlyBody =>
      'Запускать фоновые проверки только при подключении к сети без ограничения трафика.';

  @override
  String get backgroundChargingOnly => 'Только при зарядке';

  @override
  String get backgroundNotify => 'Уведомлять об обновлениях';

  @override
  String get backgroundNotifyBody =>
      'Показывать уведомление, когда фоновая проверка находит обновления.';

  @override
  String get backgroundNotifications => 'Уведомления';

  @override
  String get backgroundNotificationsAllowed => 'Разрешены';

  @override
  String get backgroundNotificationsBlocked => 'Заблокированы';

  @override
  String get backgroundNotificationsAllowedBody =>
      'UpgradeAll может показывать уведомления об обновлениях и загрузках.';

  @override
  String get backgroundNotificationsBlockedBody =>
      'Уведомления заблокированы. Фоновые проверки всё равно выполняются, но уведомления не отображаются.';

  @override
  String get backgroundAllow => 'Разрешить';

  @override
  String get backgroundWaiting => 'Ожидание…';

  @override
  String get backgroundRunNow => 'Проверить сейчас';

  @override
  String get backgroundRunNowBody =>
      'Запустить однократную проверку обновлений в фоновом режиме.';

  @override
  String get backgroundRunScheduled =>
      'Фоновая проверка запланирована. Результаты отображаются в виде уведомления.';

  @override
  String get backgroundRunUnavailable =>
      'Фоновые проверки недоступны на этой платформе.';

  @override
  String backgroundLastCheck(int updates, int checked) {
    String _temp0 = intl.Intl.pluralLogic(
      updates,
      locale: localeName,
      other: 'Последняя проверка: $updates обновления',
      many: 'Последняя проверка: $updates обновлений',
      few: 'Последняя проверка: $updates обновления',
      one: 'Последняя проверка: $updates обновление',
      zero: 'Последняя проверка: обновлений нет',
    );
    String _temp1 = intl.Intl.pluralLogic(
      checked,
      locale: localeName,
      other: '$checked приложениях',
      many: '$checked приложениях',
      few: '$checked приложениях',
      one: '$checked приложении',
    );
    return '$_temp0 в $_temp1';
  }

  @override
  String backgroundLastCheckFailed(String error) {
    return 'Последняя проверка завершилась неудачей: $error';
  }

  @override
  String get installMethodTitle => 'Как установить приложения';

  @override
  String get installMethodSystem => 'Системный установщик';

  @override
  String get installMethodShizuku => 'Shizuku';

  @override
  String get installMethodRoot => 'Root';

  @override
  String get installMethodSystemBody =>
      'Android просит подтвердить каждую установку.';

  @override
  String get installMethodShizukuBody =>
      'Устанавливает без нажатия подтверждения, используя приложение Shizuku. Root не требуется.';

  @override
  String get installMethodRootBody =>
      'Устанавливает тихо с использованием root-доступа.';

  @override
  String get installShizukuNotReady => 'Выбран Shizuku, но он еще не готов.';

  @override
  String installShizukuNotReadyDetail(String detail) {
    return 'Выбран Shizuku, но он еще не готов: $detail';
  }

  @override
  String get installRootNotReady =>
      'Выбран Root, но root-доступ недоступен. Установки будут неудачными до предоставления root-доступа.';

  @override
  String get installShizukuTitle => 'Shizuku';

  @override
  String get installRootTitle => 'Root-доступ';

  @override
  String get installShizukuUnavailable =>
      'Статус Shizuku недоступен на этой платформе.';

  @override
  String get installGrant => 'Предоставить';

  @override
  String get statusReady => 'Готово';

  @override
  String get statusPermissionRequired => 'Требуется разрешение';

  @override
  String get statusPermissionDenied => 'Разрешение отклонено';

  @override
  String get statusNotRunning => 'Не запущено';

  @override
  String get statusAvailableLabel => 'Доступно';

  @override
  String get statusUnavailableLabel => 'Недоступно';

  @override
  String get shizukuReady => 'Shizuku готов.';

  @override
  String get shizukuReadyRoot => 'Shizuku готов (работает с root).';

  @override
  String get shizukuPermissionDenied =>
      'Разрешение Shizuku было отклонено. Разрешите UpgradeAll в приложении Shizuku.';

  @override
  String get shizukuPermissionRequired =>
      'Shizuku запущен. Предоставьте разрешение UpgradeAll для установки через Shizuku.';

  @override
  String get shizukuNotRunning =>
      'Shizuku установлен, но не запущен. Запустите Shizuku и попробуйте снова.';

  @override
  String get shizukuNotInstalled => 'Shizuku не установлен.';

  @override
  String get installAutoDelete => 'Удалить загруженный файл после установки';

  @override
  String get installAutoDeleteBody =>
      'Удаляются только загруженные установочные файлы, сохранённые UpgradeAll в собственном кэше загрузки, и только после успешной установки.';

  @override
  String get deviceEdit => 'Редактировать устройство';

  @override
  String get deviceEditAction => 'Редактировать';

  @override
  String get deviceViewPackages => 'Просмотреть приложения';

  @override
  String get deviceAddressHelp =>
      'Введите host:port, tcp://host:port или http(s)://host:port';

  @override
  String get deviceTokenLabel => 'Пароль доступа (необязательно)';

  @override
  String get deviceTokenHelp =>
      'Необходим только если другое устройство требует пароль. Сохраняется безопасно на этом устройстве.';

  @override
  String get deviceTestConnection => 'Проверить соединение';

  @override
  String get deviceInvalidAddress =>
      'Введите действительный адрес устройства, например tcp://192.168.1.20:7420.';

  @override
  String get deviceNameRequired => 'Введите имя устройства.';

  @override
  String deviceConnectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count отслеживаемого приложения',
      many: '$count отслеживаемых приложений',
      few: '$count отслеживаемых приложения',
      one: '$count отслеживаемое приложение',
      zero: 'нет отслеживаемых приложений',
    );
    return 'Подключено: $_temp0.';
  }

  @override
  String get discoverBrowse => 'Просмотреть приложения из источников';

  @override
  String get discoverBrowseBody =>
      'Найдите приложения в добавленных вами источниках и отслеживайте их.';

  @override
  String get setupPermissionsGranted => 'Разрешения предоставлены';

  @override
  String setupPermissionsPending(int count) {
    return '$count разрешения ожидают подтверждения';
  }

  @override
  String deviceConnectedCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count отслеживаемого приложения',
      many: '$count отслеживаемых приложений',
      few: '$count отслеживаемых приложения',
      one: '$count отслеживаемое приложение',
      zero: 'нет отслеживаемых приложений',
    );
    return 'Подключено · $_temp0';
  }

  @override
  String deviceUnreachable(String reason) {
    return 'Не удалось подключиться: $reason';
  }

  @override
  String deviceUnreachableShort(String reason) {
    return 'Не удалось подключиться · $reason';
  }

  @override
  String get deviceUnknownError => 'неизвестная ошибка';

  @override
  String get deviceInvalidEndpointStatus => 'Неправильный адрес устройства.';

  @override
  String get deviceNotTested => 'Еще не тестировалось.';

  @override
  String get deviceNoPackages =>
      'На этом устройстве нет отслеживаемых приложений.';

  @override
  String get close => 'Закрыть';

  @override
  String get save => 'Сохранить';

  @override
  String get backupLocalSection => 'Резервное копирование в файл';

  @override
  String get backupLocalBody =>
      'Сохраняет ваши настройки, источники, пользовательские скрипты и отслеживаемые приложения. Пароли, ключи для входа и другие секреты хранятся в безопасном хранилище на этом устройстве и не включаются в резервные копии для вашей безопасности.';

  @override
  String get backupExport => 'Экспортировать резервную копию';

  @override
  String get backupRestoreFile => 'Восстановить из файла';

  @override
  String get backupNeedsService =>
      'Резервное копирование недоступно, так как сервис UpgradeAll не подключен.';

  @override
  String get restoreNeedsService =>
      'Восстановление недоступно, так как сервис UpgradeAll не подключен.';

  @override
  String get backupNothingToSave => 'Пока нечего сохранять.';

  @override
  String backupReadFailed(String error) {
    return 'Не удалось прочитать ваши настройки: $error';
  }

  @override
  String get backupExportCancelled => 'Экспорт отменен.';

  @override
  String get backupExportFailed => 'Экспорт не удался.';

  @override
  String backupTextTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлов',
      few: '$count файла',
      one: '$count файл',
    );
    return 'Резервная копия ($_temp0)';
  }

  @override
  String get backupTextNote =>
      'Выбор файла доступен только на Android. Скопируйте этот текст резервной копии и сохраните его в надежном месте.';

  @override
  String get backupPasteTitle => 'Вставить резервную копию';

  @override
  String get backupPasteHint =>
      'Вставьте содержимое файла резервной копии UpgradeAll';

  @override
  String get continueAction => 'Продолжить';

  @override
  String get restoreCancelled => 'Восстановление отменено.';

  @override
  String get restoreOpenFailed => 'Не удалось открыть файл резервной копии.';

  @override
  String get restoreConfirmTitle => 'Восстановить резервную копию?';

  @override
  String restoreConfirmBody(String source, int count, String created) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлов',
      few: '$count файла',
      one: '$count файл',
    );
    return '$source содержит $_temp0$created.\n\nПри восстановлении будут заменены соответствующие настройки на этом устройстве. Настройки, которых нет в резервной копии, останутся без изменений.';
  }

  @override
  String restoreCreatedAt(String date) {
    return ' (создано $date)';
  }

  @override
  String get restoreAction => 'Восстановить';

  @override
  String get restoreSourceFile => 'Резервная копия';

  @override
  String restoreSourceWebdav(String name) {
    return 'Резервная копия WebDAV $name';
  }

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлов',
      few: '$count файла',
      one: '$count файл',
    );
    return 'Восстановлено: $_temp0.';
  }

  @override
  String restorePartial(int restored, int failed, String details) {
    String _temp0 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored файла',
      many: '$restored файлов',
      few: '$restored файла',
      one: '$restored файл',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed файла',
      many: '$failed файлов',
      few: '$failed файла',
      one: '$failed файл',
    );
    return 'Восстановлено: $_temp0, не удалось восстановить: $_temp1: $details';
  }

  @override
  String get backupInvalidEmpty => 'Файл пуст.';

  @override
  String get backupInvalidTooLarge => 'Файл резервной копии слишком большой.';

  @override
  String get backupInvalidJson =>
      'Это не действительная резервная копия UpgradeAll (файл поврежден или не является резервной копией).';

  @override
  String get backupInvalidFormat =>
      'Это не действительная резервная копия UpgradeAll.';

  @override
  String get backupInvalidNotBackup =>
      'Этот файл не является резервной копией UpgradeAll.';

  @override
  String backupInvalidVersion(String version) {
    return 'Эта резервная копия была создана в более новой версии UpgradeAll (версия $version). Обновите UpgradeAll и попробуйте снова.';
  }

  @override
  String get backupInvalidNoFiles =>
      'Резервная копия не содержит список файлов.';

  @override
  String get backupInvalidBadEntry =>
      'Резервная копия содержит поврежденное содержимое.';

  @override
  String get backupInvalidEntryFields =>
      'Резервная копия содержит часть без пути или содержимого.';

  @override
  String backupInvalidPath(String path) {
    return 'Резервная копия содержит файл, который не относится к настройкам UpgradeAll: $path';
  }

  @override
  String backupInvalidDuplicate(String path) {
    return 'Резервная копия перечисляет $path дважды.';
  }

  @override
  String get backupInvalidEmptyFiles => 'Резервная копия не содержит файлов.';

  @override
  String get webdavSection => 'WebDAV (онлайн-хранилище)';

  @override
  String get webdavUnavailable =>
      'Резервное копирование WebDAV доступно только в приложении для Android.';

  @override
  String get webdavUrl => 'Адрес сервера';

  @override
  String get webdavPath => 'Папка на сервере (необязательно)';

  @override
  String get webdavFilename => 'Имя файла резервной копии';

  @override
  String get webdavUsername => 'Имя пользователя (необязательно)';

  @override
  String get webdavPassword => 'Пароль (необязательно)';

  @override
  String get webdavPasswordStored =>
      'Пароль надежно сохранен на этом устройстве. Оставьте пустым, чтобы сохранить его.';

  @override
  String get webdavPasswordNotStored =>
      'Сохранено безопасно на этом устройстве.';

  @override
  String get webdavRemovePassword => 'Удалить сохранённый пароль';

  @override
  String get webdavUpload => 'Создать резервную копию на WebDAV';

  @override
  String get webdavRestore => 'Восстановить с WebDAV';

  @override
  String get webdavList => 'Показать резервные копии';

  @override
  String get webdavSaved => 'Настройки WebDAV сохранены.';

  @override
  String get webdavPasswordRemoved => 'Сохранённый пароль WebDAV удалён.';

  @override
  String get webdavConnected => 'Подключено к серверу WebDAV.';

  @override
  String get webdavConnectFailed => 'Не удалось подключиться к серверу WebDAV.';

  @override
  String webdavUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлов',
      few: '$count файла',
      one: '$count файл',
    );
    return 'Резервная копия загружена ($_temp0).';
  }

  @override
  String get webdavUploadFailed => 'Ошибка загрузки на WebDAV.';

  @override
  String get webdavDownloadFailed =>
      'Не удалось скачать резервную копию с WebDAV.';

  @override
  String get webdavListFailed =>
      'Не удалось получить список резервных копий WebDAV.';

  @override
  String get webdavNoBackups => 'В папке WebDAV не найдено резервных копий.';

  @override
  String webdavFoundBackups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Найдено $count резервной копии. Нажмите на одну, чтобы восстановить.',
      many:
          'Найдено $count резервных копий. Нажмите на одну, чтобы восстановить.',
      few:
          'Найдено $count резервные копии. Нажмите на одну, чтобы восстановить.',
      one:
          'Найдена $count резервная копия. Нажмите на неё, чтобы восстановить.',
    );
    return '$_temp0';
  }

  @override
  String get configFileMakeConf => 'Общие настройки обновлений';

  @override
  String get configFileMakeConfBody =>
      'Обновление каналов, дополнительных опций, зеркал и прокси';

  @override
  String get configFileMakeGlobals => 'Настройки по умолчанию';

  @override
  String get configFileMakeGlobalsBody =>
      'Встроенные значения по умолчанию используются, если вы не изменяли настройки';

  @override
  String get configFileMakeDefaults => 'Настройки по умолчанию';

  @override
  String get configFileMakeDefaultsBody =>
      'Значения по умолчанию, предоставленные выбранными настройками по умолчанию';

  @override
  String get configFileEnv => 'Настройки среды';

  @override
  String get configFileEnvBody =>
      'Дополнительные настройки, передаваемые загрузкам и скриптам';

  @override
  String get configFileBashrc => 'Установить скрипты';

  @override
  String get configFileBashrcBody =>
      'Скрипты, которые выполняются во время подготовки или установки приложения';

  @override
  String get configFileEnvHook => 'Скрипты среды для каждого приложения';

  @override
  String get configFileEnvHookBody =>
      'Скрипты, которые изменяют настройки для конкретных приложений';

  @override
  String get configFilePostsync => 'Скрипты после синхронизации';

  @override
  String get configFilePostsyncBody =>
      'Скрипты, которые выполняются после синхронизации источников';

  @override
  String get configFileRepoPostsync =>
      'Скрипты после синхронизации для конкретного источника';

  @override
  String get configFileRepoPostsyncBody =>
      'Скрипты, которые источник выполняет после своей синхронизации';

  @override
  String get configFilePatch => 'Патчи';

  @override
  String get configFilePatchBody =>
      'Пользовательские изменения, применяемые к приложениям перед установкой';

  @override
  String get configFilePackageMask => 'Игнорируемые приложения';

  @override
  String get configFilePackageMaskBody =>
      'Приложения и версии, которые пропускаются при проверке обновлений';

  @override
  String get configFilePackageUnmask =>
      'Приложения, которые больше не игнорируются';

  @override
  String get configFilePackageUnmaskBody =>
      'Приложения, которым снова должны предоставляться обновления, даже если общее правило их игнорирует';

  @override
  String get configFileAcceptKeywords =>
      'Каналы обновлений для каждого приложения';

  @override
  String get configFileAcceptKeywordsBody =>
      'Какие каналы версий принимает каждое приложение, например бета-версии';

  @override
  String get configFilePackageUse => 'Параметры для каждого приложения';

  @override
  String get configFilePackageUseBody =>
      'Параметры, применяемые только к конкретным приложениям';

  @override
  String get configFilePackageEnv => 'Настройки для каждого приложения';

  @override
  String get configFilePackageEnvBody =>
      'Файлы настроек, используемые только для конкретных приложений';

  @override
  String get configFilePackageLicense => 'Лицензии для каждого приложения';

  @override
  String get configFilePackageLicenseBody =>
      'Какие лицензии принимаются для конкретных приложений';

  @override
  String get configFileMirrors => 'Зеркала загрузки';

  @override
  String get configFileMirrorsBody => 'Альтернативные серверы загрузки';

  @override
  String get configFileWorldBody =>
      'Приложения, которые UpgradeAll держит в актуальном состоянии';

  @override
  String get configFileWorldSetsBody => 'Группы отслеживаемых приложений';

  @override
  String configFileSet(String name) {
    return 'Группа приложений: $name';
  }

  @override
  String get configFileSetBody => 'Приложения в этой группе';

  @override
  String get configFileReposConf => 'Источники приложений';

  @override
  String get configFileReposConfBody => 'Откуда загружаются списки приложений';

  @override
  String get configFilePermissions => 'Разрешения источника';

  @override
  String get configFilePermissionsBody =>
      'Какие разрешения вы предоставили для источников и скриптов';

  @override
  String get configFileOther => 'Другой файл настроек';

  @override
  String get configKeywordStable => 'Стабильные релизы';

  @override
  String get configKeywordBeta => 'Бета-релизы';

  @override
  String get configKeywordPrerelease => 'Предварительные релизы';

  @override
  String get configKeywordAll => 'Все каналы';

  @override
  String get configFeatureUserpriv =>
      'Запуск сборок с ограниченными разрешениями';

  @override
  String get configFeatureTest => 'Запуск тестов приложений при сборке';

  @override
  String get configFeatureUnknownWarn => 'Предупреждать о неизвестных опциях';

  @override
  String get hookPhasePkgPretend => 'Перед проверкой установки';

  @override
  String get hookPhasePkgSetup => 'Перед подготовкой установки';

  @override
  String get hookPhasePkgNofetch => 'Если загрузка отсутствует';

  @override
  String get hookPhaseSrcUnpack => 'При распаковке';

  @override
  String get hookPhaseSrcPrepare => 'При подготовке файлов';

  @override
  String get hookPhaseSrcInstall => 'При установке файлов';

  @override
  String get hookPhasePkgPreinst => 'Непосредственно перед установкой';

  @override
  String get hookPhasePkgPostinst => 'Сразу после установки';

  @override
  String get hookPhasePostsync => 'После синхронизации источников';

  @override
  String get hookPhaseRepoPostsync => 'После синхронизации источника';

  @override
  String hookErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ошибки',
      many: '$count ошибок',
      few: '$count ошибки',
      one: '$count ошибка',
    );
    return '$_temp0';
  }

  @override
  String get diagSeverityError => 'Ошибка';

  @override
  String get diagSeverityWarning => 'Предупреждение';

  @override
  String get diagSeverityInfo => 'Информация';

  @override
  String diagPosition(int line, int column) {
    return 'Линия $line, колонка $column';
  }

  @override
  String get configMessageUnknown =>
      'UpgradeAll сообщил о проблеме с этим файлом.';

  @override
  String get cfgMsgConfigAcceptKeywordsDescription =>
      'Какие каналы выпуска принимать, такие как стабильные, бета или предварительные версии.';

  @override
  String get cfgMsgConfigAcceptLicenseDescription =>
      'Какие лицензии принимаются.';

  @override
  String get cfgMsgConfigDistdirDescription =>
      'Папка, в которой хранятся загруженные файлы.';

  @override
  String get cfgMsgConfigEmergeDefaultOptsDescription =>
      'Настройки по умолчанию, используемые при установке.';

  @override
  String get cfgMsgConfigFeaturesDescription =>
      'Дополнительные опции, которые изменяют способ выполнения установок и сборок.';

  @override
  String get cfgMsgConfigFeaturesTestDescription =>
      'Запустить тесты приложения во время сборки.';

  @override
  String get cfgMsgConfigFeaturesUnknownFeaturesWarnDescription =>
      'Предупреждать, когда опция не распознается.';

  @override
  String get cfgMsgConfigFeaturesUserprivDescription =>
      'Выполнять сборки с ограниченными правами для безопасности.';

  @override
  String get cfgMsgConfigGentooMirrorsDescription =>
      'Альтернативные серверы, используемые для загрузок.';

  @override
  String get cfgMsgConfigMakeoptsDescription =>
      'Сколько заданий может выполняться одновременно.';

  @override
  String get cfgMsgConfigNotesDescription =>
      'Личная заметка, прикрепленная к отслеживаемому приложению.';

  @override
  String get cfgMsgConfigPortageLogdirDescription =>
      'Папка, в которой хранятся журналы сборки.';

  @override
  String get cfgMsgConfigPortageTmpdirDescription =>
      'Папка, используемая для временных файлов во время сборки.';

  @override
  String get cfgMsgConfigReposConfPriorityDescription =>
      'Когда источники пересекаются, победит тот, который имеет более высокий приоритет.';

  @override
  String get cfgMsgConfigReposConfSyncHooksOnlyOnChangeDescription =>
      'Выполнять скрипты после синхронизации только тогда, когда источник действительно изменился.';

  @override
  String get cfgMsgConfigTagsDescription =>
      'Метки, которые вы прикрепляете к отслеживаемым приложениям.';

  @override
  String get cfgMsgConfigUseDescription =>
      'Дополнительные функции, которые можно включить или выключить.';

  @override
  String get cfgMsgConfigUseOrderDescription =>
      'Порядок применения настроек функций.';

  @override
  String get cfgMsgHookApiEapplyUserDescription =>
      'Применяет ваши исправления к приложению.';

  @override
  String get cfgMsgHookApiGetterBuiltinDescription =>
      'Встроенные вспомогательные функции для скриптов.';

  @override
  String get cfgMsgHookCtxAbortDescription => 'Останавливает текущую операцию.';

  @override
  String get cfgMsgHookCtxHostHttpGetDescription =>
      'Загружает контент с веб-адреса.';

  @override
  String get cfgMsgHookCtxLogDescription =>
      'Записывает сообщение в журнал активности.';

  @override
  String get cfgMsgHookCtxWorkDirDescription =>
      'Папка, в которой работает скрипт.';

  @override
  String get cfgMsgHookDisabledMarkerDescription =>
      'Помечает шаг скрипта как выключенный.';

  @override
  String get cfgMsgWorldPinVersionDescription =>
      'Версия, введенная вручную для сравнения обновлений.';

  @override
  String get cfgMsgConfigDownloadAutoRetryMaxAttemptsDescription =>
      'Сколько раз повторяется попытка неудачной загрузки.';

  @override
  String get cfgMsgConfigDownloadResumeDescription =>
      'Продолжать прерванные загрузки вместо начала заново.';

  @override
  String get cfgMsgConfigDownloadRetryBackoffMsDescription =>
      'Как долго ждать перед повторной попыткой неудачной загрузки.';

  @override
  String get cfgMsgConfigFetchcommandDescription =>
      'Пользовательская команда для загрузки файлов.';

  @override
  String get cfgMsgConfigResumecommandDescription =>
      'Пользовательская команда для продолжения прерванных загрузок.';

  @override
  String get cfgMsgConfigHttpProxyDescription =>
      'Прокси-сервер для загрузок по HTTP.';

  @override
  String get cfgMsgConfigHttpsProxyDescription =>
      'Прокси-сервер для загрузок по HTTPS.';

  @override
  String get cfgMsgConfigMirrorsDescription =>
      'Альтернативные серверы загрузки.';

  @override
  String get cfgMsgConfigPackageAcceptKeywordsDescription =>
      'Каналы релизов, принятые для конкретных приложений.';

  @override
  String get cfgMsgConfigPackageEnvDescription =>
      'Настройки, используемые для конкретных приложений.';

  @override
  String get cfgMsgConfigPackageLicenseDescription =>
      'Лицензии, принятые для конкретных приложений.';

  @override
  String get cfgMsgConfigPackageMaskDescription =>
      'Приложения и версии, которые игнорируются при проверке обновлений.';

  @override
  String get cfgMsgConfigPackageUnmaskDescription =>
      'Приложения, которые снова получают обновления.';

  @override
  String get cfgMsgConfigPackageUseDescription =>
      'Параметры для конкретных приложений.';

  @override
  String get cfgMsgConfigPermissionsDescription =>
      'Разрешения, предоставленные для источников и скриптов.';

  @override
  String get cfgMsgConfigReposConfDescription =>
      'Источники приложений, с которых UpgradeAll загружает обновления.';

  @override
  String get cfgMsgConfigReposConfAdvancedAttributesNote =>
      'Этот источник использует дополнительные настройки, которые можно редактировать только как текст.';

  @override
  String get cfgMsgConfigReposConfBooleanDescription => 'Настройка «да/нет».';

  @override
  String get cfgMsgConfigSetsDescription =>
      'Именованные группы отслеживаемых приложений.';

  @override
  String get cfgMsgConfigWorldDescription =>
      'Приложения, которые UpgradeAll поддерживает в актуальном состоянии.';

  @override
  String get cfgMsgConfigWorldSetsDescription =>
      'Группы отслеживаемых приложений.';

  @override
  String get cfgMsgConfigAdvanced => 'Этот файл был настроен вручную.';

  @override
  String get cfgMsgConfigAdvancedMember =>
      'Файл в этой папке был настроен вручную.';

  @override
  String get cfgMsgConfigAlwaysAdvancedHook =>
      'Скрипты всегда редактируются как текст.';

  @override
  String get cfgMsgConfigAlwaysAdvancedPatch =>
      'Патчи всегда редактируются как текст.';

  @override
  String get cfgMsgConfigConflict =>
      'Этот файл был изменен где-то еще. Перезагрузите его перед сохранением.';

  @override
  String get cfgMsgConfigFeatureUnknown => 'Эта опция не распознана.';

  @override
  String get cfgMsgConfigFeatureUserprivForced =>
      'Запуск сборок с ограниченными правами всегда включен.';

  @override
  String get cfgMsgConfigFeaturesUserprivLocked =>
      'Запуск сборок с ограниченными правами всегда включен.';

  @override
  String get cfgMsgConfigFormatVerificationFailed =>
      'Файл не удалось безопасно обработать, поэтому он не был изменен.';

  @override
  String get cfgMsgConfigInvalid => 'Этот параметр недействителен.';

  @override
  String get cfgMsgConfigInvalidMakeopts =>
      'Введите количество параллельных заданий, например 4.';

  @override
  String get cfgMsgConfigInvalidParams => 'Запрос недействителен.';

  @override
  String get cfgMsgConfigInvalidPath =>
      'Расположение этого файла недействительно.';

  @override
  String get cfgMsgConfigInvalidValueType =>
      'Это значение имеет неправильный тип.';

  @override
  String get cfgMsgConfigIoError => 'Файл не удалось прочитать или записать.';

  @override
  String get cfgMsgConfigLuaDisabled => 'Настройки сценария отключены.';

  @override
  String get cfgMsgConfigMakeoptsNoTruncate =>
      'Значение выше максимума ползунка сохраняется как есть.';

  @override
  String get cfgMsgConfigMissingPackageEnv =>
      'Файл настроек, используемый приложением, отсутствует.';

  @override
  String get cfgMsgConfigPackageEnvUnreadable =>
      'Не удалось прочитать файл настроек, используемый приложением.';

  @override
  String get cfgMsgConfigParseError =>
      'Файл содержит текст, который невозможно понять.';

  @override
  String get cfgMsgConfigReadonlyFile => 'Этот файл нельзя изменить.';

  @override
  String get cfgMsgConfigReadonlyVariable => 'Этот параметр нельзя изменить.';

  @override
  String get cfgMsgConfigSymlinkRejected =>
      'Ссылки на другие файлы здесь не допускаются.';

  @override
  String get cfgMsgConfigSyntaxError => 'В этом файле есть ошибка письма.';

  @override
  String get cfgMsgConfigTextStateInvalid =>
      'Этот список содержит что-то, что не удалось прочитать.';

  @override
  String get cfgMsgConfigUnexpectedAssignment =>
      'Здесь есть неожиданный параметр.';

  @override
  String get cfgMsgConfigUnexpectedExpression =>
      'Здесь есть неожиданный контент.';

  @override
  String get cfgMsgConfigUnexpectedFileKind =>
      'Этот файл не соответствует ожидаемому типу.';

  @override
  String get cfgMsgConfigUnexpectedSemicolon =>
      'Здесь неожиданно стоит точка с запятой.';

  @override
  String get cfgMsgConfigUnexpectedStatement => 'Здесь неожиданная инструкция.';

  @override
  String get cfgMsgConfigUnexpectedTarget =>
      'Этот элемент указывает на что-то неожиданное.';

  @override
  String get cfgMsgConfigUnknownReposConfAttribute =>
      'Этот исходный параметр не распознан.';

  @override
  String get cfgMsgConfigUnknownVariable => 'Этот параметр не распознан.';

  @override
  String get cfgMsgConfigUnsupportedPath => 'Этот файл не поддерживается.';

  @override
  String get diagPermissionNetwork =>
      'Для проверки обновлений этому приложению нужен доступ в интернет. Разрешите сетевой доступ для его источника.';

  @override
  String get diagPermissionGeneric =>
      'Для этого приложения требуется разрешение, которое еще не было предоставлено.';

  @override
  String get diagSourceNotFound =>
      'Источник обновлений не смог найти это приложение.';

  @override
  String get diagSourceHttpError =>
      'До источника обновлений нельзя добраться или он вернул ошибку.';

  @override
  String get diagGeneric =>
      'UpgradeAll заметил проблему при проверке этого приложения.';

  @override
  String get channelStable => 'Стабильная';

  @override
  String get channelBeta => 'Бета';

  @override
  String get channelPrerelease => 'Предварительный просмотр';

  @override
  String get severityCritical => 'Критическая';

  @override
  String get severityHigh => 'Высокая';

  @override
  String get severityMedium => 'Средняя';

  @override
  String get severityLow => 'Низкая';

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
  String get autogenTitle => 'Добавлять приложения автоматически';

  @override
  String get autogenPreviewInstalled => 'Найти приложения на этом устройстве';

  @override
  String get autogenRefreshFdroid => 'Обновить каталог F-Droid';

  @override
  String get autogenPreviewFdroid => 'Совпадение с F-Droid';

  @override
  String get autogenBridgeUnavailable =>
      'Автоматическое добавление приложений недоступно на этом соединении.';

  @override
  String get autogenWorking => 'Работаем…';

  @override
  String autogenFdroidStatus(String source, int apps, int releases) {
    return 'Список приложений F-Droid ($source): $apps приложения, $releases версии';
  }

  @override
  String autogenCacheKey(String key) {
    return 'Сохранённый каталог: $key';
  }

  @override
  String autogenScanStats(int seen, int returned, int system, int self) {
    return 'Проверено $seen приложений, сохранено $returned, пропущено $system системные приложения и сам UpgradeAll ($self)';
  }

  @override
  String get autogenCandidates => 'Можно добавить';

  @override
  String get autogenSkipped => 'Пропущено';

  @override
  String get autogenDiagnostics => 'Проблемы';

  @override
  String get autogenGithubSection => 'Генерировать из репозитория GitHub';

  @override
  String get autogenGithubOwner => 'Владелец GitHub';

  @override
  String get autogenGithubRepo => 'Репозиторий GitHub';

  @override
  String get autogenAndroidPackage => 'Имя пакета Android';

  @override
  String get autogenDisplayName => 'Отображаемое имя (необязательно)';

  @override
  String get autogenPreviewGithub =>
      'Предварительный просмотр приложения GitHub';

  @override
  String get autogenGithubIncomplete =>
      'Заполните данные владельца, репозитория и имени пакета Android.';

  @override
  String get autogenFailed => 'Не удалось добавить приложения.';

  @override
  String get autogenConfirmTitle => 'Добавить эти приложения?';

  @override
  String autogenTargetRepo(String repo) {
    return 'Сохранено в: $repo';
  }

  @override
  String get apply => 'Добавить';

  @override
  String get setupInstalledTitle => 'Настроить установленные приложения';

  @override
  String setupPreviewUnavailable(String error) {
    return 'Не удалось загрузить список установленных приложений: $error';
  }

  @override
  String setupApplyFailed(String error) {
    return 'Не удалось сохранить ваш выбор: $error';
  }

  @override
  String get setupInstalledFallback => 'Установлено на этом устройстве';

  @override
  String get setupTrackSelected => 'Отслеживать выбранные приложения';

  @override
  String get setupApplying => 'Сохраняем…';

  @override
  String get migrationTitle => 'Импорт из старой версии';

  @override
  String get migrationFailed => 'Импорт из старой версии не удался';

  @override
  String get migrationPreparing => 'Подготовка базы данных старого приложения';

  @override
  String get migrationNoDatabase => 'Данные старой версии не найдены';

  @override
  String get migrationAlreadyDone => 'Старая версия уже была импортирована';

  @override
  String migrationImported(int count) {
    return 'Импортирована устаревшая миграция $count записи';
  }

  @override
  String migrationTrackedAfter(int count) {
    return '$count отслеживаемые приложения после импорта';
  }

  @override
  String migrationMissingDefinition(String id) {
    return 'Информация о приложении не найдена для $id';
  }

  @override
  String get migrationStart => 'Начать импорт';

  @override
  String get migrationRunning => 'Импортирование…';

  @override
  String get migrationBridgeUnavailable =>
      'Импорт из старой версии недоступен на этом соединении.';

  @override
  String get migrationReady =>
      'Перенесите приложения, которые вы отслеживали в UpgradeAll 0.x.';

  @override
  String get migrationReports => 'Результаты импорта';

  @override
  String migrationReportImported(String message, int count) {
    return '$message • импортировано $count';
  }

  @override
  String migrationWarning(String message) {
    return 'Примечание: $message';
  }

  @override
  String get taskInstallAndroidOnly =>
      'Установка доступна только в приложении для Android.';

  @override
  String get taskInstalling => 'Установка…';

  @override
  String get taskChooseSaveLocation => 'Выберите место для сохранения…';

  @override
  String get taskOpening => 'Открытие…';

  @override
  String get taskMoreInstallOptions => 'Другие варианты установки';

  @override
  String get taskSaveTo => 'Сохранить в…';

  @override
  String get taskOpenWith => 'Открыть с помощью другого приложения';

  @override
  String get taskWorking => 'Работаем…';

  @override
  String get taskInstall => 'Установить';

  @override
  String get taskSaved => 'Сохранено в выбранное место.';

  @override
  String get taskModuleInstalled =>
      'Модуль установлен. Перезагрузите устройство для активации.';

  @override
  String get taskInstalled => 'Установлено успешно.';

  @override
  String get taskOpened => 'Открыто с помощью другого приложения.';

  @override
  String get taskSaveCancelled => 'Сохранение отменено.';

  @override
  String get taskInstallCancelled => 'Установка отменена.';

  @override
  String get taskSaveFailed => 'Сохранение не удалось';

  @override
  String get taskOpenFailed => 'Открытие не удалось';

  @override
  String get taskInstallFailed => 'Установка не удалась';

  @override
  String taskFailureDetail(String prefix, String detail) {
    return '$prefix: $detail';
  }

  @override
  String get show => 'Показать';

  @override
  String get hide => 'Скрыть';

  @override
  String get serverUnreachable =>
      'Не удается подключиться к серверу. Проверьте соединение и попробуйте снова.';

  @override
  String get errorDetailHidden => 'Пожалуйста, попробуйте снова.';

  @override
  String get autogenSkipDuplicate =>
      'Это приложение было указано более одного раза.';

  @override
  String get discoverInvalidReason =>
      'Информация об этом приложении не может быть прочитана.';

  @override
  String get setupCapCheckUpdates => 'Проверить обновления';

  @override
  String get setupCapDownload => 'Скачать';

  @override
  String get setupCapDownloadFree => 'Скачать бесплатные приложения';

  @override
  String get setupCapDownloadPaid => 'Скачать платные приложения';

  @override
  String get setupCapVersionHistory => 'Смотреть прошлые версии';

  @override
  String get setupCapHigherRateLimit => 'Меньше ограничений на запросы';

  @override
  String get setupCapPrivateProjects => 'Доступ к приватным проектам';

  @override
  String get setupCapInstalledVersion => 'Читать установленную версию';

  @override
  String get setupCapInstallModule => 'Установить модули';

  @override
  String get setupModeAnonymous => 'Без входа в систему';

  @override
  String get setupModeAccount => 'Вошли в аккаунт';

  @override
  String get setupModeToken => 'Ключ доступа';

  @override
  String get setupModeCookie => 'Вход через браузер';

  @override
  String get setupModeWebLogin => 'Веб-вход';

  @override
  String get setupModeDispenser => 'Общий сервис входа';

  @override
  String get setupModeRoot => 'Использует root-доступ';

  @override
  String get setupModeFallback => 'Резервный вход';

  @override
  String get setupPrefDispenserUrl => 'Адрес общего сервиса входа';

  @override
  String get autogenSourceCache => 'сохраненная копия';

  @override
  String get autogenSourceRefreshed => 'только что обновлено';

  @override
  String get autogenSourceStale => 'старая сохраненная копия';

  @override
  String get diagNotCheckedYet => 'Еще не проверено';

  @override
  String get summaryNoTrackedApps => 'Приложения еще не отслеживаются';

  @override
  String get diagnosticDetails => 'Детали';

  @override
  String get diagnosticCopyDetails => 'Скопировать детали';

  @override
  String get backupTitle => 'Резервное копирование и восстановление';

  @override
  String get backupEntryBody =>
      'Сохраните ваши настройки и отслеживаемые приложения в файл или на сервер WebDAV, или восстановите их';

  @override
  String get permissionsTitle => 'Разрешения';

  @override
  String permissionsSummaryPending(int count) {
    return '$count ожидает вашего одобрения';
  }

  @override
  String permissionsSummaryAllGranted(int count) {
    return 'Все $count разрешено';
  }

  @override
  String get permissionsSummaryNone => 'Одобрение не требуется';

  @override
  String get permissionsIntro =>
      'Источники и скрипты приложений спрашивают перед использованием сети или выполнением. Разрешайте только то, чему доверяете.';

  @override
  String get permissionsScriptsSection => 'Скрипты приложений';

  @override
  String get permissionsSourcesSection => 'Источники';

  @override
  String get permissionAllowNetworkBody =>
      'Позволяет скриптам обновления внутри приложений выходить в интернет. Без этого приложения не смогут проверять новые версии.';

  @override
  String permissionConnectHost(String host) {
    return 'Подключиться к $host';
  }

  @override
  String permissionUseSource(String name) {
    return 'Использовать источник $name';
  }

  @override
  String permissionInstallPackage(String package) {
    return 'Установить $package';
  }

  @override
  String get permissionHookPostsync => 'Выполнять скрипты после синхронизации';

  @override
  String get permissionHookRepoPostsync =>
      'Выполнять скрипты репозитория после синхронизации';

  @override
  String permissionBridge(String name) {
    return 'Использовать соединение $name';
  }

  @override
  String get permissionGrantAction => 'Разрешить';

  @override
  String get permissionsEmpty => 'Разрешения не запрашивались.';

  @override
  String devicesCount(int count) {
    return '$count устройства';
  }

  @override
  String get settingsBackgroundNotifications => 'Фоновый режим и уведомления';

  @override
  String get settingsInstallation => 'Установка';

  @override
  String backgroundSummaryEvery(String state, int hours) {
    return '$state · каждые $hours ч';
  }

  @override
  String get backgroundSummaryOn => 'Вкл';

  @override
  String get backgroundSummaryOff => 'Выкл';

  @override
  String get backgroundSummaryAndroidOnly => 'Доступно на Android';

  @override
  String get installerSystemName => 'Системный установщик';

  @override
  String get installerShizukuName => 'Shizuku';

  @override
  String get installerRootName => 'Root';

  @override
  String get permissionBannerGranted => 'Доступ к интернет разрешен';

  @override
  String get permissionBannerManage => 'Нажмите, чтобы управлять разрешениями';

  @override
  String get errorGeneric =>
      'Что-то пошло не так. Пожалуйста, попробуйте снова.';

  @override
  String errorRepositoryNotSynced(String repo) {
    return 'Репозиторий $repo еще не был синхронизирован. Синхронизируйте его через «Найти приложения», затем попробуйте снова.';
  }

  @override
  String get errorRepositoryNotSyncedUnknown =>
      'Репозиторий еще не синхронизирован. Синхронизируйте его через «Найти приложения», затем попробуйте снова.';

  @override
  String get errorRepoSyncGitUnavailable =>
      'Не удалось скачать репозиторий, так как Git недоступен на этом устройстве.';

  @override
  String get errorNetworkFailed =>
      'Не удалось подключиться к сети. Проверьте соединение и попробуйте снова.';

  @override
  String get errorGithubRateLimited =>
      'Достигнут предел запросов API GitHub. Добавьте токен GitHub в Источники или попробуйте позже.';

  @override
  String get errorSourceAuthRequired =>
      'Источник обновлений требует аутентификации. Проверьте его учетную запись или токен в Источниках.';

  @override
  String get errorInvalidProxy =>
      'Настроенный URL HTTP-прокси недействителен. Проверьте настройки прокси.';

  @override
  String get errorTlsFailed =>
      'Безопасное соединение (TLS/сертификат) не удалось. Проверьте сеть, системные часы или настройки TLS.';

  @override
  String discoverSyncFailedBanner(String alias, String error) {
    return 'Не удалось синхронизировать $alias. $error';
  }

  @override
  String get discoverSyncFailedUnknown =>
      'Синхронизация не завершилась, поэтому приложения не были загружены. Попробуйте снова.';

  @override
  String get autogenApply => 'Добавить все перечисленные приложения';

  @override
  String autogenApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено $count приложения',
      many: 'Добавлено $count приложений',
      few: 'Добавлено $count приложения',
      one: 'Добавлено $count приложение',
    );
    return '$_temp0';
  }

  @override
  String get autogenPackagesToWrite => 'Приложения для добавления:';

  @override
  String get autogenApplyAction => 'Добавить';

  @override
  String autogenSkipCovered(String repo) {
    return 'Уже предоставлено $repo. Вы можете отслеживать это приложение вместо этого.';
  }

  @override
  String get autogenSkipCoveredUnknown =>
      'Уже предоставлено другим источником. Вы можете отслеживать это приложение вместо этого.';

  @override
  String get autogenSkipOther => 'Пропущено';

  @override
  String get autogenOpenExisting => 'Открыть';

  @override
  String get autogenTrackFailed =>
      'Не удалось отследить это приложение. Попробуйте снова.';

  @override
  String get fdroidRefreshNeedsPermission =>
      'Обновление каталога F-Droid требует разрешения на использование F-Droid и подключение к f-droid.org.';

  @override
  String get autogenCandidatesTitle => 'Приложения, которые вы можете добавить';

  @override
  String get webSignInTitle => 'Войдите в UpgradeAll';

  @override
  String get webSignInBody =>
      'Введите токен доступа, установленный на этом сервере.';

  @override
  String get webSignInTokenLabel => 'Токен доступа';

  @override
  String get webSignInTokenHint => 'Вставьте токен вашего сервера';

  @override
  String get webSignInTokenRequired =>
      'Пожалуйста, введите токен доступа к серверу.';

  @override
  String get webSignInAction => 'Войти';

  @override
  String get webSignOutAction => 'Выйти';

  @override
  String get statusUnknown => 'Неизвестно';

  @override
  String get statusUnknownLine => 'Установленная версия неизвестна';

  @override
  String unknownStatusWithLatestLine(String latest) {
    return 'Последняя $latest · установленная версия неизвестна';
  }

  @override
  String get sectionStatusUnknown => 'Статус неизвестен';

  @override
  String statusUnknownSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'У $count пакета неизвестный статус',
      many: 'У $count пакетов неизвестный статус',
      few: 'У $count пакетов неизвестный статус',
      one: 'У $count пакета неизвестный статус',
    );
    return '$_temp0';
  }

  @override
  String get webStaleDataTitle => 'Показаны сохранённые данные';

  @override
  String webStaleDataBody(String error) {
    return 'Не удалось обновить с сервера. Нажмите, чтобы попробовать снова. $error';
  }

  @override
  String get webRetryAction => 'Повторить';

  @override
  String get webSignInUnauthorized =>
      'Этот токен не был принят. Проверьте токен доступа, установленный на сервере.';

  @override
  String get webSignInForbidden =>
      'Этот сервер не позволяет подключения с вашего сетевого адреса.';

  @override
  String get backupConfirmTitle => 'Восстановить резервную копию?';

  @override
  String backupConfirmBody(String source, int count, String created) {
    return '$source содержит $count файлов$created.\n\nПри восстановлении будут перезаписаны соответствующие файлы настроек на этом устройстве. Файлы, которых нет в резервной копии, останутся без изменений.';
  }

  @override
  String backupConfirmCreated(String date) {
    return ' (создано $date)';
  }

  @override
  String backupConfirmLocalRecipes(int count) {
    return 'Локальные или сгенерированные файлы пакета: $count';
  }

  @override
  String get backupConfirmScriptsWarning =>
      'Внимание: эта резервная копия включает скрипты, которые могут выполняться внутри UpgradeAll:';

  @override
  String backupConfirmPermissions(int count) {
    return 'Разрешения, предоставленные в этой резервной копии ($count):';
  }

  @override
  String get backupConfirmRestorePermissions =>
      'Также восстановить эти предоставленные разрешения';

  @override
  String get backupCancel => 'Отмена';

  @override
  String get backupRestoreAction => 'Восстановить';

  @override
  String get backupSourceDefault => 'Резервная копия';

  @override
  String backupWarningsTitle(int count) {
    return 'Примечания ($count):';
  }

  @override
  String backupRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлов',
      few: '$count файла',
      one: '$count файл',
    );
    return 'Восстановлено: $_temp0.';
  }

  @override
  String backupRestoredSkipped(int count, String skipped) {
    return 'Восстановлено $count файлы. Пропущено: $skipped.';
  }

  @override
  String backupSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлов',
      few: '$count файла',
      one: '$count файл',
    );
    return 'Резервная копия сохранена ($_temp0).';
  }

  @override
  String backupTooLarge(int limit) {
    return 'Резервная копия слишком большая для сохранения или восстановления (лимит $limit МБ).';
  }

  @override
  String get backupPermissionsNotRestored =>
      'Разрешения не были восстановлены. Ваши текущие разрешения на этом устройстве сохранены.';

  @override
  String get backupFilePermissions => 'Разрешения';

  @override
  String get backupFileSources => 'Настройки источника приложения';

  @override
  String get backupFileTrackedApps => 'Отслеживаемые приложения';

  @override
  String backupWarningItem(String file, String message) {
    return '$file: $message';
  }

  @override
  String get backupKeptCredentials =>
      'Сохранены уже сохраненные на этом устройстве учетные данные для входа.';

  @override
  String get backupRemovedCredentials =>
      'Учетные данные для входа удалены, потому что резервные копии не включают секреты. После восстановления может потребоваться ввод данных снова.';

  @override
  String get backupPossibleSecret =>
      'Этот файл может содержать секретный токен доступа. Храните резервную копию в приватном доступе и переместите токен в безопасное хранилище.';

  @override
  String get backupPortableSources =>
      'Изменено сохранённое местоположение исходного приложения, чтобы этот резервный файл можно было использовать на другом устройстве.';

  @override
  String get backupSkippedLink =>
      'Эта ссылка на другой файл или папку не была сохранена в резервной копии.';

  @override
  String get backupSkippedBinary =>
      'Этот файл не был сохранён в резервной копии, так как он не является текстовым файлом.';

  @override
  String get backupWarningUnknown =>
      'Возникла проблема с частью этой резервной копии. Проверьте свои настройки резервного копирования и восстановления.';

  @override
  String get backupUnknownDate => 'неизвестная дата';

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
      'Подтвердить непроверенную установку';

  @override
  String get taskInstallUnverifiedBody =>
      'У этого APK нет опубликованной контрольной суммы и он не был проверен через HTTPS. Продолжайте только если вы доверяете источнику.';

  @override
  String get taskInstallUnverifiedConfirm => 'Установить в любом случае';

  @override
  String get taskInstallErrorUnverifiedConfirmationRequired =>
      'Необходимо подтверждение, так как у этого APK нет контрольной суммы и он не был проверен через HTTPS.';

  @override
  String get taskInstallErrorPlanMissing =>
      'Этот загрузочный файл нельзя установить напрямую. Используйте «Открыть с помощью другого приложения» или «Сохранить в…».';

  @override
  String get taskInstallErrorSha256Mismatch =>
      'Загрузочный файл не прошёл проверку. Пожалуйста, загрузите его снова.';

  @override
  String get taskInstallErrorArtifactMissing =>
      'Загрузочный файл больше недоступен. Пожалуйста, загрузите его снова.';

  @override
  String get taskInstallErrorArtifactChanged =>
      'Загруженный файл изменился после загрузки. Пожалуйста, загрузите его снова.';

  @override
  String get taskInstallErrorTaskNotReady =>
      'Эта загрузка больше не ожидает установки.';

  @override
  String get taskInstallErrorPermissionRequired =>
      'Разрешите UpgradeAll устанавливать неизвестные приложения в настройках системы, затем попробуйте снова.';

  @override
  String get taskInstallErrorPackageMismatch =>
      'Этот APK не соответствует имени пакета отслеживаемого приложения и был заблокирован.';

  @override
  String get taskInstallErrorInvalidArtifact =>
      'Загруженный файл не является допустимым APK-пакетом.';

  @override
  String get taskInstallErrorNoHandler =>
      'На этом устройстве нет приложения, которое может открыть этот файл.';

  @override
  String get taskInstallErrorRootUnavailable =>
      'Доступ root недоступен. Выберите другой установщик в настройках.';

  @override
  String get taskInstallErrorShizukuUnavailable =>
      'Shizuku недоступен или не авторизован. Откройте Shizuku или выберите другой установщик в настройках.';

  @override
  String get taskOpenWithoutPlanTitle => 'Открыть другим приложением?';

  @override
  String get taskOpenWithoutPlanBody =>
      'UpgradeAll не может установить этот файл напрямую. Вы можете попробовать открыть его другим приложением. Продолжайте только если вы доверяете источнику.';

  @override
  String get taskOpenWithoutPlanConfirm =>
      'Открыть с помощью другого приложения';

  @override
  String get taskOpenCancelled => 'Открытие отменено.';

  @override
  String get taskInstallPermissionTitle =>
      'Разрешить UpgradeAll устанавливать приложения';

  @override
  String get taskInstallPermissionBody =>
      'Android требует вашего разрешения, прежде чем UpgradeAll сможет устанавливать приложения. Откройте настройки и включите «Разрешить из этого источника». Когда вы вернётесь, установка продолжится.';

  @override
  String get taskInstallOpenPermissionSettings => 'Открыть настройки';

  @override
  String get taskInstallPermissionStillDenied =>
      'UpgradeAll всё ещё не разрешено устанавливать приложения. Вы можете снова открыть настройки или сохранить файл.';

  @override
  String get taskInstallPermissionSettingsFailed =>
      'Не удалось открыть настройки Android. Разрешите UpgradeAll устанавливать неизвестные приложения в системных настройках, затем попробуйте снова.';

  @override
  String get setupReviewPermissions => 'Просмотреть разрешения';

  @override
  String get downloadAction => 'Скачать';

  @override
  String updateCheckReadyToDownload(String version) {
    return 'Последняя версия $version готова к загрузке';
  }

  @override
  String get updateCheckDownloadReady => 'Обновление готово к загрузке';

  @override
  String get updateCheckUpToDate => 'Уже установлена последняя версия';

  @override
  String get updateCheckNoCandidates => 'Загрузочная версия не найдена';

  @override
  String permissionsRequiredCount(int count) {
    return '$count требуются разрешения';
  }

  @override
  String get submittedTask => 'Добавлено в ваши задачи.';

  @override
  String get permissionsGranted => 'Разрешения предоставлены';

  @override
  String updateChecksFailed(int failed, int total, String detail) {
    return 'Не удалось проверить $failed из $total приложения. $detail';
  }

  @override
  String get installAvailability => 'Другие способы установки';

  @override
  String get httpTimeoutTitle => 'Время ожидания запроса истекло';

  @override
  String get httpTimeoutBody =>
      'Сколько ждать ответа от источника. Попробуйте 60 секунд при медленном соединении.';

  @override
  String get httpTimeoutUnit => 'с';

  @override
  String get httpTimeoutInvalid => 'Минимум 1';

  @override
  String httpTimeoutSeconds(int seconds) {
    return '$seconds с';
  }

  @override
  String get sourcesAccess => 'Разрешения и устройства';

  @override
  String get webdavSaveFailed => 'Не удалось сохранить настройки WebDAV.';

  @override
  String get webSignInUnreachable =>
      'Не удалось подключиться к серверу. Проверьте, что он работает, и попробуйте снова.';

  @override
  String get autogenPasteUrlBody =>
      'Заполните форму по ссылке GitHub или GitLab';

  @override
  String get addPackageUnknownBody =>
      'Проверьте ссылку или добавьте приложение другим способом ниже.';

  @override
  String get settingsNetworkTls => 'Сервер, сеть и TLS';

  @override
  String get settingsNetworkTlsBody =>
      'Порядок доверия сертификатов, пользовательские сертификаты CA и локальный RPC-сервер';

  @override
  String get networkTlsTitle => 'Сервер, сеть и TLS';

  @override
  String get tlsSectionTitle => 'TLS и сертификаты';

  @override
  String get tlsPriorityTitle => 'Порядок доверия сертификатов';

  @override
  String get tlsPriorityBody =>
      'Выберите, доверять ли сначала системным сертификатам (включая приватные CA) или встроенным корневым сертификатам.';

  @override
  String get tlsPrioritySystem => 'Система первой';

  @override
  String get tlsPriorityBuiltin => 'Встроенные первые';

  @override
  String get tlsExtraCaTitle => 'Пользовательские сертификаты CA';

  @override
  String get tlsExtraCaBody =>
      'Добавьте пути к файлам сертификатов PEM или DER, которым доверяют для HTTPS-запросов.';

  @override
  String get tlsExtraCaEmpty => 'Пользовательские сертификаты CA не настроены.';

  @override
  String get tlsExtraCaAdd => 'Добавить путь к сертификату';

  @override
  String get tlsExtraCaAddTitle => 'Добавить пользовательский сертификат CA';

  @override
  String get tlsExtraCaPathLabel => 'Путь к файлу сертификата';

  @override
  String get tlsExtraCaPathHint => 'например, /etc/ssl/certs/my-ca.pem';

  @override
  String get tlsExtraCaPathInvalid =>
      'Введите действительный путь к файлу сертификата.';

  @override
  String get tlsSaveAction => 'Сохранить настройки TLS';

  @override
  String get tlsSaved => 'Настройки TLS сохранены.';

  @override
  String get serverSectionTitle => 'Локальный сервер RPC';

  @override
  String get serverUnavailableNote =>
      'Элементы управления локальным сервером RPC доступны только при работе с локальным экземпляром getter.';

  @override
  String serverStatusRunning(String address) {
    return 'Работающий на $address';
  }

  @override
  String get serverStatusStopped => 'Остановлено';

  @override
  String get serverStartAction => 'Запустить';

  @override
  String get serverStopAction => 'Остановить';

  @override
  String get serverExposeTitle => 'Сделать доступным в локальной сети';

  @override
  String get serverExposeBody =>
      'Прослушивать все сетевые интерфейсы (0.0.0.0), а не только localhost.';

  @override
  String get serverAdvancedToggle => 'Расширенный адрес и токен';

  @override
  String get serverBindLabel => 'Привязка к адресу (необязательно)';

  @override
  String get serverBindHint => '127.0.0.1:7420 или 0.0.0.0:7420';

  @override
  String get serverBindInvalid =>
      'Введите действительный адрес host:port (например, 127.0.0.1:7420 или [::1]:7420).';

  @override
  String get serverTokenLabel => 'Общий токен аутентификации (необязательно)';

  @override
  String get serverTokenHint =>
      'Оставьте пустым, чтобы сохранить текущий токен';

  @override
  String get serverTokenConfigured => 'Общий токен аутентификации настроен.';

  @override
  String get serverTokenClear => 'Очистить токен';

  @override
  String get serverAllowlistTitle => 'Ограничить по списку разрешенных IP';

  @override
  String get serverAllowlistBody =>
      'Принимать RPC подключения только с указанных IP-адресов или диапазонов CIDR.';

  @override
  String get serverAllowlistEmpty => 'Разрешенные IP еще не добавлены.';

  @override
  String get serverAllowlistAdd => 'Добавить IP или подсеть';

  @override
  String get serverAllowlistAddTitle => 'Добавить разрешенный IP или CIDR';

  @override
  String get serverAllowlistInputLabel => 'IP-адрес или CIDR';

  @override
  String get serverAllowlistInputHint => '192.168.1.0/24 или 10.0.0.5';

  @override
  String get serverAllowlistInvalid =>
      'Введите действительный IPv4/IPv6 адрес или диапазон CIDR.';

  @override
  String get serverSaveAction => 'Сохранить настройки сервера';

  @override
  String get serverSaved => 'Настройки сервера сохранены.';

  @override
  String get serverSavedRestartNote =>
      'Настройки сервера сохранены. Перезапустите сервер, чтобы применить изменения.';

  @override
  String get backupConfirmPreferences =>
      'Включает настройки приложения (тема, язык, тайм-аут). Пароли и токены никогда не включаются.';

  @override
  String get backupReplaceModeTitle => 'Заменить существующую конфигурацию';

  @override
  String get backupReplaceModeBody =>
      'Удаляет локальные файлы конфигурации, которых нет в этой резервной копии. Оставьте отключенным для безопасного слияния.';

  @override
  String get backupReplaceConfirmTitle => 'Заменить существующую конфигурацию?';

  @override
  String get backupReplaceConfirmBody =>
      'Это удалит локальные файлы конфигурации, которых нет в резервной копии. Пароли и токены не затрагиваются. Продолжить?';

  @override
  String get backupReplaceConfirmAction => 'Заменить и восстановить';

  @override
  String backupRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $count лишнего файла.',
      many: 'Удалено $count лишних файлов.',
      few: 'Удалено $count лишних файла.',
      one: 'Удалён $count лишний файл.',
    );
    return '$_temp0';
  }

  @override
  String get backupPreferencesRestored => 'Настройки приложения восстановлены.';

  @override
  String get webdavDesktopPasswordNote =>
      'На рабочем столе пароль WebDAV хранится в памяти на эту сессию и никогда не включается в резервные копии.';

  @override
  String get backupConfirmOtherPermission => 'Другие разрешения';

  @override
  String get readyToInstall => 'Готово к установке';

  @override
  String get abiMismatchTitle => 'Неверная архитектура пакета';

  @override
  String abiMismatchAndroid(String abi, String abis) {
    return 'Этот пакет UpgradeAll не содержит библиотеку getter для архитектуры данного устройства. Архитектура устройства: $abi (поддерживается: $abis). Скачайте APK UpgradeAll для $abi, или универсальный APK.';
  }

  @override
  String abiMismatchLinux(String arch) {
    return 'Этот пакет UpgradeAll не соответствует архитектуре этого устройства, поэтому getter не может запуститься. Архитектура устройства: $arch. Скачайте UpgradeAll-$arch.AppImage.';
  }

  @override
  String get discoverAppsAction => 'Найти приложения';

  @override
  String get sourcesManagementTooltip => 'Управление источниками';

  @override
  String get libraryLastCheckedJustNow => 'Последняя проверка: только что';

  @override
  String libraryLastCheckedMinutes(int minutes) {
    return 'Последняя проверка: $minutes мин назад';
  }

  @override
  String libraryLastCheckedHours(int hours) {
    return 'Последняя проверка: $hours ч назад';
  }

  @override
  String get libraryLastCheckedNotYet => 'Ещё не проверялось';

  @override
  String libraryInProgressHeader(int count) {
    return 'Выполняется - $count';
  }

  @override
  String libraryUpdatesAvailableBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Доступно обновлений: $count',
      one: 'Доступно 1 обновление',
    );
    return '$_temp0';
  }

  @override
  String libraryUpToDateHeader(int count) {
    return 'Актуально - $count';
  }

  @override
  String libraryAllAppsHeader(int count) {
    return 'Приложения - $count';
  }

  @override
  String libraryRecentTasksHeader(int count) {
    return 'Недавние задачи - $count';
  }

  @override
  String get librarySortName => 'Сортировка: Имя';

  @override
  String get librarySortStatus => 'Сортировка: Статус';

  @override
  String get librarySortSource => 'Сортировка: Источник';

  @override
  String get discoverSearchOrPasteHint =>
      'Поиск приложений или вставка URL GitHub / GitLab / F-Droid';

  @override
  String get discoverDirectAddTitle => 'Добавить по вставленному URL или ID';

  @override
  String get discoverDirectAddAction => 'Добавить сейчас';

  @override
  String get discoverScanInstalledApps => 'Сканировать установленные';

  @override
  String get discoverStarredTitle => 'Отмеченные репозитории';

  @override
  String get discoverStarredEmpty => 'Отмеченные репозитории не найдены.';

  @override
  String get discoverStarredLoadMore => 'Загрузить ещё';

  @override
  String get discoverStarredAdded => 'Добавлено';

  @override
  String get discoverStarredAdd => 'Добавить';

  @override
  String discoverBindPatTitle(String provider) {
    return 'Привязать аккаунт $provider (PAT)';
  }

  @override
  String get discoverBindPatBody =>
      'Привяжите токен только для чтения, чтобы просматривать отмеченные репозитории и увеличить лимиты API.';

  @override
  String discoverBindPatRejectedBody(String provider) {
    return 'Сохранённый токен отклонён $provider. Привяжите новый PAT только для чтения.';
  }

  @override
  String get discoverBindPatButton => 'Привязать PAT';

  @override
  String get discoverChangePatButton => 'Обновить PAT';

  @override
  String discoverCreatePatLink(String provider) {
    return 'Создать токен только для чтения в $provider';
  }

  @override
  String get discoverPatFieldLabel => 'Персональный токен доступа (PAT)';

  @override
  String get discoverGitlabHostLabel => 'Хост GitLab (необязательно)';

  @override
  String get discoverGitlabHostHint => 'https://gitlab.com';

  @override
  String discoverPatSaved(String provider) {
    return 'Токен $provider сохранён';
  }

  @override
  String get tokenScopesCheckButton => 'Проверить права';

  @override
  String tokenScopesDialogTitle(String provider) {
    return 'Права токена $provider';
  }

  @override
  String get tokenScopesInfoTooltip => 'Показать исходные ID прав';

  @override
  String get tokenScopesRawIdsHeader => 'Исходные ID прав';

  @override
  String get tokenScopesAccountLabel => 'Аккаунт';

  @override
  String get tokenScopesTokenNameLabel => 'Имя токена';

  @override
  String get tokenScopesTokenKindLabel => 'Тип токена';

  @override
  String get tokenScopesKindFineGrained => 'Гранулярный PAT';

  @override
  String get tokenScopesKindClassic => 'Классический PAT';

  @override
  String get tokenScopesKindGitlab => 'GitLab PAT';

  @override
  String get tokenScopesRateLimitLabel => 'Лимит API';

  @override
  String tokenScopesRateLimitValue(int remaining, int limit) {
    return 'Осталось $remaining / $limit';
  }

  @override
  String get tokenScopesExpiresLabel => 'Истекает';

  @override
  String get tokenScopesStatusLabel => 'Статус';

  @override
  String get tokenScopesStatusActive => 'Активен';

  @override
  String get tokenScopesStatusRevoked => 'Отозван';

  @override
  String get tokenScopesStatusInactive => 'Неактивен';

  @override
  String get tokenScopesPermissionsHeader => 'Права';

  @override
  String get tokenScopesStarredAccessGranted =>
      'Чтение отмеченных репозиториев (проверено)';

  @override
  String get tokenScopesStarredAccessDenied =>
      'Нет доступа к отмеченным репозиториям';

  @override
  String get tokenScopesNoRawIds =>
      'Нет явных заголовков OAuth Scope (гранулярный токен)';

  @override
  String get scopeDescReadApi => 'Доступ к API только для чтения';

  @override
  String get scopeDescApi => 'Полный доступ к API (чтение/запись)';

  @override
  String get scopeDescReadUser => 'Чтение профиля пользователя';

  @override
  String get scopeDescReadRepository => 'Чтение содержимого репозитория';

  @override
  String get scopeDescReadRegistry => 'Чтение реестра контейнеров';

  @override
  String get scopeDescRepo =>
      'Полный доступ к публичным и приватным репозиториям';

  @override
  String get scopeDescPublicRepo => 'Доступ к публичным репозиториям';

  @override
  String get scopeDescReadOrg => 'Чтение данных организации';

  @override
  String get scopeDescReadPackages => 'Чтение пакетов';

  @override
  String get scopeDescStarringRead => 'Чтение отмеченных репозиториев';

  @override
  String get scopeDescPublicReadOnly => 'Только чтение публичных репозиториев';

  @override
  String get scopeDescOther => 'Другое право';

  @override
  String get sourceGroupAppStores => 'Магазины приложений';

  @override
  String get sourceGroupCodeHosting => 'Хостинг кода';

  @override
  String get copiedToClipboard => 'Скопировано в буфер обмена';

  @override
  String get checkUpdates => 'Проверить обновления';

  @override
  String get taskInstallOpenSettings => 'Открыть настройки';

  @override
  String get libraryEmptyTitle => 'Отслеживаемых приложений пока нет';

  @override
  String get unsavedChangesTitle => 'Несохранённые изменения';

  @override
  String get unsavedChangesBody => 'Сохранить изменения перед выходом?';

  @override
  String get unsavedChangesSaveAndLeave => 'Сохранить и выйти';

  @override
  String get unsavedChangesDiscardAndLeave => 'Выйти без сохранения';

  @override
  String get unsavedChangesKeepEditing => 'Продолжить редактирование';

  @override
  String get sectionUnusedDependencies => 'Unused dependencies';

  @override
  String unusedDependenciesCount(int count) {
    return 'Unused dependencies ($count)';
  }

  @override
  String get unusedDependencySubtitle =>
      'Больше не требуется ни одному приложению';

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
    return 'Будут удалены неиспользуемые зависимости ($count), которые больше не требуются ни одному установленному приложению.';
  }

  @override
  String uninstallDependencyDone(String name) {
    return 'Uninstalled $name';
  }

  @override
  String uninstallAllDone(int count) {
    return 'Удалено неиспользуемых зависимостей: $count';
  }

  @override
  String keepDependencyDone(String name) {
    return '$name сохранено как установленное вручную';
  }

  @override
  String get detailDependencies => 'Dependencies';

  @override
  String get detailRequiredBy => 'Required by';

  @override
  String get autoInstalledDependencyBadge =>
      'Автоматически установлено как зависимость';

  @override
  String get keepAsManualAction => 'Сохранить как установленное вручную';

  @override
  String get dependencyMissing => 'Not installed';

  @override
  String get dependencyConflictTitle => 'Version dependency conflict';

  @override
  String get telegramSourceTitle => 'Источник канала Telegram';

  @override
  String get telegramSourceSubtitle =>
      'Subscribe to public or joined private Telegram channels as software sources.';

  @override
  String get telegramModeMtprotoRecommended => 'Режим MTProto (Рекомендуется)';

  @override
  String get telegramModeAnonymousPublic => 'Анонимный публичный режим';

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
  String get telegramSendCodeButton => 'Отправить код';

  @override
  String get telegramLoginCodeLabel => 'Telegram login code';

  @override
  String get telegramVerifyCodeButton => 'Подтвердить код';

  @override
  String get telegramTwoFactorPasswordLabel => '2FA cloud password';

  @override
  String get telegramVerifyPasswordButton => 'Подтвердить пароль 2FA';

  @override
  String get telegramSignOutButton => 'Выйти';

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
  String get telegramUnsavedKeepEditing => 'Продолжить редактирование';

  @override
  String get telegramUnsavedDiscardAndExit => 'Сбросить и выйти';

  @override
  String sourcesPlatformGroup(String platform, int count) {
    return 'Источники для $platform ($count)';
  }

  @override
  String get sourcesAllPlatforms => 'Источники приложений';

  @override
  String get sourcesOtherPlatformRepositories =>
      'Репозитории для других платформ';

  @override
  String get discoverPlatformFilter => 'Фильтр по платформе';

  @override
  String get discoverAllPlatforms => 'Все платформы';

  @override
  String get syspkgTitle => 'Системные менеджеры пакетов';

  @override
  String get syspkgDescription =>
      'Считывает установленное ПО напрямую из локальных баз пакетов и проверяет обновления без прав администратора.';

  @override
  String get syspkgAllPlatforms => 'Все платформы';

  @override
  String get syspkgDetected => 'Обнаружен';

  @override
  String get syspkgNotDetected => 'Не обнаружен';

  @override
  String get syspkgCheckUpdates => 'Проверить обновления';

  @override
  String get syspkgSearch => 'Поиск установленных пакетов';

  @override
  String get syspkgUpdatesOnly => 'Только обновления';

  @override
  String get syspkgNoManagers =>
      'На этом устройстве не обнаружены менеджеры пакетов.';

  @override
  String get syspkgEmpty => 'Нет подходящих пакетов.';

  @override
  String get syspkgInstall => 'Установить';

  @override
  String get syspkgUpgrade => 'Обновить';

  @override
  String get syspkgPackageName => 'Имя пакета';

  @override
  String get syspkgScopeUser => 'Текущий пользователь';

  @override
  String get syspkgScopeSystem => 'Вся система';

  @override
  String get syspkgPermissionNotice =>
      'Операция начинается без прав администратора. Если доступ запрещён, система запросит авторизацию.';

  @override
  String syspkgInstallPackage(String package) {
    return 'Установить $package';
  }

  @override
  String syspkgUpgradePackage(String package) {
    return 'Обновить $package';
  }

  @override
  String syspkgSuccess(String package) {
    return 'Операция для $package завершена.';
  }

  @override
  String syspkgSuccessElevated(String package, String method) {
    return 'Операция для $package завершена с авторизацией через $method.';
  }

  @override
  String syspkgFailed(String package) {
    return 'Не удалось выполнить операцию для $package.';
  }

  @override
  String syspkgVersionUpdate(String current, String latest) {
    return '$current → $latest';
  }

  @override
  String syspkgInstalledVersion(String current) {
    return 'Установлено: $current';
  }

  @override
  String get syspkgFreeBsdPorts => 'Порты FreeBSD';

  @override
  String get platformFreeBsd => 'FreeBSD';

  @override
  String get remoteHostsTitle => 'Удалённые хосты';

  @override
  String get remoteHostsSubtitle =>
      'Проверка обновлений, зависимости, загрузка и установка на других машинах по SSH';

  @override
  String get remoteHostAdd => 'Добавить удалённый хост';

  @override
  String get remoteHostEdit => 'Изменить удалённый хост';

  @override
  String get remoteHostDelete => 'Удалить удалённый хост';

  @override
  String get remoteHostsEmpty => 'Удалённых хостов пока нет';

  @override
  String get remoteHostLabel => 'Название';

  @override
  String get remoteHostAddress => 'Хост';

  @override
  String get remoteHostPort => 'Порт';

  @override
  String get remoteHostUser => 'Имя пользователя';

  @override
  String get remoteHostCredential => 'Ключ SSH';

  @override
  String get remoteHostCredentialDefault => 'Ключи SSH и агент по умолчанию';

  @override
  String get remoteShellCommand => 'Своя команда удалённой оболочки';

  @override
  String get remoteShellCommandHint =>
      'Необязательно. Любая команда, выполняющая что-либо на удалённом хосте, например: tailscale ssh user@host';

  @override
  String get remoteHostCacheDir => 'Удалённый каталог кэша';

  @override
  String get remoteHostCacheDirHint =>
      'Необязательно. Оставьте пустым, чтобы использовать каталог кэша удалённой системы';

  @override
  String get remoteHostDataDir => 'Удалённый каталог данных getter';

  @override
  String get remoteOperation => 'Операция';

  @override
  String get remoteOpCheck => 'Проверить обновления';

  @override
  String get remoteOpDeps => 'Показать зависимости';

  @override
  String get remoteOpDepclean => 'Удалить неиспользуемые зависимости';

  @override
  String get remoteOpDownload => 'Загрузить';

  @override
  String get remoteOpInstall => 'Установить или обновить';

  @override
  String get remotePackageId => 'ID пакета';

  @override
  String get remoteCustomArgs => 'Свои аргументы getter';

  @override
  String get remoteCustomArgsHint =>
      'Необязательно. Заменяет операцию, например: app check category/package';

  @override
  String get remoteEphemeral =>
      'После выполнения удалить временный getter с удалённого хоста';

  @override
  String get remoteRun => 'Выполнить на удалённом хосте';

  @override
  String get remoteResult => 'Результат';

  @override
  String get remoteSave => 'Сохранить';

  @override
  String get remoteCancel => 'Отмена';

  @override
  String get diagDownloadIntegrityFailed =>
      'Загруженный файл не прошёл проверку целостности и был удалён. Повторите загрузку.';

  @override
  String get appimageTitle => 'AppImage';

  @override
  String get appimageDescription =>
      'Отслеживайте файлы AppImage на этом компьютере, смотрите их версию и обновляйте их заменой файла. Права администратора не нужны.';

  @override
  String get appimageAdd => 'Добавить AppImage…';

  @override
  String get appimageFileTypeLabel => 'Файлы AppImage';

  @override
  String get appimageScan => 'Сканировать снова';

  @override
  String get appimageFound => 'Найдено на этом компьютере';

  @override
  String appimageScannedFolders(String dirs) {
    return 'Проверенные папки: $dirs';
  }

  @override
  String get appimageNoFound =>
      'В этих папках не найдено новых файлов AppImage. Нажмите «Добавить AppImage…», чтобы выбрать файл в любом месте.';

  @override
  String get appimageAddFound => 'Добавить';

  @override
  String get appimageTracked => 'Отслеживаемые AppImage';

  @override
  String get appimageEmpty => 'Пока нет отслеживаемых AppImage.';

  @override
  String appimageVersion(String version) {
    return 'Версия: $version';
  }

  @override
  String get appimageUnknownVersion => 'Неизвестно';

  @override
  String appimageAdded(String name) {
    return 'Добавлено: $name.';
  }

  @override
  String get appimageBindSource => 'Выбрать источник';

  @override
  String appimageBoundTo(String source) {
    return 'Источник: $source';
  }

  @override
  String get appimageUnbound => 'Источник ещё не выбран';

  @override
  String get appimageSuggested =>
      'Заполнено по данным об обновлении, записанным в этом AppImage.';

  @override
  String get appimageSourceKind => 'Тип источника';

  @override
  String get appimageKindGitea => 'Codeberg / Gitea / Forgejo';

  @override
  String get appimageKindPackage => 'Пакет в добавленном источнике';

  @override
  String get appimageKindUrl => 'Прямая ссылка на скачивание';

  @override
  String get appimageOwner => 'Владелец';

  @override
  String get appimageRepo => 'Репозиторий';

  @override
  String get appimageApiBaseUrl => 'Базовый URL API (необязательно)';

  @override
  String get appimagePackageId => 'ID пакета';

  @override
  String get appimageRepositoryId => 'ID источника (необязательно)';

  @override
  String get appimageUrl => 'Ссылка на скачивание .AppImage';

  @override
  String get appimageInclude =>
      'Фильтр имени файла (регулярное выражение, необязательно)';

  @override
  String get appimageSave => 'Сохранить';

  @override
  String get appimageCancel => 'Отмена';

  @override
  String get appimageUnbind => 'Убрать источник';

  @override
  String get appimageCheck => 'Проверить обновления';

  @override
  String get appimageCheckAll => 'Проверить обновления всех';

  @override
  String get appimageUpdate => 'Обновить';

  @override
  String get appimageRemove => 'Не отслеживать';

  @override
  String appimageUpdateAvailable(String version) {
    return 'Доступно обновление: $version';
  }

  @override
  String get appimageUpToDate => 'Обновлений нет';

  @override
  String appimageUpdated(String version) {
    return 'Обновлено до $version.';
  }

  @override
  String get appimageNoMatchingAsset =>
      'В источнике нет .AppImage для этой архитектуры.';

  @override
  String get appimageNotWritable =>
      'Папка с этим файлом недоступна для записи, поэтому файл не был заменён.';

  @override
  String get appImageInstallTitle => 'Установить UpgradeAll?';

  @override
  String get appImageInstallBody =>
      'UpgradeAll запущен прямо из скачанного файла. Установить его для вашей учётной записи? Он будет скопирован в вашу личную папку приложений и добавлен в меню приложений, а затем сможет обновлять себя сам. Исходный файл останется на месте.';

  @override
  String get appImageInstallAction => 'Установить';

  @override
  String get appImageInstallNotNow => 'Не сейчас';

  @override
  String get appImageInstallDontAskAgain => 'Больше не спрашивать';

  @override
  String get appImageInstalledTitle => 'UpgradeAll установлен';

  @override
  String get appImageInstalledBody =>
      'UpgradeAll скопирован в вашу личную папку приложений и добавлен в меню приложений. Открыть установленную копию сейчас?';

  @override
  String get appImageInstalledLaunch => 'Открыть установленную копию';

  @override
  String get appImageInstalledLater => 'Не сейчас';

  @override
  String appImageInstallFailed(String error) {
    return 'Не удалось установить UpgradeAll: $error';
  }

  @override
  String get appImageUninstall => 'Удалить установленную копию';

  @override
  String get appImageUninstallSubtitle =>
      'Удаляет установленный AppImage, его пункт в меню приложений и значок';

  @override
  String get appImageUninstallBody =>
      'Будут удалены установленный AppImage, его пункт в меню приложений и значок. Файл, который вы скачали изначально, удалён не будет.';

  @override
  String get appImageUninstallAction => 'Удалить';

  @override
  String get appImageUninstalled => 'Установленная копия UpgradeAll удалена';

  @override
  String get appImageUpdatedRestart =>
      'UpgradeAll обновлён. Перезапустите его, чтобы использовать новую версию.';

  @override
  String get appImageUpdateNotWritable =>
      'Доступна новая версия UpgradeAll, но папка, где он находится, недоступна для записи, поэтому замена не выполнена.';

  @override
  String get appImageUpdateVerificationFailed =>
      'Скачанное обновление UpgradeAll не прошло проверку и не было установлено.';

  @override
  String get syspkgRefreshMetadata => 'Обновить индексы';

  @override
  String syspkgRefreshConfirmTitle(String manager) {
    return 'Обновить $manager';
  }

  @override
  String syspkgRefreshSuccess(String manager) {
    return 'Метаданные для $manager обновлены.';
  }

  @override
  String syspkgRefreshSuccessElevated(String manager, String method) {
    return 'Метаданные для $manager обновлены с правами через $method.';
  }

  @override
  String syspkgRefreshFailed(String manager) {
    return 'Не удалось обновить метаданные для $manager.';
  }

  @override
  String get syspkgScopeInstalled => 'Установленные';

  @override
  String get syspkgScopeAll => 'Все доступные';

  @override
  String get syspkgSearchAll => 'Поиск среди всех доступных пакетов';

  @override
  String get syspkgSearchAllPrompt =>
      'Введите ключевое слово для поиска среди всех доступных пакетов.';

  @override
  String get syspkgInstalledBadge => 'Установлено';

  @override
  String get settingsGetterDaemon => 'Фоновая служба getter';

  @override
  String get getterDaemonAutoStart => 'Автоматически запускать getter';

  @override
  String get getterDaemonAutoStartBody =>
      'Автоматически запускает фоновую службу getter, если она не запущена. Это собственная настройка getter daemon.auto_start.';

  @override
  String get webuiPort => 'Порт веб-интерфейса';

  @override
  String get webuiPortBody =>
      'Порт, который использует средство запуска веб-интерфейса UpgradeAll. По умолчанию: 6262.';

  @override
  String get webuiPortInvalid => 'Введите порт от 1 до 65535.';

  @override
  String get webuiPortUseDefault => 'По умолчанию';

  @override
  String get getterDaemonNotRunning => 'Фоновая служба getter не запущена';

  @override
  String get getterDaemonNotRunningBody =>
      'Автозапуск отключён, и демон getter не запущен.';

  @override
  String get getterDaemonStartOnce => 'Запустить один раз';

  @override
  String get getterDaemonStartHint =>
      'Вы также можете запустить getter daemon самостоятельно или поручить его менеджеру служб, например systemd или launchd.';

  @override
  String getterDaemonStartFailed(String error) {
    return 'Не удалось запустить фоновую службу getter: $error';
  }

  @override
  String get uninstallSelf => 'Удалить UpgradeAll';

  @override
  String get uninstallSelfSubtitle => 'Удаляет UpgradeAll с этого устройства';

  @override
  String get uninstallSelfTitle => 'Удалить UpgradeAll?';

  @override
  String get uninstallSelfBody =>
      'UpgradeAll будет удалён вместе с ярлыками в меню «Пуск» и на рабочем столе. Ваши данные сохранятся, если вы не решите их удалить.';

  @override
  String get uninstallSelfDeleteData => 'Также удалить мои данные';

  @override
  String get uninstallSelfKeepDataHint =>
      'Настройки, отслеживаемые приложения и скачанные файлы';

  @override
  String get uninstallSelfAction => 'Удалить';

  @override
  String uninstallSelfFailed(String error) {
    return 'Не удалось удалить UpgradeAll: $error';
  }

  @override
  String get windowsInstallTitle => 'Установить UpgradeAll?';

  @override
  String get windowsInstallBody =>
      'UpgradeAll запущен не из папки, в которую он был установлен. Установить его для вашей учётной записи? Он будет установлен в вашу личную папку программ и добавлен в меню «Пуск», после чего сможет обновляться сам. Права администратора не нужны.';

  @override
  String get windowsInstallAction => 'Установить';

  @override
  String get windowsInstallNotNow => 'Не сейчас';

  @override
  String get windowsInstallDontAskAgain => 'Больше не спрашивать';

  @override
  String get windowsInstalling => 'Скачивание установщика UpgradeAll…';

  @override
  String windowsInstallFailed(String error) {
    return 'Не удалось установить UpgradeAll: $error';
  }

  @override
  String get windowsUpdatingRestart =>
      'UpgradeAll сейчас закроется и установит обновление. После завершения обновления он откроется снова.';

  @override
  String get windowsUpdateVerificationFailed =>
      'Скачанное обновление UpgradeAll не прошло проверку и не было установлено.';

  @override
  String get discoverStoreEmpty => 'В этом магазине пока нет приложений.';

  @override
  String discoverPatSet(String provider) {
    return 'PAT для $provider задан';
  }

  @override
  String get discoverRemovePatButton => 'Удалить PAT';

  @override
  String get discoverCategoryWindowsApps => 'Приложения Windows';

  @override
  String get discoverCategoryMacosApps => 'Приложения macOS';

  @override
  String platformPackageEscalatedNotice(String method) {
    return 'Выполнено с правами системного администратора ($method).';
  }

  @override
  String get selfInstallManagedExternally =>
      'Управляется внешним менеджером пакетов; самоустановка отключена';

  @override
  String get uninstallSelfLinuxBody =>
      'UpgradeAll, его пункт меню и значок будут удалены. Ваши данные сохранятся, если вы не решите их удалить.';

  @override
  String get uninstallSelfMacBody =>
      'UpgradeAll будет перемещён в Корзину. Ваши данные сохранятся, если вы не решите их удалить.';

  @override
  String get uninstallSelfAndroidBody =>
      'Android попросит подтвердить удаление UpgradeAll.';

  @override
  String get uninstallSelfAndroidDataNote =>
      'На следующем экране вы сможете выбрать, сохранять ли данные UpgradeAll.';

  @override
  String get clearCache => 'Очистить кэш';

  @override
  String clearCacheSubtitle(String size) {
    return 'Размер кэша: $size';
  }

  @override
  String get clearCacheSubtitleUnknown =>
      'Освобождает место, занятое временными файлами';

  @override
  String clearCacheDone(String size) {
    return 'Кэш очищен. Размер кэша: $size';
  }

  @override
  String clearCacheFailed(String error) {
    return 'Не удалось очистить кэш: $error';
  }

  @override
  String get settingsTelemetry => 'Диагностика и отчёты о сбоях';

  @override
  String get settingsTelemetryBody =>
      'Отправлять данные об использовании и производительности, а также отчёты о сбоях, чтобы улучшить UpgradeAll';

  @override
  String get settingsTelemetrySaveFailed =>
      'Не удалось изменить настройку диагностики и отчётов о сбоях';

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
