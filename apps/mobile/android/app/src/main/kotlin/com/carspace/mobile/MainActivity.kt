package com.carspace.mobile

import com.yandex.mapkit.MapKitFactory
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, MAPKIT_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasValidMapKitKey" -> result.success(MainApplication.hasValidMapKitKey())
                    "isMapKitRenderBlocked" -> result.success(isMapKitRenderBlocked())
                    "setMapKitRenderBlocked" -> {
                        val blocked = call.arguments as? Boolean ?: false
                        setMapKitRenderBlocked(blocked)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onStart() {
        super.onStart()
        if (MainApplication.hasValidMapKitKey() && !isMapKitRenderBlocked()) {
            MapKitFactory.getInstance().onStart()
        }
    }

    override fun onStop() {
        if (MainApplication.hasValidMapKitKey() && !isMapKitRenderBlocked()) {
            MapKitFactory.getInstance().onStop()
        }
        super.onStop()
    }

    private fun isMapKitRenderBlocked(): Boolean {
        return getSharedPreferences(MAPKIT_PREFS, MODE_PRIVATE)
            .getBoolean(PREF_RENDER_BLOCKED, false)
    }

    private fun setMapKitRenderBlocked(blocked: Boolean) {
        getSharedPreferences(MAPKIT_PREFS, MODE_PRIVATE)
            .edit()
            .putBoolean(PREF_RENDER_BLOCKED, blocked)
            .apply()
    }

    companion object {
        private const val MAPKIT_CHANNEL = "com.carspace.mobile/mapkit"
        private const val MAPKIT_PREFS = "mapkit_prefs"
        private const val PREF_RENDER_BLOCKED = "render_blocked"
    }
}
