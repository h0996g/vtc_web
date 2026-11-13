# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

> A detailed companion guide lives in [AGENTS.md](AGENTS.md). Read it for the full
> layer-by-layer conventions; this file is the quick orientation.

## What this is

`vtc_web` — a Flutter **web** admin panel ("VTC Admin") for a VTC / ride-hailing backend
(Dart `^3.10.8`), deployed to Netlify. Stack: **Cubit/BLoC + Equatable** (state), **get_it**
(DI), **go_router** (routing), **dio** (HTTP), **flutter_secure_storage** (tokens),
**fluttertoast** (feedback). Dark-theme only; no i18n (hardcoded English strings).

## Commands

| Task | Command |
| --- | --- |
| Install deps | `flutter pub get` |
| Run (web) | `flutter run -d chrome` |
| Build web | `flutter build web` |
| Analyze / lint | `flutter analyze` |
| Tests | `flutter test` (placeholder stub only — no real tests exist) |
| Reset build cache | `flutter clean && flutter pub get` |

Lints come from `package:flutter_lints/flutter.yaml`; the only override is
`use_null_aware_elements: false`.

## Architecture

Bootstrap: `lib/main.dart` → `di.init()` (`core/di/injection_container.dart`) → `lib/app.dart`
(`VtcAdminApp` provides `AuthCubit`, runs `MaterialApp.router` with `AppTheme.darkTheme`).

Two areas under `lib/`:

- **`core/`** — cross-cutting infra: `auth/`, `constants/`, `di/`, `network/`, `router/`,
  `storage/`, `theme/`, `utils/`, `widgets/`.
- **`features/<name>/`** — Clean Architecture, three layers each:
  - `data/` — `datasources/` (call `VtcDio`, return raw `Map`/`List`), `models/`
    (`XxxModel extends XxxEntity` + hand-written `fromJson`), `repositories/` (impl of domain
    contract, map JSON → models, return the **entity** type).
  - `domain/` — `entities/` (pure Dart + `Equatable`), `repositories/` (abstract contracts).
  - `presentation/` — `cubit/` (`XxxCubit` + `XxxState`), `views/` (pages + `widgets/`,
    responsive `desktop/` & `mobile/` subtrees).

When adding a feature, copy the full stack of an existing one — `lib/features/gift_card/` is the
reference implementation.

## Conventions that span files (get these right)

- **No codegen.** Models, `fromJson`, and states are all hand-written. There is **no**
  `build_runner` / `json_serializable` / `freezed` — do not introduce it. States are an abstract
  `Equatable` base plus named subclasses (e.g. `XxxInitial` / `XxxLoading` / `XxxLoaded` / `XxxError`).
- **DI:** resolve everything via `sl` from `core/di/injection_container.dart`. Datasources & repos
  are `registerLazySingleton`; cubits are `registerFactory`. Register new ones there — never `new`
  them in widgets/cubits.
- **Networking:** all HTTP goes through `VtcDio` (`core/network/vtc_dio.dart`), a static singleton
  (`get/post/put/delete`). Endpoints live as static fields/methods in
  `core/constants/api_const.dart` and are consumed only from a datasource, never a widget/cubit.
- **Auth:** JWT access/refresh tokens stored via `SecureStorageService` (web uses IndexedDB);
  keys in `core/constants/app_const.dart`. `VtcDio` attaches the `Bearer` header and
  **auto-clears storage on 401/403**. `core/auth/auth_functions.dart` handles
  login/logout/restoreSession; GoRouter's top-level `redirect` gates routes. **Token refresh is
  not wired in** (endpoint exists, unused). The JWT is decoded client-side with **no signature
  verification** — authoritative data comes from the subsequent `getProfile()` call.
- **Feedback:** cubits use `Fluttertoast` (green = success, red = error). Normalize errors with
  `e.toString().replaceFirst('Exception: ', '')`.
- **UI:** `AppTheme.darkTheme` + `AppColors` tokens (`core/theme/`). Prefer shared widgets in
  `core/widgets/` (`AppButton`, `AppTextField`, `StatusBadge`, `ShimmerLoader`,
  `WilayaCommuneSelector`). Responsive via `DeviceTypeQuery` / `ResponsiveWidget` (desktop ≥ 1024px).
- **Forms:** `Form` + `GlobalKey<FormState>` + inline `validator:` lambdas (no library). Password
  minimum length 6.
- **Imports:** relative inside `lib/`; `package:` only for external deps. Route paths are
  kebab-case constants in `core/router/route_names.dart`.

## Deploy & gotchas

- Netlify (`netlify.toml`) clones Flutter stable, runs `flutter build web`, publishes `build/web`.
  Pushes to the **`deploy`** branch auto-deploy.
- **Hardcoded API base URL.** `ApiConst.baseUrl` in `core/constants/api_const.dart` is a mutable
  static string, and the other environments are kept as commented-out lines above it. There is no
  env / flavor / `--dart-define` system — switching environments means editing source. **Never
  commit a localhost URL on the active line**: a push to `deploy` builds and publishes whatever is
  committed.
  - **Prod is the Azure API**, `https://vtc-api.houssameddine.dev` (see `../../infra/README.md`),
    and that is the active line. `https://vtc-sahra.onrender.com` is the pre-Azure Render host,
    kept commented out.
  - Use the **bare host**, with no `/api/v1` suffix: every path in `ApiConst` already starts with
    `/api/v1`, and `VtcDio` passes `baseUrl` straight to Dio, so a suffix would double it.
- `vtc_dio.dart` imports `dart:io` (for `SocketException` detection) — not web-safe in general, so
  be careful extending it.
