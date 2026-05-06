# UP2150241 

This is a mobile app for finding local food deals. 

## Features

- Home screen with a "Today's picks" list (deals expiring today, sorted by distance)
- Cuisine filter row 
- "See all" screen listing all active deals, sorted by distance then expiry
- Search across deal names and descriptions
- Deal cards showing place name, description, expiry time, distance, and cuisine/meal type tags
- Deal detail and restaurant detail screens
- Distance display ("X.X miles away") using the device location

## Installation and Setup Instructions

### Prerequisites

- Flutter SDK 
- Dart SDK 
- Xcode 

### Step-by-Step Installation Guide

1. Install dependencies:
   ```bash
   flutter pub get
   ```

2. Generate serialisation files:
   ```bash
   dart run build_runner build
   ```

3. Ensure `firebase_options.dart` is present at `lib/firebase_options.dart`. If not, run:
   ```bash
   flutterfire configure
   ```

### How to Run the Project

```bash
flutter run
```

**iOS Simulator note:** set a simulated location before running, so the distance feature works correctly.

## Usage Instructions

### How to Use 

- **Today's picks** — the home screen displays deals expiring today, sorted by distance from your location. 
- **Cuisines** — tap a cuisine chip on the home screen to browse deals filtered to that cuisine type.
- **See all** — tap "See all" next to "Today's picks" to open the full active deals list, sorted by distance then expiry.
- **Search** — type in the search bar on the home screen and submit to search deals, places or meal types by name.
- **Deal detail** — tap any deal card to see the full deal description.

### Important 

1. On first launch, the app will request location permission. Grant it to enable distance sorting and the "X.X miles away" label on cards. If denied, deals still load sorted by expiry only.
2. Cuisine chips on the home screen are randomised on each load — tap "See all" under Cuisines to browse all cuisine categories.

### How to Run Tests

```bash
flutter test
```

### Development Tools

- `build_runner` + `json_serializable` for generating `.g.dart` model files
- `flutter_lints` for static analysis
- FlutterFire CLI (`flutterfire configure`) for Firebase setup