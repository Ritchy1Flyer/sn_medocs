import 'package:geolocator/geolocator.dart';

class LocationResult {
  final double latitude;
  final double longitude;
  const LocationResult(this.latitude, this.longitude);
}

enum LocationError { serviceDisabled, permissionDenied, permissionDeniedForever, timeout, unknown }

class LocationService {
  static Future<({LocationResult? result, LocationError? error})> getCurrentLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return (result: null, error: LocationError.serviceDisabled);
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return (result: null, error: LocationError.permissionDenied);
      }
    }
    if (permission == LocationPermission.deniedForever) {
      return (result: null, error: LocationError.permissionDeniedForever);
    }

    // 1. Dernière position connue — instantané
    try {
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) {
        // Utiliser la dernière position connue pendant qu'on cherche une meilleure
        _refreshInBackground();
        return (result: LocationResult(last.latitude, last.longitude), error: null);
      }
    } catch (_) {}

    // 2. Position réseau (Wi-Fi/cell) — rapide, fonctionne en intérieur
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 8),
        ),
      );
      return (result: LocationResult(pos.latitude, pos.longitude), error: null);
    } catch (_) {}

    // 3. Fallback basse précision — dernier recours
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 5),
        ),
      );
      return (result: LocationResult(pos.latitude, pos.longitude), error: null);
    } catch (_) {
      return (result: null, error: LocationError.timeout);
    }
  }

  // Rafraîchit la position GPS en arrière-plan sans bloquer l'UI
  static void _refreshInBackground() {
    Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    // ignore: unawaited_futures
    ).ignore();
  }

  static String errorMessage(LocationError error) {
    switch (error) {
      case LocationError.serviceDisabled:
        return 'Le GPS est désactivé. Activez-le dans les paramètres.';
      case LocationError.permissionDenied:
        return 'Permission de localisation refusée.';
      case LocationError.permissionDeniedForever:
        return 'Permission refusée définitivement. Activez-la dans les paramètres de l\'appli.';
      case LocationError.timeout:
        return 'Impossible d\'obtenir votre position. Vérifiez le GPS.';
      case LocationError.unknown:
        return 'Erreur de localisation inconnue.';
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
