import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationService {
  static Future<Position?> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
      if (perm == LocationPermission.denied) return null;
    }
    if (perm == LocationPermission.deniedForever) return null;

    return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  }

  static Future<String> getAddressFromPosition(Position pos) async {
    try {
      final placemarks = await placemarkFromCoordinates(pos.latitude, pos.longitude);
      if (placemarks.isEmpty) return 'Unknown Location';
      final p = placemarks.first;
      final parts = <String>[];
      if (p.street?.isNotEmpty == true) parts.add(p.street!);
      if (p.subLocality?.isNotEmpty == true) parts.add(p.subLocality!);
      if (p.locality?.isNotEmpty == true) parts.add(p.locality!);
      return parts.join(', ');
    } catch (_) {
      return '${pos.latitude.toStringAsFixed(4)}, ${pos.longitude.toStringAsFixed(4)}';
    }
  }

  static Future<List<Location>> searchLocation(String query) async {
    try {
      return await locationFromAddress(query);
    } catch (_) {
      return [];
    }
  }

  static Stream<Position> trackPosition() => Geolocator.getPositionStream(
    locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 10),
  );

  static double distanceBetween(double lat1, double lon1, double lat2, double lon2) =>
      Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
}
