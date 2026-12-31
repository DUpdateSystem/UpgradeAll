# Flutter/Kotlin calls these JNI entrypoints by their native method names.
-keep class net.xzos.upgradeall.getter.NativeLib { *; }

# Rust JNI loads this provider reflectively through the app classloader.
-keep class net.xzos.upgradeall.getter.platform.** { *; }

# rustls-platform-verifier loads org.rustls.platformverifier.CertificateVerifier
# from Rust through JNI (ClassLoader.loadClass + verifyCertificateChain), so no
# Java/Kotlin code references it. Without this rule R8 removes it from release
# builds and every HTTPS request fails with
# "failed to call native verifier: Error".
-keep class org.rustls.platformverifier.** { *; }
