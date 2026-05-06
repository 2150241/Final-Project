# All Active Deals Screen

**Date:** 2026-05-03
**Model:** Claude Sonnet 4.6
**Files to generate:**
- `lib/views/all_deals_screen.dart` (new)
- `lib/views/home_screen.dart` (modify — wire up "See all" tap)

## App Context

Flutter + Firebase food deals app. Uses Provider, Repository pattern, and ChangeNotifier ViewModels.
Styles are centralised in `app_styles.dart`.

The home screen has a "Today's picks" section with a "See all" `GestureDetector` whose
`onTap` is currently empty (`onTap: () {}`). This should navigate to a new
`AllDealsScreen` showing all deals that haven't expired yet, sorted soonest-expiring first.

Existing relevant code:
- `DealRepository.watchActive()` — streams deals where `expiresAt > now` (Firestore: `deals`)
- `DealCard` — existing card widget used throughout the app, already tappable
- Sorting pattern already used in `HomeViewModel.deals` — sort by `expiresAt` ascending, nulls last

## Data Model

```dart
// Deal — lib/models/deal.dart (relevant fields)
class Deal {
  final String dealName;
  final Timestamp? expiresAt;
  // ... other fields
}
```

## Firestore Path

```
/deals    — filtered by expiresAt > now via DealRepository.watchActive()
```

## Prompt

```
You are building a new screen for a Flutter + Firebase food deals app.
Follow existing patterns exactly — repository layer, no viewmodel needed for
a simple stream screen, and styles from app_styles.dart.

---

### 1. all_deals_screen.dart — new screen

Create `AllDealsScreen` as a `StatelessWidget` with no constructor parameters.

- `Scaffold` with `AppBar(title: const Text('All Deals'))`.
- Body: `StreamBuilder<List<Deal>>` using `DealRepository().watchActive()`.
  - While waiting: `Center(child: CircularProgressIndicator())`
  - On error: `Center(child: Text('Error: ${snapshot.error}'))`
  - On empty data: `Center(child: Text('No active deals found.'))`
  - On data: sort the list by `expiresAt` ascending (soonest first, nulls last),
    then render in a `ListView.builder` with
    `padding: EdgeInsets.symmetric(horizontal: 28, vertical: 16)`.
    Each item is a `DealCard(deal: deals[index])`.

Sorting logic:
```dart
final deals = (snapshot.data ?? [])
  ..sort((a, b) {
    if (a.expiresAt == null && b.expiresAt == null) return 0;
    if (a.expiresAt == null) return 1;
    if (b.expiresAt == null) return -1;
    return a.expiresAt!.compareTo(b.expiresAt!);
  });
```

Required imports: `DealRepository` from `restaurant_repository.dart`,
`Deal` from `deal.dart`, `DealCard` from `deal_card.dart`.

---

### 2. home_screen.dart — wire up "See all" tap

Find the `GestureDetector` wrapping the "See all" text under the "Today's picks"
header. Its `onTap` is currently empty. Replace it with:

```dart
onTap: () => Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => const AllDealsScreen()),
),
```

Import `all_deals_screen.dart`.

---

### Constraints

- No new packages. `const` wherever possible.
- Do not use `StatefulWidget`.
- All colours/styles from `app_styles.dart`.
- No comments unless logic is non-obvious.
```

## Follow-up Prompts

Show all deals INCLUDING today.

## What needed manual fixing

