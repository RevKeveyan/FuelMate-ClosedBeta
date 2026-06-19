package com.example.fuelmate_mobile

import android.app.Application
import com.yandex.mapkit.MapKitFactory

class MainApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        MapKitFactory.setLocale("ru_RU")
        val apiKey = BuildConfig.YANDEX_MAPKIT_API_KEY.ifEmpty { "REPLACE_WITH_YANDEX_MAPKIT_KEY" }
        MapKitFactory.setApiKey(apiKey)
    }
}
