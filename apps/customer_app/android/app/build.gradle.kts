import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

// ---------------------------------------------------------------------------
// google-services.json environment selection
// ---------------------------------------------------------------------------
// The google-services Gradle plugin reads android/app/google-services.json.
// Debug builds default to dev. Release/profile builds must set FIREBASE_ENV=prod
// as an OS env var or Gradle property, alongside Flutter's
// --dart-define=FIREBASE_ENV=prod.
val firebaseEnvRaw: String? = System.getenv("FIREBASE_ENV")
    ?: (project.findProperty("FIREBASE_ENV") as String?)

val isNonDebugBuild = gradle.startParameter.taskNames.any { taskName ->
    val lower = taskName.lowercase()
    lower.contains("assemblerelease") || lower.contains("bundlerelease") ||
        lower.contains("packagerelease") || lower.contains("assembleprofile") ||
        lower.contains("bundleprofile") || lower.endsWith(":assemblerelease") ||
        lower.endsWith(":bundlerelease") || lower.endsWith(":assembleprofile")
}
if (isNonDebugBuild && firebaseEnvRaw != "prod") {
    throw GradleException(
        "[yugma] Customer release/profile build refused: FIREBASE_ENV must be 'prod' " +
        "(got ${if (firebaseEnvRaw == null) "<unset>" else "'$firebaseEnvRaw'"}). " +
        "Set the OS env var and Dart define:\n" +
        "  FIREBASE_ENV=prod flutter build apk --release --dart-define=FIREBASE_ENV=prod"
    )
}

val firebaseEnv: String = when (firebaseEnvRaw) {
    null, "dev" -> "dev"
    "prod" -> "prod"
    else -> throw GradleException(
        "[yugma] Unknown FIREBASE_ENV='$firebaseEnvRaw'. Allowed values: dev, prod."
    )
}

val googleServicesSource = when (firebaseEnv) {
    "prod" -> file("google-services.prod.json")
    else -> file("google-services.dev.json")
}
if (googleServicesSource.exists()) {
    googleServicesSource.copyTo(file("google-services.json"), overwrite = true)
    println("[yugma] Copied ${googleServicesSource.name} to google-services.json (FIREBASE_ENV=$firebaseEnv)")
} else {
    throw GradleException(
        "[yugma] FIREBASE_ENV=$firebaseEnv but ${googleServicesSource.name} not found."
    )
}

android {
    namespace = "ai.yugmalabs.dukaan.customer"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "28.2.13676358"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "ai.yugmalabs.dukaan.customer"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 23 // Firebase Auth 23.x requires API 23+
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Release signing is configured only when key.properties exists locally.
    // CI smoke-builds run --debug so this block is skipped on CI.
    if (keystorePropertiesFile.exists()) {
        signingConfigs {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // Only apply release signing config when the keystore is available.
            if (keystorePropertiesFile.exists()) {
                signingConfig = signingConfigs.getByName("release")
            }
        }
    }
}

flutter {
    source = "../.."
}
