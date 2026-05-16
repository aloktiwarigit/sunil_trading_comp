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

// Codex r6 fail-fast: a release build MUST select an explicit env.
// Without this guard, `flutter build apk --release --dart-define=FIREBASE_ENV=prod`
// alone (no OS env / Gradle property) silently fell back to "dev" here while
// the Dart side initialised prod Firebase options — a split-brain that
// bundles dev native google-services.json with a prod Firebase app and
// breaks Google Sign-In + FCM. Mirror the Dart side's
// `assertFirebaseEnvAllowed()` in `firebase_env.dart`: any "assemble*Release"
// or "bundle*Release" task without an explicit FIREBASE_ENV is rejected.
val isReleaseBuild = gradle.startParameter.taskNames.any { taskName ->
    val lower = taskName.lowercase()
    lower.contains("assemblerelease") ||
        lower.contains("bundlerelease") ||
        lower.contains("packagerelease") ||
        // Flutter's wrapped task names from `flutter build apk --release`.
        lower.endsWith(":assemblerelease") ||
        lower.endsWith(":bundlerelease")
}
if (isReleaseBuild && (firebaseEnvRaw == null || firebaseEnvRaw == "dev")) {
    throw GradleException(
        "[yugma] Release build refused: FIREBASE_ENV must be set explicitly " +
        "to 'staging' or 'prod' (got ${if (firebaseEnvRaw == null) "<unset>" else "'$firebaseEnvRaw'"}). " +
        "Run with OS env var:\n" +
        "  FIREBASE_ENV=prod flutter build apk --release --dart-define=FIREBASE_ENV=prod\n" +
        "or Gradle property:\n" +
        "  flutter build apk --release --dart-define=FIREBASE_ENV=prod -- -PFIREBASE_ENV=prod\n" +
        "A debug build defaults to dev; only release/profile must be explicit."
    )
}

val firebaseEnv: String = firebaseEnvRaw ?: "dev"

// Always copy from the env-specific source file so a workspace that previously
// built prod/staging is restored to dev on the next dev build. Without this,
// the tracked google-services.json is clobbered and stays as prod/staging
// until a dev-env copy is explicitly requested.
val googleServicesSource = when (firebaseEnv) {
    "staging" -> file("google-services.staging.json")
    "prod"    -> file("google-services.prod.json")
    else      -> file("google-services.dev.json")   // dev — restore from dev source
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
