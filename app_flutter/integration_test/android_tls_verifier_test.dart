import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'android_tls_scenario.dart';

// Real Android test of JNI initialization and a live HTTPS fetch verified by
// rustls-platform-verifier. Requires network access and resets getter data.
//
//   flutter test integration_test/android_tls_verifier_test.dart -d emulator-5580
//
// Release build (uses the same Flutter Gradle release configuration):
//   flutter build apk --release --target integration_test/android_tls_release.dart
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'JNI bridge init and rustls-platform-verifier HTTPS package evaluation',
    (tester) async {
      final package = await runAndroidTlsScenario();
      expect(package['id'], 'android/app/net.xzos.upgradeall');
      expect(package['updates'], isNotEmpty);
    },
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
