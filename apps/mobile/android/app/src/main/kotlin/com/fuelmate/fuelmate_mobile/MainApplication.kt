package com.fuelmate.fuelmate_mobile

import android.app.Application
import com.yandex.mapkit.MapKitFactory

class MainApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        val key = BuildConfig.YANDEX_MAPKIT_API_KEY
        if (key.isNotBlank()) {
            MapKitFactory.setLocale("ru_RU")
            MapKitFactory.setApiKey(key)
            MapKitFactory.initialize(this)
        }
    }
}
