import 'dart:async';
import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:location/location.dart';
import '../models/cuisine.dart';
import '../models/deal.dart';
import '../models/place.dart';
import '../repositories/cuisine_repository.dart';
import '../repositories/place_repository.dart';
import '../repositories/restaurant_repository.dart';
import '../utils/location_helper.dart';

double _distanceMiles(double lat1, double lon1, double lat2, double lon2) {
  const r = 3958.8;
  final dLat = (lat2 - lat1) * pi / 180;
  final dLon = (lon2 - lon1) * pi / 180;
  final a =
      sin(dLat / 2) * sin(dLat / 2) +
      cos(lat1 * pi / 180) *
          cos(lat2 * pi / 180) *
          sin(dLon / 2) *
          sin(dLon / 2);
  return r * 2 * atan2(sqrt(a), sqrt(1 - a));
}

class HomeViewModel extends ChangeNotifier {
  final CuisineRepository _cuisineRepository = CuisineRepository();
  final DealRepository _dealRepository = DealRepository();
  final PlaceRepository _placeRepository = PlaceRepository();

  List<Deal> _deals = [];
  bool _isLoading = true;
  LocationData? _userPosition;
  // GeoPoints keyed by place ID — used to look up coordinates during distance sort.
  Map<String, GeoPoint?> _placeLocations = {};
  // Unfiltered deal list retained so _rebuild() can re-sort without re-fetching.
  List<Deal> _rawDeals = [];
  StreamSubscription<List<Deal>>? _dealsSub;
  StreamSubscription<List<Place>>? _placesSub;

  List<Deal> get deals => _deals;
  bool get isLoading => _isLoading;
  LocationData? get userPosition => _userPosition;

  // Shuffles the full cuisine list and shows 4 at random for the home screen preview.
  Stream<List<Cuisine>> get previewCuisines =>
      _cuisineRepository.watchAll().map((list) {
        final shuffled = List<Cuisine>.from(list)..shuffle();
        return shuffled.take(4).toList();
      });

  HomeViewModel() {
    _init();
  }

  Future<void> _init() async {
    // Streams start immediately so deals load without waiting for location.
    _placesSub = _placeRepository.watchAll().listen((places) {
      _placeLocations = {for (final p in places) p.id: p.location};
      _rebuild();
    });
    _dealsSub = _dealRepository.watchExpiringToday().listen((deals) {
      _rawDeals = deals;
      _rebuild();
    });
    // Location resolves in parallel; if it succeeds, deals are re-sorted by distance.
    // Timeout guards against permission dialogs or Simulator hangs never resolving.
    fetchPosition()
        .timeout(const Duration(seconds: 15), onTimeout: () => null)
        .then((pos) {
          if (pos != null) {
            _userPosition = pos;
            _rebuild();
          }
        });
  }

  // Called whenever deals or places update, and again if location resolves.
  void _rebuild() {
    _deals = List<Deal>.from(_rawDeals)..sort(_compareDeals);
    _isLoading = false;
    notifyListeners();
  }

  // Sorts by distance first (when location is available), then by expiry time.
  int _compareDeals(Deal a, Deal b) {
    if (_userPosition != null) {
      final aGeo = _placeLocations[a.placeID?.id];
      final bGeo = _placeLocations[b.placeID?.id];
      if (aGeo != null && bGeo != null) {
        final aDist = _distanceMiles(
          _userPosition!.latitude!,
          _userPosition!.longitude!,
          aGeo.latitude,
          aGeo.longitude,
        );
        final bDist = _distanceMiles(
          _userPosition!.latitude!,
          _userPosition!.longitude!,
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
