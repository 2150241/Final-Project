# Unit & Widget Tests

**Date:** 2026-05-06
**Model:** Claude Sonnet 4.6
**Files to generate:**
- test/app_test.dart

**Files to delete:**
- test/models/deal.dart

**Files to modify:**
- lib/viewmodel/search_viewmodel.dart
- lib/views/search_results.dart

## App Context

Flutter + Firebase mobile app (Portsmouth-based restaurant deal finder). Provider for state management, MaterialPageRoute for navigation, no named routes. All repositories already accept `FirebaseFirestore? db` for test injection. `fake_cloud_firestore` is already in dev_dependencies.

Key models:
- `Deal` — id, dealName, dealDesc, placeID (DocumentReference?), cuisineID (List<DocumentReference>), mealType (List<DocumentReference>), createdAt (Timestamp?), expiresAt (Timestamp?)
- `Place` — id, name, location (GeoPoint?), ratingAverage (double), ratingCount (int), cuisineID, placeType

Key widgets:
- `DealCard(deal: Deal, userPosition: LocationData?)` — StatelessWidget, wraps in GestureDetector → navigates to DealDetailScreen on tap, shows distance when userPosition is non-null
- `DealDetailScreen(deal: Deal)` — StatelessWidget, AppBar title is deal.dealName
- `SearchResultsScreen(initialQuery: String, viewModel: SearchViewModel?)` — StatefulWidget, shows grouped results (Deals / Places / Cuisines)

## Data Model

```dart
// Already defined in lib/models/ — no new models needed.
// Use these Firestore document shapes in tests:

// deals collection
{
  'dealName': 'Half-price pizza',
  'dealDesc': '50% off all pizzas on Tuesdays',
  'expiresAt': Timestamp,   // today + 1 hour
  'cuisineID': [],
  'mealType': [],
}

// places collection
{
  'name': 'Pizza Palace',
  'ratingAverage': 4.5,
  'ratingCount': 120,
  'location': GeoPoint(50.8198, -1.0880), // Portsmouth
  'cuisineID': [],
}
```

## Firestore Path

```
/deals/{dealId}
/places/{placeId}
/cuisines/{cuisineId}
```

## Prompt

