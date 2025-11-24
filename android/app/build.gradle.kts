plugins {
    id("com.android.application")
//    id("kotlin-android")
    id("org.jetbrains.kotlin.android")
    // Flutter plugin
    id("dev.flutter.flutter-gradle-plugin")
    // Google services plugin
    id("com.google.gms.google-services")
}

android {
    namespace = "com.example.propert_app"
    compileSdk = 36 // or flutter.compileSdkVersion if using Flutter variable
    ndkVersion = "27.0.12077973" // replace with your Flutter NDK version if needed

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    defaultConfig {
        applicationId = "com.example.propert_app"
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = 1
        versionName = "1.0"
        multiDexEnabled = true
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

dependencies {
    // Firebase BoM
    implementation(platform("com.google.firebase:firebase-bom:34.6.0"))
    // Firebase Analytics
    implementation("com.google.firebase:firebase-analytics")
    implementation("com.google.firebase:firebase-messaging")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation("androidx.multidex:multidex:2.0.1")
}

flutter {
    source = "../.."
}
