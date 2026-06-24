import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MapKitConfig {
  static const MethodChannel _channel = MethodChannel('com.carspace.mobile/mapkit');
  static const String _renderBlockedKey = 'mapkit_render_blocked';

  static const bool _configuredFromDefine = bool.fromEnvironment(
    'MAPKIT_CONFIGURED',
    defaultValue: false,
  );

  static bool? _cached;
  static bool? _renderBlockedCached;

  static Future<bool> hasValidMapKitKey() async {
    if (_configuredFromDefine) return true;
    if (_cached != null) return _cached!;
    if (kIsWeb) {
      _cached = false;
      return false;
    }
    try {
      final result = await _channel.invokeMethod<bool>('hasValidMapKitKey');
      _cached = result ?? false;
    } catch (_) {
      _cached = false;
    }
    return _cached!;
  }

  static Future<bool> isRenderBlocked() async {
    if (_renderBlockedCached != null) return _renderBlockedCached!;
    if (kIsWeb) {
      _renderBlockedCached = false;
      return false;
    }
    try {
      final native = await _channel.invokeMethod<bool>('isMapKitRenderBlocked');
      if (native == true) {
        _renderBlockedCached = true;
        return true;
      }
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    _renderBlockedCached = prefs.getBool(_renderBlockedKey) ?? false;
    return _renderBlockedCached!;
  }

  static Future<void> setRenderBlocked(bool blocked) async {
    _renderBlockedCached = blocked;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_renderBlockedKey, blocked);
    if (!kIsWeb) {
      try {
        await _channel.invokeMethod<void>('setMapKitRenderBlocked', blocked);
      } catch (_) {}
    }
  }

  static Future<bool> canShowMap() async {
    final hasKey = await hasValidMapKitKey();
    if (!hasKey) return false;
    return !(await isRenderBlocked());
  }

  @visibleForTesting
  static void resetForTest() {
    _cached = null;
    _renderBlockedCached = null;
  }

  @visibleForTesting
  static void setCachedForTest(bool value) {
    _cached = value;
  }

  @visibleForTesting
  static void setRenderBlockedForTest(bool value) {
    _renderBlockedCached = value;
  }
}
