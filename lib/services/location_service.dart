import 'package:geolocator/geolocator.dart';
import '../config.dart';

class LocationResult {
  final double latitude;
  final double longitude;
  final bool isFallback;
  const LocationResult(this.latitude, this.longitude, this.isFallback);
}

class LocationService {
  static const _fallback =
      LocationResult(AppConfig.fallbackLat, AppConfig.fallbackLng, true);

  static Future<LocationResult> getCurrent() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return _fallback;
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        return _fallback;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return LocationResult(pos.latitude, pos.longitude, false);
    } catch (_) {
      return _fallback;
    }
  }
}
