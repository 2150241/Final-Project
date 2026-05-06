# Deal Detail Screen

**Date:** 2026-05-03
**Model:** Claude Sonnet 4.6
**Files to generate:**
- `lib/views/deal_card.dart` (modify — make card tappable; make `_CuisineChip` and `_MealTypeChip` public)
- `lib/views/deal_detail_screen.dart` (modify — update content to match current card format)

## App Context

Flutter + Firebase food deals app. Uses Provider, Repository pattern, and ChangeNotifier ViewModels.
Styles are centralised in `app_styles.dart`.

`DealDetailScreen` already exists but is out of date:
- It still uses `_refsToText` (text labels) for cuisines and meal types instead of chip buttons
- Expiry is formatted as `dd/mm/yyyy hh:mm` instead of `Expires dd/mm/yyyy @ hh:mm`
- Place shows as `InfoRow(label: 'Place', value: name)` instead of plain `Text(name)`
- Deal cards are not yet tappable — nothing navigates to `DealDetailScreen`

`DealCard` lives in `lib/views/deal_card.dart` and contains two private chip widgets:
`_CuisineChip` and `_MealTypeChip`. These need to be made public so `DealDetailScreen`
can reuse them.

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
```

## Firestore Path

```
/deals      — Deal documents
/places     — resolved via deal.placeID reference
/cuisines   — resolved via deal.cuisineID references
/mealTypes  — resolved via deal.mealType references
```

## Prompt

```
You are modifying a Flutter + Firebase food deals app.
Follow existing patterns exactly — repository layer, ChangeNotifier viewmodel,
Consumer<T> in views, and styles from app_styles.dart.

---

### 1. deal_card.dart — make chip widgets public and card tappable

**Make chip widgets public:**
Rename `_CuisineChip` → `CuisineChip` and `_MealTypeChip` → `MealTypeChip`
(remove the underscore prefix). Update all references within the file.

**Make DealCard tappable:**
Wrap the existing `Card` widget in a `GestureDetector` with `onTap` that navigates
to `DealDetailScreen(deal: deal)`. Import `deal_detail_screen.dart`.

The navigation must be added to the `DealCard` widget itself so that tapping works
everywhere the card is used (home screen, cuisine deals screen, meal type deals screen).

---

### 2. deal_detail_screen.dart — update content to match current card format

Rewrite the body content to exactly match what `DealCard` currently displays:

**Remove:**
- `_refsToText` helper method
- `InfoRow` usage for place, cuisines, and meal types
- The outer `Container` with `cardBackgroundColour` background

**Keep:**
- `AppBar(title: Text(deal.dealName))`
- `SingleChildScrollView` with padding

**Body column contents (in order):**

1. Deal name — `Text(deal.dealName, style: heading1)`
2. Deal description — `Text(deal.dealDesc)`
3. `SizedBox(height: 8)`
4. Place name — `FutureBuilder<DocumentSnapshot>` on `deal.placeID?.get()`:
   - While loading: `SizedBox.shrink()`
   - On data: plain `Text(name)` — no label, no InfoRow
5. Cuisine + meal type chips — if either list is non-empty, show:
   ```dart
   Wrap(
     spacing: 6,
     runSpacing: 6,
     children: [
       ...deal.cuisineID.map((ref) => CuisineChip(ref: ref)),
       ...deal.mealType.map((ref) => MealTypeChip(ref: ref)),
     ],
   )
   ```
   Import `CuisineChip` and `MealTypeChip` from `deal_card.dart`.
6. Expiry — if `deal.expiresAt != null`, show:
   ```dart
   Row(
     children: [
       const Icon(Icons.access_time, size: 14),
       const SizedBox(width: 4),
       Text('Expires ${_formatDate(deal.expiresAt!)}'),
     ],
   )
   ```
   Keep the existing `_formatDate` method but update it to return
   `'${dt.day}/${dt.month}/${dt.year} @ $hour:$minute'` (with ` @ ` between date and time).

Spacing between items: wrap each item (except the deal name) in
`Padding(padding: EdgeInsets.only(top: 8))` for consistent vertical rhythm.

---

### Constraints

- No new packages. `const` wherever possible.
- All colours and styles from `app_styles.dart`.
- No comments unless logic is non-obvious.
- Do not modify any other screen files — navigation to DealDetailScreen is
  handled by making DealCard itself tappable.
```

## Follow-up Prompts

## What needed manual fixing
