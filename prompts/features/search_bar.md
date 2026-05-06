# Search Bar Feature

**Date:** 2026-05-03
**Model:** Claude Sonnet 4.6
**Files to generate:**
- `lib/viewmodel/search_viewmodel.dart` (new)
- `lib/views/search_results.dart` (implement existing empty placeholder)
- `lib/views/deal_detail_screen.dart` (new)
- `lib/views/cuisine_deals_screen.dart` (new)
- `lib/views/home_screen.dart` (modify — wire up search bar)

## App Context

Flutter + Firebase app for food deals in Portsmouth. Uses:
- `provider` for state management
- Repository pattern (one repository per collection)
- ViewModel layer (`ChangeNotifier`) between repositories and views
- `app_styles.dart` for shared colours and text styles (`cardBackgroundColour`, `seeAllStyle`, etc.)
- Firestore via `cloud_firestore`

Existing repositories available:
- `CuisineRepository` — `watchAll()` → `Stream<List<Cuisine>>`
- `PlaceRepository` — `watchAll()` → `Stream<List<Place>>`
- `DealRepository` — `watchAll()`, `watchActive()` → `Stream<List<Deal>>`

Existing screens available:
- `RestaurantDetailScreen` — detail screen for a `Place` (currently an empty placeholder)
- `search_results.dart` — already created as an empty placeholder; implement it

## Data Model

```dart
// Deal — lib/models/deal.dart
class Deal {
  final String id;
  final String dealName;
  final String dealDesc;
  final DocumentReference? placeID;
  final DocumentReference? menuID;
  final List<DocumentReference> cuisineID;
  final List<DocumentReference> mealType;
  final Timestamp? createdAt;
  final Timestamp? expiresAt;
}

// Place — lib/models/place.dart
class Place {
  final String id;
  final String name;
  final List<DocumentReference> cuisineID;
  final GeoPoint? location;
  final DocumentReference? placeType;
  final double ratingAverage;
  final int ratingCount;
}

// Cuisine — lib/models/cuisine.dart
class Cuisine {
  final String id;
  final String name;
}

// SearchResults — define inline in search_viewmodel.dart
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
```

## Firestore Path

```
/deals        — searched on: dealName, dealDesc
/places       — searched on: name
/cuisines     — searched on: name
```

## Prompt

```
You are implementing a search feature for a Flutter + Firebase food deals app.
Follow the existing patterns exactly — repository layer, ChangeNotifier viewmodel,
Consumer<T> in views, and styles from app_styles.dart.

---

### 1. SearchViewModel — lib/viewmodel/search_viewmodel.dart

Create `SearchViewModel extends ChangeNotifier` with:

- A `SearchResults` data class (deals, places, cuisines lists) defined in the same file.
- `SearchResults get results` — current results, defaults to empty.
- `bool get isLoading` — true while fetching.
- `String get query` — the last searched query.
- `Future<void> search(String query)` method that:
  1. Sets `isLoading = true` and notifies listeners.
  2. Uses `PlaceRepository`, `CuisineRepository`, and `DealRepository` — call `.watchAll().first`
     on each to get a one-time fetch (do all three in parallel with `Future.wait`).
  3. Filters each list client-side with case-insensitive substring matching:
     - Deals: match `dealName` or `dealDesc`
     - Places: match `name`
     - Cuisines: match `name`
  4. Sets `results` and `isLoading = false`, then notifies listeners.
- A `clear()` method that resets results and query.

Do NOT use streams in the viewmodel — one-shot `Future` fetch per search call is correct here.

---

### 2. SearchResultsScreen — lib/views/search_results.dart

Implement the existing empty placeholder as a `StatelessWidget`.

- Accepts a `String initialQuery` constructor parameter.
- Wraps itself in a `ChangeNotifierProvider<SearchViewModel>` and immediately calls
  `search(initialQuery)` in a `PostFrameCallback` (or via `context.read<SearchViewModel>().search(initialQuery)` inside `initState` if you convert to StatefulWidget — either is fine).
- Layout:
  - `Scaffold` with an `AppBar` containing a pre-filled `TextField` search input
    (so the user can refine the query). On `onSubmitted`, call `viewModel.search(newQuery)`.
  - Body: `Consumer<SearchViewModel>` that shows:
    - A `CircularProgressIndicator` while `isLoading` is true.
    - A "No results found" centred message if `results.isEmpty` and not loading.
    - Otherwise, a `ListView` with three labelled sections (only render a section if it
      has results):
      - **Deals** — each item shows `dealName` and `dealDesc` in a `Card` with
        `color: cardBackgroundColour` from `app_styles.dart`.
      - **Places** — each item shows `name` and `ratingAverage` (formatted to 1 decimal).
      - **Cuisines** — each item shows `name`.
    - Section headers use `heading2` from `app_styles.dart`.

Navigation on tap:
  - Deal → `Navigator.push` to `DealDetailScreen(deal: deal)`
  - Place → `Navigator.push` to `RestaurantDetailScreen(place: place)`
  - Cuisine → `Navigator.push` to `CuisineDealsScreen(cuisine: cuisine)`

---

### 3. DealDetailScreen — lib/views/deal_detail_screen.dart

Create a `StatelessWidget` that accepts a `Deal deal` parameter.

- `Scaffold` with an `AppBar` whose title is `deal.dealName`.
- Body: scrollable `Column` (use `SingleChildScrollView`) showing:
  - Deal name (`heading1` style)
  - Deal description (body text)
  - Place name resolved via `FutureBuilder` on `deal.placeID?.get()` — show as a
    labelled row using the same `_InfoRow` pattern from `deal_card.dart`
  - Cuisine names resolved from `deal.cuisineID` references (same pattern as
    `DealCard._refsToText`)
  - Meal types resolved from `deal.mealType` references
  - Expiry date formatted as `DD/MM/YYYY HH:MM` if present
- Use `cardBackgroundColour` as the background for the detail content area.

---

### 4. CuisineDealsScreen — lib/views/cuisine_deals_screen.dart

Create a `StatelessWidget` that accepts a `Cuisine cuisine` parameter.

- `Scaffold` with an `AppBar` whose title is `cuisine.name`.
- Body: `StreamBuilder<List<Deal>>` using `DealRepository().watchAll()`, filtered in the
  builder to only include deals where `deal.cuisineID` contains a `DocumentReference`
  whose ID equals `cuisine.id`.
- Render each matching deal using the existing `DealCard` widget.
- Show "No deals found for this cuisine." if the filtered list is empty.

---

### 5. HomeScreen — lib/views/home_screen.dart (modify)

Wire up the existing search `TextField`:
- Add `onSubmitted: (query) { ... }` to the `TextField`.
- On submit, if `query.trim()` is not empty, navigate to `SearchResultsScreen(initialQuery: query.trim())`.
- Do NOT add any viewmodel or state to HomeScreen for search — all logic lives in
  `SearchResultsScreen` and `SearchViewModel`.

---

### Constraints

- Follow the existing file/import structure exactly. Do not introduce new packages.
- Use `const` constructors wherever possible.
- Do not use `StatefulWidget` unless strictly necessary.
- All colours must come from `app_styles.dart` — do not hardcode hex values.
- Do not add comments unless the logic is non-obvious.
```

## Follow-up Prompts

## What needed manual fixing
