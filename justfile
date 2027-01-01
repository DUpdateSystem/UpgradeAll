set shell := ["bash", "-eu", "-o", "pipefail", "-c"]

GETTER_MANIFEST := "core-getter/src/main/rust/getter/Cargo.toml"
API_PROXY_MANIFEST := "core-getter/src/main/rust/api_proxy/Cargo.toml"
PLATFORM_ADAPTER_MANIFEST := "core-getter/src/main/rust/platform_adapter/Cargo.toml"

verify:
    just test-getter-unit
    just test-getter-bdd
    just test-flutter-widget
    just verify-workspace-skeleton
    just test-android-platform-adapter
    just test-flutter-android-platform-adapter
    just test-flutter-getter-cli-integration
    just build-flutter-android-debug

verify-fast:
    just test-getter-unit
    just test-getter-bdd
    just test-flutter-widget

test-getter-unit:
    cargo test --manifest-path {{ GETTER_MANIFEST }} --workspace --lib --bins

test-getter-bdd:
    cargo test --manifest-path {{ GETTER_MANIFEST }} -p getter-cli --test bdd_cli

test-flutter-widget:
    cd app_flutter && flutter test

test-flutter-getter-cli-integration:
    cargo build --manifest-path {{ GETTER_MANIFEST }} -p getter-cli --bin getter-cli
    cd app_flutter && GETTER_CLI_BIN="../core-getter/src/main/rust/getter/target/debug/getter-cli" flutter test dev_test/cli_getter_adapter_test.dart dev_test/backup_e2e_test.dart

test-android-platform-adapter:
    ./gradlew --no-daemon ':core-getter:buildDebugApi_proxyRust[arm64-v8a]' ':core-getter:buildDebugApi_proxyRust[armeabi-v7a]' ':core-getter:buildDebugApi_proxyRust[x86_64]' :core-getter:testDebugUnitTest --tests 'net.xzos.upgradeall.getter.platform.InstalledInventoryCollectorTest' :core-getter:assembleDebug

test-flutter-android-platform-adapter:
    cd app_flutter/android && ./gradlew --no-daemon :app:testDebugUnitTest --tests 'net.xzos.upgradeall.BackupRulesTest' --tests 'net.xzos.upgradeall.LegacyRoomImportPreparerTest' --tests 'net.xzos.upgradeall.LegacyPreferencesTest' --tests 'net.xzos.upgradeall.PlayBridgeAndSecretRefTest' --tests 'net.xzos.upgradeall.InstallLogicTest' --tests 'net.xzos.upgradeall.PrivilegedInstallLogicTest' --tests 'net.xzos.upgradeall.BackgroundCheckConfigTest' --tests 'net.xzos.upgradeall.BackgroundCheckLogicTest' --tests 'net.xzos.upgradeall.UpdateNotificationFormatterTest' --tests 'net.xzos.upgradeall.WebDavLogicTest' --tests 'net.xzos.upgradeall.NativeLibraryLoadFailureTest'

test-flutter-desktop-native-integration:
    cargo build --locked --manifest-path {{ API_PROXY_MANIFEST }}
    cargo build --locked --manifest-path {{ GETTER_MANIFEST }} --target-dir core-getter/src/main/rust/api_proxy/target -p getter-cli --bin getter-cli
    cd app_flutter && UPA_BRIDGE="$(pwd)/../core-getter/src/main/rust/api_proxy/target/debug/libapi_proxy.so" GETTER_CORE_BIN="$(pwd)/../core-getter/src/main/rust/api_proxy/target/debug/getter-cli" flutter test dev_test/desktop_native_e2e_test.dart

build-android-release-bridge-tests:
    cd app_flutter && flutter build apk --release --config-only --target-platform android-x64
    cd app_flutter/android && ./gradlew --no-daemon -PupaIntegrationTestX86=true -PupaIntegrationTestRelease=true -Ptarget-platform=android-x64 :app:assembleRelease :app:assembleReleaseAndroidTest

build-android-debug-bridge-tests:
    cd app_flutter && flutter build apk --debug --config-only --target-platform android-x64
    cd app_flutter/android && ./gradlew --no-daemon -PupaIntegrationTestX86=true -Ptarget-platform=android-x64 :app:assembleDebug :app:assembleDebugAndroidTest

test-flutter-device-bridge device="emulator-5554":
    cd app_flutter && flutter test integration_test/native_bridge_test.dart -d {{ device }}

test-flutter-device-android-tls device="emulator-5580":
    cd app_flutter && flutter test integration_test/android_tls_verifier_test.dart -d {{ device }}

build-flutter-android-debug:
    cd app_flutter && flutter build apk --debug
    python3 tools/verify_flutter_apk_bridge.py app_flutter/build/app/outputs/flutter-apk/app-debug.apk

verify-workspace-skeleton:
    test "$(git ls-files -s core-getter/src/main/rust/getter | awk '{print $1}')" = "160000"
    cargo metadata --manifest-path {{ GETTER_MANIFEST }} --no-deps --format-version 1 >/tmp/upgradeall-getter-metadata.json
    cargo metadata --manifest-path {{ API_PROXY_MANIFEST }} --no-deps --format-version 1 >/tmp/upgradeall-api-proxy-metadata.json
    cargo metadata --manifest-path {{ PLATFORM_ADAPTER_MANIFEST }} --no-deps --format-version 1 >/tmp/upgradeall-platform-adapter-metadata.json
    cargo fmt --manifest-path {{ GETTER_MANIFEST }} --all --check
    cargo fmt --manifest-path {{ PLATFORM_ADAPTER_MANIFEST }} --all --check
    cargo check --manifest-path {{ GETTER_MANIFEST }} --workspace --all-targets
    cargo check --manifest-path {{ API_PROXY_MANIFEST }}
    if [ -n "${ANDROID_NDK_HOME:-}" ]; then export CC_aarch64_linux_android="$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/linux-x86_64/bin/aarch64-linux-android23-clang"; export AR_aarch64_linux_android="$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-ar"; fi; cargo check --manifest-path {{ API_PROXY_MANIFEST }} --target aarch64-linux-android
    cargo test --manifest-path {{ PLATFORM_ADAPTER_MANIFEST }}
    cargo check --manifest-path {{ PLATFORM_ADAPTER_MANIFEST }} --target aarch64-linux-android
    cd app_flutter && flutter analyze
    ./gradlew --no-daemon projects

# Build optimized distributable packages. Tests continue to use debug builds.
build-flutter-android-release:
    cd app_flutter && flutter build apk --release
    python3 tools/verify_flutter_apk_bridge.py app_flutter/build/app/outputs/flutter-apk/app-release.apk

package-flutter-linux-release:
    python3 tools/package_linux_release.py
build-flutter-web:
    cd app_flutter && flutter build web --release --wasm --optimization-level 4 --no-web-resources-cdn --web-content-hash

package-flutter-web *args:
    node tools/package_web_ui.mjs {{ args }}
