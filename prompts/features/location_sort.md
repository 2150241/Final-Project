# Location-Based Deal Sorting

**Date:** 2026-05-05
**Model:** Claude Sonnet 4.6
**Files to generate:**
- `pubspec.yaml` (modify — add geolocator)
- `android/app/src/main/AndroidManifest.xml` (modify — add location permissions)
- `ios/Runner/Info.plist` (modify — add location usage description)
- `lib/viewmodel/home_viewmodel.dart` (modify — location-based sort, ChangeNotifier state)
- `lib/viewmodel/all_deals_viewmodel.dart` (new — mirrors HomeViewModel for all active deals)
- `lib/views/home_screen.dart` (modify — replace StreamBuilder<List<Deal>> with Consumer)
- `lib/views/all_deals_screen.dart` (modify — replace StreamBuilder with Consumer + ViewModel)

## App Context

Flutter + Firebase food deals app. Uses Provider, Repository pattern, and ChangeNotifier ViewModels.
Styles are centralised in `app_styles.dart`.

Two screens show deal lists:
- Home screen "Today's picks" — `StreamBuilder<List<Deal>>` consuming `HomeViewModel.deals`
  (a stream getter), sorted by `expiresAt` ascending.
- "All Deals" screen — `AllDealsScreen` uses a raw `StreamBuilder<List<Deal>>` directly
  with `DealRepository().watchActiveIncludingToday()`, sorted by `expiresAt` ascending.

Both lists must now sort by distance from the user's current location (closest first),
with ties broken by `expiresAt` ascending (soonest first, nulls last).
If location permission is denied or unavailable, fall back to `expiresAt` ascending only.

Each `Deal` has a `placeID: DocumentReference?` pointing to `/places/{id}`.
Each `Place` has a `location: GeoPoint?`.
Sorting by distance requires joining deal → place → GeoPoint at runtime.

`PlaceRepository` already exists in `lib/repositories/place_repository.dart`
with `watchAll() → Stream<List<Place>>`.

## Data Model

```dart
// Deal — lib/models/deal.dart (relevant fields)
class Deal {
  final DocumentReference? placeID;
  final Timestamp? expiresAt;
}

// Place — lib/models/place.dart (relevant fields)
class Place {
  final String id;
  final GeoPoint? location;
}
```

## Firestore Path

```
/deals    — DealRepository.watchExpiringToday() for HomeViewModel
            DealRepository.watchActiveIncludingToday() for AllDealsViewModel
/places   — PlaceRepository.watchAll()
```

## Prompt

```
You are modifying a Flutter + Firebase food deals app to sort deal lists by
distance from the user's location. Follow existing patterns exactly —
repository layer, ChangeNotifier ViewModels, styles from app_styles.dart.

---

### 1. pubspec.yaml — add geolocator

Add under `dependencies`:

  geolocator: ^13.0.2

---

### 2. AndroidManifest.xml — location permissions

Inside the <manifest> tag (before <application>), add:

  <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
  <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>

---

### 3. ios/Runner/Info.plist — location usage description

Add inside the root <dict>:

  <key>NSLocationWhenInUseUsageDescription</key>
  <string>Used to sort deals by distance from your location.</string>

---

### 4. home_viewmodel.dart — rewrite to ChangeNotifier state with location sort

Replace the current implementation entirely. The current `deals` getter is a
`Stream<List<Deal>>`. Convert it to exposed state fields with stream subscriptions
managed internally.

```dart
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../models/cuisine.dart';
import '../models/deal.dart';
import '../models/place.dart';
import '../repositories/cuisine_repository.dart';
import '../repositories/place_repository.dart';
import '../repositories/restaurant_repository.dart';

class HomeViewModel extends ChangeNotifier {
  final CuisineRepository _cuisineRepository = CuisineRepository();
  final DealRepository _dealRepository = DealRepository();
  final PlaceRepository _placeRepository = PlaceRepository();

  List<Deal> _deals = [];
  bool _isLoading = true;
  Position? _userPosition;
  Map<String, GeoPoint?> _placeLocations = {};
  List<Deal> _rawDeals = [];
  StreamSubscription<List<Deal>>? _dealsSub;
  StreamSubscription<List<Place>>? _placesSub;

  List<Deal> get deals => _deals;
  bool get isLoading => _isLoading;

  Stream<List<Cuisine>> get previewCuisines =>
      _cuisineRepository.watchAll().map((list) {
        final shuffled = List<Cuisine>.from(list)..shuffle();
        return shuffled.take(4).toList();
      });

  HomeViewModel() {
    _init();
  }

  Future<void> _init() async {
    _userPosition = await _fetchPosition();
    _placesSub = _placeRepository.watchAll().listen((places) {
      _placeLocations = {for (final p in places) p.id: p.location};
      _rebuild();
    });
    _dealsSub = _dealRepository.watchExpiringToday().listen((deals) {
      _rawDeals = deals;
      _rebuild();
    });
  }

