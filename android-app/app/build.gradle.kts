plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "id.loji.express"
    compileSdk = 35

    defaultConfig {
        applicationId = "id.loji.express"
        minSdk = 23
        targetSdk = 35
        versionCode = 1
        versionName = "1.0.0"
    }

    flavorDimensions += "audience"

    productFlavors {
        create("customer") {
            dimension = "audience"
            applicationIdSuffix = ".customer"
            resValue("string", "app_name", "Loji Express")
        }
        create("admin") {
            dimension = "audience"
            applicationIdSuffix = ".admin"
            resValue("string", "app_name", "Loji Express Admin")
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }
}
