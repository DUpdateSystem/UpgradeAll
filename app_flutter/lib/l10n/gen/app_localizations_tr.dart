// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'UpgradeAll';

  @override
  String get navUpdates => 'Güncellemeler';

  @override
  String get navLibrary => 'Kütüphane';

  @override
  String get navTasks => 'Görevler';

  @override
  String get navSources => 'Kaynaklar';

  @override
  String get settings => 'Ayarlar';

  @override
  String get addPackage => 'Uygulama ekle';

  @override
  String updatesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count güncelleme mevcut',
      one: '1 güncelleme mevcut',
      zero: 'Tüm uygulamalar güncel',
    );
    return '$_temp0';
  }

  @override
  String get updateAll => 'Tümünü güncelle';

  @override
  String updateSelected(int count) {
    return 'Güncelle ($count)';
  }

  @override
  String get selectPackages => 'Uygulamaları seç';

  @override
  String get selectAll => 'Tümünü seç';

  @override
  String get cancelSelection => 'Seçimi iptal et';

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seçildi',
      zero: 'Uygulamaları seç',
    );
    return '$_temp0';
  }

  @override
  String get needsPermissions => 'İzin gerekiyor';

  @override
  String get needsPermissionsBody =>
      'Tümünü güncelle bunları atlar. Dahil etmek için işaretleyin.';

  @override
  String permissionNew(String names) {
    return 'Yeni izinler: $names';
  }

  @override
  String get freeNetworkPermission =>
      'Uygulama betikleri için İnternet erişimi';

  @override
  String get autoSelected => 'Tümünü güncelle tarafından otomatik seçildi';

  @override
  String get checking => 'Kontrol ediliyor…';

  @override
  String get queued => 'Kuyruğa alındı';

  @override
  String get downloading => 'İndiriliyor';

  @override
  String get installing => 'Yükleniyor';

  @override
  String get waitingUser => 'Kurulumu onayla';

  @override
  String get done => 'Tamamlandı';

  @override
  String get failed => 'Başarısız';

  @override
  String get cancelled => 'İptal edildi';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String progressBytes(String current, String total) {
    return '$current / $total';
  }

  @override
  String get checkForUpdates => 'Güncellemeleri kontrol et';

  @override
  String get sectionAvailable => 'Mevcut güncellemeler';

  @override
  String get sectionPinned => 'Sabitlendi';

  @override
  String get sectionAttention => 'Dikkat gerektiriyor';

  @override
  String get sectionUpToDate => 'Güncel';

  @override
  String summaryNotInstalled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paket kurulmamış',
      one: '1 paket kurulmamış',
    );
    return '$_temp0';
  }

  @override
  String get updateStatusUnknown => 'Durum bilinmiyor';

  @override
  String summaryUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paketin durumu bilinmiyor',
      one: '1 paketin durumu bilinmiyor',
    );
    return '$_temp0';
  }

  @override
  String showUpToDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count güncel paketi göster',
      one: '1 güncel paketi göster',
    );
    return '$_temp0';
  }

  @override
  String get getterUnavailable => 'Uygulama listeniz yüklenemedi';

  @override
  String get startupDiagnostics => 'Başlangıç sorunları';

  @override
  String get setUpInstalledApps => 'Yüklü uygulamaları ayarla';

  @override
  String get setUpInstalledAppsBody =>
      'UpgradeAll\'in takip etmesi için yüklü uygulamaları seçin';

  @override
  String get importLegacy => 'UpgradeAll 0.x\'den içe aktar';

  @override
  String get importLegacyBody =>
      'Takip edilen uygulamaları geri yükle ve geçiş raporlarını incele';

  @override
  String get legacyRecoveryNote =>
      'Eski veritabanınız ve tercihleriniz hâlâ bu cihazda duruyor. Kaynak izinlerini gözden geçirin, tekrar oturum açın ve WebDAV şifrenizi yeniden girin. Otomatik kurulum ve özel indirme ayarları taşınmadı.';

  @override
  String get searchPackages => 'Uygulamalarda ara';

  @override
  String get filterAll => 'Tümü';

  @override
  String get filterUpdates => 'Güncellemeler';

  @override
  String get filterPinned => 'Sabitlendi';

  @override
  String get filterNetwork => 'Ağ';

  @override
  String get filterNotInstalled => 'Yüklü değil';

  @override
  String get platformFilter => 'Platform';

  @override
  String get platformOther => 'Diğer';

  @override
  String get localDevice => 'Bu cihaz';

  @override
  String get remoteDeviceOffline => 'Çevrimdışı';

  @override
  String get libraryEmpty => 'Uygulama eşleşmedi';

  @override
  String get libraryEmptyBody =>
      'Başka bir filtre deneyin veya bir uygulama ekleyin.';

  @override
  String installedVersionLine(String installed, String latest) {
    return '$installed yüklü • $latest mevcut';
  }

  @override
  String upToDateLine(String installed) {
    return '$installed yüklü • güncel';
  }

  @override
  String noCandidatesLine(String installed) {
    return '$installed yüklü • yeni sürüm bulunamadı';
  }

  @override
  String get notInstalledLine => 'Yüklü değil';

  @override
  String get versionUnknown => 'bilinmiyor';

  @override
  String get statusAvailable => 'Güncelleme mevcut';

  @override
  String get statusUpToDate => 'Güncel';

  @override
  String get statusNoCandidates => 'Yeni sürüm bulunamadı';

  @override
  String get statusNotInstalled => 'Yüklü değil';

  @override
  String pinnedTo(String version) {
    return 'Sabitlenen $version';
  }

  @override
  String get installedLabel => 'Yüklü';

  @override
  String get latestLabel => 'En Son';

  @override
  String get packageIdLabel => 'Uygulama paket adı';

  @override
  String get detailChangelog => 'Yenilikler';

  @override
  String get detailVersions => 'Sürümler';

  @override
  String get detailSources => 'Kaynaklar';

  @override
  String get detailDiagnostics => 'Kontrol edilecekler';

  @override
  String get detailSecurity => 'Güvenlik bildirimleri';

  @override
  String get noAdvisories => 'Yüklü sürüm için bilinen bir bildirim yok';

  @override
  String get networkAccessRequired => 'Ağ erişimi gerekli';

  @override
  String get update => 'Güncelle';

  @override
  String get checkUpdate => 'Güncellemeyi kontrol et';

  @override
  String get pinVersion => 'Sürümü sabitle';

  @override
  String get unpinVersion => 'Sabitlemeyi kaldır';

  @override
  String get pinDialogTitle => 'Bir sürüme sabitle';

  @override
  String get pinDialogBody =>
      'UpgradeAll, sabitlediğiniz sürümden daha yeni sürümleri önermez.';

  @override
  String noUpdateTask(String status) {
    return 'Şu anda güncellemeye gerek yok.';
  }

  @override
  String get selectPackage => 'Ayrıntıları görmek için bir uygulama seçin';

  @override
  String get tasksEmpty => 'Görev yok';

  @override
  String get tasksEmptyBody =>
      'Güncellemelerden başlatılan indirme ve yüklemeler burada görünür.';

  @override
  String get tasksUnavailable => 'Görevler şu anda mevcut değil';

  @override
  String get tasksActive => 'Etkin';

  @override
  String get tasksFinished => 'Tamamlandı';

  @override
  String get cancel => 'İptal';

  @override
  String get pause => 'Duraklat';

  @override
  String get resume => 'Devam et';

  @override
  String get retry => 'Tekrar dene';

  @override
  String get clearFinished => 'Tamamlananları temizle';

  @override
  String get sourcesRepositories => 'Uygulama kaynakları';

  @override
  String get sourcesRepositoriesBody =>
      'Aynı uygulama birden fazla kaynaktan geldiğinde, yukarıda listelenen kaynak kazanır.';

  @override
  String priority(int value) {
    return 'Öncelik $value';
  }

  @override
  String get sourcesProviders => 'Kaynak türleri';

  @override
  String get sourcesProvidersBody =>
      'UpgradeAll\'in güncellemeleri kontrol edebileceği web siteleri ve hizmet türleri.';

  @override
  String get sourcesGenerate => 'Uygulamaları otomatik ekle';

  @override
  String get sourcesGenerateBody =>
      'Yüklü uygulamaları, F-Droid veya GitHub\'ı tarayın ve ekleyin';

  @override
  String get repositoryLocal => 'Bu cihazda eklendi';

  @override
  String get repositoryOfficial => 'Resmî uygulama kataloğu';

  @override
  String get repositoryAutogen => 'Cihazınızdan oluşturuldu';

  @override
  String get repositoryOther => 'Diğer kaynak';

  @override
  String get loading => 'Yükleniyor…';

  @override
  String get errorTitle => 'Bir şeyler yanlış gitti';

  @override
  String get settingsAppearance => 'Görünüm';

  @override
  String get themeMode => 'Tema';

  @override
  String get themeSystem => 'Sistemi takip et';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get dynamicColor => 'Dinamik renk';

  @override
  String get dynamicColorBody =>
      'Platform sağladığında duvar kağıdı renklerini (Material You) kullan';

  @override
  String get language => 'Dil';

  @override
  String get languageSystem => 'Sistemi takip et';

  @override
  String get settingsUpdates => 'Güncellemeler';

  @override
  String get backgroundChecks => 'Arka plan kontrolleri';

  @override
  String get backgroundChecksBody =>
      'İzlenen uygulamaları periyodik olarak güncellemeler için kontrol et.';

  @override
  String get notifyUpdates => 'Güncellemeler hakkında bildir';

  @override
  String get settingsData => 'Veriler & geçiş';

  @override
  String get nodeIdTitle => 'Bu cihazın düğüm kimliği';

  @override
  String get nodeIdEdit => 'Bu cihazın UUID değerini görüntüle veya değiştir';

  @override
  String get nodeIdRandom => 'Rastgele kimlik oluştur';

  @override
  String get nodeIdConfirm => 'Onayla';

  @override
  String get nodeIdInvalid =>
      'Geçerli bir UUIDv4 girin veya rastgele bir kimlik oluşturun.';

  @override
  String get nodeIdUnavailable =>
      'Mevcut kimlik okunamadı. Değiştirmek için yeni bir kimliği onaylayın.';

  @override
  String get nodeIdError =>
      'Düğüm kimliğiyle ilgili işlem başarısız oldu. Tekrar deneyin.';

  @override
  String get nodeIdSaved => 'Düğüm kimliği kaydedildi.';

  @override
  String get backupNodeIdNote =>
      'Yedekler bu cihazın düğüm kimliğini içerir. Kimliği geri yüklemek isteğe bağlıdır.';

  @override
  String get restoreNodeId => 'Düğüm kimliği geri yüklensin mi?';

  @override
  String get restoreNodeIdHelp => 'Kimliği ne zaman geri yüklemeliyim?';

  @override
  String get restoreNodeIdUse =>
      'Kimliği yalnızca eski cihazı yenisiyle değiştiriyorsanız veya eski cihazı yedekten geri yüklüyorsanız geri yükleyin.';

  @override
  String get nodeIdWarning =>
      'Aynı kimliği iki cihazda kullanmayın. Bu, beklenmedik davranışlara yol açabilir.';

  @override
  String get restoreBackupTitle => 'Yedek geri yüklensin mi?';

  @override
  String get restoreBackupAction => 'Geri yükle';

  @override
  String get restoreBackupBody =>
      'Eşleşen Getter yapılandırma dosyalarının üzerine yazılacak. Yedekte bulunmayan dosyalar korunacak.';

  @override
  String restoreBackupFiles(int count) {
    return '$count dosya';
  }

  @override
  String get logs => 'Günlükler';

  @override
  String get logsEmpty => 'Henüz günlük yok';

  @override
  String get settingsAbout => 'Hakkında';

  @override
  String get aboutBody =>
      'Uygulamalarınızı bir uygulama mağazası gibi güncel tutar.';

  @override
  String get previewBadge => 'Önizleme';

  @override
  String get addPackageInputLabel => 'Bağlantı veya uygulama paket adı';

  @override
  String get addPackageInputHint =>
      'https://github.com/owner/repo · android/app/org.fdroid.fdroid';

  @override
  String addPackageDetected(String provider) {
    return 'Tanınan kaynak: $provider';
  }

  @override
  String get addPackageUnknown => 'Hiçbir kaynak bunu tanımıyor';

  @override
  String get addPackageContinue => 'Devam';

  @override
  String get addPackageOtherWays => 'Eklemenin diğer yolları';

  @override
  String get addScanInstalled => 'Yüklü uygulamaları tarayın';

  @override
  String get addScanInstalledBody =>
      'Bu cihazdaki uygulamaları F-Droid ve diğer kataloglarla eşleştir';

  @override
  String get addFromGithub => 'Bir GitHub deposundan';

  @override
  String get addFromGithubBody => 'owner/repo\'nun sürümlerini takip et';

  @override
  String get devices => 'Cihazlar';

  @override
  String get devicesBody =>
      'Adresi kaydetmek cihaza bağlantı başlatmaz. Adresi kaldırmak eşlemeyi bozmaz.';

  @override
  String get addDevice => 'Cihaz ekle';

  @override
  String get deviceInventory => 'Kayıtlı envanter';

  @override
  String get deviceInventoryUnknown =>
      'Bu cihaz için henüz envanter kaydedilmedi.';

  @override
  String get deviceInventoryEmpty => 'Kayıtlı envanter boş.';

  @override
  String get deviceInventoryError => 'Kayıtlı envanter okunamadı.';

  @override
  String get deviceInventoryStale => 'Bu yerel kopya güncel olmayabilir.';

  @override
  String deviceInventoryCaptured(String time, int revision) {
    return 'Alınma zamanı: $time · Revizyon $revision';
  }

  @override
  String deviceInventoryVersions(String installed, String latest) {
    return 'Yüklü: $installed · En son: $latest';
  }

  @override
  String deviceInventoryEffective(String version) {
    return 'Karşılaştırmada kullanılan yüklü sürüm: $version';
  }

  @override
  String get deviceUnpair => 'Eşlemeyi kaldır';

  @override
  String get deviceUnpairWarning =>
      'Bu cihaz diğer cihazın erişimini iptal edecek ve envanter aboneliğini sonlandıracak. Kayıtlı adresler varsayılan olarak silinir.';

  @override
  String get deviceUnpairKeepAddresses =>
      'Adresleri eşleme bekleyen cihazlar olarak sakla';

  @override
  String get deviceSubscription => 'Envanter aboneliği';

  @override
  String get deviceSubscriptionHint =>
      'Eşlenen cihazın envanterini istemek için bu cihazdan abone olun. Diğer cihazın ayrıca erişim izni vermesi gerekir. Aboneliği iptal etseniz de mevcut yerel kopya korunur.';

  @override
  String get deviceSubscribed => 'Abonelik var';

  @override
  String get deviceNotSubscribed => 'Abonelik yok';

  @override
  String get deviceSubscribe => 'Abone ol';

  @override
  String get deviceUnsubscribe => 'Aboneliği iptal et';

  @override
  String get deviceSubscriptionError =>
      'Abonelik durumu doğrulanamadı. Kontrol etmek için envanter aboneliğini yeniden açın.';

  @override
  String get devicePermissions => 'Cihaz izinleri';

  @override
  String get devicePermissionsHint =>
      'Eşlenen cihazın burada neler yapabileceğini seçin. Eşlemeyi koruyup erişimi engellemek için tüm izinlerin işaretini kaldırın.';

  @override
  String get devicePermissionsSaveError =>
      'Değişiklik doğrulanamadı. Mevcut ayarları kontrol etmek için cihaz izinlerini yeniden açın.';

  @override
  String get peerReconcileTitle => 'Envanter kontrol aralığı';

  @override
  String get peerReconcileHint =>
      'Bağlı cihazlarda abone olduğunuz envanterleri kontrol edin. Bu ayar bağlantı başlatmaz.';

  @override
  String get peerReconcileSeconds => 'Aralık (saniye)';

  @override
  String get peerReconcileOff =>
      'Düzenli kontrolleri kapatmak için 0 girin. Bağlantı kurulduğunda veya değişiklik bildirimi alındığında envanterler yine kontrol edilir.';

  @override
  String get peerReconcileInvalid =>
      '0 ile 4294967295 arasında bir tam sayı girin.';

  @override
  String get peerReconcileError =>
      'Kontrol aralığı doğrulanamadı. Kayıtlı değeri kontrol etmek için bu ayarı yeniden açın.';

  @override
  String get pairingDefaults => 'Varsayılan eşleme izinleri';

  @override
  String get pairingSelection => 'Cihazı ve izinleri kontrol et';

  @override
  String get pairingDefaultsHint =>
      'Yeni cihazlar için varsayılan olarak işaretlenecek izinleri seçin. Mevcut izinler değişmez.';

  @override
  String get pairingSelectionHint =>
      'Her iki parmak izini de diğer cihazda gösterilenlerle karşılaştırın. Diğer cihazın bu cihazda neler yapabileceğini seçin.';

  @override
  String get pairingLocalFingerprint => 'Bu cihaz · SHA-256';

  @override
  String get pairingPeerFingerprint => 'Diğer cihaz · SHA-256';

  @override
  String get pairingScan => 'QR kodunu tara';

  @override
  String get pairingScanMatch =>
      'Diğer cihazın parmak izi eşleşiyor. Kendi parmak izinizi de diğer cihazda kontrol edin.';

  @override
  String get pairingScanMismatch =>
      'Kod diğer cihazın parmak iziyle eşleşmiyor. Parmak izleri farklıysa eşleştirmeyin.';

  @override
  String get pairingScanUnavailable =>
      'Tarama sonucu yok. Elle kontrol edin veya tekrar deneyin.';

  @override
  String get pairingVerified =>
      'Diğer cihazda her iki parmak izini de kontrol ettim.';

  @override
  String get pairingInventory => 'Bu cihazın uygulama listesini okuma';

  @override
  String get pairingCache => 'Paylaşılan verileri önbelleğe alma';

  @override
  String get pairingForward =>
      'İletme (yalnızca uyumluluk için, yönlendirme için gerekmez)';

  @override
  String get pairingControl => 'Uzaktan işlem isteme';

  @override
  String get pairingContinue => 'Eşlemeyi onayla';

  @override
  String get pairingLoadError => 'Eşleme izinleri yüklenemedi.';

  @override
  String get pairingSaveError => 'Varsayılan izinler kaydedilemedi.';

  @override
  String get deviceName => 'Cihaz adı';

  @override
  String get deviceAddress => 'Adres (host:port)';

  @override
  String get devicePair => 'Eşle';

  @override
  String get deviceSaveLater => 'Yalnızca adresi kaydet';

  @override
  String get editDevice => 'Cihazı düzenle';

  @override
  String get devicePending => 'Kullanılamıyor · Eşleme bekleniyor';

  @override
  String get devicePaired => 'Eşlendi · Bağlantı durumu bilinmiyor';

  @override
  String get removeDeviceAddress => 'Adresi kaldır ve eşlemeyi koru';

  @override
  String get devicePairError =>
      'Şu anda eşleme yapılamıyor. Hiçbir şey kaydedilmedi. Adresi saklamak için “Yalnızca adresi kaydet” seçeneğini kullanın.';

  @override
  String get peerUnreachable =>
      'Cihaza ulaşılamadı. Hiçbir şey kaydedilmedi. Adresi saklamak için “Yalnızca adresi kaydet” seçeneğini kullanın.';

  @override
  String get deviceIdentityMismatch =>
      'Cihaz kimliği eşleşmiyor. Cihazı ve anahtarını kontrol edin.';

  @override
  String get deviceBindingMismatch =>
      'Eşleme kayıtları farklı. Her iki cihazda da iki parmak izini yeniden kontrol edin.';

  @override
  String get deviceUnconfirmed =>
      'Eşleme onaylanmadı. Tekrar denemeden önce her iki cihazı da kontrol edin.';

  @override
  String get deviceInvalid =>
      'Cihaz adını ve adresini (host:port) kontrol edin.';

  @override
  String get deviceLoadError => 'Cihaz listesi yüklenemedi.';

  @override
  String get deviceSaveError => 'Cihazda yapılan değişiklikler kaydedilemedi.';

  @override
  String get deviceRpcUrl => 'Cihaz adresi';

  @override
  String get localEndpoint => 'Bu cihazda';

  @override
  String get removeDevice => 'Cihazı kaldır';

  @override
  String get add => 'Ekle';

  @override
  String deviceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cihaz',
      one: '1 cihaz',
    );
    return '$_temp0';
  }

  @override
  String get grantAll => 'Tüm yetkileri ver';

  @override
  String get grantAllPending => 'Bekleyen tüm yetkileri ver';

  @override
  String get authorizeAndUpdate => 'Yetkilendir ve güncelle';

  @override
  String get grantConfirmTitle => 'Bu izinleri vermek istiyor musunuz?';

  @override
  String get grantConfirmBody =>
      'Onaylayana kadar hiçbir şey verilmez. Dahili kaynaklar önceden yetkilendirilmez.';

  @override
  String get permissionGranted => 'Verildi';

  @override
  String get permissionPending => 'Beklemede';

  @override
  String revokePermission(String name) {
    return 'Geri al $name';
  }

  @override
  String get grantBuiltinSources => 'Dahili kaynaklara izin ver';

  @override
  String get builtinSourcesBody =>
      'GitHub ve F-Droid, başka herhangi bir kaynak gibi aynı izin onayına ihtiyaç duyar. Önceden yetkilendirilmiş değiller.';

  @override
  String get sourceRequestedPermissions => 'İstenen izinler';

  @override
  String get sourceKindBuiltin => 'Yerleşik';

  @override
  String get sourceKindExtra => 'Ek';

  @override
  String get settingsConfiguration => 'Gelişmiş ayarlar ve betikler';

  @override
  String get configurationTitle => 'Gelişmiş ayarlar';

  @override
  String get configurationBody =>
      'Güncelleme kanalları, indirme ayarları, uygulama listeleri ve özel betikler.';

  @override
  String get configRpcUnavailableTitle => 'Ayarlar kullanılamıyor';

  @override
  String get configRpcUnavailableBody =>
      'Ayarları değiştirmek, betikleri yönetmek veya kaynakları senkronize etmek için çalışan bir UpgradeAll servisine bağlanın.';

  @override
  String get configModeSimple => 'Basit';

  @override
  String get configModeAdvanced => 'Gelişmiş';

  @override
  String get configReadonly => 'Salt okunur';

  @override
  String get configAdvancedCardTitle => 'Gelişmiş düzenleme';

  @override
  String configAdvancedCardBody(String path) {
    return '$path elle özelleştirildi, bu yüzden değişikliklerinizin korunması için basit kontroller gizlenmiştir.';
  }

  @override
  String get configOpenRawFile => 'Düzenleyicide aç';

  @override
  String get configOpenFile => 'Dosyayı aç';

  @override
  String get configConflictBanner =>
      'Bu dosya başka bir yerde değiştirildi. Kaydetmeden önce yeniden yükleyin.';

  @override
  String get configReload => 'Yeniden yükle';

  @override
  String get configSave => 'Kaydet';

  @override
  String configSaved(String path) {
    return 'Kaydedildi $path';
  }

  @override
  String get configRawEditorSlice2bNote =>
      'Dosya başka bir yerde değiştirildiyse sizi uyaran düz metin düzenleyici.';

  @override
  String get configValidationErrors => 'Bulunan sorunlar';

  @override
  String get configMakeConfSection => 'Genel güncelleme ayarları';

  @override
  String get configFilesSection => 'Ayar dosyaları';

  @override
  String get configAcceptKeywords => 'Güncelleme kanalları';

  @override
  String get configFeatures => 'Ek seçenekler';

  @override
  String get configFeatureLocked => 'Her zaman açık';

  @override
  String get configMakeOpts => 'Paralel indirmeler ve derlemeler';

  @override
  String configMakeOptsOutOfRange(String raw, int max) {
    return 'Mevcut değer $raw kaydırıcı maksimumunu aşıyor $max ve siz değiştirene kadar dokunulmadan korunur.';
  }

  @override
  String configMakeOptsCurrent(String raw) {
    return 'Mevcut: $raw';
  }

  @override
  String get configMirrors => 'İndirme aynaları';

  @override
  String get configAddMirror => 'Ayna URL\'si ekle';

  @override
  String get configProxySection => 'Vekil sunucu';

  @override
  String get configHttpProxy => 'HTTP vekil sunucu';

  @override
  String get configHttpsProxy => 'HTTPS vekil sunucu';

  @override
  String get configSaveProxy => 'Vekil sunucuyu kaydet';

  @override
  String get configHooksTitle => 'Özel betikler';

  @override
  String get configHooksBody =>
      'Belirli anlarda otomatik olarak çalışan betikler, örneğin kaynakları senkronize ettikten veya bir uygulama yükledikten sonra. Tüm dosyaları veya tek adımları açıp kapatabilirsiniz.';

  @override
  String get configHooksExposedPhases => 'Betiklerin çalışabileceği anlar';

  @override
  String get configHooksEmpty => 'Henüz özel betik yok.';

  @override
  String get configHooksFileEnabled => 'Dosya etkin';

  @override
  String get configHooksFileHidden => 'Kapalı';

  @override
  String get configHooksMayAbort => 'İşlemi durdurabilir';

  @override
  String get configEntriesEmpty => 'Henüz burada bir şey yok.';

  @override
  String get configAddAtom => 'Uygulama ekle';

  @override
  String get configAddSet => 'Set ekle';

  @override
  String get configSetName => 'Set adı';

  @override
  String get configAtomLabel =>
      'Uygulama paket adı (örn. android/app/org.example)';

  @override
  String get configTags => 'Etiketler';

  @override
  String get configAddTag => 'Etiket ekle';

  @override
  String get configTagFavorite => 'Favori';

  @override
  String get configNotes => 'Notlar';

  @override
  String get configEditNote => 'Notu düzenle';

  @override
  String get configNoteHint => 'Notu kaldırmak için boş bırakın';

  @override
  String configEntryVersion(String version) {
    return 'Sürüm: $version';
  }

  @override
  String configEntryPinned(String version) {
    return 'Sabitlenmiş: $version';
  }

  @override
  String get configMaskNotice =>
      'Yoksayılmış uygulamalar, güncellemeler kontrol edilirken atlanır. Bu, bir sürümü sabitlemekten ayrı bir durumdur.';

  @override
  String get configWorld => 'Takip edilen uygulamalar';

  @override
  String get configWorldSets => 'Uygulama grupları';

  @override
  String get configWorldSetsHint =>
      'Takip edilen uygulamaların adlandırılmış grupları.';

  @override
  String get configRepoSync => 'Senkronizasyon kaynakları';

  @override
  String get configRepoSyncRunning => 'Kaynaklar senkronize ediliyor…';

  @override
  String configRepoSyncDone(int synced, int skipped, int failed) {
    return 'Senkronize edildi $synced · Atlandı $skipped · Başarısız $failed';
  }

  @override
  String get configRepoSyncPartialFailure =>
      'Bazı kaynaklar senkronize edilemedi';

  @override
  String get configRepoSyncSynced => 'Senkronize edildi';

  @override
  String get configRepoSyncSkipped => 'Atlandı';

  @override
  String get configRepoSyncFailed => 'Başarısız';

  @override
  String get configRepoSyncChanged => 'Değiştirildi';

  @override
  String get configRepoSyncEmpty => 'Hiçbir kaynak senkronize edilmedi.';

  @override
  String configLoadFailed(String error) {
    return 'Yüklenemedi: $error';
  }

  @override
  String get configClose => 'Kapat';

  @override
  String get configCancel => 'İptal';

  @override
  String get configDelete => 'Sil';

  @override
  String configLine(int line) {
    return 'Satır $line';
  }

  @override
  String configSavedFormatted(String path) {
    return 'Kaydedildi ve biçimlendirildi $path';
  }

  @override
  String get configEditorUndo => 'Geri al';

  @override
  String get configEditorRedo => 'Yinele';

  @override
  String get configEditorWrap => 'Sar';

  @override
  String get configEditorComplete => 'Tamamla';

  @override
  String get configEditorDocs => 'Belgeler';

  @override
  String get configEditorCheck => 'Kontrol et';

  @override
  String get configEditorFormatOnSave => 'Biçimlendir (U8)';

  @override
  String get configEditorFormatOnSaveNote =>
      'Kaydettiğinizde, dosya otomatik olarak düzenlenir (tutarlı girintiler, tırnak işaretleri ve satır sonları).';

  @override
  String get configEditorNoDiagnostics => 'Sorun yok';

  @override
  String configEditorErrorCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hata',
      one: '1 hata',
    );
    return '$_temp0';
  }

  @override
  String configEditorWarningCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uyarı',
      one: '1 uyarı',
    );
    return '$_temp0';
  }

  @override
  String configEditorCursorPos(int line, int column) {
    return 'Satır $line, Sütun $column';
  }

  @override
  String get configEditorNoCompletions => 'İmleçte öneri yok.';

  @override
  String get configEditorNoHover => 'Bu nokta için açıklama yok.';

  @override
  String get configEditorHoverType => 'Tür';

  @override
  String get configEditorHoverDefault => 'Varsayılan';

  @override
  String get configEditorHoverInvariants => 'Kurallar';

  @override
  String get configEditorSyntaxLua => 'Betik';

  @override
  String get configEditorSyntaxIni => 'Ayarlar dosyası';

  @override
  String get configEditorSyntaxDiff => 'Değişiklikler';

  @override
  String get configEditorSyntaxPortage => 'Uygulama listesi';

  @override
  String get configEditorSyntaxPlain => 'Düz metin';

  @override
  String get pending => 'Beklemede…';

  @override
  String get preparing => 'Hazırlanıyor…';

  @override
  String get verifying => 'Doğrulanıyor…';

  @override
  String get paused => 'Duraklatıldı';

  @override
  String etaRemaining(String eta) {
    return '$eta kaldı';
  }

  @override
  String get speedStalled => 'Veri bekleniyor…';

  @override
  String get setupSectionTitle => 'Kaynak kurulumu';

  @override
  String get setupSectionBody =>
      'Dahili ve üçüncü taraf kaynaklarını ayarlayın. Oturum açmak isteğe bağlıdır ve kaydedilen şifreler bu cihazda güvenli depolamada kalır.';

  @override
  String get setupPrivacyNone => 'Hesap yok';

  @override
  String get setupPrivacyAnonymous => 'Anonim';

  @override
  String get setupPrivacyAccount => 'Hesap';

  @override
  String get setupStateReady => 'Hazır';

  @override
  String get setupStateUnconfigured => 'Kurulum gerekiyor';

  @override
  String get setupStateNeedsReauth => 'Oturum açmak gerekli';

  @override
  String get setupStateRateLimited => 'Oran sınırı';

  @override
  String get setupStateNeedsRoot => 'Root gerekiyor';

  @override
  String get setupStateUnavailable => 'Kullanılamıyor';

  @override
  String get setupStateError => 'Hata';

  @override
  String setupRetryAfter(int seconds) {
    return 'Tekrar dene ${seconds}s';
  }

  @override
  String get setupRecommended => 'Önerilen';

  @override
  String get setupQuickStart => 'Oturum açmadan etkinleştir';

  @override
  String get setupConfigure => 'Kur';

  @override
  String get setupSwitchMode => 'Oturum açma yöntemini değiştir';

  @override
  String get setupReset => 'Sıfırla';

  @override
  String setupResetConfirmTitle(String provider) {
    return 'Sıfırla $provider?';
  }

  @override
  String get setupResetConfirmBody =>
      'Kaydedilen oturum açma bilgilerini temizler ve bu kaynağı sıfırlar.';

  @override
  String setupResetDone(String provider) {
    return '$provider sıfırla';
  }

  @override
  String setupQuickStartDone(String provider) {
    return '$provider hazır';
  }

  @override
  String get setupThirdPartyBadge => 'Üçüncü taraf';

  @override
  String get setupEmpty => 'Şu anda hiçbir kaynak kurulamaz.';

  @override
  String setupLoadFailed(String error) {
    return 'Kaynak kurulumu yüklenemedi: $error';
  }

  @override
  String setupStepRunning(String action) {
    return 'Çalışıyor $action…';
  }

  @override
  String get setupStepRun => 'Çalıştır';

  @override
  String get setupFieldRequired => 'Bu alan gerekli.';

  @override
  String get setupFieldInvalidPattern => 'Değer gerekli formatla eşleşmiyor.';

  @override
  String get setupFieldHelpLink => 'Yardım bağlantısı';

  @override
  String get setupCopy => 'Kopyala';

  @override
  String get setupCopied => 'Kopyalandı';

  @override
  String get setupCopyUrl => 'URL\'yi kopyala';

  @override
  String get setupOpenWebSignIn => 'Giriş aç';

  @override
  String get setupWebLoginCancelled =>
      'Giriş iptal edildi. İstediğiniz zaman yeniden deneyebilirsiniz.';

  @override
  String get setupWebLoginUnavailable =>
      'Bu sunucuda uygulama içi WebView ile giriş yapılamıyor. Dışarıda tamamlamak için URL\'yi kopyalayın, ardından devam edin.';

  @override
  String get setupDeviceCodeLabel => 'Doğrulama kodu';

  @override
  String setupDeviceExpiresIn(int seconds) {
    return 'Süresi doluyor ${seconds}s';
  }

  @override
  String setupDevicePollInterval(int seconds) {
    return 'Her kontrol eder ${seconds}s';
  }

  @override
  String get setupHostCapabilityOptional => 'İsteğe bağlı';

  @override
  String get setupHostCapabilityCheck => 'Bu cihazı kontrol et';

  @override
  String get setupHostCapabilityGranted => 'Bu cihazda mevcut';

  @override
  String get setupHostCapabilityMissing => 'Bu cihazda mevcut değil';

  @override
  String get setupChoiceRequired => 'Devam etmek için bir seçenek seçin.';

  @override
  String get setupRetry => 'Tekrar dene';

  @override
  String setupUseFallback(String mode) {
    return 'Şuna geç $mode';
  }

  @override
  String get setupDone => 'Tamamlandı';

  @override
  String get setupClose => 'Kapat';

  @override
  String get setupPreferences => 'Tercihler';

  @override
  String get setupCapabilities => 'Yetkinlikler';

  @override
  String get setupActiveMode => 'Mevcut giriş yöntemi';

  @override
  String setupErrorCode(String code) {
    return 'Hata kodu: $code';
  }

  @override
  String get setupStoredSecretsNotice =>
      'Parolalar ve giriş anahtarları doğrudan bu cihazdaki güvenli depolamaya gider ve asla düz ayarlar dosyalarına yazılmaz.';

  @override
  String get setupRefresh => 'Yenile';

  @override
  String get logsEmptyBody =>
      'Güncelleme kontrolleri, indirmeler ve senkronizasyonlardan gelen etkinlikler burada görünür.';

  @override
  String get logsUnavailable =>
      'Bu bağlantıda etkinlik günlükleri mevcut değil.';

  @override
  String get logsRefresh => 'Günlükleri yeniden yükle';

  @override
  String get logsTail => 'Yeni günlükleri yükle';

  @override
  String get logsCopy => 'Günlükleri kopyala';

  @override
  String get logsClear => 'Günlükleri temizle';

  @override
  String get logsClearConfirmTitle => 'Günlükler temizlensin mi?';

  @override
  String get logsClearConfirmBody =>
      'Bu, bellekte saklanan tüm günlük mesajlarını kaldırır.';

  @override
  String get logsCancel => 'İptal';

  @override
  String logsCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count günlük mesajı',
      one: '1 günlük mesaj',
    );
    return 'Temizlendi $_temp0';
  }

  @override
  String logsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count günlük mesajı',
      one: '1 günlük mesaj',
    );
    return 'Kopyalandı $_temp0';
  }

  @override
  String get logsLevelAll => 'Tümü';

  @override
  String get logsLevelInfo => 'Bilgi ve üstü';

  @override
  String get logsLevelWarn => 'Uyarılar ve hatalar';

  @override
  String get logsLevelError => 'Sadece hatalar';

  @override
  String get logsSearchHint => 'Hedef, mesaj veya alanlara göre filtrele';

  @override
  String logsStats(int buffered, int capacity) {
    return '$buffered nın $capacity tamponlandı';
  }

  @override
  String logsDropped(int count) {
    return '$count son sorgulamadan beri bırakıldı';
  }

  @override
  String get logsLoadFailed => 'Günlükler yüklenemedi';

  @override
  String get logsRetry => 'Tekrar dene';

  @override
  String get logsNoMatch => 'Mevcut filtrelerle eşleşen günlük yok';

  @override
  String get filterMagisk => 'Magisk';

  @override
  String get magiskTrackedHeader => 'İzlenen Magisk modülleri';

  @override
  String get magiskInstalledHeader => 'İzlenmeyen kurulu modüller';

  @override
  String get magiskNoTracked => 'İzlenen Magisk modülü yok.';

  @override
  String get magiskRefresh => 'Kurulu modülleri yenile';

  @override
  String get magiskUnavailableTitle => 'Kurulu modüller kullanılamıyor';

  @override
  String get magiskUnavailableBody =>
      'Kurulu Magisk/KernelSU/APatch modülleri sadece köklü bir Android cihazında ve modül yöneticisi ile listelenebilir. İzlenen Magisk modülleri yukarıda gösterilmeye devam ediyor.';

  @override
  String get magiskInstalledEmpty => 'Hiç Magisk modülü kurulmamış.';

  @override
  String get magiskAllInstalledTracked => 'Kurulu her modül zaten izleniyor.';

  @override
  String get magiskInstalledOnDevice => 'Yüklü';

  @override
  String get magiskEnabled => 'Etkin';

  @override
  String get magiskDisabled => 'Devre dışı';

  @override
  String get magiskPendingReboot => 'Yeniden başlatma bekleniyor';

  @override
  String get magiskRemoveMarked => 'Kaldırılmak üzere işaretlendi';

  @override
  String get magiskNotTracked => 'İzlenmiyor';

  @override
  String get trackingOptionsTitle => 'Güncelleme tercihlerini değiştir';

  @override
  String get trackingUnavailable =>
      'Bu bağlantıda güncelleme tercihleri mevcut değil.';

  @override
  String get trackingLoadFailed => 'Güncelleme tercihleri yüklenemedi';

  @override
  String get trackingNotTracked =>
      'Bu uygulama izlenmiyor, bu nedenle güncelleme tercihleri yok.';

  @override
  String trackingSaveFailed(String error) {
    return 'Kaydedilemedi: $error';
  }

  @override
  String get trackingPinTitle => 'Geçerli sürümü manuel olarak ayarla';

  @override
  String get trackingPinBody =>
      'Eğer UpgradeAll bu uygulamanın yüklü sürümünü doğru okuyamazsa, şu an sahip olduğunuz sürümü girin. UpgradeAll, güncelleme ararken bununla karşılaştırma yapacaktır. Bu, güncellemeleri durdurmaz.';

  @override
  String get trackingPinLabel => 'Geçerli sürüm';

  @override
  String get trackingPinSet => 'Sürümü kaydet';

  @override
  String get trackingPinClear => 'Tespit edilen sürümü kullan';

  @override
  String get trackingPinInvalid => 'Boşluk içermeyen bir sürüm girin.';

  @override
  String get trackingEntryMissing => 'Bu uygulamanın izlendüğü yer bulunamadı.';

  @override
  String get trackingBetaTitle => 'Beta sürümleri dahil et';

  @override
  String get trackingBetaBody =>
      'Bu uygulamanın beta sürümlerini de güncelleme olarak teklif et.';

  @override
  String get trackingPrereleaseTitle => 'Önizleme sürümlerini dahil et';

  @override
  String get trackingPrereleaseBody =>
      'Bu uygulamanın önizleme (ön sürüm) versiyonlarını da sunun. Beta ve önizleme sürümleri ayrı ayrı seçilir.';

  @override
  String get trackingMaskTitle => 'Bu uygulamanın güncellemelerini yok say';

  @override
  String get trackingMaskBody =>
      'Bu uygulama için güncellemeleri sunmayı durdur. Bunu istediğin zaman tekrar açabilirsin.';

  @override
  String get trackingMaskInherited =>
      'Bu uygulamanın güncellemeleri genel bir kural nedeniyle yok sayılıyor. Bunu metin düzenleyicisinde değiştir.';

  @override
  String get trackingTagsLabel => 'Etiketler';

  @override
  String get trackingTagsHelp => 'Etiketleri virgülle ayır.';

  @override
  String get trackingNoteLabel => 'Not';

  @override
  String get trackingSaveTagsNotes => 'Etiketleri ve notu kaydet';

  @override
  String get trackingOpenInEditor => 'Metin düzenleyicide aç';

  @override
  String trackingAdvancedFile(String path) {
    return 'Ayarlar $path elle özelleştirildi';
  }

  @override
  String get trackingAdvancedBody =>
      'Basit kontroller el ile düzenlenmiş ayarlar için gizlenmiştir. Bunları metin düzenleyicisinde değiştir.';

  @override
  String get discoverTitle => 'Uygulamaları keşfet';

  @override
  String get discoverReload => 'Yeniden yükle';

  @override
  String get discoverSearchHint => 'Kaynaklarınızdan uygulama ara';

  @override
  String get discoverCategoryCoolapk => 'CoolApk';

  @override
  String get discoverTrack => 'Takip et';

  @override
  String get discoverUntrack => 'Takibi bırak';

  @override
  String get discoverTrackedBadge => 'Takip edilen';

  @override
  String discoverTracked(String name) {
    return 'Şimdi takip ediliyor $name';
  }

  @override
  String discoverUntracked(String name) {
    return 'Takibi durduruldu $name';
  }

  @override
  String discoverResultCount(int visible, int total) {
    return '$total uygulamadan $visible tanesi';
  }

  @override
  String get discoverNoMatches => 'Uygulama eşleşmedi';

  @override
  String get discoverEmptyTitle => 'Kaynaklarından henüz uygulama yok';

  @override
  String get discoverEmptyBody =>
      'Resmî uygulama kaynağını ekleyin ve senkronize edin, uygulamalarını göz atmak için.';

  @override
  String get discoverEmptyConfiguredBody =>
      'Resmî kaynak kuruldu, ancak uygulama bulunamadı. Senkronize edin, ardından yeniden yükleyin.';

  @override
  String get discoverUnavailableTitle => 'Kaynaklara göz atılamıyor';

  @override
  String get discoverUnavailableBody =>
      'Bu bağlantı, kaynaklarınızdaki uygulamaları listeleyemez.';

  @override
  String get discoverLoadFailed => 'Kaynaklarınızdaki uygulamalar yüklenemedi';

  @override
  String get discoverOfficialTitle => 'Resmî uygulama kaynağı';

  @override
  String get discoverOfficialBody =>
      'Resmî UpgradeAll uygulama kaynağını (DUpdateSystem/UpgradeAll-rules) ekleyin ve senkronize edin.';

  @override
  String get discoverOfficialConfigured => 'Eklendi';

  @override
  String get discoverOfficialAdd => 'Ekle & senkronize et';

  @override
  String get discoverOfficialSync => 'Senkronize et';

  @override
  String discoverOfficialAdded(String alias) {
    return 'Eklendi ve senkronize edildi $alias';
  }

  @override
  String discoverOfficialSynced(String alias) {
    return 'Senkronize edildi $alias';
  }

  @override
  String discoverOfficialSyncFailed(String alias, String error) {
    return 'Senkronizasyonu $alias başarısız: $error';
  }

  @override
  String get discoverRepoSynced => 'senkronize edildi';

  @override
  String get discoverRepoNotSynced => 'senkronize edilmedi';

  @override
  String discoverRepoBranch(String branch) {
    return 'dal $branch';
  }

  @override
  String discoverRepoBranchMismatch(String actual, String expected) {
    return 'Bu kaynak açık $actual, ancak takip etmek üzere ayarlandı $expected. Geçiş yapmak için senkronize edin.';
  }

  @override
  String discoverRepoPackageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uygulama',
      one: '1 uygulama',
    );
    return '$_temp0';
  }

  @override
  String discoverInvalidPackages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uygulama okunamadı',
      one: '1 uygulama okunamadı',
    );
    return '$_temp0';
  }

  @override
  String get authorizePermission => 'Yetkilendir';

  @override
  String get permissionNameNetwork => 'Ağ erişimi';

  @override
  String permissionNameNetworkHost(String host) {
    return 'Ağ erişimi $host';
  }

  @override
  String permissionNameSource(String source) {
    return '$source kaynağını kullan';
  }

  @override
  String permissionNameBridge(String bridge) {
    return 'Kullanımı $bridge köprü';
  }

  @override
  String permissionNameOther(String id) {
    return 'İzin $id';
  }

  @override
  String get permissionRequiredNetwork => 'Ağ erişim izni gerekli';

  @override
  String permissionRequiredNamed(String names) {
    return 'Gerekli izin: $names';
  }

  @override
  String get permissionRequiredGeneric => 'Gerekli izin';

  @override
  String permissionRequiredTapToAuthorize(String summary) {
    return '$summary. İncelemek ve onaylamak için Yetkilendir\'e dokunun.';
  }

  @override
  String get permissionRequiredDetailBody =>
      'Eksik izni vermeden bu paket kontrol edilemez. Onaylayana kadar hiçbir şey verilmiş sayılmaz.';

  @override
  String get authorizeAttention => 'Yetkilendir';

  @override
  String get summaryNeedsIntervention => 'İşlem gerekli';

  @override
  String summaryNeedsAttentionBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paket ilgi gerektiriyor',
      one: '1 paket ilgi gerektiriyor',
    );
    return '$_temp0';
  }

  @override
  String get autogenPasteUrlQuickFill => 'Hızlı doldurma için URL yapıştır';

  @override
  String get autogenSupportedSources => 'Şuradan ekle';

  @override
  String get autogenGithubSource => 'GitHub projesi';

  @override
  String get autogenGitlabSource => 'GitLab projesi';

  @override
  String get autogenCodebergSource => 'Codeberg projesi';

  @override
  String get autogenGiteaSource => 'Gitea / Forgejo projesi';

  @override
  String get autogenGitSource => 'Git deposu (etiketler / .zip)';

  @override
  String get autogenGitSourceBody =>
      'Uzak Git etiketlerini takip et ve kaynak kodu .zip arşivi olarak indir';

  @override
  String get autogenGiteaHost => 'Gitea / Forgejo sunucusu';

  @override
  String get autogenGitRemoteUrl => 'Uzak Git URL\'si';

  @override
  String get autogenGitRemoteUrlHelp =>
      'https://, http://, git://, ssh:// ve git@host:owner/repo.git desteklenir';

  @override
  String get autogenGitSourceIdOptional =>
      'SSH anahtarı bağlamak için kaynak kimliği (isteğe bağlı)';

  @override
  String get autogenGitIsolatedSshKeys =>
      'Bu kaynak için yalnızca yalıtılmış SSH anahtarlarını kullan';

  @override
  String autogenForgeSourceBody(String forge) {
    return '$forge sürümlerinde yayınlanan bir Android uygulamasını takip edin';
  }

  @override
  String get autogenInstalledSourceTitle => 'Bu cihazdaki uygulamalar';

  @override
  String get autogenInstalledSourceBody =>
      'UpgradeAll\'in güncel tutabileceği yüklü uygulamaları bulun, F-Droid uygulamaları dahil';

  @override
  String get autogenUrlLabel => 'Proje URL\'si';

  @override
  String get autogenUrlNotMatched =>
      'Bu URL bir GitHub veya GitLab projesiyle eşleşmiyor';

  @override
  String autogenForgeFormDescription(String forge) {
    return 'Girin $forge projenin ve uygulamasının Android paket adını.';
  }

  @override
  String get autogenPickInstalledApp => 'Yüklü bir uygulama seçin';

  @override
  String get autogenSearchInstalledApps =>
      'Uygulama adına veya pakete göre arayın';

  @override
  String get autogenIncludeSystemApps => 'Sistem uygulamalarını dahil et';

  @override
  String get autogenNoInstalledApps =>
      'Yüklü uygulama yok. Paket adını manuel olarak yazabilirsiniz.';

  @override
  String autogenOwnerLabel(String forge) {
    return '$forge sahibi';
  }

  @override
  String autogenRepositoryLabel(String forge) {
    return '$forge depo';
  }

  @override
  String get autogenCheckRepository => 'Kontrol et';

  @override
  String get autogenRepoChecking => 'Kontrol ediliyor…';

  @override
  String get autogenRepoExists => 'Depo mevcut';

  @override
  String get autogenRepoNotFound => 'Depo bulunamadı';

  @override
  String get autogenRepoCheckNeedsInput => 'Önce sahip ve depoyu girin';

  @override
  String get autogenRepoCheckFailed => 'Depo kontrol edilemedi';

  @override
  String get autogenGitlabHost =>
      'GitLab sunucusu (isteğe bağlı, kendi sunucusu için)';

  @override
  String get autogenDisplayNameOptional => 'Görünen ad (isteğe bağlı)';

  @override
  String get autogenPreview => 'Önizleme';

  @override
  String get autogenInputIncomplete =>
      'Sahip, depo ve Android paket adını girin.';

  @override
  String autogenPreviewSummary(int candidates, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      candidates,
      locale: localeName,
      other: '$candidates uygulama eklenecek',
      one: '1 uygulama eklenecek',
      zero: 'Eklenebilecek yeni uygulama yok',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: ' · $skipped eklenmedi',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get backgroundLoading => 'Arka plan kontrol ayarları yükleniyor…';

  @override
  String get backgroundAndroidOnly =>
      'Periyodik arka plan kontrolleri ve bildirimler Android’de mevcuttur.';

  @override
  String get backgroundInterval => 'Kontrol aralığı';

  @override
  String backgroundEveryHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Her $hours saat',
      one: 'Her saat',
    );
    return '$_temp0';
  }

  @override
  String get backgroundWifiOnly => 'Sadece Wi-Fi';

  @override
  String get backgroundWifiOnlyBody =>
      'Arka plan kontrolleri sadece ölçülmemiş ağlarda çalıştırılsın.';

  @override
  String get backgroundChargingOnly => 'Sadece şarjdayken';

  @override
  String get backgroundNotify => 'Güncellemeler hakkında bildir';

  @override
  String get backgroundNotifyBody =>
      'Arka plan kontrolü güncellemeleri bulduğunda bildirim göster.';

  @override
  String get backgroundNotifications => 'Bildirimler';

  @override
  String get backgroundNotificationsAllowed => 'İzin verildi';

  @override
  String get backgroundNotificationsBlocked => 'Engellendi';

  @override
  String get backgroundNotificationsAllowedBody =>
      'UpgradeAll güncelleme ve indirme bildirimleri gösterebilir.';

  @override
  String get backgroundNotificationsBlockedBody =>
      'Bildirimler engellendi. Arka plan kontrolleri hala çalışıyor, ancak bildirim gösterilmiyor.';

  @override
  String get backgroundAllow => 'İzin ver';

  @override
  String get backgroundWaiting => 'Bekleniyor…';

  @override
  String get backgroundRunNow => 'Şimdi kontrol et';

  @override
  String get backgroundRunNowBody =>
      'Arka planda tek bir güncelleme kontrolü çalıştır.';

  @override
  String get backgroundRunScheduled =>
      'Arka plan kontrolü planlandı. Sonuçlar bir bildirim olarak görünür.';

  @override
  String get backgroundRunUnavailable =>
      'Arka plan kontrolleri bu platformda kullanılamaz.';

  @override
  String backgroundLastCheck(int updates, int checked) {
    String _temp0 = intl.Intl.pluralLogic(
      updates,
      locale: localeName,
      other: 'Son kontrol: $updates güncelleme',
      one: 'Son kontrol: 1 güncelleme',
      zero: 'Son kontrol: güncelleme yok',
    );
    String _temp1 = intl.Intl.pluralLogic(
      checked,
      locale: localeName,
      other: '$checked uygulama',
      one: '1 uygulama',
    );
    return '$_temp0 içinde $_temp1';
  }

  @override
  String backgroundLastCheckFailed(String error) {
    return 'Son kontrol başarısız: $error';
  }

  @override
  String get installMethodTitle => 'Uygulamaları nasıl yüklerim';

  @override
  String get installMethodSystem => 'Sistem yükleyici';

  @override
  String get installMethodShizuku => 'Shizuku';

  @override
  String get installMethodRoot => 'Root';

  @override
  String get installMethodSystemBody =>
      'Android her yüklemeyi onaylamanızı ister.';

  @override
  String get installMethodShizukuBody =>
      'Shizuku uygulamasını kullanarak onaylama dokunmadan yükler. Root gerekmez.';

  @override
  String get installMethodRootBody =>
      'Root erişimi kullanarak sessizce yükler.';

  @override
  String get installShizukuNotReady =>
      'Shizuku seçildi, ancak henüz hazır değil.';

  @override
  String installShizukuNotReadyDetail(String detail) {
    return 'Shizuku seçildi, ancak henüz hazır değil: $detail';
  }

  @override
  String get installRootNotReady =>
      'Root seçildi, ancak root erişimi yok. Root erişimi verilene kadar yüklemeler başarısız olur.';

  @override
  String get installShizukuTitle => 'Shizuku';

  @override
  String get installRootTitle => 'Root erişimi';

  @override
  String get installShizukuUnavailable =>
      'Shizuku durumu bu platformda kullanılamaz.';

  @override
  String get installGrant => 'Ver';

  @override
  String get statusReady => 'Hazır';

  @override
  String get statusPermissionRequired => 'İzin gerekli';

  @override
  String get statusPermissionDenied => 'İzin reddedildi';

  @override
  String get statusNotRunning => 'Çalışmıyor';

  @override
  String get statusAvailableLabel => 'Mevcut';

  @override
  String get statusUnavailableLabel => 'Kullanılamıyor';

  @override
  String get shizukuReady => 'Shizuku hazır.';

  @override
  String get shizukuReadyRoot => 'Shizuku hazır (root ile çalışıyor).';

  @override
  String get shizukuPermissionDenied =>
      'Shizuku izni reddedildi. Shizuku uygulamasında UpgradeAll\'a izin verin.';

  @override
  String get shizukuPermissionRequired =>
      'Shizuku çalışıyor. Shizuku ile yüklemek için UpgradeAll izni verin.';

  @override
  String get shizukuNotRunning =>
      'Shizuku yüklü ama çalışmıyor. Shizuku\'yu başlatın ve tekrar deneyin.';

  @override
  String get shizukuNotInstalled => 'Shizuku yüklü değil.';

  @override
  String get installAutoDelete => 'Kurulumdan sonra indirilen dosyayı sil';

  @override
  String get installAutoDeleteBody =>
      'Sadece UpgradeAll tarafından kendi indirme önbelleğinde kaydedilen indirilen kurulum dosyaları silinir ve yalnızca başarılı bir kurulumdan sonra.';

  @override
  String get deviceEdit => 'Cihazı düzenle';

  @override
  String get deviceEditAction => 'Düzenle';

  @override
  String get deviceViewPackages => 'Uygulamaları görüntüle';

  @override
  String get deviceAddressHelp =>
      'Host:port, tcp://host:port veya http(s)://host:port girin';

  @override
  String get deviceTokenLabel => 'Erişim şifresi (isteğe bağlı)';

  @override
  String get deviceTokenHelp =>
      'Diğer cihaz şifre gerektiriyorsa gerekli. Bu cihazda güvenli bir şekilde saklanır.';

  @override
  String get deviceTestConnection => 'Bağlantıyı test et';

  @override
  String get deviceInvalidAddress =>
      'Geçerli bir cihaz adresi girin, örneğin tcp://192.168.1.20:7420.';

  @override
  String get deviceNameRequired => 'Bir cihaz adı girin.';

  @override
  String deviceConnectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count izlenen uygulama',
      one: '1 izlenen uygulama',
      zero: 'izlenen uygulama yok',
    );
    return 'Bağlandı: $_temp0.';
  }

  @override
  String get discoverBrowse => 'Kaynaklardan uygulamalara göz atın';

  @override
  String get discoverBrowseBody =>
      'Eklediğiniz kaynaklarda uygulamaları bulun ve izleyin.';

  @override
  String get setupPermissionsGranted => 'İzinler verildi';

  @override
  String setupPermissionsPending(int count) {
    return 'Bekleyen $count izin';
  }

  @override
  String deviceConnectedCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count izlenen uygulama',
      one: '1 izlenen uygulama',
      zero: 'izlenen uygulama yok',
    );
    return 'Bağlandı · $_temp0';
  }

  @override
  String deviceUnreachable(String reason) {
    return 'Bağlanılamadı: $reason';
  }

  @override
  String deviceUnreachableShort(String reason) {
    return 'Bağlanılamadı · $reason';
  }

  @override
  String get deviceUnknownError => 'bilinmeyen hata';

  @override
  String get deviceInvalidEndpointStatus => 'Geçersiz cihaz adresi.';

  @override
  String get deviceNotTested => 'Henüz test edilmedi.';

  @override
  String get deviceNoPackages => 'Bu cihazda izlenen uygulama yok.';

  @override
  String get close => 'Kapat';

  @override
  String get save => 'Kaydet';

  @override
  String get backupLocalSection => 'Dosyaya yedekle';

  @override
  String get backupLocalBody =>
      'Ayarlarınızı, kaynaklarınızı, özel komut dosyalarınızı ve izlenen uygulamaları kaydeder. Şifreler, oturum açma anahtarları ve diğer gizli bilgiler bu cihazda güvenli bir depoda saklanır ve güvenliğiniz için yedeklere dahil edilmez.';

  @override
  String get backupExport => 'Yedek dışa aktar';

  @override
  String get backupRestoreFile => 'Dosyadan geri yükle';

  @override
  String get backupNeedsService =>
      'Yedek mevcut değil çünkü UpgradeAll servisine bağlı değil.';

  @override
  String get restoreNeedsService =>
      'Yedekleme geri yükleme, UpgradeAll servisi bağlı olmadığı için kullanılamıyor.';

  @override
  String get backupNothingToSave => 'Şu anda yedeklenecek bir şey yok.';

  @override
  String backupReadFailed(String error) {
    return 'Ayarlarınız okunamadı: $error';
  }

  @override
  String get backupExportCancelled => 'Dışa aktarma iptal edildi.';

  @override
  String get backupExportFailed => 'Dışa aktarma başarısız oldu.';

  @override
  String backupTextTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dosya',
      one: '1 dosya',
    );
    return 'Yedekleme ($_temp0)';
  }

  @override
  String get backupTextNote =>
      'Dosya seçimi yalnızca Android\'de kullanılabilir. Bu yedekleme metnini kopyalayın ve güvende bir yerde saklayın.';

  @override
  String get backupPasteTitle => 'Yedeği yapıştır';

  @override
  String get backupPasteHint =>
      'Bir UpgradeAll yedek dosyasının içeriğini yapıştırın';

  @override
  String get continueAction => 'Devam';

  @override
  String get restoreCancelled => 'Geri yükleme iptal edildi.';

  @override
  String get restoreOpenFailed => 'Yedek dosyası açılamadı.';

  @override
  String get restoreConfirmTitle => 'Yedeği geri yüklemek istiyor musunuz?';

  @override
  String restoreConfirmBody(String source, int count, String created) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dosya',
      one: '1 dosya',
    );
    return '$source $_temp0$created içeriyor.\n\nGeri yükleme, bu cihazdaki eşleşen ayarların yerine geçer. Yedekte bulunmayan ayarlar korunur.';
  }

  @override
  String restoreCreatedAt(String date) {
    return ' (oluşturuldu $date)';
  }

  @override
  String get restoreAction => 'Geri Yükle';

  @override
  String get restoreSourceFile => 'Yedek';

  @override
  String restoreSourceWebdav(String name) {
    return 'WebDAV yedeği $name';
  }

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dosya',
      one: '1 dosya',
    );
    return 'Geri yüklendi $_temp0.';
  }

  @override
  String restorePartial(int restored, int failed, String details) {
    String _temp0 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored dosya',
      one: '1 dosya',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed başarısız',
      one: '1 başarısız',
    );
    return 'Geri yüklendi $_temp0, $_temp1: $details';
  }

  @override
  String get backupInvalidEmpty => 'Dosya boş.';

  @override
  String get backupInvalidTooLarge => 'Yedek dosyası çok büyük.';

  @override
  String get backupInvalidJson =>
      'Bu geçerli bir UpgradeAll yedeği değildir (dosya bozuk veya yedek değil).';

  @override
  String get backupInvalidFormat =>
      'Bu geçerli bir UpgradeAll yedeği değildir.';

  @override
  String get backupInvalidNotBackup =>
      'Bu dosya bir UpgradeAll yedeği değildir.';

  @override
  String backupInvalidVersion(String version) {
    return 'Bu yedek daha yeni bir UpgradeAll sürümü tarafından oluşturulmuştur (sürüm $version). UpgradeAll\'i güncelleyin ve tekrar deneyin.';
  }

  @override
  String get backupInvalidNoFiles => 'Yedeğin dosya listesi yok.';

  @override
  String get backupInvalidBadEntry => 'Yedek bozuk içerik içeriyor.';

  @override
  String get backupInvalidEntryFields =>
      'Yedek, yolu veya içeriği olmayan bir bölüm içeriyor.';

  @override
  String backupInvalidPath(String path) {
    return 'Yedek, UpgradeAll ayarlarına ait olmayan bir dosya içeriyor: $path';
  }

  @override
  String backupInvalidDuplicate(String path) {
    return 'Yedek şunları listeliyor $path iki kez.';
  }

  @override
  String get backupInvalidEmptyFiles => 'Yedek hiç dosya içermiyor.';

  @override
  String get webdavSection => 'WebDAV (çevrimiçi depolama)';

  @override
  String get webdavUnavailable =>
      'WebDAV yedeği yalnızca Android uygulamasında kullanılabilir.';

  @override
  String get webdavUrl => 'Sunucu adresi';

  @override
  String get webdavPath => 'Sunucudaki klasör (isteğe bağlı)';

  @override
  String get webdavFilename => 'Yedek dosya adı';

  @override
  String get webdavUsername => 'Kullanıcı adı (isteğe bağlı)';

  @override
  String get webdavPassword => 'Şifre (isteğe bağlı)';

  @override
  String get webdavPasswordStored =>
      'Bu cihazda şifre güvenli bir şekilde kaydedildi. Korumak için boş bırakın.';

  @override
  String get webdavPasswordNotStored =>
      'Bu cihazda güvenli bir şekilde kaydedildi.';

  @override
  String get webdavRemovePassword => 'Kaydedilen şifreyi kaldır';

  @override
  String get webdavUpload => 'WebDAV\'e yedekle';

  @override
  String get webdavRestore => 'WebDAV\'den geri yükle';

  @override
  String get webdavList => 'Yedekleri göster';

  @override
  String get webdavSaved => 'WebDAV ayarları kaydedildi.';

  @override
  String get webdavPasswordRemoved => 'Kaydedilen WebDAV şifresi kaldırıldı.';

  @override
  String get webdavConnected => 'WebDAV sunucusuna bağlanıldı.';

  @override
  String get webdavConnectFailed => 'WebDAV sunucusuna bağlanılamadı.';

  @override
  String webdavUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dosya',
      one: '1 dosya',
    );
    return 'Yedek yüklendi ($_temp0).';
  }

  @override
  String get webdavUploadFailed => 'WebDAV yüklemesi başarısız oldu.';

  @override
  String get webdavDownloadFailed => 'WebDAV\'den yedek indirilemedi.';

  @override
  String get webdavListFailed => 'WebDAV yedekleri listelenemedi.';

  @override
  String get webdavNoBackups => 'WebDAV klasöründe yedek bulunamadı.';

  @override
  String webdavFoundBackups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count yedek bulundu. Geri yüklemek için birine dokunun.',
      one: '1 yedek bulundu. Geri yüklemek için üzerine dokunun.',
    );
    return '$_temp0';
  }

  @override
  String get configFileMakeConf => 'Genel güncelleme ayarları';

  @override
  String get configFileMakeConfBody =>
      'Kanalları, ekstra seçenekleri, aynaları ve vekilleri güncelle';

  @override
  String get configFileMakeGlobals => 'Varsayılan ayarlar';

  @override
  String get configFileMakeGlobalsBody =>
      'Ayarı değiştirmediğinizde kullanılan yerleşik varsayılanlar';

  @override
  String get configFileMakeDefaults => 'Varsayılan ayarlar';

  @override
  String get configFileMakeDefaultsBody =>
      'Seçilen varsayılan ayarların sağladığı varsayılanlar';

  @override
  String get configFileEnv => 'Ortam ayarları';

  @override
  String get configFileEnvBody =>
      'İndirmelere ve komut dosyalarına iletilen ekstra ayarlar';

  @override
  String get configFileBashrc => 'Komut dosyalarını yükle';

  @override
  String get configFileBashrcBody =>
      'Bir uygulama hazırlanırken veya yüklenirken çalışan betikler';

  @override
  String get configFileEnvHook => 'Uygulama başına ortam betikleri';

  @override
  String get configFileEnvHookBody =>
      'Belirli uygulamaların ayarlarını değiştiren betikler';

  @override
  String get configFilePostsync => 'Senkronizasyon sonrası betikler';

  @override
  String get configFilePostsyncBody =>
      'Kaynaklar senkronize edildikten sonra çalışan betikler';

  @override
  String get configFileRepoPostsync =>
      'Kaynağa özgü senkronizasyon sonrası betikler';

  @override
  String get configFileRepoPostsyncBody =>
      'Bir kaynak senkronize edildikten sonra çalıştırdığı betikler';

  @override
  String get configFilePatch => 'Yamalar';

  @override
  String get configFilePatchBody =>
      'Yüklemeden önce uygulamalara uygulanan özel değişiklikler';

  @override
  String get configFilePackageMask => 'Yoksayılan uygulamalar';

  @override
  String get configFilePackageMaskBody =>
      'Güncellemeler kontrol edilirken atlanan uygulamalar ve sürümleri';

  @override
  String get configFilePackageUnmask => 'Artık yoksayılmayan uygulamalar';

  @override
  String get configFilePackageUnmaskBody =>
      'Genel bir kural onları yoksaysa bile tekrar güncelleme alması gereken uygulamalar';

  @override
  String get configFileAcceptKeywords => 'Uygulama başına güncelleme kanalları';

  @override
  String get configFileAcceptKeywordsBody =>
      'Her uygulamanın kabul ettiği sürüm kanalları, örneğin beta sürümleri';

  @override
  String get configFilePackageUse => 'Uygulama başına seçenekler';

  @override
  String get configFilePackageUseBody =>
      'Sadece belirli uygulamalara uygulanan seçenekler';

  @override
  String get configFilePackageEnv => 'Uygulama başına ayarlar';

  @override
  String get configFilePackageEnvBody =>
      'Sadece belirli uygulamalarda kullanılan ayar dosyaları';

  @override
  String get configFilePackageLicense => 'Uygulama başına lisanslar';

  @override
  String get configFilePackageLicenseBody =>
      'Hangi lisansların belirli uygulamalar için kabul edildiği';

  @override
  String get configFileMirrors => 'İndirme aynaları';

  @override
  String get configFileMirrorsBody => 'Alternatif indirme sunucuları';

  @override
  String get configFileWorldBody => 'UpgradeAll\'ın güncel tuttuğu uygulamalar';

  @override
  String get configFileWorldSetsBody => 'Takip edilen uygulama grupları';

  @override
  String configFileSet(String name) {
    return 'Uygulama grubu: $name';
  }

  @override
  String get configFileSetBody => 'Bu gruptaki uygulamalar';

  @override
  String get configFileReposConf => 'Uygulama kaynakları';

  @override
  String get configFileReposConfBody => 'Uygulama listelerinin indirildiği yer';

  @override
  String get configFilePermissions => 'Kaynak izinleri';

  @override
  String get configFilePermissionsBody =>
      'Kaynaklar ve betikler için hangi izinleri verdiğiniz';

  @override
  String get configFileOther => 'Diğer ayar dosyası';

  @override
  String get configKeywordStable => 'Kararlı sürümler';

  @override
  String get configKeywordBeta => 'Beta sürümleri';

  @override
  String get configKeywordPrerelease => 'Önizleme sürümleri';

  @override
  String get configKeywordAll => 'Tüm kanallar';

  @override
  String get configFeatureUserpriv => 'Sınırlı izinlerle derlemeleri çalıştır';

  @override
  String get configFeatureTest =>
      'Derleme sırasında uygulama testlerini çalıştır';

  @override
  String get configFeatureUnknownWarn => 'Bilinmeyen seçenekler hakkında uyar';

  @override
  String get hookPhasePkgPretend => 'Bir kurulumu kontrol etmeden önce';

  @override
  String get hookPhasePkgSetup => 'Bir kurulumu hazırlamadan önce';

  @override
  String get hookPhasePkgNofetch => 'Bir indirme eksik olduğunda';

  @override
  String get hookPhaseSrcUnpack => 'Paket açılırken';

  @override
  String get hookPhaseSrcPrepare => 'Dosyalar hazırlanırken';

  @override
  String get hookPhaseSrcInstall => 'Dosyalar kurulurken';

  @override
  String get hookPhasePkgPreinst => 'Kurulumdan hemen önce';

  @override
  String get hookPhasePkgPostinst => 'Kurulumdan hemen sonra';

  @override
  String get hookPhasePostsync => 'Kaynaklar senkronize edildikten sonra';

  @override
  String get hookPhaseRepoPostsync => 'Bir kaynak senkronize edildikten sonra';

  @override
  String hookErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hata',
      one: '1 hata',
    );
    return '$_temp0';
  }

  @override
  String get diagSeverityError => 'Hata';

  @override
  String get diagSeverityWarning => 'Uyarı';

  @override
  String get diagSeverityInfo => 'Bilgi';

  @override
  String diagPosition(int line, int column) {
    return 'Satır $line, sütun $column';
  }

  @override
  String get configMessageUnknown =>
      'UpgradeAll bu dosya ile ilgili bir problem bildirdi.';

  @override
  String get cfgMsgConfigAcceptKeywordsDescription =>
      'Hangi sürüm kanallarının kabul edileceği, örneğin stable, beta veya önizleme sürümleri.';

  @override
  String get cfgMsgConfigAcceptLicenseDescription =>
      'Hangi lisansların kabul edildiği.';

  @override
  String get cfgMsgConfigDistdirDescription =>
      'İndirilen dosyaların saklandığı klasör.';

  @override
  String get cfgMsgConfigEmergeDefaultOptsDescription =>
      'Kurulum sırasında kullanılan varsayılan seçenekler.';

  @override
  String get cfgMsgConfigFeaturesDescription =>
      'Kurulum ve derlemelerin çalışma şeklini değiştiren ekstra seçenekler.';

  @override
  String get cfgMsgConfigFeaturesTestDescription =>
      'Uygulama testlerini derlerken çalıştır.';

  @override
  String get cfgMsgConfigFeaturesUnknownFeaturesWarnDescription =>
      'Bir seçenek tanınmadığında uyar.';

  @override
  String get cfgMsgConfigFeaturesUserprivDescription =>
      'Güvenlik için derlemeleri sınırlı izinlerle çalıştır.';

  @override
  String get cfgMsgConfigGentooMirrorsDescription =>
      'İndirmeler için kullanılan alternatif sunucular.';

  @override
  String get cfgMsgConfigMakeoptsDescription =>
      'Aynı anda kaç işin çalışabileceği.';

  @override
  String get cfgMsgConfigNotesDescription =>
      'Takip edilen bir uygulamaya eklenen kişisel not.';

  @override
  String get cfgMsgConfigPortageLogdirDescription =>
      'Derleme günlüklerinin saklandığı klasör.';

  @override
  String get cfgMsgConfigPortageTmpdirDescription =>
      'Derleme sırasında geçici dosyalar için kullanılan klasör.';

  @override
  String get cfgMsgConfigReposConfPriorityDescription =>
      'Kaynaklar çakıştığında, daha yüksek önceliğe sahip olan kazanır.';

  @override
  String get cfgMsgConfigReposConfSyncHooksOnlyOnChangeDescription =>
      'Kaynak gerçekten değiştiğinde sadece senkronizasyon sonrası betikleri çalıştır.';

  @override
  String get cfgMsgConfigTagsDescription =>
      'İzlenen uygulamalara eklediğiniz etiketler.';

  @override
  String get cfgMsgConfigUseDescription =>
      'Açılıp kapatılabilecek isteğe bağlı özellikler.';

  @override
  String get cfgMsgConfigUseOrderDescription =>
      'Özellik ayarlarının uygulandığı sıra.';

  @override
  String get cfgMsgHookApiEapplyUserDescription =>
      'Yamalarınızı bir uygulamaya uygular.';

  @override
  String get cfgMsgHookApiGetterBuiltinDescription =>
      'Betikler için yerleşik yardımcı işlevler.';

  @override
  String get cfgMsgHookCtxAbortDescription => 'Mevcut işlemi durdurur.';

  @override
  String get cfgMsgHookCtxHostHttpGetDescription =>
      'Bir web adresinden içerik indirir.';

  @override
  String get cfgMsgHookCtxLogDescription =>
      'Etkinlik günlüğüne bir mesaj yazar.';

  @override
  String get cfgMsgHookCtxWorkDirDescription => 'Betiğin çalıştığı klasör.';

  @override
  String get cfgMsgHookDisabledMarkerDescription =>
      'Bir betik adımını kapalı olarak işaretler.';

  @override
  String get cfgMsgWorldPinVersionDescription =>
      'Güncellemeleri karşılaştırmak için manuel olarak girdiğiniz sürüm.';

  @override
  String get cfgMsgConfigDownloadAutoRetryMaxAttemptsDescription =>
      'Başarısız bir indirmenin kaç kez yeniden deneneceği.';

  @override
  String get cfgMsgConfigDownloadResumeDescription =>
      'Kesintiye uğrayan indirmelere baştan başlamak yerine devam edin.';

  @override
  String get cfgMsgConfigDownloadRetryBackoffMsDescription =>
      'Başarısız bir indirmenin yeniden denenmesinden önce ne kadar bekleyeceği.';

  @override
  String get cfgMsgConfigFetchcommandDescription =>
      'Dosya indirmek için kullanılan özel komut.';

  @override
  String get cfgMsgConfigResumecommandDescription =>
      'Kesintiye uğrayan indirmelere devam etmek için kullanılan özel komut.';

  @override
  String get cfgMsgConfigHttpProxyDescription =>
      'HTTP indirmeleri için kullanılan proxy sunucu.';

  @override
  String get cfgMsgConfigHttpsProxyDescription =>
      'HTTPS indirmeleri için kullanılan proxy sunucu.';

  @override
  String get cfgMsgConfigMirrorsDescription => 'Alternatif indirme sunucuları.';

  @override
  String get cfgMsgConfigPackageAcceptKeywordsDescription =>
      'Belirli uygulamalar için kabul edilen sürüm kanalları.';

  @override
  String get cfgMsgConfigPackageEnvDescription =>
      'Belirli uygulamalar için kullanılan ayarlar.';

  @override
  String get cfgMsgConfigPackageLicenseDescription =>
      'Belirli uygulamalar için kabul edilen lisanslar.';

  @override
  String get cfgMsgConfigPackageMaskDescription =>
      'Güncellemeler kontrol edilirken göz ardı edilen uygulamalar ve sürümleri.';

  @override
  String get cfgMsgConfigPackageUnmaskDescription =>
      'Tekrar güncelleme alan uygulamalar.';

  @override
  String get cfgMsgConfigPackageUseDescription =>
      'Belirli uygulamalar için seçenekler.';

  @override
  String get cfgMsgConfigPermissionsDescription =>
      'Kaynaklar ve betikler için izin verilen yetkiler.';

  @override
  String get cfgMsgConfigReposConfDescription =>
      'UpgradeAll\'in indirdiği uygulama kaynakları.';

  @override
  String get cfgMsgConfigReposConfAdvancedAttributesNote =>
      'Bu kaynak yalnızca metin olarak düzenlenebilen ek ayarlar kullanır.';

  @override
  String get cfgMsgConfigReposConfBooleanDescription => 'Evet/hayır ayarı.';

  @override
  String get cfgMsgConfigSetsDescription =>
      'Takip edilen uygulamaların adlandırılmış grupları.';

  @override
  String get cfgMsgConfigWorldDescription =>
      'UpgradeAll\'in güncel tuttuğu uygulamalar.';

  @override
  String get cfgMsgConfigWorldSetsDescription =>
      'Takip edilen uygulama grupları.';

  @override
  String get cfgMsgConfigAdvanced => 'Bu dosya elle özelleştirildi.';

  @override
  String get cfgMsgConfigAdvancedMember =>
      'Bu klasördeki bir dosya elle özelleştirildi.';

  @override
  String get cfgMsgConfigAlwaysAdvancedHook =>
      'Betikler her zaman metin olarak düzenlenir.';

  @override
  String get cfgMsgConfigAlwaysAdvancedPatch =>
      'Yamalı dosyalar her zaman metin olarak düzenlenir.';

  @override
  String get cfgMsgConfigConflict =>
      'Bu dosya başka bir yerde değiştirildi. Kaydetmeden önce yeniden yükleyin.';

  @override
  String get cfgMsgConfigFeatureUnknown => 'Bu seçenek tanınmadı.';

  @override
  String get cfgMsgConfigFeatureUserprivForced =>
      'Sınırlı izinlerle çalıştırılan derlemeler her zaman açık.';

  @override
  String get cfgMsgConfigFeaturesUserprivLocked =>
      'Sınırlı izinlerle çalıştırılan derlemeler her zaman açık.';

  @override
  String get cfgMsgConfigFormatVerificationFailed =>
      'Dosya güvenli bir şekilde düzenlenemedi, bu yüzden değiştirilmedi.';

  @override
  String get cfgMsgConfigInvalid => 'Bu ayar geçerli değil.';

  @override
  String get cfgMsgConfigInvalidMakeopts => '4 gibi paralel iş sayısı girin.';

  @override
  String get cfgMsgConfigInvalidParams => 'İstek geçerli değildi.';

  @override
  String get cfgMsgConfigInvalidPath => 'Bu dosya konumu geçerli değil.';

  @override
  String get cfgMsgConfigInvalidValueType => 'Bu değer yanlış türdedir.';

  @override
  String get cfgMsgConfigIoError => 'Dosya okunamadı veya yazılamadı.';

  @override
  String get cfgMsgConfigLuaDisabled => 'Betik ayarları kapalı.';

  @override
  String get cfgMsgConfigMakeoptsNoTruncate =>
      'Kaydırıcı maksimumunun üzerindeki bir değer olduğu gibi korunur.';

  @override
  String get cfgMsgConfigMissingPackageEnv =>
      'Bir uygulama tarafından kullanılan ayar dosyası eksik.';

  @override
  String get cfgMsgConfigPackageEnvUnreadable =>
      'Bir uygulama tarafından kullanılan ayar dosyası okunamadı.';

  @override
  String get cfgMsgConfigParseError => 'Dosya anlaşılamayan metin içeriyor.';

  @override
  String get cfgMsgConfigReadonlyFile => 'Bu dosya değiştirilemez.';

  @override
  String get cfgMsgConfigReadonlyVariable => 'Bu ayar değiştirilemez.';

  @override
  String get cfgMsgConfigSymlinkRejected =>
      'Diğer dosyalara bağlantılara burada izin verilmez.';

  @override
  String get cfgMsgConfigSyntaxError => 'Bu dosyada bir yazım hatası var.';

  @override
  String get cfgMsgConfigTextStateInvalid =>
      'Bu liste okunamayan bir şey içeriyor.';

  @override
  String get cfgMsgConfigUnexpectedAssignment =>
      'Burada beklenmeyen bir ayar var.';

  @override
  String get cfgMsgConfigUnexpectedExpression =>
      'Burada beklenmeyen içerik var.';

  @override
  String get cfgMsgConfigUnexpectedFileKind => 'Bu dosya beklenen türde değil.';

  @override
  String get cfgMsgConfigUnexpectedSemicolon =>
      'Burada beklenmeyen bir noktalı virgül var.';

  @override
  String get cfgMsgConfigUnexpectedStatement =>
      'Burada beklenmeyen bir talimat var.';

  @override
  String get cfgMsgConfigUnexpectedTarget =>
      'Bu öğe beklenmeyen bir şeye işaret ediyor.';

  @override
  String get cfgMsgConfigUnknownReposConfAttribute =>
      'Bu kaynak ayarı tanınmadı.';

  @override
  String get cfgMsgConfigUnknownVariable => 'Bu ayar tanınmadı.';

  @override
  String get cfgMsgConfigUnsupportedPath => 'Bu dosya desteklenmiyor.';

  @override
  String get diagPermissionNetwork =>
      'Bu uygulamanın güncellemeleri kontrol etmek için internet erişimine ihtiyacı var. Kaynağı için ağ erişimine izin verin.';

  @override
  String get diagPermissionGeneric =>
      'Bu uygulama henüz verilmemiş bir izine ihtiyaç duyuyor.';

  @override
  String get diagSourceNotFound => 'Güncelleme kaynağı bu uygulamayı bulamadı.';

  @override
  String get diagSourceHttpError =>
      'Güncelleme kaynağına ulaşılamadı veya bir hata döndü.';

  @override
  String get diagGeneric =>
      'UpgradeAll bu uygulamayı kontrol ederken bir sorun fark etti.';

  @override
  String get channelStable => 'Kararlı';

  @override
  String get channelBeta => 'Beta';

  @override
  String get channelPrerelease => 'Önizleme';

  @override
  String get severityCritical => 'Kritik';

  @override
  String get severityHigh => 'Yüksek';

  @override
  String get severityMedium => 'Orta';

  @override
  String get severityLow => 'Düşük';

  @override
  String get logLevelTrace => 'İZLEME';

  @override
  String get logLevelDebug => 'HATA AYIKLAMA';

  @override
  String get logLevelInfo => 'BİLGİ';

  @override
  String get logLevelWarn => 'UYARI';

  @override
  String get logLevelError => 'HATA';

  @override
  String get autogenTitle => 'Uygulamaları otomatik ekle';

  @override
  String get autogenPreviewInstalled => 'Bu cihazdaki uygulamaları bul';

  @override
  String get autogenRefreshFdroid => 'F-Droid kataloğunu yenile';

  @override
  String get autogenPreviewFdroid => 'F-Droid ile eşleştir';

  @override
  String get autogenBridgeUnavailable =>
      'Uygulamaları otomatik olarak ekleme bu bağlantıda mevcut değildir.';

  @override
  String get autogenWorking => 'Çalışıyor…';

  @override
  String autogenFdroidStatus(String source, int apps, int releases) {
    return 'F-Droid uygulama listesi ($source): $apps uygulama, $releases sürüm';
  }

  @override
  String autogenCacheKey(String key) {
    return 'Kaydedilen katalog: $key';
  }

  @override
  String autogenScanStats(int seen, int returned, int system, int self) {
    return '$seen uygulama denetlendi, $returned tanesi tutuldu, $system sistem uygulaması ve UpgradeAll uygulamasının kendisi ($self) atlandı';
  }

  @override
  String get autogenCandidates => 'Eklenebilir';

  @override
  String get autogenSkipped => 'Atlandı';

  @override
  String get autogenDiagnostics => 'Sorunlar';

  @override
  String get autogenGithubSection => 'Bir GitHub deposundan oluştur';

  @override
  String get autogenGithubOwner => 'GitHub sahibi';

  @override
  String get autogenGithubRepo => 'GitHub deposu';

  @override
  String get autogenAndroidPackage => 'Android paket adı';

  @override
  String get autogenDisplayName => 'Görünen ad (isteğe bağlı)';

  @override
  String get autogenPreviewGithub => 'GitHub uygulamasını önizle';

  @override
  String get autogenGithubIncomplete =>
      'Sahibi, depoyu ve Android paket adını doldurun.';

  @override
  String get autogenFailed => 'Uygulamalar eklenemedi.';

  @override
  String get autogenConfirmTitle => 'Bu uygulamalar eklensin mi?';

  @override
  String autogenTargetRepo(String repo) {
    return 'Şuraya kaydedildi: $repo';
  }

  @override
  String get apply => 'Ekle';

  @override
  String get setupInstalledTitle => 'Yüklü uygulamaları ayarla';

  @override
  String setupPreviewUnavailable(String error) {
    return 'Yüklü uygulama listesi yüklenemedi: $error';
  }

  @override
  String setupApplyFailed(String error) {
    return 'Seçiminiz kaydedilemedi: $error';
  }

  @override
  String get setupInstalledFallback => 'Bu cihazda yüklü';

  @override
  String get setupTrackSelected => 'Seçilen uygulamaları takip et';

  @override
  String get setupApplying => 'Kaydediliyor…';

  @override
  String get migrationTitle => 'Eski sürümden aktar';

  @override
  String get migrationFailed => 'Eski sürümden aktarım başarısız oldu';

  @override
  String get migrationPreparing => 'Eski uygulama veritabanı hazırlanıyor';

  @override
  String get migrationNoDatabase => 'Eski sürüm verisi bulunamadı';

  @override
  String get migrationAlreadyDone => 'Eski sürüm zaten içe aktarıldı';

  @override
  String migrationImported(int count) {
    return 'Eski sürümden geçişte $count kayıt içe aktarıldı';
  }

  @override
  String migrationTrackedAfter(int count) {
    return '$count içe aktarma sonrası takip edilen uygulamalar';
  }

  @override
  String migrationMissingDefinition(String id) {
    return 'için uygulama bilgisi bulunamadı $id';
  }

  @override
  String get migrationStart => 'İçe aktarmayı başlat';

  @override
  String get migrationRunning => 'İçe aktarılıyor…';

  @override
  String get migrationBridgeUnavailable =>
      'Bu bağlantıda eski sürümden içe aktarma yapılamıyor.';

  @override
  String get migrationReady =>
      'UpgradeAll 0.x\'te takip ettiğiniz uygulamaları taşıyın.';

  @override
  String get migrationReports => 'İçe aktarma sonuçları';

  @override
  String migrationReportImported(String message, int count) {
    return '$message • içe aktarıldı $count';
  }

  @override
  String migrationWarning(String message) {
    return 'Not: $message';
  }

  @override
  String get taskInstallAndroidOnly =>
      'Yükleme sadece Android uygulamasında kullanılabilir.';

  @override
  String get taskInstalling => 'Yükleniyor…';

  @override
  String get taskChooseSaveLocation => 'Kaydetmek için yer seçin…';

  @override
  String get taskOpening => 'Açılıyor…';

  @override
  String get taskMoreInstallOptions => 'Daha fazla yükleme seçeneği';

  @override
  String get taskSaveTo => 'Şuraya kaydet…';

  @override
  String get taskOpenWith => 'Başka bir uygulama ile aç';

  @override
  String get taskWorking => 'Çalışıyor…';

  @override
  String get taskInstall => 'Yükle';

  @override
  String get taskSaved => 'Seçilen konuma kaydedildi.';

  @override
  String get taskModuleInstalled =>
      'Modül yüklendi. Etkinleştirmek için cihazınızı yeniden başlatın.';

  @override
  String get taskInstalled => 'Başarıyla yüklendi.';

  @override
  String get taskOpened => 'Başka bir uygulama ile açıldı.';

  @override
  String get taskSaveCancelled => 'Kaydetme iptal edildi.';

  @override
  String get taskInstallCancelled => 'Yükleme iptal edildi.';

  @override
  String get taskSaveFailed => 'Kaydetme başarısız';

  @override
  String get taskOpenFailed => 'Açma başarısız';

  @override
  String get taskInstallFailed => 'Yükleme başarısız';

  @override
  String taskFailureDetail(String prefix, String detail) {
    return '$prefix: $detail';
  }

  @override
  String get show => 'Göster';

  @override
  String get hide => 'Gizle';

  @override
  String get serverUnreachable =>
      'Sunucuya ulaşılamıyor. Bağlantıyı kontrol edin ve tekrar deneyin.';

  @override
  String get errorDetailHidden => 'Lütfen tekrar deneyin.';

  @override
  String get autogenSkipDuplicate =>
      'Bu uygulama birden fazla kez listelenmiş.';

  @override
  String get discoverInvalidReason => 'Bu uygulamanın bilgileri okunamadı.';

  @override
  String get setupCapCheckUpdates => 'Güncellemeleri kontrol et';

  @override
  String get setupCapDownload => 'İndir';

  @override
  String get setupCapDownloadFree => 'Ücretsiz uygulamaları indir';

  @override
  String get setupCapDownloadPaid => 'Ücretli uygulamaları indir';

  @override
  String get setupCapVersionHistory => 'Geçmiş sürümleri gör';

  @override
  String get setupCapHigherRateLimit => 'Daha az istek limiti';

  @override
  String get setupCapPrivateProjects => 'Özel projelere erişim';

  @override
  String get setupCapInstalledVersion => 'Yüklü sürümü oku';

  @override
  String get setupCapInstallModule => 'Modülleri yükle';

  @override
  String get setupModeAnonymous => 'Giriş yapmadan';

  @override
  String get setupModeAccount => 'Bir hesapla giriş yapıldı';

  @override
  String get setupModeToken => 'Erişim anahtarı';

  @override
  String get setupModeCookie => 'Tarayıcı ile giriş';

  @override
  String get setupModeWebLogin => 'Web ile giriş';

  @override
  String get setupModeDispenser => 'Paylaşılan giriş servisi';

  @override
  String get setupModeRoot => 'Root erişimi kullanır';

  @override
  String get setupModeFallback => 'Yedek giriş';

  @override
  String get setupPrefDispenserUrl => 'Paylaşılan giriş servisi adresi';

  @override
  String get autogenSourceCache => 'kaydedilmiş kopya';

  @override
  String get autogenSourceRefreshed => 'yeni güncellendi';

  @override
  String get autogenSourceStale => 'daha eski kaydedilmiş kopya';

  @override
  String get diagNotCheckedYet => 'Henüz kontrol edilmedi';

  @override
  String get summaryNoTrackedApps => 'Henüz izlenen uygulama yok';

  @override
  String get diagnosticDetails => 'Detaylar';

  @override
  String get diagnosticCopyDetails => 'Detayları kopyala';

  @override
  String get backupTitle => 'Yedekle ve geri yükle';

  @override
  String get backupEntryBody =>
      'Ayarlarınızı ve izlenen uygulamaları bir dosyaya veya WebDAV sunucusuna kaydedin veya geri yükleyin';

  @override
  String get permissionsTitle => 'İzinler';

  @override
  String permissionsSummaryPending(int count) {
    return '$count onayınızı bekliyor';
  }

  @override
  String permissionsSummaryAllGranted(int count) {
    return 'Tümü $count izin verildi';
  }

  @override
  String get permissionsSummaryNone => 'Onay gerekmiyor';

  @override
  String get permissionsIntro =>
      'Kaynaklar ve uygulama betikleri ağ kullanmadan veya çalışmadan önce izin ister. Sadece güvendiğiniz şeylere izin verin.';

  @override
  String get permissionsScriptsSection => 'Uygulama betikleri';

  @override
  String get permissionsSourcesSection => 'Kaynaklar';

  @override
  String get permissionAllowNetworkBody =>
      'Uygulamalardaki güncelleme betiklerinin internete erişmesini sağlar. Bunu yapmazsanız, bu uygulamalar yeni sürümleri kontrol edemez.';

  @override
  String permissionConnectHost(String host) {
    return 'Bağlan $host';
  }

  @override
  String permissionUseSource(String name) {
    return '$name kaynağını kullan';
  }

  @override
  String permissionInstallPackage(String package) {
    return 'Yükle $package';
  }

  @override
  String get permissionHookPostsync =>
      'Senkronizasyondan sonra betikleri çalıştır';

  @override
  String get permissionHookRepoPostsync =>
      'Senkronizasyondan sonra depo betiklerini çalıştır';

  @override
  String permissionBridge(String name) {
    return '$name bağlantısını kullan';
  }

  @override
  String get permissionGrantAction => 'İzin ver';

  @override
  String get permissionsEmpty => 'Hiçbir izin talep edilmedi.';

  @override
  String devicesCount(int count) {
    return '$count cihaz';
  }

  @override
  String get settingsBackgroundNotifications => 'Arka plan ve bildirimler';

  @override
  String get settingsInstallation => 'Kurulum';

  @override
  String backgroundSummaryEvery(String state, int hours) {
    return '$state · her $hours s';
  }

  @override
  String get backgroundSummaryOn => 'Açık';

  @override
  String get backgroundSummaryOff => 'Kapalı';

  @override
  String get backgroundSummaryAndroidOnly => 'Android\'de mevcut';

  @override
  String get installerSystemName => 'Sistem yükleyici';

  @override
  String get installerShizukuName => 'Shizuku';

  @override
  String get installerRootName => 'Root';

  @override
  String get permissionBannerGranted => 'İnternet erişimine izin verildi';

  @override
  String get permissionBannerManage => 'İzinleri yönetmek için dokunun';

  @override
  String get errorGeneric => 'Bir şeyler yanlış gitti. Lütfen tekrar deneyin.';

  @override
  String errorRepositoryNotSynced(String repo) {
    return 'Depo $repo henüz senkronize edilmedi. Uygulamaları keşfet\'ten senkronize edin, sonra tekrar deneyin.';
  }

  @override
  String get errorRepositoryNotSyncedUnknown =>
      'Bir depo henüz senkronize edilmedi. Uygulamaları keşfet bölümünden senkronize edin, sonra tekrar deneyin.';

  @override
  String get errorRepoSyncGitUnavailable =>
      'Git bu cihazda mevcut olmadığı için depo indirilemedi.';

  @override
  String get errorNetworkFailed =>
      'Ağ erişilemedi. Bağlantıyı kontrol edin ve tekrar deneyin.';

  @override
  String get errorGithubRateLimited =>
      'GitHub API hız sınırına ulaşıldı. Kaynaklar bölümüne bir GitHub token ekleyin veya daha sonra tekrar deneyin.';

  @override
  String get errorSourceAuthRequired =>
      'Güncelleme kaynağı kimlik doğrulaması gerektiriyor. Hesabını veya tokenını Kaynaklar bölümünde kontrol edin.';

  @override
  String get errorInvalidProxy =>
      'Yapılandırılmış HTTP proxy URL\'si geçersiz. Proxy ayarlarınızı kontrol edin.';

  @override
  String get errorTlsFailed =>
      'Güvenli bağlantı (TLS/sertifika) başarısız oldu. Ağınızı, sistem saatini veya TLS ayarlarını kontrol edin.';

  @override
  String discoverSyncFailedBanner(String alias, String error) {
    return 'Senkronize edilemedi $alias. $error';
  }

  @override
  String get discoverSyncFailedUnknown =>
      'Senkronizasyon tamamlanmadı, bu yüzden hiçbir uygulama indirilmedi. Tekrar deneyin.';

  @override
  String get autogenApply => 'Listelenen tüm uygulamaları ekle';

  @override
  String autogenApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uygulama eklendi',
      one: '1 uygulama eklendi',
    );
    return '$_temp0';
  }

  @override
  String get autogenPackagesToWrite => 'Eklenen uygulamalar:';

  @override
  String get autogenApplyAction => 'Ekle';

  @override
  String autogenSkipCovered(String repo) {
    return 'Zaten sağlayan $repo. Bunun yerine bu uygulamayı takip edebilirsiniz.';
  }

  @override
  String get autogenSkipCoveredUnknown =>
      'Başka bir kaynak tarafından zaten sağlandı. Bunun yerine o uygulamayı takip edebilirsiniz.';

  @override
  String get autogenSkipOther => 'Atlandı';

  @override
  String get autogenOpenExisting => 'Aç';

  @override
  String get autogenTrackFailed =>
      'Bu uygulama takip edilemedi. Tekrar deneyin.';

  @override
  String get fdroidRefreshNeedsPermission =>
      'F-Droid kataloğunu yenilemek için F-Droid\'i kullanma ve f-droid.org\'a bağlanma izni gerekir.';

  @override
  String get autogenCandidatesTitle => 'Ekleyebileceğiniz uygulamalar';

  @override
  String get webSignInTitle => 'UpgradeAll\'a giriş yap';

  @override
  String get webSignInBody => 'Bu sunucuda ayarlanan erişim jetonunu girin.';

  @override
  String get webSignInTokenLabel => 'Erişim jetonu';

  @override
  String get webSignInTokenHint => 'Sunucu jetonunuzu yapıştırın';

  @override
  String get webSignInTokenRequired => 'Lütfen sunucu erişim jetonunu girin.';

  @override
  String get webSignInAction => 'Giriş yap';

  @override
  String get webSignOutAction => 'Çıkış yap';

  @override
  String get statusUnknown => 'Bilinmiyor';

  @override
  String get statusUnknownLine => 'Yüklü sürüm bilinmiyor';

  @override
  String unknownStatusWithLatestLine(String latest) {
    return 'En Son $latest · yüklü sürüm bilinmiyor';
  }

  @override
  String get sectionStatusUnknown => 'Durum bilinmiyor';

  @override
  String statusUnknownSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paketin durumu bilinmiyor',
      one: '1 paketin durumu bilinmiyor',
    );
    return '$_temp0';
  }

  @override
  String get webStaleDataTitle => 'Kaydedilen veriler gösteriliyor';

  @override
  String webStaleDataBody(String error) {
    return 'Sunucudan yenilenemedi. Tekrar denemek için dokunun. $error';
  }

  @override
  String get webRetryAction => 'Tekrar dene';

  @override
  String get webSignInUnauthorized =>
      'Bu jeton kabul edilmedi. Sunucuda ayarlanan erişim jetonunu kontrol edin.';

  @override
  String get webSignInForbidden =>
      'Bu sunucu ağ adresinizden bağlantılara izin vermiyor.';

  @override
  String get backupConfirmTitle => 'Yedeği geri yüklemek istiyor musunuz?';

  @override
  String backupConfirmBody(String source, int count, String created) {
    return '$source $count dosya$created içeriyor.\n\nGeri yükleme, bu cihazdaki eşleşen ayar dosyalarının üzerine yazar. Yedekte bulunmayan dosyalar korunur.';
  }

  @override
  String backupConfirmCreated(String date) {
    return ' (oluşturuldu $date)';
  }

  @override
  String backupConfirmLocalRecipes(int count) {
    return 'Yerel veya oluşturulmuş paket dosyaları: $count';
  }

  @override
  String get backupConfirmScriptsWarning =>
      'Uyarı: Bu yedek, UpgradeAll içinde çalıştırılabilecek betikleri içerir:';

  @override
  String backupConfirmPermissions(int count) {
    return 'Bu yedekteki izin izinleri ($count):';
  }

  @override
  String get backupConfirmRestorePermissions =>
      'Bu izin izinlerini de geri yükle';

  @override
  String get backupCancel => 'İptal';

  @override
  String get backupRestoreAction => 'Geri Yükle';

  @override
  String get backupSourceDefault => 'Yedek';

  @override
  String backupWarningsTitle(int count) {
    return 'Notlar ($count):';
  }

  @override
  String backupRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dosya',
      one: '1 dosya',
    );
    return 'Geri yüklendi $_temp0.';
  }

  @override
  String backupRestoredSkipped(int count, String skipped) {
    return 'Geri yüklendi $count dosya. Atlandı: $skipped.';
  }

  @override
  String backupSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dosya',
      one: '1 dosya',
    );
    return 'Yedek kaydedildi ($_temp0).';
  }

  @override
  String backupTooLarge(int limit) {
    return 'Yedek kaydedilemeyecek veya geri yüklenemeyecek kadar büyük (limit $limit MB).';
  }

  @override
  String get backupPermissionsNotRestored =>
      'İzin izinleri geri yüklenmedi. Bu cihazdaki mevcut izinleriniz saklandı.';

  @override
  String get backupFilePermissions => 'İzin izinleri';

  @override
  String get backupFileSources => 'Uygulama kaynak ayarları';

  @override
  String get backupFileTrackedApps => 'Takip edilen uygulamalar';

  @override
  String backupWarningItem(String file, String message) {
    return '$file: $message';
  }

  @override
  String get backupKeptCredentials =>
      'Bu cihazda zaten kaydedilmiş oturum açma bilgilerini korudu.';

  @override
  String get backupRemovedCredentials =>
      'Yedekler gizleri içermediğinden oturum açma bilgileri kaldırıldı. Geri yükledikten sonra bunları tekrar girmeniz gerekebilir.';

  @override
  String get backupPossibleSecret =>
      'Bu dosya gizli bir erişim tokeni içerebilir. Yedeği özel tutun ve tokeni güvenli bir depolamaya taşıyın.';

  @override
  String get backupPortableSources =>
      'Yedek başka bir cihazda kullanılabilmesi için bir uygulama kaynağının kaydedilen konumu ayarlandı.';

  @override
  String get backupSkippedLink =>
      'Başka bir dosya veya klasöre bu bağlantı yedeklenmedi.';

  @override
  String get backupSkippedBinary =>
      'Bu dosya bir metin dosyası olmadığı için yedeklenmedi.';

  @override
  String get backupWarningUnknown =>
      'Bu yedeğin bir bölümünde bir sorun oluştu. Yedekleme ve geri yükleme ayarlarınızı kontrol edin.';

  @override
  String get backupUnknownDate => 'bilinmeyen tarih';

  @override
  String backupDateTime(String date, String time) {
    return '$date, $time';
  }

  @override
  String get backupListSeparator => ', ';

  @override
  String get backupSentenceSeparator => ' ';

  @override
  String get taskInstallUnverifiedTitle => 'Doğrulanmamış kurulumu onayla';

  @override
  String get taskInstallUnverifiedBody =>
      'Bu APK\'nin yayınlanmış bir özet değeri yok ve HTTPS üzerinden indirildiği doğrulanmadı. Yalnızca kaynağa güveniyorsanız devam edin.';

  @override
  String get taskInstallUnverifiedConfirm => 'Yine de yükle';

  @override
  String get taskInstallErrorUnverifiedConfirmationRequired =>
      'Onay gerekli çünkü bu APK\'nin özet değeri yok ve HTTPS üzerinden doğrulanmadı.';

  @override
  String get taskInstallErrorPlanMissing =>
      'Bu indirme doğrudan kurulamaz. \"Başka bir uygulama ile aç\" veya \"... olarak kaydet\" kullanın.';

  @override
  String get taskInstallErrorSha256Mismatch =>
      'İndirilen dosyanın doğrulaması başarısız oldu. Lütfen yeniden indirin.';

  @override
  String get taskInstallErrorArtifactMissing =>
      'İndirilen dosya artık mevcut değil. Lütfen yeniden indirin.';

  @override
  String get taskInstallErrorArtifactChanged =>
      'İndirilen dosya indirme sonrasında değişti. Lütfen tekrar indirin.';

  @override
  String get taskInstallErrorTaskNotReady =>
      'Bu indirme artık kurulum için beklemiyor.';

  @override
  String get taskInstallErrorPermissionRequired =>
      'Sistem ayarlarında UpgradeAll\'in bilinmeyen uygulamaları yüklemesine izin verin, sonra tekrar deneyin.';

  @override
  String get taskInstallErrorPackageMismatch =>
      'Bu APK izlenen uygulamanın paket adıyla eşleşmiyor ve engellendi.';

  @override
  String get taskInstallErrorInvalidArtifact =>
      'İndirilen dosya geçerli bir APK paketi değil.';

  @override
  String get taskInstallErrorNoHandler =>
      'Bu cihazdaki hiçbir uygulama bu dosyayı açamaz.';

  @override
  String get taskInstallErrorRootUnavailable =>
      'Root erişimi mevcut değil. Ayarlardan başka bir yükleyici seçin.';

  @override
  String get taskInstallErrorShizukuUnavailable =>
      'Shizuku mevcut değil veya yetkilendirilmemiş. Shizuku\'yu açın veya Ayarlardan başka bir yükleyici seçin.';

  @override
  String get taskOpenWithoutPlanTitle => 'Başka bir uygulama ile açılsın mı?';

  @override
  String get taskOpenWithoutPlanBody =>
      'UpgradeAll bu dosyayı doğrudan yükleyemez. Başka bir uygulama ile açmayı deneyebilirsiniz. Kaynağa güveniyorsanız devam edin.';

  @override
  String get taskOpenWithoutPlanConfirm => 'Başka bir uygulama ile aç';

  @override
  String get taskOpenCancelled => 'Açma işlemi iptal edildi.';

  @override
  String get taskInstallPermissionTitle =>
      'UpgradeAll\'in uygulamaları yüklemesine izin verin';

  @override
  String get taskInstallPermissionBody =>
      'UpgradeAll uygulamaları yükleyebilmesi için Android’inizin iznine ihtiyacı var. Ayarları açın ve \"Bu kaynaktan izin ver\" seçeneğini açın. Geri döndüğünüzde yükleme devam edecektir.';

  @override
  String get taskInstallOpenPermissionSettings => 'Ayarları aç';

  @override
  String get taskInstallPermissionStillDenied =>
      'UpgradeAll hâlâ uygulama yüklemeye izin verilmiyor. Ayarları tekrar açabilir veya dosyayı kaydedebilirsiniz.';

  @override
  String get taskInstallPermissionSettingsFailed =>
      'Android ayarları açılamadı. Sistemde UpgradeAll uygulamasının bilinmeyen uygulamaları yüklemesine izin verin, sonra tekrar deneyin.';

  @override
  String get setupReviewPermissions => 'İzinleri gözden geçir';

  @override
  String get downloadAction => 'İndir';

  @override
  String updateCheckReadyToDownload(String version) {
    return 'En son sürüm $version indirmeye hazır';
  }

  @override
  String get updateCheckDownloadReady => 'Bir güncelleme indirilmeye hazır';

  @override
  String get updateCheckUpToDate => 'Zaten güncel';

  @override
  String get updateCheckNoCandidates => 'İndirilebilir sürüm bulunamadı';

  @override
  String permissionsRequiredCount(int count) {
    return '$count gerekli izin';
  }

  @override
  String get submittedTask => 'Görevlerinize eklendi.';

  @override
  String get permissionsGranted => 'İzinler verildi';

  @override
  String updateChecksFailed(int failed, int total, String detail) {
    return '$total uygulamadan $failed tanesi denetlenemedi. $detail';
  }

  @override
  String get installAvailability => 'Yüklemenin diğer yolları';

  @override
  String get httpTimeoutTitle => 'İstek zaman aşımı';

  @override
  String get httpTimeoutBody =>
      'Bir kaynağın yanıt vermesi için ne kadar süre bekleyeceğiniz. Yavaş bağlantıda 60 saniye deneyin.';

  @override
  String get httpTimeoutUnit => 's';

  @override
  String get httpTimeoutInvalid => 'En az 1';

  @override
  String httpTimeoutSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get sourcesAccess => 'İzinler & cihazlar';

  @override
  String get webdavSaveFailed => 'WebDAV ayarları kaydedilemedi.';

  @override
  String get webSignInUnreachable =>
      'Sunucuya ulaşılamadı. Sunucunun çalıştığını kontrol edin ve tekrar deneyin.';

  @override
  String get autogenPasteUrlBody =>
      'Formu bir GitHub veya GitLab bağlantısından doldurun.';

  @override
  String get addPackageUnknownBody =>
      'Bağlantıyı kontrol edin veya aşağıdan uygulamayı başka bir şekilde ekleyin.';

  @override
  String get settingsNetworkTls => 'Sunucu, ağ ve TLS';

  @override
  String get settingsNetworkTlsBody =>
      'Sertifika güven sırası, özel CA sertifikaları ve yerel RPC sunucusu';

  @override
  String get networkTlsTitle => 'Sunucu, ağ ve TLS';

  @override
  String get tlsSectionTitle => 'TLS ve sertifikalar';

  @override
  String get tlsPriorityTitle => 'Sertifika güven sırası';

  @override
  String get tlsPriorityBody =>
      'İşletim sistemi sertifikalarına (özel CA\'lar dahil) mı yoksa dahili kök sertifikalara mı öncelik vereceğinizi seçin.';

  @override
  String get tlsPrioritySystem => 'Önce sistem';

  @override
  String get tlsPriorityBuiltin => 'Önce dahili';

  @override
  String get tlsExtraCaTitle => 'Özel CA sertifikaları';

  @override
  String get tlsExtraCaBody =>
      'HTTPS istekleri için güvenilen PEM veya DER sertifika dosyası yollarını ekleyin.';

  @override
  String get tlsExtraCaEmpty => 'Özel CA sertifikası yapılandırılmamış.';

  @override
  String get tlsExtraCaAdd => 'Sertifika yolu ekle';

  @override
  String get tlsExtraCaAddTitle => 'Özel CA sertifikası ekle';

  @override
  String get tlsExtraCaPathLabel => 'Sertifika dosya yolu';

  @override
  String get tlsExtraCaPathHint => 'Ör. /etc/ssl/certs/my-ca.pem';

  @override
  String get tlsExtraCaPathInvalid => 'Geçerli bir sertifika dosya yolu girin.';

  @override
  String get tlsSaveAction => 'TLS ayarlarını kaydet';

  @override
  String get tlsSaved => 'TLS ayarları kaydedildi.';

  @override
  String get serverSectionTitle => 'Yerel RPC sunucusu';

  @override
  String get serverUnavailableNote =>
      'Yerel RPC sunucusu kontrolleri yalnızca yerel bir getter örneği üzerinde çalıştırılırken kullanılabilir.';

  @override
  String serverStatusRunning(String address) {
    return 'Çalışıyor $address';
  }

  @override
  String get serverStatusStopped => 'Durduruldu';

  @override
  String get serverStartAction => 'Başlat';

  @override
  String get serverStopAction => 'Durdur';

  @override
  String get serverExposeTitle => 'Yerel ağda aç';

  @override
  String get serverExposeBody =>
      'Yalnızca localhost yerine tüm ağ arabirimlerinde (0.0.0.0) dinle.';

  @override
  String get serverAdvancedToggle => 'Gelişmiş adres ve belirteç';

  @override
  String get serverBindLabel => 'Bağlanacak adres (isteğe bağlı)';

  @override
  String get serverBindHint => '127.0.0.1:7420 veya 0.0.0.0:7420';

  @override
  String get serverBindInvalid =>
      'Geçerli bir host:port adresi girin (örneğin 127.0.0.1:7420 veya [::1]:7420).';

  @override
  String get serverTokenLabel =>
      'Paylaşılan kimlik doğrulama belirteci (isteğe bağlı)';

  @override
  String get serverTokenHint => 'Mevcut belirteci korumak için boş bırakın';

  @override
  String get serverTokenConfigured =>
      'Paylaşılan bir kimlik doğrulama belirteci yapılandırıldı.';

  @override
  String get serverTokenClear => 'Belirteci temizle';

  @override
  String get serverAllowlistTitle => 'IP izin listesi ile sınırla';

  @override
  String get serverAllowlistBody =>
      'Yalnızca listelenen IP adreslerinden veya CIDR aralıklarından RPC bağlantılarını kabul et.';

  @override
  String get serverAllowlistEmpty => 'Henüz eklenmiş izinli IP yok.';

  @override
  String get serverAllowlistAdd => 'IP veya alt ağ ekle';

  @override
  String get serverAllowlistAddTitle => 'İzin verilen IP veya CIDR ekle';

  @override
  String get serverAllowlistInputLabel => 'IP adresi veya CIDR';

  @override
  String get serverAllowlistInputHint => '192.168.1.0/24 veya 10.0.0.5';

  @override
  String get serverAllowlistInvalid =>
      'Geçerli bir IPv4/IPv6 adresi veya CIDR aralığı girin.';

  @override
  String get serverSaveAction => 'Sunucu ayarlarını kaydet';

  @override
  String get serverSaved => 'Sunucu ayarları kaydedildi.';

  @override
  String get serverSavedRestartNote =>
      'Sunucu ayarları kaydedildi. Değişikliklerin uygulanması için sunucuyu yeniden başlatın.';

  @override
  String get backupConfirmPreferences =>
      'Uygulama tercihlerini (tema, dil, zaman aşımı) içerir. Parolalar ve jetonlar asla dahil edilmez.';

  @override
  String get backupReplaceModeTitle => 'Mevcut yapılandırmayı değiştir';

  @override
  String get backupReplaceModeBody =>
      'Bu yedeklemede olmayan yerel yapılandırma dosyalarını kaldırır. Güvenli birleştirme için bırakın.';

  @override
  String get backupReplaceConfirmTitle =>
      'Mevcut yapılandırmayı değiştirilsin mi?';

  @override
  String get backupReplaceConfirmBody =>
      'Bu, yedeklemede bulunmayan yerel yapılandırma dosyalarını silecektir. Parolalar ve jetonlar etkilenmez. Devam edilsin mi?';

  @override
  String get backupReplaceConfirmAction => 'Değiştir ve geri yükle';

  @override
  String backupRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fazla dosya kaldırıldı.',
      one: '1 fazla dosya kaldırıldı.',
    );
    return '$_temp0';
  }

  @override
  String get backupPreferencesRestored => 'Uygulama tercihleri geri yüklendi.';

  @override
  String get webdavDesktopPasswordNote =>
      'Masaüstünde, WebDAV parolası bu oturum için bellekte tutulur ve asla yedeklere dahil edilmez.';

  @override
  String get backupConfirmOtherPermission => 'Diğer izin';

  @override
  String get readyToInstall => 'Yüklemeye hazır';

  @override
  String get abiMismatchTitle => 'Yanlış paket mimarisi';

  @override
  String abiMismatchAndroid(String abi, String abis) {
    return 'Bu UpgradeAll paketi, bu cihazın mimarisi için getter kütüphanesini içermiyor. Cihaz mimarisi: $abi (destekleniyor: $abis). $abi için UpgradeAll APK\'sını indirin veya evrensel APK\'yı.';
  }

  @override
  String abiMismatchLinux(String arch) {
    return 'Bu UpgradeAll paketi bu cihazın mimarisiyle eşleşmiyor, bu nedenle getter başlatılamıyor. Cihaz mimarisi: $arch. UpgradeAll-$arch.AppImage\'ı indirin.';
  }

  @override
  String get discoverAppsAction => 'Uygulama keşfet';

  @override
  String get sourcesManagementTooltip => 'Kaynakları yönet';

  @override
  String get libraryLastCheckedJustNow => 'Son kontrol: az önce';

  @override
  String libraryLastCheckedMinutes(int minutes) {
    return 'Son kontrol: $minutes dk önce';
  }

  @override
  String libraryLastCheckedHours(int hours) {
    return 'Son kontrol: $hours sa önce';
  }

  @override
  String get libraryLastCheckedNotYet => 'Henüz kontrol edilmedi';

  @override
  String libraryInProgressHeader(int count) {
    return 'Devam eden - $count';
  }

  @override
  String libraryUpdatesAvailableBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count güncelleme mevcut',
      one: '1 güncelleme mevcut',
    );
    return '$_temp0';
  }

  @override
  String libraryUpToDateHeader(int count) {
    return 'Güncel - $count';
  }

  @override
  String libraryAllAppsHeader(int count) {
    return 'Uygulamalar - $count';
  }

  @override
  String libraryRecentTasksHeader(int count) {
    return 'Son görevler - $count';
  }

  @override
  String get librarySortName => 'Sırala: Ad';

  @override
  String get librarySortStatus => 'Sırala: Durum';

  @override
  String get librarySortSource => 'Sırala: Kaynak';

  @override
  String get discoverSearchOrPasteHint =>
      'Uygulama ara veya GitHub / GitLab / F-Droid URL yapıştır';

  @override
  String get discoverDirectAddTitle => 'Yapıştırılan URL veya kimlikten ekle';

  @override
  String get discoverDirectAddAction => 'Şimdi ekle';

  @override
  String get discoverScanInstalledApps => 'Yüklü uygulamaları tara';

  @override
  String get discoverStarredTitle => 'Yıldızlı depolar';

  @override
  String get discoverStarredEmpty => 'Yıldızlı depo bulunamadı.';

  @override
  String get discoverStarredLoadMore => 'Daha fazla yükle';

  @override
  String get discoverStarredAdded => 'Eklendi';

  @override
  String get discoverStarredAdd => 'Ekle';

  @override
  String discoverBindPatTitle(String provider) {
    return '$provider hesabını bağla (PAT)';
  }

  @override
  String get discoverBindPatBody =>
      'Yıldızlı depolarınıza göz atmak ve API limitlerini artırmak için salt okunur bir PAT bağlayın.';

  @override
  String discoverBindPatRejectedBody(String provider) {
    return 'Kayıtlı belirteç $provider tarafından reddedildi. Devam etmek için yeni bir salt okunur PAT bağlayın.';
  }

  @override
  String get discoverBindPatButton => 'PAT bağla';

  @override
  String get discoverChangePatButton => 'PAT güncelle';

  @override
  String discoverCreatePatLink(String provider) {
    return '$provider üzerinde salt okunur belirteç oluştur';
  }

  @override
  String get discoverPatFieldLabel => 'Kişisel Erişim Belirteci (PAT)';

  @override
  String get discoverGitlabHostLabel => 'GitLab sunucusu (isteğe bağlı)';

  @override
  String get discoverGitlabHostHint => 'https://gitlab.com';

  @override
  String discoverPatSaved(String provider) {
    return '$provider belirteci kaydedildi';
  }

  @override
  String get tokenScopesCheckButton => 'İzinleri kontrol et';

  @override
  String tokenScopesDialogTitle(String provider) {
    return '$provider belirteç izinleri';
  }

  @override
  String get tokenScopesInfoTooltip => 'Ham kapsam kimliklerini göster';

  @override
  String get tokenScopesRawIdsHeader => 'Ham kapsam kimlikleri';

  @override
  String get tokenScopesAccountLabel => 'Hesap';

  @override
  String get tokenScopesTokenNameLabel => 'Belirteç adı';

  @override
  String get tokenScopesTokenKindLabel => 'Belirteç türü';

  @override
  String get tokenScopesKindFineGrained => 'Ayrıntılı PAT';

  @override
  String get tokenScopesKindClassic => 'Klasik PAT';

  @override
  String get tokenScopesKindGitlab => 'GitLab PAT';

  @override
  String get tokenScopesRateLimitLabel => 'API limiti';

  @override
  String tokenScopesRateLimitValue(int remaining, int limit) {
    return '$remaining / $limit kaldı';
  }

  @override
  String get tokenScopesExpiresLabel => 'Sona erme';

  @override
  String get tokenScopesStatusLabel => 'Durum';

  @override
  String get tokenScopesStatusActive => 'Etkin';

  @override
  String get tokenScopesStatusRevoked => 'İptal edildi';

  @override
  String get tokenScopesStatusInactive => 'Etkin değil';

  @override
  String get tokenScopesPermissionsHeader => 'İzinler';

  @override
  String get tokenScopesStarredAccessGranted =>
      'Yıldızlı depoları oku (doğrulandı)';

  @override
  String get tokenScopesStarredAccessDenied =>
      'Yıldızlı depolara erişim izni yok';

  @override
  String get tokenScopesNoRawIds =>
      'Açık OAuth Scope başlığı yok (ayrıntılı belirteç)';

  @override
  String get scopeDescReadApi => 'Salt okunur API erişimi';

  @override
  String get scopeDescApi => 'Tam API okuma/yazma erişimi';

  @override
  String get scopeDescReadUser => 'Kullanıcı profilini oku';

  @override
  String get scopeDescReadRepository => 'Depo içeriğini oku';

  @override
  String get scopeDescReadRegistry => 'Konteyner kayıt defterini oku';

  @override
  String get scopeDescRepo =>
      'Herkese açık ve özel depolar üzerinde tam kontrol';

  @override
  String get scopeDescPublicRepo => 'Herkese açık depolara erişim';

  @override
  String get scopeDescReadOrg => 'Kuruluş bilgilerini oku';

  @override
  String get scopeDescReadPackages => 'Paketleri oku';

  @override
  String get scopeDescStarringRead => 'Yıldızlı depoları oku';

  @override
  String get scopeDescPublicReadOnly =>
      'Herkese açık depolara salt okunur erişim';

  @override
  String get scopeDescOther => 'Diğer izin';

  @override
  String get sourceGroupAppStores => 'Uygulama mağazaları';

  @override
  String get sourceGroupCodeHosting => 'Kod barındırma';

  @override
  String get copiedToClipboard => 'Panoya kopyalandı';

  @override
  String get checkUpdates => 'Güncellemeleri denetle';

  @override
  String get taskInstallOpenSettings => 'Ayarları aç';

  @override
  String get libraryEmptyTitle => 'Henüz izlenen uygulama yok';

  @override
  String get unsavedChangesTitle => 'Kaydedilmemiş değişiklikler';

  @override
  String get unsavedChangesBody =>
      'Ayrılmadan önce değişikliklerinizi kaydetmek ister misiniz?';

  @override
  String get unsavedChangesSaveAndLeave => 'Kaydet ve çık';

  @override
  String get unsavedChangesDiscardAndLeave => 'Kaydetmeden çık';

  @override
  String get unsavedChangesKeepEditing => 'Düzenlemeye devam et';

  @override
  String get sectionUnusedDependencies => 'Unused dependencies';

  @override
  String unusedDependenciesCount(int count) {
    return 'Unused dependencies ($count)';
  }

  @override
  String get unusedDependencySubtitle =>
      'Artık hiçbir uygulama tarafından gerekmiyor';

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
    return 'Bu işlem, yüklü hiçbir uygulamanın artık ihtiyaç duymadığı $count kullanılmayan bağımlılığı kaldıracak.';
  }

  @override
  String uninstallDependencyDone(String name) {
    return 'Uninstalled $name';
  }

  @override
  String uninstallAllDone(int count) {
    return '$count kullanılmayan bağımlılık kaldırıldı';
  }

  @override
  String keepDependencyDone(String name) {
    return '$name elle yüklenmiş olarak korundu';
  }

  @override
  String get detailDependencies => 'Dependencies';

  @override
  String get detailRequiredBy => 'Required by';

  @override
  String get autoInstalledDependencyBadge =>
      'Bağımlılık olarak otomatik yüklendi';

  @override
  String get keepAsManualAction => 'Elle yüklenmiş olarak koru';

  @override
  String get dependencyMissing => 'Not installed';

  @override
  String get dependencyConflictTitle => 'Version dependency conflict';

  @override
  String get telegramSourceTitle => 'Telegram Kanalı kaynağı';

  @override
  String get telegramSourceSubtitle =>
      'Subscribe to public or joined private Telegram channels as software sources.';

  @override
  String get telegramModeMtprotoRecommended => 'MTProto modu (Önerilen)';

  @override
  String get telegramModeAnonymousPublic => 'Anonim herkese açık mod';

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
  String get telegramSignOutButton => 'Çıkış yap';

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
    return '$platform kaynakları ($count)';
  }

  @override
  String get sourcesAllPlatforms => 'Yazılım kaynakları';

  @override
  String get sourcesOtherPlatformRepositories =>
      'Diğer platformlar için depolar';

  @override
  String get discoverPlatformFilter => 'Platforma göre filtrele';

  @override
  String get discoverAllPlatforms => 'Tüm platformlar';

  @override
  String get syspkgTitle => 'Sistem paket yöneticileri';

  @override
  String get syspkgDescription =>
      'Yüklü yazılımları doğrudan yerel paket veritabanlarından okur ve yönetici ayrıcalıkları olmadan güncellemeleri denetler.';

  @override
  String get syspkgAllPlatforms => 'Tüm platformlar';

  @override
  String get syspkgDetected => 'Algılandı';

  @override
  String get syspkgNotDetected => 'Algılanmadı';

  @override
  String get syspkgCheckUpdates => 'Güncellemeleri denetle';

  @override
  String get syspkgSearch => 'Yüklü paketlerde ara';

  @override
  String get syspkgUpdatesOnly => 'Yalnızca güncellemeler';

  @override
  String get syspkgNoManagers => 'Bu cihazda paket yöneticisi algılanmadı.';

  @override
  String get syspkgEmpty => 'Eşleşen paket yok.';

  @override
  String get syspkgInstall => 'Yükle';

  @override
  String get syspkgUpgrade => 'Yükselt';

  @override
  String get syspkgPackageName => 'Paket adı';

  @override
  String get syspkgScopeUser => 'Geçerli kullanıcı';

  @override
  String get syspkgScopeSystem => 'Sistem geneli';

  @override
  String get syspkgPermissionNotice =>
      'İşlem yönetici ayrıcalıkları olmadan başlar. İzin reddedilirse sistem yetkilendirme ister.';

  @override
  String syspkgInstallPackage(String package) {
    return '$package paketini yükle';
  }

  @override
  String syspkgUpgradePackage(String package) {
    return '$package paketini yükselt';
  }

  @override
  String syspkgSuccess(String package) {
    return '$package için işlem tamamlandı.';
  }

  @override
  String syspkgSuccessElevated(String package, String method) {
    return '$package için işlem $method yetkilendirmesiyle tamamlandı.';
  }

  @override
  String syspkgFailed(String package) {
    return '$package için işlem başarısız oldu.';
  }

  @override
  String syspkgVersionUpdate(String current, String latest) {
    return '$current → $latest';
  }

  @override
  String syspkgInstalledVersion(String current) {
    return 'Yüklü: $current';
  }

  @override
  String get syspkgFreeBsdPorts => 'FreeBSD Ports';

  @override
  String get platformFreeBsd => 'FreeBSD';

  @override
  String get remoteHostsTitle => 'Uzak makineler';

  @override
  String get remoteHostsSubtitle =>
      'SSH üzerinden diğer makinelerde güncelleme denetimi, bağımlılık, indirme ve kurulum komutlarını çalıştırın';

  @override
  String get remoteHostAdd => 'Uzak makine ekle';

  @override
  String get remoteHostEdit => 'Uzak makineyi düzenle';

  @override
  String get remoteHostDelete => 'Uzak makineyi sil';

  @override
  String get remoteHostsEmpty => 'Henüz uzak makine yok';

  @override
  String get remoteHostLabel => 'Ad';

  @override
  String get remoteHostAddress => 'Makine';

  @override
  String get remoteHostPort => 'Bağlantı noktası';

  @override
  String get remoteHostUser => 'Kullanıcı adı';

  @override
  String get remoteHostCredential => 'SSH anahtarı';

  @override
  String get remoteHostCredentialDefault =>
      'Varsayılan SSH anahtarları ve aracısı';

  @override
  String get remoteShellCommand => 'Özel uzak kabuk komutu';

  @override
  String get remoteShellCommandHint =>
      'İsteğe bağlı. Uzak makinede bir şey çalıştıran herhangi bir komut, örneğin: tailscale ssh user@host';

  @override
  String get remoteHostCacheDir => 'Uzak önbellek dizini';

  @override
  String get remoteHostCacheDirHint =>
      'İsteğe bağlı. Uzak sistemin önbellek dizinini kullanmak için boş bırakın';

  @override
  String get remoteHostDataDir => 'Uzak getter veri dizini';

  @override
  String get remoteOperation => 'İşlem';

  @override
  String get remoteOpCheck => 'Güncellemeleri denetle';

  @override
  String get remoteOpDeps => 'Bağımlılıkları göster';

  @override
  String get remoteOpDepclean => 'Kullanılmayan bağımlılıkları temizle';

  @override
  String get remoteOpDownload => 'İndir';

  @override
  String get remoteOpInstall => 'Kur veya yükselt';

  @override
  String get remotePackageId => 'Paket kimliği';

  @override
  String get remoteCustomArgs => 'Özel getter bağımsız değişkenleri';

  @override
  String get remoteCustomArgsHint =>
      'İsteğe bağlı. İşlemin yerine geçer, örneğin: app check category/package';

  @override
  String get remoteEphemeral =>
      'İşlemden sonra geçici getter\'ı uzak makineden kaldır';

  @override
  String get remoteRun => 'Uzak makinede çalıştır';

  @override
  String get remoteResult => 'Sonuç';

  @override
  String get remoteSave => 'Kaydet';

  @override
  String get remoteCancel => 'İptal';

  @override
  String get diagDownloadIntegrityFailed =>
      'İndirilen dosya bütünlük doğrulamasından geçemedi ve silindi. Lütfen indirmeyi yeniden deneyin.';

  @override
  String get appimageTitle => 'AppImage';

  @override
  String get appimageDescription =>
      'Bu bilgisayardaki AppImage dosyalarını izleyin, sürümlerini görün ve dosyayı değiştirerek güncelleyin. Yönetici hakları gerekmez.';

  @override
  String get appimageAdd => 'AppImage ekle…';

  @override
  String get appimageFileTypeLabel => 'AppImage dosyaları';

  @override
  String get appimageScan => 'Yeniden tara';

  @override
  String get appimageFound => 'Bu bilgisayarda bulunanlar';

  @override
  String appimageScannedFolders(String dirs) {
    return 'Taranan klasörler: $dirs';
  }

  @override
  String get appimageNoFound =>
      'Bu klasörlerde yeni AppImage dosyası bulunamadı. Herhangi bir yerden seçmek için “AppImage ekle…” düğmesini kullanın.';

  @override
  String get appimageAddFound => 'Ekle';

  @override
  String get appimageTracked => 'İzlenen AppImage dosyaları';

  @override
  String get appimageEmpty => 'Henüz izlenen AppImage yok.';

  @override
  String appimageVersion(String version) {
    return 'Sürüm: $version';
  }

  @override
  String get appimageUnknownVersion => 'Bilinmiyor';

  @override
  String appimageAdded(String name) {
    return '$name eklendi.';
  }

  @override
  String get appimageBindSource => 'Kaynak seç';

  @override
  String appimageBoundTo(String source) {
    return 'Kaynak: $source';
  }

  @override
  String get appimageUnbound => 'Henüz kaynak seçilmedi';

  @override
  String get appimageSuggested =>
      'Bu AppImage içinde saklanan güncelleme bilgisinden dolduruldu.';

  @override
  String get appimageSourceKind => 'Kaynak türü';

  @override
  String get appimageKindGitea => 'Codeberg / Gitea / Forgejo';

  @override
  String get appimageKindPackage => 'Eklenen bir kaynaktaki paket';

  @override
  String get appimageKindUrl => 'Doğrudan indirme bağlantısı';

  @override
  String get appimageOwner => 'Sahip';

  @override
  String get appimageRepo => 'Depo';

  @override
  String get appimageApiBaseUrl => 'API temel URL’si (isteğe bağlı)';

  @override
  String get appimagePackageId => 'Paket kimliği';

  @override
  String get appimageRepositoryId => 'Kaynak kimliği (isteğe bağlı)';

  @override
  String get appimageUrl => '.AppImage indirme bağlantısı';

  @override
  String get appimageInclude =>
      'Dosya adı filtresi (düzenli ifade, isteğe bağlı)';

  @override
  String get appimageSave => 'Kaydet';

  @override
  String get appimageCancel => 'İptal';

  @override
  String get appimageUnbind => 'Kaynağı kaldır';

  @override
  String get appimageCheck => 'Güncellemeleri denetle';

  @override
  String get appimageCheckAll => 'Tüm güncellemeleri denetle';

  @override
  String get appimageUpdate => 'Güncelle';

  @override
  String get appimageRemove => 'İzlemeyi bırak';

  @override
  String appimageUpdateAvailable(String version) {
    return 'Güncelleme var: $version';
  }

  @override
  String get appimageUpToDate => 'Güncel';

  @override
  String appimageUpdated(String version) {
    return '$version sürümüne güncellendi.';
  }

  @override
  String get appimageNoMatchingAsset =>
      'Kaynakta bu mimari için .AppImage yok.';

  @override
  String get appimageNotWritable =>
      'Bu dosyanın bulunduğu klasöre yazılamıyor, bu yüzden dosya değiştirilmedi.';

  @override
  String get appImageInstallTitle => 'UpgradeAll kurulsun mu?';

  @override
  String get appImageInstallBody =>
      'UpgradeAll\'u doğrudan indirdiğiniz dosyadan çalıştırıyorsunuz. Kullanıcı hesabınız için kurulsun mu? Kişisel uygulamalar klasörünüze kopyalanır, uygulama menüsüne eklenir ve ardından kendini güncelleyebilir. Özgün dosya yerinde kalır.';

  @override
  String get appImageInstallAction => 'Kur';

  @override
  String get appImageInstallNotNow => 'Şimdi değil';

  @override
  String get appImageInstallDontAskAgain => 'Bir daha sorma';

  @override
  String get appImageInstalledTitle => 'UpgradeAll kuruldu';

  @override
  String get appImageInstalledBody =>
      'UpgradeAll kişisel uygulamalar klasörünüze kopyalandı ve uygulama menüsüne eklendi. Kurulu kopya şimdi açılsın mı?';

  @override
  String get appImageInstalledLaunch => 'Kurulu kopyayı aç';

  @override
  String get appImageInstalledLater => 'Şimdi değil';

  @override
  String appImageInstallFailed(String error) {
    return 'UpgradeAll kurulamadı: $error';
  }

  @override
  String get appImageUninstall => 'Kurulu kopyayı kaldır';

  @override
  String get appImageUninstallSubtitle =>
      'Kurulu AppImage\'ı, uygulama menüsü girdisini ve simgesini kaldırır';

  @override
  String get appImageUninstallBody =>
      'Bu işlem kurulu AppImage\'ı, uygulama menüsü girdisini ve simgesini kaldırır. Başlangıçta indirdiğiniz dosya silinmez.';

  @override
  String get appImageUninstallAction => 'Kaldır';

  @override
  String get appImageUninstalled => 'UpgradeAll\'un kurulu kopyası kaldırıldı';

  @override
  String get appImageUpdatedRestart =>
      'UpgradeAll güncellendi. Yeni sürümü kullanmak için yeniden başlatın.';

  @override
  String get appImageUpdateNotWritable =>
      'UpgradeAll\'un yeni bir sürümü var, ancak bulunduğu klasöre yazılamadığı için değiştirilmedi.';

  @override
  String get appImageUpdateVerificationFailed =>
      'İndirilen UpgradeAll güncellemesi doğrulamadan geçemedi ve kurulmadı.';

  @override
  String get syspkgRefreshMetadata => 'Kaynakları yenile';

  @override
  String syspkgRefreshConfirmTitle(String manager) {
    return '$manager yenile';
  }

  @override
  String syspkgRefreshSuccess(String manager) {
    return '$manager meta verileri yenilendi.';
  }

  @override
  String syspkgRefreshSuccessElevated(String manager, String method) {
    return '$manager meta verileri $method yetkilendirmesiyle yenilendi.';
  }

  @override
  String syspkgRefreshFailed(String manager) {
    return '$manager meta verileri yenilenemedi.';
  }

  @override
  String get syspkgScopeInstalled => 'Yüklü';

  @override
  String get syspkgScopeAll => 'Tüm paketler';

  @override
  String get syspkgSearchAll => 'Kullanılabilir tüm paketlerde ara';

  @override
  String get syspkgSearchAllPrompt =>
      'Kullanılabilir tüm paketlerde aramak için bir anahtar sözcük girin.';

  @override
  String get syspkgInstalledBadge => 'Yüklü';

  @override
  String get settingsGetterDaemon => 'getter arka plan hizmeti';

  @override
  String get getterDaemonAutoStart => 'getter\'ı otomatik başlat';

  @override
  String get getterDaemonAutoStartBody =>
      'getter arka plan hizmeti çalışmıyorsa otomatik olarak başlatır. Bu, getter\'ın kendi daemon.auto_start ayarıdır.';

  @override
  String get webuiPort => 'Web arayüzü bağlantı noktası';

  @override
  String get webuiPortBody =>
      'UpgradeAll Web arayüzü başlatıcısının kullandığı bağlantı noktası. Varsayılan: 6262.';

  @override
  String get webuiPortInvalid =>
      '1 ile 65535 arasında bir bağlantı noktası girin.';

  @override
  String get webuiPortUseDefault => 'Varsayılanı kullan';

  @override
  String get getterDaemonNotRunning => 'getter arka plan hizmeti çalışmıyor';

  @override
  String get getterDaemonNotRunningBody =>
      'Otomatik başlatma kapalı ve çalışan bir getter daemon yok.';

  @override
  String get getterDaemonStartOnce => 'Bir kez başlat';

  @override
  String get getterDaemonStartHint =>
      'getter daemon\'ı kendiniz de çalıştırabilir veya systemd ya da launchd gibi bir hizmet yöneticisinin çalışır tutmasını sağlayabilirsiniz.';

  @override
  String getterDaemonStartFailed(String error) {
    return 'getter arka plan hizmeti başlatılamadı: $error';
  }

  @override
  String get uninstallSelf => 'UpgradeAll\'ı kaldır';

  @override
  String get uninstallSelfSubtitle => 'UpgradeAll\'ı bu cihazdan kaldırır';

  @override
  String get uninstallSelfTitle => 'UpgradeAll kaldırılsın mı?';

  @override
  String get uninstallSelfBody =>
      'UpgradeAll, Başlat menüsü ve masaüstü kısayollarıyla birlikte kaldırılacak. Silmeyi seçmediğiniz sürece verileriniz korunur.';

  @override
  String get uninstallSelfDeleteData => 'Verilerimi de sil';

  @override
  String get uninstallSelfKeepDataHint =>
      'Ayarlar, takip edilen uygulamalar ve indirilen dosyalar';

  @override
  String get uninstallSelfAction => 'Kaldır';

  @override
  String uninstallSelfFailed(String error) {
    return 'UpgradeAll kaldırılamadı: $error';
  }

  @override
  String get windowsInstallTitle => 'UpgradeAll yüklensin mi?';

  @override
  String get windowsInstallBody =>
      'UpgradeAll\'ı yüklü olduğu konumun dışından çalıştırıyorsunuz. Kullanıcı hesabınız için yüklensin mi? Kişisel programlar klasörünüze yüklenir, Başlat menüsüne eklenir ve ardından kendini güncelleyebilir. Yönetici hakları gerekmez.';

  @override
  String get windowsInstallAction => 'Yükle';

  @override
  String get windowsInstallNotNow => 'Şimdi değil';

  @override
  String get windowsInstallDontAskAgain => 'Bir daha sorma';

  @override
  String get windowsInstalling => 'UpgradeAll yükleyicisi indiriliyor…';

  @override
  String windowsInstallFailed(String error) {
    return 'UpgradeAll yüklenemedi: $error';
  }

  @override
  String get windowsUpdatingRestart =>
      'UpgradeAll şimdi kapanacak ve güncellemeyi yükleyecek. Güncelleme bitince yeniden açılacak.';

  @override
  String get windowsUpdateVerificationFailed =>
      'İndirilen UpgradeAll güncellemesi doğrulamadan geçmedi ve yüklenmedi.';

  @override
  String get discoverStoreEmpty => 'Bu mağazada henüz uygulama yok.';

  @override
  String discoverPatSet(String provider) {
    return '$provider PAT ayarlandı';
  }

  @override
  String get discoverRemovePatButton => 'PAT\'yi kaldır';

  @override
  String get discoverCategoryWindowsApps => 'Windows Uygulamaları';

  @override
  String get discoverCategoryMacosApps => 'macOS Uygulamaları';

  @override
  String platformPackageEscalatedNotice(String method) {
    return 'Sistem yöneticisi yetkisiyle ($method) tamamlandı.';
  }

  @override
  String get selfInstallManagedExternally =>
      'Harici bir paket yöneticisi tarafından yönetiliyor; kendi kendine kurulum devre dışı';

  @override
  String get uninstallSelfLinuxBody =>
      'UpgradeAll, menü girişi ve simgesi kaldırılacak. Silmeyi seçmediğiniz sürece verileriniz korunur.';

  @override
  String get uninstallSelfMacBody =>
      'UpgradeAll Çöp Sepeti\'ne taşınacak. Silmeyi seçmediğiniz sürece verileriniz korunur.';

  @override
  String get uninstallSelfAndroidBody =>
      'UpgradeAll kaldırılmadan önce Android sizden onay isteyecek.';

  @override
  String get uninstallSelfAndroidDataNote =>
      'Sonraki ekranda UpgradeAll verilerinin saklanıp saklanmayacağını seçebilirsiniz.';

  @override
  String get clearCache => 'Önbelleği temizle';

  @override
  String clearCacheSubtitle(String size) {
    return 'Önbellek boyutu: $size';
  }

  @override
  String get clearCacheSubtitleUnknown =>
      'Geçici dosyaların kullandığı alanı boşaltır';

  @override
  String clearCacheDone(String size) {
    return 'Önbellek temizlendi. Önbellek boyutu: $size';
  }

  @override
  String clearCacheFailed(String error) {
    return 'Önbellek temizlenemedi: $error';
  }

  @override
  String get settingsTelemetry => 'Tanılama ve çökme raporları';

  @override
  String get settingsTelemetryBody =>
      'UpgradeAll\'ı geliştirmeye yardımcı olmak için kullanım verilerini, performans verilerini ve çökme raporlarını gönder';

  @override
  String get settingsTelemetrySaveFailed =>
      'Tanılama ve çökme raporları ayarı değiştirilemedi';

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
