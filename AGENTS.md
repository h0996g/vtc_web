# AGENTS.md

Instructions for AI agents working in this repo.

## Overview

Flutter **web** admin panel ("VTC Admin") for a VTC / ride-hailing backend. Dart `^3.10.8`,
deployed to Netlify. Stack: **Cubit/BLoC + Equatable** (state), **get_it** (DI), **go_router**
(routing), **dio** (HTTP), **flutter_secure_storage** (tokens), **fluttertoast** (feedback).

- Copy a full feature stack when adding one: `lib/features/gift_card/` is the reference.
- Bootstrap: `lib/main.dart` → `di.init()` → `lib/app.dart` (`VtcAdminApp` provides `AuthCubit`,
  runs `MaterialApp.router` with `AppTheme.darkTheme`).

## Commands

| Task | Command |
| --- | --- |
| Install deps | `flutter pub get` |
| Run (web) | `flutter run -d chrome` |
| Build web (local) | `flutter build web` |
| Analyze / lint | `flutter analyze` |
| Tests | `flutter test` |
| Regenerate web launcher icons | `dart run flutter_launcher_icons` |
| Reset build cache | `flutter clean && flutter pub get` |

`flutter analyze` uses `package:flutter_lints/flutter.yaml` (only override:
`use_null_aware_elements: false`). `flutter test` currently runs a placeholder stub only — there
are no real unit/widget tests.

## Deploy

Netlify build is defined in `netlify.toml`: it clones Flutter stable into the build dir
(idempotent guard `if [ ! -d flutter ]`), runs `flutter build web`, and publishes `build/web`.
Pushes to the `deploy` branch trigger auto-deploy. The app talks to the production API at
`https://vtc-api.houssameddine.dev` (Azure; see gotchas — this URL is hardcoded).

## Architecture & layer rules

Two top-level areas under `lib/`:

- **`core/`** — cross-cutting infra: `auth/`, `constants/`, `di/`, `network/`, `router/`,
  `storage/`, `theme/`, `utils/`, `widgets/`.
- **`features/<name>/`** — Clean Architecture, three layers per feature:

  ```
  data/        datasource (calls VtcDio, returns raw Map/List)
               model      (extends entity + hand-written fromJson)
               repository (impl of domain contract, maps JSON → models)
  domain/      entity     (pure Dart + Equatable)
               repository (abstract contract)
  presentation/cubit/     (XxxCubit + XxxState)
               views/     (pages + widgets/, responsive desktop/ & mobile/)
  ```

Rules for new code:

- **Models are hand-written** (`XxxModel extends XxxEntity` + `fromJson`). There is **no
  codegen / `build_runner` / `json_serializable` / `freezed`** — don't introduce it without
  discussion. Entities extend `Equatable` and live in `domain/`.
- Datasources return raw `Map`/`List`; repositories map to models and return the **entity** type
  to the domain. Repository contracts may use Dart 3 records for multi-value returns.
- Presentation states are an abstract `Equatable` base class plus named concrete subclasses
  (e.g. `GiftCardInitial`, `GiftCardLoading`, `GiftCardLoaded`, `GiftCardError`), not freezed.

## Cross-cutting conventions

- **DI:** resolve everything via `sl` from `core/di/injection_container.dart`. Datasources and
  repositories are `registerLazySingleton`; cubits are `registerFactory`. Register new
  datasources/repos/cubits there — do not `new` them directly.
- **Networking:** all HTTP goes through `VtcDio` (`core/network/vtc_dio.dart`), a static singleton
  exposing `get/post/put/delete`. Add new endpoints as `static` fields or methods in
  `core/constants/api_const.dart` (parameterised paths are static methods, e.g.
  `giftCardByCode(String code)`); consume them only from a datasource, never from a widget/cubit.
- **Auth:** JWT access/refresh tokens are stored via `SecureStorageService`
  (`flutter_secure_storage`, web uses `WebOptions`/IndexedDB); storage keys live in
  `core/constants/app_const.dart`. `VtcDio` attaches the `Bearer` header and **auto-clears secure
  storage on 401/403** (forcing re-login). `core/auth/auth_functions.dart` orchestrates
  `login`/`logout`/`restoreSession`. GoRouter's top-level `redirect` gates routes
  (unauthenticated → `/login`; logged-in on `/login` → `/dashboard/gift-cards`). **Token refresh
  is not wired in** (`refreshToken` endpoint exists but is unused).
- **Feedback:** Cubits show `Fluttertoast` toasts as the primary user feedback — green for
  success, red for errors. Normalize error strings with
  `e.toString().replaceFirst('Exception: ', '')`.
- **UI / theme:** use `AppTheme.darkTheme` (dark theme only) and the `AppColors` tokens in
  `core/theme/app_colors.dart`. Prefer shared widgets in `core/widgets/` (`AppButton`,
  `AppTextField`, `StatusBadge`, `ShimmerLoader`, `WilayaCommuneSelector`) over hand-rolled ones.
  Responsive layout uses `DeviceTypeQuery` / `ResponsiveWidget` (desktop ≥ 1024px; the dashboard
  shell splits into `desktop/` and `mobile/` subtrees).
- **Forms:** `Form` + `GlobalKey<FormState>` + inline `validator:` lambdas (no validator library).
  Password minimum length is 6.
- **Imports:** relative imports inside `lib/`; reserve `package:` for external dependencies.
  File/class naming is snake_case / PascalCase with layer suffixes (`…Model`, `…RepositoryImpl`,
  `…RemoteDataSource`, `…Cubit`, `…Page`, `…Widget`). Route paths are kebab-case constants in
  `core/router/route_names.dart`.

## Gotchas

- **Hardcoded API base URL.** `ApiConst.baseUrl` in `core/constants/api_const.dart` is a mutable
  static string with no env / flavor / `--dart-define` system. Switching environments means editing
  the source (the localhost and pre-Azure Render alternatives are left as comments). Use the bare
  host, since every `ApiConst` path already starts with `/api/v1`. **Never leave a localhost URL on
  the active line when committing.**
- **`dart:io` in a web build.** `vtc_dio.dart` imports `dart:io` for `SocketException` detection;
  only the type-check branch is reachable, but be careful when extending it — `dart:io` is not
  web-safe in general.
- **Client-side JWT decode.** `features/auth/data/repositories/auth_repository_impl.dart` decodes
  the JWT payload locally (base64url, **no signature verification**) to read `userId`/`role`.
  Authoritative admin data comes from the subsequent `getProfile()` call.
- **No i18n.** All UI strings are hardcoded English; `intl` is used only for date formatting. The
  Algeria wilaya/commune dataset in `lib/json/wilaya.dart` is a static literal keyed by `name_fr`.
- **Stale scaffolding.** `README.md` is unmodified Flutter boilerplate; mobile/desktop bundle IDs
  are still `com.example.*`; the web `manifest.json` still uses the default `vtc_web` name and a
  blue theme color that doesn't match the app's `#001624`.
