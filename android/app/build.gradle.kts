plugins {
    id("com.android.application")
    id("kotlin-android")
    // Flutter Gradle Plugin HARUS setelah Android & Kotlin
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.flutterprojek"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11

        // 🔔 WAJIB untuk flutter_local_notifications (Kotlin DSL)
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // Application ID aplikasi
        applicationId = "com.example.flutterprojek"

        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // Masih pakai debug key (aman untuk development)
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

// 🔔 DEPENDENCY WAJIB untuk Java 8+ desugaring
dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}

flutter {
    source = "../.."
}
