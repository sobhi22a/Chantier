import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Cle de livraison, hors depot : android/key.properties, cree par scripts/creer-cle-apk.ps1.
val keyFile = rootProject.file("key.properties")
val keyProperties = Properties().apply { if (keyFile.exists()) keyFile.inputStream().use { load(it) } }
if (!keyFile.exists() && System.getenv("CHANTIER_LIVRAISON") == "1") {
    throw GradleException("Cle de livraison absente : lancer powershell -File scripts/creer-cle-apk.ps1")
}

android {
    namespace = "dz.chantier.chantier_mobile"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // Identifiant provisoire (ADR 0008) : a confirmer avant toute publication.
        applicationId = "dz.chantier.terrain"
        // Android 6 minimum : exige par flutter_secure_storage 10 (Keystore).
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keyFile.exists()) {
            create("release") {
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Sans cle de livraison, repli sur la cle de DEBUG pour `flutter run --release` seulement
            // (revue R1-19) : un tel APK ne doit JAMAIS etre diffuse ; scripts/build-apk-prod.sh le refuse.
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
