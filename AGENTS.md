# CMMS Activos — crud_firebase

## Stack
Flutter (Dart ^3.12.0) + Riverpod 3.3.1 + Firestore + fpdart `Either<Failure, T>`.  
Clean Architecture per feature: `data/ / domain/ / presentation/`.

## Commands
```
flutter pub get           # install deps
flutter analyze           # lint (flutter_lints v6)
flutter test              # single test: test/widget_test.dart
flutter build web         # web build → public/
flutterfire configure     # regenerates lib/firebase_options.dart (CLI v1.3.2)
firebase deploy --only hosting,firestore:rules
```

## Architecture
- **Entry**: `lib/main.dart` → `CMMSApp` (Material3, GoogleFonts.inter, dark/light via `themeProvider`)
- **Features** (`lib/features/`): `assets`, `categories`, `maintenance`, `providers` (full layers), `dashboard`, `home` (views only)
- **Layer pattern** (each full feature):
  - `domain/entities/` — plain Dart models with `copyWith`
  - `domain/repositories/` — abstract interfaces returning `Either<Failure, T>`
  - `domain/usecases/` — classes implementing `UseCase<Type, Params>` (use `NoParams` for void params), each wraps one repository method
  - `data/models/` — extend entity, add `fromFirestore` & `toJson`
  - `data/datasources/` — Firestore CRUD (collections: `assets`, `categories`, `maintenance`, `providers`)
  - `data/repositories/` — impls: try/catch → `Right` / `Left(ServerFailure(...))`
  - `presentation/providers/` — Riverpod `Provider` wiring: `firestore` → data source → repository → use case
  - `presentation/viewmodels/` — `Notifier<State>` classes with `copyWith`, use `ref.read(useCaseProvider)` to fetch data
  - `presentation/views/` — `ConsumerWidget` pages
- **Core** (`lib/core/`): `error/failures.dart`, `usecases/usecase.dart`, `theme/theme_provider.dart`, `utils/dialog_utils.dart`
- **Cross-feature**: `firestoreProvider` is declared in `assets/presentation/providers/` and imported by other features
- **Firebase**: project `flutter-test-c7861`, rules open (`allow read, write: if true`). Only Android + Web configured; iOS/macOS/Windows/Linux throw at runtime
- **Init**: `Firebase.initializeApp` wrapped in try/catch — shows error screen on failure (e.g. unsupported platform)

## Tests
- `test/widget_test.dart` — basic smoke test against `CMMSApp` (stale: still checks counter)  
- Run: `flutter test`
