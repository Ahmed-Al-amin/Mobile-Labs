# Wanderly — CSE 431 Mobile Programming (Fall 2026)

A Flutter travel-explorer app built **incrementally** across weekly labs. Each lab adds to the same project, so this README is a running log: one section per lab, newest at the bottom.

> **Author:** Ahmed Mohamed Al Amin Badry · **ID:** 22P0137 · Ain Shams University, Faculty of Engineering

---

## Progress at a Glance

| Lab | Topic | Status |
|-----|-------|--------|
| [Lab 2](#lab-2--ui-foundations-theming-lifecycle-responsive-layout--navigation) | UI foundations, theming, navigation | Done |
| [Lab 3](#lab-3--forms-validation--fetching-data) | Forms, validation, Dio, network images | Done |
| [Lab 4](#lab-4--local-storage-with-sharedpreferences--sqlite) | Local storage with SharedPreferences & SQLite | Done |
| Lab 5 | _to be added_ | — |

## Current App Flow

```
Start Screen → Sign Up Form → Welcome Screen → Destinations Directory (live data) ⇄ Bucket List
```

## Running the Project

```bash
flutter pub get
flutter run
```

## Dependencies

| Package | Added in | Purpose |
|---------|----------|---------|
| `flutter` (SDK) | Project setup | Flutter framework and Material widgets |
| `cupertino_icons` | Project setup | iOS-style icons available to the Flutter app |
| `go_router` | Lab 2 | Declarative route definitions and navigation with `GoRouter`, `context.push(...)`, and `MaterialApp.router` |
| `dio` | Lab 3 | HTTP client for fetching the destinations JSON |
| `shared_preferences` | Lab 4 | Key-value persistence for favorite destination names via `SharedPreferencesAsync` |
| `sqflite` | Lab 4 | Local SQLite database for offline destination caching |
| `path` | Lab 4 | Database path utilities for locating `destinations.db` |
| `flutter_test` (SDK) | Project setup | Widget and unit testing support |
| `flutter_lints` | Project setup | Recommended Dart and Flutter lint rules |

## Suggested Structure

```
lib/
├── main.dart                    # WanderlyApp (theme + MaterialApp.router)
├── db_helper.dart                # SQLite setup, caching, and queries (Lab 4)
├── models/
│   └── destination.dart         # Destination + JSON/SQLite mapping
├── screens/
│   ├── start_screen.dart        # Lab 2
│   ├── sign_up_screen.dart      # Lab 3
│   ├── welcome_screen.dart      # Lab 3
│   ├── destinations_screen.dart # Lab 2 → upgraded through Lab 4
│   └── bucket_list_screen.dart  # Lab 4
├── utils/
│   └── validators.dart          # Lab 3
├── viewmodels/
│   └── destinations_view_model.dart # Lab 4 MVVM state
└── widgets/
    └── flag_image.dart          # Lab 3
```

---

# Lab 2 — UI Foundations, Theming, Lifecycle, Responsive Layout & Navigation

**Goal:** build the first two screens of the app plus a light/dark theme switch, starting from a brand-new Flutter project.

> Project names must be lowercase with underscores (e.g. `wanderly_app`).

### Task 1 — Start Screen
- [x] Implemented the branded start screen with a deep-teal background, badge icon, title, tagline, and Start Exploring action.
- [x] Configured `WanderlyApp` with `MaterialApp.router` and disabled the debug banner.
- [x] Files: `lib/main.dart`, `lib/screens/start_screen.dart`

### Task 2 — Light and Dark Theme
- [x] Added light and dark themes using a shared teal seed color and runtime theme switching.
- [x] Added a theme toggle action below the main start button and managed the selected `ThemeMode` with widget state.
- [x] Files: `lib/main.dart`, `lib/screens/start_screen.dart`

### Task 3 — Destinations Screen and Navigation
- [x] Added the destinations directory screen with an app bar and card/list-tile presentation.
- [x] Defined the `/`, `/signup`, `/welcome`, and `/destinations` routes with `GoRoute`.
- [x] Connected the start action to `/signup` and used `context.push(...)` for route navigation.
- [x] Files: `lib/main.dart`, `lib/screens/start_screen.dart`, `lib/screens/destinations_screen.dart`

### Concepts Covered
`StatelessWidget` vs `StatefulWidget` · `setState()` · `ThemeData` / `ThemeMode` · `Scaffold` / `AppBar` · `ListView.builder` · `GoRouter` · `GoRoute` · `context.push()` · `SafeArea`

---

# Lab 3 — Forms, Validation & Fetching Data

**Goal:** put a validated Sign Up form between the Start Screen and the Directory, then fill the Directory with live data from the internet.

New flow: `Start Screen → Sign Up Form → Welcome Screen → Destinations Directory`

## Part A — Forms, Keys & Validators

### Task 1 — Sign Up Screen and Controllers
- [x] Created the stateful sign-up screen with its profile form, app bar, form key, and four text controllers.
- [x] Added controller lifecycle cleanup in `dispose()` before calling the superclass implementation.
- [x] Files: `lib/screens/sign_up_screen.dart`

### Task 2 — Validated Fields
- [x] Added four labeled text fields inside a form with consistent padding, spacing, and outlined borders.
- [x] Applied null-safe validation rules for required name, email, phone, and travel-style values:

| Field | Label | Error message |
|-------|-------|---------------|
| Name | `Name` | `Name is required` (null/empty) |
| Email | `Email` | `Enter a valid email` (null/empty/no `@`) |
| Phone | `Phone` | `Phone number is required` (null/empty) |
| Travel style | `Travel style` | `Tell us your travel style` (null/empty) |

- [x] `ElevatedButton` "Continue" below the fields
- [x] Files: `lib/screens/sign_up_screen.dart`, `lib/utils/validators.dart`

### Task 3 — Reusable `Validators` Class
- [x] Created reusable null-safe validators for name, email, phone, and travel style, including the required error messages.
- [x] Connected each form field to the corresponding validator instead of duplicating validation closures.
- [x] Files: `lib/utils/validators.dart`, `lib/screens/sign_up_screen.dart`

### Task 4 — Validate on Submit and Rewire Start Screen
- [x] The Continue action validates the form before navigating.
- [x] A valid name is passed through the `/welcome` route as route extra data, and the start screen opens `/signup`.
- [x] Applied route-based navigation instead of constructing destination widgets directly.
- [x] Files: `lib/main.dart`, `lib/screens/start_screen.dart`, `lib/screens/sign_up_screen.dart`

### Task 5 — Welcome Screen
- [x] Added a stateless welcome screen that displays the submitted name, icon, tagline, and Browse Destinations action.
- [x] The browse action opens the `/destinations` route with `context.push(...)`.
- [x] Files: `lib/screens/welcome_screen.dart`, `lib/main.dart`

## Part B — Fetching Data From the Internet

**API:** `https://countries.dev/countries?fields=name,capital,region,population,alpha2Code` (free, no key)

The API returns country objects containing `name`, `capital`, `region`,
`population`, and `alpha2Code`; for example, Egypt has Cairo as its capital
and `EG` as its country code.

### Task 6 — Add Dio and Model a Destination
- [x] Added Dio and created a strongly typed `Destination` model for the API fields.
- [x] Implemented JSON conversion with an `N/A` fallback for missing capitals and lowercased FlagCDN URLs derived from `alpha2Code`.
- [x] Files: `pubspec.yaml`, `lib/models/destination.dart`

### Task 7 — Fetch and Display
- [x] Converted the destinations screen to stateful asynchronous loading with Dio.
- [x] Mapped the response list into `Destination` objects and displayed names, capitals, regions, and populations in a reusable list.
- [x] Added a centered loading indicator while no destination data is available.
- [x] Files: `lib/screens/destinations_screen.dart`, `lib/models/destination.dart`

### Task 8 — Handle Images That Fail to Load
- [x] Added a reusable flag image widget with loading feedback and a flag icon fallback when a network image fails.
- [x] Connected each destination tile to its model-provided flag URL.
- [x] Files: `lib/widgets/flag_image.dart`, `lib/screens/destinations_screen.dart`

### Concepts Covered
`Form` + `GlobalKey<FormState>` · `TextEditingController` lifecycle · validator functions · reusable static validators · validate-on-submit · passing data through `GoRouter` route extras · `Dio` vs bare HTTP · JSON → Dart with factory constructors · asynchronous loading and reactive rebuilds · `ListView.builder` · `Image.network` `loadingBuilder` / `errorBuilder`

---

# Lab 4 — Local Storage With SharedPreferences & SQLite

**Goal:** persist favorite destinations with key-value storage and cache the
destination directory in SQLite so cached data can be displayed while the
network refresh is unavailable.

### Task 1 — Favorite Heart Toggle
- [x] Added an in-memory set of favorite destination names and a toggle action for each destination tile.
- [x] Favorited destinations use a red filled heart; unfavorited destinations use a gray outline heart.
- [x] Files: `lib/screens/destinations_screen.dart`

### Task 2 — Persist Favorites With SharedPreferences
- [x] Persisted favorite names under the `favorite_destinations` key with `SharedPreferencesAsync`.
- [x] Loaded saved favorites when the destinations view model starts and persisted every toggle.
- [x] Files: `lib/viewmodels/destinations_view_model.dart`, `pubspec.yaml`

### Task 3 — Bucket List Screen and Bookmark Navigation
- [x] Created a bucket list screen that displays saved destination details and an empty-state message.
- [x] Added bookmark navigation from the destinations app bar and passed the current saved destination list.
- [x] Files: `lib/screens/bucket_list_screen.dart`, `lib/screens/destinations_screen.dart`

### Task 4 — Offline Destination Caching With SQLite
- [x] Added SQLite row mapping for destinations and a database helper that creates `destinations.db` with the required table.
- [x] Cached fresh network results through batch inserts with replacement for existing destination names.
- [x] Loaded cached destinations before the network refresh and retained them when the refresh failed.
- [x] Files: `lib/models/destination.dart`, `lib/db_helper.dart`, `lib/viewmodels/destinations_view_model.dart`, `pubspec.yaml`

### Task 5 — MVVM Refactor
- [x] Refactored destination, favorite, loading, and error state into a `ChangeNotifier` view model.
- [x] Coordinated cache loading, favorite loading, and network refresh from one view-model loading flow.
- [x] Updated the screen to rebuild with `ListenableBuilder` and removed manual data-holding state from the screen.
- [x] Files: `lib/viewmodels/destinations_view_model.dart`, `lib/screens/destinations_screen.dart`

### Bonus — SharedPreferences API Comparison
- [x] Compared `SharedPreferencesAsync` with `SharedPreferencesWithCache`: the async API avoids a local cache and reads current values, while the cached API can provide synchronous reads after configuring its allow-list
- [x] Documented the migration insight: switching APIs requires changing initialization and read/write access patterns, but the favorite key and stored string-list format can remain the same
- [x] Files: `lib/viewmodels/destinations_view_model.dart`, `README.md`

### Concepts Covered
`SharedPreferencesAsync` · `SharedPreferencesWithCache` · SQLite CRUD and batch operations · `Destination` row mapping · MVVM architecture · `ChangeNotifier` · `ListenableBuilder` · offline-first loading · network refresh and cache invalidation

---

<!--
# Lab 5 — <title>
Copy the Lab 4 layout: goal, tasks with checkboxes, concepts covered.
Then update the Progress table and App Flow at the top.
-->
