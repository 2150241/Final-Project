# Place Deals Screen

**Date:** 2026-05-03
**Model:** Claude Sonnet 4.6
**Files to generate:**
- `lib/views/restaurant_detail_screen.dart` (modify — replace redundant body with deals list)

## App Context

Flutter + Firebase food deals app. Uses Provider, Repository pattern, and ChangeNotifier ViewModels.
Styles are centralised in `app_styles.dart`.

`RestaurantDetailScreen` currently accepts a `Place place` parameter and shows a
placeholder body with the place name, star rating, and review count. This is redundant
since the place name already appears in the AppBar title.

The screen should instead show all deals associated with that place, using the existing
`DealCard` widget. Deals are linked to places via `deal.placeID` — a `DocumentReference`
pointing to `/places/{id}`. Filtering is done client-side by comparing `deal.placeID?.id`
to `place.id`.

Navigation to this screen is already wired up in `search_results.dart`:
`RestaurantDetailScreen(place: place)` — no changes needed there.

## Data Model

```dart
// Place — lib/models/place.dart (relevant fields)
class Place {
  final String id;
  final String name;
}

// Deal — lib/models/deal.dart (relevant field)
class Deal {
  final DocumentReference? placeID; // ref to /places/{id}
}
```

## Firestore Path

```
/deals    — filtered client-side by deal.placeID?.id == place.id
/places   — Place document passed in as constructor parameter
```

## Prompt

```
You are modifying a Flutter + Firebase food deals app.
Follow existing patterns exactly — repository layer and styles from app_styles.dart.

---

### restaurant_detail_screen.dart — replace body with deals list

Rewrite `RestaurantDetailScreen` to show all deals for the given place.

Keep:
- `StatelessWidget` with `final Place place` constructor parameter
- `AppBar(title: Text(place.name))`

Remove:
- The placeholder body showing rating and review count
- The star icon row

Replace the body with a `StreamBuilder<List<Deal>>` using `DealRepository().watchAll()`:
- While waiting: `Center(child: CircularProgressIndicator())`
- On error: `Center(child: Text('Error: ${snapshot.error}'))`
- Filter the deals list client-side to only include deals where
  `deal.placeID?.id == place.id`
- If filtered list is empty: `Center(child: Text('No deals found.'))`
- On data: render in a `ListView.builder` with
  `padding: EdgeInsets.symmetric(horizontal: 28, vertical: 16)`.
  Each item is a `DealCard(deal: deals[index])`.

Required imports: `DealRepository` from `restaurant_repository.dart`,
`Deal` from `deal.dart`, `DealCard` from `deal_card.dart`.
Remove unused imports: `app_styles.dart` (if no longer needed).

---

### Constraints

- No new packages. `const` wherever possible. No `StatefulWidget`.
- No comments unless logic is non-obvious.
```

## Follow-up Prompts

## What needed manual fixing
CircularProgressIndictor() was removed: additional code bloat at this stage. May be added again at a later stage. 
