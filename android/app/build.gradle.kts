import java.util.Properties

plugins {
    id("com.android.application")
    // Applied below, only when google-services.json knows this app ID.
    id("com.google.gms.google-services") apply false
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing comes from android/key.properties (written by CI from
// secrets, or created locally). Without it, release builds use the debug key.
val keyProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}
val hasReleaseKey = keyProperties.getProperty("storeFile") != null

// -Pstaging=true builds the staging app: its own ID and name, so it installs
// next to the testing app.
val isStaging = project.findProperty("staging")?.toString() == "true"
val appId = if (isStaging) "com.conference.app.staging" else "com.conference.app"

// Reads google-services.json (Firebase push notifications). An app ID missing
// from that file would stop the build, so that app is built without push until
// it is added in Firebase and the file is replaced.
if (file("google-services.json").readText().contains("\"$appId\"")) {
    apply(plugin = "com.google.gms.google-services")
} else {
    logger.warn("google-services.json has no $appId: building without push notifications.")
}

android {
    namespace = "org.fekrahouse.vip_app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = appId
        manifestPlaceholders["appLabel"] =
            if (isStaging) "المؤتمر الدولي" else "المؤتمر الدولي Testing"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        // 35, not 36: Android 16 ignores the edge-to-edge opt-out in values-v35/styles.xml,
        // which keeps the app laid out above the system navigation bar on every phone.
        targetSdk = 35
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // The development API is plain http. Build with
        // -PallowHttpApi=false once the API is served over https.
        manifestPlaceholders["usesCleartextTraffic"] =
            (project.findProperty("allowHttpApi")?.toString() ?: "true")
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    // Android lint itself crashes on firebase_core's Kotlin file and stops the
    // release build; `flutter analyze` still checks the app.
    lint {
        checkReleaseBuilds = false
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(if (hasReleaseKey) "release" else "debug")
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
