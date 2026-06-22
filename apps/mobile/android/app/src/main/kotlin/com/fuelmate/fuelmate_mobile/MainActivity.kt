package com.fuelmate.fuelmate_mobile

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
                    else -> result.notImplemented()
                }
            }
    }

    override fun onStart() {
        super.onStart()
        if (MainApplication.hasValidMapKitKey()) {
            MapKitFactory.getInstance().onStart()
        }
    }

    override fun onStop() {
        if (MainApplication.hasValidMapKitKey()) {
            MapKitFactory.getInstance().onStop()
        }
        super.onStop()
    }

    companion object {
        private const val MAPKIT_CHANNEL = "com.fuelmate.fuelmate_mobile/mapkit"
    }
}
