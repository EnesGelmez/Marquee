# Marquee

A premium personal movie and TV show library. Built with Flutter.

---

## Stack

| Layer | Technology |
|---|---|
| UI / Framework | Flutter 3.22+ |
| State Management | flutter_bloc (BLoC pattern) |
| Navigation | GoRouter |
| Local Database | sqflite |
| Dependency Injection | GetIt |
| HTTP Client | Dio |
| Image Caching | cached_network_image |
| Animations | flutter_animate |
| Typography | Google Fonts (Cormorant Garamond + DM Sans) |
| Localization | Flutter Gen L10n (EN + TR) |

---

## Architecture

```
lib/
├── core/            # Cross-cutting: theme, DI, DB, network, router, utils
├── domain/          # Pure Dart: entities, repository interfaces, use cases
├── data/            # Implementation: models, local datasources, remote datasources, repos
├── features/        # Feature modules: onboarding, home, search, collection, movie_detail, settings
├── shared/          # Reusable widgets + extensions
├── l10n/            # ARB localization files
├── app.dart         # Root widget (theme + locale)
└── main.dart        # Entry point
```

Clean Architecture with feature-based structure. Each feature owns its BLoC, pages, and widgets. Dependencies flow inward: features → domain, data → domain.

---

## Setup

### 1. Install Flutter

```bash
# Install Flutter SDK from https://flutter.dev
# Then verify:
flutter doctor
```

### 2. Create the Flutter project shell

```bash
cd /path/to/Marquee
flutter create . --org com.marquee.app --project-name marquee
# Answer "y" to overwrite if prompted for lib/main.dart — our version is already there
```

### 3. Get a TMDB API key

1. Sign up at [https://www.themoviedb.org](https://www.themoviedb.org)
2. Go to Settings → API
3. Copy your **API Key (v3 auth)** and **API Read Access Token**

### 4. Configure environment

```bash
cp .env.example .env
# Edit .env and fill in your keys:
# TMDB_API_KEY=your_key_here
# TMDB_ACCESS_TOKEN=your_access_token_here
```

### 5. Install dependencies

```bash
flutter pub get
```

### 6. Run

```bash
# iOS Simulator
flutter run -d ios

# Android Emulator
flutter run -d android
```

---

## Key Design Decisions

### Typography
- **Cormorant Garamond** for display / hero titles — cinematic, editorial, evokes film posters
- **DM Sans** for all UI text — clean, modern, excellent readability on mobile

### Color Palette
- **Light mode**: Warm cream `#FAF8F4` base, dusty lavender `#7B6CF6` accent
- **Dark mode**: Charcoal `#0D0D12` base, soft purple-gray surfaces, `#9D8DF8` accent

### Local-First
All data lives in SQLite via sqflite. No account required. Designed so cloud sync can be added later behind the `CollectionsRepository` / `MediaRepository` abstractions.

### BLoC
Each feature has its own BLoC. Events are pure value objects. States are immutable. The `emit.forEach` pattern creates reactive streams from the local database.

---

## Adding a new collection

1. Tap the **New Collection** FAB on home
2. Pick an icon from the emoji palette
3. Enter a name and optional description
4. Pick a color from the curated palette
5. Tap **Create**

## Adding media

1. Tap the search icon (top-right of home)
2. Type a movie or TV show name — results appear with 400ms debounce
3. Tap a result to open the detail page
4. Tap **Add to Collection** and select a collection

---

## Testing

```bash
flutter test
```

Unit tests live in `test/unit/`. They test BLoC logic with mock use cases via `mocktail`.

---

## Extending

| Feature | Where to add |
|---|---|
| Cloud sync | Implement `CollectionsRepository` / `MediaRepository` with remote datasource |
| AI recommendations | New feature module + TMDB `/recommendations` endpoint |
| Widgets | Platform channel + separate widget extension target |
| Statistics | New feature module reading from `MediaRepository` |
| Mood search | Extend `TmdbRepository` with genre/mood filters |

---

## TMDB Attribution

This product uses the TMDB API but is not endorsed or certified by TMDB.
