import 'package:geolocator/geolocator.dart';

class LocationResult {
  final double latitude;
  final double longitude;
  const LocationResult(this.latitude, this.longitude);
}

class LocationService {
  static Future<LocationResult?> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }
    if (permission == LocationPermission.deniedForever) return null;

    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return LocationResult(pos.latitude, pos.longitude);
    } catch (_) {
      return null;
    }
  }

  static String mapsUrl(double lat, double lon, String label) {
    final encoded = Uri.encodeComponent(label);
    return 'https://www.google.com/maps/dir/?api=1&destination=$lat,$lon&destination_place_id=$encoded&travelmode=driving';
  }

  static String wazeUrl(double lat, double lon) {
    return 'https://waze.com/ul?ll=$lat,$lon&navigate=yes';
  }
}