  Future<Position?> _fetchPosition() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) return null;
      return await Geolocator.getCurrentPosition();
    } catch (_) {
      return null;
    }
  }

  void _rebuild() {
    _deals = List<Deal>.from(_rawDeals)..sort(_compareDeals);
    _isLoading = false;
    notifyListeners();
  }

  int _compareDeals(Deal a, Deal b) {
    if (_userPosition != null) {
      final aGeo = _placeLocations[a.placeID?.id];
      final bGeo = _placeLocations[b.placeID?.id];
      if (aGeo != null && bGeo != null) {
        final aDist = Geolocator.distanceBetween(
          _userPosition!.latitude,
          _userPosition!.longitude,
          aGeo.latitude,
          aGeo.longitude,
        );
        final bDist = Geolocator.distanceBetween(
          _userPosition!.latitude,
          _userPosition!.longitude,
          bGeo.latitude,
          bGeo.longitude,
        );
        final cmp = aDist.compareTo(bDist);
        if (cmp != 0) return cmp;
      }
    }
    if (a.expiresAt == null && b.expiresAt == null) return 0;
    if (a.expiresAt == null) return 1;
    if (b.expiresAt == null) return -1;
    return a.expiresAt!.compareTo(b.expiresAt!);
  }

  @override
  void dispose() {
    _dealsSub?.cancel();
    _placesSub?.cancel();
    super.dispose();
  }
}
```

Note: `previewCuisines` keeps the same shuffle logic from the original.
The `dart:math` import is no longer needed (shuffle() with no arg uses internal Random).

---

### 5. all_deals_viewmodel.dart — new, mirrors HomeViewModel

Identical logic to HomeViewModel except uses `watchActiveIncludingToday()`:

```dart
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../models/deal.dart';
import '../models/place.dart';
import '../repositories/place_repository.dart';
import '../repositories/restaurant_repository.dart';

class AllDealsViewModel extends ChangeNotifier {
  final DealRepository _dealRepository = DealRepository();
  final PlaceRepository _placeRepository = PlaceRepository();

  List<Deal> _deals = [];
  bool _isLoading = true;
  Position? _userPosition;
  Map<String, GeoPoint?> _placeLocations = {};
  List<Deal> _rawDeals = [];
  StreamSubscription<List<Deal>>? _dealsSub;
  StreamSubscription<List<Place>>? _placesSub;

  List<Deal> get deals => _deals;
  bool get isLoading => _isLoading;

  AllDealsViewModel() {
    _init();
  }

  Future<void> _init() async {
    _userPosition = await _fetchPosition();
    _placesSub = _placeRepository.watchAll().listen((places) {
      _placeLocations = {for (final p in places) p.id: p.location};
      _rebuild();
    });
    _dealsSub = _dealRepository.watchActiveIncludingToday().listen((deals) {
      _rawDeals = deals;
      _rebuild();
    });
  }

  Future<Position?> _fetchPosition() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) return null;
      return await Geolocator.getCurrentPosition();
    } catch (_) {
      return null;
    }
  }

  void _rebuild() {
    _deals = List<Deal>.from(_rawDeals)..sort(_compareDeals);
    _isLoading = false;
    notifyListeners();
  }

  int _compareDeals(Deal a, Deal b) {
    if (_userPosition != null) {
      final aGeo = _placeLocations[a.placeID?.id];
      final bGeo = _placeLocations[b.placeID?.id];
      if (aGeo != null && bGeo != null) {
        final aDist = Geolocator.distanceBetween(
          _userPosition!.latitude,
          _userPosition!.longitude,
          aGeo.latitude,
          aGeo.longitude,
        );
        final bDist = Geolocator.distanceBetween(
          _userPosition!.latitude,
          _userPosition!.longitude,
          bGeo.latitude,
          bGeo.longitude,
        );
        final cmp = aDist.compareTo(bDist);
        if (cmp != 0) return cmp;
      }
    }
    if (a.expiresAt == null && b.expiresAt == null) return 0;
    if (a.expiresAt == null) return 1;
    if (b.expiresAt == null) return -1;
    return a.expiresAt!.compareTo(b.expiresAt!);
  }

  @override
  void dispose() {
    _dealsSub?.cancel();
    _placesSub?.cancel();
    super.dispose();
  }
}
```

---

### 6. home_screen.dart — replace StreamBuilder<List<Deal>> with Consumer

Find the `Expanded` widget wrapping `StreamBuilder<List<Deal>>` (Today's picks list).
Replace it with:

```dart
Expanded(
  child: Consumer<HomeViewModel>(
    builder: (context, vm, _) {
      if (vm.isLoading) {
        return const Center(child: CircularProgressIndicator());
      }
      final deals = vm.deals;
      if (deals.isEmpty) {
        return const Center(child: Text('No deals found.'));
      }
      return ListView.builder(
        itemCount: deals.length,
        itemBuilder: (context, index) => DealCard(deal: deals[index]),
      );
    },
  ),
),
```

Remove the `Deal` import if it is no longer used elsewhere in the file.
Add import for `package:provider/provider.dart` if not already present (it is).

---

### 7. all_deals_screen.dart — replace StreamBuilder with Consumer + ViewModel

Rewrite `AllDealsScreen` entirely:

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodel/all_deals_viewmodel.dart';
import 'deal_card.dart';

class AllDealsScreen extends StatelessWidget {
  const AllDealsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AllDealsViewModel(),
      child: Scaffold(
        appBar: AppBar(title: const Text('All Deals')),
        body: Consumer<AllDealsViewModel>(
          builder: (context, vm, _) {
            if (vm.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (vm.deals.isEmpty) {
              return const Center(child: Text('No active deals found.'));
            }
            return ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              itemCount: vm.deals.length,
              itemBuilder: (context, index) => DealCard(deal: vm.deals[index]),
            );
          },
        ),
      ),
    );
  }
}
```

Remove all old imports (`Deal`, `DealRepository`, `restaurant_repository.dart`)
that are no longer used.

---

### Constraints

- No additional packages beyond `geolocator`.
- `const` wherever possible.
- No `StatefulWidget`.
- No comments unless logic is non-obvious.
- All colours/styles from `app_styles.dart`.
```

## Follow-up Prompts

See location_package.md

## What needed manual fixing
