# Location Package Migration

**Date:** 2026-05-05
**Model:** Claude Sonnet 4.6
**Files to generate:**
- `pubspec.yaml` (modify — replace geolocator with location)
- `lib/viewmodel/home_viewmodel.dart` (modify — replace geolocator with location)
- `lib/viewmodel/all_deals_viewmodel.dart` (modify — replace geolocator with location)
- `lib/views/deal_card.dart` (modify — replace Position? with LocationData?, replace Geolocator.distanceBetween with haversine)
- `lib/views/cuisine_deals_screen.dart` (modify — replace geolocator with location)
- `lib/views/meal_type_deals_screen.dart` (modify — replace geolocator with location)

## App Context

Flutter + Firebase food deals app. Uses Provider, Repository pattern, and ChangeNotifier ViewModels.
Styles are centralised in `app_styles.dart`.

The app currently uses the `geolocator` package to fetch the user's location and display
distance in miles on deal cards. This is being replaced with the `location` package.
All geolocator imports, types, and API calls must be removed and replaced.

The `location` package returns `LocationData` (with `.latitude` and `.longitude` fields)
instead of `Position`. The `location` package has no built-in distance calculation,
so distance must be computed using the haversine formula.

Existing location-aware files:
- `home_viewmodel.dart` — fetches position in `_fetchPosition()`, uses it to sort deals
  by distance in `_compareDeals()`, exposes `LocationData? get userPosition`
- `all_deals_viewmodel.dart` — identical pattern to HomeViewModel
- `deal_card.dart` — accepts `LocationData? userPosition`, shows "X.X miles away" row
- `cuisine_deals_screen.dart` — wraps ListView in FutureBuilder to get position
- `meal_type_deals_screen.dart` — identical pattern to CuisineDealsScreen

iOS `Info.plist` already has `NSLocationWhenInUseUsageDescription`.
Android `AndroidManifest.xml` already has `ACCESS_FINE_LOCATION` and `ACCESS_COARSE_LOCATION`.
No platform config changes are needed.

## Data Model

```dart
// LocationData — from location package
class LocationData {
  final double? latitude;
  final double? longitude;
}
```

## Firestore Path

```
No Firestore changes — location is device-only.
```

## Prompt

```
You are modifying a Flutter + Firebase food deals app to replace the geolocator
package with the location package. Remove ALL geolocator references and replace
with location package equivalents. Follow existing patterns exactly.

---

### Haversine helper

Every file that calculates distance needs this top-level private function.
Add it once per file, outside any class:

```dart
import 'dart:math';

double _distanceMiles(double lat1, double lon1, double lat2, double lon2) {
  const r = 3958.8;
  final dLat = (lat2 - lat1) * pi / 180;
  final dLon = (lon2 - lon1) * pi / 180;
  final a = sin(dLat / 2) * sin(dLat / 2) +
      cos(lat1 * pi / 180) * cos(lat2 * pi / 180) *
          sin(dLon / 2) * sin(dLon / 2);
  return r * 2 * atan2(sqrt(a), sqrt(1 - a));
}
```

---

### 1. pubspec.yaml — swap packages

Remove:
  geolocator: ^13.0.2

Add:
  location: ^5.0.3

---

### 2. home_viewmodel.dart — replace geolocator

Remove:
  import 'package:geolocator/geolocator.dart';

Add:
  import 'dart:math';
  import 'package:location/location.dart';

Change the field and getter:
  Position? _userPosition;       →  LocationData? _userPosition;
  Position? get userPosition ... →  LocationData? get userPosition => _userPosition;

Replace `_fetchPosition()` entirely:

```dart
Future<LocationData?> _fetchPosition() async {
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
      if (permission != PermissionStatus.granted) return null;
    }
    return await loc.getLocation();
  } catch (_) {
    return null;
  }
}
```

Replace `_compareDeals()` distance section. The existing code uses:
  `Geolocator.distanceBetween(_userPosition!.latitude, _userPosition!.longitude, aGeo.latitude, aGeo.longitude)`

Replace with:
  `_distanceMiles(_userPosition!.latitude!, _userPosition!.longitude!, aGeo.latitude, aGeo.longitude)`

Note: `LocationData.latitude` and `.longitude` are `double?` — use `!` since we
know position is non-null at this point (we are inside `if (_userPosition != null)`).

Add the `_distanceMiles` top-level function to this file (outside the class).
Remove the `dart:math` import if it already existed and replace with the one needed
for haversine (it uses `sin`, `cos`, `sqrt`, `atan2`, `pi`).

---

### 3. all_deals_viewmodel.dart — identical changes to home_viewmodel.dart

Apply exactly the same changes:
- Replace geolocator import with location + dart:math
- Change `Position?` → `LocationData?`
- Replace `_fetchPosition()` with the location version above
- Replace `Geolocator.distanceBetween(...)` with `_distanceMiles(...)`
- Add `_distanceMiles` top-level function

---

### 4. deal_card.dart — replace Position? with LocationData?

Remove:
  import 'package:geolocator/geolocator.dart';

Add:
  import 'dart:math';
  import 'package:location/location.dart';

Change the field and constructor:
  final Position? userPosition;   →  final LocationData? userPosition;
  const DealCard({..., this.userPosition});  — no change to constructor signature

In the distance FutureBuilder, replace:
```dart
final metres = Geolocator.distanceBetween(
  userPosition!.latitude,
  userPosition!.longitude,
  geo.latitude,
  geo.longitude,
);
final miles = (metres / 1609.344).toStringAsFixed(1);
```

With:
```dart
final miles = _distanceMiles(
  userPosition!.latitude!,
  userPosition!.longitude!,
  geo.latitude,
  geo.longitude,
).toStringAsFixed(1);
```

Add the `_distanceMiles` top-level function to this file (outside all classes).

---

### 5. cuisine_deals_screen.dart — replace geolocator

Remove:
  import 'package:geolocator/geolocator.dart';

Add:
  import 'package:location/location.dart';

Replace the FutureBuilder future:
```dart
future: Geolocator.getCurrentPosition()
    .then<Position?>((p) => p)
    .catchError((Object _) => null),
```

With:
```dart
future: Location().getLocation().then<LocationData?>((d) => d).catchError((Object _) => null),
```

Change the FutureBuilder type:
  FutureBuilder<Position?>  →  FutureBuilder<LocationData?>

---

### 6. meal_type_deals_screen.dart — identical changes to cuisine_deals_screen.dart

Apply exactly the same changes as step 5.

---

### Constraints

- No new packages beyond `location: ^5.0.3`.
- `const` wherever possible.
- No comments unless logic is non-obvious.
- Do not modify any platform config files (Info.plist, AndroidManifest.xml).
```

## Follow-up Prompts

## What needed manual fixing
