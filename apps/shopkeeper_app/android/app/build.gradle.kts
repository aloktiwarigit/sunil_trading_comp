import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Load keystore.properties if it exists (not committed — see keystore.properties.template)
val keystorePropertiesFile = rootProject.file("keystore.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

// ---------------------------------------------------------------------------
// google-services.json environment selection
// ---------------------------------------------------------------------------
// The google-services Gradle plugin always reads android/app/google-services.json.
// Per-environment files (google-services.{staging,prod}.json) must be copied
// over the default before the plugin runs.
//
// IMPORTANT: Flutter's --dart-define=FIREBASE_ENV=staging is NOT the same as
// setting the OS environment variable. --dart-define is Flutter/Dart-only;
// Gradle reads neither System.getenv() nor a Gradle property from it.
// You MUST set the environment variable SEPARATELY alongside --dart-define:
//
//   FIREBASE_ENV=staging flutter build apk --release --dart-define=FIREBASE_ENV=staging
//   FIREBASE_ENV=prod    flutter build apk --release --dart-define=FIREBASE_ENV=prod
//   (no FIREBASE_ENV)    flutter build apk --debug                ← uses dev (default)
//
// In CI: export FIREBASE_ENV=staging before the flutter build step.
// Alternatively pass as a Gradle project property: -PFIREBASE_ENV=staging
val firebaseEnvRaw: String? = System.getenv("FIREBASE_ENV")
    ?: (project.findProperty("FIREBASE_ENV") as String?)

// Fail-fast for release/profile builds without an explicit FIREBASE_ENV.
// Release builds MUST NOT silently use dev Firebase — that bundles dev
// native google-services.json with a prod/staging Dart FirebaseOptions,
// breaking Google Sign-In + FCM. Profile builds are used for performance
// profiling of staging/prod and must also be explicit.
val isNonDebugBuild = gradle.startParameter.taskNames.any { taskName ->
    val lower = taskName.lowercase()
    lower.contains("assemblerelease") || lower.contains("bundlerelease") ||
        lower.contains("packagerelease") || lower.contains("assembleprofile") ||
        lower.contains("bundleprofile") || lower.endsWith(":assemblerelease") ||
        lower.endsWith(":bundlerelease") || lower.endsWith(":assembleprofile")
}
if (isNonDebugBuild && (firebaseEnvRaw == null || firebaseEnvRaw == "dev")) {
    throw GradleException(
        "[yugma] Release/profile build refused: FIREBASE_ENV must be 'staging' or 'prod' " +
        "(got ${if (firebaseEnvRaw == null) "<unset>" else "'$firebaseEnvRaw'"}). " +
        "Set the OS env var:\n" +
        "  FIREBASE_ENV=prod flutter build apk --release --dart-define=FIREBASE_ENV=prod\n" +
        "or Gradle property: -PFIREBASE_ENV=prod"
    )
}

// Validate the env value — reject typos like 'production' or 'PROD' that
// would silently fall through to the dev google-services.json.
val firebaseEnv: String = when (firebaseEnvRaw) {
    null, "dev" -> "dev"
    "staging", "prod" -> firebaseEnvRaw
    else -> throw GradleException(
        "[yugma] Unknown FIREBASE_ENV='$firebaseEnvRaw'. " +
        "Allowed values: dev, staging, prod."
    )
}

// Always copy from the env-specific source file so a workspace that previously
// built prod/staging is restored to dev on the next dev build.
val googleServicesSource = when (firebaseEnv) {
    "staging" -> file("google-services.staging.json")
    "prod"    -> file("google-services.prod.json")
    else      -> file("google-services.dev.json")   // dev
}
if (googleServicesSource.exists()) {
    googleServicesSource.copyTo(file("google-services.json"), overwrite = true)
    println("[yugma] Copied ${googleServicesSource.name} → google-services.json (FIREBASE_ENV=$firebaseEnv)")
} else {
    throw GradleException(
        "[yugma] FIREBASE_ENV=$firebaseEnv but ${googleServicesSource.name} not found. " +
        "Run: firebase apps:sdkconfig android <appId> --project yugma-dukaan-$firebaseEnv " +
        "--out apps/shopkeeper_app/android/app/google-services.$firebaseEnv.json"
    )
}

android {
    namespace = "com.yugmalabs.shopkeeper_app"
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
        applicationId = "com.yugmalabs.shopkeeper_app"
        minSdk = 23 // Firebase Auth 23.x requires API 23+
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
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
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                // keystore.properties not present — release builds will fail at signing.
                // Run with --debug for local testing, or provide keystore.properties for prod.
                null
            }
        }
    }
}

flutter {
    source = "../.."
}
