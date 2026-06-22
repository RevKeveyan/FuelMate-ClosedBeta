import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class MapKitConfig {
  static const MethodChannel _channel = MethodChannel('com.fuelmate.fuelmate_mobile/mapkit');

  static const bool _configuredFromDefine = bool.fromEnvironment(
    'MAPKIT_CONFIGURED',
    defaultValue: false,
  );

  static bool? _cached;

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

  @visibleForTesting
  static void resetForTest() {
    _cached = null;
  }

  @visibleForTesting
  static void setCachedForTest(bool value) {
    _cached = value;
  }
}
