import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/cuisine.dart';
import '../models/deal.dart';
import '../models/place.dart';
import '../repositories/cuisine_repository.dart';
import '../repositories/place_repository.dart';
import '../repositories/restaurant_repository.dart';

// Groups the three result categories returned by a single search call.
class SearchResults {
  final List<Deal> deals;
  final List<Place> places;
  final List<Cuisine> cuisines;

  const SearchResults({
    this.deals = const [],
    this.places = const [],
    this.cuisines = const [],
  });

  bool get isEmpty => deals.isEmpty && places.isEmpty && cuisines.isEmpty;
}

class SearchViewModel extends ChangeNotifier {
  final DealRepository _dealRepository;
  final PlaceRepository _placeRepository;
  final CuisineRepository _cuisineRepository;

  SearchViewModel([FirebaseFirestore? db])
    : _dealRepository = DealRepository(db: db),
      _placeRepository = PlaceRepository(db: db),
      _cuisineRepository = CuisineRepository(db: db);

  SearchResults _results = const SearchResults();
  bool _isLoading = false;
  SearchResults get results => _results;
  bool get isLoading => _isLoading;

  Future<void> search(String query) async {
    _isLoading = true;
    notifyListeners();

    final q = query.toLowerCase();

    // Fetch all three collections in parallel.
    // .first takes a single snapshot from each stream.
    final fetched = await Future.wait([
      _dealRepository.watchAll().first,
      _placeRepository.watchAll().first,
      _cuisineRepository.watchAll().first,
    ]);

    // Matches deals on name or description, places and cuisines on name only.
    final deals = (fetched[0] as List<Deal>)
        .where(
          (d) =>
              d.dealName.toLowerCase().contains(q) ||
              d.dealDesc.toLowerCase().contains(q),
        )
        .toList();

    final places = (fetched[1] as List<Place>)
        .where((p) => p.name.toLowerCase().contains(q))
        .toList();

    final cuisines = (fetched[2] as List<Cuisine>)
        .where((c) => c.name.toLowerCase().contains(q))
        .toList();

    _results = SearchResults(deals: deals, places: places, cuisines: cuisines);
    _isLoading = false;
    notifyListeners();
  }
}
