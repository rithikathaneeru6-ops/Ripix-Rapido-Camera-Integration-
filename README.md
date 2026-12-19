# Ripix: Campus Photography Marketplace (Flutter)

Ripix is a mobile app concept that connects students who want affordable photos with student photographers on the same campus. This repository contains the Flutter client, including the "Rapido Camera" quick-shoot flow for on-the-spot mini photoshoots.

> **Status:** UI prototype. Authentication and data are mocked in memory; there is no backend yet.

## Features

- **Role-based login:** sign in as a customer or a photographer (demo auth, see below).
- **Customer flow:** home feed, search, start a shoot, confirm location on a map, plan a shoot, gallery, and marketplace.
- **Photographer flow:** dashboard with stats, workshop, and profile screens.
- **Settings and support:** light/dark theme (saved on device), settings, and a support screen.

## Tech Stack

| Area | Technology |
|---|---|
| Framework | Flutter (Dart SDK ^3.11.1), Material 3 |
| State / persistence | In-memory session (`AppSession`) + `shared_preferences` |
| Maps / location | `google_maps_flutter`, `geolocator` |
| Media | `image_picker` |
| UI | `google_fonts`, `intl` |
| Platforms | Android, iOS, web, Windows, macOS, Linux (Flutter scaffolding) |

## Project Structure

```
lib/
  main.dart                 App entry, theming, initial route by saved role
  login_screen.dart         Login
  home_screen.dart          Customer home + bottom navigation
  screens/                  Search, location confirm, gallery, marketplace,
                            photographer dashboard, workshop, profile,
                            settings, stats, support
  services/                 AppSession (theme + role), FakeAuthService
  models/                   ShootPlan
  utils/                    App navigation helpers
  widgets/                  Plan bottom sheet
assets/images/              Sample images
test/                       Widget smoke test
```

## Setup & Run

Requires the [Flutter SDK](https://docs.flutter.dev/get-started/install) (a version that supports Dart ^3.11.1).

```bash
flutter pub get
flutter run            # pick a connected device or emulator
flutter run -d chrome  # run on the web
flutter test           # run tests
```

### Google Maps key

The location screen uses Google Maps. Add your own API key before running with maps:

- **Web:** in `web/index.html`, change the script tag to `https://maps.googleapis.com/maps/api/js?key=YOUR_API_KEY`.
- **Android / iOS:** follow the [`google_maps_flutter` setup guide](https://pub.dev/packages/google_maps_flutter) to add the key to the platform config.

Do not commit real API keys to a public repository.

### Demo login

Authentication is simulated by `FakeAuthService`: any non-empty email with the password `password123` signs in.

## Architecture Notes

- `main.dart` reads the saved theme and role from `shared_preferences`, then routes to the login screen, customer home, or photographer dashboard.
- `AppSession` is a singleton holding the role and a `ValueNotifier<ThemeMode>`, and the app rebuilds when the theme changes.
- Backend booking, matching, and real authentication are not implemented yet and are the next planned step.

## Screenshots

_Placeholder: add screenshots to `docs/screenshots/` and link them here._

## Live Demo

_Placeholder: add URL once the web build is deployed (e.g., Vercel/Netlify/GitHub Pages)._
