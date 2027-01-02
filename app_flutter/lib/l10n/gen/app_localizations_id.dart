// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'UpgradeAll';

  @override
  String get navUpdates => 'Pembaruan';

  @override
  String get navLibrary => 'Pustaka aplikasi';

  @override
  String get navTasks => 'Tugas';

  @override
  String get navSources => 'Sumber';

  @override
  String get settings => 'Pengaturan';

  @override
  String get addPackage => 'Tambah aplikasi';

  @override
  String updatesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pembaruan tersedia',
      one: '1 pembaruan tersedia',
      zero: 'Semua aplikasi sudah terbaru',
    );
    return '$_temp0';
  }

  @override
  String get updateAll => 'Perbarui semua';

  @override
  String updateSelected(int count) {
    return 'Perbarui ($count)';
  }

  @override
  String get selectPackages => 'Pilih aplikasi';

  @override
  String get selectAll => 'Pilih semua';

  @override
  String get cancelSelection => 'Batalkan pilihan';

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dipilih',
      zero: 'Pilih aplikasi',
    );
    return '$_temp0';
  }

  @override
  String get needsPermissions => 'Membutuhkan izin';

  @override
  String get needsPermissionsBody =>
      'Perbarui semua melewati ini. Cek untuk menyertakannya.';

  @override
  String permissionNew(String names) {
    return 'Izin baru: $names';
  }

  @override
  String get freeNetworkPermission => 'Akses internet untuk skrip aplikasi';

  @override
  String get autoSelected => 'Dipilih otomatis oleh Perbarui semua';

  @override
  String get checking => 'Memeriksa…';

  @override
  String get queued => 'Dalam antrean';

  @override
  String get downloading => 'Mengunduh';

  @override
  String get installing => 'Menginstal';

  @override
  String get waitingUser => 'Konfirmasi instalasi';

  @override
  String get done => 'Selesai';

  @override
  String get failed => 'Gagal';

  @override
  String get cancelled => 'Dibatalkan';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String progressBytes(String current, String total) {
    return '$current / $total';
  }

  @override
  String get checkForUpdates => 'Periksa pembaruan';

  @override
  String get sectionAvailable => 'Pembaruan tersedia';

  @override
  String get sectionPinned => 'Dipin';

  @override
  String get sectionAttention => 'Membutuhkan perhatian';

  @override
  String get sectionUpToDate => 'Terbaru';

  @override
  String summaryNotInstalled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paket tidak terinstal',
      one: '1 paket tidak terinstal',
    );
    return '$_temp0';
  }

  @override
  String get updateStatusUnknown => 'Status tidak diketahui';

  @override
  String summaryUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paket dengan status tidak diketahui',
      one: '1 paket dengan status tidak diketahui',
    );
    return '$_temp0';
  }

  @override
  String showUpToDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tampilkan $count paket terbaru',
      one: 'Tampilkan 1 paket terbaru',
    );
    return '$_temp0';
  }

  @override
  String get getterUnavailable => 'Tidak dapat memuat daftar aplikasi Anda';

  @override
  String get startupDiagnostics => 'Masalah saat memulai';

  @override
  String get setUpInstalledApps => 'Atur aplikasi yang terpasang';

  @override
  String get setUpInstalledAppsBody =>
      'Pilih aplikasi yang terpasang untuk dilacak oleh UpgradeAll';

  @override
  String get importLegacy => 'Impor dari UpgradeAll 0.x';

  @override
  String get importLegacyBody =>
      'Pulihkan aplikasi yang dilacak dan tinjau laporan migrasi';

  @override
  String get legacyRecoveryNote =>
      'Basis data dan preferensi lama Anda masih ada di perangkat ini. Tinjau izin sumber, masuk kembali, dan masukkan ulang kata sandi WebDAV Anda. Instalasi otomatis dan pengaturan unduhan kustom tidak dimigrasikan.';

  @override
  String get searchPackages => 'Cari aplikasi';

  @override
  String get filterAll => 'Semua';

  @override
  String get filterUpdates => 'Pembaruan';

  @override
  String get filterPinned => 'Dipin';

  @override
  String get filterNetwork => 'Jaringan';

  @override
  String get filterNotInstalled => 'Belum terpasang';

  @override
  String get platformFilter => 'Platform';

  @override
  String get platformOther => 'Lainnya';

  @override
  String get localDevice => 'Perangkat ini';

  @override
  String get remoteDeviceOffline => 'Offline';

  @override
  String get libraryEmpty => 'Tidak ada aplikasi yang cocok';

  @override
  String get libraryEmptyBody => 'Coba filter lain, atau tambahkan aplikasi.';

  @override
  String installedVersionLine(String installed, String latest) {
    return '$installed terpasang • $latest tersedia';
  }

  @override
  String upToDateLine(String installed) {
    return '$installed terpasang • terbaru';
  }

  @override
  String noCandidatesLine(String installed) {
    return '$installed terpasang • tidak ditemukan versi baru';
  }

  @override
  String get notInstalledLine => 'Belum terpasang';

  @override
  String get versionUnknown => 'tidak diketahui';

  @override
  String get statusAvailable => 'Pembaruan tersedia';

  @override
  String get statusUpToDate => 'Terbaru';

  @override
  String get statusNoCandidates => 'Tidak ditemukan versi baru';

  @override
  String get statusNotInstalled => 'Belum terpasang';

  @override
  String pinnedTo(String version) {
    return 'Disematkan ke $version';
  }

  @override
  String get installedLabel => 'Terpasang';

  @override
  String get latestLabel => 'Terbaru';

  @override
  String get packageIdLabel => 'Nama paket aplikasi';

  @override
  String get detailChangelog => 'Yang baru';

  @override
  String get detailVersions => 'Versi';

  @override
  String get detailSources => 'Sumber';

  @override
  String get detailDiagnostics => 'Hal yang perlu diperiksa';

  @override
  String get detailSecurity => 'Pemberitahuan keamanan';

  @override
  String get noAdvisories =>
      'Tidak ada pemberitahuan yang diketahui untuk versi yang terpasang';

  @override
  String get networkAccessRequired => 'Akses jaringan diperlukan';

  @override
  String get update => 'Perbarui';

  @override
  String get checkUpdate => 'Periksa pembaruan';

  @override
  String get pinVersion => 'Sematkan versi';

  @override
  String get unpinVersion => 'Lepas sematan';

  @override
  String get pinDialogTitle => 'Sematkan ke versi';

  @override
  String get pinDialogBody =>
      'UpgradeAll tidak akan menyarankan versi yang lebih baru dari yang Anda sematkan.';

  @override
  String noUpdateTask(String status) {
    return 'Tidak ada pembaruan yang diperlukan saat ini.';
  }

  @override
  String get selectPackage => 'Pilih aplikasi untuk melihat detail';

  @override
  String get tasksEmpty => 'Tidak ada tugas';

  @override
  String get tasksEmptyBody =>
      'Unduhan dan penginstalan yang dimulai dari Pembaruan muncul di sini.';

  @override
  String get tasksUnavailable => 'Tugas tidak tersedia saat ini';

  @override
  String get tasksActive => 'Aktif';

  @override
  String get tasksFinished => 'Selesai';

  @override
  String get cancel => 'Batal';

  @override
  String get pause => 'Jeda';

  @override
  String get resume => 'Lanjutkan';

  @override
  String get retry => 'Coba lagi';

  @override
  String get clearFinished => 'Hapus yang selesai';

  @override
  String get sourcesRepositories => 'Sumber aplikasi';

  @override
  String get sourcesRepositoriesBody =>
      'Ketika aplikasi yang sama berasal dari beberapa sumber, sumber yang tercantum lebih tinggi menang.';

  @override
  String priority(int value) {
    return 'Prioritas $value';
  }

  @override
  String get sourcesProviders => 'Jenis sumber';

  @override
  String get sourcesProvidersBody =>
      'Jenis situs web dan layanan yang dapat diperiksa UpgradeAll untuk pembaruan.';

  @override
  String get sourcesGenerate => 'Tambahkan aplikasi secara otomatis';

  @override
  String get sourcesGenerateBody =>
      'Pindai aplikasi yang terpasang, F-Droid atau GitHub dan tambahkan';

  @override
  String get repositoryLocal => 'Ditambahkan di perangkat ini';

  @override
  String get repositoryOfficial => 'Katalog aplikasi resmi';

  @override
  String get repositoryAutogen => 'Dihasilkan dari perangkat Anda';

  @override
  String get repositoryOther => 'Sumber lain';

  @override
  String get loading => 'Memuat…';

  @override
  String get errorTitle => 'Terjadi kesalahan';

  @override
  String get settingsAppearance => 'Tampilan';

  @override
  String get themeMode => 'Tema';

  @override
  String get themeSystem => 'Ikuti sistem';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get dynamicColor => 'Warna dinamis';

  @override
  String get dynamicColorBody =>
      'Gunakan warna latar (Material You) saat platform menyediakannya';

  @override
  String get language => 'Bahasa';

  @override
  String get languageSystem => 'Ikuti sistem';

  @override
  String get settingsUpdates => 'Pembaruan';

  @override
  String get backgroundChecks => 'Pemeriksaan latar';

  @override
  String get backgroundChecksBody =>
      'Secara berkala periksa aplikasi yang dilacak untuk pembaruan.';

  @override
  String get notifyUpdates => 'Beri tahu tentang pembaruan';

  @override
  String get settingsData => 'Data & migrasi';

  @override
  String get nodeIdTitle => 'ID simpul perangkat ini';

  @override
  String get nodeIdEdit => 'Lihat atau ubah UUID perangkat ini';

  @override
  String get nodeIdRandom => 'Buat ID acak';

  @override
  String get nodeIdConfirm => 'Konfirmasi';

  @override
  String get nodeIdInvalid => 'Masukkan UUIDv4 yang valid atau buat ID acak.';

  @override
  String get nodeIdUnavailable =>
      'ID saat ini tidak dapat dibaca. Konfirmasi ID baru untuk menggantinya.';

  @override
  String get nodeIdError => 'Operasi pada ID simpul gagal. Coba lagi.';

  @override
  String get nodeIdSaved => 'ID simpul disimpan.';

  @override
  String get backupNodeIdNote =>
      'Cadangan menyertakan ID simpul perangkat ini. Anda bisa memilih apakah ingin memulihkan ID tersebut.';

  @override
  String get restoreNodeId => 'Pulihkan ID simpul?';

  @override
  String get restoreNodeIdHelp => 'Kapan saya perlu memulihkan ID?';

  @override
  String get restoreNodeIdUse =>
      'Pulihkan ID hanya jika Anda mengganti perangkat lama atau memulihkan perangkat tersebut dari cadangan.';

  @override
  String get nodeIdWarning =>
      'Jangan gunakan ID yang sama di dua perangkat. Hal ini dapat menyebabkan perilaku yang tidak terduga.';

  @override
  String get restoreBackupTitle => 'Pulihkan cadangan?';

  @override
  String get restoreBackupAction => 'Pulihkan';

  @override
  String get restoreBackupBody =>
      'File konfigurasi Getter yang sesuai akan ditimpa. File yang tidak ada dalam cadangan akan tetap disimpan.';

  @override
  String restoreBackupFiles(int count) {
    return '$count file';
  }

  @override
  String get logs => 'Catatan';

  @override
  String get logsEmpty => 'Belum ada catatan';

  @override
  String get settingsAbout => 'Tentang';

  @override
  String get aboutBody =>
      'Menjaga aplikasi Anda tetap terbaru, seperti yang dilakukan toko aplikasi.';

  @override
  String get previewBadge => 'Pratinjau';

  @override
  String get addPackageInputLabel => 'Tautan atau nama paket aplikasi';

  @override
  String get addPackageInputHint =>
      'https://github.com/owner/repo · android/app/org.fdroid.fdroid';

  @override
  String addPackageDetected(String provider) {
    return 'Sumber yang dikenali: $provider';
  }

  @override
  String get addPackageUnknown => 'Tidak ada sumber yang mengenali ini';

  @override
  String get addPackageContinue => 'Lanjut';

  @override
  String get addPackageOtherWays => 'Cara lain untuk menambahkan';

  @override
  String get addScanInstalled => 'Pindai aplikasi yang terpasang';

  @override
  String get addScanInstalledBody =>
      'Cocokkan aplikasi di perangkat ini dengan F-Droid dan katalog lainnya';

  @override
  String get addFromGithub => 'Dari repositori GitHub';

  @override
  String get addFromGithubBody => 'Lacak rilis dari pemilik/repo';

  @override
  String get devices => 'Perangkat';

  @override
  String get devicesBody =>
      'Menyimpan alamat tidak akan memulai koneksi ke perangkat. Menghapus alamat tidak akan membatalkan penyandingan.';

  @override
  String get addDevice => 'Tambah perangkat';

  @override
  String get deviceInventory => 'Inventaris tersimpan';

  @override
  String get deviceInventoryUnknown =>
      'Belum ada inventaris yang disimpan untuk perangkat ini.';

  @override
  String get deviceInventoryEmpty => 'Inventaris tersimpan kosong.';

  @override
  String get deviceInventoryError => 'Inventaris tersimpan tidak dapat dibaca.';

  @override
  String get deviceInventoryStale => 'Salinan lokal ini mungkin sudah usang.';

  @override
  String deviceInventoryCaptured(String time, int revision) {
    return 'Diambil: $time · Revisi $revision';
  }

  @override
  String deviceInventoryVersions(String installed, String latest) {
    return 'Terinstal: $installed · Terbaru: $latest';
  }

  @override
  String deviceInventoryEffective(String version) {
    return 'Versi terinstal untuk perbandingan: $version';
  }

  @override
  String get deviceUnpair => 'Batalkan penyandingan';

  @override
  String get deviceUnpairWarning =>
      'Perangkat ini akan mencabut akses perangkat lain dan menghentikan langganan inventaris. Secara default, alamat yang tersimpan akan dihapus.';

  @override
  String get deviceUnpairKeepAddresses =>
      'Simpan alamat sebagai perangkat yang menunggu penyandingan';

  @override
  String get deviceSubscription => 'Langganan inventaris';

  @override
  String get deviceSubscriptionHint =>
      'Berlangganan di sini untuk meminta inventaris perangkat yang disandingkan. Perangkat lain harus memberikan izin akses secara terpisah. Jika Anda berhenti berlangganan, salinan lokal yang ada tetap tersimpan.';

  @override
  String get deviceSubscribed => 'Berlangganan';

  @override
  String get deviceNotSubscribed => 'Tidak berlangganan';

  @override
  String get deviceSubscribe => 'Mulai berlangganan';

  @override
  String get deviceUnsubscribe => 'Berhenti berlangganan';

  @override
  String get deviceSubscriptionError =>
      'Status langganan tidak dapat dikonfirmasi. Buka kembali langganan inventaris untuk memeriksanya.';

  @override
  String get devicePermissions => 'Izin perangkat';

  @override
  String get devicePermissionsHint =>
      'Pilih tindakan yang boleh dilakukan perangkat yang disandingkan di sini. Hapus semua centang agar perangkat tetap disandingkan tanpa akses.';

  @override
  String get devicePermissionsSaveError =>
      'Perubahan tidak dapat dikonfirmasi. Buka kembali izin perangkat untuk memeriksa setelan saat ini.';

  @override
  String get peerReconcileTitle => 'Interval pemeriksaan inventaris';

  @override
  String get peerReconcileHint =>
      'Periksa inventaris yang Anda langgani di perangkat yang terhubung. Setelan ini tidak memulai koneksi.';

  @override
  String get peerReconcileSeconds => 'Interval dalam detik';

  @override
  String get peerReconcileOff =>
      'Masukkan 0 untuk menonaktifkan pemeriksaan berkala. Inventaris tetap diperiksa saat perangkat terhubung atau saat ada notifikasi perubahan.';

  @override
  String get peerReconcileInvalid =>
      'Masukkan bilangan bulat dari 0 hingga 4294967295.';

  @override
  String get peerReconcileError =>
      'Interval tidak dapat dikonfirmasi. Buka kembali setelan ini untuk memeriksa nilai yang tersimpan.';

  @override
  String get pairingDefaults => 'Izin penyandingan default';

  @override
  String get pairingSelection => 'Periksa perangkat dan izin';

  @override
  String get pairingDefaultsHint =>
      'Pilih izin yang dicentang secara default untuk perangkat baru. Izin yang ada tidak akan berubah.';

  @override
  String get pairingSelectionHint =>
      'Cocokkan kedua sidik jari dengan yang ditampilkan di perangkat lain. Pilih tindakan yang boleh dilakukan perangkat lain di perangkat ini.';

  @override
  String get pairingLocalFingerprint => 'Perangkat ini · SHA-256';

  @override
  String get pairingPeerFingerprint => 'Perangkat lain · SHA-256';

  @override
  String get pairingScan => 'Pindai kode QR';

  @override
  String get pairingScanMatch =>
      'Sidik jari perangkat lain cocok. Periksa juga sidik jari Anda di perangkat tersebut.';

  @override
  String get pairingScanMismatch =>
      'Kode tidak cocok dengan sidik jari perangkat lain. Jangan pasangkan jika sidik jari berbeda.';

  @override
  String get pairingScanUnavailable =>
      'Tidak ada hasil pemindaian. Periksa secara manual atau coba lagi.';

  @override
  String get pairingVerified =>
      'Saya sudah memeriksa kedua sidik jari di perangkat lain.';

  @override
  String get pairingInventory => 'Baca daftar aplikasi perangkat ini';

  @override
  String get pairingCache => 'Simpan data bersama di cache';

  @override
  String get pairingForward =>
      'Teruskan data (hanya untuk kompatibilitas, tidak diperlukan untuk perutean)';

  @override
  String get pairingControl => 'Minta tindakan jarak jauh';

  @override
  String get pairingContinue => 'Konfirmasi penyandingan';

  @override
  String get pairingLoadError => 'Izin penyandingan tidak dapat dimuat.';

  @override
  String get pairingSaveError => 'Izin default tidak dapat disimpan.';

  @override
  String get deviceName => 'Nama perangkat';

  @override
  String get deviceAddress => 'Alamat (host:port)';

  @override
  String get devicePair => 'Sandingkan';

  @override
  String get deviceSaveLater => 'Simpan alamat saja';

  @override
  String get editDevice => 'Edit perangkat';

  @override
  String get devicePending => 'Tidak tersedia · Menunggu penyandingan';

  @override
  String get devicePaired => 'Disandingkan · Status koneksi tidak diketahui';

  @override
  String get removeDeviceAddress =>
      'Hapus alamat tanpa membatalkan penyandingan';

  @override
  String get devicePairError =>
      'Penyandingan tidak tersedia. Tidak ada yang disimpan. Untuk menyimpan alamat, pilih “Simpan alamat saja”.';

  @override
  String get peerUnreachable =>
      'Perangkat tidak dapat dijangkau. Tidak ada yang disimpan. Untuk menyimpan alamat, pilih “Simpan alamat saja”.';

  @override
  String get deviceIdentityMismatch =>
      'Identitas perangkat tidak cocok. Periksa perangkat dan kuncinya.';

  @override
  String get deviceBindingMismatch =>
      'Catatan penyandingan berbeda. Periksa kembali kedua sidik jari di kedua perangkat.';

  @override
  String get deviceUnconfirmed =>
      'Penyandingan belum dikonfirmasi. Periksa kedua perangkat sebelum mencoba lagi.';

  @override
  String get deviceInvalid => 'Periksa nama dan alamat perangkat (host:port).';

  @override
  String get deviceLoadError => 'Daftar perangkat tidak dapat dimuat.';

  @override
  String get deviceSaveError =>
      'Perubahan pada perangkat tidak dapat disimpan.';

  @override
  String get deviceRpcUrl => 'Alamat perangkat';

  @override
  String get localEndpoint => 'Di perangkat ini';

  @override
  String get removeDevice => 'Hapus perangkat';

  @override
  String get add => 'Tambah';

  @override
  String deviceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count perangkat',
      one: '1 perangkat',
    );
    return '$_temp0';
  }

  @override
  String get grantAll => 'Beri semua izin';

  @override
  String get grantAllPending => 'Beri semua izin yang tertunda';

  @override
  String get authorizeAndUpdate => 'Otorisasi dan perbarui';

  @override
  String get grantConfirmTitle => 'Beri izin ini?';

  @override
  String get grantConfirmBody =>
      'Tidak ada yang diberikan sampai Anda mengonfirmasi. Sumber bawaan tidak diotorisasi sebelumnya.';

  @override
  String get permissionGranted => 'Diberikan';

  @override
  String get permissionPending => 'Tertunda';

  @override
  String revokePermission(String name) {
    return 'Cabut $name';
  }

  @override
  String get grantBuiltinSources => 'Beri izin sumber bawaan';

  @override
  String get builtinSourcesBody =>
      'GitHub dan F-Droid membutuhkan izin yang sama seperti sumber lainnya. Mereka tidak diotorisasi sebelumnya.';

  @override
  String get sourceRequestedPermissions => 'Izin yang diminta';

  @override
  String get sourceKindBuiltin => 'Bawaan';

  @override
  String get sourceKindExtra => 'Tambahan';

  @override
  String get settingsConfiguration => 'Pengaturan & skrip lanjutan';

  @override
  String get configurationTitle => 'Pengaturan lanjutan';

  @override
  String get configurationBody =>
      'Saluran pembaruan, pengaturan unduhan, daftar aplikasi, dan skrip kustom.';

  @override
  String get configRpcUnavailableTitle => 'Pengaturan tidak tersedia';

  @override
  String get configRpcUnavailableBody =>
      'Hubungkan ke layanan UpgradeAll yang sedang berjalan untuk mengubah pengaturan, mengelola skrip, atau menyinkronkan sumber.';

  @override
  String get configModeSimple => 'Sederhana';

  @override
  String get configModeAdvanced => 'Lanjutan';

  @override
  String get configReadonly => 'Hanya baca';

  @override
  String get configAdvancedCardTitle => 'Penyuntingan lanjutan';

  @override
  String configAdvancedCardBody(String path) {
    return '$path telah disesuaikan secara manual, jadi kontrol sederhana disembunyikan untuk menjaga perubahan Anda tetap utuh.';
  }

  @override
  String get configOpenRawFile => 'Buka di penyunting';

  @override
  String get configOpenFile => 'Buka file';

  @override
  String get configConflictBanner =>
      'File ini diubah di tempat lain. Muat ulang sebelum menyimpan.';

  @override
  String get configReload => 'Muat ulang';

  @override
  String get configSave => 'Simpan';

  @override
  String configSaved(String path) {
    return 'Tersimpan $path';
  }

  @override
  String get configRawEditorSlice2bNote =>
      'Penyunting teks biasa yang memperingatkan Anda jika file diubah di tempat lain.';

  @override
  String get configValidationErrors => 'Masalah ditemukan';

  @override
  String get configMakeConfSection => 'Pengaturan pembaruan umum';

  @override
  String get configFilesSection => 'File pengaturan';

  @override
  String get configAcceptKeywords => 'Saluran pembaruan';

  @override
  String get configFeatures => 'Opsi tambahan';

  @override
  String get configFeatureLocked => 'Selalu aktif';

  @override
  String get configMakeOpts => 'Unduhan dan build paralel';

  @override
  String configMakeOptsOutOfRange(String raw, int max) {
    return 'Nilai saat ini $raw melebihi maksimum slider $max dan akan tetap utuh sampai Anda mengubahnya.';
  }

  @override
  String configMakeOptsCurrent(String raw) {
    return 'Saat ini: $raw';
  }

  @override
  String get configMirrors => 'Cermin unduhan';

  @override
  String get configAddMirror => 'Tambah URL cermin';

  @override
  String get configProxySection => 'Proxy';

  @override
  String get configHttpProxy => 'Proxy HTTP';

  @override
  String get configHttpsProxy => 'Proxy HTTPS';

  @override
  String get configSaveProxy => 'Simpan proxy';

  @override
  String get configHooksTitle => 'Skrip kustom';

  @override
  String get configHooksBody =>
      'Skrip yang berjalan otomatis pada momen tertentu, seperti setelah menyinkronkan sumber atau menginstal aplikasi. Anda dapat menyalakan atau mematikan seluruh file atau langkah tunggal.';

  @override
  String get configHooksExposedPhases => 'Momen ketika skrip dapat berjalan';

  @override
  String get configHooksEmpty => 'Belum ada skrip kustom.';

  @override
  String get configHooksFileEnabled => 'File aktif';

  @override
  String get configHooksFileHidden => 'Dimatikan';

  @override
  String get configHooksMayAbort => 'Dapat menghentikan operasi';

  @override
  String get configEntriesEmpty => 'Belum ada apa-apa di sini.';

  @override
  String get configAddAtom => 'Tambah aplikasi';

  @override
  String get configAddSet => 'Tambah set';

  @override
  String get configSetName => 'Nama set';

  @override
  String get configAtomLabel =>
      'Nama paket aplikasi (mis. android/app/org.example)';

  @override
  String get configTags => 'Tag';

  @override
  String get configAddTag => 'Tambah tag';

  @override
  String get configTagFavorite => 'Favorit';

  @override
  String get configNotes => 'Catatan';

  @override
  String get configEditNote => 'Sunting catatan';

  @override
  String get configNoteHint => 'Biarkan kosong untuk menghapus catatan';

  @override
  String configEntryVersion(String version) {
    return 'Versi: $version';
  }

  @override
  String configEntryPinned(String version) {
    return 'Disematkan: $version';
  }

  @override
  String get configMaskNotice =>
      'Aplikasi yang diabaikan dilewati saat memeriksa pembaruan. Ini terpisah dari penyematan versi.';

  @override
  String get configWorld => 'Aplikasi yang dipantau';

  @override
  String get configWorldSets => 'Grup aplikasi';

  @override
  String get configWorldSetsHint => 'Grup bernama dari aplikasi yang dipantau.';

  @override
  String get configRepoSync => 'Sumber sinkronisasi';

  @override
  String get configRepoSyncRunning => 'Menyinkronkan sumber…';

  @override
  String configRepoSyncDone(int synced, int skipped, int failed) {
    return 'Tersinkronisasi $synced · Dilewati $skipped · Gagal $failed';
  }

  @override
  String get configRepoSyncPartialFailure =>
      'Beberapa sumber gagal disinkronkan';

  @override
  String get configRepoSyncSynced => 'Tersinkronisasi';

  @override
  String get configRepoSyncSkipped => 'Dilewati';

  @override
  String get configRepoSyncFailed => 'Gagal';

  @override
  String get configRepoSyncChanged => 'Diubah';

  @override
  String get configRepoSyncEmpty => 'Tidak ada sumber yang disinkronkan.';

  @override
  String configLoadFailed(String error) {
    return 'Gagal memuat: $error';
  }

  @override
  String get configClose => 'Tutup';

  @override
  String get configCancel => 'Batal';

  @override
  String get configDelete => 'Hapus';

  @override
  String configLine(int line) {
    return 'Baris $line';
  }

  @override
  String configSavedFormatted(String path) {
    return 'Disimpan dan diformat $path';
  }

  @override
  String get configEditorUndo => 'Batalkan';

  @override
  String get configEditorRedo => 'Ulangi';

  @override
  String get configEditorWrap => 'Bungkus';

  @override
  String get configEditorComplete => 'Selesai';

  @override
  String get configEditorDocs => 'Dokumen';

  @override
  String get configEditorCheck => 'Periksa';

  @override
  String get configEditorFormatOnSave => 'Format (U8)';

  @override
  String get configEditorFormatOnSaveNote =>
      'Saat Anda menyimpan, file akan dirapikan secara otomatis (indentasi, tanda kutip, dan akhir baris yang konsisten).';

  @override
  String get configEditorNoDiagnostics => 'Tidak ada masalah';

  @override
  String configEditorErrorCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kesalahan',
      one: '1 kesalahan',
    );
    return '$_temp0';
  }

  @override
  String configEditorWarningCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count peringatan',
      one: '1 peringatan',
    );
    return '$_temp0';
  }

  @override
  String configEditorCursorPos(int line, int column) {
    return 'Baris $line, Kol $column';
  }

  @override
  String get configEditorNoCompletions => 'Tidak ada saran di kursor.';

  @override
  String get configEditorNoHover => 'Tidak ada deskripsi untuk bagian ini.';

  @override
  String get configEditorHoverType => 'Jenis';

  @override
  String get configEditorHoverDefault => 'Default';

  @override
  String get configEditorHoverInvariants => 'Aturan';

  @override
  String get configEditorSyntaxLua => 'Skrip';

  @override
  String get configEditorSyntaxIni => 'File pengaturan';

  @override
  String get configEditorSyntaxDiff => 'Perubahan';

  @override
  String get configEditorSyntaxPortage => 'Daftar aplikasi';

  @override
  String get configEditorSyntaxPlain => 'Teks biasa';

  @override
  String get pending => 'Menunggu…';

  @override
  String get preparing => 'Mempersiapkan…';

  @override
  String get verifying => 'Memverifikasi…';

  @override
  String get paused => 'Dijeda';

  @override
  String etaRemaining(String eta) {
    return '$eta tersisa';
  }

  @override
  String get speedStalled => 'Menunggu data…';

  @override
  String get setupSectionTitle => 'Pengaturan sumber';

  @override
  String get setupSectionBody =>
      'Atur sumber bawaan dan pihak ketiga. Masuk bersifat opsional, dan kata sandi yang disimpan tetap berada di penyimpanan aman di perangkat ini.';

  @override
  String get setupPrivacyNone => 'Tidak ada akun';

  @override
  String get setupPrivacyAnonymous => 'Anonim';

  @override
  String get setupPrivacyAccount => 'Akun';

  @override
  String get setupStateReady => 'Siap';

  @override
  String get setupStateUnconfigured => 'Perlu pengaturan';

  @override
  String get setupStateNeedsReauth => 'Perlu masuk';

  @override
  String get setupStateRateLimited => 'Batas tingkat tercapai';

  @override
  String get setupStateNeedsRoot => 'Perlu root';

  @override
  String get setupStateUnavailable => 'Tidak tersedia';

  @override
  String get setupStateError => 'Kesalahan';

  @override
  String setupRetryAfter(int seconds) {
    return 'Coba lagi dalam ${seconds}d';
  }

  @override
  String get setupRecommended => 'Direkomendasikan';

  @override
  String get setupQuickStart => 'Aktifkan tanpa masuk';

  @override
  String get setupConfigure => 'Atur';

  @override
  String get setupSwitchMode => 'Ubah metode masuk';

  @override
  String get setupReset => 'Setel ulang';

  @override
  String setupResetConfirmTitle(String provider) {
    return 'Setel ulang $provider?';
  }

  @override
  String get setupResetConfirmBody =>
      'Menghapus rincian masuk yang tersimpan dan menyetel ulang sumber ini.';

  @override
  String setupResetDone(String provider) {
    return '$provider setel ulang';
  }

  @override
  String setupQuickStartDone(String provider) {
    return '$provider siap';
  }

  @override
  String get setupThirdPartyBadge => 'Pihak ketiga';

  @override
  String get setupEmpty => 'Tidak ada sumber yang dapat diatur saat ini.';

  @override
  String setupLoadFailed(String error) {
    return 'Tidak dapat memuat pengaturan sumber: $error';
  }

  @override
  String setupStepRunning(String action) {
    return 'Sedang berjalan $action…';
  }

  @override
  String get setupStepRun => 'Jalankan';

  @override
  String get setupFieldRequired => 'Kolom ini wajib diisi.';

  @override
  String get setupFieldInvalidPattern =>
      'Nilai tidak sesuai dengan format yang diperlukan.';

  @override
  String get setupFieldHelpLink => 'Tautan bantuan';

  @override
  String get setupCopy => 'Salin';

  @override
  String get setupCopied => 'Disalin';

  @override
  String get setupCopyUrl => 'Salin URL';

  @override
  String get setupOpenWebSignIn => 'Buka masuk';

  @override
  String get setupWebLoginCancelled =>
      'Masuk dibatalkan. Anda dapat mencobanya lagi kapan saja.';

  @override
  String get setupWebLoginUnavailable =>
      'Masuk melalui WebView dalam aplikasi tidak tersedia di host ini. Salin URL untuk menyelesaikannya secara eksternal, lalu lanjutkan.';

  @override
  String get setupDeviceCodeLabel => 'Kode verifikasi';

  @override
  String setupDeviceExpiresIn(int seconds) {
    return 'Kedaluwarsa dalam ${seconds}d';
  }

  @override
  String setupDevicePollInterval(int seconds) {
    return 'Memeriksa setiap ${seconds}d';
  }

  @override
  String get setupHostCapabilityOptional => 'Opsional';

  @override
  String get setupHostCapabilityCheck => 'Periksa perangkat ini';

  @override
  String get setupHostCapabilityGranted => 'Tersedia di perangkat ini';

  @override
  String get setupHostCapabilityMissing => 'Tidak tersedia di perangkat ini';

  @override
  String get setupChoiceRequired => 'Pilih opsi untuk melanjutkan.';

  @override
  String get setupRetry => 'Coba lagi';

  @override
  String setupUseFallback(String mode) {
    return 'Beralih ke $mode';
  }

  @override
  String get setupDone => 'Selesai';

  @override
  String get setupClose => 'Tutup';

  @override
  String get setupPreferences => 'Preferensi';

  @override
  String get setupCapabilities => 'Kapabilitas';

  @override
  String get setupActiveMode => 'Metode masuk saat ini';

  @override
  String setupErrorCode(String code) {
    return 'Kode kesalahan: $code';
  }

  @override
  String get setupStoredSecretsNotice =>
      'Kata sandi dan kunci masuk langsung disimpan di penyimpanan aman pada perangkat ini dan tidak pernah ditulis ke file pengaturan biasa.';

  @override
  String get setupRefresh => 'Segarkan';

  @override
  String get logsEmptyBody =>
      'Aktivitas dari pemeriksaan pembaruan, unduhan, dan sinkronisasi muncul di sini.';

  @override
  String get logsUnavailable =>
      'Log aktivitas tidak tersedia pada koneksi ini.';

  @override
  String get logsRefresh => 'Muat ulang log';

  @override
  String get logsTail => 'Muat log baru';

  @override
  String get logsCopy => 'Salin log';

  @override
  String get logsClear => 'Hapus log';

  @override
  String get logsClearConfirmTitle => 'Hapus log?';

  @override
  String get logsClearConfirmBody =>
      'Ini menghapus setiap pesan log yang disimpan dalam memori.';

  @override
  String get logsCancel => 'Batal';

  @override
  String logsCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pesan log',
      one: '1 pesan log',
    );
    return 'Dihapus $_temp0';
  }

  @override
  String logsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pesan log',
      one: '1 pesan log',
    );
    return 'Disalin $_temp0';
  }

  @override
  String get logsLevelAll => 'Semua';

  @override
  String get logsLevelInfo => 'Info & lebih tinggi';

  @override
  String get logsLevelWarn => 'Peringatan & kesalahan';

  @override
  String get logsLevelError => 'Hanya kesalahan';

  @override
  String get logsSearchHint => 'Saring berdasarkan target, pesan, atau bidang';

  @override
  String logsStats(int buffered, int capacity) {
    return '$buffered dari $capacity dibuffer';
  }

  @override
  String logsDropped(int count) {
    return '$count hilang sejak polling terakhir';
  }

  @override
  String get logsLoadFailed => 'Tidak dapat memuat log';

  @override
  String get logsRetry => 'Coba lagi';

  @override
  String get logsNoMatch => 'Tidak ada log yang cocok dengan filter saat ini';

  @override
  String get filterMagisk => 'Magisk';

  @override
  String get magiskTrackedHeader => 'Modul Magisk yang dilacak';

  @override
  String get magiskInstalledHeader => 'Modul yang diinstal tidak dilacak';

  @override
  String get magiskNoTracked => 'Tidak ada modul Magisk yang dilacak.';

  @override
  String get magiskRefresh => 'Segarkan modul yang diinstal';

  @override
  String get magiskUnavailableTitle => 'Modul yang diinstal tidak tersedia';

  @override
  String get magiskUnavailableBody =>
      'Modul Magisk/KernelSU/APatch yang diinstal hanya dapat ditampilkan di perangkat Android yang di-root dengan pengelola modul. Modul Magisk yang dilacak tetap ditampilkan di atas.';

  @override
  String get magiskInstalledEmpty => 'Tidak ada modul Magisk yang diinstal.';

  @override
  String get magiskAllInstalledTracked =>
      'Setiap modul yang diinstal sudah dilacak.';

  @override
  String get magiskInstalledOnDevice => 'Terpasang';

  @override
  String get magiskEnabled => 'Diaktifkan';

  @override
  String get magiskDisabled => 'Dinonaktifkan';

  @override
  String get magiskPendingReboot => 'Menunggu reboot';

  @override
  String get magiskRemoveMarked => 'Ditandai untuk dihapus';

  @override
  String get magiskNotTracked => 'Tidak dilacak';

  @override
  String get trackingOptionsTitle => 'Preferensi pembaruan';

  @override
  String get trackingUnavailable =>
      'Preferensi pembaruan tidak tersedia pada koneksi ini.';

  @override
  String get trackingLoadFailed => 'Gagal memuat preferensi pembaruan';

  @override
  String get trackingNotTracked =>
      'Aplikasi ini tidak dilacak, jadi tidak memiliki preferensi pembaruan.';

  @override
  String trackingSaveFailed(String error) {
    return 'Gagal menyimpan: $error';
  }

  @override
  String get trackingPinTitle => 'Atur versi saat ini secara manual';

  @override
  String get trackingPinBody =>
      'Jika UpgradeAll tidak dapat membaca versi terinstal aplikasi ini dengan benar, masukkan versi yang Anda miliki sekarang. UpgradeAll akan membandingkannya saat mencari pembaruan. Ini tidak menghentikan pembaruan.';

  @override
  String get trackingPinLabel => 'Versi saat ini';

  @override
  String get trackingPinSet => 'Simpan versi';

  @override
  String get trackingPinClear => 'Gunakan versi yang terdeteksi';

  @override
  String get trackingPinInvalid => 'Masukkan versi tanpa spasi.';

  @override
  String get trackingEntryMissing =>
      'Tidak dapat menemukan lokasi pelacakan aplikasi ini.';

  @override
  String get trackingBetaTitle => 'Sertakan versi beta';

  @override
  String get trackingBetaBody =>
      'Juga tawarkan versi beta dari aplikasi ini sebagai pembaruan.';

  @override
  String get trackingPrereleaseTitle => 'Sertakan versi pratinjau';

  @override
  String get trackingPrereleaseBody =>
      'Juga tawarkan versi pratinjau (pra-rilis) dari aplikasi ini. Versi beta dan pratinjau dipilih secara terpisah.';

  @override
  String get trackingMaskTitle => 'Abaikan pembaruan untuk aplikasi ini';

  @override
  String get trackingMaskBody =>
      'Hentikan penawaran pembaruan untuk aplikasi ini. Anda dapat mengaktifkannya kembali kapan saja.';

  @override
  String get trackingMaskInherited =>
      'Pembaruan untuk aplikasi ini diabaikan karena aturan umum. Ubah di editor teks.';

  @override
  String get trackingTagsLabel => 'Tag';

  @override
  String get trackingTagsHelp => 'Pisahkan tag dengan koma.';

  @override
  String get trackingNoteLabel => 'Catatan';

  @override
  String get trackingSaveTagsNotes => 'Simpan tag & catatan';

  @override
  String get trackingOpenInEditor => 'Buka di editor teks';

  @override
  String trackingAdvancedFile(String path) {
    return 'Pengaturan untuk $path telah disesuaikan secara manual';
  }

  @override
  String get trackingAdvancedBody =>
      'Kontrol sederhana disembunyikan untuk pengaturan yang diedit secara manual. Ubah di editor teks.';

  @override
  String get discoverTitle => 'Temukan aplikasi';

  @override
  String get discoverReload => 'Muat ulang';

  @override
  String get discoverSearchHint => 'Cari aplikasi dari sumber Anda';

  @override
  String get discoverCategoryCoolapk => 'CoolApk';

  @override
  String get discoverTrack => 'Lacak';

  @override
  String get discoverUntrack => 'Berhenti melacak';

  @override
  String get discoverTrackedBadge => 'Dilacak';

  @override
  String discoverTracked(String name) {
    return 'Sedang dilacak $name';
  }

  @override
  String discoverUntracked(String name) {
    return 'Berhenti dilacak $name';
  }

  @override
  String discoverResultCount(int visible, int total) {
    return '$visible dari $total aplikasi';
  }

  @override
  String get discoverNoMatches => 'Tidak ada aplikasi yang cocok';

  @override
  String get discoverEmptyTitle => 'Belum ada aplikasi dari sumber Anda';

  @override
  String get discoverEmptyBody =>
      'Tambahkan dan sinkronkan sumber aplikasi resmi untuk menelusuri aplikasinya.';

  @override
  String get discoverEmptyConfiguredBody =>
      'Sumber resmi sudah diatur, tetapi tidak ada aplikasi yang ditemukan. Sinkronkan, lalu muat ulang.';

  @override
  String get discoverUnavailableTitle => 'Tidak dapat menjelajahi sumber';

  @override
  String get discoverUnavailableBody =>
      'Koneksi ini tidak dapat menampilkan daftar aplikasi dari sumber Anda.';

  @override
  String get discoverLoadFailed =>
      'Tidak dapat memuat aplikasi dari sumber Anda';

  @override
  String get discoverOfficialTitle => 'Sumber aplikasi resmi';

  @override
  String get discoverOfficialBody =>
      'Tambahkan sumber aplikasi resmi UpgradeAll (DUpdateSystem/UpgradeAll-rules) dan sinkronkan.';

  @override
  String get discoverOfficialConfigured => 'Ditambahkan';

  @override
  String get discoverOfficialAdd => 'Tambahkan & sinkronkan';

  @override
  String get discoverOfficialSync => 'Sinkronkan';

  @override
  String discoverOfficialAdded(String alias) {
    return 'Ditambahkan dan disinkronkan $alias';
  }

  @override
  String discoverOfficialSynced(String alias) {
    return 'Tersinkronisasi $alias';
  }

  @override
  String discoverOfficialSyncFailed(String alias, String error) {
    return 'Sinkronisasi dari $alias gagal: $error';
  }

  @override
  String get discoverRepoSynced => 'disinkronkan';

  @override
  String get discoverRepoNotSynced => 'belum disinkronkan';

  @override
  String discoverRepoBranch(String branch) {
    return 'cabang $branch';
  }

  @override
  String discoverRepoBranchMismatch(String actual, String expected) {
    return 'Sumber ini aktif $actual, tetapi disetel untuk mengikuti $expected. Sinkronkan untuk beralih.';
  }

  @override
  String discoverRepoPackageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aplikasi',
      one: '1 aplikasi',
    );
    return '$_temp0';
  }

  @override
  String discoverInvalidPackages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aplikasi tidak dapat dibaca',
      one: '1 aplikasi tidak dapat dibaca',
    );
    return '$_temp0';
  }

  @override
  String get authorizePermission => 'Otorisasi';

  @override
  String get permissionNameNetwork => 'Akses jaringan';

  @override
  String permissionNameNetworkHost(String host) {
    return 'Akses jaringan ke $host';
  }

  @override
  String permissionNameSource(String source) {
    return 'Menggunakan sumber $source';
  }

  @override
  String permissionNameBridge(String bridge) {
    return 'Penggunaan $bridge jembatan';
  }

  @override
  String permissionNameOther(String id) {
    return 'Izin $id';
  }

  @override
  String get permissionRequiredNetwork => 'Diperlukan izin akses jaringan';

  @override
  String permissionRequiredNamed(String names) {
    return 'Izin yang diperlukan: $names';
  }

  @override
  String get permissionRequiredGeneric => 'Izin yang diperlukan';

  @override
  String permissionRequiredTapToAuthorize(String summary) {
    return '$summary. Ketuk Izinkan untuk meninjau dan memberikannya.';
  }

  @override
  String get permissionRequiredDetailBody =>
      'Paket ini tidak dapat diperiksa hingga Anda memberikan izin yang hilang. Tidak ada yang diberikan sampai Anda mengonfirmasi.';

  @override
  String get authorizeAttention => 'Otorisasi';

  @override
  String get summaryNeedsIntervention => 'Tindakan diperlukan';

  @override
  String summaryNeedsAttentionBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paket membutuhkan perhatian',
      one: '1 paket membutuhkan perhatian',
    );
    return '$_temp0';
  }

  @override
  String get autogenPasteUrlQuickFill => 'Tempel URL untuk pengisian cepat';

  @override
  String get autogenSupportedSources => 'Tambahkan dari';

  @override
  String get autogenGithubSource => 'proyek GitHub';

  @override
  String get autogenGitlabSource => 'proyek GitLab';

  @override
  String get autogenCodebergSource => 'Proyek Codeberg';

  @override
  String get autogenGiteaSource => 'Proyek Gitea / Forgejo';

  @override
  String get autogenGitSource => 'Repositori Git (tag / .zip)';

  @override
  String get autogenGitSourceBody =>
      'Pantau tag Git jarak jauh dan unduh arsip kode sumber .zip';

  @override
  String get autogenGiteaHost => 'Host Gitea / Forgejo';

  @override
  String get autogenGitRemoteUrl => 'URL repositori Git jarak jauh';

  @override
  String get autogenGitRemoteUrlHelp =>
      'Mendukung https://, http://, git://, ssh://, dan git@host:owner/repo.git';

  @override
  String get autogenGitSourceIdOptional =>
      'ID sumber untuk mengikat kunci SSH (opsional)';

  @override
  String get autogenGitIsolatedSshKeys =>
      'Gunakan hanya kunci SSH terisolasi untuk sumber ini';

  @override
  String autogenForgeSourceBody(String forge) {
    return 'Lacak aplikasi Android yang diterbitkan di $forge rilis';
  }

  @override
  String get autogenInstalledSourceTitle => 'Aplikasi di perangkat ini';

  @override
  String get autogenInstalledSourceBody =>
      'Temukan aplikasi yang terpasang yang dapat diperbarui oleh UpgradeAll, termasuk aplikasi dari F-Droid';

  @override
  String get autogenUrlLabel => 'URL Proyek';

  @override
  String get autogenUrlNotMatched =>
      'URL ini tidak cocok dengan proyek GitHub atau GitLab';

  @override
  String autogenForgeFormDescription(String forge) {
    return 'Masukkan $forge proyek dan nama paket Android dari aplikasinya.';
  }

  @override
  String get autogenPickInstalledApp => 'Pilih aplikasi yang terpasang';

  @override
  String get autogenSearchInstalledApps =>
      'Cari berdasarkan nama aplikasi atau paket';

  @override
  String get autogenIncludeSystemApps => 'Sertakan aplikasi sistem';

  @override
  String get autogenNoInstalledApps =>
      'Tidak ada aplikasi yang terpasang tersedia. Anda dapat mengetik nama paket secara manual.';

  @override
  String autogenOwnerLabel(String forge) {
    return '$forge pemilik';
  }

  @override
  String autogenRepositoryLabel(String forge) {
    return '$forge repositori';
  }

  @override
  String get autogenCheckRepository => 'Periksa';

  @override
  String get autogenRepoChecking => 'Memeriksa…';

  @override
  String get autogenRepoExists => 'Repositori ada';

  @override
  String get autogenRepoNotFound => 'Repositori tidak ditemukan';

  @override
  String get autogenRepoCheckNeedsInput =>
      'Masukkan pemilik dan repositori terlebih dahulu';

  @override
  String get autogenRepoCheckFailed => 'Tidak dapat memeriksa repositori';

  @override
  String get autogenGitlabHost => 'Host GitLab (opsional, untuk self-hosted)';

  @override
  String get autogenDisplayNameOptional => 'Nama tampilan (opsional)';

  @override
  String get autogenPreview => 'Pratinjau';

  @override
  String get autogenInputIncomplete =>
      'Masukkan pemilik, repositori, dan nama paket Android.';

  @override
  String autogenPreviewSummary(int candidates, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      candidates,
      locale: localeName,
      other: '$candidates aplikasi untuk ditambahkan',
      one: '1 aplikasi untuk ditambahkan',
      zero: 'Tidak ada aplikasi baru untuk ditambahkan',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: ' · $skipped tidak ditambahkan',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get backgroundLoading =>
      'Memuat pengaturan pemeriksaan latar belakang…';

  @override
  String get backgroundAndroidOnly =>
      'Pemeriksaan latar belakang berkala dan notifikasi tersedia di Android.';

  @override
  String get backgroundInterval => 'Interval pemeriksaan';

  @override
  String backgroundEveryHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Setiap $hours jam',
      one: 'Setiap jam',
    );
    return '$_temp0';
  }

  @override
  String get backgroundWifiOnly => 'Hanya Wi-Fi';

  @override
  String get backgroundWifiOnlyBody =>
      'Jalankan pemeriksaan latar belakang hanya pada jaringan tanpa batas.';

  @override
  String get backgroundChargingOnly => 'Hanya saat mengisi daya';

  @override
  String get backgroundNotify => 'Beri tahu tentang pembaruan';

  @override
  String get backgroundNotifyBody =>
      'Tampilkan notifikasi ketika pemeriksaan latar belakang menemukan pembaruan.';

  @override
  String get backgroundNotifications => 'Notifikasi';

  @override
  String get backgroundNotificationsAllowed => 'Diizinkan';

  @override
  String get backgroundNotificationsBlocked => 'Diblokir';

  @override
  String get backgroundNotificationsAllowedBody =>
      'UpgradeAll dapat menampilkan notifikasi pembaruan dan unduhan.';

  @override
  String get backgroundNotificationsBlockedBody =>
      'Notifikasi diblokir. Pemeriksaan latar belakang tetap berjalan, tetapi tidak ada notifikasi yang ditampilkan.';

  @override
  String get backgroundAllow => 'Izinkan';

  @override
  String get backgroundWaiting => 'Menunggu…';

  @override
  String get backgroundRunNow => 'Periksa sekarang';

  @override
  String get backgroundRunNowBody =>
      'Jalankan pemeriksaan pembaruan tunggal di latar belakang.';

  @override
  String get backgroundRunScheduled =>
      'Pemeriksaan latar belakang dijadwalkan. Hasil muncul sebagai notifikasi.';

  @override
  String get backgroundRunUnavailable =>
      'Pemeriksaan latar belakang tidak tersedia di platform ini.';

  @override
  String backgroundLastCheck(int updates, int checked) {
    String _temp0 = intl.Intl.pluralLogic(
      updates,
      locale: localeName,
      other: 'Pemeriksaan terakhir: $updates pembaruan',
      one: 'Pemeriksaan terakhir: 1 pembaruan',
      zero: 'Pemeriksaan terakhir: tidak ada pembaruan',
    );
    String _temp1 = intl.Intl.pluralLogic(
      checked,
      locale: localeName,
      other: '$checked aplikasi',
      one: '1 aplikasi',
    );
    return '$_temp0 di $_temp1';
  }

  @override
  String backgroundLastCheckFailed(String error) {
    return 'Pemeriksaan terakhir gagal: $error';
  }

  @override
  String get installMethodTitle => 'Cara menginstal aplikasi';

  @override
  String get installMethodSystem => 'Penginstal sistem';

  @override
  String get installMethodShizuku => 'Shizuku';

  @override
  String get installMethodRoot => 'Root';

  @override
  String get installMethodSystemBody =>
      'Android meminta Anda untuk mengonfirmasi setiap instalasi.';

  @override
  String get installMethodShizukuBody =>
      'Menginstal tanpa mengetuk konfirmasi, menggunakan aplikasi Shizuku. Tidak perlu root.';

  @override
  String get installMethodRootBody =>
      'Menginstal secara diam-diam menggunakan akses root.';

  @override
  String get installShizukuNotReady => 'Shizuku dipilih, tetapi belum siap.';

  @override
  String installShizukuNotReadyDetail(String detail) {
    return 'Shizuku dipilih, tetapi belum siap: $detail';
  }

  @override
  String get installRootNotReady =>
      'Root dipilih, tetapi akses root tidak tersedia. Instalasi akan gagal sampai akses root diberikan.';

  @override
  String get installShizukuTitle => 'Shizuku';

  @override
  String get installRootTitle => 'Akses root';

  @override
  String get installShizukuUnavailable =>
      'Status Shizuku tidak tersedia di platform ini.';

  @override
  String get installGrant => 'Beri izin';

  @override
  String get statusReady => 'Siap';

  @override
  String get statusPermissionRequired => 'Izin diperlukan';

  @override
  String get statusPermissionDenied => 'Izin ditolak';

  @override
  String get statusNotRunning => 'Tidak berjalan';

  @override
  String get statusAvailableLabel => 'Tersedia';

  @override
  String get statusUnavailableLabel => 'Tidak tersedia';

  @override
  String get shizukuReady => 'Shizuku siap.';

  @override
  String get shizukuReadyRoot => 'Shizuku siap (berjalan dengan root).';

  @override
  String get shizukuPermissionDenied =>
      'Izin Shizuku ditolak. Izinkan UpgradeAll di aplikasi Shizuku.';

  @override
  String get shizukuPermissionRequired =>
      'Shizuku sedang berjalan. Berikan izin UpgradeAll untuk menginstal dengan Shizuku.';

  @override
  String get shizukuNotRunning =>
      'Shizuku terpasang tetapi tidak berjalan. Mulai Shizuku dan coba lagi.';

  @override
  String get shizukuNotInstalled => 'Shizuku tidak terpasang.';

  @override
  String get installAutoDelete => 'Hapus file yang diunduh setelah instalasi';

  @override
  String get installAutoDeleteBody =>
      'Hanya file instalasi yang diunduh dan disimpan oleh UpgradeAll dalam cache unduhnya yang dihapus, dan hanya setelah instalasi berhasil.';

  @override
  String get deviceEdit => 'Edit perangkat';

  @override
  String get deviceEditAction => 'Edit';

  @override
  String get deviceViewPackages => 'Lihat aplikasi';

  @override
  String get deviceAddressHelp =>
      'Masukkan host:port, tcp://host:port atau http(s)://host:port';

  @override
  String get deviceTokenLabel => 'Kata sandi akses (opsional)';

  @override
  String get deviceTokenHelp =>
      'Hanya diperlukan jika perangkat lain memerlukan kata sandi. Disimpan dengan aman di perangkat ini.';

  @override
  String get deviceTestConnection => 'Uji koneksi';

  @override
  String get deviceInvalidAddress =>
      'Masukkan alamat perangkat yang valid, misalnya tcp://192.168.1.20:7420.';

  @override
  String get deviceNameRequired => 'Masukkan nama perangkat.';

  @override
  String deviceConnectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aplikasi yang dilacak',
      one: '1 aplikasi yang dilacak',
      zero: 'tidak ada aplikasi yang dilacak',
    );
    return 'Terhubung: $_temp0.';
  }

  @override
  String get discoverBrowse => 'Jelajahi aplikasi dari sumber';

  @override
  String get discoverBrowseBody =>
      'Temukan aplikasi dari sumber yang telah Anda tambahkan dan lacak.';

  @override
  String get setupPermissionsGranted => 'Izin diberikan';

  @override
  String setupPermissionsPending(int count) {
    return '$count izin tertunda';
  }

  @override
  String deviceConnectedCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aplikasi yang dilacak',
      one: '1 aplikasi yang dilacak',
      zero: 'tidak ada aplikasi yang dilacak',
    );
    return 'Terhubung · $_temp0';
  }

  @override
  String deviceUnreachable(String reason) {
    return 'Tidak dapat terhubung: $reason';
  }

  @override
  String deviceUnreachableShort(String reason) {
    return 'Tidak dapat terhubung · $reason';
  }

  @override
  String get deviceUnknownError => 'kesalahan tidak diketahui';

  @override
  String get deviceInvalidEndpointStatus => 'Alamat perangkat tidak valid.';

  @override
  String get deviceNotTested => 'Belum diuji.';

  @override
  String get deviceNoPackages =>
      'Tidak ada aplikasi yang dilacak pada perangkat ini.';

  @override
  String get close => 'Tutup';

  @override
  String get save => 'Simpan';

  @override
  String get backupLocalSection => 'Cadangkan ke file';

  @override
  String get backupLocalBody =>
      'Menyimpan pengaturan, sumber, skrip kustom, dan aplikasi yang dilacak. Kata sandi, kunci masuk, dan rahasia lainnya disimpan di penyimpanan aman pada perangkat ini dan tidak termasuk dalam cadangan demi keamanan Anda.';

  @override
  String get backupExport => 'Ekspor cadangan';

  @override
  String get backupRestoreFile => 'Pulihkan dari file';

  @override
  String get backupNeedsService =>
      'Cadangan tidak tersedia karena layanan UpgradeAll tidak terhubung.';

  @override
  String get restoreNeedsService =>
      'Pemulihan tidak tersedia karena layanan UpgradeAll tidak terhubung.';

  @override
  String get backupNothingToSave => 'Belum ada yang dapat dicadangkan.';

  @override
  String backupReadFailed(String error) {
    return 'Tidak dapat membaca pengaturan Anda: $error';
  }

  @override
  String get backupExportCancelled => 'Ekspor dibatalkan.';

  @override
  String get backupExportFailed => 'Ekspor gagal.';

  @override
  String backupTextTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file',
      one: '1 file',
    );
    return 'Cadangan ($_temp0)';
  }

  @override
  String get backupTextNote =>
      'Memilih file hanya tersedia di Android. Salin teks cadangan ini dan simpan di tempat yang aman.';

  @override
  String get backupPasteTitle => 'Tempel cadangan';

  @override
  String get backupPasteHint => 'Tempel isi dari file cadangan UpgradeAll';

  @override
  String get continueAction => 'Lanjut';

  @override
  String get restoreCancelled => 'Pemulihan dibatalkan.';

  @override
  String get restoreOpenFailed => 'Tidak dapat membuka file cadangan.';

  @override
  String get restoreConfirmTitle => 'Pulihkan cadangan?';

  @override
  String restoreConfirmBody(String source, int count, String created) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file',
      one: '1 file',
    );
    return '$source berisi $_temp0$created.\n\nPemulihan akan mengganti pengaturan yang cocok di perangkat ini. Pengaturan yang tidak ada dalam cadangan tetap dipertahankan.';
  }

  @override
  String restoreCreatedAt(String date) {
    return ' (dibuat $date)';
  }

  @override
  String get restoreAction => 'Pulihkan';

  @override
  String get restoreSourceFile => 'Cadangan';

  @override
  String restoreSourceWebdav(String name) {
    return 'Cadangan WebDAV $name';
  }

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file',
      one: '1 file',
    );
    return 'Dipulihkan $_temp0.';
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
      other: '$failed gagal',
      one: '1 gagal',
    );
    return 'Dipulihkan $_temp0, $_temp1: $details';
  }

  @override
  String get backupInvalidEmpty => 'File kosong.';

  @override
  String get backupInvalidTooLarge => 'File cadangan terlalu besar.';

  @override
  String get backupInvalidJson =>
      'Ini bukan cadangan UpgradeAll yang valid (file rusak atau bukan cadangan).';

  @override
  String get backupInvalidFormat => 'Ini bukan cadangan UpgradeAll yang valid.';

  @override
  String get backupInvalidNotBackup => 'File ini bukan cadangan UpgradeAll.';

  @override
  String backupInvalidVersion(String version) {
    return 'Cadangan ini dibuat oleh versi UpgradeAll yang lebih baru (versi $version). Perbarui UpgradeAll dan coba lagi.';
  }

  @override
  String get backupInvalidNoFiles => 'Cadangan tidak memiliki daftar file.';

  @override
  String get backupInvalidBadEntry => 'Cadangan berisi konten yang rusak.';

  @override
  String get backupInvalidEntryFields =>
      'Cadangan berisi bagian tanpa jalur atau konten.';

  @override
  String backupInvalidPath(String path) {
    return 'Cadangan berisi file yang tidak termasuk dalam pengaturan UpgradeAll: $path';
  }

  @override
  String backupInvalidDuplicate(String path) {
    return 'Cadangan mencantumkan $path dua kali.';
  }

  @override
  String get backupInvalidEmptyFiles => 'Cadangan tidak berisi file.';

  @override
  String get webdavSection => 'WebDAV (penyimpanan online)';

  @override
  String get webdavUnavailable =>
      'Cadangan WebDAV hanya tersedia di aplikasi Android.';

  @override
  String get webdavUrl => 'Alamat server';

  @override
  String get webdavPath => 'Folder di server (opsional)';

  @override
  String get webdavFilename => 'Nama file cadangan';

  @override
  String get webdavUsername => 'Nama pengguna (opsional)';

  @override
  String get webdavPassword => 'Kata sandi (opsional)';

  @override
  String get webdavPasswordStored =>
      'Kata sandi disimpan dengan aman di perangkat ini. Biarkan kosong untuk mempertahankannya.';

  @override
  String get webdavPasswordNotStored =>
      'Disimpan dengan aman di perangkat ini.';

  @override
  String get webdavRemovePassword => 'Hapus kata sandi yang disimpan';

  @override
  String get webdavUpload => 'Cadangkan ke WebDAV';

  @override
  String get webdavRestore => 'Pulihkan dari WebDAV';

  @override
  String get webdavList => 'Tampilkan cadangan';

  @override
  String get webdavSaved => 'Pengaturan WebDAV tersimpan.';

  @override
  String get webdavPasswordRemoved =>
      'Kata sandi WebDAV yang disimpan dihapus.';

  @override
  String get webdavConnected => 'Terhubung ke server WebDAV.';

  @override
  String get webdavConnectFailed => 'Tidak dapat terhubung ke server WebDAV.';

  @override
  String webdavUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file',
      one: '1 file',
    );
    return 'Cadangan diunggah ($_temp0).';
  }

  @override
  String get webdavUploadFailed => 'Unggahan WebDAV gagal.';

  @override
  String get webdavDownloadFailed =>
      'Tidak dapat mengunduh cadangan dari WebDAV.';

  @override
  String get webdavListFailed =>
      'Tidak dapat menampilkan daftar cadangan WebDAV.';

  @override
  String get webdavNoBackups =>
      'Tidak ada cadangan yang ditemukan di folder WebDAV.';

  @override
  String webdavFoundBackups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cadangan ditemukan. Ketuk salah satu untuk memulihkannya.',
      one: '1 cadangan ditemukan. Ketuk untuk memulihkannya.',
    );
    return '$_temp0';
  }

  @override
  String get configFileMakeConf => 'Pengaturan pembaruan umum';

  @override
  String get configFileMakeConfBody =>
      'Perbarui saluran, opsi tambahan, cermin, dan proxy';

  @override
  String get configFileMakeGlobals => 'Pengaturan default';

  @override
  String get configFileMakeGlobalsBody =>
      'Default bawaan digunakan ketika Anda belum mengubah pengaturan';

  @override
  String get configFileMakeDefaults => 'Pengaturan default';

  @override
  String get configFileMakeDefaultsBody =>
      'Default yang diberikan oleh pengaturan default yang dipilih';

  @override
  String get configFileEnv => 'Pengaturan lingkungan';

  @override
  String get configFileEnvBody =>
      'Pengaturan tambahan diteruskan ke unduhan dan skrip';

  @override
  String get configFileBashrc => 'Pasang skrip';

  @override
  String get configFileBashrcBody =>
      'Skrip yang dijalankan saat sebuah aplikasi sedang dipersiapkan atau diinstal';

  @override
  String get configFileEnvHook => 'Skrip lingkungan per-aplikasi';

  @override
  String get configFileEnvHookBody =>
      'Skrip yang mengubah pengaturan untuk aplikasi tertentu';

  @override
  String get configFilePostsync => 'Skrip setelah sinkronisasi';

  @override
  String get configFilePostsyncBody =>
      'Skrip yang dijalankan setelah sumber disinkronkan';

  @override
  String get configFileRepoPostsync =>
      'Skrip setelah sinkronisasi khusus sumber';

  @override
  String get configFileRepoPostsyncBody =>
      'Skrip yang dijalankan oleh sumber setelah disinkronkan';

  @override
  String get configFilePatch => 'Patch';

  @override
  String get configFilePatchBody =>
      'Perubahan kustom yang diterapkan pada aplikasi sebelum menginstal';

  @override
  String get configFilePackageMask => 'Aplikasi yang diabaikan';

  @override
  String get configFilePackageMaskBody =>
      'Aplikasi dan versi yang dilewati saat memeriksa pembaruan';

  @override
  String get configFilePackageUnmask => 'Aplikasi yang tidak lagi diabaikan';

  @override
  String get configFilePackageUnmaskBody =>
      'Aplikasi yang harus mendapatkan pembaruan lagi meskipun aturan umum mengabaikannya';

  @override
  String get configFileAcceptKeywords => 'Saluran pembaruan per-aplikasi';

  @override
  String get configFileAcceptKeywordsBody =>
      'Saluran rilis yang diterima setiap aplikasi, seperti versi beta';

  @override
  String get configFilePackageUse => 'Opsi per-aplikasi';

  @override
  String get configFilePackageUseBody =>
      'Opsi yang berlaku hanya untuk aplikasi tertentu';

  @override
  String get configFilePackageEnv => 'Pengaturan per-aplikasi';

  @override
  String get configFilePackageEnvBody =>
      'File pengaturan yang digunakan hanya untuk aplikasi tertentu';

  @override
  String get configFilePackageLicense => 'Lisensi per-aplikasi';

  @override
  String get configFilePackageLicenseBody =>
      'Lisensi mana yang diterima untuk aplikasi tertentu';

  @override
  String get configFileMirrors => 'Cermin unduhan';

  @override
  String get configFileMirrorsBody => 'Server unduhan alternatif';

  @override
  String get configFileWorldBody =>
      'Aplikasi yang selalu diperbarui oleh UpgradeAll';

  @override
  String get configFileWorldSetsBody => 'Grup aplikasi yang dilacak';

  @override
  String configFileSet(String name) {
    return 'Grup aplikasi: $name';
  }

  @override
  String get configFileSetBody => 'Aplikasi dalam grup ini';

  @override
  String get configFileReposConf => 'Sumber aplikasi';

  @override
  String get configFileReposConfBody => 'Dari mana daftar aplikasi diunduh';

  @override
  String get configFilePermissions => 'Izin sumber';

  @override
  String get configFilePermissionsBody =>
      'Izin yang Anda izinkan untuk sumber dan skrip';

  @override
  String get configFileOther => 'File pengaturan lain';

  @override
  String get configKeywordStable => 'Rilis stabil';

  @override
  String get configKeywordBeta => 'Rilis beta';

  @override
  String get configKeywordPrerelease => 'Rilis preview';

  @override
  String get configKeywordAll => 'Semua saluran';

  @override
  String get configFeatureUserpriv => 'Jalankan build dengan izin terbatas';

  @override
  String get configFeatureTest => 'Jalankan tes aplikasi saat membangun';

  @override
  String get configFeatureUnknownWarn =>
      'Peringatkan tentang opsi yang tidak dikenal';

  @override
  String get hookPhasePkgPretend => 'Sebelum memeriksa instalasi';

  @override
  String get hookPhasePkgSetup => 'Sebelum menyiapkan instalasi';

  @override
  String get hookPhasePkgNofetch => 'Ketika unduhan hilang';

  @override
  String get hookPhaseSrcUnpack => 'Saat membongkar';

  @override
  String get hookPhaseSrcPrepare => 'Saat menyiapkan file';

  @override
  String get hookPhaseSrcInstall => 'Saat menginstal file';

  @override
  String get hookPhasePkgPreinst => 'Tepat sebelum menginstal';

  @override
  String get hookPhasePkgPostinst => 'Tepat setelah menginstal';

  @override
  String get hookPhasePostsync => 'Setelah menyinkronkan sumber';

  @override
  String get hookPhaseRepoPostsync => 'Setelah menyinkronkan sebuah sumber';

  @override
  String hookErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kesalahan',
      one: '1 kesalahan',
    );
    return '$_temp0';
  }

  @override
  String get diagSeverityError => 'Kesalahan';

  @override
  String get diagSeverityWarning => 'Peringatan';

  @override
  String get diagSeverityInfo => 'Info';

  @override
  String diagPosition(int line, int column) {
    return 'Baris $line, kolom $column';
  }

  @override
  String get configMessageUnknown =>
      'UpgradeAll melaporkan masalah dengan file ini.';

  @override
  String get cfgMsgConfigAcceptKeywordsDescription =>
      'Saluran rilis mana yang diterima, seperti versi stabil, beta, atau pratinjau.';

  @override
  String get cfgMsgConfigAcceptLicenseDescription =>
      'Lisensi mana yang diterima.';

  @override
  String get cfgMsgConfigDistdirDescription =>
      'Folder tempat file yang diunduh disimpan.';

  @override
  String get cfgMsgConfigEmergeDefaultOptsDescription =>
      'Opsi default yang digunakan saat menginstal.';

  @override
  String get cfgMsgConfigFeaturesDescription =>
      'Opsi tambahan yang mengubah cara instalasi dan build berjalan.';

  @override
  String get cfgMsgConfigFeaturesTestDescription =>
      'Jalankan tes aplikasi saat membangun.';

  @override
  String get cfgMsgConfigFeaturesUnknownFeaturesWarnDescription =>
      'Beri peringatan ketika suatu opsi tidak dikenali.';

  @override
  String get cfgMsgConfigFeaturesUserprivDescription =>
      'Jalankan build dengan izin terbatas untuk keamanan.';

  @override
  String get cfgMsgConfigGentooMirrorsDescription =>
      'Server alternatif yang digunakan untuk pengunduhan.';

  @override
  String get cfgMsgConfigMakeoptsDescription =>
      'Berapa banyak pekerjaan yang bisa berjalan bersamaan.';

  @override
  String get cfgMsgConfigNotesDescription =>
      'Catatan pribadi yang dilampirkan pada aplikasi yang dilacak.';

  @override
  String get cfgMsgConfigPortageLogdirDescription =>
      'Folder tempat log build disimpan.';

  @override
  String get cfgMsgConfigPortageTmpdirDescription =>
      'Folder yang digunakan untuk file sementara saat membangun.';

  @override
  String get cfgMsgConfigReposConfPriorityDescription =>
      'Ketika sumber tumpang tindih, yang memiliki prioritas lebih tinggi menang.';

  @override
  String get cfgMsgConfigReposConfSyncHooksOnlyOnChangeDescription =>
      'Jalankan skrip setelah sinkronisasi hanya ketika sumber benar-benar berubah.';

  @override
  String get cfgMsgConfigTagsDescription =>
      'Label yang Anda pasang pada aplikasi yang dilacak.';

  @override
  String get cfgMsgConfigUseDescription =>
      'Fitur opsional untuk diaktifkan atau dinonaktifkan.';

  @override
  String get cfgMsgConfigUseOrderDescription =>
      'Urutan pengaturan fitur diterapkan.';

  @override
  String get cfgMsgHookApiEapplyUserDescription =>
      'Menerapkan patch Anda ke sebuah aplikasi.';

  @override
  String get cfgMsgHookApiGetterBuiltinDescription =>
      'Fungsi bantuan bawaan untuk skrip.';

  @override
  String get cfgMsgHookCtxAbortDescription => 'Menghentikan operasi saat ini.';

  @override
  String get cfgMsgHookCtxHostHttpGetDescription =>
      'Mengunduh konten dari alamat web.';

  @override
  String get cfgMsgHookCtxLogDescription => 'Menulis pesan ke log aktivitas.';

  @override
  String get cfgMsgHookCtxWorkDirDescription => 'Folder tempat skrip bekerja.';

  @override
  String get cfgMsgHookDisabledMarkerDescription =>
      'Menandai langkah skrip sebagai dimatikan.';

  @override
  String get cfgMsgWorldPinVersionDescription =>
      'Versi yang Anda masukkan secara manual untuk membandingkan pembaruan.';

  @override
  String get cfgMsgConfigDownloadAutoRetryMaxAttemptsDescription =>
      'Berapa kali unduhan yang gagal dicoba ulang.';

  @override
  String get cfgMsgConfigDownloadResumeDescription =>
      'Melanjutkan unduhan yang terputus daripada memulai dari awal.';

  @override
  String get cfgMsgConfigDownloadRetryBackoffMsDescription =>
      'Berapa lama menunggu sebelum mencoba ulang unduhan yang gagal.';

  @override
  String get cfgMsgConfigFetchcommandDescription =>
      'Perintah khusus yang digunakan untuk mengunduh file.';

  @override
  String get cfgMsgConfigResumecommandDescription =>
      'Perintah khusus yang digunakan untuk melanjutkan unduhan yang terputus.';

  @override
  String get cfgMsgConfigHttpProxyDescription =>
      'Server proxy yang digunakan untuk unduhan HTTP.';

  @override
  String get cfgMsgConfigHttpsProxyDescription =>
      'Server proxy yang digunakan untuk unduhan HTTPS.';

  @override
  String get cfgMsgConfigMirrorsDescription => 'Server unduhan alternatif.';

  @override
  String get cfgMsgConfigPackageAcceptKeywordsDescription =>
      'Saluran rilis yang diterima untuk aplikasi tertentu.';

  @override
  String get cfgMsgConfigPackageEnvDescription =>
      'Pengaturan yang digunakan untuk aplikasi tertentu.';

  @override
  String get cfgMsgConfigPackageLicenseDescription =>
      'Lisensi yang diterima untuk aplikasi tertentu.';

  @override
  String get cfgMsgConfigPackageMaskDescription =>
      'Aplikasi dan versi yang diabaikan saat memeriksa pembaruan.';

  @override
  String get cfgMsgConfigPackageUnmaskDescription =>
      'Aplikasi yang menerima pembaruan lagi.';

  @override
  String get cfgMsgConfigPackageUseDescription =>
      'Opsi untuk aplikasi tertentu.';

  @override
  String get cfgMsgConfigPermissionsDescription =>
      'Izin yang diizinkan untuk sumber dan skrip.';

  @override
  String get cfgMsgConfigReposConfDescription =>
      'Sumber aplikasi yang diunduh UpgradeAll.';

  @override
  String get cfgMsgConfigReposConfAdvancedAttributesNote =>
      'Sumber ini menggunakan pengaturan tambahan yang hanya bisa diedit sebagai teks.';

  @override
  String get cfgMsgConfigReposConfBooleanDescription => 'Pengaturan ya/tidak.';

  @override
  String get cfgMsgConfigSetsDescription =>
      'Grup bernama dari aplikasi yang dipantau.';

  @override
  String get cfgMsgConfigWorldDescription =>
      'Aplikasi yang selalu diperbarui oleh UpgradeAll.';

  @override
  String get cfgMsgConfigWorldSetsDescription => 'Grup aplikasi yang dilacak.';

  @override
  String get cfgMsgConfigAdvanced => 'File ini disesuaikan secara manual.';

  @override
  String get cfgMsgConfigAdvancedMember =>
      'Sebuah file di folder ini disesuaikan secara manual.';

  @override
  String get cfgMsgConfigAlwaysAdvancedHook =>
      'Skrip selalu diedit sebagai teks.';

  @override
  String get cfgMsgConfigAlwaysAdvancedPatch =>
      'Patch selalu diedit sebagai teks.';

  @override
  String get cfgMsgConfigConflict =>
      'File ini diubah di tempat lain. Muat ulang sebelum menyimpan.';

  @override
  String get cfgMsgConfigFeatureUnknown => 'Opsi ini tidak dikenali.';

  @override
  String get cfgMsgConfigFeatureUserprivForced =>
      'Menjalankan build dengan izin terbatas selalu aktif.';

  @override
  String get cfgMsgConfigFeaturesUserprivLocked =>
      'Menjalankan build dengan izin terbatas selalu aktif.';

  @override
  String get cfgMsgConfigFormatVerificationFailed =>
      'File tidak dapat dibersihkan dengan aman, jadi tidak diubah.';

  @override
  String get cfgMsgConfigInvalid => 'Pengaturan ini tidak valid.';

  @override
  String get cfgMsgConfigInvalidMakeopts =>
      'Masukkan jumlah pekerjaan paralel, misalnya 4.';

  @override
  String get cfgMsgConfigInvalidParams => 'Permintaan tidak valid.';

  @override
  String get cfgMsgConfigInvalidPath => 'Lokasi file ini tidak valid.';

  @override
  String get cfgMsgConfigInvalidValueType =>
      'Nilai ini memiliki tipe yang salah.';

  @override
  String get cfgMsgConfigIoError => 'File tidak dapat dibaca atau ditulis.';

  @override
  String get cfgMsgConfigLuaDisabled => 'Pengaturan skrip dimatikan.';

  @override
  String get cfgMsgConfigMakeoptsNoTruncate =>
      'Nilai di atas maksimum slider tetap seperti adanya.';

  @override
  String get cfgMsgConfigMissingPackageEnv =>
      'File pengaturan yang digunakan oleh aplikasi hilang.';

  @override
  String get cfgMsgConfigPackageEnvUnreadable =>
      'File pengaturan yang digunakan oleh aplikasi tidak dapat dibaca.';

  @override
  String get cfgMsgConfigParseError =>
      'File berisi teks yang tidak dapat dipahami.';

  @override
  String get cfgMsgConfigReadonlyFile => 'File ini tidak dapat diubah.';

  @override
  String get cfgMsgConfigReadonlyVariable =>
      'Pengaturan ini tidak dapat diubah.';

  @override
  String get cfgMsgConfigSymlinkRejected =>
      'Tautan ke file lain tidak diizinkan di sini.';

  @override
  String get cfgMsgConfigSyntaxError =>
      'Ada kesalahan penulisan dalam file ini.';

  @override
  String get cfgMsgConfigTextStateInvalid =>
      'Daftar ini mengandung sesuatu yang tidak dapat dibaca.';

  @override
  String get cfgMsgConfigUnexpectedAssignment =>
      'Ada pengaturan yang tidak terduga di sini.';

  @override
  String get cfgMsgConfigUnexpectedExpression =>
      'Ada konten yang tidak terduga di sini.';

  @override
  String get cfgMsgConfigUnexpectedFileKind =>
      'File ini bukan tipe yang diharapkan.';

  @override
  String get cfgMsgConfigUnexpectedSemicolon =>
      'Ada titik koma yang tidak diharapkan di sini.';

  @override
  String get cfgMsgConfigUnexpectedStatement =>
      'Ada instruksi yang tidak diharapkan di sini.';

  @override
  String get cfgMsgConfigUnexpectedTarget =>
      'Item ini menunjuk pada sesuatu yang tidak diharapkan.';

  @override
  String get cfgMsgConfigUnknownReposConfAttribute =>
      'Pengaturan sumber ini tidak dikenali.';

  @override
  String get cfgMsgConfigUnknownVariable => 'Pengaturan ini tidak dikenali.';

  @override
  String get cfgMsgConfigUnsupportedPath => 'File ini tidak didukung.';

  @override
  String get diagPermissionNetwork =>
      'Aplikasi ini membutuhkan akses internet untuk memeriksa pembaruan. Izinkan akses jaringan untuk sumbernya.';

  @override
  String get diagPermissionGeneric =>
      'Aplikasi ini membutuhkan izin yang belum diberikan.';

  @override
  String get diagSourceNotFound =>
      'Sumber pembaruan tidak dapat menemukan aplikasi ini.';

  @override
  String get diagSourceHttpError =>
      'Sumber pembaruan tidak dapat dijangkau atau mengembalikan kesalahan.';

  @override
  String get diagGeneric =>
      'UpgradeAll menemukan masalah saat memeriksa aplikasi ini.';

  @override
  String get channelStable => 'Stabil';

  @override
  String get channelBeta => 'Beta';

  @override
  String get channelPrerelease => 'Pratinjau';

  @override
  String get severityCritical => 'Kritis';

  @override
  String get severityHigh => 'Tinggi';

  @override
  String get severityMedium => 'Sedang';

  @override
  String get severityLow => 'Rendah';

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
  String get autogenTitle => 'Tambahkan aplikasi secara otomatis';

  @override
  String get autogenPreviewInstalled => 'Temukan aplikasi di perangkat ini';

  @override
  String get autogenRefreshFdroid => 'Segarkan katalog F-Droid';

  @override
  String get autogenPreviewFdroid => 'Cocokkan dengan F-Droid';

  @override
  String get autogenBridgeUnavailable =>
      'Menambahkan aplikasi secara otomatis tidak tersedia pada koneksi ini.';

  @override
  String get autogenWorking => 'Sedang bekerja…';

  @override
  String autogenFdroidStatus(String source, int apps, int releases) {
    return 'Daftar aplikasi F-Droid ($source): $apps aplikasi, $releases versi';
  }

  @override
  String autogenCacheKey(String key) {
    return 'Katalog tersimpan: $key';
  }

  @override
  String autogenScanStats(int seen, int returned, int system, int self) {
    return 'Diperiksa $seen aplikasi, disimpan $returned, dilewati $system aplikasi sistem dan UpgradeAll itu sendiri ($self)';
  }

  @override
  String get autogenCandidates => 'Dapat ditambahkan';

  @override
  String get autogenSkipped => 'Dilewati';

  @override
  String get autogenDiagnostics => 'Masalah';

  @override
  String get autogenGithubSection => 'Hasilkan dari repositori GitHub';

  @override
  String get autogenGithubOwner => 'Pemilik GitHub';

  @override
  String get autogenGithubRepo => 'Repositori GitHub';

  @override
  String get autogenAndroidPackage => 'Nama paket Android';

  @override
  String get autogenDisplayName => 'Nama tampilan (opsional)';

  @override
  String get autogenPreviewGithub => 'Pratinjau aplikasi GitHub';

  @override
  String get autogenGithubIncomplete =>
      'Isi pemilik, repositori, dan nama paket Android.';

  @override
  String get autogenFailed => 'Tidak dapat menambahkan aplikasi.';

  @override
  String get autogenConfirmTitle => 'Tambahkan aplikasi ini?';

  @override
  String autogenTargetRepo(String repo) {
    return 'Tersimpan di: $repo';
  }

  @override
  String get apply => 'Tambah';

  @override
  String get setupInstalledTitle => 'Atur aplikasi yang terpasang';

  @override
  String setupPreviewUnavailable(String error) {
    return 'Tidak dapat memuat daftar aplikasi yang terpasang: $error';
  }

  @override
  String setupApplyFailed(String error) {
    return 'Tidak dapat menyimpan pilihan Anda: $error';
  }

  @override
  String get setupInstalledFallback => 'Terpasang di perangkat ini';

  @override
  String get setupTrackSelected => 'Lacak aplikasi yang dipilih';

  @override
  String get setupApplying => 'Menyimpan…';

  @override
  String get migrationTitle => 'Impor dari versi lama';

  @override
  String get migrationFailed => 'Impor dari versi lama gagal';

  @override
  String get migrationPreparing => 'Menyiapkan database aplikasi lama';

  @override
  String get migrationNoDatabase => 'Tidak ditemukan data versi lama';

  @override
  String get migrationAlreadyDone => 'Versi lama sudah diimpor';

  @override
  String migrationImported(int count) {
    return 'Migrasi legacy diimpor $count catatan';
  }

  @override
  String migrationTrackedAfter(int count) {
    return '$count aplikasi yang dilacak setelah impor';
  }

  @override
  String migrationMissingDefinition(String id) {
    return 'Tidak ada informasi aplikasi ditemukan untuk $id';
  }

  @override
  String get migrationStart => 'Mulai impor';

  @override
  String get migrationRunning => 'Mengimpor…';

  @override
  String get migrationBridgeUnavailable =>
      'Mengimpor dari versi lama tidak tersedia pada koneksi ini.';

  @override
  String get migrationReady =>
      'Bawa aplikasi yang Anda lacak di UpgradeAll 0.x.';

  @override
  String get migrationReports => 'Hasil impor';

  @override
  String migrationReportImported(String message, int count) {
    return '$message • diimpor $count';
  }

  @override
  String migrationWarning(String message) {
    return 'Catatan: $message';
  }

  @override
  String get taskInstallAndroidOnly =>
      'Instalasi hanya tersedia di aplikasi Android.';

  @override
  String get taskInstalling => 'Menginstal…';

  @override
  String get taskChooseSaveLocation => 'Pilih tempat menyimpan…';

  @override
  String get taskOpening => 'Membuka…';

  @override
  String get taskMoreInstallOptions => 'Pilihan instalasi lebih banyak';

  @override
  String get taskSaveTo => 'Simpan ke…';

  @override
  String get taskOpenWith => 'Buka dengan aplikasi lain';

  @override
  String get taskWorking => 'Sedang bekerja…';

  @override
  String get taskInstall => 'Instal';

  @override
  String get taskSaved => 'Disimpan ke lokasi yang dipilih.';

  @override
  String get taskModuleInstalled =>
      'Modul diinstal. Mulai ulang perangkat Anda untuk mengaktifkannya.';

  @override
  String get taskInstalled => 'Berhasil diinstal.';

  @override
  String get taskOpened => 'Dibuka dengan aplikasi lain.';

  @override
  String get taskSaveCancelled => 'Penyimpanan dibatalkan.';

  @override
  String get taskInstallCancelled => 'Instalasi dibatalkan.';

  @override
  String get taskSaveFailed => 'Penyimpanan gagal';

  @override
  String get taskOpenFailed => 'Pembukaan gagal';

  @override
  String get taskInstallFailed => 'Instalasi gagal';

  @override
  String taskFailureDetail(String prefix, String detail) {
    return '$prefix: $detail';
  }

  @override
  String get show => 'Tampilkan';

  @override
  String get hide => 'Sembunyikan';

  @override
  String get serverUnreachable =>
      'Tidak dapat menghubungi server. Periksa koneksi dan coba lagi.';

  @override
  String get errorDetailHidden => 'Silakan coba lagi.';

  @override
  String get autogenSkipDuplicate =>
      'Aplikasi ini terdaftar lebih dari satu kali.';

  @override
  String get discoverInvalidReason =>
      'Informasi aplikasi ini tidak dapat dibaca.';

  @override
  String get setupCapCheckUpdates => 'Periksa pembaruan';

  @override
  String get setupCapDownload => 'Unduh';

  @override
  String get setupCapDownloadFree => 'Unduh aplikasi gratis';

  @override
  String get setupCapDownloadPaid => 'Unduh aplikasi berbayar';

  @override
  String get setupCapVersionHistory => 'Lihat versi sebelumnya';

  @override
  String get setupCapHigherRateLimit => 'Batas permintaan lebih sedikit';

  @override
  String get setupCapPrivateProjects => 'Akses proyek pribadi';

  @override
  String get setupCapInstalledVersion => 'Baca versi yang terpasang';

  @override
  String get setupCapInstallModule => 'Instal modul';

  @override
  String get setupModeAnonymous => 'Tanpa masuk';

  @override
  String get setupModeAccount => 'Masuk dengan akun';

  @override
  String get setupModeToken => 'Kunci akses';

  @override
  String get setupModeCookie => 'Masuk melalui browser';

  @override
  String get setupModeWebLogin => 'Masuk melalui web';

  @override
  String get setupModeDispenser => 'Layanan masuk bersama';

  @override
  String get setupModeRoot => 'Menggunakan akses root';

  @override
  String get setupModeFallback => 'Cadangkan masuk';

  @override
  String get setupPrefDispenserUrl => 'Alamat layanan masuk bersama';

  @override
  String get autogenSourceCache => 'salinan yang disimpan';

  @override
  String get autogenSourceRefreshed => 'baru saja diperbarui';

  @override
  String get autogenSourceStale => 'salinan lama yang disimpan';

  @override
  String get diagNotCheckedYet => 'Belum diperiksa';

  @override
  String get summaryNoTrackedApps => 'Belum ada aplikasi yang dilacak';

  @override
  String get diagnosticDetails => 'Detail';

  @override
  String get diagnosticCopyDetails => 'Salin detail';

  @override
  String get backupTitle => 'Cadangkan & pulihkan';

  @override
  String get backupEntryBody =>
      'Simpan pengaturan dan aplikasi yang dilacak ke file atau server WebDAV, atau pulihkan mereka';

  @override
  String get permissionsTitle => 'Izin';

  @override
  String permissionsSummaryPending(int count) {
    return '$count menunggu persetujuan Anda';
  }

  @override
  String permissionsSummaryAllGranted(int count) {
    return 'Semua $count diizinkan';
  }

  @override
  String get permissionsSummaryNone => 'Tidak ada yang perlu disetujui';

  @override
  String get permissionsIntro =>
      'Sumber dan skrip aplikasi meminta izin sebelum menggunakan jaringan atau dijalankan. Izinkan hanya yang Anda percayai.';

  @override
  String get permissionsScriptsSection => 'Skrip aplikasi';

  @override
  String get permissionsSourcesSection => 'Sumber';

  @override
  String get permissionAllowNetworkBody =>
      'Membiarkan skrip pembaruan di dalam aplikasi mengakses internet. Tanpanya, aplikasi tersebut tidak dapat memeriksa versi baru.';

  @override
  String permissionConnectHost(String host) {
    return 'Sambungkan ke $host';
  }

  @override
  String permissionUseSource(String name) {
    return 'Gunakan sumber $name';
  }

  @override
  String permissionInstallPackage(String package) {
    return 'Instal $package';
  }

  @override
  String get permissionHookPostsync => 'Jalankan skrip setelah menyinkronkan';

  @override
  String get permissionHookRepoPostsync =>
      'Jalankan skrip repositori setelah menyinkronkan';

  @override
  String permissionBridge(String name) {
    return 'Gunakan koneksi $name';
  }

  @override
  String get permissionGrantAction => 'Izinkan';

  @override
  String get permissionsEmpty => 'Belum ada izin yang diminta.';

  @override
  String devicesCount(int count) {
    return '$count perangkat';
  }

  @override
  String get settingsBackgroundNotifications => 'Latar belakang & notifikasi';

  @override
  String get settingsInstallation => 'Instalasi';

  @override
  String backgroundSummaryEvery(String state, int hours) {
    return '$state · setiap $hours j';
  }

  @override
  String get backgroundSummaryOn => 'Hidup';

  @override
  String get backgroundSummaryOff => 'Mati';

  @override
  String get backgroundSummaryAndroidOnly => 'Tersedia di Android';

  @override
  String get installerSystemName => 'Penginstal sistem';

  @override
  String get installerShizukuName => 'Shizuku';

  @override
  String get installerRootName => 'Root';

  @override
  String get permissionBannerGranted => 'Akses internet diizinkan';

  @override
  String get permissionBannerManage => 'Ketuk untuk mengelola izin';

  @override
  String get errorGeneric => 'Terjadi kesalahan. Silakan coba lagi.';

  @override
  String errorRepositoryNotSynced(String repo) {
    return 'Repositori $repo belum disinkronkan. Sinkronkan dari Temukan aplikasi, kemudian coba lagi.';
  }

  @override
  String get errorRepositoryNotSyncedUnknown =>
      'Repositori belum disinkronkan. Sinkronkan dari Temukan aplikasi, lalu coba lagi.';

  @override
  String get errorRepoSyncGitUnavailable =>
      'Repositori tidak dapat diunduh karena Git tidak tersedia di perangkat ini.';

  @override
  String get errorNetworkFailed =>
      'Tidak dapat terhubung ke jaringan. Periksa koneksi dan coba lagi.';

  @override
  String get errorGithubRateLimited =>
      'Batas penggunaan API GitHub tercapai. Tambahkan token GitHub di Sumber atau coba lagi nanti.';

  @override
  String get errorSourceAuthRequired =>
      'Sumber pembaruan memerlukan otentikasi. Periksa akun atau tokennya di Sumber.';

  @override
  String get errorInvalidProxy =>
      'URL proxy HTTP yang dikonfigurasi tidak valid. Periksa pengaturan proxy Anda.';

  @override
  String get errorTlsFailed =>
      'Koneksi aman (TLS/sertifikat) gagal. Periksa jaringan, jam sistem, atau pengaturan TLS Anda.';

  @override
  String discoverSyncFailedBanner(String alias, String error) {
    return 'Tidak dapat menyinkronkan $alias. $error';
  }

  @override
  String get discoverSyncFailedUnknown =>
      'Sinkronisasi tidak selesai, sehingga tidak ada aplikasi yang diunduh. Coba lagi.';

  @override
  String get autogenApply => 'Tambahkan semua aplikasi yang terdaftar';

  @override
  String autogenApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aplikasi ditambahkan',
      one: '1 aplikasi ditambahkan',
    );
    return '$_temp0';
  }

  @override
  String get autogenPackagesToWrite => 'Aplikasi yang akan ditambahkan:';

  @override
  String get autogenApplyAction => 'Tambah';

  @override
  String autogenSkipCovered(String repo) {
    return 'Sudah disediakan oleh $repo. Anda bisa melacak aplikasi itu sebagai gantinya.';
  }

  @override
  String get autogenSkipCoveredUnknown =>
      'Sudah disediakan oleh sumber lain. Anda dapat melacak aplikasi itu sebagai gantinya.';

  @override
  String get autogenSkipOther => 'Dilewati';

  @override
  String get autogenOpenExisting => 'Buka';

  @override
  String get autogenTrackFailed =>
      'Tidak dapat melacak aplikasi ini. Coba lagi.';

  @override
  String get fdroidRefreshNeedsPermission =>
      'Menyegarkan katalog F-Droid membutuhkan izin untuk menggunakan F-Droid dan terhubung ke f-droid.org.';

  @override
  String get autogenCandidatesTitle => 'Aplikasi yang dapat Anda tambahkan';

  @override
  String get webSignInTitle => 'Masuk ke UpgradeAll';

  @override
  String get webSignInBody => 'Masukkan token akses yang diatur di server ini.';

  @override
  String get webSignInTokenLabel => 'Token akses';

  @override
  String get webSignInTokenHint => 'Tempel token server Anda';

  @override
  String get webSignInTokenRequired => 'Silakan masukkan token akses server.';

  @override
  String get webSignInAction => 'Masuk';

  @override
  String get webSignOutAction => 'Keluar';

  @override
  String get statusUnknown => 'Tidak diketahui';

  @override
  String get statusUnknownLine => 'Versi terpasang tidak diketahui';

  @override
  String unknownStatusWithLatestLine(String latest) {
    return 'Terbaru $latest · versi terpasang tidak diketahui';
  }

  @override
  String get sectionStatusUnknown => 'Status tidak diketahui';

  @override
  String statusUnknownSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paket memiliki status tidak diketahui',
      one: '1 paket memiliki status tidak diketahui',
    );
    return '$_temp0';
  }

  @override
  String get webStaleDataTitle => 'Menampilkan data yang disimpan';

  @override
  String webStaleDataBody(String error) {
    return 'Tidak dapat menyegarkan dari server. Ketuk untuk mencoba lagi. $error';
  }

  @override
  String get webRetryAction => 'Coba lagi';

  @override
  String get webSignInUnauthorized =>
      'Token itu tidak diterima. Periksa token akses yang diatur di server.';

  @override
  String get webSignInForbidden =>
      'Server ini tidak mengizinkan koneksi dari alamat jaringan Anda.';

  @override
  String get backupConfirmTitle => 'Pulihkan cadangan?';

  @override
  String backupConfirmBody(String source, int count, String created) {
    return '$source berisi $count file$created.\n\nPemulihan akan menimpa file pengaturan yang cocok di perangkat ini. File yang tidak ada dalam cadangan tetap dipertahankan.';
  }

  @override
  String backupConfirmCreated(String date) {
    return ' (dibuat $date)';
  }

  @override
  String backupConfirmLocalRecipes(int count) {
    return 'File paket lokal atau yang dihasilkan: $count';
  }

  @override
  String get backupConfirmScriptsWarning =>
      'Peringatan: cadangan ini mencakup skrip yang dapat dijalankan di dalam UpgradeAll:';

  @override
  String backupConfirmPermissions(int count) {
    return 'Pemberian izin dalam cadangan ini ($count):';
  }

  @override
  String get backupConfirmRestorePermissions =>
      'Juga pulihkan pemberian izin ini';

  @override
  String get backupCancel => 'Batal';

  @override
  String get backupRestoreAction => 'Pulihkan';

  @override
  String get backupSourceDefault => 'Cadangan';

  @override
  String backupWarningsTitle(int count) {
    return 'Catatan ($count):';
  }

  @override
  String backupRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file',
      one: '1 file',
    );
    return 'Dipulihkan $_temp0.';
  }

  @override
  String backupRestoredSkipped(int count, String skipped) {
    return 'Dipulihkan $count file. Dilewati: $skipped.';
  }

  @override
  String backupSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file',
      one: '1 file',
    );
    return 'Cadangan disimpan ($_temp0).';
  }

  @override
  String backupTooLarge(int limit) {
    return 'Cadangan terlalu besar untuk disimpan atau dipulihkan (batas $limit MB).';
  }

  @override
  String get backupPermissionsNotRestored =>
      'Pemberian izin tidak dipulihkan. Izin Anda saat ini di perangkat ini tetap dipertahankan.';

  @override
  String get backupFilePermissions => 'Pemberian izin';

  @override
  String get backupFileSources => 'Pengaturan sumber aplikasi';

  @override
  String get backupFileTrackedApps => 'Aplikasi yang dipantau';

  @override
  String backupWarningItem(String file, String message) {
    return '$file: $message';
  }

  @override
  String get backupKeptCredentials =>
      'Menyimpan kredensial masuk yang sudah tersimpan di perangkat ini.';

  @override
  String get backupRemovedCredentials =>
      'Menghapus kredensial masuk karena cadangan tidak menyertakan informasi rahasia. Anda mungkin perlu memasukkannya lagi setelah pemulihan.';

  @override
  String get backupPossibleSecret =>
      'File ini mungkin mengandung token akses rahasia. Jaga cadangan agar tetap privat dan pindahkan token ke penyimpanan yang aman.';

  @override
  String get backupPortableSources =>
      'Menyesuaikan lokasi tersimpan dari sumber aplikasi sehingga cadangan ini dapat digunakan di perangkat lain.';

  @override
  String get backupSkippedLink =>
      'Tautan ke file atau folder lain ini tidak dicadangkan.';

  @override
  String get backupSkippedBinary =>
      'File ini tidak dicadangkan karena bukan file teks.';

  @override
  String get backupWarningUnknown =>
      'Ada masalah dengan sebagian cadangan ini. Periksa pengaturan cadangan dan pemulihan Anda.';

  @override
  String get backupUnknownDate => 'tanggal tidak diketahui';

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
      'Konfirmasi instalasi yang belum diverifikasi';

  @override
  String get taskInstallUnverifiedBody =>
      'APK ini tidak memiliki checksum yang diterbitkan dan tidak diverifikasi diunduh melalui HTTPS. Lanjutkan hanya jika Anda mempercayai sumbernya.';

  @override
  String get taskInstallUnverifiedConfirm => 'Tetap instal';

  @override
  String get taskInstallErrorUnverifiedConfirmationRequired =>
      'Konfirmasi diperlukan karena APK ini tidak memiliki checksum dan tidak diverifikasi melalui HTTPS.';

  @override
  String get taskInstallErrorPlanMissing =>
      'Unduhan ini tidak dapat diinstal langsung. Gunakan “Buka dengan aplikasi lain” atau “Simpan ke…”.';

  @override
  String get taskInstallErrorSha256Mismatch =>
      'File yang diunduh gagal diverifikasi. Silakan unduh lagi.';

  @override
  String get taskInstallErrorArtifactMissing =>
      'File yang diunduh tidak lagi tersedia. Silakan unduh lagi.';

  @override
  String get taskInstallErrorArtifactChanged =>
      'File yang diunduh berubah setelah diunduh. Silakan unduh lagi.';

  @override
  String get taskInstallErrorTaskNotReady =>
      'Unduhan ini tidak lagi menunggu untuk diinstal.';

  @override
  String get taskInstallErrorPermissionRequired =>
      'Izinkan UpgradeAll untuk menginstal aplikasi yang tidak dikenal di pengaturan sistem, lalu coba lagi.';

  @override
  String get taskInstallErrorPackageMismatch =>
      'APK ini tidak cocok dengan nama paket aplikasi yang dilacak dan diblokir.';

  @override
  String get taskInstallErrorInvalidArtifact =>
      'File yang diunduh bukan paket APK yang valid.';

  @override
  String get taskInstallErrorNoHandler =>
      'Tidak ada aplikasi di perangkat ini yang dapat membuka file ini.';

  @override
  String get taskInstallErrorRootUnavailable =>
      'Akses root tidak tersedia. Pilih penginstal lain di Pengaturan.';

  @override
  String get taskInstallErrorShizukuUnavailable =>
      'Shizuku tidak tersedia atau tidak diizinkan. Buka Shizuku atau pilih penginstal lain di Pengaturan.';

  @override
  String get taskOpenWithoutPlanTitle => 'Buka dengan aplikasi lain?';

  @override
  String get taskOpenWithoutPlanBody =>
      'UpgradeAll tidak dapat menginstal file ini secara langsung. Anda dapat mencoba membukanya dengan aplikasi lain. Lanjutkan hanya jika Anda mempercayai sumbernya.';

  @override
  String get taskOpenWithoutPlanConfirm => 'Buka dengan aplikasi lain';

  @override
  String get taskOpenCancelled => 'Pembukaan dibatalkan.';

  @override
  String get taskInstallPermissionTitle =>
      'Izinkan UpgradeAll untuk menginstal aplikasi';

  @override
  String get taskInstallPermissionBody =>
      'Android membutuhkan izin Anda sebelum UpgradeAll dapat menginstal aplikasi. Buka pengaturan dan nyalakan \"Izinkan dari sumber ini\". Saat Anda kembali, instalasi akan dilanjutkan.';

  @override
  String get taskInstallOpenPermissionSettings => 'Buka pengaturan';

  @override
  String get taskInstallPermissionStillDenied =>
      'UpgradeAll masih tidak diizinkan untuk menginstal aplikasi. Anda dapat membuka pengaturan lagi atau menyimpan file.';

  @override
  String get taskInstallPermissionSettingsFailed =>
      'Tidak dapat membuka pengaturan Android. Izinkan UpgradeAll untuk menginstal aplikasi yang tidak dikenal di pengaturan sistem, lalu coba lagi.';

  @override
  String get setupReviewPermissions => 'Tinjau izin';

  @override
  String get downloadAction => 'Unduh';

  @override
  String updateCheckReadyToDownload(String version) {
    return 'Versi terbaru $version siap untuk diunduh';
  }

  @override
  String get updateCheckDownloadReady => 'Pembaruan siap untuk diunduh';

  @override
  String get updateCheckUpToDate => 'Sudah terbaru';

  @override
  String get updateCheckNoCandidates =>
      'Tidak ditemukan versi yang bisa diunduh';

  @override
  String permissionsRequiredCount(int count) {
    return '$count izin yang diperlukan';
  }

  @override
  String get submittedTask => 'Ditambahkan ke tugas Anda.';

  @override
  String get permissionsGranted => 'Izin diizinkan';

  @override
  String updateChecksFailed(int failed, int total, String detail) {
    return 'Tidak dapat memeriksa $failed dari $total aplikasi. $detail';
  }

  @override
  String get installAvailability => 'Cara lain untuk menginstal';

  @override
  String get httpTimeoutTitle => 'Waktu tunggu permintaan habis';

  @override
  String get httpTimeoutBody =>
      'Berapa lama menunggu sumber untuk menjawab. Coba 60 detik pada koneksi lambat.';

  @override
  String get httpTimeoutUnit => 'd';

  @override
  String get httpTimeoutInvalid => 'Setidaknya 1';

  @override
  String httpTimeoutSeconds(int seconds) {
    return '$seconds d';
  }

  @override
  String get sourcesAccess => 'Izin & perangkat';

  @override
  String get webdavSaveFailed => 'Tidak dapat menyimpan pengaturan WebDAV.';

  @override
  String get webSignInUnreachable =>
      'Tidak dapat menghubungi server. Periksa apakah server berjalan dan coba lagi.';

  @override
  String get autogenPasteUrlBody =>
      'Isi formulir dari tautan GitHub atau GitLab';

  @override
  String get addPackageUnknownBody =>
      'Periksa tautan, atau tambahkan aplikasi dengan cara lain di bawah.';

  @override
  String get settingsNetworkTls => 'Server, jaringan & TLS';

  @override
  String get settingsNetworkTlsBody =>
      'Urutan kepercayaan sertifikat, sertifikat CA kustom, dan server RPC lokal';

  @override
  String get networkTlsTitle => 'Server, jaringan & TLS';

  @override
  String get tlsSectionTitle => 'TLS & sertifikat';

  @override
  String get tlsPriorityTitle => 'Urutan kepercayaan sertifikat';

  @override
  String get tlsPriorityBody =>
      'Pilih apakah ingin mempercayai sertifikat sistem operasi (termasuk CA pribadi) atau sertifikat root bawaan terlebih dahulu.';

  @override
  String get tlsPrioritySystem => 'Sistem terlebih dahulu';

  @override
  String get tlsPriorityBuiltin => 'Bawaan terlebih dahulu';

  @override
  String get tlsExtraCaTitle => 'Sertifikat CA kustom';

  @override
  String get tlsExtraCaBody =>
      'Tambahkan jalur file sertifikat PEM atau DER yang dipercaya untuk permintaan HTTPS.';

  @override
  String get tlsExtraCaEmpty =>
      'Tidak ada sertifikat CA kustom yang dikonfigurasi.';

  @override
  String get tlsExtraCaAdd => 'Tambahkan jalur sertifikat';

  @override
  String get tlsExtraCaAddTitle => 'Tambahkan sertifikat CA kustom';

  @override
  String get tlsExtraCaPathLabel => 'Jalur file sertifikat';

  @override
  String get tlsExtraCaPathHint => 'misalnya /etc/ssl/certs/my-ca.pem';

  @override
  String get tlsExtraCaPathInvalid =>
      'Masukkan jalur file sertifikat yang valid.';

  @override
  String get tlsSaveAction => 'Simpan pengaturan TLS';

  @override
  String get tlsSaved => 'Pengaturan TLS disimpan.';

  @override
  String get serverSectionTitle => 'Server RPC lokal';

  @override
  String get serverUnavailableNote =>
      'Kontrol server RPC lokal hanya tersedia saat dijalankan pada instance getter lokal.';

  @override
  String serverStatusRunning(String address) {
    return 'Sedang berjalan di $address';
  }

  @override
  String get serverStatusStopped => 'Berhenti';

  @override
  String get serverStartAction => 'Mulai';

  @override
  String get serverStopAction => 'Berhenti';

  @override
  String get serverExposeTitle => 'Tampilkan di jaringan lokal';

  @override
  String get serverExposeBody =>
      'Dengarkan di semua antarmuka jaringan (0.0.0.0) bukan hanya localhost.';

  @override
  String get serverAdvancedToggle => 'Alamat & token lanjutan';

  @override
  String get serverBindLabel => 'Alamat bind (opsional)';

  @override
  String get serverBindHint => '127.0.0.1:7420 atau 0.0.0.0:7420';

  @override
  String get serverBindInvalid =>
      'Masukkan alamat host:port yang valid (misalnya 127.0.0.1:7420 atau [::1]:7420).';

  @override
  String get serverTokenLabel => 'Token autentikasi bersama (opsional)';

  @override
  String get serverTokenHint => 'Kosongkan untuk mempertahankan token saat ini';

  @override
  String get serverTokenConfigured =>
      'Token autentikasi bersama telah dikonfigurasi.';

  @override
  String get serverTokenClear => 'Hapus token';

  @override
  String get serverAllowlistTitle => 'Batasi berdasarkan daftar izin IP';

  @override
  String get serverAllowlistBody =>
      'Hanya terima koneksi RPC dari alamat IP atau rentang CIDR yang terdaftar.';

  @override
  String get serverAllowlistEmpty => 'Belum ada IP yang diizinkan.';

  @override
  String get serverAllowlistAdd => 'Tambah IP atau subnet';

  @override
  String get serverAllowlistAddTitle => 'Tambah IP atau CIDR yang diizinkan';

  @override
  String get serverAllowlistInputLabel => 'Alamat IP atau CIDR';

  @override
  String get serverAllowlistInputHint => '192.168.1.0/24 atau 10.0.0.5';

  @override
  String get serverAllowlistInvalid =>
      'Masukkan alamat IPv4/IPv6 yang valid atau rentang CIDR.';

  @override
  String get serverSaveAction => 'Simpan pengaturan server';

  @override
  String get serverSaved => 'Pengaturan server disimpan.';

  @override
  String get serverSavedRestartNote =>
      'Pengaturan server disimpan. Mulai ulang server untuk menerapkan perubahan.';

  @override
  String get backupConfirmPreferences =>
      'Termasuk preferensi aplikasi (tema, bahasa, batas waktu). Kata sandi dan token tidak pernah disertakan.';

  @override
  String get backupReplaceModeTitle => 'Ganti konfigurasi yang ada';

  @override
  String get backupReplaceModeBody =>
      'Menghapus file konfigurasi lokal yang tidak ada di cadangan ini. Biarkan mati untuk menggabungkan dengan aman.';

  @override
  String get backupReplaceConfirmTitle => 'Ganti konfigurasi yang ada?';

  @override
  String get backupReplaceConfirmBody =>
      'Ini akan menghapus file konfigurasi lokal yang tidak ada di cadangan. Kata sandi dan token tidak terpengaruh. Lanjutkan?';

  @override
  String get backupReplaceConfirmAction => 'Ganti dan pulihkan';

  @override
  String backupRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dihapus $count file ekstra.',
      one: 'Menghapus 1 file ekstra.',
    );
    return '$_temp0';
  }

  @override
  String get backupPreferencesRestored => 'Preferensi aplikasi dipulihkan.';

  @override
  String get webdavDesktopPasswordNote =>
      'Di desktop, kata sandi WebDAV disimpan di memori untuk sesi ini dan tidak pernah disertakan dalam cadangan.';

  @override
  String get backupConfirmOtherPermission => 'Izin lainnya';

  @override
  String get readyToInstall => 'Siap untuk dipasang';

  @override
  String get abiMismatchTitle => 'Arsitektur paket salah';

  @override
  String abiMismatchAndroid(String abi, String abis) {
    return 'Paket UpgradeAll ini tidak mengandung pustaka getter untuk arsitektur perangkat ini. Arsitektur perangkat: $abi (didukung: $abis). Unduh APK UpgradeAll untuk $abi, atau APK universal.';
  }

  @override
  String abiMismatchLinux(String arch) {
    return 'Paket UpgradeAll ini tidak cocok dengan arsitektur perangkat ini, sehingga getter tidak dapat dijalankan. Arsitektur perangkat: $arch. Unduh UpgradeAll-$arch.AppImage.';
  }

  @override
  String get discoverAppsAction => 'Temukan aplikasi';

  @override
  String get sourcesManagementTooltip => 'Kelola sumber';

  @override
  String get libraryLastCheckedJustNow => 'Terakhir diperiksa: baru saja';

  @override
  String libraryLastCheckedMinutes(int minutes) {
    return 'Terakhir diperiksa: $minutes mnt lalu';
  }

  @override
  String libraryLastCheckedHours(int hours) {
    return 'Terakhir diperiksa: $hours jam lalu';
  }

  @override
  String get libraryLastCheckedNotYet => 'Belum diperiksa';

  @override
  String libraryInProgressHeader(int count) {
    return 'Berlangsung - $count';
  }

  @override
  String libraryUpdatesAvailableBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pembaruan tersedia',
      one: '1 pembaruan tersedia',
    );
    return '$_temp0';
  }

  @override
  String libraryUpToDateHeader(int count) {
    return 'Terbaru - $count';
  }

  @override
  String libraryAllAppsHeader(int count) {
    return 'Aplikasi - $count';
  }

  @override
  String libraryRecentTasksHeader(int count) {
    return 'Tugas terbaru - $count';
  }

  @override
  String get librarySortName => 'Urutkan: Nama';

  @override
  String get librarySortStatus => 'Urutkan: Status';

  @override
  String get librarySortSource => 'Urutkan: Sumber';

  @override
  String get discoverSearchOrPasteHint =>
      'Cari aplikasi atau tempel URL GitHub / GitLab / F-Droid';

  @override
  String get discoverDirectAddTitle =>
      'Tambahkan dari URL atau ID yang ditempel';

  @override
  String get discoverDirectAddAction => 'Tambahkan sekarang';

  @override
  String get discoverScanInstalledApps => 'Pindai aplikasi terpasang';

  @override
  String get discoverStarredTitle => 'Repositori berbintang';

  @override
  String get discoverStarredEmpty =>
      'Tidak ada repositori berbintang ditemukan.';

  @override
  String get discoverStarredLoadMore => 'Muat lebih banyak';

  @override
  String get discoverStarredAdded => 'Ditambahkan';

  @override
  String get discoverStarredAdd => 'Tambah';

  @override
  String discoverBindPatTitle(String provider) {
    return 'Hubungkan akun $provider (PAT)';
  }

  @override
  String get discoverBindPatBody =>
      'Hubungkan Personal Access Token baca-saja untuk menjelajahi repositori berbintang dan menaikkan batas API.';

  @override
  String discoverBindPatRejectedBody(String provider) {
    return 'Token tersimpan ditolak oleh $provider. Hubungkan PAT baca-saja baru untuk melanjutkan.';
  }

  @override
  String get discoverBindPatButton => 'Hubungkan PAT';

  @override
  String get discoverChangePatButton => 'Perbarui PAT';

  @override
  String discoverCreatePatLink(String provider) {
    return 'Buat token baca-saja di $provider';
  }

  @override
  String get discoverPatFieldLabel => 'Token Akses Pribadi (PAT)';

  @override
  String get discoverGitlabHostLabel => 'Host GitLab (opsional)';

  @override
  String get discoverGitlabHostHint => 'https://gitlab.com';

  @override
  String discoverPatSaved(String provider) {
    return 'Token $provider tersimpan';
  }

  @override
  String get tokenScopesCheckButton => 'Periksa izin';

  @override
  String tokenScopesDialogTitle(String provider) {
    return 'Izin token $provider';
  }

  @override
  String get tokenScopesInfoTooltip => 'Tampilkan ID cakupan mentah';

  @override
  String get tokenScopesRawIdsHeader => 'ID cakupan mentah';

  @override
  String get tokenScopesAccountLabel => 'Akun';

  @override
  String get tokenScopesTokenNameLabel => 'Nama token';

  @override
  String get tokenScopesTokenKindLabel => 'Jenis token';

  @override
  String get tokenScopesKindFineGrained => 'PAT terperinci';

  @override
  String get tokenScopesKindClassic => 'PAT klasik';

  @override
  String get tokenScopesKindGitlab => 'PAT GitLab';

  @override
  String get tokenScopesRateLimitLabel => 'Batas API';

  @override
  String tokenScopesRateLimitValue(int remaining, int limit) {
    return 'Tersisa $remaining / $limit';
  }

  @override
  String get tokenScopesExpiresLabel => 'Kedaluwarsa';

  @override
  String get tokenScopesStatusLabel => 'Status';

  @override
  String get tokenScopesStatusActive => 'Aktif';

  @override
  String get tokenScopesStatusRevoked => 'Dicabut';

  @override
  String get tokenScopesStatusInactive => 'Tidak aktif';

  @override
  String get tokenScopesPermissionsHeader => 'Izin';

  @override
  String get tokenScopesStarredAccessGranted =>
      'Baca repositori berbintang (terverifikasi)';

  @override
  String get tokenScopesStarredAccessDenied =>
      'Akses repositori berbintang tidak diberikan';

  @override
  String get tokenScopesNoRawIds =>
      'Tidak ada header OAuth Scope eksplisit (token terperinci)';

  @override
  String get scopeDescReadApi => 'Akses API baca-saja';

  @override
  String get scopeDescApi => 'Akses API penuh baca/tulis';

  @override
  String get scopeDescReadUser => 'Baca profil pengguna';

  @override
  String get scopeDescReadRepository => 'Baca isi repositori';

  @override
  String get scopeDescReadRegistry => 'Baca registri kontainer';

  @override
  String get scopeDescRepo => 'Kontrol penuh atas repositori publik dan privat';

  @override
  String get scopeDescPublicRepo => 'Akses repositori publik';

  @override
  String get scopeDescReadOrg => 'Baca info organisasi';

  @override
  String get scopeDescReadPackages => 'Baca paket';

  @override
  String get scopeDescStarringRead => 'Baca repositori berbintang';

  @override
  String get scopeDescPublicReadOnly => 'Akses baca-saja ke repositori publik';

  @override
  String get scopeDescOther => 'Izin lainnya';

  @override
  String get sourceGroupAppStores => 'Toko aplikasi';

  @override
  String get sourceGroupCodeHosting => 'Hosting kode';

  @override
  String get copiedToClipboard => 'Disalin ke papan klip';

  @override
  String get checkUpdates => 'Periksa pembaruan';

  @override
  String get taskInstallOpenSettings => 'Buka pengaturan';

  @override
  String get libraryEmptyTitle => 'Belum ada aplikasi yang dilacak';

  @override
  String get unsavedChangesTitle => 'Perubahan belum disimpan';

  @override
  String get unsavedChangesBody =>
      'Ingin menyimpan perubahan Anda sebelum keluar?';

  @override
  String get unsavedChangesSaveAndLeave => 'Simpan & keluar';

  @override
  String get unsavedChangesDiscardAndLeave => 'Buang & keluar';

  @override
  String get unsavedChangesKeepEditing => 'Lanjut mengedit';

  @override
  String get sectionUnusedDependencies => 'Unused dependencies';

  @override
  String unusedDependenciesCount(int count) {
    return 'Unused dependencies ($count)';
  }

  @override
  String get unusedDependencySubtitle =>
      'Tidak lagi diperlukan oleh aplikasi mana pun';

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
    return 'Tindakan ini akan menghapus $count dependensi tidak terpakai yang tidak lagi diperlukan oleh aplikasi terinstal.';
  }

  @override
  String uninstallDependencyDone(String name) {
    return 'Uninstalled $name';
  }

  @override
  String uninstallAllDone(int count) {
    return '$count dependensi tidak terpakai telah dihapus';
  }

  @override
  String keepDependencyDone(String name) {
    return '$name dipertahankan sebagai terinstal secara manual';
  }

  @override
  String get detailDependencies => 'Dependencies';

  @override
  String get detailRequiredBy => 'Required by';

  @override
  String get autoInstalledDependencyBadge =>
      'Terinstal otomatis sebagai dependensi';

  @override
  String get keepAsManualAction =>
      'Pertahankan sebagai terinstal secara manual';

  @override
  String get dependencyMissing => 'Not installed';

  @override
  String get dependencyConflictTitle => 'Version dependency conflict';

  @override
  String get telegramSourceTitle => 'Sumber Saluran Telegram';

  @override
  String get telegramSourceSubtitle =>
      'Subscribe to public or joined private Telegram channels as software sources.';

  @override
  String get telegramModeMtprotoRecommended => 'Mode MTProto (Disarankan)';

  @override
  String get telegramModeAnonymousPublic => 'Mode publik anonim';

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
  String get telegramSignOutButton => 'Keluar';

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
    return 'Sumber untuk $platform ($count)';
  }

  @override
  String get sourcesAllPlatforms => 'Sumber perangkat lunak';

  @override
  String get sourcesOtherPlatformRepositories =>
      'Repositori untuk platform lain';

  @override
  String get discoverPlatformFilter => 'Filter menurut platform';

  @override
  String get discoverAllPlatforms => 'Semua platform';

  @override
  String get syspkgTitle => 'Pengelola paket sistem';

  @override
  String get syspkgDescription =>
      'Membaca perangkat lunak terinstal langsung dari basis data paket lokal dan memeriksa pembaruan tanpa hak administrator.';

  @override
  String get syspkgAllPlatforms => 'Semua platform';

  @override
  String get syspkgDetected => 'Terdeteksi';

  @override
  String get syspkgNotDetected => 'Tidak terdeteksi';

  @override
  String get syspkgCheckUpdates => 'Periksa pembaruan';

  @override
  String get syspkgSearch => 'Cari paket terinstal';

  @override
  String get syspkgUpdatesOnly => 'Hanya pembaruan';

  @override
  String get syspkgNoManagers =>
      'Tidak ada pengelola paket yang terdeteksi di perangkat ini.';

  @override
  String get syspkgEmpty => 'Tidak ada paket yang cocok.';

  @override
  String get syspkgInstall => 'Instal';

  @override
  String get syspkgUpgrade => 'Perbarui';

  @override
  String get syspkgPackageName => 'Nama paket';

  @override
  String get syspkgScopeUser => 'Pengguna saat ini';

  @override
  String get syspkgScopeSystem => 'Seluruh sistem';

  @override
  String get syspkgPermissionNotice =>
      'Operasi dimulai tanpa hak administrator. Jika izin ditolak, sistem akan meminta otorisasi.';

  @override
  String syspkgInstallPackage(String package) {
    return 'Instal $package';
  }

  @override
  String syspkgUpgradePackage(String package) {
    return 'Perbarui $package';
  }

  @override
  String syspkgSuccess(String package) {
    return 'Operasi untuk $package selesai.';
  }

  @override
  String syspkgSuccessElevated(String package, String method) {
    return 'Operasi untuk $package selesai dengan otorisasi melalui $method.';
  }

  @override
  String syspkgFailed(String package) {
    return 'Operasi untuk $package gagal.';
  }

  @override
  String syspkgVersionUpdate(String current, String latest) {
    return '$current → $latest';
  }

  @override
  String syspkgInstalledVersion(String current) {
    return 'Terinstal: $current';
  }

  @override
  String get syspkgFreeBsdPorts => 'Ports FreeBSD';

  @override
  String get platformFreeBsd => 'FreeBSD';

  @override
  String get remoteHostsTitle => 'Host jarak jauh';

  @override
  String get remoteHostsSubtitle =>
      'Jalankan pemeriksaan pembaruan, dependensi, unduhan, dan pemasangan di mesin lain melalui SSH';

  @override
  String get remoteHostAdd => 'Tambah host jarak jauh';

  @override
  String get remoteHostEdit => 'Edit host jarak jauh';

  @override
  String get remoteHostDelete => 'Hapus host jarak jauh';

  @override
  String get remoteHostsEmpty => 'Belum ada host jarak jauh';

  @override
  String get remoteHostLabel => 'Nama';

  @override
  String get remoteHostAddress => 'Host';

  @override
  String get remoteHostPort => 'Port';

  @override
  String get remoteHostUser => 'Nama pengguna';

  @override
  String get remoteHostCredential => 'Kunci SSH';

  @override
  String get remoteHostCredentialDefault => 'Kunci SSH dan agen bawaan';

  @override
  String get remoteShellCommand => 'Perintah shell jarak jauh khusus';

  @override
  String get remoteShellCommandHint =>
      'Opsional. Perintah apa pun yang menjalankan sesuatu di host jarak jauh, misalnya: tailscale ssh user@host';

  @override
  String get remoteHostCacheDir => 'Direktori cache jarak jauh';

  @override
  String get remoteHostCacheDirHint =>
      'Opsional. Kosongkan untuk memakai direktori cache sistem jarak jauh';

  @override
  String get remoteHostDataDir => 'Direktori data getter jarak jauh';

  @override
  String get remoteOperation => 'Operasi';

  @override
  String get remoteOpCheck => 'Periksa pembaruan';

  @override
  String get remoteOpDeps => 'Lihat dependensi';

  @override
  String get remoteOpDepclean => 'Bersihkan dependensi yang tidak terpakai';

  @override
  String get remoteOpDownload => 'Unduh';

  @override
  String get remoteOpInstall => 'Pasang atau tingkatkan';

  @override
  String get remotePackageId => 'ID paket';

  @override
  String get remoteCustomArgs => 'Argumen getter khusus';

  @override
  String get remoteCustomArgsHint =>
      'Opsional. Menggantikan operasi, misalnya: app check category/package';

  @override
  String get remoteEphemeral =>
      'Hapus getter sementara dari host jarak jauh setelah selesai';

  @override
  String get remoteRun => 'Jalankan di host jarak jauh';

  @override
  String get remoteResult => 'Hasil';

  @override
  String get remoteSave => 'Simpan';

  @override
  String get remoteCancel => 'Batal';

  @override
  String get diagDownloadIntegrityFailed =>
      'File yang diunduh gagal verifikasi integritas dan telah dihapus. Silakan coba unduh lagi.';

  @override
  String get appimageTitle => 'AppImage';

  @override
  String get appimageDescription =>
      'Pantau berkas AppImage di komputer ini, lihat versinya, dan perbarui dengan mengganti berkasnya. Tidak perlu hak administrator.';

  @override
  String get appimageAdd => 'Tambah AppImage…';

  @override
  String get appimageFileTypeLabel => 'Berkas AppImage';

  @override
  String get appimageScan => 'Pindai lagi';

  @override
  String get appimageFound => 'Ditemukan di komputer ini';

  @override
  String appimageScannedFolders(String dirs) {
    return 'Folder yang dipindai: $dirs';
  }

  @override
  String get appimageNoFound =>
      'Tidak ada berkas AppImage baru di folder ini. Gunakan “Tambah AppImage…” untuk memilih berkas di mana saja.';

  @override
  String get appimageAddFound => 'Tambah';

  @override
  String get appimageTracked => 'AppImage yang dipantau';

  @override
  String get appimageEmpty => 'Belum ada AppImage yang dipantau.';

  @override
  String appimageVersion(String version) {
    return 'Versi: $version';
  }

  @override
  String get appimageUnknownVersion => 'Tidak diketahui';

  @override
  String appimageAdded(String name) {
    return '$name ditambahkan.';
  }

  @override
  String get appimageBindSource => 'Pilih sumber';

  @override
  String appimageBoundTo(String source) {
    return 'Sumber: $source';
  }

  @override
  String get appimageUnbound => 'Belum ada sumber yang dipilih';

  @override
  String get appimageSuggested =>
      'Diisi dari informasi pembaruan yang tersimpan di AppImage ini.';

  @override
  String get appimageSourceKind => 'Jenis sumber';

  @override
  String get appimageKindGitea => 'Codeberg / Gitea / Forgejo';

  @override
  String get appimageKindPackage => 'Paket di sumber yang ditambahkan';

  @override
  String get appimageKindUrl => 'Tautan unduhan langsung';

  @override
  String get appimageOwner => 'Pemilik';

  @override
  String get appimageRepo => 'Repositori';

  @override
  String get appimageApiBaseUrl => 'URL dasar API (opsional)';

  @override
  String get appimagePackageId => 'ID paket';

  @override
  String get appimageRepositoryId => 'ID sumber (opsional)';

  @override
  String get appimageUrl => 'Tautan unduhan .AppImage';

  @override
  String get appimageInclude =>
      'Filter nama berkas (ekspresi reguler, opsional)';

  @override
  String get appimageSave => 'Simpan';

  @override
  String get appimageCancel => 'Batal';

  @override
  String get appimageUnbind => 'Hapus sumber';

  @override
  String get appimageCheck => 'Periksa pembaruan';

  @override
  String get appimageCheckAll => 'Periksa semua pembaruan';

  @override
  String get appimageUpdate => 'Perbarui';

  @override
  String get appimageRemove => 'Berhenti memantau';

  @override
  String appimageUpdateAvailable(String version) {
    return 'Pembaruan tersedia: $version';
  }

  @override
  String get appimageUpToDate => 'Sudah terbaru';

  @override
  String appimageUpdated(String version) {
    return 'Diperbarui ke $version.';
  }

  @override
  String get appimageNoMatchingAsset =>
      'Sumber tidak memiliki .AppImage untuk arsitektur ini.';

  @override
  String get appimageNotWritable =>
      'Folder berkas ini tidak dapat ditulis, jadi berkas tidak diganti.';

  @override
  String get appImageInstallTitle => 'Instal UpgradeAll?';

  @override
  String get appImageInstallBody =>
      'Anda menjalankan UpgradeAll langsung dari berkas yang diunduh. Instal untuk akun pengguna Anda? Berkas akan disalin ke folder aplikasi pribadi Anda dan ditambahkan ke menu aplikasi, lalu dapat memperbarui dirinya sendiri. Berkas asli tetap di tempatnya.';

  @override
  String get appImageInstallAction => 'Instal';

  @override
  String get appImageInstallNotNow => 'Jangan sekarang';

  @override
  String get appImageInstallDontAskAgain => 'Jangan tanya lagi';

  @override
  String get appImageInstalledTitle => 'UpgradeAll sudah terinstal';

  @override
  String get appImageInstalledBody =>
      'UpgradeAll telah disalin ke folder aplikasi pribadi Anda dan ditambahkan ke menu aplikasi. Buka salinan yang terinstal sekarang?';

  @override
  String get appImageInstalledLaunch => 'Buka salinan terinstal';

  @override
  String get appImageInstalledLater => 'Jangan sekarang';

  @override
  String appImageInstallFailed(String error) {
    return 'Tidak dapat menginstal UpgradeAll: $error';
  }

  @override
  String get appImageUninstall => 'Hapus salinan terinstal';

  @override
  String get appImageUninstallSubtitle =>
      'Menghapus AppImage yang terinstal, entri menu aplikasi, dan ikonnya';

  @override
  String get appImageUninstallBody =>
      'Ini menghapus AppImage yang terinstal, entri menu aplikasi, dan ikonnya. Berkas yang awalnya Anda unduh tidak dihapus.';

  @override
  String get appImageUninstallAction => 'Hapus';

  @override
  String get appImageUninstalled =>
      'Salinan UpgradeAll yang terinstal telah dihapus';

  @override
  String get appImageUpdatedRestart =>
      'UpgradeAll telah diperbarui. Mulai ulang untuk menggunakan versi baru.';

  @override
  String get appImageUpdateNotWritable =>
      'Versi baru UpgradeAll tersedia, tetapi folder tempatnya berada tidak dapat ditulisi, jadi tidak diganti.';

  @override
  String get appImageUpdateVerificationFailed =>
      'Pembaruan UpgradeAll yang diunduh gagal diverifikasi dan tidak dipasang.';

  @override
  String get syspkgRefreshMetadata => 'Segarkan sumber';

  @override
  String syspkgRefreshConfirmTitle(String manager) {
    return 'Segarkan $manager';
  }

  @override
  String syspkgRefreshSuccess(String manager) {
    return 'Metadata untuk $manager telah disegarkan.';
  }

  @override
  String syspkgRefreshSuccessElevated(String manager, String method) {
    return 'Metadata untuk $manager telah disegarkan dengan otorisasi melalui $method.';
  }

  @override
  String syspkgRefreshFailed(String manager) {
    return 'Gagal menyegarkan metadata untuk $manager.';
  }

  @override
  String get syspkgScopeInstalled => 'Terpasang';

  @override
  String get syspkgScopeAll => 'Semua tersedia';

  @override
  String get syspkgSearchAll => 'Cari semua paket yang tersedia';

  @override
  String get syspkgSearchAllPrompt =>
      'Masukkan kata kunci untuk mencari semua paket yang tersedia.';

  @override
  String get syspkgInstalledBadge => 'Terpasang';

  @override
  String get settingsGetterDaemon => 'Layanan latar belakang getter';

  @override
  String get getterDaemonAutoStart => 'Mulai getter secara otomatis';

  @override
  String get getterDaemonAutoStartBody =>
      'Memulai layanan latar belakang getter secara otomatis saat tidak berjalan. Ini adalah setelan daemon.auto_start milik getter sendiri.';

  @override
  String get webuiPort => 'Port UI Web';

  @override
  String get webuiPortBody =>
      'Port yang digunakan peluncur UI Web UpgradeAll. Default: 6262.';

  @override
  String get webuiPortInvalid => 'Masukkan port dari 1 hingga 65535.';

  @override
  String get webuiPortUseDefault => 'Gunakan default';

  @override
  String get getterDaemonNotRunning =>
      'Layanan latar belakang getter tidak berjalan';

  @override
  String get getterDaemonNotRunningBody =>
      'Mulai otomatis dimatikan, dan tidak ada daemon getter yang berjalan.';

  @override
  String get getterDaemonStartOnce => 'Mulai sekali';

  @override
  String get getterDaemonStartHint =>
      'Anda juga dapat menjalankan getter daemon sendiri, atau membiarkan pengelola layanan seperti systemd atau launchd tetap menjalankannya.';

  @override
  String getterDaemonStartFailed(String error) {
    return 'Tidak dapat memulai layanan latar belakang getter: $error';
  }

  @override
  String get uninstallSelf => 'Copot pemasangan UpgradeAll';

  @override
  String get uninstallSelfSubtitle => 'Menghapus UpgradeAll dari perangkat ini';

  @override
  String get uninstallSelfTitle => 'Copot pemasangan UpgradeAll?';

  @override
  String get uninstallSelfBody =>
      'UpgradeAll akan dihapus, beserta pintasannya di menu Mulai dan desktop. Data Anda tetap disimpan kecuali Anda memilih untuk menghapusnya.';

  @override
  String get uninstallSelfDeleteData => 'Hapus juga data saya';

  @override
  String get uninstallSelfKeepDataHint =>
      'Pengaturan, aplikasi yang dipantau, dan file yang diunduh';

  @override
  String get uninstallSelfAction => 'Copot pemasangan';

  @override
  String uninstallSelfFailed(String error) {
    return 'Tidak dapat mencopot pemasangan UpgradeAll: $error';
  }

  @override
  String get windowsInstallTitle => 'Pasang UpgradeAll?';

  @override
  String get windowsInstallBody =>
      'Anda menjalankan UpgradeAll dari luar lokasi pemasangannya. Pasang untuk akun pengguna Anda? Aplikasi akan dipasang di folder program pribadi Anda dan ditambahkan ke menu Mulai, lalu dapat memperbarui dirinya sendiri. Tidak perlu hak administrator.';

  @override
  String get windowsInstallAction => 'Pasang';

  @override
  String get windowsInstallNotNow => 'Nanti saja';

  @override
  String get windowsInstallDontAskAgain => 'Jangan tanya lagi';

  @override
  String get windowsInstalling => 'Mengunduh penginstal UpgradeAll…';

  @override
  String windowsInstallFailed(String error) {
    return 'Tidak dapat memasang UpgradeAll: $error';
  }

  @override
  String get windowsUpdatingRestart =>
      'UpgradeAll akan ditutup dan memasang pembaruan. Aplikasi akan terbuka lagi setelah pembaruan selesai.';

  @override
  String get windowsUpdateVerificationFailed =>
      'Pembaruan UpgradeAll yang diunduh gagal diverifikasi dan tidak dipasang.';

  @override
  String get discoverStoreEmpty => 'Belum ada aplikasi di toko ini.';

  @override
  String discoverPatSet(String provider) {
    return 'PAT $provider sudah diatur';
  }

  @override
  String get discoverRemovePatButton => 'Hapus PAT';

  @override
  String get discoverCategoryWindowsApps => 'Aplikasi Windows';

  @override
  String get discoverCategoryMacosApps => 'Aplikasi macOS';

  @override
  String platformPackageEscalatedNotice(String method) {
    return 'Selesai dengan otorisasi administrator sistem ($method).';
  }

  @override
  String get selfInstallManagedExternally =>
      'Dikelola oleh pengelola paket eksternal; pemasangan mandiri dinonaktifkan';

  @override
  String get uninstallSelfLinuxBody =>
      'UpgradeAll beserta entri menu dan ikonnya akan dihapus. Data Anda tetap disimpan kecuali Anda memilih untuk menghapusnya.';

  @override
  String get uninstallSelfMacBody =>
      'UpgradeAll akan dipindahkan ke Tong Sampah. Data Anda tetap disimpan kecuali Anda memilih untuk menghapusnya.';

  @override
  String get uninstallSelfAndroidBody =>
      'Android akan meminta konfirmasi sebelum UpgradeAll dicopot.';

  @override
  String get uninstallSelfAndroidDataNote =>
      'Di layar berikutnya, Anda dapat memilih apakah data UpgradeAll tetap disimpan.';

  @override
  String get clearCache => 'Hapus cache';

  @override
  String clearCacheSubtitle(String size) {
    return 'Ukuran cache: $size';
  }

  @override
  String get clearCacheSubtitleUnknown =>
      'Mengosongkan ruang yang dipakai file sementara';

  @override
  String clearCacheDone(String size) {
    return 'Cache dihapus. Ukuran cache: $size';
  }

  @override
  String clearCacheFailed(String error) {
    return 'Tidak dapat menghapus cache: $error';
  }

  @override
  String get settingsTelemetry => 'Diagnostik & laporan kerusakan';

  @override
  String get settingsTelemetryBody =>
      'Kirim data penggunaan, data performa, dan laporan kerusakan untuk membantu meningkatkan UpgradeAll';

  @override
  String get settingsTelemetrySaveFailed =>
      'Tidak dapat mengubah pengaturan diagnostik dan laporan kerusakan';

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
