// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get appTitle => 'UpgradeAll';

  @override
  String get navUpdates => 'Оновлення';

  @override
  String get navLibrary => 'Бібліотека';

  @override
  String get navTasks => 'Завдання';

  @override
  String get navSources => 'Джерела';

  @override
  String get settings => 'Налаштування';

  @override
  String get addPackage => 'Додати додаток';

  @override
  String updatesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Доступно $count оновлення',
      many: 'Доступно $count оновлень',
      few: 'Доступно $count оновлення',
      one: 'Доступне $count оновлення',
      zero: 'Усі застосунки оновлено',
    );
    return '$_temp0';
  }

  @override
  String get updateAll => 'Оновити все';

  @override
  String updateSelected(int count) {
    return 'Оновити ($count)';
  }

  @override
  String get selectPackages => 'Вибрати додатки';

  @override
  String get selectAll => 'Вибрати все';

  @override
  String get cancelSelection => 'Скасувати вибір';

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count вибрано',
      zero: 'Вибрати додатки',
    );
    return '$_temp0';
  }

  @override
  String get needsPermissions => 'Потрібні дозволи';

  @override
  String get needsPermissionsBody =>
      'Оновлення всіх пропустить ці. Позначте їх, щоб включити.';

  @override
  String permissionNew(String names) {
    return 'Нові дозволи: $names';
  }

  @override
  String get freeNetworkPermission =>
      'Доступ до інтернету для скриптів додатка';

  @override
  String get autoSelected => 'Автовибір при оновленні все';

  @override
  String get checking => 'Перевірка…';

  @override
  String get queued => 'У черзі';

  @override
  String get downloading => 'Завантаження';

  @override
  String get installing => 'Встановлення';

  @override
  String get waitingUser => 'Підтвердити встановлення';

  @override
  String get done => 'Готово';

  @override
  String get failed => 'Не вдалося';

  @override
  String get cancelled => 'Скасовано';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String progressBytes(String current, String total) {
    return '$current / $total';
  }

  @override
  String get checkForUpdates => 'Перевірити наявність оновлень';

  @override
  String get sectionAvailable => 'Доступні оновлення';

  @override
  String get sectionPinned => 'Закріплено';

  @override
  String get sectionAttention => 'Потребує уваги';

  @override
  String get sectionUpToDate => 'Актуально';

  @override
  String summaryNotInstalled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пакунка не встановлено',
      many: '$count пакунків не встановлено',
      few: '$count пакунки не встановлено',
      one: '$count пакунок не встановлено',
    );
    return '$_temp0';
  }

  @override
  String get updateStatusUnknown => 'Статус невідомий';

  @override
  String summaryUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пакунка з невідомим станом',
      many: '$count пакунків із невідомим станом',
      few: '$count пакунки з невідомим станом',
      one: '$count пакунок із невідомим станом',
    );
    return '$_temp0';
  }

  @override
  String showUpToDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Показати $count актуального пакунка',
      many: 'Показати $count актуальних пакунків',
      few: 'Показати $count актуальні пакунки',
      one: 'Показати $count актуальний пакунок',
    );
    return '$_temp0';
  }

  @override
  String get getterUnavailable =>
      'Не вдалося завантажити список ваших додатків';

  @override
  String get startupDiagnostics => 'Проблеми при запуску';

  @override
  String get setUpInstalledApps => 'Налаштувати встановлені додатки';

  @override
  String get setUpInstalledAppsBody =>
      'Виберіть встановлені додатки, щоб UpgradeAll відстежував їх';

  @override
  String get importLegacy => 'Імпортувати з UpgradeAll 0.x';

  @override
  String get importLegacyBody =>
      'Відновити відстежувані додатки та переглянути звіти про міграцію';

  @override
  String get legacyRecoveryNote =>
      'Ваша стара база даних та налаштування все ще на цьому пристрої. Перегляньте дозволи джерела, увійдіть знову та введіть пароль WebDAV. Автоматична установка та користувацькі налаштування завантаження не були перенесені.';

  @override
  String get searchPackages => 'Пошук додатків';

  @override
  String get filterAll => 'Усі';

  @override
  String get filterUpdates => 'Оновлення';

  @override
  String get filterPinned => 'Закріплено';

  @override
  String get filterNetwork => 'Мережа';

  @override
  String get filterNotInstalled => 'Не встановлено';

  @override
  String get platformFilter => 'Платформа';

  @override
  String get platformOther => 'Інше';

  @override
  String get localDevice => 'Цей пристрій';

  @override
  String get remoteDeviceOffline => 'Офлайн';

  @override
  String get libraryEmpty => 'Жоден додаток не відповідає';

  @override
  String get libraryEmptyBody => 'Спробуйте інший фільтр або додайте додаток.';

  @override
  String installedVersionLine(String installed, String latest) {
    return '$installed встановлено • $latest доступно';
  }

  @override
  String upToDateLine(String installed) {
    return '$installed встановлено • оновлено';
  }

  @override
  String noCandidatesLine(String installed) {
    return '$installed встановлено • новішої версії не знайдено';
  }

  @override
  String get notInstalledLine => 'Не встановлено';

  @override
  String get versionUnknown => 'невідомо';

  @override
  String get statusAvailable => 'Доступне оновлення';

  @override
  String get statusUpToDate => 'Актуально';

  @override
  String get statusNoCandidates => 'Новішої версії не знайдено';

  @override
  String get statusNotInstalled => 'Не встановлено';

  @override
  String pinnedTo(String version) {
    return 'Закріплено на $version';
  }

  @override
  String get installedLabel => 'Встановлено';

  @override
  String get latestLabel => 'Остання';

  @override
  String get packageIdLabel => 'Назва пакета програми';

  @override
  String get detailChangelog => 'Що нового';

  @override
  String get detailVersions => 'Версії';

  @override
  String get detailSources => 'Джерела';

  @override
  String get detailDiagnostics => 'Що перевірити';

  @override
  String get detailSecurity => 'Повідомлення про безпеку';

  @override
  String get noAdvisories =>
      'Відомості про безпеку для встановленої версії відсутні';

  @override
  String get networkAccessRequired => 'Потрібен доступ до мережі';

  @override
  String get update => 'Оновити';

  @override
  String get checkUpdate => 'Перевірити оновлення';

  @override
  String get pinVersion => 'Закріпити версію';

  @override
  String get unpinVersion => 'Відкріпити';

  @override
  String get pinDialogTitle => 'Закріпити до версії';

  @override
  String get pinDialogBody =>
      'UpgradeAll не запропонує версії новіші за ту, яку ви закріпите.';

  @override
  String noUpdateTask(String status) {
    return 'Зараз оновлення не потрібне.';
  }

  @override
  String get selectPackage => 'Виберіть програму, щоб переглянути деталі';

  @override
  String get tasksEmpty => 'Завдань немає';

  @override
  String get tasksEmptyBody =>
      'Звантаження та встановлення, розпочаті через Оновлення, будуть відображені тут.';

  @override
  String get tasksUnavailable => 'Завдання зараз недоступні';

  @override
  String get tasksActive => 'Активні';

  @override
  String get tasksFinished => 'Завершені';

  @override
  String get cancel => 'Скасувати';

  @override
  String get pause => 'Пауза';

  @override
  String get resume => 'Продовжити';

  @override
  String get retry => 'Спробувати ще раз';

  @override
  String get clearFinished => 'Очистити завершені';

  @override
  String get sourcesRepositories => 'Джерела програми';

  @override
  String get sourcesRepositoriesBody =>
      'Коли одна і та сама програма надходить з кількох джерел, перевага надається джерелу, зазначеному вище.';

  @override
  String priority(int value) {
    return 'Пріоритет $value';
  }

  @override
  String get sourcesProviders => 'Типи джерел';

  @override
  String get sourcesProvidersBody =>
      'Типи вебсайтів та сервісів, які UpgradeAll може перевіряти на наявність оновлень.';

  @override
  String get sourcesGenerate => 'Додати програми автоматично';

  @override
  String get sourcesGenerateBody =>
      'Сканувати встановлені застосунки, F-Droid або GitHub і додати їх';

  @override
  String get repositoryLocal => 'Додано на цьому пристрої';

  @override
  String get repositoryOfficial => 'Офіційний каталог додатків';

  @override
  String get repositoryAutogen => 'Згенеровано з вашого пристрою';

  @override
  String get repositoryOther => 'Інше джерело';

  @override
  String get loading => 'Завантаження…';

  @override
  String get errorTitle => 'Щось пішло не так';

  @override
  String get settingsAppearance => 'Зовнішній вигляд';

  @override
  String get themeMode => 'Тема';

  @override
  String get themeSystem => 'Слідувати системі';

  @override
  String get themeLight => 'Світла';

  @override
  String get themeDark => 'Темна';

  @override
  String get dynamicColor => 'Динамічний колір';

  @override
  String get dynamicColorBody =>
      'Використовувати кольори шпалер (Material You), якщо платформа їх надає';

  @override
  String get language => 'Мова';

  @override
  String get languageSystem => 'Слідувати системі';

  @override
  String get settingsUpdates => 'Оновлення';

  @override
  String get backgroundChecks => 'Фонові перевірки';

  @override
  String get backgroundChecksBody =>
      'Періодично перевіряти відстежувані програми на оновлення.';

  @override
  String get notifyUpdates => 'Повідомляти про оновлення';

  @override
  String get settingsData => 'Дані та міграція';

  @override
  String get nodeIdTitle => 'ID вузла цього пристрою';

  @override
  String get nodeIdEdit => 'Переглянути або змінити UUID цього пристрою';

  @override
  String get nodeIdRandom => 'Згенерувати випадковий ID';

  @override
  String get nodeIdConfirm => 'Підтвердити';

  @override
  String get nodeIdInvalid =>
      'Введіть дійсний UUIDv4 або згенеруйте випадковий ID.';

  @override
  String get nodeIdUnavailable =>
      'Не вдалося прочитати поточний ID. Щоб замінити його, підтвердьте новий ID.';

  @override
  String get nodeIdError =>
      'Не вдалося виконати операцію з ID вузла. Спробуйте ще раз.';

  @override
  String get nodeIdSaved => 'ID вузла збережено.';

  @override
  String get backupNodeIdNote =>
      'Резервні копії містять ID вузла цього пристрою. Відновлювати його не обов’язково.';

  @override
  String get restoreNodeId => 'Відновити ID вузла?';

  @override
  String get restoreNodeIdHelp => 'Коли потрібно відновлювати ID?';

  @override
  String get restoreNodeIdUse =>
      'Відновлюйте ID, лише якщо замінюєте старий пристрій або відновлюєте його з резервної копії.';

  @override
  String get nodeIdWarning =>
      'Не використовуйте однаковий ID на двох пристроях. Це може призвести до непередбачуваної роботи пристроїв.';

  @override
  String get restoreBackupTitle => 'Відновити з резервної копії?';

  @override
  String get restoreBackupAction => 'Відновити';

  @override
  String get restoreBackupBody =>
      'Відповідні файли конфігурації Getter буде перезаписано. Файли, яких немає в резервній копії, збережуться.';

  @override
  String restoreBackupFiles(int count) {
    return 'Кількість файлів: $count';
  }

  @override
  String get logs => 'Журнали';

  @override
  String get logsEmpty => 'Журналів ще немає';

  @override
  String get settingsAbout => 'Про програму';

  @override
  String get aboutBody =>
      'Підтримує ваші програми актуальними, як це робить магазин додатків.';

  @override
  String get previewBadge => 'Попередній перегляд';

  @override
  String get addPackageInputLabel => 'Посилання або назва пакета додатку';

  @override
  String get addPackageInputHint =>
      'https://github.com/owner/repo · android/app/org.fdroid.fdroid';

  @override
  String addPackageDetected(String provider) {
    return 'Визнане джерело: $provider';
  }

  @override
  String get addPackageUnknown => 'Жодне джерело цього не визнає';

  @override
  String get addPackageContinue => 'Продовжити';

  @override
  String get addPackageOtherWays => 'Інші способи додати';

  @override
  String get addScanInstalled => 'Сканувати встановлені додатки';

  @override
  String get addScanInstalledBody =>
      'Зіставити додатки на цьому пристрої з F-Droid та іншими каталогами';

  @override
  String get addFromGithub => 'З репозиторію GitHub';

  @override
  String get addFromGithubBody => 'Відстежувати випуски owner/repo';

  @override
  String get devices => 'Пристрої';

  @override
  String get devicesBody =>
      'Збереження адреси не встановлює з’єднання з пристроєм. Видалення адреси не скасовує сполучення.';

  @override
  String get addDevice => 'Додати пристрій';

  @override
  String get deviceInventory => 'Збережений список застосунків';

  @override
  String get deviceInventoryUnknown =>
      'Список застосунків цього пристрою ще не збережено.';

  @override
  String get deviceInventoryEmpty => 'Збережений список застосунків порожній.';

  @override
  String get deviceInventoryError =>
      'Не вдалося прочитати збережений список застосунків.';

  @override
  String get deviceInventoryStale => 'Ця локальна копія може бути застарілою.';

  @override
  String deviceInventoryCaptured(String time, int revision) {
    return 'Час збору: $time · Редакція $revision';
  }

  @override
  String deviceInventoryVersions(String installed, String latest) {
    return 'Установлена версія: $installed · Найновіша: $latest';
  }

  @override
  String deviceInventoryEffective(String version) {
    return 'Установлена версія для порівняння: $version';
  }

  @override
  String get deviceUnpair => 'Скасувати сполучення';

  @override
  String get deviceUnpairWarning =>
      'Цей пристрій відкличе доступ іншого пристрою та скасує підписку на його список застосунків. За замовчуванням збережені адреси буде видалено.';

  @override
  String get deviceUnpairKeepAddresses =>
      'Зберегти адреси в списку пристроїв, що очікують на сполучення';

  @override
  String get deviceSubscription => 'Підписка на список застосунків';

  @override
  String get deviceSubscriptionHint =>
      'Оформте підписку тут, щоб запитати список застосунків сполученого пристрою. На іншому пристрої потрібно окремо дозволити доступ. Після скасування підписки локальна копія збережеться.';

  @override
  String get deviceSubscribed => 'Підписку оформлено';

  @override
  String get deviceNotSubscribed => 'Немає підписки';

  @override
  String get deviceSubscribe => 'Підписатися';

  @override
  String get deviceUnsubscribe => 'Відписатися';

  @override
  String get deviceSubscriptionError =>
      'Не вдалося підтвердити стан підписки. Знову відкрийте налаштування підписки й перевірте її стан.';

  @override
  String get devicePermissions => 'Дозволи пристрою';

  @override
  String get devicePermissionsHint =>
      'Виберіть, які дії сполучений пристрій може виконувати тут. Зніміть усі прапорці, щоб закрити доступ, зберігши сполучення.';

  @override
  String get devicePermissionsSaveError =>
      'Не вдалося підтвердити зміну. Знову відкрийте дозволи пристрою й перевірте поточні налаштування.';

  @override
  String get peerReconcileTitle => 'Інтервал звіряння списків застосунків';

  @override
  String get peerReconcileHint =>
      'Періодично звіряти на підключених пристроях списки застосунків, на які ви підписалися. Це налаштування не ініціює з’єднання.';

  @override
  String get peerReconcileSeconds => 'Інтервал у секундах';

  @override
  String get peerReconcileOff =>
      'Введіть 0, щоб вимкнути періодичне звіряння. Списки й надалі звірятимуться під час підключення та після отримання сповіщень про зміни.';

  @override
  String get peerReconcileInvalid => 'Введіть ціле число від 0 до 4294967295.';

  @override
  String get peerReconcileError =>
      'Не вдалося підтвердити інтервал. Знову відкрийте це налаштування й перевірте збережене значення.';

  @override
  String get pairingDefaults => 'Типові дозволи для сполучення';

  @override
  String get pairingSelection => 'Перевірка пристрою та дозволів';

  @override
  String get pairingDefaultsHint =>
      'Виберіть, які дозволи буде попередньо позначено для нових пристроїв. Чинні дозволи не зміняться.';

  @override
  String get pairingSelectionHint =>
      'Звірте обидва відбитки з даними на іншому пристрої. Виберіть, які дії інший пристрій може виконувати тут.';

  @override
  String get pairingLocalFingerprint => 'Цей пристрій · SHA-256';

  @override
  String get pairingPeerFingerprint => 'Інший пристрій · SHA-256';

  @override
  String get pairingScan => 'Сканувати QR-код';

  @override
  String get pairingScanMatch =>
      'Відбиток іншого пристрою збігається. Звірте на ньому й свій відбиток.';

  @override
  String get pairingScanMismatch =>
      'Код не збігається з відбитком іншого пристрою. Якщо відбитки різні, не створюйте пару.';

  @override
  String get pairingScanUnavailable =>
      'Немає результату. Звірте відбитки вручну або повторіть спробу.';

  @override
  String get pairingVerified =>
      'Підтверджую, що обидва відбитки звірено на іншому пристрої.';

  @override
  String get pairingInventory => 'Читати список застосунків цього пристрою';

  @override
  String get pairingCache => 'Кешувати спільні дані';

  @override
  String get pairingForward =>
      'Пересилати дані (лише для сумісності, для маршрутизації не потрібно)';

  @override
  String get pairingControl => 'Запитувати віддалене виконання дій';

  @override
  String get pairingContinue => 'Підтвердити сполучення';

  @override
  String get pairingLoadError =>
      'Не вдалося завантажити дозволи для сполучення.';

  @override
  String get pairingSaveError => 'Не вдалося зберегти типові дозволи.';

  @override
  String get deviceName => 'Назва пристрою';

  @override
  String get deviceAddress => 'Адреса (host:port)';

  @override
  String get devicePair => 'Сполучити';

  @override
  String get deviceSaveLater => 'Зберегти лише адресу';

  @override
  String get editDevice => 'Редагувати пристрій';

  @override
  String get devicePending => 'Недоступний · Очікує на сполучення';

  @override
  String get devicePaired => 'Сполучено · Стан з’єднання невідомий';

  @override
  String get removeDeviceAddress => 'Видалити адресу й зберегти сполучення';

  @override
  String get devicePairError =>
      'Сполучення недоступне. Нічого не збережено. Щоб зберегти лише адресу, виберіть «Зберегти лише адресу».';

  @override
  String get peerUnreachable =>
      'Не вдалося зв’язатися з пристроєм. Нічого не збережено. Щоб зберегти лише адресу, виберіть «Зберегти лише адресу».';

  @override
  String get deviceIdentityMismatch =>
      'Ідентифікаційні дані пристрою не збігаються. Перевірте пристрій і його ключ.';

  @override
  String get deviceBindingMismatch =>
      'Записи про сполучення різняться. Ще раз звірте обидва відбитки на кожному пристрої.';

  @override
  String get deviceUnconfirmed =>
      'Сполучення не підтверджено. Перед повторною спробою перевірте обидва пристрої.';

  @override
  String get deviceInvalid => 'Перевірте назву й адресу пристрою (host:port).';

  @override
  String get deviceLoadError => 'Не вдалося завантажити список пристроїв.';

  @override
  String get deviceSaveError =>
      'Не вдалося зберегти зміни в налаштуваннях пристрою.';

  @override
  String get deviceRpcUrl => 'Адреса пристрою';

  @override
  String get localEndpoint => 'На цьому пристрої';

  @override
  String get removeDevice => 'Видалити пристрій';

  @override
  String get add => 'Додати';

  @override
  String deviceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пристрою',
      many: '$count пристроїв',
      few: '$count пристрої',
      one: '$count пристрій',
    );
    return '$_temp0';
  }

  @override
  String get grantAll => 'Надати всі';

  @override
  String get grantAllPending => 'Надати всі в очікуванні';

  @override
  String get authorizeAndUpdate => 'Авторизувати та оновити';

  @override
  String get grantConfirmTitle => 'Надати ці дозволи?';

  @override
  String get grantConfirmBody =>
      'Нічого не надано, поки ви не підтвердите. Вбудовані джерела не передаватимуться заздалегідь.';

  @override
  String get permissionGranted => 'Надано';

  @override
  String get permissionPending => 'В очікуванні';

  @override
  String revokePermission(String name) {
    return 'Відкликати $name';
  }

  @override
  String get grantBuiltinSources => 'Надати дозволи вбудованим джерелам';

  @override
  String get builtinSourcesBody =>
      'GitHub і F-Droid потребують такого самого надання дозволів, як і будь-яке інше джерело. Вони не попередньо авторизовані.';

  @override
  String get sourceRequestedPermissions => 'Запитані дозволи';

  @override
  String get sourceKindBuiltin => 'Вбудовані';

  @override
  String get sourceKindExtra => 'Додаткові';

  @override
  String get settingsConfiguration => 'Розширені налаштування та скрипти';

  @override
  String get configurationTitle => 'Розширені налаштування';

  @override
  String get configurationBody =>
      'Канали оновлень, налаштування завантажень, списки додатків та користувацькі скрипти.';

  @override
  String get configRpcUnavailableTitle => 'Налаштування недоступні';

  @override
  String get configRpcUnavailableBody =>
      'Підключіться до запущеної служби UpgradeAll, щоб змінювати налаштування, керувати скриптами або синхронізувати джерела.';

  @override
  String get configModeSimple => 'Прості';

  @override
  String get configModeAdvanced => 'Розширені';

  @override
  String get configReadonly => 'Тільки для читання';

  @override
  String get configAdvancedCardTitle => 'Розширене редагування';

  @override
  String configAdvancedCardBody(String path) {
    return '$path було налаштоване вручну, тому прості елементи керування приховані, щоб зберегти ваші зміни.';
  }

  @override
  String get configOpenRawFile => 'Відкрити в редакторі';

  @override
  String get configOpenFile => 'Відкрити файл';

  @override
  String get configConflictBanner =>
      'Цей файл було змінено в іншому місці. Перезавантажте його перед збереженням.';

  @override
  String get configReload => 'Перезавантажити';

  @override
  String get configSave => 'Зберегти';

  @override
  String configSaved(String path) {
    return 'Збережено $path';
  }

  @override
  String get configRawEditorSlice2bNote =>
      'Текстовий редактор, який попереджає вас, якщо файл змінено в іншому місці.';

  @override
  String get configValidationErrors => 'Виявлено проблеми';

  @override
  String get configMakeConfSection => 'Загальні налаштування оновлень';

  @override
  String get configFilesSection => 'Файли налаштувань';

  @override
  String get configAcceptKeywords => 'Канали оновлень';

  @override
  String get configFeatures => 'Додаткові опції';

  @override
  String get configFeatureLocked => 'Завжди увімкнено';

  @override
  String get configMakeOpts => 'Паралельне завантаження та збірка';

  @override
  String configMakeOptsOutOfRange(String raw, int max) {
    return 'Поточне значення $raw перевищує максимум повзунка $max і зберігається без змін, поки ви його не зміните.';
  }

  @override
  String configMakeOptsCurrent(String raw) {
    return 'Поточне: $raw';
  }

  @override
  String get configMirrors => 'Дзеркала для завантаження';

  @override
  String get configAddMirror => 'Додати URL дзеркала';

  @override
  String get configProxySection => 'Проксі';

  @override
  String get configHttpProxy => 'HTTP-проксі';

  @override
  String get configHttpsProxy => 'HTTPS-проксі';

  @override
  String get configSaveProxy => 'Зберегти проксі';

  @override
  String get configHooksTitle => 'Користувацькі скрипти';

  @override
  String get configHooksBody =>
      'Скрипти, що виконуються автоматично у певні моменти, наприклад після синхронізації джерел або встановлення додатку. Ви можете увімкнути або вимкнути цілі файли або окремі кроки.';

  @override
  String get configHooksExposedPhases =>
      'Моменти, коли скрипти можуть виконуватися';

  @override
  String get configHooksEmpty => 'Користувацьких скриптів ще немає.';

  @override
  String get configHooksFileEnabled => 'Файл увімкнено';

  @override
  String get configHooksFileHidden => 'Вимкнено';

  @override
  String get configHooksMayAbort => 'Може зупинити операцію';

  @override
  String get configEntriesEmpty => 'Тут ще нічого немає.';

  @override
  String get configAddAtom => 'Додати додаток';

  @override
  String get configAddSet => 'Додати набір';

  @override
  String get configSetName => 'Назва набору';

  @override
  String get configAtomLabel =>
      'Назва пакету додатку (наприклад, android/app/org.example)';

  @override
  String get configTags => 'Теги';

  @override
  String get configAddTag => 'Додати тег';

  @override
  String get configTagFavorite => 'Улюблене';

  @override
  String get configNotes => 'Примітки';

  @override
  String get configEditNote => 'Редагувати примітку';

  @override
  String get configNoteHint => 'Залиште порожнім, щоб видалити примітку';

  @override
  String configEntryVersion(String version) {
    return 'Версія: $version';
  }

  @override
  String configEntryPinned(String version) {
    return 'Закріплено: $version';
  }

  @override
  String get configMaskNotice =>
      'Ігноровані програми пропускаються під час перевірки оновлень. Це відмінно від закріплення версії.';

  @override
  String get configWorld => 'Відстежувані програми';

  @override
  String get configWorldSets => 'Групи програм';

  @override
  String get configWorldSetsHint => 'Названі групи відстежуваних програм.';

  @override
  String get configRepoSync => 'Джерела синхронізації';

  @override
  String get configRepoSyncRunning => 'Синхронізація джерел…';

  @override
  String configRepoSyncDone(int synced, int skipped, int failed) {
    return 'Синхронізовано $synced · Пропущено $skipped · Не вдалося $failed';
  }

  @override
  String get configRepoSyncPartialFailure =>
      'Деякі джерела не вдалося синхронізувати';

  @override
  String get configRepoSyncSynced => 'Синхронізовано';

  @override
  String get configRepoSyncSkipped => 'Пропущено';

  @override
  String get configRepoSyncFailed => 'Не вдалося';

  @override
  String get configRepoSyncChanged => 'Змінено';

  @override
  String get configRepoSyncEmpty => 'Жодне джерело не було синхронізовано.';

  @override
  String configLoadFailed(String error) {
    return 'Не вдалося завантажити: $error';
  }

  @override
  String get configClose => 'Закрити';

  @override
  String get configCancel => 'Скасувати';

  @override
  String get configDelete => 'Видалити';

  @override
  String configLine(int line) {
    return 'Лінія $line';
  }

  @override
  String configSavedFormatted(String path) {
    return 'Збережено та відформатовано $path';
  }

  @override
  String get configEditorUndo => 'Скасувати';

  @override
  String get configEditorRedo => 'Повторити';

  @override
  String get configEditorWrap => 'Перенесення рядка';

  @override
  String get configEditorComplete => 'Завершено';

  @override
  String get configEditorDocs => 'Документи';

  @override
  String get configEditorCheck => 'Перевірити';

  @override
  String get configEditorFormatOnSave => 'Формат (U8)';

  @override
  String get configEditorFormatOnSaveNote =>
      'Коли ви зберігаєте, файл автоматично приводиться до ладу (узгоджені відступи, лапки та закінчення рядків).';

  @override
  String get configEditorNoDiagnostics => 'Проблем немає';

  @override
  String configEditorErrorCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count помилки',
      many: '$count помилок',
      few: '$count помилки',
      one: '$count помилка',
    );
    return '$_temp0';
  }

  @override
  String configEditorWarningCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count попередження',
      many: '$count попереджень',
      few: '$count попередження',
      one: '$count попередження',
    );
    return '$_temp0';
  }

  @override
  String configEditorCursorPos(int line, int column) {
    return 'Ряд. $line, Ст. $column';
  }

  @override
  String get configEditorNoCompletions => 'Підказок у курсорі немає.';

  @override
  String get configEditorNoHover => 'Опису для цього місця немає.';

  @override
  String get configEditorHoverType => 'Тип';

  @override
  String get configEditorHoverDefault => 'За замовчуванням';

  @override
  String get configEditorHoverInvariants => 'Правила';

  @override
  String get configEditorSyntaxLua => 'Скрипт';

  @override
  String get configEditorSyntaxIni => 'Файл налаштувань';

  @override
  String get configEditorSyntaxDiff => 'Зміни';

  @override
  String get configEditorSyntaxPortage => 'Список додатків';

  @override
  String get configEditorSyntaxPlain => 'Звичайний текст';

  @override
  String get pending => 'Очікування…';

  @override
  String get preparing => 'Підготовка…';

  @override
  String get verifying => 'Перевірка…';

  @override
  String get paused => 'Призупинено';

  @override
  String etaRemaining(String eta) {
    return '$eta залишилось';
  }

  @override
  String get speedStalled => 'Очікування даних…';

  @override
  String get setupSectionTitle => 'Налаштування джерела';

  @override
  String get setupSectionBody =>
      'Налаштуйте вбудовані та сторонні джерела. Вхід у систему необов\'язковий, а збережені паролі залишаються у безпечному сховищі на цьому пристрої.';

  @override
  String get setupPrivacyNone => 'Немає облікового запису';

  @override
  String get setupPrivacyAnonymous => 'Анонімно';

  @override
  String get setupPrivacyAccount => 'Обліковий запис';

  @override
  String get setupStateReady => 'Готово';

  @override
  String get setupStateUnconfigured => 'Потрібне налаштування';

  @override
  String get setupStateNeedsReauth => 'Потрібен вхід';

  @override
  String get setupStateRateLimited => 'Обмежено за швидкістю';

  @override
  String get setupStateNeedsRoot => 'Потрібен root';

  @override
  String get setupStateUnavailable => 'Недоступно';

  @override
  String get setupStateError => 'Помилка';

  @override
  String setupRetryAfter(int seconds) {
    return 'Повторити через $secondsс';
  }

  @override
  String get setupRecommended => 'Рекомендовано';

  @override
  String get setupQuickStart => 'Увімкнути без входу';

  @override
  String get setupConfigure => 'Налаштувати';

  @override
  String get setupSwitchMode => 'Змінити спосіб входу';

  @override
  String get setupReset => 'Скинути';

  @override
  String setupResetConfirmTitle(String provider) {
    return 'Скинути $provider?';
  }

  @override
  String get setupResetConfirmBody =>
      'Очищає збережені дані входу та скидає це джерело.';

  @override
  String setupResetDone(String provider) {
    return '$provider скинути';
  }

  @override
  String setupQuickStartDone(String provider) {
    return '$provider готово';
  }

  @override
  String get setupThirdPartyBadge => 'Стороннє';

  @override
  String get setupEmpty => 'Немає джерел, які можна налаштувати зараз.';

  @override
  String setupLoadFailed(String error) {
    return 'Неможливо завантажити налаштування джерела: $error';
  }

  @override
  String setupStepRunning(String action) {
    return 'Виконується $action…';
  }

  @override
  String get setupStepRun => 'Запустити';

  @override
  String get setupFieldRequired => 'Це поле є обов\'язковим.';

  @override
  String get setupFieldInvalidPattern =>
      'Значення не відповідає потрібному формату.';

  @override
  String get setupFieldHelpLink => 'Посилання на довідку';

  @override
  String get setupCopy => 'Копіювати';

  @override
  String get setupCopied => 'Скопійовано';

  @override
  String get setupCopyUrl => 'Копіювати URL';

  @override
  String get setupOpenWebSignIn => 'Відкрити вхід';

  @override
  String get setupWebLoginCancelled =>
      'Вхід скасовано. Ви можете спробувати ще раз у будь-який час.';

  @override
  String get setupWebLoginUnavailable =>
      'Вхід через WebView у додатку недоступний на цьому хості. Скопіюйте URL для завершення зовні, потім продовжуйте.';

  @override
  String get setupDeviceCodeLabel => 'Код підтвердження';

  @override
  String setupDeviceExpiresIn(int seconds) {
    return 'Термін дії $secondsс';
  }

  @override
  String setupDevicePollInterval(int seconds) {
    return 'Перевірка кожні $secondsс';
  }

  @override
  String get setupHostCapabilityOptional => 'Необов’язково';

  @override
  String get setupHostCapabilityCheck => 'Перевірити цей пристрій';

  @override
  String get setupHostCapabilityGranted => 'Доступно на цьому пристрої';

  @override
  String get setupHostCapabilityMissing => 'Недоступно на цьому пристрої';

  @override
  String get setupChoiceRequired => 'Виберіть опцію, щоб продовжити.';

  @override
  String get setupRetry => 'Спробувати ще раз';

  @override
  String setupUseFallback(String mode) {
    return 'Перемкнути на $mode';
  }

  @override
  String get setupDone => 'Готово';

  @override
  String get setupClose => 'Закрити';

  @override
  String get setupPreferences => 'Налаштування';

  @override
  String get setupCapabilities => 'Можливості';

  @override
  String get setupActiveMode => 'Поточний метод входу';

  @override
  String setupErrorCode(String code) {
    return 'Код помилки: $code';
  }

  @override
  String get setupStoredSecretsNotice =>
      'Паролі та ключі входу зберігаються безпосередньо у безпечному сховищі цього пристрою і ніколи не записуються у прості файли налаштувань.';

  @override
  String get setupRefresh => 'Оновити';

  @override
  String get logsEmptyBody =>
      'Активність оновлень, завантажень та синхронізацій відображається тут.';

  @override
  String get logsUnavailable =>
      'Журнали активності недоступні на цьому з’єднанні.';

  @override
  String get logsRefresh => 'Перезавантажити журнали';

  @override
  String get logsTail => 'Завантажити нові журнали';

  @override
  String get logsCopy => 'Копіювати журнали';

  @override
  String get logsClear => 'Очистити журнали';

  @override
  String get logsClearConfirmTitle => 'Очистити журнали?';

  @override
  String get logsClearConfirmBody =>
      'Це видаляє всі повідомлення журналу, збережені в пам\'яті.';

  @override
  String get logsCancel => 'Скасувати';

  @override
  String logsCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count повідомлення журналу',
      many: '$count повідомлень журналу',
      few: '$count повідомлення журналу',
      one: '$count повідомлення журналу',
    );
    return 'Очищено: $_temp0';
  }

  @override
  String logsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count повідомлення журналу',
      many: '$count повідомлень журналу',
      few: '$count повідомлення журналу',
      one: '$count повідомлення журналу',
    );
    return 'Скопійовано: $_temp0';
  }

  @override
  String get logsLevelAll => 'Усі';

  @override
  String get logsLevelInfo => 'Інформація та вище';

  @override
  String get logsLevelWarn => 'Попередження та помилки';

  @override
  String get logsLevelError => 'Тільки помилки';

  @override
  String get logsSearchHint => 'Фільтрувати за ціллю, повідомленням або полями';

  @override
  String logsStats(int buffered, int capacity) {
    return '$buffered з $capacity у буфері';
  }

  @override
  String logsDropped(int count) {
    return '$count скинуто з останнього опитування';
  }

  @override
  String get logsLoadFailed => 'Не вдалося завантажити журнали';

  @override
  String get logsRetry => 'Спробувати ще раз';

  @override
  String get logsNoMatch => 'Жоден журнал не відповідає поточним фільтрам';

  @override
  String get filterMagisk => 'Magisk';

  @override
  String get magiskTrackedHeader => 'Відстежувані модулі Magisk';

  @override
  String get magiskInstalledHeader => 'Встановлені модулі не відстежуються';

  @override
  String get magiskNoTracked => 'Відстежувані модулі Magisk відсутні.';

  @override
  String get magiskRefresh => 'Оновити встановлені модулі';

  @override
  String get magiskUnavailableTitle => 'Встановлені модулі недоступні';

  @override
  String get magiskUnavailableBody =>
      'Встановлені модулі Magisk/KernelSU/APatch можуть бути перераховані лише на пристрої Android з root-доступом та менеджером модулів. Відстежувані модулі Magisk все ще показуються вище.';

  @override
  String get magiskInstalledEmpty => 'Модулі Magisk не встановлені.';

  @override
  String get magiskAllInstalledTracked =>
      'Кожен встановлений модуль вже відстежується.';

  @override
  String get magiskInstalledOnDevice => 'Встановлено';

  @override
  String get magiskEnabled => 'Увімкнено';

  @override
  String get magiskDisabled => 'Вимкнено';

  @override
  String get magiskPendingReboot => 'Очікує на перезавантаження';

  @override
  String get magiskRemoveMarked => 'Позначено для видалення';

  @override
  String get magiskNotTracked => 'Не відслідковується';

  @override
  String get trackingOptionsTitle => 'Налаштування оновлень';

  @override
  String get trackingUnavailable =>
      'Налаштування оновлень недоступні на цьому з’єднанні.';

  @override
  String get trackingLoadFailed =>
      'Не вдалося завантажити налаштування оновлень';

  @override
  String get trackingNotTracked =>
      'Цей додаток не відслідковується, тому у нього немає налаштувань оновлень.';

  @override
  String trackingSaveFailed(String error) {
    return 'Не вдалося зберегти: $error';
  }

  @override
  String get trackingPinTitle => 'Встановити поточну версію вручну';

  @override
  String get trackingPinBody =>
      'Якщо UpgradeAll не може правильно прочитати встановлену версію цього додатка, введіть нинішню версію. UpgradeAll порівняє її при пошуку оновлень. Це не зупиняє оновлення.';

  @override
  String get trackingPinLabel => 'Поточна версія';

  @override
  String get trackingPinSet => 'Зберегти версію';

  @override
  String get trackingPinClear => 'Використати виявлену версію';

  @override
  String get trackingPinInvalid => 'Введіть версію без пробілів.';

  @override
  String get trackingEntryMissing =>
      'Не вдалося знайти місце, де відслідковується цей додаток.';

  @override
  String get trackingBetaTitle => 'Включати бета-версії';

  @override
  String get trackingBetaBody =>
      'Також пропонувати бета-версії цього додатка як оновлення.';

  @override
  String get trackingPrereleaseTitle => 'Включати попередні версії';

  @override
  String get trackingPrereleaseBody =>
      'Також пропонуйте попередні (передрелізні) версії цього додатка. Бета- та попередні версії вибираються окремо.';

  @override
  String get trackingMaskTitle => 'Ігнорувати оновлення цього додатка';

  @override
  String get trackingMaskBody =>
      'Припинити пропонувати оновлення для цього додатка. Ви можете увімкнути це знову в будь-який час.';

  @override
  String get trackingMaskInherited =>
      'Оновлення цього додатка ігноруються через загальне правило. Змініть його в текстовому редакторі.';

  @override
  String get trackingTagsLabel => 'Теги';

  @override
  String get trackingTagsHelp => 'Розділяйте теги комами.';

  @override
  String get trackingNoteLabel => 'Примітка';

  @override
  String get trackingSaveTagsNotes => 'Зберегти теги та примітку';

  @override
  String get trackingOpenInEditor => 'Відкрити в текстовому редакторі';

  @override
  String trackingAdvancedFile(String path) {
    return 'Налаштування для $path були змінені вручну';
  }

  @override
  String get trackingAdvancedBody =>
      'Прості елементи керування приховані для вручну змінених налаштувань. Змініть їх у текстовому редакторі.';

  @override
  String get discoverTitle => 'Знайти застосунки';

  @override
  String get discoverReload => 'Перезавантажити';

  @override
  String get discoverSearchHint => 'Шукати додатки з ваших джерел';

  @override
  String get discoverCategoryCoolapk => 'CoolApk';

  @override
  String get discoverTrack => 'Відстежувати';

  @override
  String get discoverUntrack => 'Припинити відстеження';

  @override
  String get discoverTrackedBadge => 'Відстежується';

  @override
  String discoverTracked(String name) {
    return 'Зараз відстежується $name';
  }

  @override
  String discoverUntracked(String name) {
    return 'Відстеження зупинено $name';
  }

  @override
  String discoverResultCount(int visible, int total) {
    return '$visible з $total додатки';
  }

  @override
  String get discoverNoMatches => 'Жоден додаток не відповідає';

  @override
  String get discoverEmptyTitle => 'Ще немає додатків із ваших джерел';

  @override
  String get discoverEmptyBody =>
      'Додайте та синхронізуйте офіційне джерело додатків, щоб переглядати його додатки.';

  @override
  String get discoverEmptyConfiguredBody =>
      'Офіційне джерело налаштоване, але додатки не знайдено. Синхронізуйте його, а потім перезавантажте.';

  @override
  String get discoverUnavailableTitle => 'Не вдається переглядати джерела';

  @override
  String get discoverUnavailableBody =>
      'Це з’єднання не може перерахувати додатки з ваших джерел.';

  @override
  String get discoverLoadFailed =>
      'Не вдалося завантажити додатки з ваших джерел';

  @override
  String get discoverOfficialTitle => 'Офіційне джерело додатків';

  @override
  String get discoverOfficialBody =>
      'Додайте офіційне джерело додатків UpgradeAll (DUpdateSystem/UpgradeAll-rules) і синхронізуйте його.';

  @override
  String get discoverOfficialConfigured => 'Додано';

  @override
  String get discoverOfficialAdd => 'Додати та синхронізувати';

  @override
  String get discoverOfficialSync => 'Синхронізувати';

  @override
  String discoverOfficialAdded(String alias) {
    return 'Додано та синхронізовано $alias';
  }

  @override
  String discoverOfficialSynced(String alias) {
    return 'Синхронізовано $alias';
  }

  @override
  String discoverOfficialSyncFailed(String alias, String error) {
    return 'Синхронізація $alias не вдалася: $error';
  }

  @override
  String get discoverRepoSynced => 'синхронізовано';

  @override
  String get discoverRepoNotSynced => 'не синхронізовано';

  @override
  String discoverRepoBranch(String branch) {
    return 'гілка $branch';
  }

  @override
  String discoverRepoBranchMismatch(String actual, String expected) {
    return 'Це джерело увімкнено $actual, але встановлено на слідування $expected. Синхронізуйте, щоб переключити.';
  }

  @override
  String discoverRepoPackageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count застосунку',
      many: '$count застосунків',
      few: '$count застосунки',
      one: '$count застосунок',
    );
    return '$_temp0';
  }

  @override
  String discoverInvalidPackages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не вдалося прочитати $count застосунку',
      many: 'Не вдалося прочитати $count застосунків',
      few: 'Не вдалося прочитати $count застосунки',
      one: 'Не вдалося прочитати $count застосунок',
    );
    return '$_temp0';
  }

  @override
  String get authorizePermission => 'Авторизувати';

  @override
  String get permissionNameNetwork => 'Доступ до мережі';

  @override
  String permissionNameNetworkHost(String host) {
    return 'Доступ до мережі до $host';
  }

  @override
  String permissionNameSource(String source) {
    return 'Використовувати джерело $source';
  }

  @override
  String permissionNameBridge(String bridge) {
    return 'Використання $bridge міст';
  }

  @override
  String permissionNameOther(String id) {
    return 'Дозвіл $id';
  }

  @override
  String get permissionRequiredNetwork => 'Потрібен дозвіл на доступ до мережі';

  @override
  String permissionRequiredNamed(String names) {
    return 'Потрібний дозвіл: $names';
  }

  @override
  String get permissionRequiredGeneric => 'Потрібний дозвіл';

  @override
  String permissionRequiredTapToAuthorize(String summary) {
    return '$summary. Натисніть Авторизувати, щоб переглянути та надати доступ.';
  }

  @override
  String get permissionRequiredDetailBody =>
      'Цей пакет не можна перевірити, поки ви не надасте відсутній дозвіл. Нічого не надається, поки ви не підтвердите.';

  @override
  String get authorizeAttention => 'Авторизувати';

  @override
  String get summaryNeedsIntervention => 'Потрібна дія';

  @override
  String summaryNeedsAttentionBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пакунка потребують уваги',
      many: '$count пакунків потребують уваги',
      few: '$count пакунки потребують уваги',
      one: '$count пакунок потребує уваги',
    );
    return '$_temp0';
  }

  @override
  String get autogenPasteUrlQuickFill => 'Вставте URL для швидкого заповнення';

  @override
  String get autogenSupportedSources => 'Додати з';

  @override
  String get autogenGithubSource => 'Проект GitHub';

  @override
  String get autogenGitlabSource => 'Проект GitLab';

  @override
  String get autogenCodebergSource => 'Проєкт Codeberg';

  @override
  String get autogenGiteaSource => 'Проєкт Gitea / Forgejo';

  @override
  String get autogenGitSource => 'Репозиторій Git (теги / .zip)';

  @override
  String get autogenGitSourceBody =>
      'Відстежувати теги віддаленого репозиторію Git і завантажувати вихідний код в архіві .zip';

  @override
  String get autogenGiteaHost => 'Хост Gitea / Forgejo';

  @override
  String get autogenGitRemoteUrl => 'URL віддаленого репозиторію Git';

  @override
  String get autogenGitRemoteUrlHelp =>
      'Підтримуються https://, http://, git://, ssh:// та git@host:owner/repo.git';

  @override
  String get autogenGitSourceIdOptional =>
      'ID джерела для прив’язування ключа SSH (необов’язково)';

  @override
  String get autogenGitIsolatedSshKeys =>
      'Використовувати для цього джерела лише ізольовані ключі SSH';

  @override
  String autogenForgeSourceBody(String forge) {
    return 'Відстежувати Android-додаток, опублікований у $forge релізах';
  }

  @override
  String get autogenInstalledSourceTitle => 'Додатки на цьому пристрої';

  @override
  String get autogenInstalledSourceBody =>
      'Знайдіть встановлені додатки, які UpgradeAll може підтримувати в актуальному стані, включно з додатками з F-Droid';

  @override
  String get autogenUrlLabel => 'URL проекту';

  @override
  String get autogenUrlNotMatched =>
      'Цей URL не відповідає проекту GitHub або GitLab';

  @override
  String autogenForgeFormDescription(String forge) {
    return 'Введіть $forge назву проекту та пакет Android його додатку.';
  }

  @override
  String get autogenPickInstalledApp => 'Виберіть встановлений додаток';

  @override
  String get autogenSearchInstalledApps =>
      'Пошук за назвою додатка або пакетом';

  @override
  String get autogenIncludeSystemApps => 'Включати системні додатки';

  @override
  String get autogenNoInstalledApps =>
      'Встановлені додатки відсутні. Ви можете ввести назву пакету вручну.';

  @override
  String autogenOwnerLabel(String forge) {
    return '$forge власник';
  }

  @override
  String autogenRepositoryLabel(String forge) {
    return '$forge репозиторій';
  }

  @override
  String get autogenCheckRepository => 'Перевірити';

  @override
  String get autogenRepoChecking => 'Перевірка…';

  @override
  String get autogenRepoExists => 'Репозиторій існує';

  @override
  String get autogenRepoNotFound => 'Репозиторій не знайдено';

  @override
  String get autogenRepoCheckNeedsInput =>
      'Спочатку введіть власника та репозиторій';

  @override
  String get autogenRepoCheckFailed => 'Не вдалося перевірити репозиторій';

  @override
  String get autogenGitlabHost =>
      'Хост GitLab (необов’язково, для само-хостингу)';

  @override
  String get autogenDisplayNameOptional => 'Відображуване ім’я (необов’язково)';

  @override
  String get autogenPreview => 'Попередній перегляд';

  @override
  String get autogenInputIncomplete =>
      'Введіть власника, репозиторій та назву пакету Android.';

  @override
  String autogenPreviewSummary(int candidates, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      candidates,
      locale: localeName,
      other: '$candidates застосунка для додавання',
      many: '$candidates застосунків для додавання',
      few: '$candidates застосунки для додавання',
      one: '$candidates застосунок для додавання',
      zero: 'Немає нових застосунків для додавання',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: ' · $skipped не додано',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get backgroundLoading =>
      'Завантаження налаштувань перевірки у фоновому режимі…';

  @override
  String get backgroundAndroidOnly =>
      'Періодичні перевірки у фоновому режимі та сповіщення доступні на Android.';

  @override
  String get backgroundInterval => 'Інтервал перевірки';

  @override
  String backgroundEveryHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Кожні $hours години',
      many: 'Кожні $hours годин',
      few: 'Кожні $hours години',
      one: 'Що $hours годину',
    );
    return '$_temp0';
  }

  @override
  String get backgroundWifiOnly => 'Лише Wi-Fi';

  @override
  String get backgroundWifiOnlyBody =>
      'Виконувати перевірки у фоновому режимі тільки в мережах без обмежень.';

  @override
  String get backgroundChargingOnly => 'Лише під час зарядки';

  @override
  String get backgroundNotify => 'Повідомляти про оновлення';

  @override
  String get backgroundNotifyBody =>
      'Показувати сповіщення, коли перевірка у фоновому режимі знаходить оновлення.';

  @override
  String get backgroundNotifications => 'Сповіщення';

  @override
  String get backgroundNotificationsAllowed => 'Дозволено';

  @override
  String get backgroundNotificationsBlocked => 'Заблоковано';

  @override
  String get backgroundNotificationsAllowedBody =>
      'UpgradeAll може показувати сповіщення про оновлення та завантаження.';

  @override
  String get backgroundNotificationsBlockedBody =>
      'Сповіщення заблоковано. Перевірки у фоновому режимі все ще виконуються, але сповіщення не відображається.';

  @override
  String get backgroundAllow => 'Дозволити';

  @override
  String get backgroundWaiting => 'Очікування…';

  @override
  String get backgroundRunNow => 'Перевірити зараз';

  @override
  String get backgroundRunNowBody =>
      'Запустити одноразову перевірку оновлень у фоновому режимі.';

  @override
  String get backgroundRunScheduled =>
      'Перевірка у фоновому режимі запланована. Результати відображаються у сповіщенні.';

  @override
  String get backgroundRunUnavailable =>
      'Перевірки у фоновому режимі недоступні на цій платформі.';

  @override
  String backgroundLastCheck(int updates, int checked) {
    String _temp0 = intl.Intl.pluralLogic(
      updates,
      locale: localeName,
      other: 'Остання перевірка: $updates оновлення',
      many: 'Остання перевірка: $updates оновлень',
      few: 'Остання перевірка: $updates оновлення',
      one: 'Остання перевірка: $updates оновлення',
      zero: 'Остання перевірка: оновлень немає',
    );
    String _temp1 = intl.Intl.pluralLogic(
      checked,
      locale: localeName,
      other: '$checked застосунку',
      many: '$checked застосунках',
      few: '$checked застосунках',
      one: '$checked застосунку',
    );
    return '$_temp0 у $_temp1';
  }

  @override
  String backgroundLastCheckFailed(String error) {
    return 'Остання перевірка не вдалася: $error';
  }

  @override
  String get installMethodTitle => 'Як встановлювати програми';

  @override
  String get installMethodSystem => 'Системний інсталятор';

  @override
  String get installMethodShizuku => 'Shizuku';

  @override
  String get installMethodRoot => 'Root';

  @override
  String get installMethodSystemBody =>
      'Android просить підтвердити кожне встановлення.';

  @override
  String get installMethodShizukuBody =>
      'Встановлює без натискання підтвердження, використовуючи додаток Shizuku. Root не потрібен.';

  @override
  String get installMethodRootBody =>
      'Встановлює непомітно, використовуючи root-доступ.';

  @override
  String get installShizukuNotReady =>
      'Вибрано Shizuku, але він ще не готовий.';

  @override
  String installShizukuNotReadyDetail(String detail) {
    return 'Вибрано Shizuku, але він ще не готовий: $detail';
  }

  @override
  String get installRootNotReady =>
      'Вибрано Root, але root-доступ недоступний. Встановлення не вдаватимуться доти, поки root-доступ не буде надано.';

  @override
  String get installShizukuTitle => 'Shizuku';

  @override
  String get installRootTitle => 'Root-доступ';

  @override
  String get installShizukuUnavailable =>
      'Стан Shizuku недоступний на цій платформі.';

  @override
  String get installGrant => 'Надати доступ';

  @override
  String get statusReady => 'Готово';

  @override
  String get statusPermissionRequired => 'Потрібен дозвіл';

  @override
  String get statusPermissionDenied => 'Дозвіл заборонено';

  @override
  String get statusNotRunning => 'Не запущено';

  @override
  String get statusAvailableLabel => 'Доступно';

  @override
  String get statusUnavailableLabel => 'Недоступно';

  @override
  String get shizukuReady => 'Shizuku готовий.';

  @override
  String get shizukuReadyRoot => 'Shizuku готовий (запущено з root).';

  @override
  String get shizukuPermissionDenied =>
      'Дозвіл Shizuku було заборонено. Дозвольте UpgradeAll у застосунку Shizuku.';

  @override
  String get shizukuPermissionRequired =>
      'Shizuku працює. Надати дозвіл UpgradeAll для встановлення через Shizuku.';

  @override
  String get shizukuNotRunning =>
      'Shizuku встановлено, але не запущено. Запустіть Shizuku та спробуйте знову.';

  @override
  String get shizukuNotInstalled => 'Shizuku не встановлено.';

  @override
  String get installAutoDelete =>
      'Видалити завантажений файл після встановлення';

  @override
  String get installAutoDeleteBody =>
      'Видаляються лише завантажені файли встановлення, збережені UpgradeAll у власному кеші завантажень, і лише після успішного встановлення.';

  @override
  String get deviceEdit => 'Редагувати пристрій';

  @override
  String get deviceEditAction => 'Редагувати';

  @override
  String get deviceViewPackages => 'Переглянути застосунки';

  @override
  String get deviceAddressHelp =>
      'Введіть host:port, tcp://host:port або http(s)://host:port';

  @override
  String get deviceTokenLabel => 'Пароль доступу (необов\'язково)';

  @override
  String get deviceTokenHelp =>
      'Потрібно лише, якщо інший пристрій вимагає пароль. Безпечно зберігається на цьому пристрої.';

  @override
  String get deviceTestConnection => 'Перевірити з’єднання';

  @override
  String get deviceInvalidAddress =>
      'Введіть дійсну адресу пристрою, наприклад tcp://192.168.1.20:7420.';

  @override
  String get deviceNameRequired => 'Введіть назву пристрою.';

  @override
  String deviceConnectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count відстежуваного застосунку',
      many: '$count відстежуваних застосунків',
      few: '$count відстежувані застосунки',
      one: '$count відстежуваний застосунок',
      zero: 'немає відстежуваних застосунків',
    );
    return 'Підключено: $_temp0';
  }

  @override
  String get discoverBrowse => 'Переглянути додатки з джерел';

  @override
  String get discoverBrowseBody =>
      'Знайдіть додатки у джерелах, які ви додали, та відстежуйте їх.';

  @override
  String get setupPermissionsGranted => 'Дозволи надано';

  @override
  String setupPermissionsPending(int count) {
    return '$count дозволи очікують';
  }

  @override
  String deviceConnectedCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count відстежуваного застосунку',
      many: '$count відстежуваних застосунків',
      few: '$count відстежувані застосунки',
      one: '$count відстежуваний застосунок',
      zero: 'немає відстежуваних застосунків',
    );
    return 'Підключено · $_temp0';
  }

  @override
  String deviceUnreachable(String reason) {
    return 'Не вдалося підключитися: $reason';
  }

  @override
  String deviceUnreachableShort(String reason) {
    return 'Не вдалося підключитися · $reason';
  }

  @override
  String get deviceUnknownError => 'невідома помилка';

  @override
  String get deviceInvalidEndpointStatus => 'Недійсна адреса пристрою.';

  @override
  String get deviceNotTested => 'Ще не перевірено.';

  @override
  String get deviceNoPackages =>
      'На цьому пристрої відстежуваних додатків немає.';

  @override
  String get close => 'Закрити';

  @override
  String get save => 'Зберегти';

  @override
  String get backupLocalSection => 'Резервне копіювання у файл';

  @override
  String get backupLocalBody =>
      'Зберігає ваші налаштування, джерела, власні сценарії та відстежувані додатки. Паролі, ключі входу та інші секрети зберігаються у безпечному сховищі на цьому пристрої та не входять до резервних копій для вашої безпеки.';

  @override
  String get backupExport => 'Експортувати резервну копію';

  @override
  String get backupRestoreFile => 'Відновити з файлу';

  @override
  String get backupNeedsService =>
      'Резервне копіювання недоступне, оскільки сервіс UpgradeAll не підключено.';

  @override
  String get restoreNeedsService =>
      'Відновлення недоступне, оскільки сервіс UpgradeAll не підключено.';

  @override
  String get backupNothingToSave =>
      'Поки що нічого немає для резервного копіювання.';

  @override
  String backupReadFailed(String error) {
    return 'Не вдалося прочитати ваші налаштування: $error';
  }

  @override
  String get backupExportCancelled => 'Експорт скасовано.';

  @override
  String get backupExportFailed => 'Експорт не вдалося.';

  @override
  String backupTextTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлів',
      few: '$count файли',
      one: '$count файл',
    );
    return 'Резервна копія ($_temp0)';
  }

  @override
  String get backupTextNote =>
      'Вибір файлу доступний лише на Android. Скопіюйте цей текст резервної копії та збережіть його в безпечному місці.';

  @override
  String get backupPasteTitle => 'Вставити резервну копію';

  @override
  String get backupPasteHint =>
      'Вставте вміст файлу резервної копії UpgradeAll';

  @override
  String get continueAction => 'Продовжити';

  @override
  String get restoreCancelled => 'Відновлення скасовано.';

  @override
  String get restoreOpenFailed => 'Не вдалося відкрити файл резервної копії.';

  @override
  String get restoreConfirmTitle => 'Відновити резервну копію?';

  @override
  String restoreConfirmBody(String source, int count, String created) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлів',
      few: '$count файли',
      one: '$count файл',
    );
    return '$source містить $_temp0$created.\n\nВідновлення замінить відповідні налаштування на цьому пристрої. Налаштування, яких немає в резервній копії, залишаться без змін.';
  }

  @override
  String restoreCreatedAt(String date) {
    return ' (створено $date)';
  }

  @override
  String get restoreAction => 'Відновити';

  @override
  String get restoreSourceFile => 'Резервна копія';

  @override
  String restoreSourceWebdav(String name) {
    return 'Резервна копія WebDAV $name';
  }

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлів',
      few: '$count файли',
      one: '$count файл',
    );
    return 'Відновлено: $_temp0.';
  }

  @override
  String restorePartial(int restored, int failed, String details) {
    String _temp0 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored файла',
      many: '$restored файлів',
      few: '$restored файли',
      one: '$restored файл',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed файла',
      many: '$failed файлів',
      few: '$failed файли',
      one: '$failed файл',
    );
    return 'Відновлено: $_temp0, не вдалося відновити: $_temp1: $details';
  }

  @override
  String get backupInvalidEmpty => 'Файл порожній.';

  @override
  String get backupInvalidTooLarge => 'Файл резервної копії занадто великий.';

  @override
  String get backupInvalidJson =>
      'Це не дійсна резервна копія UpgradeAll (файл пошкоджено або це не резервна копія).';

  @override
  String get backupInvalidFormat => 'Це не дійсна резервна копія UpgradeAll.';

  @override
  String get backupInvalidNotBackup =>
      'Цей файл не є резервною копією UpgradeAll.';

  @override
  String backupInvalidVersion(String version) {
    return 'Цю резервну копію створено новішою версією UpgradeAll (версія $version). Оновіть UpgradeAll і спробуйте знову.';
  }

  @override
  String get backupInvalidNoFiles => 'Резервна копія не містить списку файлів.';

  @override
  String get backupInvalidBadEntry =>
      'Резервна копія містить пошкоджений вміст.';

  @override
  String get backupInvalidEntryFields =>
      'Резервна копія містить частину без шляху або вмісту.';

  @override
  String backupInvalidPath(String path) {
    return 'Резервна копія містить файл, який не належить до налаштувань UpgradeAll: $path';
  }

  @override
  String backupInvalidDuplicate(String path) {
    return 'Резервна копія містить $path двічі.';
  }

  @override
  String get backupInvalidEmptyFiles => 'Резервна копія не містить файлів.';

  @override
  String get webdavSection => 'WebDAV (онлайн-сховище)';

  @override
  String get webdavUnavailable =>
      'Резервне копіювання WebDAV доступне тільки в додатку для Android.';

  @override
  String get webdavUrl => 'Адреса сервера';

  @override
  String get webdavPath => 'Тека на сервері (необов’язково)';

  @override
  String get webdavFilename => 'Назва файлу резервної копії';

  @override
  String get webdavUsername => 'Ім’я користувача (необов’язково)';

  @override
  String get webdavPassword => 'Пароль (необов’язково)';

  @override
  String get webdavPasswordStored =>
      'Пароль збережено на цьому пристрої в безпечний спосіб. Залиште пустим, щоб залишити без змін.';

  @override
  String get webdavPasswordNotStored => 'Збережено надійно на цьому пристрої.';

  @override
  String get webdavRemovePassword => 'Видалити збережений пароль';

  @override
  String get webdavUpload => 'Резервне копіювання на WebDAV';

  @override
  String get webdavRestore => 'Відновлення з WebDAV';

  @override
  String get webdavList => 'Показати резервні копії';

  @override
  String get webdavSaved => 'Збережено налаштування WebDAV.';

  @override
  String get webdavPasswordRemoved => 'Збережений пароль WebDAV видалено.';

  @override
  String get webdavConnected => 'Підключено до сервера WebDAV.';

  @override
  String get webdavConnectFailed =>
      'Не вдалося підключитися до сервера WebDAV.';

  @override
  String webdavUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлів',
      few: '$count файли',
      one: '$count файл',
    );
    return 'Резервну копію завантажено ($_temp0).';
  }

  @override
  String get webdavUploadFailed => 'Завантаження WebDAV не вдалося.';

  @override
  String get webdavDownloadFailed =>
      'Не вдалося завантажити резервну копію з WebDAV.';

  @override
  String get webdavListFailed => 'Не вдалося передати резервні копії WebDAV.';

  @override
  String get webdavNoBackups => 'Резервних копій у папці WebDAV не знайдено.';

  @override
  String webdavFoundBackups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Знайдено $count резервної копії. Натисніть на одну, щоб відновити.',
      many:
          'Знайдено $count резервних копій. Натисніть на одну, щоб відновити.',
      few: 'Знайдено $count резервні копії. Натисніть на одну, щоб відновити.',
      one: 'Знайдено $count резервну копію. Натисніть на неї, щоб відновити.',
    );
    return '$_temp0';
  }

  @override
  String get configFileMakeConf => 'Загальні налаштування оновлень';

  @override
  String get configFileMakeConfBody =>
      'Оновлення каналів, додаткових опцій, дзеркал і проксі';

  @override
  String get configFileMakeGlobals => 'Налаштування за замовчуванням';

  @override
  String get configFileMakeGlobalsBody =>
      'Вбудовані значення за замовчуванням, що використовуються, коли ви не змінювали налаштування';

  @override
  String get configFileMakeDefaults => 'Налаштування за замовчуванням';

  @override
  String get configFileMakeDefaultsBody =>
      'Значення за замовчуванням, що надаються вибраними налаштуваннями за замовчуванням';

  @override
  String get configFileEnv => 'Налаштування середовища';

  @override
  String get configFileEnvBody =>
      'Додаткові налаштування, передані для завантажень і скриптів';

  @override
  String get configFileBashrc => 'Встановлення скриптів';

  @override
  String get configFileBashrcBody =>
      'Скрипти, що виконуються під час підготовки або встановлення додатка';

  @override
  String get configFileEnvHook => 'Скрипти середовища для окремих додатків';

  @override
  String get configFileEnvHookBody =>
      'Скрипти, що змінюють налаштування для конкретних додатків';

  @override
  String get configFilePostsync => 'Скрипти після синхронізації';

  @override
  String get configFilePostsyncBody =>
      'Скрипти, що виконуються після синхронізації джерел';

  @override
  String get configFileRepoPostsync =>
      'Скрипти після синхронізації для конкретного джерела';

  @override
  String get configFileRepoPostsyncBody =>
      'Скрипти, які виконує джерело після його синхронізації';

  @override
  String get configFilePatch => 'Патчі';

  @override
  String get configFilePatchBody =>
      'Користувацькі зміни, застосовані до додатків перед встановленням';

  @override
  String get configFilePackageMask => 'Ігноровані додатки';

  @override
  String get configFilePackageMaskBody =>
      'Додатки та версії, які пропускаються при перевірці оновлень';

  @override
  String get configFilePackageUnmask => 'Додатки, які більше не ігноруються';

  @override
  String get configFilePackageUnmaskBody =>
      'Додатки, що повинні отримувати оновлення знову, навіть якщо загальне правило їх ігнорує';

  @override
  String get configFileAcceptKeywords => 'Канали оновлень для окремих додатків';

  @override
  String get configFileAcceptKeywordsBody =>
      'Які канали випуску приймає кожний додаток, наприклад бета-версії';

  @override
  String get configFilePackageUse => 'Опції для окремих додатків';

  @override
  String get configFilePackageUseBody =>
      'Опції, що застосовуються лише до конкретних додатків';

  @override
  String get configFilePackageEnv => 'Налаштування для окремих додатків';

  @override
  String get configFilePackageEnvBody =>
      'Файли налаштувань, що використовуються лише для конкретних додатків';

  @override
  String get configFilePackageLicense => 'Ліцензії для окремих додатків';

  @override
  String get configFilePackageLicenseBody =>
      'Які ліцензії приймаються для конкретних додатків';

  @override
  String get configFileMirrors => 'Дзеркала для завантаження';

  @override
  String get configFileMirrorsBody => 'Альтернативні сервери завантаження';

  @override
  String get configFileWorldBody =>
      'Додатки, які UpgradeAll оновлює автоматично';

  @override
  String get configFileWorldSetsBody => 'Групи відстежуваних додатків';

  @override
  String configFileSet(String name) {
    return 'Група додатків: $name';
  }

  @override
  String get configFileSetBody => 'Додатки в цій групі';

  @override
  String get configFileReposConf => 'Джерела програми';

  @override
  String get configFileReposConfBody => 'Звідки завантажуються списки додатків';

  @override
  String get configFilePermissions => 'Дозволи джерел';

  @override
  String get configFilePermissionsBody =>
      'Які дозволи ви надали для джерел і скриптів';

  @override
  String get configFileOther => 'Інший файл налаштувань';

  @override
  String get configKeywordStable => 'Стабільні випуски';

  @override
  String get configKeywordBeta => 'Бета-випуски';

  @override
  String get configKeywordPrerelease => 'Попередні версії';

  @override
  String get configKeywordAll => 'Усі канали';

  @override
  String get configFeatureUserpriv => 'Запуск збірок з обмеженими дозволами';

  @override
  String get configFeatureTest => 'Тестування додатків під час зборки';

  @override
  String get configFeatureUnknownWarn => 'Попереджати про невідомі параметри';

  @override
  String get hookPhasePkgPretend => 'Перед перевіркою встановлення';

  @override
  String get hookPhasePkgSetup => 'Перед підготовкою встановлення';

  @override
  String get hookPhasePkgNofetch => 'Коли завантаження відсутнє';

  @override
  String get hookPhaseSrcUnpack => 'Під час розпакування';

  @override
  String get hookPhaseSrcPrepare => 'Під час підготовки файлів';

  @override
  String get hookPhaseSrcInstall => 'Під час встановлення файлів';

  @override
  String get hookPhasePkgPreinst => 'Безпосередньо перед встановленням';

  @override
  String get hookPhasePkgPostinst => 'Безпосередньо після встановлення';

  @override
  String get hookPhasePostsync => 'Після синхронізації джерел';

  @override
  String get hookPhaseRepoPostsync => 'Після синхронізації джерела';

  @override
  String hookErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count помилки',
      many: '$count помилок',
      few: '$count помилки',
      one: '$count помилка',
    );
    return '$_temp0';
  }

  @override
  String get diagSeverityError => 'Помилка';

  @override
  String get diagSeverityWarning => 'Попередження';

  @override
  String get diagSeverityInfo => 'Інформація';

  @override
  String diagPosition(int line, int column) {
    return 'Лінія $line, стовпець $column';
  }

  @override
  String get configMessageUnknown =>
      'UpgradeAll повідомив про проблему з цим файлом.';

  @override
  String get cfgMsgConfigAcceptKeywordsDescription =>
      'Які канали випуску приймати, такі як стабільні, бета або попередні версії.';

  @override
  String get cfgMsgConfigAcceptLicenseDescription =>
      'Які ліцензії приймаються.';

  @override
  String get cfgMsgConfigDistdirDescription =>
      'Папка, де зберігаються завантажені файли.';

  @override
  String get cfgMsgConfigEmergeDefaultOptsDescription =>
      'Стандартні параметри, що використовуються під час встановлення.';

  @override
  String get cfgMsgConfigFeaturesDescription =>
      'Додаткові параметри, які змінюють роботу установок і збірок.';

  @override
  String get cfgMsgConfigFeaturesTestDescription =>
      'Запускати тести додатку під час збірки.';

  @override
  String get cfgMsgConfigFeaturesUnknownFeaturesWarnDescription =>
      'Попереджати, якщо параметр не розпізнано.';

  @override
  String get cfgMsgConfigFeaturesUserprivDescription =>
      'Запускати збірки з обмеженими правами для безпеки.';

  @override
  String get cfgMsgConfigGentooMirrorsDescription =>
      'Альтернативні сервери, що використовуються для завантажень.';

  @override
  String get cfgMsgConfigMakeoptsDescription =>
      'Скільки завдань може виконуватися одночасно.';

  @override
  String get cfgMsgConfigNotesDescription =>
      'Особиста примітка, прикріплена до відстежуваного додатка.';

  @override
  String get cfgMsgConfigPortageLogdirDescription =>
      'Папка, де зберігаються логи збірки.';

  @override
  String get cfgMsgConfigPortageTmpdirDescription =>
      'Папка, що використовується для тимчасових файлів під час збірки.';

  @override
  String get cfgMsgConfigReposConfPriorityDescription =>
      'Коли джерела перекриваються, перемагає те, що має вищий пріоритет.';

  @override
  String get cfgMsgConfigReposConfSyncHooksOnlyOnChangeDescription =>
      'Виконувати скрипти після синхронізації лише тоді, коли джерело справді змінилося.';

  @override
  String get cfgMsgConfigTagsDescription =>
      'Мітки, які ви прикріплюєте до відстежуваних додатків.';

  @override
  String get cfgMsgConfigUseDescription =>
      'Необов\'язкові функції для ввімкнення або вимкнення.';

  @override
  String get cfgMsgConfigUseOrderDescription =>
      'Порядок, у якому застосовуються налаштування функцій.';

  @override
  String get cfgMsgHookApiEapplyUserDescription =>
      'Застосовує ваші патчі до додатка.';

  @override
  String get cfgMsgHookApiGetterBuiltinDescription =>
      'Вбудовані допоміжні функції для скриптів.';

  @override
  String get cfgMsgHookCtxAbortDescription => 'Зупиняє поточну операцію.';

  @override
  String get cfgMsgHookCtxHostHttpGetDescription =>
      'Завантажує вміст з веб-адреси.';

  @override
  String get cfgMsgHookCtxLogDescription =>
      'Записує повідомлення у журнал активності.';

  @override
  String get cfgMsgHookCtxWorkDirDescription => 'Папка, у якій працює скрипт.';

  @override
  String get cfgMsgHookDisabledMarkerDescription =>
      'Позначає крок скрипта як вимкнений.';

  @override
  String get cfgMsgWorldPinVersionDescription =>
      'Версія, введена вами вручну для порівняння оновлень.';

  @override
  String get cfgMsgConfigDownloadAutoRetryMaxAttemptsDescription =>
      'Скільки разів повторюється спроба невдалого завантаження.';

  @override
  String get cfgMsgConfigDownloadResumeDescription =>
      'Продовжувати перервані завантаження замість початку спочатку.';

  @override
  String get cfgMsgConfigDownloadRetryBackoffMsDescription =>
      'Скільки чекати перед повторною спробою невдалого завантаження.';

  @override
  String get cfgMsgConfigFetchcommandDescription =>
      'Користувацька команда для завантаження файлів.';

  @override
  String get cfgMsgConfigResumecommandDescription =>
      'Користувацька команда для продовження перерваних завантажень.';

  @override
  String get cfgMsgConfigHttpProxyDescription =>
      'Проксі-сервер, що використовується для HTTP-завантажень.';

  @override
  String get cfgMsgConfigHttpsProxyDescription =>
      'Проксі-сервер, що використовується для HTTPS-завантажень.';

  @override
  String get cfgMsgConfigMirrorsDescription =>
      'Альтернативні сервери завантаження.';

  @override
  String get cfgMsgConfigPackageAcceptKeywordsDescription =>
      'Канали випуску, прийняті для конкретних додатків.';

  @override
  String get cfgMsgConfigPackageEnvDescription =>
      'Налаштування, використані для конкретних додатків.';

  @override
  String get cfgMsgConfigPackageLicenseDescription =>
      'Ліцензії, прийняті для конкретних додатків.';

  @override
  String get cfgMsgConfigPackageMaskDescription =>
      'Додатки та версії, які ігноруються при перевірці оновлень.';

  @override
  String get cfgMsgConfigPackageUnmaskDescription =>
      'Додатки, які отримують оновлення знову.';

  @override
  String get cfgMsgConfigPackageUseDescription =>
      'Параметри для конкретних додатків.';

  @override
  String get cfgMsgConfigPermissionsDescription =>
      'Дозволені дозволи для джерел і скриптів.';

  @override
  String get cfgMsgConfigReposConfDescription =>
      'Джерела додатків, з яких UpgradeAll завантажує оновлення.';

  @override
  String get cfgMsgConfigReposConfAdvancedAttributesNote =>
      'Це джерело використовує додаткові налаштування, які можна редагувати лише як текст.';

  @override
  String get cfgMsgConfigReposConfBooleanDescription => 'Налаштування так/ні.';

  @override
  String get cfgMsgConfigSetsDescription =>
      'Названі групи відстежуваних програм.';

  @override
  String get cfgMsgConfigWorldDescription =>
      'Додатки, які UpgradeAll підтримує в актуальному стані.';

  @override
  String get cfgMsgConfigWorldSetsDescription =>
      'Групи відстежуваних додатків.';

  @override
  String get cfgMsgConfigAdvanced => 'Цей файл був змінений вручну.';

  @override
  String get cfgMsgConfigAdvancedMember =>
      'Файл у цій папці був змінений вручну.';

  @override
  String get cfgMsgConfigAlwaysAdvancedHook =>
      'Скрипти завжди редагуються як текст.';

  @override
  String get cfgMsgConfigAlwaysAdvancedPatch =>
      'Патчі завжди редагуються як текст.';

  @override
  String get cfgMsgConfigConflict =>
      'Цей файл було змінено в іншому місці. Перезавантажте його перед збереженням.';

  @override
  String get cfgMsgConfigFeatureUnknown => 'Ця опція не розпізнається.';

  @override
  String get cfgMsgConfigFeatureUserprivForced =>
      'Запуск збірок з обмеженими дозволами завжди увімкнено.';

  @override
  String get cfgMsgConfigFeaturesUserprivLocked =>
      'Запуск збірок з обмеженими дозволами завжди увімкнено.';

  @override
  String get cfgMsgConfigFormatVerificationFailed =>
      'Файл не вдалося безпечно впорядкувати, тому його не змінено.';

  @override
  String get cfgMsgConfigInvalid => 'Цей параметр недійсний.';

  @override
  String get cfgMsgConfigInvalidMakeopts =>
      'Введіть кількість паралельних завдань, наприклад 4.';

  @override
  String get cfgMsgConfigInvalidParams => 'Запит недійсний.';

  @override
  String get cfgMsgConfigInvalidPath => 'Це розташування файлу недійсне.';

  @override
  String get cfgMsgConfigInvalidValueType =>
      'Ця величина має неправильний тип.';

  @override
  String get cfgMsgConfigIoError => 'Файл не вдалося прочитати або записати.';

  @override
  String get cfgMsgConfigLuaDisabled => 'Налаштування скрипту вимкнено.';

  @override
  String get cfgMsgConfigMakeoptsNoTruncate =>
      'Значення вище максимального значення повзунка зберігається як є.';

  @override
  String get cfgMsgConfigMissingPackageEnv =>
      'Файл налаштувань, який використовується додатком, відсутній.';

  @override
  String get cfgMsgConfigPackageEnvUnreadable =>
      'Не вдалося прочитати файл налаштувань, який використовується додатком.';

  @override
  String get cfgMsgConfigParseError =>
      'Файл містить текст, який неможливо зрозуміти.';

  @override
  String get cfgMsgConfigReadonlyFile => 'Цей файл не можна змінити.';

  @override
  String get cfgMsgConfigReadonlyVariable => 'Цей параметр не можна змінити.';

  @override
  String get cfgMsgConfigSymlinkRejected =>
      'Посилання на інші файли тут не дозволяються.';

  @override
  String get cfgMsgConfigSyntaxError => 'У цьому файлі є орфографічна помилка.';

  @override
  String get cfgMsgConfigTextStateInvalid =>
      'Цей список містить щось, що не вдалося прочитати.';

  @override
  String get cfgMsgConfigUnexpectedAssignment =>
      'Тут присутній несподіваний параметр.';

  @override
  String get cfgMsgConfigUnexpectedExpression =>
      'Тут присутній несподіваний вміст.';

  @override
  String get cfgMsgConfigUnexpectedFileKind =>
      'Цей файл не є очікуваного типу.';

  @override
  String get cfgMsgConfigUnexpectedSemicolon =>
      'Тут знаходиться неочікуваний крапка з комою.';

  @override
  String get cfgMsgConfigUnexpectedStatement =>
      'Тут знаходиться неочікувана інструкція.';

  @override
  String get cfgMsgConfigUnexpectedTarget =>
      'Цей елемент вказує на щось неочікуване.';

  @override
  String get cfgMsgConfigUnknownReposConfAttribute =>
      'Цей вихідний параметр не розпізнається.';

  @override
  String get cfgMsgConfigUnknownVariable => 'Ця налаштування не розпізнається.';

  @override
  String get cfgMsgConfigUnsupportedPath => 'Цей файл не підтримується.';

  @override
  String get diagPermissionNetwork =>
      'Цій програмі потрібен доступ до Інтернету для перевірки оновлень. Дозвольте доступ до мережі для її джерела.';

  @override
  String get diagPermissionGeneric =>
      'Цій програмі потрібен дозвіл, який ще не був наданий.';

  @override
  String get diagSourceNotFound =>
      'Джерело оновлень не змогло знайти цю програму.';

  @override
  String get diagSourceHttpError =>
      'Не вдалося досягти джерела оновлень або воно повернуло помилку.';

  @override
  String get diagGeneric =>
      'UpgradeAll помітив проблему під час перевірки цієї програми.';

  @override
  String get channelStable => 'Стабільний';

  @override
  String get channelBeta => 'Бета';

  @override
  String get channelPrerelease => 'Попередній перегляд';

  @override
  String get severityCritical => 'Критичний';

  @override
  String get severityHigh => 'Високий';

  @override
  String get severityMedium => 'Середній';

  @override
  String get severityLow => 'Низький';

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
  String get autogenTitle => 'Додати програми автоматично';

  @override
  String get autogenPreviewInstalled => 'Знайти програми на цьому пристрої';

  @override
  String get autogenRefreshFdroid => 'Оновити каталог F-Droid';

  @override
  String get autogenPreviewFdroid => 'Зіставити з F-Droid';

  @override
  String get autogenBridgeUnavailable =>
      'Автоматичне додавання додатків недоступне на цьому з\'єднанні.';

  @override
  String get autogenWorking => 'Працюю…';

  @override
  String autogenFdroidStatus(String source, int apps, int releases) {
    return 'Список додатків F-Droid ($source): $apps додатки, $releases версії';
  }

  @override
  String autogenCacheKey(String key) {
    return 'Збережений каталог: $key';
  }

  @override
  String autogenScanStats(int seen, int returned, int system, int self) {
    return 'Перевірено $seen додатки, збережено $returned, пропущено $system системні додатки і сам UpgradeAll ($self)';
  }

  @override
  String get autogenCandidates => 'Можна додати';

  @override
  String get autogenSkipped => 'Пропущено';

  @override
  String get autogenDiagnostics => 'Проблеми';

  @override
  String get autogenGithubSection => 'Генерувати з репозиторію GitHub';

  @override
  String get autogenGithubOwner => 'Власник на GitHub';

  @override
  String get autogenGithubRepo => 'Репозиторій на GitHub';

  @override
  String get autogenAndroidPackage => 'Назва пакету Android';

  @override
  String get autogenDisplayName => 'Відображуване ім’я (необов’язково)';

  @override
  String get autogenPreviewGithub => 'Переглянути додаток GitHub';

  @override
  String get autogenGithubIncomplete =>
      'Заповніть власника, репозиторій та назву пакету Android.';

  @override
  String get autogenFailed => 'Не вдалося додати додатки.';

  @override
  String get autogenConfirmTitle => 'Додати ці додатки?';

  @override
  String autogenTargetRepo(String repo) {
    return 'Збережено у: $repo';
  }

  @override
  String get apply => 'Додати';

  @override
  String get setupInstalledTitle => 'Налаштувати встановлені додатки';

  @override
  String setupPreviewUnavailable(String error) {
    return 'Не вдалося завантажити список встановлених додатків: $error';
  }

  @override
  String setupApplyFailed(String error) {
    return 'Не вдалося зберегти ваш вибір: $error';
  }

  @override
  String get setupInstalledFallback => 'Встановлено на цьому пристрої';

  @override
  String get setupTrackSelected => 'Відстежувати обрані додатки';

  @override
  String get setupApplying => 'Збереження…';

  @override
  String get migrationTitle => 'Імпортувати зі старої версії';

  @override
  String get migrationFailed => 'Імпорт зі старої версії не вдався';

  @override
  String get migrationPreparing => 'Підготовка бази даних старого додатка';

  @override
  String get migrationNoDatabase => 'Дані старої версії не знайдено';

  @override
  String get migrationAlreadyDone => 'Стара версія вже імпортована';

  @override
  String migrationImported(int count) {
    return 'Імпортовано спадкову міграцію $count записи';
  }

  @override
  String migrationTrackedAfter(int count) {
    return '$count відстежувані додатки після імпорту';
  }

  @override
  String migrationMissingDefinition(String id) {
    return 'Інформація про додаток не знайдена для $id';
  }

  @override
  String get migrationStart => 'Почати імпорт';

  @override
  String get migrationRunning => 'Імпортування…';

  @override
  String get migrationBridgeUnavailable =>
      'Імпорт з старої версії недоступний на цьому з\'єднанні.';

  @override
  String get migrationReady =>
      'Перенесіть додатки, які ви відстежували в UpgradeAll 0.x.';

  @override
  String get migrationReports => 'Результати імпорту';

  @override
  String migrationReportImported(String message, int count) {
    return '$message • імпортовано $count';
  }

  @override
  String migrationWarning(String message) {
    return 'Примітка: $message';
  }

  @override
  String get taskInstallAndroidOnly =>
      'Встановлення доступне тільки в Android-додатку.';

  @override
  String get taskInstalling => 'Встановлення…';

  @override
  String get taskChooseSaveLocation => 'Виберіть, куди зберегти…';

  @override
  String get taskOpening => 'Відкривається…';

  @override
  String get taskMoreInstallOptions => 'Більше варіантів встановлення';

  @override
  String get taskSaveTo => 'Зберегти в…';

  @override
  String get taskOpenWith => 'Відкрити за допомогою іншого додатку';

  @override
  String get taskWorking => 'Працюю…';

  @override
  String get taskInstall => 'Встановити';

  @override
  String get taskSaved => 'Збережено у вибраному місці.';

  @override
  String get taskModuleInstalled =>
      'Модуль встановлено. Перезавантажте пристрій для активації.';

  @override
  String get taskInstalled => 'Успішно встановлено.';

  @override
  String get taskOpened => 'Відкрито за допомогою іншого додатку.';

  @override
  String get taskSaveCancelled => 'Збереження скасовано.';

  @override
  String get taskInstallCancelled => 'Встановлення скасовано.';

  @override
  String get taskSaveFailed => 'Збереження не вдалося';

  @override
  String get taskOpenFailed => 'Відкриття не вдалося';

  @override
  String get taskInstallFailed => 'Встановлення не вдалося';

  @override
  String taskFailureDetail(String prefix, String detail) {
    return '$prefix: $detail';
  }

  @override
  String get show => 'Показати';

  @override
  String get hide => 'Приховати';

  @override
  String get serverUnreachable =>
      'Не вдалося підключитися до сервера. Перевірте з\'єднання та спробуйте ще раз.';

  @override
  String get errorDetailHidden => 'Будь ласка, спробуйте ще раз.';

  @override
  String get autogenSkipDuplicate => 'Цей додаток був доданий кілька разів.';

  @override
  String get discoverInvalidReason =>
      'Не вдалося прочитати інформацію про цей додаток.';

  @override
  String get setupCapCheckUpdates => 'Перевірити наявність оновлень';

  @override
  String get setupCapDownload => 'Завантажити';

  @override
  String get setupCapDownloadFree => 'Завантажити безкоштовні додатки';

  @override
  String get setupCapDownloadPaid => 'Завантажити платні додатки';

  @override
  String get setupCapVersionHistory => 'Переглянути минулі версії';

  @override
  String get setupCapHigherRateLimit => 'Менше обмежень запитів';

  @override
  String get setupCapPrivateProjects => 'Доступ до приватних проєктів';

  @override
  String get setupCapInstalledVersion => 'Прочитати встановлену версію';

  @override
  String get setupCapInstallModule => 'Встановити модулі';

  @override
  String get setupModeAnonymous => 'Без входу в систему';

  @override
  String get setupModeAccount =>
      'Увійшли в систему за допомогою облікового запису';

  @override
  String get setupModeToken => 'Ключ доступу';

  @override
  String get setupModeCookie => 'Вхід через браузер';

  @override
  String get setupModeWebLogin => 'Веб-вхід';

  @override
  String get setupModeDispenser => 'Спільна служба входу';

  @override
  String get setupModeRoot => 'Використовує права root';

  @override
  String get setupModeFallback => 'Резервний вхід';

  @override
  String get setupPrefDispenserUrl => 'Адреса спільної служби входу';

  @override
  String get autogenSourceCache => 'збережена копія';

  @override
  String get autogenSourceRefreshed => 'щойно оновлено';

  @override
  String get autogenSourceStale => 'старша збережена копія';

  @override
  String get diagNotCheckedYet => 'Ще не перевірено';

  @override
  String get summaryNoTrackedApps => 'Жодних додатків ще не відстежено';

  @override
  String get diagnosticDetails => 'Деталі';

  @override
  String get diagnosticCopyDetails => 'Копіювати деталі';

  @override
  String get backupTitle => 'Резервне копіювання та відновлення';

  @override
  String get backupEntryBody =>
      'Збережіть ваші налаштування та відстежувані додатки у файл або на сервер WebDAV, або відновіть їх';

  @override
  String get permissionsTitle => 'Дозволи';

  @override
  String permissionsSummaryPending(int count) {
    return '$count очікування вашого схвалення';
  }

  @override
  String permissionsSummaryAllGranted(int count) {
    return 'Усі $count дозволено';
  }

  @override
  String get permissionsSummaryNone => 'Нічого не потребує схвалення';

  @override
  String get permissionsIntro =>
      'Джерела та скрипти додатків запитують перед тим, як використовувати мережу або виконуватися. Дозволяйте лише те, чому ви довіряєте.';

  @override
  String get permissionsScriptsSection => 'Скрипти додатків';

  @override
  String get permissionsSourcesSection => 'Джерела';

  @override
  String get permissionAllowNetworkBody =>
      'Дозволяє сценаріям оновлення всередині додатків підключатися до Інтернету. Без цього додатки не зможуть перевіряти наявність нових версій.';

  @override
  String permissionConnectHost(String host) {
    return 'Підключитися до $host';
  }

  @override
  String permissionUseSource(String name) {
    return 'Використовувати джерело $name';
  }

  @override
  String permissionInstallPackage(String package) {
    return 'Встановити $package';
  }

  @override
  String get permissionHookPostsync => 'Виконувати скрипти після синхронізації';

  @override
  String get permissionHookRepoPostsync =>
      'Виконувати скрипти репозиторію після синхронізації';

  @override
  String permissionBridge(String name) {
    return 'Використовувати підключення $name';
  }

  @override
  String get permissionGrantAction => 'Дозволити';

  @override
  String get permissionsEmpty => 'Жодних дозволів не було запитано.';

  @override
  String devicesCount(int count) {
    return '$count пристрої';
  }

  @override
  String get settingsBackgroundNotifications => 'Фоновий режим та сповіщення';

  @override
  String get settingsInstallation => 'Встановлення';

  @override
  String backgroundSummaryEvery(String state, int hours) {
    return '$state · кожні $hours год';
  }

  @override
  String get backgroundSummaryOn => 'Увімк.';

  @override
  String get backgroundSummaryOff => 'Вимк.';

  @override
  String get backgroundSummaryAndroidOnly => 'Доступно на Android';

  @override
  String get installerSystemName => 'Системний інсталятор';

  @override
  String get installerShizukuName => 'Shizuku';

  @override
  String get installerRootName => 'Root';

  @override
  String get permissionBannerGranted => 'Доступ до Інтернету дозволено';

  @override
  String get permissionBannerManage => 'Натисніть, щоб керувати дозволами';

  @override
  String get errorGeneric => 'Сталася помилка. Спробуйте ще раз.';

  @override
  String errorRepositoryNotSynced(String repo) {
    return 'Репозиторій $repo ще не синхронізовано. Синхронізуйте його через Знайти застосунки, а потім спробуйте ще раз.';
  }

  @override
  String get errorRepositoryNotSyncedUnknown =>
      'Репозиторій ще не синхронізовано. Синхронізуйте його через Знайти застосунки, а потім спробуйте знову.';

  @override
  String get errorRepoSyncGitUnavailable =>
      'Не вдалося завантажити репозиторій, оскільки Git недоступний на цьому пристрої.';

  @override
  String get errorNetworkFailed =>
      'Не вдалося підключитися до мережі. Перевірте з\'єднання та спробуйте знову.';

  @override
  String get errorGithubRateLimited =>
      'Досягнуто ліміт запитів GitHub API. Додайте GitHub токен у Sources або спробуйте пізніше.';

  @override
  String get errorSourceAuthRequired =>
      'Джерело оновлень потребує автентифікації. Перевірте його акаунт або токен у Sources.';

  @override
  String get errorInvalidProxy =>
      'Неприпустима URL-адреса налаштованого HTTP-проксі. Перевірте налаштування проксі.';

  @override
  String get errorTlsFailed =>
      'Не вдалося встановити безпечне з\'єднання (TLS/сертифікат). Перевірте мережу, системний годинник або налаштування TLS.';

  @override
  String discoverSyncFailedBanner(String alias, String error) {
    return 'Не вдалося синхронізувати $alias. $error';
  }

  @override
  String get discoverSyncFailedUnknown =>
      'Синхронізація не завершилася, тому застосунки не були завантажені. Спробуйте ще раз.';

  @override
  String get autogenApply => 'Додати всі зазначені застосунки';

  @override
  String autogenApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Додано $count застосунку',
      many: 'Додано $count застосунків',
      few: 'Додано $count застосунки',
      one: 'Додано $count застосунок',
    );
    return '$_temp0';
  }

  @override
  String get autogenPackagesToWrite => 'Застосунки для додавання:';

  @override
  String get autogenApplyAction => 'Додати';

  @override
  String autogenSkipCovered(String repo) {
    return 'Вже надається $repo. Ви можете відстежувати цей застосунок замість цього.';
  }

  @override
  String get autogenSkipCoveredUnknown =>
      'Вже надано іншим джерелом. Ви можете відстежувати цю програму замість цього.';

  @override
  String get autogenSkipOther => 'Пропущено';

  @override
  String get autogenOpenExisting => 'Відкрити';

  @override
  String get autogenTrackFailed =>
      'Не вдалося відстежити цю програму. Спробуйте ще раз.';

  @override
  String get fdroidRefreshNeedsPermission =>
      'Оновлення каталогу F-Droid вимагає дозволу на використання F-Droid та підключення до f-droid.org.';

  @override
  String get autogenCandidatesTitle => 'Програми, які ви можете додати';

  @override
  String get webSignInTitle => 'Увійдіть в UpgradeAll';

  @override
  String get webSignInBody =>
      'Введіть токен доступу, встановлений на цьому сервері.';

  @override
  String get webSignInTokenLabel => 'Токен доступу';

  @override
  String get webSignInTokenHint => 'Вставте токен вашого сервера';

  @override
  String get webSignInTokenRequired =>
      'Будь ласка, введіть токен доступу сервера.';

  @override
  String get webSignInAction => 'Увійти';

  @override
  String get webSignOutAction => 'Вийти';

  @override
  String get statusUnknown => 'Невідомо';

  @override
  String get statusUnknownLine => 'Встановлена версія невідома';

  @override
  String unknownStatusWithLatestLine(String latest) {
    return 'Остання $latest · встановлена версія невідома';
  }

  @override
  String get sectionStatusUnknown => 'Статус невідомий';

  @override
  String statusUnknownSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пакунка мають невідомий стан',
      many: '$count пакунків мають невідомий стан',
      few: '$count пакунки мають невідомий стан',
      one: '$count пакунок має невідомий стан',
    );
    return '$_temp0';
  }

  @override
  String get webStaleDataTitle => 'Показуються збережені дані';

  @override
  String webStaleDataBody(String error) {
    return 'Не вдалося оновити з сервера. Натисніть, щоб спробувати ще раз. $error';
  }

  @override
  String get webRetryAction => 'Спробувати ще раз';

  @override
  String get webSignInUnauthorized =>
      'Цей токен не був прийнятий. Перевірте токен доступу, встановлений на сервері.';

  @override
  String get webSignInForbidden =>
      'Цей сервер не дозволяє підключення з вашої мережевої адреси.';

  @override
  String get backupConfirmTitle => 'Відновити резервну копію?';

  @override
  String backupConfirmBody(String source, int count, String created) {
    return '$source містить $count файлів$created.\n\nВідновлення перезапише відповідні файли налаштувань на цьому пристрої. Файли, яких немає в резервній копії, залишаться без змін.';
  }

  @override
  String backupConfirmCreated(String date) {
    return ' (створено $date)';
  }

  @override
  String backupConfirmLocalRecipes(int count) {
    return 'Локальні або згенеровані файли пакета: $count';
  }

  @override
  String get backupConfirmScriptsWarning =>
      'Попередження: ця резервна копія містить скрипти, які можуть виконуватися всередині UpgradeAll:';

  @override
  String backupConfirmPermissions(int count) {
    return 'Надані дозволи у цій резервній копії ($count):';
  }

  @override
  String get backupConfirmRestorePermissions =>
      'Також відновити ці надані дозволи';

  @override
  String get backupCancel => 'Скасувати';

  @override
  String get backupRestoreAction => 'Відновити';

  @override
  String get backupSourceDefault => 'Резервна копія';

  @override
  String backupWarningsTitle(int count) {
    return 'Примітки ($count):';
  }

  @override
  String backupRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлів',
      few: '$count файли',
      one: '$count файл',
    );
    return 'Відновлено: $_temp0.';
  }

  @override
  String backupRestoredSkipped(int count, String skipped) {
    return 'Відновлено $count файли. Пропущено: $skipped.';
  }

  @override
  String backupSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлів',
      few: '$count файли',
      one: '$count файл',
    );
    return 'Резервну копію збережено ($_temp0).';
  }

  @override
  String backupTooLarge(int limit) {
    return 'Резервна копія надто велика, щоб її зберегти або відновити (обмеження $limit МБ).';
  }

  @override
  String get backupPermissionsNotRestored =>
      'Надані дозволи не були відновлені. Поточні дозволи на цьому пристрої збережено.';

  @override
  String get backupFilePermissions => 'Надані дозволи';

  @override
  String get backupFileSources => 'Налаштування джерела додатка';

  @override
  String get backupFileTrackedApps => 'Відстежувані програми';

  @override
  String backupWarningItem(String file, String message) {
    return '$file: $message';
  }

  @override
  String get backupKeptCredentials =>
      'Збережено облікові дані входу, які вже були збережені на цьому пристрої.';

  @override
  String get backupRemovedCredentials =>
      'Облікові дані входу видалено, оскільки резервні копії не включають секрети. Можливо, вам доведеться ввести їх знову після відновлення.';

  @override
  String get backupPossibleSecret =>
      'Цей файл може містити секретний токен доступу. Зберігайте резервну копію приватною та перемістіть токен у захищене сховище.';

  @override
  String get backupPortableSources =>
      'Змінено збережене розташування джерела додатку, щоб цю резервну копію можна було використати на іншому пристрої.';

  @override
  String get backupSkippedLink =>
      'Це посилання на інший файл або папку не було включено до резервної копії.';

  @override
  String get backupSkippedBinary =>
      'Цей файл не було включено до резервної копії, оскільки він не є текстовим файлом.';

  @override
  String get backupWarningUnknown =>
      'Сталася проблема з частиною цієї резервної копії. Перевірте ваші налаштування резервного копіювання та відновлення.';

  @override
  String get backupUnknownDate => 'невідома дата';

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
      'Підтвердьте неверифіковану інсталяцію';

  @override
  String get taskInstallUnverifiedBody =>
      'Цей APK не має опублікованого контрольного числа і не був перевірений як завантажений через HTTPS. Продовжуйте лише, якщо ви довіряєте джерелу.';

  @override
  String get taskInstallUnverifiedConfirm => 'Встановити все одно';

  @override
  String get taskInstallErrorUnverifiedConfirmationRequired =>
      'Потрібне підтвердження, оскільки цей APK не має контрольного числа і не був перевірений через HTTPS.';

  @override
  String get taskInstallErrorPlanMissing =>
      'Це завантаження не можна встановити безпосередньо. Використовуйте «Відкрити за допомогою іншого додатку» або «Зберегти у…».';

  @override
  String get taskInstallErrorSha256Mismatch =>
      'Завантажений файл не пройшов перевірку. Будь ласка, завантажте його ще раз.';

  @override
  String get taskInstallErrorArtifactMissing =>
      'Завантажений файл більше недоступний. Будь ласка, завантажте його ще раз.';

  @override
  String get taskInstallErrorArtifactChanged =>
      'Завантажений файл змінився після завантаження. Будь ласка, завантажте його ще раз.';

  @override
  String get taskInstallErrorTaskNotReady =>
      'Це завантаження більше не очікує на встановлення.';

  @override
  String get taskInstallErrorPermissionRequired =>
      'Дозвольте UpgradeAll встановлювати невідомі програми у налаштуваннях системи, а потім спробуйте знову.';

  @override
  String get taskInstallErrorPackageMismatch =>
      'Цей APK не відповідає імені пакета відстежуваної програми і був заблокований.';

  @override
  String get taskInstallErrorInvalidArtifact =>
      'Завантажений файл не є дійсним APK-пакетом.';

  @override
  String get taskInstallErrorNoHandler =>
      'Жодна програма на цьому пристрої не може відкрити цей файл.';

  @override
  String get taskInstallErrorRootUnavailable =>
      'Доступ до root недоступний. Виберіть інший інсталятор у Налаштуваннях.';

  @override
  String get taskInstallErrorShizukuUnavailable =>
      'Shizuku недоступний або не авторизований. Відкрийте Shizuku або виберіть інший інсталятор у Налаштуваннях.';

  @override
  String get taskOpenWithoutPlanTitle => 'Відкрити іншою програмою?';

  @override
  String get taskOpenWithoutPlanBody =>
      'UpgradeAll не може встановити цей файл безпосередньо. Ви можете спробувати відкрити його іншою програмою. Продовжуйте лише якщо довіряєте джерелу.';

  @override
  String get taskOpenWithoutPlanConfirm =>
      'Відкрити за допомогою іншого додатку';

  @override
  String get taskOpenCancelled => 'Відкриття скасовано.';

  @override
  String get taskInstallPermissionTitle =>
      'Дозвольте UpgradeAll встановлювати програми';

  @override
  String get taskInstallPermissionBody =>
      'Android потребує вашого дозволу перед тим, як UpgradeAll зможе встановлювати програми. Відкрийте налаштування та увімкніть «Дозволити з цього джерела». Після повернення встановлення продовжиться.';

  @override
  String get taskInstallOpenPermissionSettings => 'Відкрити налаштування';

  @override
  String get taskInstallPermissionStillDenied =>
      'UpgradeAll все ще не дозволено встановлювати програми. Ви можете знову відкрити налаштування або зберегти файл.';

  @override
  String get taskInstallPermissionSettingsFailed =>
      'Не вдалося відкрити налаштування Android. Дозвольте UpgradeAll встановлювати невідомі програми у системних налаштуваннях, а потім спробуйте ще раз.';

  @override
  String get setupReviewPermissions => 'Переглянути дозволи';

  @override
  String get downloadAction => 'Завантажити';

  @override
  String updateCheckReadyToDownload(String version) {
    return 'Остання версія $version готова до завантаження';
  }

  @override
  String get updateCheckDownloadReady => 'Оновлення готове до завантаження';

  @override
  String get updateCheckUpToDate => 'Вже оновлено';

  @override
  String get updateCheckNoCandidates => 'Не знайдено версії для завантаження';

  @override
  String permissionsRequiredCount(int count) {
    return '$count потрібні дозволи';
  }

  @override
  String get submittedTask => 'Додано до ваших завдань.';

  @override
  String get permissionsGranted => 'Дозволи надано';

  @override
  String updateChecksFailed(int failed, int total, String detail) {
    return 'Не вдалося перевірити $failed з $total програми. $detail';
  }

  @override
  String get installAvailability => 'Інші способи встановлення';

  @override
  String get httpTimeoutTitle => 'Перевищено час очікування';

  @override
  String get httpTimeoutBody =>
      'Скільки часу чекати відповіді від джерела. Спробуйте 60 секунд при повільному з’єднанні.';

  @override
  String get httpTimeoutUnit => 'с';

  @override
  String get httpTimeoutInvalid => 'Принаймні 1';

  @override
  String httpTimeoutSeconds(int seconds) {
    return '$seconds с';
  }

  @override
  String get sourcesAccess => 'Дозволи та пристрої';

  @override
  String get webdavSaveFailed => 'Не вдалося зберегти налаштування WebDAV.';

  @override
  String get webSignInUnreachable =>
      'Не вдалося зв’язатися із сервером. Переконайтеся, що він запущений, і спробуйте ще раз.';

  @override
  String get autogenPasteUrlBody =>
      'Заповніть форму за посиланням з GitHub або GitLab';

  @override
  String get addPackageUnknownBody =>
      'Перевірте посилання або додайте додаток іншим способом нижче.';

  @override
  String get settingsNetworkTls => 'Сервер, мережа та TLS';

  @override
  String get settingsNetworkTlsBody =>
      'Порядок довіри до сертифікатів, власні сертифікати ЦС та локальний RPC сервер';

  @override
  String get networkTlsTitle => 'Сервер, мережа та TLS';

  @override
  String get tlsSectionTitle => 'TLS та сертифікати';

  @override
  String get tlsPriorityTitle => 'Порядок довіри до сертифікатів';

  @override
  String get tlsPriorityBody =>
      'Виберіть, чи довіряти сертифікатам операційної системи (включно з приватними ЦС) або спочатку вбудованим кореневим сертифікатам.';

  @override
  String get tlsPrioritySystem => 'Спочатку система';

  @override
  String get tlsPriorityBuiltin => 'Спочатку вбудовані';

  @override
  String get tlsExtraCaTitle => 'Власні сертифікати ЦС';

  @override
  String get tlsExtraCaBody =>
      'Додайте шляхи до файлів сертифікатів PEM або DER, яким довіряють для HTTPS-запитів.';

  @override
  String get tlsExtraCaEmpty => 'Жодні власні сертифікати ЦС не налаштовані.';

  @override
  String get tlsExtraCaAdd => 'Додати шлях до сертифіката';

  @override
  String get tlsExtraCaAddTitle => 'Додати власний сертифікат ЦС';

  @override
  String get tlsExtraCaPathLabel => 'Шлях до файлу сертифіката';

  @override
  String get tlsExtraCaPathHint => 'Наприклад /etc/ssl/certs/my-ca.pem';

  @override
  String get tlsExtraCaPathInvalid =>
      'Введіть дійсний шлях до файлу сертифіката.';

  @override
  String get tlsSaveAction => 'Зберегти налаштування TLS';

  @override
  String get tlsSaved => 'Налаштування TLS збережено.';

  @override
  String get serverSectionTitle => 'Локальний RPC сервер';

  @override
  String get serverUnavailableNote =>
      'Керування локальним RPC сервером доступне лише під час роботи з локальним екземпляром getter.';

  @override
  String serverStatusRunning(String address) {
    return 'Працює на $address';
  }

  @override
  String get serverStatusStopped => 'Зупинено';

  @override
  String get serverStartAction => 'Запустити';

  @override
  String get serverStopAction => 'Зупинити';

  @override
  String get serverExposeTitle => 'Відкрити у локальній мережі';

  @override
  String get serverExposeBody =>
      'Слухати на всіх мережевих інтерфейсах (0.0.0.0), а не лише на localhost.';

  @override
  String get serverAdvancedToggle => 'Розширена адреса та токен';

  @override
  String get serverBindLabel => 'Прив\'язати адресу (необов\'язково)';

  @override
  String get serverBindHint => '127.0.0.1:7420 або 0.0.0.0:7420';

  @override
  String get serverBindInvalid =>
      'Введіть дійсну адресу host:port (наприклад, 127.0.0.1:7420 або [::1]:7420).';

  @override
  String get serverTokenLabel =>
      'Спільний токен аутентифікації (необов\'язково)';

  @override
  String get serverTokenHint => 'Залиште пустим, щоб зберегти поточний токен';

  @override
  String get serverTokenConfigured =>
      'Налаштовано спільний токен аутентифікації.';

  @override
  String get serverTokenClear => 'Очистити токен';

  @override
  String get serverAllowlistTitle => 'Обмежити за списком дозволених IP';

  @override
  String get serverAllowlistBody =>
      'Приймати RPC-з\'єднання лише з перелічених IP-адрес або CIDR-діапазонів.';

  @override
  String get serverAllowlistEmpty => 'Зараз жодних дозволених IP не додано.';

  @override
  String get serverAllowlistAdd => 'Додати IP або підмережу';

  @override
  String get serverAllowlistAddTitle => 'Додати дозволений IP або CIDR';

  @override
  String get serverAllowlistInputLabel => 'IP-адреса або CIDR';

  @override
  String get serverAllowlistInputHint => '192.168.1.0/24 або 10.0.0.5';

  @override
  String get serverAllowlistInvalid =>
      'Введіть дійсну IPv4/IPv6 адресу або діапазон CIDR.';

  @override
  String get serverSaveAction => 'Зберегти налаштування сервера';

  @override
  String get serverSaved => 'Налаштування сервера збережено.';

  @override
  String get serverSavedRestartNote =>
      'Налаштування сервера збережено. Перезапустіть сервер, щоб застосувати зміни.';

  @override
  String get backupConfirmPreferences =>
      'Включає налаштування додатка (тема, мова, тайм-аут). Паролі та токени ніколи не включаються.';

  @override
  String get backupReplaceModeTitle => 'Замінити існуючу конфігурацію';

  @override
  String get backupReplaceModeBody =>
      'Видаляє локальні файли конфігурації, яких немає у цій резервній копії. Залиште вимкненим для безпечного злиття.';

  @override
  String get backupReplaceConfirmTitle => 'Замінити існуючу конфігурацію?';

  @override
  String get backupReplaceConfirmBody =>
      'Це видалить локальні файли конфігурації, яких немає в резервній копії. Паролі та токени не будуть змінені. Продовжити?';

  @override
  String get backupReplaceConfirmAction => 'Замінити та відновити';

  @override
  String backupRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Видалено $count зайвого файла.',
      many: 'Видалено $count зайвих файлів.',
      few: 'Видалено $count зайві файли.',
      one: 'Видалено $count зайвий файл.',
    );
    return '$_temp0';
  }

  @override
  String get backupPreferencesRestored => 'Налаштування додатка відновлено.';

  @override
  String get webdavDesktopPasswordNote =>
      'На робочому столі пароль WebDAV зберігається в пам\'яті для цієї сесії й ніколи не включається в резервні копії.';

  @override
  String get backupConfirmOtherPermission => 'Інший дозвіл';

  @override
  String get readyToInstall => 'Готово до встановлення';

  @override
  String get abiMismatchTitle => 'Неправильна архітектура пакета';

  @override
  String abiMismatchAndroid(String abi, String abis) {
    return 'Цей пакет UpgradeAll не містить бібліотеки getter для архітектури цього пристрою. Архітектура пристрою: $abi (підтримуються: $abis). Завантажте APK UpgradeAll для $abi, або універсальний APK.';
  }

  @override
  String abiMismatchLinux(String arch) {
    return 'Цей пакет UpgradeAll не відповідає архітектурі цього пристрою, тому getter не може запуститися. Архітектура пристрою: $arch. Завантажте UpgradeAll-$arch.AppImage.';
  }

  @override
  String get discoverAppsAction => 'Знайти додатки';

  @override
  String get sourcesManagementTooltip => 'Керувати джерелами';

  @override
  String get libraryLastCheckedJustNow => 'Остання перевірка: щойно';

  @override
  String libraryLastCheckedMinutes(int minutes) {
    return 'Остання перевірка: $minutes хв тому';
  }

  @override
  String libraryLastCheckedHours(int hours) {
    return 'Остання перевірка: $hours год тому';
  }

  @override
  String get libraryLastCheckedNotYet => 'Ще не перевірялося';

  @override
  String libraryInProgressHeader(int count) {
    return 'Виконується - $count';
  }

  @override
  String libraryUpdatesAvailableBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Доступно оновлень: $count',
      one: 'Доступне 1 оновлення',
    );
    return '$_temp0';
  }

  @override
  String libraryUpToDateHeader(int count) {
    return 'Актуально - $count';
  }

  @override
  String libraryAllAppsHeader(int count) {
    return 'Додатки - $count';
  }

  @override
  String libraryRecentTasksHeader(int count) {
    return 'Останні завдання - $count';
  }

  @override
  String get librarySortName => 'Сортування: Назва';

  @override
  String get librarySortStatus => 'Сортування: Статус';

  @override
  String get librarySortSource => 'Сортування: Джерело';

  @override
  String get discoverSearchOrPasteHint =>
      'Пошук додатків або вставка URL GitHub / GitLab / F-Droid';

  @override
  String get discoverDirectAddTitle => 'Додати зі вставленого URL або ID';

  @override
  String get discoverDirectAddAction => 'Додати зараз';

  @override
  String get discoverScanInstalledApps => 'Сканувати встановлені';

  @override
  String get discoverStarredTitle => 'Обрані репозиторії';

  @override
  String get discoverStarredEmpty => 'Обраних репозиторіїв не знайдено.';

  @override
  String get discoverStarredLoadMore => 'Завантажити ще';

  @override
  String get discoverStarredAdded => 'Додано';

  @override
  String get discoverStarredAdd => 'Додати';

  @override
  String discoverBindPatTitle(String provider) {
    return 'Прив\'язати акаунт $provider (PAT)';
  }

  @override
  String get discoverBindPatBody =>
      'Прив\'яжіть токен лише для читання, щоб переглядати обрані репозиторії та підвищити ліміти API.';

  @override
  String discoverBindPatRejectedBody(String provider) {
    return 'Збережений токен відхилено $provider. Прив\'яжіть новий PAT лише для читання.';
  }

  @override
  String get discoverBindPatButton => 'Прив\'язати PAT';

  @override
  String get discoverChangePatButton => 'Оновити PAT';

  @override
  String discoverCreatePatLink(String provider) {
    return 'Створити токен лише для читання в $provider';
  }

  @override
  String get discoverPatFieldLabel => 'Особистий токен доступу (PAT)';

  @override
  String get discoverGitlabHostLabel => 'Хост GitLab (необов\'язково)';

  @override
  String get discoverGitlabHostHint => 'https://gitlab.com';

  @override
  String discoverPatSaved(String provider) {
    return 'Токен $provider збережено';
  }

  @override
  String get tokenScopesCheckButton => 'Перевірити права';

  @override
  String tokenScopesDialogTitle(String provider) {
    return 'Права токена $provider';
  }

  @override
  String get tokenScopesInfoTooltip => 'Показати сирі ID прав';

  @override
  String get tokenScopesRawIdsHeader => 'Сирі ID прав';

  @override
  String get tokenScopesAccountLabel => 'Акаунт';

  @override
  String get tokenScopesTokenNameLabel => 'Назва токена';

  @override
  String get tokenScopesTokenKindLabel => 'Тип токена';

  @override
  String get tokenScopesKindFineGrained => 'Гранулярний PAT';

  @override
  String get tokenScopesKindClassic => 'Класичний PAT';

  @override
  String get tokenScopesKindGitlab => 'GitLab PAT';

  @override
  String get tokenScopesRateLimitLabel => 'Ліміт API';

  @override
  String tokenScopesRateLimitValue(int remaining, int limit) {
    return 'Залишилось $remaining / $limit';
  }

  @override
  String get tokenScopesExpiresLabel => 'Закінчується';

  @override
  String get tokenScopesStatusLabel => 'Статус';

  @override
  String get tokenScopesStatusActive => 'Активний';

  @override
  String get tokenScopesStatusRevoked => 'Відкликаний';

  @override
  String get tokenScopesStatusInactive => 'Неактивний';

  @override
  String get tokenScopesPermissionsHeader => 'Права';

  @override
  String get tokenScopesStarredAccessGranted =>
      'Читання обраних репозиторіїв (перевірено)';

  @override
  String get tokenScopesStarredAccessDenied =>
      'Немає доступу до обраних репозиторіїв';

  @override
  String get tokenScopesNoRawIds =>
      'Немає явних заголовків OAuth Scope (гранулярний токен)';

  @override
  String get scopeDescReadApi => 'Доступ до API лише для читання';

  @override
  String get scopeDescApi => 'Повний доступ до API (читання/запис)';

  @override
  String get scopeDescReadUser => 'Читання профілю користувача';

  @override
  String get scopeDescReadRepository => 'Читання вмісту репозиторію';

  @override
  String get scopeDescReadRegistry => 'Читання реєстру контейнерів';

  @override
  String get scopeDescRepo =>
      'Повний контроль над публічними та приватними репозиторіями';

  @override
  String get scopeDescPublicRepo => 'Доступ до публічних репозиторіїв';

  @override
  String get scopeDescReadOrg => 'Читання даних організації';

  @override
  String get scopeDescReadPackages => 'Читання пакетів';

  @override
  String get scopeDescStarringRead => 'Читання обраних репозиторіїв';

  @override
  String get scopeDescPublicReadOnly => 'Лише читання публічних репозиторіїв';

  @override
  String get scopeDescOther => 'Інше право';

  @override
  String get sourceGroupAppStores => 'Магазини додатків';

  @override
  String get sourceGroupCodeHosting => 'Хостинг коду';

  @override
  String get copiedToClipboard => 'Скопійовано до буфера обміну';

  @override
  String get checkUpdates => 'Перевірити оновлення';

  @override
  String get taskInstallOpenSettings => 'Відкрити налаштування';

  @override
  String get libraryEmptyTitle => 'Відстежуваних додатків ще немає';

  @override
  String get unsavedChangesTitle => 'Незбережені зміни';

  @override
  String get unsavedChangesBody => 'Зберегти зміни перед виходом?';

  @override
  String get unsavedChangesSaveAndLeave => 'Зберегти і вийти';

  @override
  String get unsavedChangesDiscardAndLeave => 'Вийти без збереження';

  @override
  String get unsavedChangesKeepEditing => 'Продовжити редагування';

  @override
  String get sectionUnusedDependencies => 'Unused dependencies';

  @override
  String unusedDependenciesCount(int count) {
    return 'Unused dependencies ($count)';
  }

  @override
  String get unusedDependencySubtitle =>
      'Більше не потрібно жодному застосунку';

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
    return 'Буде видалено невикористовувані залежності ($count), які більше не потрібні жодному встановленому застосунку.';
  }

  @override
  String uninstallDependencyDone(String name) {
    return 'Uninstalled $name';
  }

  @override
  String uninstallAllDone(int count) {
    return 'Видалено невикористовуваних залежностей: $count';
  }

  @override
  String keepDependencyDone(String name) {
    return '$name збережено як встановлене вручну';
  }

  @override
  String get detailDependencies => 'Dependencies';

  @override
  String get detailRequiredBy => 'Required by';

  @override
  String get autoInstalledDependencyBadge =>
      'Автоматично встановлено як залежність';

  @override
  String get keepAsManualAction => 'Зберегти як встановлене вручну';

  @override
  String get dependencyMissing => 'Not installed';

  @override
  String get dependencyConflictTitle => 'Version dependency conflict';

  @override
  String get telegramSourceTitle => 'Джерело каналу Telegram';

  @override
  String get telegramSourceSubtitle =>
      'Subscribe to public or joined private Telegram channels as software sources.';

  @override
  String get telegramModeMtprotoRecommended => 'Режим MTProto (Рекомендовано)';

  @override
  String get telegramModeAnonymousPublic => 'Анонімний публічний режим';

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
  String get telegramSignOutButton => 'Вийти';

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
    return 'Джерела для $platform ($count)';
  }

  @override
  String get sourcesAllPlatforms => 'Джерела програм';

  @override
  String get sourcesOtherPlatformRepositories =>
      'Репозиторії для інших платформ';

  @override
  String get discoverPlatformFilter => 'Фільтрувати за платформою';

  @override
  String get discoverAllPlatforms => 'Усі платформи';

  @override
  String get syspkgTitle => 'Системні менеджери пакетів';

  @override
  String get syspkgDescription =>
      'Зчитує встановлене ПЗ безпосередньо з локальних баз пакетів і перевіряє оновлення без прав адміністратора.';

  @override
  String get syspkgAllPlatforms => 'Усі платформи';

  @override
  String get syspkgDetected => 'Виявлено';

  @override
  String get syspkgNotDetected => 'Не виявлено';

  @override
  String get syspkgCheckUpdates => 'Перевірити оновлення';

  @override
  String get syspkgSearch => 'Пошук встановлених пакетів';

  @override
  String get syspkgUpdatesOnly => 'Лише оновлення';

  @override
  String get syspkgNoManagers =>
      'На цьому пристрої не виявлено менеджерів пакетів.';

  @override
  String get syspkgEmpty => 'Немає відповідних пакетів.';

  @override
  String get syspkgInstall => 'Встановити';

  @override
  String get syspkgUpgrade => 'Оновити';

  @override
  String get syspkgPackageName => 'Назва пакета';

  @override
  String get syspkgScopeUser => 'Поточний користувач';

  @override
  String get syspkgScopeSystem => 'Уся система';

  @override
  String get syspkgPermissionNotice =>
      'Операція починається без прав адміністратора. Якщо доступ заборонено, система запитає авторизацію.';

  @override
  String syspkgInstallPackage(String package) {
    return 'Встановити $package';
  }

  @override
  String syspkgUpgradePackage(String package) {
    return 'Оновити $package';
  }

  @override
  String syspkgSuccess(String package) {
    return 'Операцію для $package завершено.';
  }

  @override
  String syspkgSuccessElevated(String package, String method) {
    return 'Операцію для $package завершено з авторизацією через $method.';
  }

  @override
  String syspkgFailed(String package) {
    return 'Не вдалося виконати операцію для $package.';
  }

  @override
  String syspkgVersionUpdate(String current, String latest) {
    return '$current → $latest';
  }

  @override
  String syspkgInstalledVersion(String current) {
    return 'Встановлено: $current';
  }

  @override
  String get syspkgFreeBsdPorts => 'Порти FreeBSD';

  @override
  String get platformFreeBsd => 'FreeBSD';

  @override
  String get remoteHostsTitle => 'Віддалені хости';

  @override
  String get remoteHostsSubtitle =>
      'Перевірка оновлень, залежності, завантаження та встановлення на інших машинах через SSH';

  @override
  String get remoteHostAdd => 'Додати віддалений хост';

  @override
  String get remoteHostEdit => 'Змінити віддалений хост';

  @override
  String get remoteHostDelete => 'Видалити віддалений хост';

  @override
  String get remoteHostsEmpty => 'Віддалених хостів ще немає';

  @override
  String get remoteHostLabel => 'Назва';

  @override
  String get remoteHostAddress => 'Хост';

  @override
  String get remoteHostPort => 'Порт';

  @override
  String get remoteHostUser => 'Ім\'я користувача';

  @override
  String get remoteHostCredential => 'Ключ SSH';

  @override
  String get remoteHostCredentialDefault => 'Типові ключі SSH та агент';

  @override
  String get remoteShellCommand => 'Власна команда віддаленої оболонки';

  @override
  String get remoteShellCommandHint =>
      'Необов\'язково. Будь-яка команда, що виконує щось на віддаленому хості, наприклад: tailscale ssh user@host';

  @override
  String get remoteHostCacheDir => 'Віддалений каталог кешу';

  @override
  String get remoteHostCacheDirHint =>
      'Необов\'язково. Залиште порожнім, щоб використати каталог кешу віддаленої системи';

  @override
  String get remoteHostDataDir => 'Віддалений каталог даних getter';

  @override
  String get remoteOperation => 'Операція';

  @override
  String get remoteOpCheck => 'Перевірити оновлення';

  @override
  String get remoteOpDeps => 'Показати залежності';

  @override
  String get remoteOpDepclean => 'Прибрати невикористовувані залежності';

  @override
  String get remoteOpDownload => 'Завантажити';

  @override
  String get remoteOpInstall => 'Встановити або оновити';

  @override
  String get remotePackageId => 'ID пакета';

  @override
  String get remoteCustomArgs => 'Власні аргументи getter';

  @override
  String get remoteCustomArgsHint =>
      'Необов\'язково. Замінює операцію, наприклад: app check category/package';

  @override
  String get remoteEphemeral =>
      'Після виконання видалити тимчасовий getter з віддаленого хоста';

  @override
  String get remoteRun => 'Виконати на віддаленому хості';

  @override
  String get remoteResult => 'Результат';

  @override
  String get remoteSave => 'Зберегти';

  @override
  String get remoteCancel => 'Скасувати';

  @override
  String get diagDownloadIntegrityFailed =>
      'Завантажений файл не пройшов перевірку цілісності й був видалений. Спробуйте завантажити ще раз.';

  @override
  String get appimageTitle => 'AppImage';

  @override
  String get appimageDescription =>
      'Відстежуйте файли AppImage на цьому комп’ютері, переглядайте їхню версію та оновлюйте їх заміною файлу. Права адміністратора не потрібні.';

  @override
  String get appimageAdd => 'Додати AppImage…';

  @override
  String get appimageFileTypeLabel => 'Файли AppImage';

  @override
  String get appimageScan => 'Сканувати знову';

  @override
  String get appimageFound => 'Знайдено на цьому комп’ютері';

  @override
  String appimageScannedFolders(String dirs) {
    return 'Перевірені папки: $dirs';
  }

  @override
  String get appimageNoFound =>
      'У цих папках не знайдено нових файлів AppImage. Натисніть «Додати AppImage…», щоб вибрати файл будь-де.';

  @override
  String get appimageAddFound => 'Додати';

  @override
  String get appimageTracked => 'Відстежувані AppImage';

  @override
  String get appimageEmpty => 'Поки немає відстежуваних AppImage.';

  @override
  String appimageVersion(String version) {
    return 'Версія: $version';
  }

  @override
  String get appimageUnknownVersion => 'Невідомо';

  @override
  String appimageAdded(String name) {
    return 'Додано: $name.';
  }

  @override
  String get appimageBindSource => 'Вибрати джерело';

  @override
  String appimageBoundTo(String source) {
    return 'Джерело: $source';
  }

  @override
  String get appimageUnbound => 'Джерело ще не вибрано';

  @override
  String get appimageSuggested =>
      'Заповнено за даними про оновлення, записаними в цьому AppImage.';

  @override
  String get appimageSourceKind => 'Тип джерела';

  @override
  String get appimageKindGitea => 'Codeberg / Gitea / Forgejo';

  @override
  String get appimageKindPackage => 'Пакунок у доданому джерелі';

  @override
  String get appimageKindUrl => 'Пряме посилання на завантаження';

  @override
  String get appimageOwner => 'Власник';

  @override
  String get appimageRepo => 'Репозиторій';

  @override
  String get appimageApiBaseUrl => 'Базова URL-адреса API (необов’язково)';

  @override
  String get appimagePackageId => 'ID пакунка';

  @override
  String get appimageRepositoryId => 'ID джерела (необов’язково)';

  @override
  String get appimageUrl => 'Посилання на завантаження .AppImage';

  @override
  String get appimageInclude =>
      'Фільтр назви файлу (регулярний вираз, необов’язково)';

  @override
  String get appimageSave => 'Зберегти';

  @override
  String get appimageCancel => 'Скасувати';

  @override
  String get appimageUnbind => 'Прибрати джерело';

  @override
  String get appimageCheck => 'Перевірити оновлення';

  @override
  String get appimageCheckAll => 'Перевірити оновлення всіх';

  @override
  String get appimageUpdate => 'Оновити';

  @override
  String get appimageRemove => 'Не відстежувати';

  @override
  String appimageUpdateAvailable(String version) {
    return 'Доступне оновлення: $version';
  }

  @override
  String get appimageUpToDate => 'Оновлень немає';

  @override
  String appimageUpdated(String version) {
    return 'Оновлено до $version.';
  }

  @override
  String get appimageNoMatchingAsset =>
      'У джерелі немає .AppImage для цієї архітектури.';

  @override
  String get appimageNotWritable =>
      'Папка з цим файлом недоступна для запису, тому файл не було замінено.';

  @override
  String get appImageInstallTitle => 'Встановити UpgradeAll?';

  @override
  String get appImageInstallBody =>
      'UpgradeAll запущено прямо із завантаженого файлу. Встановити його для вашого облікового запису? Його буде скопійовано до вашої особистої теки програм і додано до меню програм, а потім він зможе оновлювати себе сам. Початковий файл залишиться на місці.';

  @override
  String get appImageInstallAction => 'Встановити';

  @override
  String get appImageInstallNotNow => 'Не зараз';

  @override
  String get appImageInstallDontAskAgain => 'Більше не питати';

  @override
  String get appImageInstalledTitle => 'UpgradeAll встановлено';

  @override
  String get appImageInstalledBody =>
      'UpgradeAll скопійовано до вашої особистої теки програм і додано до меню програм. Відкрити встановлену копію зараз?';

  @override
  String get appImageInstalledLaunch => 'Відкрити встановлену копію';

  @override
  String get appImageInstalledLater => 'Не зараз';

  @override
  String appImageInstallFailed(String error) {
    return 'Не вдалося встановити UpgradeAll: $error';
  }

  @override
  String get appImageUninstall => 'Видалити встановлену копію';

  @override
  String get appImageUninstallSubtitle =>
      'Видаляє встановлений AppImage, його пункт у меню програм та піктограму';

  @override
  String get appImageUninstallBody =>
      'Буде видалено встановлений AppImage, його пункт у меню програм та піктограму. Файл, який ви завантажили спочатку, видалено не буде.';

  @override
  String get appImageUninstallAction => 'Видалити';

  @override
  String get appImageUninstalled => 'Встановлену копію UpgradeAll видалено';

  @override
  String get appImageUpdatedRestart =>
      'UpgradeAll оновлено. Перезапустіть його, щоб скористатися новою версією.';

  @override
  String get appImageUpdateNotWritable =>
      'Доступна нова версія UpgradeAll, але тека, де він міститься, недоступна для запису, тому його не замінено.';

  @override
  String get appImageUpdateVerificationFailed =>
      'Завантажене оновлення UpgradeAll не пройшло перевірку і не було встановлено.';

  @override
  String get syspkgRefreshMetadata => 'Оновити джерела';

  @override
  String syspkgRefreshConfirmTitle(String manager) {
    return 'Оновити $manager';
  }

  @override
  String syspkgRefreshSuccess(String manager) {
    return 'Метадані для $manager оновлено.';
  }

  @override
  String syspkgRefreshSuccessElevated(String manager, String method) {
    return 'Метадані для $manager оновлено з авторизацією через $method.';
  }

  @override
  String syspkgRefreshFailed(String manager) {
    return 'Не вдалося оновити метадані для $manager.';
  }

  @override
  String get syspkgScopeInstalled => 'Встановлені';

  @override
  String get syspkgScopeAll => 'Усі доступні';

  @override
  String get syspkgSearchAll => 'Пошук серед усіх доступних пакунків';

  @override
  String get syspkgSearchAllPrompt =>
      'Введіть ключове слово для пошуку серед усіх доступних пакунків.';

  @override
  String get syspkgInstalledBadge => 'Встановлено';

  @override
  String get settingsGetterDaemon => 'Фонова служба getter';

  @override
  String get getterDaemonAutoStart => 'Автоматично запускати getter';

  @override
  String get getterDaemonAutoStartBody =>
      'Автоматично запускає фонову службу getter, якщо вона не запущена. Це власне налаштування getter daemon.auto_start.';

  @override
  String get webuiPort => 'Порт вебінтерфейсу';

  @override
  String get webuiPortBody =>
      'Порт, який використовує засіб запуску вебінтерфейсу UpgradeAll. Типово: 6262.';

  @override
  String get webuiPortInvalid => 'Введіть порт від 1 до 65535.';

  @override
  String get webuiPortUseDefault => 'Типовий';

  @override
  String get getterDaemonNotRunning => 'Фонова служба getter не запущена';

  @override
  String get getterDaemonNotRunningBody =>
      'Автозапуск вимкнено, і демон getter не запущений.';

  @override
  String get getterDaemonStartOnce => 'Запустити один раз';

  @override
  String get getterDaemonStartHint =>
      'Ви також можете запустити getter daemon самостійно або доручити це менеджеру служб, як-от systemd чи launchd.';

  @override
  String getterDaemonStartFailed(String error) {
    return 'Не вдалося запустити фонову службу getter: $error';
  }

  @override
  String get uninstallSelf => 'Видалити UpgradeAll';

  @override
  String get uninstallSelfSubtitle => 'Видаляє UpgradeAll із цього пристрою';

  @override
  String get uninstallSelfTitle => 'Видалити UpgradeAll?';

  @override
  String get uninstallSelfBody =>
      'UpgradeAll буде видалено разом із ярликами в меню «Пуск» і на робочому столі. Ваші дані збережуться, якщо ви не вирішите їх видалити.';

  @override
  String get uninstallSelfDeleteData => 'Також видалити мої дані';

  @override
  String get uninstallSelfKeepDataHint =>
      'Налаштування, відстежувані застосунки та завантажені файли';

  @override
  String get uninstallSelfAction => 'Видалити';

  @override
  String uninstallSelfFailed(String error) {
    return 'Не вдалося видалити UpgradeAll: $error';
  }

  @override
  String get windowsInstallTitle => 'Установити UpgradeAll?';

  @override
  String get windowsInstallBody =>
      'UpgradeAll запущено не з папки, куди його було встановлено. Установити його для вашого облікового запису? Його буде встановлено у вашу особисту папку програм і додано до меню «Пуск», після чого він зможе оновлюватися сам. Права адміністратора не потрібні.';

  @override
  String get windowsInstallAction => 'Установити';

  @override
  String get windowsInstallNotNow => 'Не зараз';

  @override
  String get windowsInstallDontAskAgain => 'Більше не питати';

  @override
  String get windowsInstalling => 'Завантаження інсталятора UpgradeAll…';

  @override
  String windowsInstallFailed(String error) {
    return 'Не вдалося встановити UpgradeAll: $error';
  }

  @override
  String get windowsUpdatingRestart =>
      'UpgradeAll зараз закриється та встановить оновлення. Після завершення оновлення він відкриється знову.';

  @override
  String get windowsUpdateVerificationFailed =>
      'Завантажене оновлення UpgradeAll не пройшло перевірку й не було встановлено.';

  @override
  String get discoverStoreEmpty => 'У цьому магазині поки немає застосунків.';

  @override
  String discoverPatSet(String provider) {
    return 'PAT для $provider налаштовано';
  }

  @override
  String get discoverRemovePatButton => 'Видалити PAT';

  @override
  String get discoverCategoryWindowsApps => 'Програми Windows';

  @override
  String get discoverCategoryMacosApps => 'Програми macOS';

  @override
  String platformPackageEscalatedNotice(String method) {
    return 'Виконано з правами системного адміністратора ($method).';
  }

  @override
  String get selfInstallManagedExternally =>
      'Керується зовнішнім менеджером пакунків; самовстановлення вимкнено';

  @override
  String get uninstallSelfLinuxBody =>
      'UpgradeAll, його пункт меню та піктограму буде видалено. Ваші дані збережуться, якщо ви не вирішите їх видалити.';

  @override
  String get uninstallSelfMacBody =>
      'UpgradeAll буде переміщено в Кошик. Ваші дані збережуться, якщо ви не вирішите їх видалити.';

  @override
  String get uninstallSelfAndroidBody =>
      'Android попросить підтвердити видалення UpgradeAll.';

  @override
  String get uninstallSelfAndroidDataNote =>
      'На наступному екрані ви зможете вибрати, чи зберігати дані UpgradeAll.';

  @override
  String get clearCache => 'Очистити кеш';

  @override
  String clearCacheSubtitle(String size) {
    return 'Розмір кешу: $size';
  }

  @override
  String get clearCacheSubtitleUnknown =>
      'Звільняє місце, зайняте тимчасовими файлами';

  @override
  String clearCacheDone(String size) {
    return 'Кеш очищено. Розмір кешу: $size';
  }

  @override
  String clearCacheFailed(String error) {
    return 'Не вдалося очистити кеш: $error';
  }

  @override
  String get settingsTelemetry => 'Діагностика та звіти про збої';

  @override
  String get settingsTelemetryBody =>
      'Надсилати дані про використання та продуктивність, а також звіти про збої, щоб покращувати UpgradeAll';

  @override
  String get settingsTelemetrySaveFailed =>
      'Не вдалося змінити налаштування діагностики та звітів про збої';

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
