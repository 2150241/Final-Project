# Today's Picks — Expiring Today Filter

**Date:** 2026-05-03
**Model:** Claude Sonnet 4.6
**Files to generate:**
- `lib/repositories/restaurant_repository.dart` (modify — add `watchExpiringToday()`)
- `lib/viewmodel/home_viewmodel.dart` (modify — use `watchExpiringToday()`)

## App Context

Flutter + Firebase food deals app. Uses Provider, Repository pattern, and ChangeNotifier ViewModels.
The home screen has a "Today's Picks" section driven by `HomeViewModel.deals`, which currently
streams all deals sorted by `expiresAt` ascending. The goal is to restrict this to only deals
whose `expiresAt` falls within today's date (midnight → 23:59:59).

Existing repository: `DealRepository` in `lib/repositories/restaurant_repository.dart`.
Already has `watchAll()` and `watchActive()`. The new method follows the same pattern.

## Data Model

```dart
// Deal — lib/models/deal.dart (relevant field)
class Deal {
  final Timestamp? expiresAt; // Firestore Timestamp — may be null
}
```

## Firestore Path

```
/deals    — expiresAt field is a Firestore Timestamp
```

## Prompt

```
You are modifying a Flutter + Firebase food deals app.
Follow the existing repository and viewmodel patterns exactly.

---

### 1. DealRepository — lib/repositories/restaurant_repository.dart

Add a new method `watchExpiringToday()` that returns `Stream<List<Deal>>`.

It should query the `deals` collection filtering to only documents where `expiresAt`
falls within today — from the very start of today (00:00:00) to the very start of
tomorrow (00:00:00), exclusive of tomorrow's start:

```dart
Stream<List<Deal>> watchExpiringToday() {
  final now = DateTime.now();
  final startOfToday = DateTime(now.year, now.month, now.day);
  final startOfTomorrow = startOfToday.add(const Duration(days: 1));

  return _db
      .collection('deals')
      .where('expiresAt', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfToday))
      .where('expiresAt', isLessThan: Timestamp.fromDate(startOfTomorrow))
      .snapshots()
      .map(
        (snapshot) => snapshot.docs
            .map((doc) => Deal.fromFirestore(doc.data(), doc.id))
            .toList(),
      );
}
```

---

### 2. HomeViewModel — lib/viewmodel/home_viewmodel.dart

Update the `deals` getter to use `watchExpiringToday()` instead of `watchAll()`.
Keep the existing sort by `expiresAt` ascending (soonest expiring first, nulls last).

The result should be:

```dart
Stream<List<Deal>> get deals =>
    _dealRepository.watchExpiringToday().map((list) {
      return list
        ..sort((a, b) {
          if (a.expiresAt == null && b.expiresAt == null) return 0;
          if (a.expiresAt == null) return 1;
          if (b.expiresAt == null) return -1;
          return a.expiresAt!.compareTo(b.expiresAt!);
        });
    });
```

---

### Constraints

- Do not introduce new packages.
- Do not modify any view files — this change is purely in the repository and viewmodel layers.
- Do not add comments unless the logic is non-obvious.
- Deals with a null `expiresAt` are excluded automatically by the Firestore query
  (they have no value to match the range filter), which is the correct behaviour.
```

## Follow-up Prompts

## What needed manual fixing
