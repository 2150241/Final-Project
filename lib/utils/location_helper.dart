import 'package:location/location.dart';
export 'package:location/location.dart' show LocationData;

// Returns the device's current position, or null if unavailable.
Future<LocationData?> fetchPosition() async {
  try {
    final loc = Location();
    bool serviceEnabled = await loc.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await loc.requestService();
      if (!serviceEnabled) return null;
    }
    PermissionStatus permission = await loc.hasPermission();
    if (permission == PermissionStatus.denied) {
      permission = await loc.requestPermission();
    }
    // Covers deniedForever and any other non-granted state without calling getLocation().
    if (permission != PermissionStatus.granted) return null;
    return await loc.getLocation();
  } catch (_) {
    return null;
  }
}
