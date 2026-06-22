package com.fuelmate.fuelmate_mobile

import android.app.Application
import com.yandex.mapkit.MapKitFactory

class MainApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        val configured = BuildConfig.YANDEX_MAPKIT_API_KEY
        val key = if (configured.isNotBlank()) configured else PLACEHOLDER_KEY
        MapKitFactory.setLocale("ru_RU")
        MapKitFactory.setApiKey(key)
        MapKitFactory.initialize(this)
    }

    companion object {
        const val PLACEHOLDER_KEY = "__MAPKIT_NOT_CONFIGURED__"

        fun hasValidMapKitKey(): Boolean {
            val key = BuildConfig.YANDEX_MAPKIT_API_KEY
            return key.isNotBlank() && key != PLACEHOLDER_KEY
        }
    }
}
