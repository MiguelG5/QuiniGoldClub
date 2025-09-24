plugins {
    id("com.android.application")
    id("kotlin-android")
    // Flutter Gradle plugin debe ir después de Android y Kotlin
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.temp_pickwin"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.temp_pickwin"
        minSdk = 23
        targetSdk = 35
        versionCode = 1
        versionName = "1.0.0"
    }

    buildTypes {
    getByName("release") {
        signingConfig = signingConfigs.getByName("debug")
        isMinifyEnabled = false
        isShrinkResources = false // 👈 explícito para evitar errores
    }
    getByName("debug") {
        signingConfig = signingConfigs.getByName("debug")
        isMinifyEnabled = false
        isShrinkResources = false // 👈 también aquí por seguridad
    }
}
}

flutter {
    source = "../.."
}

dependencies {
    implementation("com.stripe:stripe-android:20.39.0")
    implementation ("com.google.android.material:material:1.9.0")
}