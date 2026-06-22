import 'package:geolocator/geolocator.dart';

class LocationResult {
  const LocationResult({
    required this.latitude,
    required this.longitude,
    required this.usedFallback,
  });

  final double latitude;
  final double longitude;
  final bool usedFallback;
}

class LocationService {
  static const double fallbackLatitude = 40.1772;
  static const double fallbackLongitude = 44.5035;

  static Future<LocationResult> getCurrentOrFallback() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return _fallback();
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return _fallback();
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );

      return LocationResult(
        latitude: position.latitude,
        longitude: position.longitude,
        usedFallback: false,
      );
    } catch (_) {
      return _fallback();
    }
  }

  static LocationResult _fallback() {
    return const LocationResult(
      latitude: fallbackLatitude,
      longitude: fallbackLongitude,
      usedFallback: true,
    );
  }
}