```
You are writing tests for a Flutter + Firebase app. Follow every instruction exactly.

---

### Step 1 — Prerequisite source changes (do these first, before writing any tests)

1a. In `lib/viewmodel/search_viewmodel.dart`, add an optional `FirebaseFirestore? db`
    parameter to `SearchViewModel`'s constructor and pass it through to each repository:

    SearchViewModel([FirebaseFirestore? db])
        : _dealRepository = DealRepository(db: db),
          _placeRepository = PlaceRepository(db: db),
          _cuisineRepository = CuisineRepository(db: db);

1b. In `lib/views/search_results.dart`, add an optional `SearchViewModel? viewModel`
    named parameter to `SearchResultsScreen`. In `initState`, use the injected
    viewModel if provided, otherwise construct the default one:

    class SearchResultsScreen extends StatefulWidget {
      final String initialQuery;
      final SearchViewModel? viewModel; // nullable, for tests only

      const SearchResultsScreen({
        super.key,
        required this.initialQuery,
        this.viewModel,
      });
      ...
    }

    // in _SearchResultsScreenState.initState:
    _viewModel = widget.viewModel ?? SearchViewModel();

---

### Step 2 — Delete all existing test files

Delete these files entirely:
- test/models/deal.dart

---

### Step 3 — Create test/app_test.dart

Write 13 tests in a single file `test/app_test.dart`.
Import only from `flutter_test`, `fake_cloud_firestore`, `cloud_firestore`,
`location`, `provider`, and the app's own lib/ files.
Do NOT import firebase_core or call Firebase.initializeApp().

Use `testWidgets()` for all widget tests. Use `test()` for the two pure
repository/JSON tests. Group related tests with `group()`.

Helper at the top of the file — a function that wraps a widget for testing:

  Widget _wrap(Widget child) => MaterialApp(home: child);

---

#### Group 1: JSON parsing via FakeFirebaseFirestore (2 tests using test())

Test 1 — Deal parsed correctly from Firestore
  - Create FakeFirebaseFirestore instance
  - Add a document to 'deals' with fields:
      dealName: 'Half-price pizza'
      dealDesc: '50% off all pizzas on Tuesdays'
      expiresAt: Timestamp.fromDate(DateTime.now().add(Duration(hours: 1)))
      cuisineID: []
      mealType: []
  - Instantiate DealRepository(db: fakeFirestore)
  - Call watchAll().first to get the list
  - Assert list has 1 element
  - Assert deal.dealName == 'Half-price pizza'
  - Assert deal.dealDesc == '50% off all pizzas on Tuesdays'
  - Assert deal.expiresAt is not null

Test 2 — Place parsed correctly with ratingAverage from Firestore
  - Create FakeFirebaseFirestore instance
  - Add a document to 'places' with fields:
      name: 'Pizza Palace'
      ratingAverage: 4.5
      ratingCount: 120
      cuisineID: []
  - Instantiate PlaceRepository(db: fakeFirestore)
  - Call watchAll().first to get the list
  - Assert list has 1 element
  - Assert place.name == 'Pizza Palace'
  - Assert place.ratingAverage == 4.5
  - Assert place.ratingCount == 120

---

#### Group 2: DealCard widget (5 tests using testWidgets())

Build a Deal directly in each test — do NOT use Firestore. Construct:
  final deal = Deal(
    id: 'test-deal',
    dealName: 'Half-price pizza',
    dealDesc: '50% off all pizzas',
    cuisineID: [],
    mealType: [],
    expiresAt: Timestamp.fromDate(DateTime(2026, 5, 6, 18, 0)),
  );

Test 3 — DealCard uses Card widget
  - Pump _wrap(DealCard(deal: deal))
  - Assert find.byType(Card) findsOneWidget

Test 4 — DealCard displays deal name and description
  - Pump _wrap(DealCard(deal: deal))
  - Assert find.text('Half-price pizza') findsOneWidget
  - Assert find.text('50% off all pizzas') findsOneWidget

Test 5 — DealCard displays formatted expiry time
  - Pump _wrap(DealCard(deal: deal))
  - Assert find.textContaining('6/5/2026') findsOneWidget  (day/month/year format)

Test 6 — DealCard displays distance when userPosition is provided
  - Create LocationData.fromMap({'latitude': 50.8198, 'longitude': -1.0880, 'accuracy': 10.0})
  - Create FakeFirebaseFirestore, add a place doc at 'places/place1' with:
      name: 'Pizza Palace'
      location: GeoPoint(50.8100, -1.0800)
  - Construct a Deal with placeID pointing to that fake place ref:
      placeID: fakeFirestore.collection('places').doc('place1')
  - Pump _wrap(DealCard(deal: dealWithPlace, userPosition: locationData))
  - Call tester.pumpAndSettle() to resolve FutureBuilders
  - Assert find.textContaining('miles away') findsOneWidget

Test 7 — Tapping DealCard navigates to DealDetailScreen
  - Pump _wrap(DealCard(deal: deal))
  - Tap find.byType(GestureDetector).first
  - Call pumpAndSettle()
  - Assert find.byType(DealDetailScreen) findsOneWidget

---

#### Group 3: DealDetailScreen (2 tests using testWidgets())

Use the same deal object as Group 2 (no placeID).

Test 8 — DealDetailScreen shows deal name in AppBar
  - Pump _wrap(DealDetailScreen(deal: deal))
  - Assert find.text('Half-price pizza') findsWidgets  (appears in AppBar)

Test 9 — DealDetailScreen shows deal description
  - Pump _wrap(DealDetailScreen(deal: deal))
  - Assert find.text('50% off all pizzas') findsOneWidget

---

#### Group 4: Search results (4 tests using testWidgets())

Each test in this group:
1. Creates a FakeFirebaseFirestore
2. Seeds it with documents
3. Creates a SearchViewModel(fakeFirestore) and calls search(query)
4. Awaits the search (use tester.pump with a short delay or pumpAndSettle)
5. Pumps SearchResultsScreen(initialQuery: query, viewModel: vm)
6. Calls pumpAndSettle() to settle state

Test 10 — SearchResultsScreen displays deal results matching query
  - Seed 'deals' with { dealName: 'Half-price pizza', dealDesc: '50% off', cuisineID: [], mealType: [] }
  - Search for 'pizza'
  - Assert find.text('Deals') findsOneWidget  (section heading)
  - Assert find.text('Half-price pizza') findsOneWidget

Test 11 — SearchResultsScreen displays place with star rating
  - Seed 'places' with { name: 'Pizza Palace', ratingAverage: 4.5, ratingCount: 120, cuisineID: [] }
  - Search for 'palace'
  - Assert find.text('Places') findsOneWidget  (section heading)
  - Assert find.text('Pizza Palace') findsOneWidget
  - Assert find.byIcon(Icons.star) findsOneWidget
  - Assert find.text('4.5') findsOneWidget

Test 12 — SearchResultsScreen shows no results message when query has no match
  - Use an empty FakeFirebaseFirestore (no documents seeded)
  - Search for 'nonexistent'
  - Assert find.text('No results found.') findsOneWidget

Test 13 — Tapping a deal result in SearchResultsScreen navigates to DealDetailScreen
  - Seed 'deals' with { dealName: 'Half-price pizza', dealDesc: '50% off', cuisineID: [], mealType: [] }
  - Search for 'pizza'
  - Tap find.text('Half-price pizza')
  - Call pumpAndSettle()
  - Assert find.byType(DealDetailScreen) findsOneWidget

---

### Rules

- All testWidgets() tests must call tester.pumpWidget() exactly once.
- Use pumpAndSettle() after any tap or async state change.
- Never call Firebase.initializeApp() or mock FirebaseApp.
- Never use mockito or any package not already in pubspec.yaml.
- Do not add print statements or debug output.
- Keep each test under 25 lines.
- Run the tests after writing them with: flutter test test/app_test.dart
  If any test fails, fix it before finishing.
```

## Follow-up Prompts

## What needed manual fixing

Moving tests into relevant folders in /test directory.
Due to time constraints, only chose a few to use and check. 
