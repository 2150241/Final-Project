# Deal Card Cuisine & Meal Type Tag Buttons

**Date:** 2026-05-03
**Model:** Claude Sonnet 4.6
**Files to generate:**
- `lib/views/deal_card.dart` (modify)
- `lib/views/meal_type_deals_screen.dart` (new)
- `lib/views/app_styles.dart` (modify — add tag button style)

## App Context

Flutter + Firebase food deals app. Uses Provider, Repository pattern, and ChangeNotifier ViewModels.
Styles are centralised in `app_styles.dart`. Existing screens:
- `CuisineDealsScreen(cuisine: Cuisine)` — shows all deals for a cuisine
- `MealTypeDealsScreen` — does not exist yet, needs creating (same pattern as CuisineDealsScreen)

Existing relevant repositories:
- `DealRepository` — `watchAll()` → `Stream<List<Deal>>`  (Firestore: `deals`)
- `MealTypeRepository` — `watchAll()` → `Stream<List<MealType>>` (Firestore: `mealTypes`)

## Data Model

```dart
// MealType — lib/models/meal_type.dart
class MealType {
  final String id;
  final String name;
}

// Deal — lib/models/deal.dart (relevant fields)
class Deal {
  final List<DocumentReference> cuisineID;  // refs to /cuisines
  final List<DocumentReference> mealType;   // refs to /mealTypes
}

// Cuisine — lib/models/cuisine.dart
class Cuisine {
  final String id;
  final String name;
}
```

## Firestore Path

```
/cuisines       — Cuisine documents
/mealTypes      — MealType documents
/deals          — Deal documents (cuisineID and mealType fields are arrays of DocumentReferences)
```

## Prompt

```
You are modifying a Flutter + Firebase food deals app. Follow existing patterns exactly —
repository layer, ChangeNotifier viewmodel, and styles from app_styles.dart.

---

### 1. app_styles.dart — add tag button style

Add a `tagButtonStyle` constant (use `final ButtonStyle`) for the tappable chip buttons
that will appear on deal cards. Style it to match the existing cuisine pill buttons
on the home screen: grey background, no border, small rounded corners, compact padding.
Use existing named colours where possible.

```dart
final ButtonStyle tagButtonStyle = OutlinedButton.styleFrom(
  backgroundColor: const Color(0xFFD0D0D0),
  foregroundColor: Colors.black,
  side: BorderSide.none,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
  minimumSize: Size.zero,
  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  textStyle: const TextStyle(fontSize: 12),
);
```

---

### 2. deal_card.dart — replace Cuisines and Meal Types InfoRows with tag buttons

In the `DealCard` widget:

- Remove the two `InfoRow` lines for `cuisineID` and `mealType`.
- Remove the `_refsToText` helper method — it is no longer needed.
- Replace with a single `Wrap` widget that renders all cuisine and meal type refs
  as tappable buttons, combined into one group (no separate labels).
- Use `Wrap(spacing: 6, runSpacing: 6, children: [...])`.

For name resolution, create two private helper widgets in the same file:

**`_CuisineChip`** — `StatelessWidget` that accepts a `DocumentReference ref`:
- Uses `FutureBuilder<DocumentSnapshot>` on `ref.get()`.
- While loading: returns `const SizedBox.shrink()`.
- On data: constructs `Cuisine.fromFirestore(data, ref.id)` and shows an
  `OutlinedButton` with `style: tagButtonStyle` and `child: Text(cuisine.name)`.
- On tap: `Navigator.push` to `CuisineDealsScreen(cuisine: cuisine)`.

**`_MealTypeChip`** — same pattern as `_CuisineChip` but constructs
`MealType.fromFirestore(data, ref.id)` and navigates to
`MealTypeDealsScreen(mealType: mealType)`.

In `DealCard.build`, replace the removed InfoRows with:
```dart
if (deal.cuisineID.isNotEmpty || deal.mealType.isNotEmpty)
  Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      ...deal.cuisineID.map((ref) => _CuisineChip(ref: ref)),
      ...deal.mealType.map((ref) => _MealTypeChip(ref: ref)),
    ],
  ),
```

Required imports to add: `cuisine.dart`, `meal_type.dart`,
`cuisine_deals_screen.dart`, `meal_type_deals_screen.dart`.

---

### 3. meal_type_deals_screen.dart — new screen (mirror of CuisineDealsScreen)

Create `MealTypeDealsScreen` as a `StatelessWidget` accepting `MealType mealType`.

- `Scaffold` with `AppBar(title: Text(mealType.name))`.
- Body: `StreamBuilder<List<Deal>>` using `DealRepository().watchAll()`, filtered
  in the builder to only include deals where `deal.mealType` contains a
  `DocumentReference` whose `.id == mealType.id`.
- Render each matching deal using the existing `DealCard` widget.
- Show `'No deals found.'` centred if the filtered list is empty.
- Show `CircularProgressIndicator` while waiting.
- Handle errors with `Center(child: Text('Error: ${snapshot.error}'))`.

---

### Constraints

- Follow the existing file/import structure exactly. Do not introduce new packages.
- Use `const` constructors wherever possible.
- Do not use `StatefulWidget` unless strictly necessary.
- All colours and styles must come from `app_styles.dart` — do not hardcode values
  in screen files.
- Do not add comments unless the logic is non-obvious.
```

## Follow-up Prompts

The buttons need to be bigger in height, with all the text transformed to lower case, and the font as Work Sans Medium please. 

## What needed manual fixing

Increasing the height of the buttons vertical padding in app_styles.dart