import 'package:flutter/widgets.dart';

import 'android_tls_scenario.dart';

// Release-mode entry point for the same real TLS scenario. Release builds do
// not expose the VM service used by flutter test.
//
//   adb logcat -s flutter
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final status = ValueNotifier<String>('ANDROID_TLS_TEST RUNNING');
  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: SafeArea(
        child: ValueListenableBuilder<String>(
          valueListenable: status,
          builder: (context, value, child) =>
              SingleChildScrollView(child: Text(value)),
        ),
      ),
    ),
  );
  try {
    final package = await runAndroidTlsScenario();
    final updates = package['updates'] as List;
    final first = updates.first as Map;
    status.value =
        'ANDROID_TLS_TEST PASS: ${updates.length} releases, '
        'first=${first['version']}';
  } catch (error, stack) {
    status.value = 'ANDROID_TLS_TEST FAIL: $error';
    // ignore: avoid_print
    print(stack);
  }
  // ignore: avoid_print
  print(status.value);
}
