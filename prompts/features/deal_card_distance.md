# Deal Card Distance Display

**Date:** 2026-05-05
**Model:** Claude Sonnet 4.6
**Files to generate:**
- `lib/views/deal_card.dart` (modify — add distance row, accept userPosition parameter)
- `lib/viewmodel/home_viewmodel.dart` (modify — expose userPosition getter)
- `lib/viewmodel/all_deals_viewmodel.dart` (modify — expose userPosition getter)
- `lib/views/home_screen.dart` (modify — pass userPosition to DealCard)
- `lib/views/all_deals_screen.dart` (modify — pass userPosition to DealCard)

## App Context

Flutter + Firebase food deals app. Uses Provider, Repository pattern, and ChangeNotifier ViewModels.
Styles are centralised in `app_styles.dart`.

`DealCard` is a `StatelessWidget` used in five screens:
`home_screen.dart`, `all_deals_screen.dart`, `restaurant_detail_screen.dart`,
`cuisine_deals_screen.dart`, and `meal_type_deals_screen.dart`.

The card currently shows (top to bottom):
1. Bold header: "PlaceName - DealName" (resolved via `FutureBuilder<DocumentSnapshot>` on `deal.placeID`)
2. Deal description
3. Expiry row: clock icon + "Expires dd/mm/yyyy @ hh:mm"
4. Cuisine/meal type chip buttons

A new row should appear directly below the expiry row showing the straight-line distance
from the user to the place, formatted as "X.X miles away" (e.g. "0.8 miles away").

`HomeViewModel` and `AllDealsViewModel` already fetch `Position? _userPosition`
via `geolocator` on init (added in the location_sort feature). This needs to be
exposed and passed down to `DealCard`.

`DealCard` already calls `deal.placeID!.get()` in a `FutureBuilder` for the header.
Firestore caches document reads, so a second `.get()` call on the same reference
in the same card is effectively free.

## Data Model

```dart
// Deal — lib/models/deal.dart
class Deal {
  final DocumentReference? placeID;
}

// Place — stored in Firestore /places/{id}
// The 'location' field is a GeoPoint — access via:
// final geo = data?['location'] as GeoPoint?;
// geo.latitude, geo.longitude
```

## Firestore Path

```
/places/{id}  — read via deal.placeID!.get() (cached by Firestore SDK)
```

## Prompt

```
You are modifying a Flutter + Firebase food deals app.
Follow existing patterns exactly — repository layer, styles from app_styles.dart.

---

### 1. deal_card.dart — add userPosition parameter and distance row

Add an optional `Position?` parameter to `DealCard`:

```dart
import 'package:geolocator/geolocator.dart';

class DealCard extends StatelessWidget {
  final Deal deal;
  final Position? userPosition;

  const DealCard({super.key, required this.deal, this.userPosition});
  ...
}
```

Add a distance row directly below the existing expiry row in the Column.
The distance row is only shown when `deal.placeID != null` AND `userPosition != null`.
Use a second `FutureBuilder<DocumentSnapshot>` on `deal.placeID!.get()` (the Firestore
SDK caches this — it does not cause an extra network read).

Inside the builder:
- If `!snapshot.hasData`, return `const SizedBox.shrink()`
- Extract: `final geo = (snapshot.data!.data() as Map<String, dynamic>?)?['location'] as GeoPoint?;`
- If `geo == null`, return `const SizedBox.shrink()`
- Compute distance in metres:
  ```dart
  final metres = Geolocator.distanceBetween(
    userPosition!.latitude,
    userPosition!.longitude,
    geo.latitude,
    geo.longitude,
  );
  ```
- Convert to miles: `final miles = (metres / 1609.344).toStringAsFixed(1);`
- Return:
  ```dart
  Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Row(
      children: [
        const Icon(Icons.place, size: 14),
        const SizedBox(width: 4),
        Text('$miles miles away'),
      ],
    ),
  )
  ```

The full Column children order after this change:
1. Header FutureBuilder (PlaceName - DealName, or just DealName if placeID null)
2. SizedBox(height: 4)
3. Text(deal.dealDesc)
4. SizedBox(height: 8)
5. Expiry row (if deal.expiresAt != null)
6. Distance row FutureBuilder (if deal.placeID != null && userPosition != null)
7. Chips Wrap (if cuisineID or mealType non-empty)

---

### 2. home_viewmodel.dart — expose userPosition getter

Add this getter (the field `_userPosition` already exists):

```dart
Position? get userPosition => _userPosition;
```

---

### 3. all_deals_viewmodel.dart — expose userPosition getter

Add the same getter:

```dart
Position? get userPosition => _userPosition;
```

---

### 4. home_screen.dart — pass userPosition to DealCard

In the `Consumer<HomeViewModel>` builder, the `ListView.builder` currently creates:
  `DealCard(deal: deals[index])`

Change to:
  `DealCard(deal: deals[index], userPosition: vm.userPosition)`

---

### 5. all_deals_screen.dart — pass userPosition to DealCard

In the `Consumer<AllDealsViewModel>` builder, the `ListView.builder` currently creates:
  `DealCard(deal: vm.deals[index])`

Change to:
  `DealCard(deal: vm.deals[index], userPosition: vm.userPosition)`

---

### Screens that do NOT need changes

`restaurant_detail_screen.dart`, `cuisine_deals_screen.dart`,
`meal_type_deals_screen.dart` all call `DealCard(deal: deals[index])` with no
`userPosition` — this is valid since `userPosition` is optional (defaults to null)
and the distance row will simply not appear.

---

### Constraints

- No new packages (`geolocator` is already added).
- `const` wherever possible.
- No comments unless logic is non-obvious.
- All colours/styles from `app_styles.dart`.
```

## Follow-up Prompts

## What needed manual fixing
