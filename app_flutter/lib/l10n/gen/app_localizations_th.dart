// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get appTitle => 'UpgradeAll';

  @override
  String get navUpdates => 'การอัปเดต';

  @override
  String get navLibrary => 'คลังแอป';

  @override
  String get navTasks => 'งาน';

  @override
  String get navSources => 'แหล่งที่มา';

  @override
  String get settings => 'การตั้งค่า';

  @override
  String get addPackage => 'เพิ่มแอป';

  @override
  String updatesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'มีการอัปเดต $count รายการ',
      one: 'มีการอัปเดต 1 รายการ',
      zero: 'แอปทั้งหมดอัปเดตแล้ว',
    );
    return '$_temp0';
  }

  @override
  String get updateAll => 'อัปเดตทั้งหมด';

  @override
  String updateSelected(int count) {
    return 'อัปเดต ($count)';
  }

  @override
  String get selectPackages => 'เลือกแอป';

  @override
  String get selectAll => 'เลือกทั้งหมด';

  @override
  String get cancelSelection => 'ยกเลิกการเลือก';

  @override
  String selectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ที่เลือก',
      zero: 'เลือกแอป',
    );
    return '$_temp0';
  }

  @override
  String get needsPermissions => 'ต้องการสิทธิ์';

  @override
  String get needsPermissionsBody =>
      'การอัปเดตทั้งหมดข้ามสิ่งเหล่านี้ ตรวจสอบเพื่อรวมสิ่งเหล่านี้';

  @override
  String permissionNew(String names) {
    return 'สิทธิ์ใหม่: $names';
  }

  @override
  String get freeNetworkPermission => 'การเข้าถึงอินเทอร์เน็ตสำหรับสคริปต์แอป';

  @override
  String get autoSelected => 'ถูกเลือกโดยอัตโนมัติโดยอัปเดตทั้งหมด';

  @override
  String get checking => 'กำลังตรวจสอบ...';

  @override
  String get queued => 'อยู่ในคิว';

  @override
  String get downloading => 'กำลังดาวน์โหลด';

  @override
  String get installing => 'กำลังติดตั้ง';

  @override
  String get waitingUser => 'ยืนยันการติดตั้ง';

  @override
  String get done => 'เสร็จแล้ว';

  @override
  String get failed => 'ล้มเหลว';

  @override
  String get cancelled => 'ถูกยกเลิก';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String progressBytes(String current, String total) {
    return '$current / $total';
  }

  @override
  String get checkForUpdates => 'ตรวจสอบการอัปเดต';

  @override
  String get sectionAvailable => 'การอัปเดตที่มีอยู่';

  @override
  String get sectionPinned => 'ปักหมุด';

  @override
  String get sectionAttention => 'ต้องการความสนใจ';

  @override
  String get sectionUpToDate => 'อัปเดตล่าสุด';

  @override
  String summaryNotInstalled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count แพ็กเกจยังไม่ได้ติดตั้ง',
      one: 'แพ็กเกจ 1 รายการยังไม่ได้ติดตั้ง',
    );
    return '$_temp0';
  }

  @override
  String get updateStatusUnknown => 'สถานะไม่ทราบ';

  @override
  String summaryUnknown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count แพ็กเกจที่มีสถานะไม่ทราบ',
      one: 'แพ็กเกจ 1 รายการมีสถานะไม่ทราบ',
    );
    return '$_temp0';
  }

  @override
  String showUpToDate(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'แสดง $count แพ็กเกจที่อัปเดตแล้ว',
      one: 'แสดงแพ็กเกจที่อัปเดตแล้ว 1 รายการ',
    );
    return '$_temp0';
  }

  @override
  String get getterUnavailable => 'ไม่สามารถโหลดรายการแอปของคุณได้';

  @override
  String get startupDiagnostics => 'ปัญหาในการเริ่มต้น';

  @override
  String get setUpInstalledApps => 'ตั้งค่าแอปที่ติดตั้งแล้ว';

  @override
  String get setUpInstalledAppsBody =>
      'เลือกแอปที่ติดตั้งเพื่อให้ UpgradeAll ติดตาม';

  @override
  String get importLegacy => 'นำเข้าจาก UpgradeAll 0.x';

  @override
  String get importLegacyBody =>
      'กู้คืนแอปที่ถูกติดตามและตรวจสอบรายงานการย้ายข้อมูล';

  @override
  String get legacyRecoveryNote =>
      'ฐานข้อมูลและการตั้งค่าก่อนหน้านี้ยังอยู่ในอุปกรณ์นี้. ตรวจสอบสิทธิ์แหล่งข้อมูล ลงชื่อเข้าใช้อีกครั้ง และป้อนรหัสผ่าน WebDAV ของคุณใหม่. การติดตั้งอัตโนมัติและการตั้งค่าการดาวน์โหลดแบบกำหนดเองไม่ได้ถูกย้ายข้อมูล';

  @override
  String get searchPackages => 'ค้นหาแอป';

  @override
  String get filterAll => 'ทั้งหมด';

  @override
  String get filterUpdates => 'การอัปเดต';

  @override
  String get filterPinned => 'ปักหมุด';

  @override
  String get filterNetwork => 'เครือข่าย';

  @override
  String get filterNotInstalled => 'ยังไม่ได้ติดตั้ง';

  @override
  String get platformFilter => 'แพลตฟอร์ม';

  @override
  String get platformOther => 'อื่น ๆ';

  @override
  String get localDevice => 'อุปกรณ์นี้';

  @override
  String get remoteDeviceOffline => 'ออฟไลน์';

  @override
  String get libraryEmpty => 'ไม่มีแอปที่ตรงกัน';

  @override
  String get libraryEmptyBody => 'ลองตัวกรองอื่น หรือเพิ่มแอป';

  @override
  String installedVersionLine(String installed, String latest) {
    return '$installed ติดตั้งแล้ว • $latest พร้อมใช้งาน';
  }

  @override
  String upToDateLine(String installed) {
    return '$installed ติดตั้งแล้ว • เป็นเวอร์ชันล่าสุด';
  }

  @override
  String noCandidatesLine(String installed) {
    return '$installed ติดตั้งแล้ว • ไม่พบเวอร์ชันใหม่';
  }

  @override
  String get notInstalledLine => 'ยังไม่ได้ติดตั้ง';

  @override
  String get versionUnknown => 'ไม่ทราบ';

  @override
  String get statusAvailable => 'มีการอัปเดต';

  @override
  String get statusUpToDate => 'อัปเดตล่าสุด';

  @override
  String get statusNoCandidates => 'ไม่พบเวอร์ชันใหม่';

  @override
  String get statusNotInstalled => 'ยังไม่ได้ติดตั้ง';

  @override
  String pinnedTo(String version) {
    return 'ปักหมุดไว้ $version';
  }

  @override
  String get installedLabel => 'ติดตั้งแล้ว';

  @override
  String get latestLabel => 'ล่าสุด';

  @override
  String get packageIdLabel => 'ชื่อแพ็กเกจแอป';

  @override
  String get detailChangelog => 'มีอะไรใหม่';

  @override
  String get detailVersions => 'เวอร์ชัน';

  @override
  String get detailSources => 'แหล่งที่มา';

  @override
  String get detailDiagnostics => 'สิ่งที่ต้องตรวจสอบ';

  @override
  String get detailSecurity => 'คำแนะนำด้านความปลอดภัย';

  @override
  String get noAdvisories => 'ไม่มีคำแนะนำที่ทราบสำหรับเวอร์ชันที่ติดตั้ง';

  @override
  String get networkAccessRequired => 'จำเป็นต้องเข้าถึงเครือข่าย';

  @override
  String get update => 'อัปเดต';

  @override
  String get checkUpdate => 'ตรวจสอบการอัปเดต';

  @override
  String get pinVersion => 'ปักหมุดเวอร์ชัน';

  @override
  String get unpinVersion => 'ยกเลิกการปักหมุด';

  @override
  String get pinDialogTitle => 'ปักหมุดไปยังเวอร์ชัน';

  @override
  String get pinDialogBody =>
      'UpgradeAll จะไม่แนะนำเวอร์ชันที่ใหม่กว่าที่คุณปักหมุด';

  @override
  String noUpdateTask(String status) {
    return 'ตอนนี้ไม่จำเป็นต้องอัปเดต';
  }

  @override
  String get selectPackage => 'เลือกแอปเพื่อดูรายละเอียด';

  @override
  String get tasksEmpty => 'ไม่มีงาน';

  @override
  String get tasksEmptyBody =>
      'การดาวน์โหลดและติดตั้งที่เริ่มจากการอัปเดตจะแสดงที่นี่';

  @override
  String get tasksUnavailable => 'งานยังไม่พร้อมใช้งานตอนนี้';

  @override
  String get tasksActive => 'กำลังทำงาน';

  @override
  String get tasksFinished => 'เสร็จแล้ว';

  @override
  String get cancel => 'ยกเลิก';

  @override
  String get pause => 'หยุดชั่วคราว';

  @override
  String get resume => 'ดำเนินการต่อ';

  @override
  String get retry => 'ลองใหม่';

  @override
  String get clearFinished => 'ล้างงานที่เสร็จแล้ว';

  @override
  String get sourcesRepositories => 'แหล่งที่มาของแอป';

  @override
  String get sourcesRepositoriesBody =>
      'เมื่อแอปเดียวกันมาจากหลายแหล่ง แหล่งที่อยู่ลำดับสูงกว่าจะถูกใช้ก่อน';

  @override
  String priority(int value) {
    return 'ลำดับความสำคัญ $value';
  }

  @override
  String get sourcesProviders => 'ประเภทแหล่ง';

  @override
  String get sourcesProvidersBody =>
      'ประเภทของเว็บไซต์และบริการที่ UpgradeAll สามารถตรวจสอบการอัปเดตได้';

  @override
  String get sourcesGenerate => 'เพิ่มแอปโดยอัตโนมัติ';

  @override
  String get sourcesGenerateBody =>
      'สแกนแอปที่ติดตั้ง, F-Droid หรือ GitHub และเพิ่มเข้ามา';

  @override
  String get repositoryLocal => 'เพิ่มแล้วบนอุปกรณ์นี้';

  @override
  String get repositoryOfficial => 'แคตตาล็อกแอปอย่างเป็นทางการ';

  @override
  String get repositoryAutogen => 'สร้างจากอุปกรณ์ของคุณ';

  @override
  String get repositoryOther => 'แหล่งอื่น';

  @override
  String get loading => 'กำลังโหลด…';

  @override
  String get errorTitle => 'เกิดข้อผิดพลาดบางอย่าง';

  @override
  String get settingsAppearance => 'ลักษณะการแสดงผล';

  @override
  String get themeMode => 'ธีม';

  @override
  String get themeSystem => 'ตามระบบ';

  @override
  String get themeLight => 'สว่าง';

  @override
  String get themeDark => 'มืด';

  @override
  String get dynamicColor => 'สีแบบไดนามิก';

  @override
  String get dynamicColorBody =>
      'ใช้สีของวอลเปเปอร์ (Material You) เมื่อแพลตฟอร์มให้บริการ';

  @override
  String get language => 'ภาษา';

  @override
  String get languageSystem => 'ตามระบบ';

  @override
  String get settingsUpdates => 'การอัปเดต';

  @override
  String get backgroundChecks => 'การตรวจสอบเบื้องหลัง';

  @override
  String get backgroundChecksBody =>
      'ตรวจสอบแอปที่ติดตามเป็นระยะเพื่อดูการอัปเดต';

  @override
  String get notifyUpdates => 'แจ้งเตือนเกี่ยวกับการอัปเดต';

  @override
  String get settingsData => 'ข้อมูล & การย้ายข้อมูล';

  @override
  String get nodeIdTitle => 'รหัสโหนดของอุปกรณ์นี้';

  @override
  String get nodeIdEdit => 'ดูหรือเปลี่ยน UUID ของอุปกรณ์นี้';

  @override
  String get nodeIdRandom => 'สุ่มรหัสใหม่';

  @override
  String get nodeIdConfirm => 'ยืนยัน';

  @override
  String get nodeIdInvalid => 'ป้อน UUIDv4 ที่ถูกต้องหรือสุ่มรหัสใหม่';

  @override
  String get nodeIdUnavailable =>
      'อ่านรหัสปัจจุบันไม่ได้ เมื่อยืนยันแล้ว รหัสใหม่จะแทนที่รหัสเดิม';

  @override
  String get nodeIdError => 'ดำเนินการกับรหัสโหนดไม่สำเร็จ โปรดลองอีกครั้ง';

  @override
  String get nodeIdSaved => 'บันทึกรหัสโหนดแล้ว';

  @override
  String get backupNodeIdNote =>
      'ข้อมูลสำรองมีรหัสโหนดของอุปกรณ์นี้ด้วย คุณเลือกได้ว่าจะกู้คืนรหัสหรือไม่';

  @override
  String get restoreNodeId => 'กู้คืนรหัสโหนดไหม';

  @override
  String get restoreNodeIdHelp => 'ควรกู้คืนรหัสเมื่อใด';

  @override
  String get restoreNodeIdUse =>
      'กู้คืนรหัสเฉพาะเมื่อเปลี่ยนไปใช้อุปกรณ์ใหม่แทนเครื่องเดิม หรือกู้คืนเครื่องเดิมจากข้อมูลสำรองเท่านั้น';

  @override
  String get nodeIdWarning =>
      'อย่าใช้รหัสเดียวกันบนอุปกรณ์สองเครื่อง เพราะอาจทำให้เกิดปัญหาที่คาดไม่ถึง';

  @override
  String get restoreBackupTitle => 'กู้คืนข้อมูลสำรองไหม';

  @override
  String get restoreBackupAction => 'กู้คืน';

  @override
  String get restoreBackupBody =>
      'ไฟล์การตั้งค่า Getter ที่ตรงกับไฟล์ในข้อมูลสำรองจะถูกเขียนทับ ส่วนไฟล์ที่ไม่มีในข้อมูลสำรองจะยังคงอยู่';

  @override
  String restoreBackupFiles(int count) {
    return '$count ไฟล์';
  }

  @override
  String get logs => 'บันทึก';

  @override
  String get logsEmpty => 'ยังไม่มีบันทึก';

  @override
  String get settingsAbout => 'เกี่ยวกับ';

  @override
  String get aboutBody => 'รักษาให้แอปของคุณเป็นปัจจุบัน เหมือนกับร้านค้าแอป';

  @override
  String get previewBadge => 'ตัวอย่าง';

  @override
  String get addPackageInputLabel => 'ลิงก์หรือชื่อแพ็กเกจแอป';

  @override
  String get addPackageInputHint =>
      'https://github.com/owner/repo · android/app/org.fdroid.fdroid';

  @override
  String addPackageDetected(String provider) {
    return 'แหล่งที่รู้จัก: $provider';
  }

  @override
  String get addPackageUnknown => 'ไม่มีแหล่งข้อมูลใดยอมรับสิ่งนี้';

  @override
  String get addPackageContinue => 'ดำเนินการต่อ';

  @override
  String get addPackageOtherWays => 'วิธีอื่น ๆ ในการเพิ่ม';

  @override
  String get addScanInstalled => 'สแกนแอปที่ติดตั้ง';

  @override
  String get addScanInstalledBody =>
      'เปรียบเทียบแอปบนอุปกรณ์นี้กับ F-Droid และแคตตาล็อกอื่น ๆ';

  @override
  String get addFromGithub => 'จากที่เก็บ GitHub';

  @override
  String get addFromGithubBody => 'ติดตามการอัปเดตของ owner/repo';

  @override
  String get devices => 'อุปกรณ์';

  @override
  String get devicesBody =>
      'การบันทึกที่อยู่จะไม่เชื่อมต่อกับอุปกรณ์ และการลบที่อยู่จะไม่ยกเลิกการจับคู่';

  @override
  String get addDevice => 'เพิ่มอุปกรณ์';

  @override
  String get deviceInventory => 'รายการแอปที่บันทึกไว้';

  @override
  String get deviceInventoryUnknown => 'ยังไม่ได้บันทึกรายการแอปของอุปกรณ์นี้';

  @override
  String get deviceInventoryEmpty => 'รายการที่บันทึกไว้ไม่มีแอป';

  @override
  String get deviceInventoryError => 'อ่านรายการแอปที่บันทึกไว้ไม่ได้';

  @override
  String get deviceInventoryStale => 'สำเนาในเครื่องนี้อาจไม่เป็นปัจจุบัน';

  @override
  String deviceInventoryCaptured(String time, int revision) {
    return 'เก็บข้อมูลเมื่อ $time · ฉบับแก้ไข $revision';
  }

  @override
  String deviceInventoryVersions(String installed, String latest) {
    return 'ติดตั้งแล้ว: $installed · ล่าสุด: $latest';
  }

  @override
  String deviceInventoryEffective(String version) {
    return 'เวอร์ชันที่ติดตั้งซึ่งใช้เปรียบเทียบ: $version';
  }

  @override
  String get deviceUnpair => 'เลิกจับคู่';

  @override
  String get deviceUnpairWarning =>
      'อุปกรณ์นี้จะเพิกถอนสิทธิ์เข้าถึงของอีกอุปกรณ์และเลิกติดตามรายการแอปของอุปกรณ์นั้น ระบบจะลบที่อยู่ที่บันทึกไว้โดยค่าเริ่มต้น';

  @override
  String get deviceUnpairKeepAddresses =>
      'เก็บที่อยู่ไว้เป็นอุปกรณ์ที่รอจับคู่';

  @override
  String get deviceSubscription => 'การติดตามรายการแอป';

  @override
  String get deviceSubscriptionHint =>
      'เลือกติดตามในเครื่องนี้เพื่อขอรายการแอปจากอุปกรณ์ที่จับคู่ไว้ อีกเครื่องต้องอนุญาตให้เข้าถึงแยกต่างหาก เมื่อเลิกติดตาม สำเนาที่มีอยู่ในเครื่องนี้จะยังคงอยู่';

  @override
  String get deviceSubscribed => 'กำลังติดตาม';

  @override
  String get deviceNotSubscribed => 'ไม่ได้ติดตาม';

  @override
  String get deviceSubscribe => 'ติดตาม';

  @override
  String get deviceUnsubscribe => 'เลิกติดตาม';

  @override
  String get deviceSubscriptionError =>
      'ยืนยันสถานะการติดตามไม่ได้ โปรดเปิดการติดตามรายการแอปอีกครั้งเพื่อตรวจสอบสถานะ';

  @override
  String get devicePermissions => 'สิทธิ์ของอุปกรณ์';

  @override
  String get devicePermissionsHint =>
      'เลือกสิ่งที่อุปกรณ์ที่จับคู่ทำได้ในเครื่องนี้ หากต้องการคงการจับคู่ไว้โดยไม่ให้สิทธิ์เข้าถึง ให้ยกเลิกการเลือกทุกข้อ';

  @override
  String get devicePermissionsSaveError =>
      'ยืนยันการเปลี่ยนแปลงไม่ได้ โปรดเปิดสิทธิ์ของอุปกรณ์อีกครั้งเพื่อตรวจสอบการตั้งค่าปัจจุบัน';

  @override
  String get peerReconcileTitle => 'ช่วงเวลาตรวจสอบรายการแอป';

  @override
  String get peerReconcileHint =>
      'ตรวจสอบรายการแอปที่ติดตามบนอุปกรณ์ที่เชื่อมต่ออยู่ การตั้งค่านี้จะไม่เริ่มการเชื่อมต่อ';

  @override
  String get peerReconcileSeconds => 'ช่วงเวลา (วินาที)';

  @override
  String get peerReconcileOff =>
      'ป้อน 0 เพื่อปิดการตรวจสอบตามรอบ ระบบจะยังตรวจสอบเมื่อเชื่อมต่อหรือได้รับแจ้งการเปลี่ยนแปลง';

  @override
  String get peerReconcileInvalid => 'ป้อนจำนวนเต็มตั้งแต่ 0 ถึง 4294967295';

  @override
  String get peerReconcileError =>
      'ยืนยันช่วงเวลาไม่ได้ โปรดเปิดการตั้งค่านี้อีกครั้งเพื่อตรวจสอบค่าที่บันทึกไว้';

  @override
  String get pairingDefaults => 'สิทธิ์เริ่มต้นในการจับคู่';

  @override
  String get pairingSelection => 'ตรวจสอบอุปกรณ์และสิทธิ์';

  @override
  String get pairingDefaultsHint =>
      'เลือกสิทธิ์ที่จะเลือกไว้ล่วงหน้าเมื่อจับคู่อุปกรณ์ใหม่ สิทธิ์เดิมจะไม่เปลี่ยนแปลง';

  @override
  String get pairingSelectionHint =>
      'เปรียบเทียบลายนิ้วมือดิจิทัลทั้งสองค่ากับที่แสดงบนอีกเครื่อง แล้วเลือกสิ่งที่อนุญาตให้อีกเครื่องทำได้ในเครื่องนี้';

  @override
  String get pairingLocalFingerprint => 'เครื่องนี้ · SHA-256';

  @override
  String get pairingPeerFingerprint => 'อีกเครื่อง · SHA-256';

  @override
  String get pairingScan => 'สแกนคิวอาร์โค้ด';

  @override
  String get pairingScanMatch =>
      'ลายนิ้วมือดิจิทัลของอีกเครื่องตรงกัน โปรดตรวจสอบของคุณบนอีกเครื่องด้วย';

  @override
  String get pairingScanMismatch =>
      'รหัสไม่ตรงกับลายนิ้วมือดิจิทัลของอีกเครื่อง หากไม่ตรงกัน อย่าจับคู่';

  @override
  String get pairingScanUnavailable =>
      'ไม่มีผลการสแกน โปรดตรวจสอบด้วยตนเองหรือลองอีกครั้ง';

  @override
  String get pairingVerified =>
      'ฉันตรวจสอบลายนิ้วมือดิจิทัลทั้งสองค่าบนอีกเครื่องแล้ว';

  @override
  String get pairingInventory => 'อ่านรายการแอปในเครื่องนี้';

  @override
  String get pairingCache => 'เก็บข้อมูลที่แชร์ไว้ในแคช';

  @override
  String get pairingForward =>
      'ส่งต่อ (เพื่อความเข้ากันได้เท่านั้น ไม่จำเป็นสำหรับการกำหนดเส้นทาง)';

  @override
  String get pairingControl => 'ขอให้ดำเนินการจากระยะไกล';

  @override
  String get pairingContinue => 'ยืนยันการจับคู่';

  @override
  String get pairingLoadError => 'โหลดสิทธิ์ในการจับคู่ไม่ได้';

  @override
  String get pairingSaveError => 'บันทึกสิทธิ์เริ่มต้นไม่ได้';

  @override
  String get deviceName => 'ชื่ออุปกรณ์';

  @override
  String get deviceAddress => 'ที่อยู่ (host:port)';

  @override
  String get devicePair => 'จับคู่';

  @override
  String get deviceSaveLater => 'บันทึกเฉพาะที่อยู่';

  @override
  String get editDevice => 'แก้ไขอุปกรณ์';

  @override
  String get devicePending => 'ไม่พร้อมใช้งาน · รอจับคู่';

  @override
  String get devicePaired => 'จับคู่แล้ว · ไม่ทราบสถานะการเชื่อมต่อ';

  @override
  String get removeDeviceAddress => 'ลบที่อยู่แต่คงการจับคู่ไว้';

  @override
  String get devicePairError =>
      'ขณะนี้จับคู่ไม่ได้ ยังไม่ได้บันทึกข้อมูลใดๆ หากต้องการเก็บที่อยู่ไว้ ให้เลือก “บันทึกเฉพาะที่อยู่”';

  @override
  String get peerUnreachable =>
      'ติดต่ออุปกรณ์ไม่ได้ ยังไม่ได้บันทึกข้อมูลใดๆ หากต้องการเก็บที่อยู่ไว้ ให้เลือก “บันทึกเฉพาะที่อยู่”';

  @override
  String get deviceIdentityMismatch =>
      'ข้อมูลระบุตัวตนของอุปกรณ์ไม่ตรงกัน โปรดตรวจสอบอุปกรณ์และคีย์ของอุปกรณ์';

  @override
  String get deviceBindingMismatch =>
      'บันทึกการจับคู่ไม่ตรงกัน โปรดตรวจสอบลายนิ้วมือดิจิทัลทั้งสองค่าอีกครั้งบนทั้งสองเครื่อง';

  @override
  String get deviceUnconfirmed =>
      'ยังไม่ได้ยืนยันการจับคู่ โปรดตรวจสอบทั้งสองเครื่องก่อนลองอีกครั้ง';

  @override
  String get deviceInvalid => 'โปรดตรวจสอบชื่อและที่อยู่ของอุปกรณ์ (host:port)';

  @override
  String get deviceLoadError => 'โหลดรายการอุปกรณ์ไม่ได้';

  @override
  String get deviceSaveError => 'บันทึกการเปลี่ยนแปลงการตั้งค่าอุปกรณ์ไม่ได้';

  @override
  String get deviceRpcUrl => 'ที่อยู่ของอุปกรณ์';

  @override
  String get localEndpoint => 'บนอุปกรณ์นี้';

  @override
  String get removeDevice => 'ลบอุปกรณ์';

  @override
  String get add => 'เพิ่ม';

  @override
  String deviceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count อุปกรณ์',
      one: '1 อุปกรณ์',
    );
    return '$_temp0';
  }

  @override
  String get grantAll => 'ให้สิทธิ์ทั้งหมด';

  @override
  String get grantAllPending => 'ให้สิทธิ์ทั้งหมดที่ค้างอยู่';

  @override
  String get authorizeAndUpdate => 'อนุญาตและอัปเดต';

  @override
  String get grantConfirmTitle => 'ให้สิทธิ์เหล่านี้หรือไม่?';

  @override
  String get grantConfirmBody =>
      'ยังไม่ได้ให้สิทธิ์ใด ๆ จนกว่าคุณจะยืนยัน แหล่งข้อมูลในตัวไม่ได้รับการอนุญาตล่วงหน้า';

  @override
  String get permissionGranted => 'ได้รับสิทธิ์แล้ว';

  @override
  String get permissionPending => 'รอดำเนินการ';

  @override
  String revokePermission(String name) {
    return 'เพิกถอน $name';
  }

  @override
  String get grantBuiltinSources => 'ให้สิทธิ์แหล่งข้อมูลในตัว';

  @override
  String get builtinSourcesBody =>
      'GitHub และ F-Droid ต้องการสิทธิ์การอนุญาตเหมือนแหล่งข้อมูลอื่น ๆ พวกเขาไม่ได้รับการอนุมัติก่อน';

  @override
  String get sourceRequestedPermissions => 'สิทธิ์ที่ร้องขอ';

  @override
  String get sourceKindBuiltin => 'ในตัว';

  @override
  String get sourceKindExtra => 'เพิ่มเติม';

  @override
  String get settingsConfiguration => 'การตั้งค่าขั้นสูง & สคริปต์';

  @override
  String get configurationTitle => 'การตั้งค่าขั้นสูง';

  @override
  String get configurationBody =>
      'ช่องทางอัปเดต, การตั้งค่าการดาวน์โหลด, รายการแอป และสคริปต์ที่กำหนดเอง';

  @override
  String get configRpcUnavailableTitle => 'การตั้งค่าไม่พร้อมใช้งาน';

  @override
  String get configRpcUnavailableBody =>
      'เชื่อมต่อกับบริการ UpgradeAll ที่กำลังทำงานเพื่อเปลี่ยนการตั้งค่า, จัดการสคริปต์ หรือซิงค์แหล่งข้อมูล';

  @override
  String get configModeSimple => 'ง่าย';

  @override
  String get configModeAdvanced => 'ขั้นสูง';

  @override
  String get configReadonly => 'อ่านอย่างเดียว';

  @override
  String get configAdvancedCardTitle => 'แก้ไขขั้นสูง';

  @override
  String configAdvancedCardBody(String path) {
    return '$path ถูกปรับแต่งด้วยมือ ดังนั้นการควบคุมแบบง่ายจะถูกซ่อนเพื่อให้การเปลี่ยนแปลงของคุณยังคงอยู่';
  }

  @override
  String get configOpenRawFile => 'เปิดในตัวแก้ไข';

  @override
  String get configOpenFile => 'เปิดไฟล์';

  @override
  String get configConflictBanner =>
      'ไฟล์นี้ถูกเปลี่ยนแปลงจากที่อื่น โหลดใหม่ก่อนบันทึก';

  @override
  String get configReload => 'โหลดใหม่';

  @override
  String get configSave => 'บันทึก';

  @override
  String configSaved(String path) {
    return 'บันทึกแล้ว $path';
  }

  @override
  String get configRawEditorSlice2bNote =>
      'ตัวแก้ไขข้อความธรรมดาที่แจ้งเตือนคุณหากไฟล์ถูกเปลี่ยนจากที่อื่น';

  @override
  String get configValidationErrors => 'พบปัญหา';

  @override
  String get configMakeConfSection => 'การตั้งค่าการอัปเดตทั่วไป';

  @override
  String get configFilesSection => 'ไฟล์การตั้งค่า';

  @override
  String get configAcceptKeywords => 'อัปเดตช่องทาง';

  @override
  String get configFeatures => 'ตัวเลือกเพิ่มเติม';

  @override
  String get configFeatureLocked => 'เปิดใช้งานตลอดเวลา';

  @override
  String get configMakeOpts => 'ดาวน์โหลดและสร้างงานพร้อมกัน';

  @override
  String configMakeOptsOutOfRange(String raw, int max) {
    return 'ค่าปัจจุบัน $raw เกินค่ามากสุดของตัวเลื่อน $max และจะถูกเก็บไว้โดยไม่ถูกแตะต้องจนกว่าคุณจะเปลี่ยนมัน';
  }

  @override
  String configMakeOptsCurrent(String raw) {
    return 'ปัจจุบัน: $raw';
  }

  @override
  String get configMirrors => 'มิเรอร์ดาวน์โหลด';

  @override
  String get configAddMirror => 'เพิ่ม URL มิเรอร์';

  @override
  String get configProxySection => 'พร็อกซี';

  @override
  String get configHttpProxy => 'HTTP พร็อกซี';

  @override
  String get configHttpsProxy => 'HTTPS พร็อกซี';

  @override
  String get configSaveProxy => 'บันทึกพร็อกซี';

  @override
  String get configHooksTitle => 'สคริปต์ที่กำหนดเอง';

  @override
  String get configHooksBody =>
      'สคริปต์ที่ทำงานอัตโนมัติในช่วงเวลาต่าง ๆ เช่น หลังจากซิงค์แหล่งข้อมูลหรือการติดตั้งแอป คุณสามารถเปิดหรือปิดทั้งไฟล์หรือแต่ละขั้นตอนได้';

  @override
  String get configHooksExposedPhases => 'ช่วงเวลาที่สคริปต์สามารถทำงานได้';

  @override
  String get configHooksEmpty => 'ยังไม่มีสคริปต์ที่กำหนดเอง';

  @override
  String get configHooksFileEnabled => 'ไฟล์เปิดใช้งานแล้ว';

  @override
  String get configHooksFileHidden => 'ปิดอยู่';

  @override
  String get configHooksMayAbort => 'สามารถหยุดการทำงานได้';

  @override
  String get configEntriesEmpty => 'ยังไม่มีอะไรที่นี่';

  @override
  String get configAddAtom => 'เพิ่มแอป';

  @override
  String get configAddSet => 'เพิ่มชุด';

  @override
  String get configSetName => 'ชื่อชุด';

  @override
  String get configAtomLabel => 'ชื่อแพ็กเกจแอป (เช่น android/app/org.example)';

  @override
  String get configTags => 'แท็ก';

  @override
  String get configAddTag => 'เพิ่มแท็ก';

  @override
  String get configTagFavorite => 'รายการโปรด';

  @override
  String get configNotes => 'หมายเหตุ';

  @override
  String get configEditNote => 'แก้ไขหมายเหตุ';

  @override
  String get configNoteHint => 'เว้นว่างเพื่อเอาหมายเหตุออก';

  @override
  String configEntryVersion(String version) {
    return 'เวอร์ชัน: $version';
  }

  @override
  String configEntryPinned(String version) {
    return 'ปักหมุด: $version';
  }

  @override
  String get configMaskNotice =>
      'แอปที่ถูกละเว้นจะถูกข้ามเมื่อเช็คการอัปเดต ซึ่งแยกจากการปักหมุดเวอร์ชัน';

  @override
  String get configWorld => 'แอปที่ติดตาม';

  @override
  String get configWorldSets => 'กลุ่มแอป';

  @override
  String get configWorldSetsHint => 'กลุ่มที่ตั้งชื่อของแอปที่ติดตาม';

  @override
  String get configRepoSync => 'ซิงค์แหล่งข้อมูล';

  @override
  String get configRepoSyncRunning => 'กำลังซิงค์แหล่งข้อมูล…';

  @override
  String configRepoSyncDone(int synced, int skipped, int failed) {
    return 'ซิงค์เรียบร้อย $synced · ข้าม $skipped · ล้มเหลว $failed';
  }

  @override
  String get configRepoSyncPartialFailure => 'บางแหล่งข้อมูลซิงค์ไม่สำเร็จ';

  @override
  String get configRepoSyncSynced => 'ซิงค์เรียบร้อย';

  @override
  String get configRepoSyncSkipped => 'ข้าม';

  @override
  String get configRepoSyncFailed => 'ล้มเหลว';

  @override
  String get configRepoSyncChanged => 'เปลี่ยนแปลง';

  @override
  String get configRepoSyncEmpty => 'ไม่มีแหล่งข้อมูลที่ซิงค์';

  @override
  String configLoadFailed(String error) {
    return 'โหลดไม่สำเร็จ: $error';
  }

  @override
  String get configClose => 'ปิด';

  @override
  String get configCancel => 'ยกเลิก';

  @override
  String get configDelete => 'ลบ';

  @override
  String configLine(int line) {
    return 'บรรทัด $line';
  }

  @override
  String configSavedFormatted(String path) {
    return 'บันทึกและจัดรูปแบบ $path';
  }

  @override
  String get configEditorUndo => 'เลิกทำ';

  @override
  String get configEditorRedo => 'ทำซ้ำ';

  @override
  String get configEditorWrap => 'ห่อ';

  @override
  String get configEditorComplete => 'เสร็จ';

  @override
  String get configEditorDocs => 'เอกสาร';

  @override
  String get configEditorCheck => 'ตรวจสอบ';

  @override
  String get configEditorFormatOnSave => 'จัดรูปแบบ (U8)';

  @override
  String get configEditorFormatOnSaveNote =>
      'เมื่อคุณบันทึก ไฟล์จะถูกจัดให้อัตโนมัติ (เยื้อง ประโยค และจบบรรทัดสม่ำเสมอ)';

  @override
  String get configEditorNoDiagnostics => 'ไม่มีปัญหา';

  @override
  String configEditorErrorCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ข้อผิดพลาด',
      one: '1 ข้อผิดพลาด',
    );
    return '$_temp0';
  }

  @override
  String configEditorWarningCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count คำเตือน',
      one: '1 คำเตือน',
    );
    return '$_temp0';
  }

  @override
  String configEditorCursorPos(int line, int column) {
    return 'บรรทัด $line, คอลัมน์ $column';
  }

  @override
  String get configEditorNoCompletions => 'ไม่มีคำแนะนำที่เคอร์เซอร์';

  @override
  String get configEditorNoHover => 'ไม่มีคำอธิบายสำหรับตำแหน่งนี้';

  @override
  String get configEditorHoverType => 'ประเภท';

  @override
  String get configEditorHoverDefault => 'เริ่มต้น';

  @override
  String get configEditorHoverInvariants => 'กฎ';

  @override
  String get configEditorSyntaxLua => 'สคริปต์';

  @override
  String get configEditorSyntaxIni => 'ไฟล์การตั้งค่า';

  @override
  String get configEditorSyntaxDiff => 'การเปลี่ยนแปลง';

  @override
  String get configEditorSyntaxPortage => 'รายชื่อแอป';

  @override
  String get configEditorSyntaxPlain => 'ข้อความธรรมดา';

  @override
  String get pending => 'รออยู่…';

  @override
  String get preparing => 'กำลังเตรียม…';

  @override
  String get verifying => 'กำลังตรวจสอบ…';

  @override
  String get paused => 'หยุดชั่วคราว';

  @override
  String etaRemaining(String eta) {
    return '$eta เหลือ';
  }

  @override
  String get speedStalled => 'รอข้อมูล…';

  @override
  String get setupSectionTitle => 'การตั้งค่าแหล่งข้อมูล';

  @override
  String get setupSectionBody =>
      'ตั้งค่าแหล่งข้อมูลในตัวและของบริษัทอื่น การเข้าสู่ระบบเป็นทางเลือก และรหัสผ่านที่บันทึกจะเก็บไว้ในพื้นที่ปลอดภัยบนอุปกรณ์นี้';

  @override
  String get setupPrivacyNone => 'ไม่มีบัญชี';

  @override
  String get setupPrivacyAnonymous => 'ไม่ระบุชื่อ';

  @override
  String get setupPrivacyAccount => 'บัญชี';

  @override
  String get setupStateReady => 'พร้อม';

  @override
  String get setupStateUnconfigured => 'ต้องการการตั้งค่า';

  @override
  String get setupStateNeedsReauth => 'ต้องเข้าสู่ระบบ';

  @override
  String get setupStateRateLimited => 'จำกัดอัตรา';

  @override
  String get setupStateNeedsRoot => 'ต้องการ root';

  @override
  String get setupStateUnavailable => 'ไม่สามารถใช้งานได้';

  @override
  String get setupStateError => 'ข้อผิดพลาด';

  @override
  String setupRetryAfter(int seconds) {
    return 'ลองใหม่ใน $secondsวินาที';
  }

  @override
  String get setupRecommended => 'แนะนำ';

  @override
  String get setupQuickStart => 'เปิดใช้งานโดยไม่เข้าสู่ระบบ';

  @override
  String get setupConfigure => 'ตั้งค่า';

  @override
  String get setupSwitchMode => 'เปลี่ยนวิธีเข้าสู่ระบบ';

  @override
  String get setupReset => 'รีเซ็ต';

  @override
  String setupResetConfirmTitle(String provider) {
    return 'รีเซ็ต $provider?';
  }

  @override
  String get setupResetConfirmBody =>
      'ล้างรายละเอียดการเข้าสู่ระบบที่บันทึกไว้และรีเซ็ตแหล่งข้อมูลนี้';

  @override
  String setupResetDone(String provider) {
    return '$provider รีเซ็ต';
  }

  @override
  String setupQuickStartDone(String provider) {
    return '$provider พร้อมแล้ว';
  }

  @override
  String get setupThirdPartyBadge => 'ของบริษัทอื่น';

  @override
  String get setupEmpty => 'ไม่สามารถตั้งค่าแหล่งข้อมูลได้ในขณะนี้';

  @override
  String setupLoadFailed(String error) {
    return 'ไม่สามารถโหลดการตั้งค่าแหล่งข้อมูล: $error';
  }

  @override
  String setupStepRunning(String action) {
    return 'กำลังทำงาน $action…';
  }

  @override
  String get setupStepRun => 'เรียกใช้';

  @override
  String get setupFieldRequired => 'จำเป็นต้องกรอกข้อมูลในช่องนี้';

  @override
  String get setupFieldInvalidPattern => 'ค่าที่ป้อนไม่ตรงกับรูปแบบที่ต้องการ';

  @override
  String get setupFieldHelpLink => 'ลิงก์ช่วยเหลือ';

  @override
  String get setupCopy => 'คัดลอก';

  @override
  String get setupCopied => 'คัดลอกแล้ว';

  @override
  String get setupCopyUrl => 'คัดลอก URL';

  @override
  String get setupOpenWebSignIn => 'เปิดการเข้าสู่ระบบ';

  @override
  String get setupWebLoginCancelled =>
      'การเข้าสู่ระบบถูกยกเลิก คุณสามารถลองใหม่ได้ทุกเวลา';

  @override
  String get setupWebLoginUnavailable =>
      'การเข้าสู่ระบบผ่าน WebView ในแอปไม่สามารถใช้บนโฮสต์นี้ได้ คัดลอก URL เพื่อทำให้เสร็จภายนอก จากนั้นดำเนินการต่อ';

  @override
  String get setupDeviceCodeLabel => 'รหัสยืนยัน';

  @override
  String setupDeviceExpiresIn(int seconds) {
    return 'หมดอายุใน $secondsวินาที';
  }

  @override
  String setupDevicePollInterval(int seconds) {
    return 'ตรวจสอบทุก $secondsวินาที';
  }

  @override
  String get setupHostCapabilityOptional => 'ไม่บังคับ';

  @override
  String get setupHostCapabilityCheck => 'ตรวจสอบอุปกรณ์นี้';

  @override
  String get setupHostCapabilityGranted => 'ใช้งานได้บนอุปกรณ์นี้';

  @override
  String get setupHostCapabilityMissing => 'ใช้งานไม่ได้บนอุปกรณ์นี้';

  @override
  String get setupChoiceRequired => 'เลือกตัวเลือกเพื่อดำเนินการต่อ';

  @override
  String get setupRetry => 'ลองใหม่';

  @override
  String setupUseFallback(String mode) {
    return 'เปลี่ยนเป็น $mode';
  }

  @override
  String get setupDone => 'เสร็จแล้ว';

  @override
  String get setupClose => 'ปิด';

  @override
  String get setupPreferences => 'การตั้งค่า';

  @override
  String get setupCapabilities => 'ความสามารถ';

  @override
  String get setupActiveMode => 'วิธีการเข้าสู่ระบบปัจจุบัน';

  @override
  String setupErrorCode(String code) {
    return 'รหัสข้อผิดพลาด: $code';
  }

  @override
  String get setupStoredSecretsNotice =>
      'รหัสผ่านและคีย์การเข้าสู่ระบบจะถูกเก็บไว้ในพื้นที่จัดเก็บที่ปลอดภัยบนอุปกรณ์นี้โดยตรงและจะไม่ถูกเขียนในไฟล์การตั้งค่าธรรมดา';

  @override
  String get setupRefresh => 'รีเฟรช';

  @override
  String get logsEmptyBody =>
      'กิจกรรมจากการตรวจสอบการอัปเดต การดาวน์โหลด และการซิงค์จะแสดงที่นี่';

  @override
  String get logsUnavailable =>
      'บันทึกกิจกรรมไม่สามารถใช้งานได้บนการเชื่อมต่อนี้';

  @override
  String get logsRefresh => 'โหลดบันทึกใหม่';

  @override
  String get logsTail => 'โหลดบันทึกใหม่';

  @override
  String get logsCopy => 'คัดลอกบันทึก';

  @override
  String get logsClear => 'ล้างบันทึก';

  @override
  String get logsClearConfirmTitle => 'ล้างบันทึก?';

  @override
  String get logsClearConfirmBody =>
      'สิ่งนี้จะลบข้อความบันทึกทุกข้อความที่เก็บอยู่ในหน่วยความจำ';

  @override
  String get logsCancel => 'ยกเลิก';

  @override
  String logsCleared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ข้อความบันทึก',
      one: 'ข้อความบันทึก 1 ข้อความ',
    );
    return 'ล้างเรียบร้อยแล้ว $_temp0';
  }

  @override
  String logsCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ข้อความบันทึก',
      one: 'ข้อความบันทึก 1 ข้อความ',
    );
    return 'คัดลอกแล้ว $_temp0';
  }

  @override
  String get logsLevelAll => 'ทั้งหมด';

  @override
  String get logsLevelInfo => 'ข้อมูล & ขึ้นไป';

  @override
  String get logsLevelWarn => 'คำเตือน & ข้อผิดพลาด';

  @override
  String get logsLevelError => 'เฉพาะข้อผิดพลาด';

  @override
  String get logsSearchHint => 'กรองตามเป้าหมาย ข้อความ หรือฟิลด์';

  @override
  String logsStats(int buffered, int capacity) {
    return '$buffered ของ $capacity ที่ถูกเก็บไว้ในบัฟเฟอร์';
  }

  @override
  String logsDropped(int count) {
    return '$count ถูกทิ้งตั้งแต่ครั้งล่าสุด';
  }

  @override
  String get logsLoadFailed => 'ไม่สามารถโหลดบันทึกได้';

  @override
  String get logsRetry => 'ลองใหม่';

  @override
  String get logsNoMatch => 'ไม่มีบันทึกที่ตรงกับตัวกรองปัจจุบัน';

  @override
  String get filterMagisk => 'Magisk';

  @override
  String get magiskTrackedHeader => 'โมดูล Magisk ที่ติดตาม';

  @override
  String get magiskInstalledHeader => 'โมดูลที่ติดตั้งไม่ได้ถูกติดตาม';

  @override
  String get magiskNoTracked => 'ไม่มีโมดูล Magisk ที่ถูกติดตาม';

  @override
  String get magiskRefresh => 'รีเฟรชโมดูลที่ติดตั้ง';

  @override
  String get magiskUnavailableTitle => 'โมดูลที่ติดตั้งไม่สามารถใช้งานได้';

  @override
  String get magiskUnavailableBody =>
      'โมดูล Magisk/KernelSU/APatch ที่ติดตั้งสามารถแสดงรายการได้เฉพาะบนอุปกรณ์ Android ที่รูทด้วยตัวจัดการโมดูล ส่วนโมดูล Magisk ที่ติดตามยังคงแสดงด้านบน';

  @override
  String get magiskInstalledEmpty => 'ไม่มีการติดตั้งโมดูล Magisk';

  @override
  String get magiskAllInstalledTracked => 'โมดูลที่ติดตั้งทั้งหมดถูกติดตามแล้ว';

  @override
  String get magiskInstalledOnDevice => 'ติดตั้งแล้ว';

  @override
  String get magiskEnabled => 'เปิดใช้งาน';

  @override
  String get magiskDisabled => 'ปิดใช้งาน';

  @override
  String get magiskPendingReboot => 'รอดำเนินการรีบูต';

  @override
  String get magiskRemoveMarked => 'ถูกทำเครื่องหมายเพื่อลบ';

  @override
  String get magiskNotTracked => 'ไม่ได้ติดตาม';

  @override
  String get trackingOptionsTitle => 'การตั้งค่าการอัปเดต';

  @override
  String get trackingUnavailable =>
      'การตั้งค่าการอัปเดตไม่สามารถใช้ได้กับการเชื่อต่อนี้';

  @override
  String get trackingLoadFailed => 'ไม่สามารถโหลดการตั้งค่าการอัปเดต';

  @override
  String get trackingNotTracked =>
      'แอปนี้ไม่ได้ถูกติดตาม ดังนั้นจึงไม่มีการตั้งค่าการอัปเดต';

  @override
  String trackingSaveFailed(String error) {
    return 'ไม่สามารถบันทึกได้: $error';
  }

  @override
  String get trackingPinTitle => 'ตั้งค่ารุ่นปัจจุบันด้วยตนเอง';

  @override
  String get trackingPinBody =>
      'หาก UpgradeAll ไม่สามารถอ่านรุ่นที่ติดตั้งของแอปนี้ได้อย่างถูกต้อง ให้ป้อนรุ่นที่คุณมีในขณะนี้ UpgradeAll จะเปรียบเทียบกับรุ่นนั้นเมื่อค้นหาการอัปเดต การกระทำนี้จะไม่หยุดการอัปเดต';

  @override
  String get trackingPinLabel => 'รุ่นปัจจุบัน';

  @override
  String get trackingPinSet => 'บันทึกรุ่น';

  @override
  String get trackingPinClear => 'ใช้รุ่นที่ตรวจพบ';

  @override
  String get trackingPinInvalid => 'ป้อนรุ่นโดยไม่เว้นวรรค';

  @override
  String get trackingEntryMissing => 'ไม่พบตำแหน่งที่แอปนี้ถูกติดตาม';

  @override
  String get trackingBetaTitle => 'รวมรุ่นเบต้า';

  @override
  String get trackingBetaBody => 'เสนอรุ่นเบต้าของแอปนี้เป็นการอัปเดตด้วย';

  @override
  String get trackingPrereleaseTitle => 'รวมรุ่นพรีวิว';

  @override
  String get trackingPrereleaseBody =>
      'ยังมีเวอร์ชันพรีวิว (ก่อนวางจำหน่าย) ของแอปนี้ด้วย เวอร์ชันทดสอบและพรีวิวถูกเลือกแยกต่างหาก';

  @override
  String get trackingMaskTitle => 'ข้ามการอัปเดตสำหรับแอปนี้';

  @override
  String get trackingMaskBody =>
      'หยุดเสนอการอัปเดตสำหรับแอปนี้ คุณสามารถเปิดกลับได้ทุกเมื่อ';

  @override
  String get trackingMaskInherited =>
      'การอัปเดตสำหรับแอปนี้ถูกข้ามเพราะกฎทั่วไป เปลี่ยนได้ในตัวแก้ไขข้อความ';

  @override
  String get trackingTagsLabel => 'แท็ก';

  @override
  String get trackingTagsHelp => 'แยกแท็กด้วยเครื่องหมายจุลภาค';

  @override
  String get trackingNoteLabel => 'หมายเหตุ';

  @override
  String get trackingSaveTagsNotes => 'บันทึกแท็ก & หมายเหตุ';

  @override
  String get trackingOpenInEditor => 'เปิดในตัวแก้ไขข้อความ';

  @override
  String trackingAdvancedFile(String path) {
    return 'การตั้งค่าสำหรับ $path ถูกปรับแต่งด้วยมือ';
  }

  @override
  String get trackingAdvancedBody =>
      'ควบคุมแบบง่ายถูกซ่อนไว้สำหรับการตั้งค่าที่แก้ไขด้วยมือ เปลี่ยนได้ในตัวแก้ไขข้อความ';

  @override
  String get discoverTitle => 'ค้นพบแอป';

  @override
  String get discoverReload => 'โหลดใหม่';

  @override
  String get discoverSearchHint => 'ค้นหาแอปจากแหล่งของคุณ';

  @override
  String get discoverCategoryCoolapk => 'CoolApk';

  @override
  String get discoverTrack => 'ติดตาม';

  @override
  String get discoverUntrack => 'เลิกติดตาม';

  @override
  String get discoverTrackedBadge => 'กำลังติดตาม';

  @override
  String discoverTracked(String name) {
    return 'กำลังติดตามอยู่ $name';
  }

  @override
  String discoverUntracked(String name) {
    return 'หยุดติดตาม $name';
  }

  @override
  String discoverResultCount(int visible, int total) {
    return '$visible ของ $total แอป';
  }

  @override
  String get discoverNoMatches => 'ไม่มีแอปที่ตรงกัน';

  @override
  String get discoverEmptyTitle => 'ยังไม่มีแอปจากแหล่งของคุณ';

  @override
  String get discoverEmptyBody =>
      'เพิ่มและซิงค์แหล่งแอปอย่างเป็นทางการเพื่อเรียกดูแอปของมัน';

  @override
  String get discoverEmptyConfiguredBody =>
      'แหล่งทางการถูกตั้งค่าแล้ว แต่ไม่พบแอปใด ๆ ซิงค์แล้วโหลดใหม่';

  @override
  String get discoverUnavailableTitle => 'ไม่สามารถเรียกดูแหล่งข้อมูลได้';

  @override
  String get discoverUnavailableBody =>
      'การเชื่อมต่อนี้ไม่สามารถแสดงรายการแอปจากแหล่งของคุณได้';

  @override
  String get discoverLoadFailed => 'ไม่สามารถโหลดแอปจากแหล่งของคุณได้';

  @override
  String get discoverOfficialTitle => 'แหล่งแอปทางการ';

  @override
  String get discoverOfficialBody =>
      'เพิ่มแหล่งแอป UpgradeAll ทางการ (DUpdateSystem/UpgradeAll-rules) และซิงค์';

  @override
  String get discoverOfficialConfigured => 'เพิ่มแล้ว';

  @override
  String get discoverOfficialAdd => 'เพิ่ม & ซิงค์';

  @override
  String get discoverOfficialSync => 'ซิงค์';

  @override
  String discoverOfficialAdded(String alias) {
    return 'เพิ่มแล้วและซิงค์แล้ว $alias';
  }

  @override
  String discoverOfficialSynced(String alias) {
    return 'ซิงค์เรียบร้อย $alias';
  }

  @override
  String discoverOfficialSyncFailed(String alias, String error) {
    return 'การซิงค์ของ $alias ล้มเหลว: $error';
  }

  @override
  String get discoverRepoSynced => 'ซิงค์แล้ว';

  @override
  String get discoverRepoNotSynced => 'ยังไม่ได้ซิงค์';

  @override
  String discoverRepoBranch(String branch) {
    return 'สาขา $branch';
  }

  @override
  String discoverRepoBranchMismatch(String actual, String expected) {
    return 'แหล่งนี้เปิดอยู่ $actual, แต่ตั้งค่าให้ติดตาม $expected ซิงค์เพื่อสลับ';
  }

  @override
  String discoverRepoPackageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count แอป',
      one: '1 แอป',
    );
    return '$_temp0';
  }

  @override
  String discoverInvalidPackages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ไม่สามารถอ่าน $count แอปได้',
      one: 'ไม่สามารถอ่านแอป 1 แอปได้',
    );
    return '$_temp0';
  }

  @override
  String get authorizePermission => 'อนุญาต';

  @override
  String get permissionNameNetwork => 'การเข้าถึงเครือข่าย';

  @override
  String permissionNameNetworkHost(String host) {
    return 'การเข้าถึงเครือข่ายไปยัง $host';
  }

  @override
  String permissionNameSource(String source) {
    return 'ใช้แหล่ง $source';
  }

  @override
  String permissionNameBridge(String bridge) {
    return 'การใช้ $bridge สะพาน';
  }

  @override
  String permissionNameOther(String id) {
    return 'การอนุญาต $id';
  }

  @override
  String get permissionRequiredNetwork => 'ต้องการสิทธิ์เข้าถึงเครือข่าย';

  @override
  String permissionRequiredNamed(String names) {
    return 'ต้องการสิทธิ์: $names';
  }

  @override
  String get permissionRequiredGeneric => 'ต้องการสิทธิ์';

  @override
  String permissionRequiredTapToAuthorize(String summary) {
    return '$summary. แตะ อนุญาต เพื่อทบทวนและให้สิทธิ์';
  }

  @override
  String get permissionRequiredDetailBody =>
      'แพ็กเกจนี้ไม่สามารถตรวจสอบได้จนกว่าคุณจะให้สิทธิ์ที่ขาดไป จะไม่มีสิทธิ์ใด ๆ จนกว่าคุณจะยืนยัน';

  @override
  String get authorizeAttention => 'อนุญาต';

  @override
  String get summaryNeedsIntervention => 'ต้องดำเนินการ';

  @override
  String summaryNeedsAttentionBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count แพ็กเกจต้องการความสนใจ',
      one: '1 แพ็กเกจต้องการความสนใจ',
    );
    return '$_temp0';
  }

  @override
  String get autogenPasteUrlQuickFill => 'วาง URL เพื่อกรอกข้อมูลอย่างรวดเร็ว';

  @override
  String get autogenSupportedSources => 'เพิ่มจาก';

  @override
  String get autogenGithubSource => 'โปรเจ็กต์ GitHub';

  @override
  String get autogenGitlabSource => 'โปรเจ็กต์ GitLab';

  @override
  String get autogenCodebergSource => 'โปรเจ็กต์ Codeberg';

  @override
  String get autogenGiteaSource => 'โปรเจ็กต์ Gitea / Forgejo';

  @override
  String get autogenGitSource => 'ที่เก็บ Git (แท็ก / .zip)';

  @override
  String get autogenGitSourceBody =>
      'ติดตามแท็ก Git ระยะไกลและดาวน์โหลดซอร์สโค้ดเป็นไฟล์เก็บถาวร .zip';

  @override
  String get autogenGiteaHost => 'โฮสต์ Gitea / Forgejo';

  @override
  String get autogenGitRemoteUrl => 'URL ของที่เก็บ Git ระยะไกล';

  @override
  String get autogenGitRemoteUrlHelp =>
      'รองรับ https://, http://, git://, ssh:// และ git@host:owner/repo.git';

  @override
  String get autogenGitSourceIdOptional =>
      'ID แหล่งที่มาสำหรับผูกคีย์ SSH (ไม่บังคับ)';

  @override
  String get autogenGitIsolatedSshKeys =>
      'ใช้เฉพาะคีย์ SSH ที่แยกไว้สำหรับแหล่งที่มานี้';

  @override
  String autogenForgeSourceBody(String forge) {
    return 'ติดตามแอป Android ที่เผยแพร่ใน $forge การปล่อยเวอร์ชัน';
  }

  @override
  String get autogenInstalledSourceTitle => 'แอปในอุปกรณ์นี้';

  @override
  String get autogenInstalledSourceBody =>
      'ค้นหาแอปที่ติดตั้งแล้วที่ UpgradeAll สามารถติดตามอัปเดตได้ รวมถึงแอปจาก F-Droid';

  @override
  String get autogenUrlLabel => 'URL ของโปรเจ็กต์';

  @override
  String get autogenUrlNotMatched =>
      'URL นี้ไม่ตรงกับโปรเจ็กต์ GitHub หรือ GitLab';

  @override
  String autogenForgeFormDescription(String forge) {
    return 'ป้อน $forge โปรเจ็กต์และชื่อแพ็กเกจ Android ของแอป';
  }

  @override
  String get autogenPickInstalledApp => 'เลือกแอปที่ติดตั้งแล้ว';

  @override
  String get autogenSearchInstalledApps => 'ค้นหาด้วยชื่อแอปหรือแพ็กเกจ';

  @override
  String get autogenIncludeSystemApps => 'รวมถึงแอประบบ';

  @override
  String get autogenNoInstalledApps =>
      'ไม่มีแอปที่ติดตั้งอยู่ สามารถพิมพ์ชื่อแพ็กเกจด้วยตนเอง';

  @override
  String autogenOwnerLabel(String forge) {
    return '$forge เจ้าของ';
  }

  @override
  String autogenRepositoryLabel(String forge) {
    return '$forge รีโพซิทอรี';
  }

  @override
  String get autogenCheckRepository => 'ตรวจสอบ';

  @override
  String get autogenRepoChecking => 'กำลังตรวจสอบ...';

  @override
  String get autogenRepoExists => 'รีโพซิทอรีมีอยู่';

  @override
  String get autogenRepoNotFound => 'ไม่พบที่เก็บข้อมูล';

  @override
  String get autogenRepoCheckNeedsInput =>
      'กรุณาใส่เจ้าของและที่เก็บข้อมูลก่อน';

  @override
  String get autogenRepoCheckFailed => 'ไม่สามารถตรวจสอบที่เก็บข้อมูลได้';

  @override
  String get autogenGitlabHost => 'โฮสต์ GitLab (ไม่จำเป็น สำหรับโฮสต์เอง)';

  @override
  String get autogenDisplayNameOptional => 'ชื่อที่จะแสดง (ไม่จำเป็น)';

  @override
  String get autogenPreview => 'ตัวอย่าง';

  @override
  String get autogenInputIncomplete =>
      'กรุณาใส่เจ้าของ, ที่เก็บข้อมูล และชื่อแพ็กเกจ Android';

  @override
  String autogenPreviewSummary(int candidates, int skipped) {
    String _temp0 = intl.Intl.pluralLogic(
      candidates,
      locale: localeName,
      other: '$candidates แอปที่จะเพิ่ม',
      one: 'มี 1 แอปให้เพิ่ม',
      zero: 'ไม่มีแอปใหม่ให้เพิ่ม',
    );
    String _temp1 = intl.Intl.pluralLogic(
      skipped,
      locale: localeName,
      other: ' · $skipped ไม่ได้ถูกเพิ่ม',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get backgroundLoading => 'กำลังโหลดการตั้งค่าการตรวจสอบพื้นหลัง…';

  @override
  String get backgroundAndroidOnly =>
      'การตรวจสอบพื้นหลังเป็นระยะและการแจ้งเตือนสามารถใช้ได้บน Android';

  @override
  String get backgroundInterval => 'ช่วงเวลาการตรวจสอบ';

  @override
  String backgroundEveryHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'ทุก $hours ชั่วโมง',
      one: 'ทุกชั่วโมง',
    );
    return '$_temp0';
  }

  @override
  String get backgroundWifiOnly => 'เฉพาะ Wi-Fi';

  @override
  String get backgroundWifiOnlyBody =>
      'ตรวจสอบพื้นหลังเฉพาะเมื่ออยู่บนเครือข่ายที่ไม่คิดค่าใช้จ่าย';

  @override
  String get backgroundChargingOnly => 'เฉพาะขณะชาร์จ';

  @override
  String get backgroundNotify => 'แจ้งเตือนเกี่ยวกับการอัปเดต';

  @override
  String get backgroundNotifyBody =>
      'แสดงการแจ้งเตือนเมื่อการตรวจสอบพื้นหลังพบการอัปเดต';

  @override
  String get backgroundNotifications => 'การแจ้งเตือน';

  @override
  String get backgroundNotificationsAllowed => 'อนุญาต';

  @override
  String get backgroundNotificationsBlocked => 'บล็อก';

  @override
  String get backgroundNotificationsAllowedBody =>
      'UpgradeAll สามารถแสดงการแจ้งเตือนการอัปเดตและดาวน์โหลดได้';

  @override
  String get backgroundNotificationsBlockedBody =>
      'การแจ้งเตือนถูกบล็อก การตรวจสอบพื้นหลังยังคงทำงาน แต่จะไม่มีการแสดงการแจ้งเตือน';

  @override
  String get backgroundAllow => 'อนุญาต';

  @override
  String get backgroundWaiting => 'กำลังรอ...';

  @override
  String get backgroundRunNow => 'ตรวจสอบตอนนี้';

  @override
  String get backgroundRunNowBody => 'ตรวจสอบการอัปเดตครั้งเดียวในพื้นหลัง';

  @override
  String get backgroundRunScheduled =>
      'ได้กำหนดการตรวจสอบพื้นหลังแล้ว ผลลัพธ์จะแสดงเป็นการแจ้งเตือน';

  @override
  String get backgroundRunUnavailable =>
      'การตรวจสอบพื้นหลังไม่สามารถใช้บนแพลตฟอร์มนี้';

  @override
  String backgroundLastCheck(int updates, int checked) {
    String _temp0 = intl.Intl.pluralLogic(
      updates,
      locale: localeName,
      other: 'การตรวจสอบล่าสุด: $updates การอัปเดต',
      one: 'การตรวจสอบล่าสุด: 1 การอัปเดต',
      zero: 'การตรวจสอบล่าสุด: ไม่มีการอัปเดต',
    );
    String _temp1 = intl.Intl.pluralLogic(
      checked,
      locale: localeName,
      other: '$checked แอป',
      one: '1 แอป',
    );
    return '$_temp0 ใน $_temp1';
  }

  @override
  String backgroundLastCheckFailed(String error) {
    return 'การตรวจสอบล่าสุดล้มเหลว: $error';
  }

  @override
  String get installMethodTitle => 'วิธีติดตั้งแอป';

  @override
  String get installMethodSystem => 'ตัวติดตั้งระบบ';

  @override
  String get installMethodShizuku => 'Shizuku';

  @override
  String get installMethodRoot => 'Root';

  @override
  String get installMethodSystemBody =>
      'Android จะขอให้คุณยืนยันการติดตั้งแต่ละครั้ง';

  @override
  String get installMethodShizukuBody =>
      'ติดตั้งโดยไม่ต้องแตะเพื่อยืนยัน โดยใช้แอป Shizuku ไม่ต้องใช้สิทธิ์ root';

  @override
  String get installMethodRootBody => 'ติดตั้งอย่างเงียบ ๆ โดยใช้สิทธิ์ root';

  @override
  String get installShizukuNotReady => 'Shizuku ถูกเลือก แต่ยังไม่พร้อมใช้งาน';

  @override
  String installShizukuNotReadyDetail(String detail) {
    return 'Shizuku ถูกเลือก แต่ยังไม่พร้อมใช้งาน: $detail';
  }

  @override
  String get installRootNotReady =>
      'เลือก root แต่ไม่สามารถเข้าถึง root การติดตั้งจะล้มเหลวจนกว่าจะได้รับสิทธิ์ root';

  @override
  String get installShizukuTitle => 'Shizuku';

  @override
  String get installRootTitle => 'สิทธิ์ root';

  @override
  String get installShizukuUnavailable =>
      'สถานะ Shizuku ไม่สามารถใช้บนแพลตฟอร์มนี้';

  @override
  String get installGrant => 'ให้สิทธิ์';

  @override
  String get statusReady => 'พร้อม';

  @override
  String get statusPermissionRequired => 'ต้องการสิทธิ์';

  @override
  String get statusPermissionDenied => 'ปฏิเสธสิทธิ์';

  @override
  String get statusNotRunning => 'ไม่ได้ทำงาน';

  @override
  String get statusAvailableLabel => 'พร้อมใช้งาน';

  @override
  String get statusUnavailableLabel => 'ไม่สามารถใช้งานได้';

  @override
  String get shizukuReady => 'Shizuku พร้อมแล้ว';

  @override
  String get shizukuReadyRoot =>
      'Shizuku พร้อมแล้ว (กำลังทำงานด้วยสิทธิ์ root)';

  @override
  String get shizukuPermissionDenied =>
      'การให้สิทธิ์ Shizuku ถูกปฏิเสธ อนุญาตให้ UpgradeAll ในแอป Shizuku';

  @override
  String get shizukuPermissionRequired =>
      'Shizuku กำลังทำงาน ให้สิทธิ์ UpgradeAll เพื่อการติดตั้งด้วย Shizuku';

  @override
  String get shizukuNotRunning =>
      'Shizuku ถูกติดตั้งแต่ไม่ได้ทำงาน เริ่ม Shizuku และลองอีกครั้ง';

  @override
  String get shizukuNotInstalled => 'Shizuku ยังไม่ได้ติดตั้ง';

  @override
  String get installAutoDelete => 'ลบไฟล์ที่ดาวน์โหลดหลังการติดตั้ง';

  @override
  String get installAutoDeleteBody =>
      'จะลบเฉพาะไฟล์ติดตั้งที่ดาวน์โหลดโดย UpgradeAll และเก็บไว้ในแคชดาวน์โหลดของตนเอง และลบเฉพาะหลังติดตั้งสำเร็จ';

  @override
  String get deviceEdit => 'แก้ไขอุปกรณ์';

  @override
  String get deviceEditAction => 'แก้ไข';

  @override
  String get deviceViewPackages => 'ดูแอป';

  @override
  String get deviceAddressHelp =>
      'กรอก host:port, tcp://host:port หรือ http(s)://host:port';

  @override
  String get deviceTokenLabel => 'รหัสผ่านสำหรับเข้าถึง (ไม่บังคับ)';

  @override
  String get deviceTokenHelp =>
      'จำเป็นเฉพาะถ้าอุปกรณ์อื่นต้องใช้รหัสผ่าน เก็บอย่างปลอดภัยในอุปกรณ์นี้';

  @override
  String get deviceTestConnection => 'ทดสอบการเชื่อมต่อ';

  @override
  String get deviceInvalidAddress =>
      'ป้อนที่อยู่ของอุปกรณ์ที่ถูกต้อง เช่น tcp://192.168.1.20:7420';

  @override
  String get deviceNameRequired => 'ป้อนชื่ออุปกรณ์';

  @override
  String deviceConnectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count แอปที่ติดตาม',
      one: '1 แอปที่ติดตาม',
      zero: 'ไม่มีแอปที่ติดตาม',
    );
    return 'เชื่อมต่อแล้ว: $_temp0.';
  }

  @override
  String get discoverBrowse => 'เรียกดูแอปจากแหล่งข้อมูล';

  @override
  String get discoverBrowseBody =>
      'ค้นหาแอปในแหล่งที่คุณได้เพิ่มไว้และติดตามพวกมัน';

  @override
  String get setupPermissionsGranted => 'อนุญาตแล้ว';

  @override
  String setupPermissionsPending(int count) {
    return '$count รออนุญาต';
  }

  @override
  String deviceConnectedCountShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count แอปที่ติดตาม',
      one: '1 แอปที่ติดตาม',
      zero: 'ไม่มีแอปที่ติดตาม',
    );
    return 'เชื่อมต่อ · $_temp0';
  }

  @override
  String deviceUnreachable(String reason) {
    return 'ไม่สามารถเชื่อมต่อ: $reason';
  }

  @override
  String deviceUnreachableShort(String reason) {
    return 'ไม่สามารถเชื่อมต่อ · $reason';
  }

  @override
  String get deviceUnknownError => 'ข้อผิดพลาดไม่ทราบสาเหตุ';

  @override
  String get deviceInvalidEndpointStatus => 'ที่อยู่ของอุปกรณ์ไม่ถูกต้อง';

  @override
  String get deviceNotTested => 'ยังไม่ได้ทดสอบ';

  @override
  String get deviceNoPackages => 'ไม่มีแอปที่ติดตามบนอุปกรณ์นี้';

  @override
  String get close => 'ปิด';

  @override
  String get save => 'บันทึก';

  @override
  String get backupLocalSection => 'สำรองข้อมูลไปยังไฟล์';

  @override
  String get backupLocalBody =>
      'บันทึกการตั้งค่า แหล่งข้อมูล สคริปต์ที่กำหนดเอง และแอปที่ติดตาม รหัสผ่าน คีย์เข้าสู่ระบบ และข้อมูลลับอื่น ๆ จะถูกเก็บไว้ในพื้นที่จัดเก็บที่ปลอดภัยบนอุปกรณ์นี้และจะไม่ถูกบันทึกในการสำรองข้อมูลเพื่อความปลอดภัยของคุณ';

  @override
  String get backupExport => 'ส่งออกการสำรองข้อมูล';

  @override
  String get backupRestoreFile => 'กู้คืนจากไฟล์';

  @override
  String get backupNeedsService =>
      'ไม่สามารถสำรองข้อมูลได้เนื่องจากบริการ UpgradeAll ไม่ได้เชื่อมต่อ';

  @override
  String get restoreNeedsService =>
      'การกู้คืนไม่สามารถใช้งานได้เนื่องจากบริการ UpgradeAll ไม่ได้เชื่อมต่อ';

  @override
  String get backupNothingToSave => 'ยังไม่มีข้อมูลที่จะสำรอง';

  @override
  String backupReadFailed(String error) {
    return 'ไม่สามารถอ่านการตั้งค่าของคุณได้: $error';
  }

  @override
  String get backupExportCancelled => 'การส่งออกถูกยกเลิก';

  @override
  String get backupExportFailed => 'การส่งออกล้มเหลว';

  @override
  String backupTextTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ไฟล์',
      one: '1 ไฟล์',
    );
    return 'สำรองข้อมูล ($_temp0)';
  }

  @override
  String get backupTextNote =>
      'การเลือกไฟล์สามารถทำได้เฉพาะบน Android คัดลอกข้อความสำรองนี้และเก็บไว้ในที่ปลอดภัย';

  @override
  String get backupPasteTitle => 'วางสำรอง';

  @override
  String get backupPasteHint => 'วางเนื้อหาของไฟล์สำรอง UpgradeAll';

  @override
  String get continueAction => 'ดำเนินการต่อ';

  @override
  String get restoreCancelled => 'การกู้คืนถูกยกเลิก';

  @override
  String get restoreOpenFailed => 'ไม่สามารถเปิดไฟล์สำรองได้';

  @override
  String get restoreConfirmTitle => 'กู้คืนข้อมูลสำรองหรือไม่?';

  @override
  String restoreConfirmBody(String source, int count, String created) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ไฟล์',
      one: '1 ไฟล์',
    );
    return '$source มี $_temp0$created.\n\nการกู้คืนจะแทนที่การตั้งค่าที่ตรงกันบนอุปกรณ์นี้ ส่วนการตั้งค่าที่ไม่มีในข้อมูลสำรองจะยังคงอยู่';
  }

  @override
  String restoreCreatedAt(String date) {
    return ' (สร้างเมื่อ $date)';
  }

  @override
  String get restoreAction => 'กู้คืน';

  @override
  String get restoreSourceFile => 'ข้อมูลสำรอง';

  @override
  String restoreSourceWebdav(String name) {
    return 'ข้อมูลสำรอง WebDAV $name';
  }

  @override
  String restoreDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ไฟล์',
      one: '1 ไฟล์',
    );
    return 'กู้คืนแล้ว $_temp0.';
  }

  @override
  String restorePartial(int restored, int failed, String details) {
    String _temp0 = intl.Intl.pluralLogic(
      restored,
      locale: localeName,
      other: '$restored ไฟล์',
      one: '1 ไฟล์',
    );
    String _temp1 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed ล้มเหลว',
      one: '1 ล้มเหลว',
    );
    return 'กู้คืนแล้ว $_temp0, $_temp1: $details';
  }

  @override
  String get backupInvalidEmpty => 'ไฟล์ว่างเปล่า';

  @override
  String get backupInvalidTooLarge => 'ไฟล์สำรองมีขนาดใหญ่เกินไป';

  @override
  String get backupInvalidJson =>
      'นี่ไม่ใช่การสำรองข้อมูล UpgradeAll ที่ถูกต้อง (ไฟล์เสียหายหรือไม่ได้เป็นไฟล์สำรอง)';

  @override
  String get backupInvalidFormat =>
      'นี่ไม่ใช่การสำรองข้อมูล UpgradeAll ที่ถูกต้อง';

  @override
  String get backupInvalidNotBackup => 'ไฟล์นี้ไม่ใช่การสำรองข้อมูล UpgradeAll';

  @override
  String backupInvalidVersion(String version) {
    return 'การสำรองข้อมูลนี้ถูกสร้างโดยเวอร์ชันที่ใหม่กว่าของ UpgradeAll (เวอร์ชัน $version) อัปเดต UpgradeAll แล้วลองอีกครั้ง';
  }

  @override
  String get backupInvalidNoFiles => 'การสำรองข้อมูลไม่มีรายการไฟล์';

  @override
  String get backupInvalidBadEntry => 'การสำรองข้อมูลมีเนื้อหาเสียหาย';

  @override
  String get backupInvalidEntryFields =>
      'การสำรองข้อมูลมีบางส่วนที่ไม่มีเส้นทางหรือเนื้อหา';

  @override
  String backupInvalidPath(String path) {
    return 'การสำรองข้อมูลมีไฟล์ที่ไม่อยู่ในการตั้งค่า UpgradeAll: $path';
  }

  @override
  String backupInvalidDuplicate(String path) {
    return 'การสำรองข้อมูลระบุ $path ซ้ำกันสองครั้ง';
  }

  @override
  String get backupInvalidEmptyFiles => 'การสำรองข้อมูลไม่มีไฟล์';

  @override
  String get webdavSection => 'WebDAV (ที่เก็บออนไลน์)';

  @override
  String get webdavUnavailable =>
      'การสำรองข้อมูล WebDAV ใช้งานได้เฉพาะแอป Android';

  @override
  String get webdavUrl => 'ที่อยู่เซิร์ฟเวอร์';

  @override
  String get webdavPath => 'โฟลเดอร์บนเซิร์ฟเวอร์ (ไม่บังคับ)';

  @override
  String get webdavFilename => 'ชื่อไฟล์สำรอง';

  @override
  String get webdavUsername => 'ชื่อผู้ใช้ (ไม่บังคับ)';

  @override
  String get webdavPassword => 'รหัสผ่าน (ไม่บังคับ)';

  @override
  String get webdavPasswordStored =>
      'รหัสผ่านถูกบันทึกไว้อย่างปลอดภัยในอุปกรณ์นี้ ปล่อยว่างเพื่อเก็บไว้';

  @override
  String get webdavPasswordNotStored => 'บันทึกอย่างปลอดภัยบนอุปกรณ์นี้';

  @override
  String get webdavRemovePassword => 'ลบรหัสผ่านที่บันทึกไว้';

  @override
  String get webdavUpload => 'สำรองข้อมูลไปยัง WebDAV';

  @override
  String get webdavRestore => 'กู้คืนจาก WebDAV';

  @override
  String get webdavList => 'แสดงการสำรองข้อมูล';

  @override
  String get webdavSaved => 'ตั้งค่า WebDAV ถูกบันทึกแล้ว';

  @override
  String get webdavPasswordRemoved => 'รหัสผ่าน WebDAV ที่บันทึกไว้ถูกลบแล้ว';

  @override
  String get webdavConnected => 'เชื่อมต่อกับเซิร์ฟเวอร์ WebDAV แล้ว';

  @override
  String get webdavConnectFailed =>
      'ไม่สามารถเชื่อมต่อกับเซิร์ฟเวอร์ WebDAV ได้';

  @override
  String webdavUploaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ไฟล์',
      one: '1 ไฟล์',
    );
    return 'อัปโหลดสำรองข้อมูล ($_temp0).';
  }

  @override
  String get webdavUploadFailed => 'การอัปโหลด WebDAV ล้มเหลว';

  @override
  String get webdavDownloadFailed =>
      'ไม่สามารถดาวน์โหลดการสำรองข้อมูลจาก WebDAV ได้';

  @override
  String get webdavListFailed => 'ไม่สามารถแสดงรายการการสำรองข้อมูล WebDAV ได้';

  @override
  String get webdavNoBackups => 'ไม่พบสำรองข้อมูลในโฟลเดอร์ WebDAV';

  @override
  String webdavFoundBackups(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count พบสำรองข้อมูล แตะหนึ่งอันเพื่อกู้คืน',
      one: 'พบ 1 สำรองข้อมูล แตะเพื่อกู้คืน',
    );
    return '$_temp0';
  }

  @override
  String get configFileMakeConf => 'การตั้งค่าการอัปเดตทั่วไป';

  @override
  String get configFileMakeConfBody =>
      'อัปเดตช่องทาง, ตัวเลือกเพิ่มเติม, มิเรอร์และพร็อกซี่';

  @override
  String get configFileMakeGlobals => 'การตั้งค่าเริ่มต้น';

  @override
  String get configFileMakeGlobalsBody =>
      'ใช้ค่าเริ่มต้นในตัวเมื่อคุณยังไม่ได้เปลี่ยนการตั้งค่า';

  @override
  String get configFileMakeDefaults => 'การตั้งค่าเริ่มต้น';

  @override
  String get configFileMakeDefaultsBody =>
      'ค่าเริ่มต้นที่ให้โดยการตั้งค่าเริ่มต้นที่เลือก';

  @override
  String get configFileEnv => 'การตั้งค่าแวดล้อม';

  @override
  String get configFileEnvBody =>
      'การตั้งค่าเพิ่มเติมที่ส่งไปยังการดาวน์โหลดและสคริปต์';

  @override
  String get configFileBashrc => 'ติดตั้งสคริปต์';

  @override
  String get configFileBashrcBody =>
      'สคริปต์ที่ทำงานขณะเตรียมหรือกำลังติดตั้งแอป';

  @override
  String get configFileEnvHook => 'สคริปต์สภาพแวดล้อมต่อแอป';

  @override
  String get configFileEnvHookBody =>
      'สคริปต์ที่เปลี่ยนการตั้งค่าสำหรับแอปเฉพาะ';

  @override
  String get configFilePostsync => 'สคริปต์หลังซิงค์';

  @override
  String get configFilePostsyncBody => 'สคริปต์ที่ทำงานหลังจากซิงค์แหล่งข้อมูล';

  @override
  String get configFileRepoPostsync => 'สคริปต์หลังซิงค์เฉพาะแหล่งข้อมูล';

  @override
  String get configFileRepoPostsyncBody =>
      'สคริปต์ที่แหล่งข้อมูลรันหลังจากซิงค์';

  @override
  String get configFilePatch => 'แพตช์';

  @override
  String get configFilePatchBody =>
      'การเปลี่ยนแปลงแบบกำหนดเองที่ใช้กับแอปก่อนการติดตั้ง';

  @override
  String get configFilePackageMask => 'แอปที่ถูกละเว้น';

  @override
  String get configFilePackageMaskBody =>
      'แอปและเวอร์ชันที่ถูกข้ามเมื่อตรวจสอบการอัปเดต';

  @override
  String get configFilePackageUnmask => 'แอปที่ไม่ถูกละเว้นอีกต่อไป';

  @override
  String get configFilePackageUnmaskBody =>
      'แอปที่ควรได้รับการอัปเดตอีกครั้งแม้ว่ากฎทั่วไปละเว้นพวกมัน';

  @override
  String get configFileAcceptKeywords => 'ช่องทางการอัปเดตต่อแอป';

  @override
  String get configFileAcceptKeywordsBody =>
      'ช่องทางการปล่อยแต่ละเวอร์ชันที่แอปยอมรับ เช่น เวอร์ชันทดลอง';

  @override
  String get configFilePackageUse => 'ตัวเลือกต่อแอป';

  @override
  String get configFilePackageUseBody => 'ตัวเลือกที่ใช้กับแอปเฉพาะเท่านั้น';

  @override
  String get configFilePackageEnv => 'การตั้งค่าต่อแอป';

  @override
  String get configFilePackageEnvBody =>
      'ไฟล์การตั้งค่าที่ใช้กับแอปเฉพาะเท่านั้น';

  @override
  String get configFilePackageLicense => 'ใบอนุญาตต่อแอป';

  @override
  String get configFilePackageLicenseBody =>
      'ใบอนุญาตใดที่ได้รับการยอมรับสำหรับแอปเฉพาะ';

  @override
  String get configFileMirrors => 'กระจกดาวน์โหลด';

  @override
  String get configFileMirrorsBody => 'เซิร์ฟเวอร์ดาวน์โหลดทางเลือก';

  @override
  String get configFileWorldBody => 'แอปที่ UpgradeAll คอยอัปเดต';

  @override
  String get configFileWorldSetsBody => 'กลุ่มของแอปที่ติดตาม';

  @override
  String configFileSet(String name) {
    return 'กลุ่มแอป: $name';
  }

  @override
  String get configFileSetBody => 'แอปในกลุ่มนี้';

  @override
  String get configFileReposConf => 'แหล่งที่มาของแอป';

  @override
  String get configFileReposConfBody => 'ที่มาของรายการแอปที่ดาวน์โหลด';

  @override
  String get configFilePermissions => 'สิทธิ์ของแหล่งข้อมูล';

  @override
  String get configFilePermissionsBody =>
      'สิทธิ์ที่คุณอนุญาตสำหรับแหล่งข้อมูลและสคริปต์';

  @override
  String get configFileOther => 'ไฟล์การตั้งค่าอื่น ๆ';

  @override
  String get configKeywordStable => 'เวอร์ชันเสถียร';

  @override
  String get configKeywordBeta => 'เวอร์ชันทดสอบ (เบต้า)';

  @override
  String get configKeywordPrerelease => 'เวอร์ชันพรีวิว';

  @override
  String get configKeywordAll => 'ทุกช่องทาง';

  @override
  String get configFeatureUserpriv => 'เรียกใช้การสร้างด้วยสิทธิ์จำกัด';

  @override
  String get configFeatureTest => 'ทดสอบแอปขณะสร้าง';

  @override
  String get configFeatureUnknownWarn => 'เตือนเกี่ยวกับตัวเลือกไม่รู้จัก';

  @override
  String get hookPhasePkgPretend => 'ก่อนตรวจสอบการติดตั้ง';

  @override
  String get hookPhasePkgSetup => 'ก่อนเตรียมการติดตั้ง';

  @override
  String get hookPhasePkgNofetch => 'เมื่อการดาวน์โหลดขาดหาย';

  @override
  String get hookPhaseSrcUnpack => 'ขณะคลายไฟล์';

  @override
  String get hookPhaseSrcPrepare => 'ขณะเตรียมไฟล์';

  @override
  String get hookPhaseSrcInstall => 'ขณะติดตั้งไฟล์';

  @override
  String get hookPhasePkgPreinst => 'ก่อนติดตั้งทันที';

  @override
  String get hookPhasePkgPostinst => 'หลังติดตั้งทันที';

  @override
  String get hookPhasePostsync => 'หลังซิงค์แหล่งข้อมูล';

  @override
  String get hookPhaseRepoPostsync => 'หลังซิงค์แหล่งข้อมูลแต่ละแหล่ง';

  @override
  String hookErrors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ข้อผิดพลาด',
      one: '1 ข้อผิดพลาด',
    );
    return '$_temp0';
  }

  @override
  String get diagSeverityError => 'ข้อผิดพลาด';

  @override
  String get diagSeverityWarning => 'คำเตือน';

  @override
  String get diagSeverityInfo => 'ข้อมูล';

  @override
  String diagPosition(int line, int column) {
    return 'บรรทัด $line, คอลัมน์ $column';
  }

  @override
  String get configMessageUnknown => 'UpgradeAll รายงานปัญหาเกี่ยวกับไฟล์นี้';

  @override
  String get cfgMsgConfigAcceptKeywordsDescription =>
      'ช่องทางการเผยแพร่ที่ต้องการยอมรับ เช่น รุ่นเสถียร รุ่นเบต้า หรือรุ่นพรีวิว';

  @override
  String get cfgMsgConfigAcceptLicenseDescription =>
      'ใบอนุญาตที่ได้รับการยอมรับ';

  @override
  String get cfgMsgConfigDistdirDescription =>
      'โฟลเดอร์ที่เก็บไฟล์ที่ดาวน์โหลด';

  @override
  String get cfgMsgConfigEmergeDefaultOptsDescription =>
      'ตัวเลือกเริ่มต้นที่ใช้เมื่อทำการติดตั้ง';

  @override
  String get cfgMsgConfigFeaturesDescription =>
      'ตัวเลือกเพิ่มเติมที่เปลี่ยนวิธีการติดตั้งและสร้างโปรแกรม';

  @override
  String get cfgMsgConfigFeaturesTestDescription =>
      'รันทดสอบแอปพลิเคชันในขณะสร้าง';

  @override
  String get cfgMsgConfigFeaturesUnknownFeaturesWarnDescription =>
      'เตือนเมื่อมีตัวเลือกที่ไม่รู้จัก';

  @override
  String get cfgMsgConfigFeaturesUserprivDescription =>
      'รันการสร้างด้วยสิทธิ์จำกัดเพื่อความปลอดภัย';

  @override
  String get cfgMsgConfigGentooMirrorsDescription =>
      'เซิร์ฟเวอร์ทางเลือกที่ใช้สำหรับดาวน์โหลด';

  @override
  String get cfgMsgConfigMakeoptsDescription =>
      'จำนวนงานที่สามารถรันพร้อมกันได้';

  @override
  String get cfgMsgConfigNotesDescription =>
      'หมายเหตุส่วนบุคคลที่แนบกับแอปที่ถูกติดตาม';

  @override
  String get cfgMsgConfigPortageLogdirDescription =>
      'โฟลเดอร์ที่เก็บบันทึกการสร้าง';

  @override
  String get cfgMsgConfigPortageTmpdirDescription =>
      'โฟลเดอร์ที่ใช้สำหรับไฟล์ชั่วคราวขณะสร้าง';

  @override
  String get cfgMsgConfigReposConfPriorityDescription =>
      'เมื่อแหล่งข้อมูลซ้อนกัน แหล่งที่มีลำดับความสำคัญสูงกว่าจะชนะ';

  @override
  String get cfgMsgConfigReposConfSyncHooksOnlyOnChangeDescription =>
      'รันสคริปต์หลังซิงค์เมื่อแหล่งข้อมูลมีการเปลี่ยนแปลงจริงเท่านั้น';

  @override
  String get cfgMsgConfigTagsDescription => 'ป้ายกำกับที่คุณแนบกับแอปที่ติดตาม';

  @override
  String get cfgMsgConfigUseDescription => 'คุณสมบัติทางเลือกเพื่อเปิดหรือปิด';

  @override
  String get cfgMsgConfigUseOrderDescription => 'ลำดับที่ใช้ตั้งค่าคุณสมบัติ';

  @override
  String get cfgMsgHookApiEapplyUserDescription => 'ใช้แพตช์ของคุณกับแอป';

  @override
  String get cfgMsgHookApiGetterBuiltinDescription =>
      'ฟังก์ชันช่วยเหลือในตัวสำหรับสคริปต์';

  @override
  String get cfgMsgHookCtxAbortDescription => 'หยุดการทำงานปัจจุบัน';

  @override
  String get cfgMsgHookCtxHostHttpGetDescription =>
      'ดาวน์โหลดเนื้อหาจากที่อยู่เว็บ';

  @override
  String get cfgMsgHookCtxLogDescription => 'เขียนข้อความลงในบันทึกกิจกรรม';

  @override
  String get cfgMsgHookCtxWorkDirDescription =>
      'โฟลเดอร์ที่สคริปต์กำลังทำงานอยู่';

  @override
  String get cfgMsgHookDisabledMarkerDescription =>
      'ทำเครื่องหมายขั้นตอนสคริปต์ว่าไม่ได้เปิดใช้งาน';

  @override
  String get cfgMsgWorldPinVersionDescription =>
      'เวอร์ชันที่คุณป้อนด้วยตนเองเพื่อเปรียบเทียบกับการอัปเดต';

  @override
  String get cfgMsgConfigDownloadAutoRetryMaxAttemptsDescription =>
      'จำนวนครั้งที่ดาวน์โหลดที่ล้มเหลวจะถูกลองใหม่';

  @override
  String get cfgMsgConfigDownloadResumeDescription =>
      'ดำเนินการดาวน์โหลดที่ถูกขัดจังหวะต่อไปแทนที่จะเริ่มใหม่';

  @override
  String get cfgMsgConfigDownloadRetryBackoffMsDescription =>
      'ระยะเวลาที่รอก่อนลองดาวน์โหลดที่ล้มเหลวอีกครั้ง';

  @override
  String get cfgMsgConfigFetchcommandDescription =>
      'คำสั่งที่กำหนดเองใช้ดาวน์โหลดไฟล์';

  @override
  String get cfgMsgConfigResumecommandDescription =>
      'คำสั่งที่กำหนดเองใช้ดำเนินการดาวน์โหลดที่ถูกขัดจังหวะต่อ';

  @override
  String get cfgMsgConfigHttpProxyDescription =>
      'เซิร์ฟเวอร์พร็อกซี่ที่ใช้สำหรับการดาวน์โหลด HTTP';

  @override
  String get cfgMsgConfigHttpsProxyDescription =>
      'เซิร์ฟเวอร์พร็อกซี่ที่ใช้สำหรับการดาวน์โหลด HTTPS';

  @override
  String get cfgMsgConfigMirrorsDescription => 'เซิร์ฟเวอร์ดาวน์โหลดทางเลือก';

  @override
  String get cfgMsgConfigPackageAcceptKeywordsDescription =>
      'ช่องทางการปล่อยอัปเดตที่ยอมรับสำหรับแอปบางตัว';

  @override
  String get cfgMsgConfigPackageEnvDescription =>
      'การตั้งค่าที่ใช้สำหรับแอปบางตัว';

  @override
  String get cfgMsgConfigPackageLicenseDescription =>
      'ใบอนุญาตที่ยอมรับสำหรับแอปบางตัว';

  @override
  String get cfgMsgConfigPackageMaskDescription =>
      'แอปและเวอร์ชันที่ถูกละเว้นเมื่อเช็คการอัปเดต';

  @override
  String get cfgMsgConfigPackageUnmaskDescription =>
      'แอปที่ได้รับการอัปเดตอีกครั้ง';

  @override
  String get cfgMsgConfigPackageUseDescription => 'ตัวเลือกสำหรับแอปบางตัว';

  @override
  String get cfgMsgConfigPermissionsDescription =>
      'สิทธิ์ที่อนุญาตสำหรับแหล่งข้อมูลและสคริปต์';

  @override
  String get cfgMsgConfigReposConfDescription =>
      'แหล่งที่มาของแอปที่ UpgradeAll ดาวน์โหลด';

  @override
  String get cfgMsgConfigReposConfAdvancedAttributesNote =>
      'แหล่งข้อมูลนี้ใช้การตั้งค่าเพิ่มเติมที่สามารถแก้ไขได้เฉพาะในรูปแบบข้อความ';

  @override
  String get cfgMsgConfigReposConfBooleanDescription => 'การตั้งค่าใช่/ไม่ใช่';

  @override
  String get cfgMsgConfigSetsDescription => 'กลุ่มที่ตั้งชื่อของแอปที่ติดตาม';

  @override
  String get cfgMsgConfigWorldDescription =>
      'แอปที่ UpgradeAll คอยอัปเดตให้ทันสมัย';

  @override
  String get cfgMsgConfigWorldSetsDescription => 'กลุ่มของแอปที่ติดตาม';

  @override
  String get cfgMsgConfigAdvanced => 'ไฟล์นี้ถูกปรับแต่งด้วยมือ';

  @override
  String get cfgMsgConfigAdvancedMember =>
      'ไฟล์ในโฟลเดอร์นี้ถูกปรับแต่งด้วยมือ';

  @override
  String get cfgMsgConfigAlwaysAdvancedHook =>
      'สคริปต์มักจะแก้ไขเป็นรูปแบบข้อความเสมอ';

  @override
  String get cfgMsgConfigAlwaysAdvancedPatch =>
      'แพตช์มักจะแก้ไขเป็นรูปแบบข้อความเสมอ';

  @override
  String get cfgMsgConfigConflict =>
      'ไฟล์นี้ถูกเปลี่ยนแปลงจากที่อื่น โหลดใหม่ก่อนบันทึก';

  @override
  String get cfgMsgConfigFeatureUnknown => 'ตัวเลือกนี้ไม่ถูกยอมรับ';

  @override
  String get cfgMsgConfigFeatureUserprivForced =>
      'การรันบิลด์ด้วยสิทธิ์จำกัดเปิดใช้งานเสมอ';

  @override
  String get cfgMsgConfigFeaturesUserprivLocked =>
      'การรันบิลด์ด้วยสิทธิ์จำกัดเปิดใช้งานเสมอ';

  @override
  String get cfgMsgConfigFormatVerificationFailed =>
      'ไฟล์ไม่สามารถจัดระเบียบได้อย่างปลอดภัย ดังนั้นจึงไม่ได้รับการเปลี่ยนแปลง';

  @override
  String get cfgMsgConfigInvalid => 'การตั้งค่านี้ไม่ถูกต้อง';

  @override
  String get cfgMsgConfigInvalidMakeopts => 'ป้อนจำนวนงานแบบขนาน เช่น 4';

  @override
  String get cfgMsgConfigInvalidParams => 'คำขอไม่ถูกต้อง';

  @override
  String get cfgMsgConfigInvalidPath => 'ตำแหน่งไฟล์นี้ไม่ถูกต้อง';

  @override
  String get cfgMsgConfigInvalidValueType => 'ค่านี้มีประเภทไม่ถูกต้อง';

  @override
  String get cfgMsgConfigIoError => 'ไม่สามารถอ่านหรือเขียนไฟล์ได้';

  @override
  String get cfgMsgConfigLuaDisabled => 'การตั้งค่าสคริปต์ถูกปิดใช้งาน';

  @override
  String get cfgMsgConfigMakeoptsNoTruncate =>
      'ค่าที่สูงกว่าค่าสูงสุดของตัวเลื่อนจะถูกเก็บไว้ตามเดิม';

  @override
  String get cfgMsgConfigMissingPackageEnv => 'ไม่มีไฟล์การตั้งค่าที่แอปใช้งาน';

  @override
  String get cfgMsgConfigPackageEnvUnreadable =>
      'ไม่สามารถอ่านไฟล์การตั้งค่าที่แอปใช้งานได้';

  @override
  String get cfgMsgConfigParseError => 'ไฟล์มีข้อความที่ไม่สามารถเข้าใจได้';

  @override
  String get cfgMsgConfigReadonlyFile => 'ไฟล์นี้ไม่สามารถเปลี่ยนแปลงได้';

  @override
  String get cfgMsgConfigReadonlyVariable =>
      'การตั้งค่านี้ไม่สามารถเปลี่ยนแปลงได้';

  @override
  String get cfgMsgConfigSymlinkRejected =>
      'ไม่อนุญาตให้มีลิงก์ไปยังไฟล์อื่นที่นี่';

  @override
  String get cfgMsgConfigSyntaxError => 'มีข้อผิดพลาดในการเขียนในไฟล์นี้';

  @override
  String get cfgMsgConfigTextStateInvalid =>
      'รายการนี้มีบางสิ่งที่ไม่สามารถอ่านได้';

  @override
  String get cfgMsgConfigUnexpectedAssignment => 'มีการตั้งค่าไม่คาดคิดที่นี่';

  @override
  String get cfgMsgConfigUnexpectedExpression => 'มีเนื้อหาไม่คาดคิดที่นี่';

  @override
  String get cfgMsgConfigUnexpectedFileKind => 'ไฟล์นี้ไม่ใช่ประเภทที่คาดไว้';

  @override
  String get cfgMsgConfigUnexpectedSemicolon =>
      'มีเครื่องหมายเซมิโคลอนที่ไม่คาดคิดตรงนี้';

  @override
  String get cfgMsgConfigUnexpectedStatement => 'มีคำสั่งที่ไม่คาดคิดตรงนี้';

  @override
  String get cfgMsgConfigUnexpectedTarget =>
      'รายการนี้ชี้ไปยังสิ่งที่ไม่คาดคิด';

  @override
  String get cfgMsgConfigUnknownReposConfAttribute =>
      'การตั้งค่าแหล่งที่มานี้ไม่ถูกยอมรับ';

  @override
  String get cfgMsgConfigUnknownVariable => 'การตั้งค่านี้ไม่ถูกยอมรับ';

  @override
  String get cfgMsgConfigUnsupportedPath => 'ไฟล์นี้ไม่รองรับ';

  @override
  String get diagPermissionNetwork =>
      'แอปนี้ต้องการการเข้าถึงอินเทอร์เน็ตเพื่อตรวจสอบการอัปเดต อนุญาตการเข้าถึงเครือข่ายสำหรับแหล่งที่มาของมัน';

  @override
  String get diagPermissionGeneric =>
      'แอปนี้ต้องการสิทธิ์ที่ยังไม่ได้รับอนุญาต';

  @override
  String get diagSourceNotFound => 'แหล่งที่มาของการอัปเดตไม่สามารถหาพบแอปนี้';

  @override
  String get diagSourceHttpError =>
      'ไม่สามารถเข้าถึงแหล่งที่มาของการอัปเดตหรือเกิดข้อผิดพลาด';

  @override
  String get diagGeneric => 'UpgradeAll พบปัญหาในขณะตรวจสอบแอปนี้';

  @override
  String get channelStable => 'เสถียร';

  @override
  String get channelBeta => 'เบต้า';

  @override
  String get channelPrerelease => 'ตัวอย่าง';

  @override
  String get severityCritical => 'รุนแรง';

  @override
  String get severityHigh => 'สูง';

  @override
  String get severityMedium => 'ปานกลาง';

  @override
  String get severityLow => 'ต่ำ';

  @override
  String get logLevelTrace => 'ติดตาม';

  @override
  String get logLevelDebug => 'ดีบัก';

  @override
  String get logLevelInfo => 'ข้อมูล';

  @override
  String get logLevelWarn => 'เตือน';

  @override
  String get logLevelError => 'ข้อผิดพลาด';

  @override
  String get autogenTitle => 'เพิ่มแอปโดยอัตโนมัติ';

  @override
  String get autogenPreviewInstalled => 'ค้นหาแอปบนอุปกรณ์นี้';

  @override
  String get autogenRefreshFdroid => 'รีเฟรชแค็ตตาล็อก F-Droid';

  @override
  String get autogenPreviewFdroid => 'ตรงกับ F-Droid';

  @override
  String get autogenBridgeUnavailable =>
      'การเพิ่มแอปอัตโนมัติไม่สามารถใช้ได้กับการเชื่อมต่อนี้';

  @override
  String get autogenWorking => 'กำลังดำเนินการ…';

  @override
  String autogenFdroidStatus(String source, int apps, int releases) {
    return 'รายชื่อแอป F-Droid ($source): $apps แอป, $releases รุ่น';
  }

  @override
  String autogenCacheKey(String key) {
    return 'แคตตาล็อกที่บันทึก: $key';
  }

  @override
  String autogenScanStats(int seen, int returned, int system, int self) {
    return 'ตรวจสอบแล้ว $seen แอป, เก็บไว้ $returned, ข้าม $system แอประบบและตัว UpgradeAll เอง ($self)';
  }

  @override
  String get autogenCandidates => 'สามารถเพิ่มได้';

  @override
  String get autogenSkipped => 'ข้าม';

  @override
  String get autogenDiagnostics => 'ปัญหา';

  @override
  String get autogenGithubSection => 'สร้างจากที่เก็บ GitHub';

  @override
  String get autogenGithubOwner => 'เจ้าของ GitHub';

  @override
  String get autogenGithubRepo => 'ที่เก็บ GitHub';

  @override
  String get autogenAndroidPackage => 'ชื่อแพ็กเกจ Android';

  @override
  String get autogenDisplayName => 'ชื่อที่จะแสดง (ไม่จำเป็น)';

  @override
  String get autogenPreviewGithub => 'ดูตัวอย่างแอป GitHub';

  @override
  String get autogenGithubIncomplete =>
      'กรอกเจ้าของ ที่เก็บ และชื่อแพ็กเกจ Android';

  @override
  String get autogenFailed => 'ไม่สามารถเพิ่มแอปได้';

  @override
  String get autogenConfirmTitle => 'ต้องการเพิ่มแอปเหล่านี้หรือไม่?';

  @override
  String autogenTargetRepo(String repo) {
    return 'บันทึกไปที่: $repo';
  }

  @override
  String get apply => 'เพิ่ม';

  @override
  String get setupInstalledTitle => 'ตั้งค่าแอปที่ติดตั้งแล้ว';

  @override
  String setupPreviewUnavailable(String error) {
    return 'ไม่สามารถโหลดรายชื่อแอปที่ติดตั้งได้: $error';
  }

  @override
  String setupApplyFailed(String error) {
    return 'ไม่สามารถบันทึกการเลือกของคุณได้: $error';
  }

  @override
  String get setupInstalledFallback => 'ติดตั้งบนอุปกรณ์นี้';

  @override
  String get setupTrackSelected => 'ติดตามแอปที่เลือก';

  @override
  String get setupApplying => 'กำลังบันทึก…';

  @override
  String get migrationTitle => 'นำเข้าจากเวอร์ชันเก่า';

  @override
  String get migrationFailed => 'การนำเข้าจากเวอร์ชันเก่าล้มเหลว';

  @override
  String get migrationPreparing => 'กำลังเตรียมฐานข้อมูลแอปเก่า';

  @override
  String get migrationNoDatabase => 'ไม่พบข้อมูลเวอร์ชันเก่า';

  @override
  String get migrationAlreadyDone => 'เวอร์ชันเก่าได้ถูกนำเข้าแล้ว';

  @override
  String migrationImported(int count) {
    return 'การย้ายข้อมูลแบบเก่าได้ถูกนำเข้าแล้ว $count ระเบียน';
  }

  @override
  String migrationTrackedAfter(int count) {
    return '$count แอปที่ติดตามหลังจากการนำเข้า';
  }

  @override
  String migrationMissingDefinition(String id) {
    return 'ไม่พบข้อมูลแอปสำหรับ $id';
  }

  @override
  String get migrationStart => 'เริ่มนำเข้า';

  @override
  String get migrationRunning => 'กำลังนำเข้า…';

  @override
  String get migrationBridgeUnavailable =>
      'การนำเข้าจากเวอร์ชันเก่าไม่พร้อมใช้งานบนการเชื่อมต่อนี้';

  @override
  String get migrationReady => 'นำแอปที่คุณติดตามใน UpgradeAll 0.x มา';

  @override
  String get migrationReports => 'ผลการนำเข้า';

  @override
  String migrationReportImported(String message, int count) {
    return '$message • นำเข้าแล้ว $count';
  }

  @override
  String migrationWarning(String message) {
    return 'หมายเหตุ: $message';
  }

  @override
  String get taskInstallAndroidOnly => 'การติดตั้งใช้ได้เฉพาะในแอป Android';

  @override
  String get taskInstalling => 'กำลังติดตั้ง…';

  @override
  String get taskChooseSaveLocation => 'เลือกที่สำหรับบันทึก…';

  @override
  String get taskOpening => 'กำลังเปิด…';

  @override
  String get taskMoreInstallOptions => 'ตัวเลือกการติดตั้งเพิ่มเติม';

  @override
  String get taskSaveTo => 'บันทึกไปที่…';

  @override
  String get taskOpenWith => 'เปิดด้วยแอปอื่น';

  @override
  String get taskWorking => 'กำลังดำเนินการ…';

  @override
  String get taskInstall => 'ติดตั้ง';

  @override
  String get taskSaved => 'บันทึกไปยังตำแหน่งที่เลือกแล้ว';

  @override
  String get taskModuleInstalled =>
      'โมดูลติดตั้งแล้ว รีสตาร์ทอุปกรณ์ของคุณเพื่อเปิดใช้งาน';

  @override
  String get taskInstalled => 'ติดตั้งเรียบร้อยแล้ว';

  @override
  String get taskOpened => 'เปิดด้วยแอปอื่นเรียบร้อยแล้ว';

  @override
  String get taskSaveCancelled => 'ยกเลิกการบันทึก';

  @override
  String get taskInstallCancelled => 'ยกเลิกการติดตั้ง';

  @override
  String get taskSaveFailed => 'บันทึกล้มเหลว';

  @override
  String get taskOpenFailed => 'การเปิดล้มเหลว';

  @override
  String get taskInstallFailed => 'การติดตั้งล้มเหลว';

  @override
  String taskFailureDetail(String prefix, String detail) {
    return '$prefix: $detail';
  }

  @override
  String get show => 'แสดง';

  @override
  String get hide => 'ซ่อน';

  @override
  String get serverUnreachable =>
      'ไม่สามารถเข้าถึงเซิร์ฟเวอร์ได้ โปรดตรวจสอบการเชื่อมต่อและลองอีกครั้ง';

  @override
  String get errorDetailHidden => 'โปรดลองอีกครั้ง';

  @override
  String get autogenSkipDuplicate => 'แอปนี้ถูกระบุมากกว่าหนึ่งครั้ง';

  @override
  String get discoverInvalidReason => 'ไม่สามารถอ่านข้อมูลของแอปนี้ได้';

  @override
  String get setupCapCheckUpdates => 'ตรวจสอบการอัปเดต';

  @override
  String get setupCapDownload => 'ดาวน์โหลด';

  @override
  String get setupCapDownloadFree => 'ดาวน์โหลดแอปฟรี';

  @override
  String get setupCapDownloadPaid => 'ดาวน์โหลดแอปที่ต้องชำระเงิน';

  @override
  String get setupCapVersionHistory => 'ดูเวอร์ชันที่ผ่านมา';

  @override
  String get setupCapHigherRateLimit => 'จำกัดคำขอน้อยลง';

  @override
  String get setupCapPrivateProjects => 'เข้าถึงโครงการส่วนตัว';

  @override
  String get setupCapInstalledVersion => 'อ่านเวอร์ชันที่ติดตั้งแล้ว';

  @override
  String get setupCapInstallModule => 'ติดตั้งโมดูล';

  @override
  String get setupModeAnonymous => 'โดยไม่ต้องเข้าสู่ระบบ';

  @override
  String get setupModeAccount => 'เข้าสู่ระบบด้วยบัญชี';

  @override
  String get setupModeToken => 'รหัสเข้าถึง';

  @override
  String get setupModeCookie => 'เข้าสู่ระบบผ่านเบราว์เซอร์';

  @override
  String get setupModeWebLogin => 'เข้าสู่ระบบผ่านเว็บ';

  @override
  String get setupModeDispenser => 'บริการเข้าสู่ระบบแบบแชร์';

  @override
  String get setupModeRoot => 'ใช้สิทธิ์ root';

  @override
  String get setupModeFallback => 'สำรองข้อมูลการเข้าสู่ระบบ';

  @override
  String get setupPrefDispenserUrl => 'ที่อยู่บริการเข้าสู่ระบบแบบแชร์';

  @override
  String get autogenSourceCache => 'สำเนาที่บันทึกไว้';

  @override
  String get autogenSourceRefreshed => 'เพิ่งอัปเดต';

  @override
  String get autogenSourceStale => 'สำเนาที่เก่ากว่า';

  @override
  String get diagNotCheckedYet => 'ยังไม่ได้ตรวจสอบ';

  @override
  String get summaryNoTrackedApps => 'ยังไม่มีแอปที่ติดตาม';

  @override
  String get diagnosticDetails => 'รายละเอียด';

  @override
  String get diagnosticCopyDetails => 'คัดลอกรายละเอียด';

  @override
  String get backupTitle => 'สำรอง & กู้คืน';

  @override
  String get backupEntryBody =>
      'บันทึกการตั้งค่าและแอปที่ติดตามของคุณไปยังไฟล์หรือเซิร์ฟเวอร์ WebDAV หรือกู้คืน';

  @override
  String get permissionsTitle => 'สิทธิ์';

  @override
  String permissionsSummaryPending(int count) {
    return '$count รอการอนุมัติของคุณ';
  }

  @override
  String permissionsSummaryAllGranted(int count) {
    return 'ทั้งหมด $count อนุญาตแล้ว';
  }

  @override
  String get permissionsSummaryNone => 'ไม่มีสิ่งใดที่ต้องอนุมัติ';

  @override
  String get permissionsIntro =>
      'แหล่งข้อมูลและสคริปต์แอปจะขออนุญาตก่อนใช้งานเครือข่ายหรือรัน ให้อนุญาตเฉพาะสิ่งที่คุณเชื่อถือ';

  @override
  String get permissionsScriptsSection => 'สคริปต์แอป';

  @override
  String get permissionsSourcesSection => 'แหล่งที่มา';

  @override
  String get permissionAllowNetworkBody =>
      'อนุญาตให้สคริปต์อัปเดตภายในแอปเข้าถึงอินเทอร์เน็ต หากไม่อนุญาต แอปเหล่านั้นจะไม่สามารถตรวจสอบเวอร์ชันใหม่ได้';

  @override
  String permissionConnectHost(String host) {
    return 'เชื่อมต่อไปยัง $host';
  }

  @override
  String permissionUseSource(String name) {
    return 'ใช้แหล่ง $name';
  }

  @override
  String permissionInstallPackage(String package) {
    return 'ติดตั้ง $package';
  }

  @override
  String get permissionHookPostsync => 'รันสคริปต์หลังจากซิงค์';

  @override
  String get permissionHookRepoPostsync =>
      'รันสคริปต์จากรีโพซิทอรีหลังจากซิงค์';

  @override
  String permissionBridge(String name) {
    return 'ใช้การเชื่อมต่อ $name';
  }

  @override
  String get permissionGrantAction => 'อนุญาต';

  @override
  String get permissionsEmpty => 'ยังไม่มีการร้องขอสิทธิ์';

  @override
  String devicesCount(int count) {
    return '$count อุปกรณ์';
  }

  @override
  String get settingsBackgroundNotifications => 'พื้นหลัง & การแจ้งเตือน';

  @override
  String get settingsInstallation => 'การติดตั้ง';

  @override
  String backgroundSummaryEvery(String state, int hours) {
    return '$state · ทุก $hours ชม.';
  }

  @override
  String get backgroundSummaryOn => 'เปิด';

  @override
  String get backgroundSummaryOff => 'ปิด';

  @override
  String get backgroundSummaryAndroidOnly => 'ใช้งานได้บน Android';

  @override
  String get installerSystemName => 'ตัวติดตั้งระบบ';

  @override
  String get installerShizukuName => 'Shizuku';

  @override
  String get installerRootName => 'Root';

  @override
  String get permissionBannerGranted => 'อนุญาตการเข้าถึงอินเทอร์เน็ต';

  @override
  String get permissionBannerManage => 'แตะเพื่อจัดการสิทธิ์';

  @override
  String get errorGeneric => 'มีบางอย่างผิดพลาด กรุณาลองอีกครั้ง';

  @override
  String errorRepositoryNotSynced(String repo) {
    return 'รีโพซิทอรี $repo ยังไม่ได้ซิงค์ ซิงค์จาก ค้นพบแอป แล้วลองอีกครั้ง';
  }

  @override
  String get errorRepositoryNotSyncedUnknown =>
      'รีโพซิทอรียังไม่ได้ซิงค์ ซิงค์จาก ค้นพบแอป แล้วลองอีกครั้ง';

  @override
  String get errorRepoSyncGitUnavailable =>
      'ไม่สามารถดาวน์โหลดรีโพซิทอรีได้เพราะ Git ไม่พร้อมใช้งานบนอุปกรณ์นี้';

  @override
  String get errorNetworkFailed =>
      'ไม่สามารถเชื่อมต่อเครือข่ายได้ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get errorGithubRateLimited =>
      'ถึงขีดจำกัดอัตราการใช้ GitHub API เพิ่มโทเค็น GitHub ใน Sources หรือรอลองใหม่ภายหลัง';

  @override
  String get errorSourceAuthRequired =>
      'แหล่งอัปเดตต้องมีการยืนยันตัวตน ตรวจสอบบัญชีหรือโทเค็นใน Sources';

  @override
  String get errorInvalidProxy =>
      'URL ของพร็อกซี่ HTTP ที่ตั้งค่าไม่ถูกต้อง ตรวจสอบการตั้งค่าพร็อกซี่ของคุณ';

  @override
  String get errorTlsFailed =>
      'การเชื่อมต่อที่ปลอดภัย (TLS/ใบรับรอง) ล้มเหลว ตรวจสอบเครือข่าย นาฬิการะบบ หรือการตั้งค่า TLS';

  @override
  String discoverSyncFailedBanner(String alias, String error) {
    return 'ไม่สามารถซิงค์ได้ $alias. $error';
  }

  @override
  String get discoverSyncFailedUnknown =>
      'การซิงค์ไม่เสร็จสมบูรณ์ ดังนั้นไม่มีแอปที่ดาวน์โหลด ลองอีกครั้ง';

  @override
  String get autogenApply => 'เพิ่มแอปทั้งหมดที่ระบุ';

  @override
  String autogenApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count เพิ่มแอปแล้ว',
      one: 'เพิ่มแอป 1 แอป',
    );
    return '$_temp0';
  }

  @override
  String get autogenPackagesToWrite => 'แอปที่จะเพิ่ม:';

  @override
  String get autogenApplyAction => 'เพิ่ม';

  @override
  String autogenSkipCovered(String repo) {
    return 'มีให้บริการแล้วโดย $repo คุณสามารถติดตามแอปนั้นแทน';
  }

  @override
  String get autogenSkipCoveredUnknown =>
      'มีแหล่งข้อมูลอื่นให้แล้ว คุณสามารถติดตามแอปนั้นแทน';

  @override
  String get autogenSkipOther => 'ข้าม';

  @override
  String get autogenOpenExisting => 'เปิด';

  @override
  String get autogenTrackFailed => 'ไม่สามารถติดตามแอปนี้ได้ ลองอีกครั้ง';

  @override
  String get fdroidRefreshNeedsPermission =>
      'การรีเฟรชแค็ตตาล็อก F-Droid ต้องได้รับอนุญาตให้ใช้ F-Droid และเชื่อมต่อไปยัง f-droid.org';

  @override
  String get autogenCandidatesTitle => 'แอปที่คุณสามารถเพิ่มได้';

  @override
  String get webSignInTitle => 'เข้าสู่ระบบ UpgradeAll';

  @override
  String get webSignInBody =>
      'ใส่โทเค็นการเข้าถึงที่ตั้งค่าไว้บนเซิร์ฟเวอร์นี้';

  @override
  String get webSignInTokenLabel => 'โทเค็นการเข้าถึง';

  @override
  String get webSignInTokenHint => 'วางโทเค็นเซิร์ฟเวอร์ของคุณ';

  @override
  String get webSignInTokenRequired => 'กรุณาใส่โทเค็นการเข้าถึงเซิร์ฟเวอร์';

  @override
  String get webSignInAction => 'เข้าสู่ระบบ';

  @override
  String get webSignOutAction => 'ออกจากระบบ';

  @override
  String get statusUnknown => 'ไม่ทราบ';

  @override
  String get statusUnknownLine => 'เวอร์ชันที่ติดตั้งไม่ทราบ';

  @override
  String unknownStatusWithLatestLine(String latest) {
    return 'ล่าสุด $latest · เวอร์ชันที่ติดตั้งไม่ทราบ';
  }

  @override
  String get sectionStatusUnknown => 'สถานะไม่ทราบ';

  @override
  String statusUnknownSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count แพ็กเกจมีสถานะไม่ทราบ',
      one: '1 แพ็กเกจมีสถานะไม่ทราบ',
    );
    return '$_temp0';
  }

  @override
  String get webStaleDataTitle => 'กำลังแสดงข้อมูลที่บันทึกไว้';

  @override
  String webStaleDataBody(String error) {
    return 'ไม่สามารถรีเฟรชจากเซิร์ฟเวอร์ได้ แตะเพื่อลองอีกครั้ง $error';
  }

  @override
  String get webRetryAction => 'ลองใหม่';

  @override
  String get webSignInUnauthorized =>
      'โทเค็นนั้นไม่ได้รับการยอมรับ ตรวจสอบโทเค็นการเข้าถึงที่เซิร์ฟเวอร์ตั้งไว้';

  @override
  String get webSignInForbidden =>
      'เซิร์ฟเวอร์นี้ไม่อนุญาตการเชื่อมต่อจากที่อยู่เครือข่ายของคุณ';

  @override
  String get backupConfirmTitle => 'กู้คืนข้อมูลสำรองหรือไม่?';

  @override
  String backupConfirmBody(String source, int count, String created) {
    return '$source มี $count ไฟล์$created.\n\nการกู้คืนจะเขียนทับไฟล์การตั้งค่าที่ตรงกันบนอุปกรณ์นี้ ส่วนไฟล์ที่ไม่มีในข้อมูลสำรองจะยังคงอยู่';
  }

  @override
  String backupConfirmCreated(String date) {
    return ' (สร้างเมื่อ $date)';
  }

  @override
  String backupConfirmLocalRecipes(int count) {
    return 'ไฟล์แพ็กเกจภายในเครื่องหรือไฟล์ที่สร้างขึ้น: $count';
  }

  @override
  String get backupConfirmScriptsWarning =>
      'คำเตือน: การสำรองข้อมูลนี้รวมถึงสคริปต์ที่สามารถรันภายใน UpgradeAll:';

  @override
  String backupConfirmPermissions(int count) {
    return 'การให้สิทธิ์ในสำรองข้อมูลนี้ ($count):';
  }

  @override
  String get backupConfirmRestorePermissions =>
      'กู้คืนการให้สิทธิ์เหล่านี้ด้วย';

  @override
  String get backupCancel => 'ยกเลิก';

  @override
  String get backupRestoreAction => 'กู้คืน';

  @override
  String get backupSourceDefault => 'ข้อมูลสำรอง';

  @override
  String backupWarningsTitle(int count) {
    return 'หมายเหตุ ($count):';
  }

  @override
  String backupRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ไฟล์',
      one: '1 ไฟล์',
    );
    return 'กู้คืนแล้ว $_temp0.';
  }

  @override
  String backupRestoredSkipped(int count, String skipped) {
    return 'กู้คืนแล้ว $count ไฟล์. ถูกข้าม: $skipped.';
  }

  @override
  String backupSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ไฟล์',
      one: '1 ไฟล์',
    );
    return 'การสำรองข้อมูลถูกบันทึก ($_temp0).';
  }

  @override
  String backupTooLarge(int limit) {
    return 'ขนาดสำรองข้อมูลใหญ่เกินไปสำหรับการบันทึกหรือกู้คืน (จำกัด $limit MB).';
  }

  @override
  String get backupPermissionsNotRestored =>
      'การให้สิทธิ์ไม่ได้ถูกกู้คืน. สิทธิ์ปัจจุบันของคุณบนอุปกรณ์นี้ถูกเก็บไว้';

  @override
  String get backupFilePermissions => 'การให้สิทธิ์';

  @override
  String get backupFileSources => 'การตั้งค่าต้นทางแอป';

  @override
  String get backupFileTrackedApps => 'แอปที่ติดตาม';

  @override
  String backupWarningItem(String file, String message) {
    return '$file: $message';
  }

  @override
  String get backupKeptCredentials =>
      'เก็บข้อมูลการเข้าสู่ระบบที่บันทึกไว้แล้วบนอุปกรณ์นี้';

  @override
  String get backupRemovedCredentials =>
      'ลบข้อมูลการเข้าสู่ระบบเนื่องจากสำรองข้อมูลไม่รวมข้อมูลลับ. คุณอาจต้องป้อนข้อมูลเหล่านี้อีกครั้งหลังจากการกู้คืน';

  @override
  String get backupPossibleSecret =>
      'ไฟล์นี้อาจมีโทเค็นเข้าถึงลับ. เก็บสำรองข้อมูลให้เป็นส่วนตัวและย้ายโทเค็นไปยังที่เก็บที่ปลอดภัย';

  @override
  String get backupPortableSources =>
      'ปรับตำแหน่งที่บันทึกของแหล่งที่มาของแอปเพื่อให้สามารถใช้สำรองนี้บนอุปกรณ์อื่นได้';

  @override
  String get backupSkippedLink =>
      'ลิงก์นี้ไปยังไฟล์หรือโฟลเดอร์อื่นไม่ได้ถูกสำรอง';

  @override
  String get backupSkippedBinary =>
      'ไฟล์นี้ไม่ได้ถูกสำรองเพราะไม่ใช่ไฟล์ข้อความ';

  @override
  String get backupWarningUnknown =>
      'มีปัญหากับบางส่วนของการสำรองนี้ ตรวจสอบการตั้งค่าการสำรองและการกู้คืนของคุณ';

  @override
  String get backupUnknownDate => 'วันที่ไม่ทราบ';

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
      'ยืนยันการติดตั้งที่ยังไม่ได้ตรวจสอบ';

  @override
  String get taskInstallUnverifiedBody =>
      'APK นี้ไม่มีค่าแสตมป์ตรวจสอบที่เผยแพร่และไม่ได้รับการตรวจสอบว่าดาวน์โหลดผ่าน HTTPS ทำต่อได้เฉพาะเมื่อคุณเชื่อถือแหล่งที่มา';

  @override
  String get taskInstallUnverifiedConfirm => 'ติดตั้งต่อไป';

  @override
  String get taskInstallErrorUnverifiedConfirmationRequired =>
      'ต้องยืนยันเนื่องจาก APK นี้ไม่มีค่าแสตมป์ตรวจสอบและไม่ได้ยืนยันผ่าน HTTPS';

  @override
  String get taskInstallErrorPlanMissing =>
      'ไม่สามารถติดตั้งการดาวน์โหลดนี้โดยตรง ใช้ “เปิดด้วยแอปอื่น” หรือ “บันทึกไปยัง…”';

  @override
  String get taskInstallErrorSha256Mismatch =>
      'ไฟล์ที่ดาวน์โหลดล้มเหลวในการตรวจสอบ กรุณาดาวน์โหลดอีกครั้ง';

  @override
  String get taskInstallErrorArtifactMissing =>
      'ไฟล์ที่ดาวน์โหลดไม่มีให้ใช้งานอีกต่อไป กรุณาดาวน์โหลดอีกครั้ง';

  @override
  String get taskInstallErrorArtifactChanged =>
      'ไฟล์ที่ดาวน์โหลดมีการเปลี่ยนแปลงหลังจากดาวน์โหลด กรุณาดาวน์โหลดใหม่อีกครั้ง';

  @override
  String get taskInstallErrorTaskNotReady =>
      'การดาวน์โหลดนี้ไม่ได้รอดำเนินการติดตั้งอีกต่อไป';

  @override
  String get taskInstallErrorPermissionRequired =>
      'อนุญาตให้ UpgradeAll ติดตั้งแอปที่ไม่รู้จักในการตั้งค่าระบบ จากนั้นลองอีกครั้ง';

  @override
  String get taskInstallErrorPackageMismatch =>
      'APK นี้ไม่ตรงกับชื่อแพ็กเกจของแอปที่ติดตามและถูกปฏิเสธ';

  @override
  String get taskInstallErrorInvalidArtifact =>
      'ไฟล์ที่ดาวน์โหลดไม่ใช่แพ็กเกจ APK ที่ถูกต้อง';

  @override
  String get taskInstallErrorNoHandler =>
      'ไม่มีแอปใดในอุปกรณ์นี้ที่สามารถเปิดไฟล์นี้ได้';

  @override
  String get taskInstallErrorRootUnavailable =>
      'ไม่สามารถเข้าถึง Root ได้ เลือกตัวติดตั้งอื่นในการตั้งค่า';

  @override
  String get taskInstallErrorShizukuUnavailable =>
      'Shizuku ไม่สามารถใช้งานหรือไม่ได้รับอนุญาต เปิด Shizuku หรือเลือกตัวติดตั้งอื่นในการตั้งค่า';

  @override
  String get taskOpenWithoutPlanTitle => 'เปิดด้วยแอปอื่นไหม?';

  @override
  String get taskOpenWithoutPlanBody =>
      'UpgradeAll ไม่สามารถติดตั้งไฟล์นี้โดยตรง คุณสามารถลองเปิดด้วยแอปอื่นได้ ดำเนินการต่อเฉพาะเมื่อคุณเชื่อถือแหล่งที่มา';

  @override
  String get taskOpenWithoutPlanConfirm => 'เปิดด้วยแอปอื่น';

  @override
  String get taskOpenCancelled => 'ยกเลิกการเปิด';

  @override
  String get taskInstallPermissionTitle => 'อนุญาตให้ UpgradeAll ติดตั้งแอป';

  @override
  String get taskInstallPermissionBody =>
      'Android ต้องได้รับอนุญาตจากคุณก่อนที่ UpgradeAll จะสามารถติดตั้งแอป เปิดการตั้งค่าและเปิดใช้งาน \"อนุญาตจากแหล่งนี้\" เมื่อคุณกลับมา การติดตั้งจะดำเนินต่อ';

  @override
  String get taskInstallOpenPermissionSettings => 'เปิดการตั้งค่า';

  @override
  String get taskInstallPermissionStillDenied =>
      'UpgradeAll ยังคงไม่ได้รับอนุญาตให้ติดตั้งแอป คุณสามารถเปิดการตั้งค่าอีกครั้งหรือบันทึกไฟล์';

  @override
  String get taskInstallPermissionSettingsFailed =>
      'ไม่สามารถเปิดการตั้งค่า Android ได้ อนุญาตให้ UpgradeAll ติดตั้งแอปที่ไม่รู้จักในระบบการตั้งค่า จากนั้นลองอีกครั้ง';

  @override
  String get setupReviewPermissions => 'ตรวจสอบสิทธิ์';

  @override
  String get downloadAction => 'ดาวน์โหลด';

  @override
  String updateCheckReadyToDownload(String version) {
    return 'เวอร์ชันล่าสุด $version พร้อมดาวน์โหลด';
  }

  @override
  String get updateCheckDownloadReady => 'อัปเดตพร้อมดาวน์โหลด';

  @override
  String get updateCheckUpToDate => 'เป็นเวอร์ชันล่าสุดแล้ว';

  @override
  String get updateCheckNoCandidates => 'ไม่พบเวอร์ชันที่ดาวน์โหลดได้';

  @override
  String permissionsRequiredCount(int count) {
    return '$count สิทธิ์ที่ต้องการ';
  }

  @override
  String get submittedTask => 'เพิ่มไปยังงานของคุณแล้ว';

  @override
  String get permissionsGranted => 'อนุญาตสิทธิ์แล้ว';

  @override
  String updateChecksFailed(int failed, int total, String detail) {
    return 'ไม่สามารถตรวจสอบได้ $failed ของ $total แอป $detail';
  }

  @override
  String get installAvailability => 'วิธีอื่นในการติดตั้ง';

  @override
  String get httpTimeoutTitle => 'หมดเวลาการร้องขอ';

  @override
  String get httpTimeoutBody =>
      'กำหนดเวลารอให้แหล่งข้อมูลตอบ ลอง 60 วินาทีบนการเชื่อมต่อที่ช้า';

  @override
  String get httpTimeoutUnit => 'วินาที';

  @override
  String get httpTimeoutInvalid => 'อย่างน้อย 1';

  @override
  String httpTimeoutSeconds(int seconds) {
    return '$seconds วินาที';
  }

  @override
  String get sourcesAccess => 'สิทธิ์ & อุปกรณ์';

  @override
  String get webdavSaveFailed => 'ไม่สามารถบันทึกการตั้งค่า WebDAV ได้';

  @override
  String get webSignInUnreachable =>
      'ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้ โปรดตรวจสอบว่าเซิร์ฟเวอร์กำลังทำงานและลองอีกครั้ง';

  @override
  String get autogenPasteUrlBody => 'กรอกฟอร์มจากลิงก์ GitHub หรือ GitLab';

  @override
  String get addPackageUnknownBody =>
      'ตรวจสอบลิงก์ หรือติดตั้งแอปด้วยวิธีอื่นด้านล่าง';

  @override
  String get settingsNetworkTls => 'เซิร์ฟเวอร์ เครือข่าย & TLS';

  @override
  String get settingsNetworkTlsBody =>
      'ลำดับความเชื่อถือใบรับรอง ใบรับรอง CA แบบกำหนดเอง และเซิร์ฟเวอร์ RPC ท้องถิ่น';

  @override
  String get networkTlsTitle => 'เซิร์ฟเวอร์ เครือข่าย & TLS';

  @override
  String get tlsSectionTitle => 'TLS & ใบรับรอง';

  @override
  String get tlsPriorityTitle => 'ลำดับความเชื่อถือใบรับรอง';

  @override
  String get tlsPriorityBody =>
      'เลือกว่าจะเชื่อถือใบรับรองของระบบปฏิบัติการ (รวมถึง CA ส่วนตัว) ก่อน หรือเชื่อถือใบรับรองรากในตัวก่อน';

  @override
  String get tlsPrioritySystem => 'ระบบก่อน';

  @override
  String get tlsPriorityBuiltin => 'ในตัวก่อน';

  @override
  String get tlsExtraCaTitle => 'ใบรับรอง CA แบบกำหนดเอง';

  @override
  String get tlsExtraCaBody =>
      'เพิ่มเส้นทางไฟล์ใบรับรอง PEM หรือ DER ที่เชื่อถือสำหรับคำขอ HTTPS';

  @override
  String get tlsExtraCaEmpty => 'ยังไม่มีการตั้งค่าใบรับรอง CA แบบกำหนดเอง';

  @override
  String get tlsExtraCaAdd => 'เพิ่มเส้นทางใบรับรอง';

  @override
  String get tlsExtraCaAddTitle => 'เพิ่มใบรับรอง CA แบบกำหนดเอง';

  @override
  String get tlsExtraCaPathLabel => 'เส้นทางไฟล์ใบรับรอง';

  @override
  String get tlsExtraCaPathHint => 'เช่น /etc/ssl/certs/my-ca.pem';

  @override
  String get tlsExtraCaPathInvalid => 'ป้อนเส้นทางไฟล์ใบรับรองที่ถูกต้อง';

  @override
  String get tlsSaveAction => 'บันทึกการตั้งค่า TLS';

  @override
  String get tlsSaved => 'การตั้งค่า TLS ถูกบันทึกแล้ว';

  @override
  String get serverSectionTitle => 'เซิร์ฟเวอร์ RPC ท้องถิ่น';

  @override
  String get serverUnavailableNote =>
      'การควบคุมเซิร์ฟเวอร์ RPC ท้องถิ่นจะสามารถใช้งานได้ก็ต่อเมื่อรันกับอินสแตนซ์ getter ท้องถิ่น';

  @override
  String serverStatusRunning(String address) {
    return 'กำลังรันบน $address';
  }

  @override
  String get serverStatusStopped => 'หยุด';

  @override
  String get serverStartAction => 'เริ่ม';

  @override
  String get serverStopAction => 'หยุด';

  @override
  String get serverExposeTitle => 'เปิดเผยบนเครือข่ายท้องถิ่น';

  @override
  String get serverExposeBody =>
      'ฟังบนอินเทอร์เฟซเครือข่ายทั้งหมด (0.0.0.0) แทนที่จะเป็นเฉพาะ localhost';

  @override
  String get serverAdvancedToggle => 'ที่อยู่ขั้นสูง & โทเค็น';

  @override
  String get serverBindLabel => 'ผูกที่อยู่ (ไม่จำเป็น)';

  @override
  String get serverBindHint => '127.0.0.1:7420 หรือ 0.0.0.0:7420';

  @override
  String get serverBindInvalid =>
      'ป้อนที่อยู่ host:port ที่ถูกต้อง (เช่น 127.0.0.1:7420 หรือ [::1]:7420)';

  @override
  String get serverTokenLabel => 'โทเค็นการยืนยันร่วม (ไม่จำเป็น)';

  @override
  String get serverTokenHint => 'ปล่อยให้ว่างเพื่อเก็บโทเค็นปัจจุบัน';

  @override
  String get serverTokenConfigured => 'ได้ตั้งค่าโทเค็นการยืนยันร่วมแล้ว';

  @override
  String get serverTokenClear => 'ล้างโทเค็น';

  @override
  String get serverAllowlistTitle => 'จำกัดโดยรายการอนุญาต IP';

  @override
  String get serverAllowlistBody =>
      'รับการเชื่อมต่อ RPC เฉพาะจากที่อยู่ IP หรือช่วง CIDR ที่ระบุเท่านั้น';

  @override
  String get serverAllowlistEmpty => 'ยังไม่มี IP ที่อนุญาตเพิ่ม';

  @override
  String get serverAllowlistAdd => 'เพิ่ม IP หรือ subnet';

  @override
  String get serverAllowlistAddTitle => 'เพิ่ม IP หรือ CIDR ที่อนุญาต';

  @override
  String get serverAllowlistInputLabel => 'ที่อยู่ IP หรือ CIDR';

  @override
  String get serverAllowlistInputHint => '192.168.1.0/24 หรือ 10.0.0.5';

  @override
  String get serverAllowlistInvalid =>
      'ป้อนที่อยู่ IPv4/IPv6 หรือช่วง CIDR ที่ถูกต้อง';

  @override
  String get serverSaveAction => 'บันทึกการตั้งค่าเซิร์ฟเวอร์';

  @override
  String get serverSaved => 'การตั้งค่าเซิร์ฟเวอร์ถูกบันทึกแล้ว';

  @override
  String get serverSavedRestartNote =>
      'การตั้งค่าเซิร์ฟเวอร์ถูกบันทึกแล้ว รีสตาร์ทเซิร์ฟเวอร์เพื่อใช้การเปลี่ยนแปลง';

  @override
  String get backupConfirmPreferences =>
      'รวมถึงการตั้งค่าแอป (ธีม ภาษา ระยะหมดเวลา) รหัสผ่านและโทเค็นจะไม่เคยถูกรวม';

  @override
  String get backupReplaceModeTitle => 'แทนที่การกำหนดค่าที่มีอยู่';

  @override
  String get backupReplaceModeBody =>
      'ลบไฟล์การกำหนดค่าท้องถิ่นที่ไม่มีอยู่ในการสำรองข้อมูลนี้ ปล่อยไว้เพื่อผสานอย่างปลอดภัย';

  @override
  String get backupReplaceConfirmTitle => 'แทนที่การกำหนดค่าที่มีอยู่หรือไม่?';

  @override
  String get backupReplaceConfirmBody =>
      'การดำเนินการนี้จะลบไฟล์การกำหนดค่าท้องถิ่นที่ไม่มีอยู่ในการสำรองข้อมูล รหัสผ่านและโทเค็นจะไม่ได้รับผลกระทบ ดำเนินการต่อหรือไม่?';

  @override
  String get backupReplaceConfirmAction => 'แทนที่และกู้คืน';

  @override
  String backupRemovedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ลบแล้ว $count ไฟล์พิเศษ',
      one: 'ลบไฟล์พิเศษ 1 ไฟล์',
    );
    return '$_temp0';
  }

  @override
  String get backupPreferencesRestored => 'การตั้งค่าแอปถูกกู้คืนแล้ว';

  @override
  String get webdavDesktopPasswordNote =>
      'บนเดสก์ท็อป รหัสผ่าน WebDAV จะถูกเก็บไว้ในหน่วยความจำสำหรับเซสชันนี้และจะไม่ถูกรวมในการสำรองข้อมูล';

  @override
  String get backupConfirmOtherPermission => 'สิทธิ์อื่น ๆ';

  @override
  String get readyToInstall => 'พร้อมติดตั้ง';

  @override
  String get abiMismatchTitle => 'สถาปัตยกรรมของแพ็กเกจผิดพลาด';

  @override
  String abiMismatchAndroid(String abi, String abis) {
    return 'แพ็กเกจ UpgradeAll นี้ไม่มีไลบรารี getter สำหรับสถาปัตยกรรมของอุปกรณ์นี้. สถาปัตยกรรมของอุปกรณ์: $abi (รองรับ: $abis). ดาวน์โหลดไฟล์ APK ของ UpgradeAll สำหรับ $abi, หรือไฟล์ APK สากล.';
  }

  @override
  String abiMismatchLinux(String arch) {
    return 'แพ็กเกจ UpgradeAll นี้ไม่ตรงกับสถาปัตยกรรมของอุปกรณ์นี้ ดังนั้น getter จึงไม่สามารถเริ่มได้. สถาปัตยกรรมของอุปกรณ์: $arch. ดาวน์โหลด UpgradeAll-$arch.AppImage.';
  }

  @override
  String get discoverAppsAction => 'ค้นหาแอป';

  @override
  String get sourcesManagementTooltip => 'จัดการแหล่งที่มา';

  @override
  String get libraryLastCheckedJustNow => 'ตรวจสอบล่าสุด: เมื่อสักครู่';

  @override
  String libraryLastCheckedMinutes(int minutes) {
    return 'ตรวจสอบล่าสุด: $minutes นาทีที่แล้ว';
  }

  @override
  String libraryLastCheckedHours(int hours) {
    return 'ตรวจสอบล่าสุด: $hours ชั่วโมงที่แล้ว';
  }

  @override
  String get libraryLastCheckedNotYet => 'ยังไม่ได้ตรวจสอบ';

  @override
  String libraryInProgressHeader(int count) {
    return 'กำลังดำเนินการ - $count';
  }

  @override
  String libraryUpdatesAvailableBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'มี $count การอัปเดต',
      one: 'มี 1 การอัปเดต',
    );
    return '$_temp0';
  }

  @override
  String libraryUpToDateHeader(int count) {
    return 'เป็นปัจจุบัน - $count';
  }

  @override
  String libraryAllAppsHeader(int count) {
    return 'แอป - $count';
  }

  @override
  String libraryRecentTasksHeader(int count) {
    return 'งานล่าสุด - $count';
  }

  @override
  String get librarySortName => 'เรียง: ชื่อ';

  @override
  String get librarySortStatus => 'เรียง: สถานะ';

  @override
  String get librarySortSource => 'เรียง: แหล่งที่มา';

  @override
  String get discoverSearchOrPasteHint =>
      'ค้นหาแอป หรือวาง URL ของ GitHub / GitLab / F-Droid';

  @override
  String get discoverDirectAddTitle => 'เพิ่มจาก URL หรือ ID ที่วาง';

  @override
  String get discoverDirectAddAction => 'เพิ่มเลย';

  @override
  String get discoverScanInstalledApps => 'สแกนแอปที่ติดตั้ง';

  @override
  String get discoverStarredTitle => 'คลังที่ติดดาว';

  @override
  String get discoverStarredEmpty => 'ไม่พบคลังที่ติดดาว';

  @override
  String get discoverStarredLoadMore => 'โหลดเพิ่มเติม';

  @override
  String get discoverStarredAdded => 'เพิ่มแล้ว';

  @override
  String get discoverStarredAdd => 'เพิ่ม';

  @override
  String discoverBindPatTitle(String provider) {
    return 'ผูกบัญชี $provider (PAT)';
  }

  @override
  String get discoverBindPatBody =>
      'ผูกโทเค็นแบบอ่านอย่างเดียวเพื่อดูคลังที่ติดดาวและเพิ่มโควตา API';

  @override
  String discoverBindPatRejectedBody(String provider) {
    return 'โทเค็นที่บันทึกไว้ถูก $provider ปฏิเสธ โปรดผูก PAT แบบอ่านอย่างเดียวใหม่';
  }

  @override
  String get discoverBindPatButton => 'ผูก PAT';

  @override
  String get discoverChangePatButton => 'อัปเดต PAT';

  @override
  String discoverCreatePatLink(String provider) {
    return 'สร้างโทเค็นอ่านอย่างเดียวบน $provider';
  }

  @override
  String get discoverPatFieldLabel => 'โทเค็นการเข้าถึงส่วนบุคคล (PAT)';

  @override
  String get discoverGitlabHostLabel => 'โฮสต์ GitLab (ไม่บังคับ)';

  @override
  String get discoverGitlabHostHint => 'https://gitlab.com';

  @override
  String discoverPatSaved(String provider) {
    return 'บันทึกโทเค็น $provider แล้ว';
  }

  @override
  String get tokenScopesCheckButton => 'ตรวจสิทธิ์';

  @override
  String tokenScopesDialogTitle(String provider) {
    return 'สิทธิ์ของโทเค็น $provider';
  }

  @override
  String get tokenScopesInfoTooltip => 'แสดง ID สิทธิ์ดิบ';

  @override
  String get tokenScopesRawIdsHeader => 'ID สิทธิ์ดิบ';

  @override
  String get tokenScopesAccountLabel => 'บัญชี';

  @override
  String get tokenScopesTokenNameLabel => 'ชื่อโทเค็น';

  @override
  String get tokenScopesTokenKindLabel => 'ประเภทโทเค็น';

  @override
  String get tokenScopesKindFineGrained => 'PAT แบบละเอียด';

  @override
  String get tokenScopesKindClassic => 'PAT แบบคลาสสิก';

  @override
  String get tokenScopesKindGitlab => 'GitLab PAT';

  @override
  String get tokenScopesRateLimitLabel => 'ขีดจำกัด API';

  @override
  String tokenScopesRateLimitValue(int remaining, int limit) {
    return 'เหลือ $remaining / $limit';
  }

  @override
  String get tokenScopesExpiresLabel => 'หมดอายุ';

  @override
  String get tokenScopesStatusLabel => 'สถานะ';

  @override
  String get tokenScopesStatusActive => 'ใช้งานอยู่';

  @override
  String get tokenScopesStatusRevoked => 'ถูกเพิกถอน';

  @override
  String get tokenScopesStatusInactive => 'ไม่ได้ใช้งาน';

  @override
  String get tokenScopesPermissionsHeader => 'สิทธิ์';

  @override
  String get tokenScopesStarredAccessGranted =>
      'อ่านคลังที่ติดดาว (ยืนยันแล้ว)';

  @override
  String get tokenScopesStarredAccessDenied =>
      'ไม่ได้รับสิทธิ์อ่านคลังที่ติดดาว';

  @override
  String get tokenScopesNoRawIds =>
      'ไม่มีส่วนหัว OAuth Scope ที่ระบุ (โทเค็นแบบละเอียด)';

  @override
  String get scopeDescReadApi => 'เข้าถึง API แบบอ่านอย่างเดียว';

  @override
  String get scopeDescApi => 'เข้าถึง API เต็มรูปแบบ (อ่าน/เขียน)';

  @override
  String get scopeDescReadUser => 'อ่านโปรไฟล์ผู้ใช้';

  @override
  String get scopeDescReadRepository => 'อ่านเนื้อหาคลัง';

  @override
  String get scopeDescReadRegistry => 'อ่านรีจิสทรีคอนเทนเนอร์';

  @override
  String get scopeDescRepo => 'ควบคุมคลังสาธารณะและส่วนตัวอย่างเต็มที่';

  @override
  String get scopeDescPublicRepo => 'เข้าถึงคลังสาธารณะ';

  @override
  String get scopeDescReadOrg => 'อ่านข้อมูลองค์กร';

  @override
  String get scopeDescReadPackages => 'อ่านแพ็กเกจ';

  @override
  String get scopeDescStarringRead => 'อ่านคลังที่ติดดาว';

  @override
  String get scopeDescPublicReadOnly => 'เข้าถึงคลังสาธารณะแบบอ่านอย่างเดียว';

  @override
  String get scopeDescOther => 'สิทธิ์อื่นๆ';

  @override
  String get sourceGroupAppStores => 'ร้านค้าแอป';

  @override
  String get sourceGroupCodeHosting => 'โฮสติ้งโค้ด';

  @override
  String get copiedToClipboard => 'คัดลอกไปยังคลิปบอร์ดแล้ว';

  @override
  String get checkUpdates => 'ตรวจสอบการอัปเดต';

  @override
  String get taskInstallOpenSettings => 'เปิดการตั้งค่า';

  @override
  String get libraryEmptyTitle => 'ยังไม่มีแอปที่ติดตาม';

  @override
  String get unsavedChangesTitle => 'มีการเปลี่ยนแปลงที่ยังไม่ได้บันทึก';

  @override
  String get unsavedChangesBody =>
      'คุณต้องการบันทึกการเปลี่ยนแปลงก่อนออกหรือไม่?';

  @override
  String get unsavedChangesSaveAndLeave => 'บันทึกแล้วออก';

  @override
  String get unsavedChangesDiscardAndLeave => 'ไม่บันทึกและออก';

  @override
  String get unsavedChangesKeepEditing => 'แก้ไขต่อ';

  @override
  String get sectionUnusedDependencies => 'Unused dependencies';

  @override
  String unusedDependenciesCount(int count) {
    return 'Unused dependencies ($count)';
  }

  @override
  String get unusedDependencySubtitle => 'ไม่มีแอปใดต้องใช้อีกต่อไป';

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
    return 'การดำเนินการนี้จะถอนการติดตั้งส่วนประกอบที่ไม่ได้ใช้ $count รายการ ซึ่งไม่มีแอปที่ติดตั้งอยู่ต้องใช้อีกต่อไป';
  }

  @override
  String uninstallDependencyDone(String name) {
    return 'Uninstalled $name';
  }

  @override
  String uninstallAllDone(int count) {
    return 'ถอนการติดตั้งส่วนประกอบที่ไม่ได้ใช้แล้ว $count รายการ';
  }

  @override
  String keepDependencyDone(String name) {
    return 'เก็บ $name ไว้เป็นรายการที่ติดตั้งด้วยตนเองแล้ว';
  }

  @override
  String get detailDependencies => 'Dependencies';

  @override
  String get detailRequiredBy => 'Required by';

  @override
  String get autoInstalledDependencyBadge =>
      'ติดตั้งอัตโนมัติเป็นส่วนประกอบที่จำเป็น';

  @override
  String get keepAsManualAction => 'เก็บไว้เป็นรายการที่ติดตั้งด้วยตนเอง';

  @override
  String get dependencyMissing => 'Not installed';

  @override
  String get dependencyConflictTitle => 'Version dependency conflict';

  @override
  String get telegramSourceTitle => 'แหล่งช่อง Telegram';

  @override
  String get telegramSourceSubtitle =>
      'Subscribe to public or joined private Telegram channels as software sources.';

  @override
  String get telegramModeMtprotoRecommended => 'โหมด MTProto (แนะนำ)';

  @override
  String get telegramModeAnonymousPublic => 'โหมดสาธารณะแบบไม่ระบุตัวตน';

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
  String get telegramSignOutButton => 'ออกจากระบบ';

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
    return 'แหล่งซอฟต์แวร์สำหรับ $platform ($count)';
  }

  @override
  String get sourcesAllPlatforms => 'แหล่งซอฟต์แวร์';

  @override
  String get sourcesOtherPlatformRepositories =>
      'คลังซอฟต์แวร์สำหรับแพลตฟอร์มอื่น';

  @override
  String get discoverPlatformFilter => 'กรองตามแพลตฟอร์ม';

  @override
  String get discoverAllPlatforms => 'ทุกแพลตฟอร์ม';

  @override
  String get syspkgTitle => 'ตัวจัดการแพ็กเกจของระบบ';

  @override
  String get syspkgDescription =>
      'อ่านซอฟต์แวร์ที่ติดตั้งจากฐานข้อมูลแพ็กเกจในเครื่องโดยตรง และตรวจสอบอัปเดตโดยไม่ต้องใช้สิทธิ์ผู้ดูแลระบบ';

  @override
  String get syspkgAllPlatforms => 'ทุกแพลตฟอร์ม';

  @override
  String get syspkgDetected => 'ตรวจพบแล้ว';

  @override
  String get syspkgNotDetected => 'ไม่พบ';

  @override
  String get syspkgCheckUpdates => 'ตรวจสอบอัปเดต';

  @override
  String get syspkgSearch => 'ค้นหาแพ็กเกจที่ติดตั้ง';

  @override
  String get syspkgUpdatesOnly => 'เฉพาะอัปเดต';

  @override
  String get syspkgNoManagers => 'ไม่พบตัวจัดการแพ็กเกจในอุปกรณ์นี้';

  @override
  String get syspkgEmpty => 'ไม่มีแพ็กเกจที่ตรงกัน';

  @override
  String get syspkgInstall => 'ติดตั้ง';

  @override
  String get syspkgUpgrade => 'อัปเกรด';

  @override
  String get syspkgPackageName => 'ชื่อแพ็กเกจ';

  @override
  String get syspkgScopeUser => 'ผู้ใช้ปัจจุบัน';

  @override
  String get syspkgScopeSystem => 'ทั้งระบบ';

  @override
  String get syspkgPermissionNotice =>
      'การดำเนินการจะเริ่มโดยไม่ใช้สิทธิ์ผู้ดูแลระบบ หากถูกปฏิเสธสิทธิ์ ระบบจะขออนุญาต';

  @override
  String syspkgInstallPackage(String package) {
    return 'ติดตั้ง $package';
  }

  @override
  String syspkgUpgradePackage(String package) {
    return 'อัปเกรด $package';
  }

  @override
  String syspkgSuccess(String package) {
    return 'ดำเนินการสำหรับ $package เสร็จแล้ว';
  }

  @override
  String syspkgSuccessElevated(String package, String method) {
    return 'ดำเนินการสำหรับ $package เสร็จแล้วโดยได้รับอนุญาตผ่าน $method';
  }

  @override
  String syspkgFailed(String package) {
    return 'ดำเนินการสำหรับ $package ไม่สำเร็จ';
  }

  @override
  String syspkgVersionUpdate(String current, String latest) {
    return '$current → $latest';
  }

  @override
  String syspkgInstalledVersion(String current) {
    return 'ติดตั้งแล้ว: $current';
  }

  @override
  String get syspkgFreeBsdPorts => 'พอร์ต FreeBSD';

  @override
  String get platformFreeBsd => 'FreeBSD';

  @override
  String get remoteHostsTitle => 'โฮสต์ระยะไกล';

  @override
  String get remoteHostsSubtitle =>
      'ตรวจสอบอัปเดต ดูการขึ้นต่อกัน ดาวน์โหลด และติดตั้งบนเครื่องอื่นผ่าน SSH';

  @override
  String get remoteHostAdd => 'เพิ่มโฮสต์ระยะไกล';

  @override
  String get remoteHostEdit => 'แก้ไขโฮสต์ระยะไกล';

  @override
  String get remoteHostDelete => 'ลบโฮสต์ระยะไกล';

  @override
  String get remoteHostsEmpty => 'ยังไม่มีโฮสต์ระยะไกล';

  @override
  String get remoteHostLabel => 'ชื่อ';

  @override
  String get remoteHostAddress => 'โฮสต์';

  @override
  String get remoteHostPort => 'พอร์ต';

  @override
  String get remoteHostUser => 'ชื่อผู้ใช้';

  @override
  String get remoteHostCredential => 'คีย์ SSH';

  @override
  String get remoteHostCredentialDefault => 'คีย์ SSH และเอเจนต์เริ่มต้น';

  @override
  String get remoteShellCommand => 'คำสั่งเชลล์ระยะไกลที่กำหนดเอง';

  @override
  String get remoteShellCommandHint =>
      'ไม่บังคับ คำสั่งใดก็ได้ที่สั่งงานบนโฮสต์ระยะไกล เช่น tailscale ssh user@host';

  @override
  String get remoteHostCacheDir => 'ไดเรกทอรีแคชระยะไกล';

  @override
  String get remoteHostCacheDirHint =>
      'ไม่บังคับ เว้นว่างไว้เพื่อใช้ไดเรกทอรีแคชของระบบระยะไกล';

  @override
  String get remoteHostDataDir => 'ไดเรกทอรีข้อมูล getter ระยะไกล';

  @override
  String get remoteOperation => 'การทำงาน';

  @override
  String get remoteOpCheck => 'ตรวจสอบอัปเดต';

  @override
  String get remoteOpDeps => 'แสดงการขึ้นต่อกัน';

  @override
  String get remoteOpDepclean => 'ล้างการขึ้นต่อกันที่ไม่ได้ใช้';

  @override
  String get remoteOpDownload => 'ดาวน์โหลด';

  @override
  String get remoteOpInstall => 'ติดตั้งหรืออัปเกรด';

  @override
  String get remotePackageId => 'รหัสแพ็กเกจ';

  @override
  String get remoteCustomArgs => 'อาร์กิวเมนต์ getter ที่กำหนดเอง';

  @override
  String get remoteCustomArgsHint =>
      'ไม่บังคับ ใช้แทนการทำงานที่เลือก เช่น app check category/package';

  @override
  String get remoteEphemeral =>
      'ลบ getter ชั่วคราวออกจากโฮสต์ระยะไกลเมื่อเสร็จ';

  @override
  String get remoteRun => 'เรียกใช้บนโฮสต์ระยะไกล';

  @override
  String get remoteResult => 'ผลลัพธ์';

  @override
  String get remoteSave => 'บันทึก';

  @override
  String get remoteCancel => 'ยกเลิก';

  @override
  String get diagDownloadIntegrityFailed =>
      'ไฟล์ที่ดาวน์โหลดไม่ผ่านการตรวจสอบความสมบูรณ์และถูกลบออกแล้ว โปรดลองดาวน์โหลดอีกครั้ง';

  @override
  String get appimageTitle => 'AppImage';

  @override
  String get appimageDescription =>
      'ติดตามไฟล์ AppImage บนคอมพิวเตอร์เครื่องนี้ ดูเวอร์ชัน และอัปเดตโดยแทนที่ไฟล์ โดยไม่ต้องใช้สิทธิ์ผู้ดูแลระบบ';

  @override
  String get appimageAdd => 'เพิ่ม AppImage…';

  @override
  String get appimageFileTypeLabel => 'ไฟล์ AppImage';

  @override
  String get appimageScan => 'สแกนอีกครั้ง';

  @override
  String get appimageFound => 'พบในคอมพิวเตอร์เครื่องนี้';

  @override
  String appimageScannedFolders(String dirs) {
    return 'โฟลเดอร์ที่สแกน: $dirs';
  }

  @override
  String get appimageNoFound =>
      'ไม่พบไฟล์ AppImage ใหม่ในโฟลเดอร์เหล่านี้ ใช้ “เพิ่ม AppImage…” เพื่อเลือกไฟล์จากที่ใดก็ได้';

  @override
  String get appimageAddFound => 'เพิ่ม';

  @override
  String get appimageTracked => 'AppImage ที่ติดตาม';

  @override
  String get appimageEmpty => 'ยังไม่มี AppImage ที่ติดตาม';

  @override
  String appimageVersion(String version) {
    return 'เวอร์ชัน: $version';
  }

  @override
  String get appimageUnknownVersion => 'ไม่ทราบ';

  @override
  String appimageAdded(String name) {
    return 'เพิ่ม $name แล้ว';
  }

  @override
  String get appimageBindSource => 'เลือกแหล่งที่มา';

  @override
  String appimageBoundTo(String source) {
    return 'แหล่งที่มา: $source';
  }

  @override
  String get appimageUnbound => 'ยังไม่ได้เลือกแหล่งที่มา';

  @override
  String get appimageSuggested =>
      'กรอกจากข้อมูลอัปเดตที่เก็บไว้ใน AppImage นี้';

  @override
  String get appimageSourceKind => 'ประเภทแหล่งที่มา';

  @override
  String get appimageKindGitea => 'Codeberg / Gitea / Forgejo';

  @override
  String get appimageKindPackage => 'แพ็กเกจในแหล่งที่มาที่เพิ่มไว้';

  @override
  String get appimageKindUrl => 'ลิงก์ดาวน์โหลดโดยตรง';

  @override
  String get appimageOwner => 'เจ้าของ';

  @override
  String get appimageRepo => 'คลังเก็บ';

  @override
  String get appimageApiBaseUrl => 'URL หลักของ API (ไม่บังคับ)';

  @override
  String get appimagePackageId => 'รหัสแพ็กเกจ';

  @override
  String get appimageRepositoryId => 'รหัสแหล่งที่มา (ไม่บังคับ)';

  @override
  String get appimageUrl => 'ลิงก์ดาวน์โหลดของ .AppImage';

  @override
  String get appimageInclude => 'ตัวกรองชื่อไฟล์ (นิพจน์ทั่วไป ไม่บังคับ)';

  @override
  String get appimageSave => 'บันทึก';

  @override
  String get appimageCancel => 'ยกเลิก';

  @override
  String get appimageUnbind => 'นำแหล่งที่มาออก';

  @override
  String get appimageCheck => 'ตรวจสอบอัปเดต';

  @override
  String get appimageCheckAll => 'ตรวจสอบอัปเดตทั้งหมด';

  @override
  String get appimageUpdate => 'อัปเดต';

  @override
  String get appimageRemove => 'หยุดติดตาม';

  @override
  String appimageUpdateAvailable(String version) {
    return 'มีอัปเดต: $version';
  }

  @override
  String get appimageUpToDate => 'เป็นเวอร์ชันล่าสุดแล้ว';

  @override
  String appimageUpdated(String version) {
    return 'อัปเดตเป็น $version แล้ว';
  }

  @override
  String get appimageNoMatchingAsset =>
      'แหล่งที่มาไม่มี .AppImage สำหรับสถาปัตยกรรมนี้';

  @override
  String get appimageNotWritable =>
      'โฟลเดอร์ที่เก็บไฟล์นี้เขียนไม่ได้ จึงไม่ได้แทนที่ไฟล์';

  @override
  String get appImageInstallTitle => 'ติดตั้ง UpgradeAll หรือไม่';

  @override
  String get appImageInstallBody =>
      'คุณกำลังเรียกใช้ UpgradeAll จากไฟล์ที่ดาวน์โหลดมาโดยตรง ต้องการติดตั้งสำหรับบัญชีผู้ใช้ของคุณหรือไม่ ไฟล์จะถูกคัดลอกไปยังโฟลเดอร์แอปส่วนตัวของคุณและเพิ่มลงในเมนูแอป จากนั้นจะอัปเดตตัวเองได้ ไฟล์ต้นฉบับจะยังอยู่ที่เดิม';

  @override
  String get appImageInstallAction => 'ติดตั้ง';

  @override
  String get appImageInstallNotNow => 'ไม่ใช่ตอนนี้';

  @override
  String get appImageInstallDontAskAgain => 'ไม่ต้องถามอีก';

  @override
  String get appImageInstalledTitle => 'ติดตั้ง UpgradeAll แล้ว';

  @override
  String get appImageInstalledBody =>
      'คัดลอก UpgradeAll ไปยังโฟลเดอร์แอปส่วนตัวของคุณและเพิ่มลงในเมนูแอปแล้ว เปิดสำเนาที่ติดตั้งตอนนี้หรือไม่';

  @override
  String get appImageInstalledLaunch => 'เปิดสำเนาที่ติดตั้ง';

  @override
  String get appImageInstalledLater => 'ไม่ใช่ตอนนี้';

  @override
  String appImageInstallFailed(String error) {
    return 'ติดตั้ง UpgradeAll ไม่สำเร็จ: $error';
  }

  @override
  String get appImageUninstall => 'ลบสำเนาที่ติดตั้ง';

  @override
  String get appImageUninstallSubtitle =>
      'ลบ AppImage ที่ติดตั้ง รายการในเมนูแอป และไอคอนของมัน';

  @override
  String get appImageUninstallBody =>
      'การดำเนินการนี้จะลบ AppImage ที่ติดตั้ง รายการในเมนูแอป และไอคอนของมัน ไฟล์ที่คุณดาวน์โหลดไว้เดิมจะไม่ถูกลบ';

  @override
  String get appImageUninstallAction => 'ลบ';

  @override
  String get appImageUninstalled => 'ลบสำเนา UpgradeAll ที่ติดตั้งแล้ว';

  @override
  String get appImageUpdatedRestart =>
      'อัปเดต UpgradeAll แล้ว เริ่มใหม่เพื่อใช้เวอร์ชันใหม่';

  @override
  String get appImageUpdateNotWritable =>
      'มี UpgradeAll เวอร์ชันใหม่ แต่โฟลเดอร์ที่เก็บไฟล์เขียนไม่ได้ จึงไม่ได้แทนที่';

  @override
  String get appImageUpdateVerificationFailed =>
      'อัปเดต UpgradeAll ที่ดาวน์โหลดไม่ผ่านการตรวจสอบ จึงไม่ได้ติดตั้ง';

  @override
  String get syspkgRefreshMetadata => 'รีเฟรชแหล่งแพ็กเกจ';

  @override
  String syspkgRefreshConfirmTitle(String manager) {
    return 'รีเฟรช $manager';
  }

  @override
  String syspkgRefreshSuccess(String manager) {
    return 'ซิงค์ข้อมูลแพ็กเกจของ $manager แล้ว';
  }

  @override
  String syspkgRefreshSuccessElevated(String manager, String method) {
    return 'ซิงค์ข้อมูลแพ็กเกจของ $manager ด้วยสิทธิ์ผ่าน $method แล้ว';
  }

  @override
  String syspkgRefreshFailed(String manager) {
    return 'ซิงค์ข้อมูลแพ็กเกจของ $manager ไม่สำเร็จ';
  }

  @override
  String get syspkgScopeInstalled => 'ติดตั้งแล้ว';

  @override
  String get syspkgScopeAll => 'ทั้งหมดที่มี';

  @override
  String get syspkgSearchAll => 'ค้นหาแพ็กเกจทั้งหมดที่มี';

  @override
  String get syspkgSearchAllPrompt => 'ป้อนคำค้นเพื่อค้นหาแพ็กเกจทั้งหมดที่มี';

  @override
  String get syspkgInstalledBadge => 'ติดตั้งแล้ว';

  @override
  String get settingsGetterDaemon => 'บริการเบื้องหลังของ getter';

  @override
  String get getterDaemonAutoStart => 'เริ่ม getter โดยอัตโนมัติ';

  @override
  String get getterDaemonAutoStartBody =>
      'เริ่มบริการเบื้องหลังของ getter โดยอัตโนมัติเมื่อไม่ได้ทำงานอยู่ นี่คือการตั้งค่า daemon.auto_start ของ getter เอง';

  @override
  String get webuiPort => 'พอร์ต Web UI';

  @override
  String get webuiPortBody =>
      'พอร์ตที่ตัวเปิด Web UI ของ UpgradeAll ใช้ ค่าเริ่มต้น: 6262';

  @override
  String get webuiPortInvalid => 'ป้อนพอร์ตตั้งแต่ 1 ถึง 65535';

  @override
  String get webuiPortUseDefault => 'ใช้ค่าเริ่มต้น';

  @override
  String get getterDaemonNotRunning =>
      'บริการเบื้องหลังของ getter ไม่ได้ทำงานอยู่';

  @override
  String get getterDaemonNotRunningBody =>
      'การเริ่มอัตโนมัติถูกปิดอยู่ และไม่มี getter daemon ทำงานอยู่';

  @override
  String get getterDaemonStartOnce => 'เริ่มหนึ่งครั้ง';

  @override
  String get getterDaemonStartHint =>
      'คุณยังสามารถเรียกใช้ getter daemon เอง หรือให้ตัวจัดการบริการ เช่น systemd หรือ launchd ดูแลให้ทำงานต่อได้';

  @override
  String getterDaemonStartFailed(String error) {
    return 'ไม่สามารถเริ่มบริการเบื้องหลังของ getter: $error';
  }

  @override
  String get uninstallSelf => 'ถอนการติดตั้ง UpgradeAll';

  @override
  String get uninstallSelfSubtitle => 'ลบ UpgradeAll ออกจากอุปกรณ์นี้';

  @override
  String get uninstallSelfTitle => 'ถอนการติดตั้ง UpgradeAll หรือไม่';

  @override
  String get uninstallSelfBody =>
      'UpgradeAll จะถูกลบออก พร้อมกับทางลัดในเมนูเริ่มและบนเดสก์ท็อป ข้อมูลของคุณจะยังอยู่ เว้นแต่คุณเลือกที่จะลบ';

  @override
  String get uninstallSelfDeleteData => 'ลบข้อมูลของฉันด้วย';

  @override
  String get uninstallSelfKeepDataHint =>
      'การตั้งค่า แอปที่ติดตาม และไฟล์ที่ดาวน์โหลด';

  @override
  String get uninstallSelfAction => 'ถอนการติดตั้ง';

  @override
  String uninstallSelfFailed(String error) {
    return 'ถอนการติดตั้ง UpgradeAll ไม่สำเร็จ: $error';
  }

  @override
  String get windowsInstallTitle => 'ติดตั้ง UpgradeAll หรือไม่';

  @override
  String get windowsInstallBody =>
      'คุณกำลังเรียกใช้ UpgradeAll จากนอกตำแหน่งที่ติดตั้งไว้ ต้องการติดตั้งสำหรับบัญชีผู้ใช้ของคุณหรือไม่ แอปจะถูกติดตั้งในโฟลเดอร์โปรแกรมส่วนตัวของคุณและเพิ่มลงในเมนูเริ่ม จากนั้นจะอัปเดตตัวเองได้ โดยไม่ต้องใช้สิทธิ์ผู้ดูแลระบบ';

  @override
  String get windowsInstallAction => 'ติดตั้ง';

  @override
  String get windowsInstallNotNow => 'ไม่ใช่ตอนนี้';

  @override
  String get windowsInstallDontAskAgain => 'ไม่ต้องถามอีก';

  @override
  String get windowsInstalling => 'กำลังดาวน์โหลดตัวติดตั้ง UpgradeAll…';

  @override
  String windowsInstallFailed(String error) {
    return 'ติดตั้ง UpgradeAll ไม่สำเร็จ: $error';
  }

  @override
  String get windowsUpdatingRestart =>
      'UpgradeAll จะปิดและติดตั้งการอัปเดต จากนั้นจะเปิดอีกครั้งเมื่ออัปเดตเสร็จ';

  @override
  String get windowsUpdateVerificationFailed =>
      'การอัปเดต UpgradeAll ที่ดาวน์โหลดไม่ผ่านการตรวจสอบ จึงไม่ได้ติดตั้ง';

  @override
  String get discoverStoreEmpty => 'ร้านนี้ยังไม่มีแอป';

  @override
  String discoverPatSet(String provider) {
    return 'ตั้งค่า PAT ของ $provider แล้ว';
  }

  @override
  String get discoverRemovePatButton => 'ลบ PAT';

  @override
  String get discoverCategoryWindowsApps => 'แอป Windows';

  @override
  String get discoverCategoryMacosApps => 'แอป macOS';

  @override
  String platformPackageEscalatedNotice(String method) {
    return 'เสร็จสิ้นด้วยการอนุญาตจากผู้ดูแลระบบ ($method)';
  }

  @override
  String get selfInstallManagedExternally =>
      'จัดการโดยตัวจัดการแพ็กเกจภายนอก ปิดใช้งานการติดตั้งตัวเอง';

  @override
  String get uninstallSelfLinuxBody =>
      'UpgradeAll รวมถึงรายการเมนูและไอคอนจะถูกลบ ข้อมูลของคุณจะยังอยู่ เว้นแต่คุณเลือกที่จะลบ';

  @override
  String get uninstallSelfMacBody =>
      'UpgradeAll จะถูกย้ายไปยังถังขยะ ข้อมูลของคุณจะยังอยู่ เว้นแต่คุณเลือกที่จะลบ';

  @override
  String get uninstallSelfAndroidBody =>
      'Android จะขอให้คุณยืนยันก่อนถอนการติดตั้ง UpgradeAll';

  @override
  String get uninstallSelfAndroidDataNote =>
      'ในหน้าจอถัดไป คุณเลือกได้ว่าจะเก็บข้อมูลของ UpgradeAll ไว้หรือไม่';

  @override
  String get clearCache => 'ล้างแคช';

  @override
  String clearCacheSubtitle(String size) {
    return 'ขนาดแคช: $size';
  }

  @override
  String get clearCacheSubtitleUnknown => 'คืนพื้นที่ที่ไฟล์ชั่วคราวใช้อยู่';

  @override
  String clearCacheDone(String size) {
    return 'ล้างแคชแล้ว ขนาดแคช: $size';
  }

  @override
  String clearCacheFailed(String error) {
    return 'ล้างแคชไม่สำเร็จ: $error';
  }

  @override
  String get settingsTelemetry => 'ข้อมูลวินิจฉัยและรายงานการขัดข้อง';

  @override
  String get settingsTelemetryBody =>
      'ส่งข้อมูลการใช้งาน ข้อมูลประสิทธิภาพ และรายงานการขัดข้องเพื่อช่วยปรับปรุง UpgradeAll';

  @override
  String get settingsTelemetrySaveFailed =>
      'ไม่สามารถเปลี่ยนการตั้งค่าข้อมูลวินิจฉัยและรายงานการขัดข้องได้';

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
