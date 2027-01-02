import java.util.Properties

// Release signing with the Play upload key. Values come from
// android/key.properties (git-ignored, on the owner's PC) or env vars
// (CI secrets). Without them, release builds use the shared DEV key so CI
// can still produce test APKs. See docs/RELEASE.md.
val keyProps = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}
fun signing(name: String, env: String): String? =
    keyProps.getProperty(name) ?: System.getenv(env)?.takeIf { it.isNotEmpty() }
val uploadStore = signing("storeFile", "UPLOAD_STORE_FILE")

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    // Code package only, never shown to users ("in" is a reserved word in Kotlin).
    namespace = "com.examprep.exam_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Permanent Play Store ID (owner decision 2026-12-26). Never change it.
        applicationId = "in.chakirisathi.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // AdMob app id: Google's TEST id unless ADMOB_APP_ID is set (docs/RELEASE.md).
        manifestPlaceholders["admobAppId"] =
            (project.findProperty("ADMOB_APP_ID") as String?)
                ?: System.getenv("ADMOB_APP_ID")?.takeIf { it.isNotEmpty() }
                ?: "ca-app-pub-3940256099942544~3347511713"
    }

    signingConfigs {
        // Shared DEV-ONLY key, committed on purpose so every machine and CI run
        // produces the same SHA-1 (registered in the exam-app-dev Firebase project,
        // needed for Google sign-in). Never use it for Play uploads.
        getByName("debug") {
            storeFile = rootProject.file("dev-debug.keystore")
            storePassword = "android"
            keyAlias = "androiddebugkey"
            keyPassword = "android"
        }
        // Play upload key, only when one is configured (see top of file).
        if (uploadStore != null) {
            create("upload") {
                storeFile = file(uploadStore)
                storePassword = signing("storePassword", "UPLOAD_STORE_PASSWORD")
                keyAlias = signing("keyAlias", "UPLOAD_KEY_ALIAS") ?: "upload"
                keyPassword = signing("keyPassword", "UPLOAD_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            // Upload key when configured, else the DEV key (test APKs only).
            signingConfig = signingConfigs.getByName(if (uploadStore != null) "upload" else "debug")
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
