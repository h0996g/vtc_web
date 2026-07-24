## Plan: Create `AGENTS.md` at workspace root

**Status:** No existing instruction file found (`.zcode/AGENTS.md`, `.agents/AGENTS.md`, and `AGENTS.md` all absent). I will create a new `AGENTS.md` at `/Users/mac/Development/Projects/my/vtc_web/AGENTS.md`.

**Approach:** Write one concise, project-specific file (~90–110 lines) covering only facts future agents would otherwise miss. No generic Flutter boilerplate.

### Sections to include

1. **Overview** — Flutter **web** admin panel ("VTC Admin") for a VTC/ride-hailing backend. Stack: Cubit/BLoC + Equatable (state), get_it (DI), go_router (routing), dio (HTTP), flutter_secure_storage (tokens). Dart `^3.10.8`, deployed to Netlify. Reference feature to copy for new features: `lib/features/gift_card/`.

2. **Commands** — table of exact commands: `flutter pub get`, `flutter run -d chrome`, `flutter build web`, `flutter analyze`, `flutter test`, `dart run flutter_launcher_icons` (web icons only), `flutter clean && flutter pub get`. Note `flutter test` only runs a placeholder stub.

3. **Deploy** — Netlify build via `netlify.toml` (idempotent Flutter stable clone, publishes `build/web`). Auto-deploys from the `deploy` branch. App talks to the hardcoded production API at `https://vtc-sahra.onrender.com`.

4. **Architecture & layer rules** — `lib/core/` (cross-cutting) vs `lib/features/<name>/{data,domain,presentation}` (Clean Architecture). Per-layer convention: domain entity (Equatable) ← data model (`extends` entity + `fromJson`, hand-written, **no codegen/build_runner**), datasource calls `VtcDio`, repository contract abstract + impl. Presentation = `cubit/` + `views/` (with `widgets/`, and responsive `desktop/` + `mobile/`).

5. **Cross-cutting conventions** —
   - **DI:** everything resolved via `sl` from `core/di/injection_container.dart`; datasources/repos `registerLazySingleton`, cubits `registerFactory`. Register new things there.
   - **Networking:** `VtcDio` (static singleton, `core/network/vtc_dio.dart`); add endpoints as `static` fields/methods in `core/constants/api_const.dart`; consume only via a datasource.
   - **Auth:** tokens in `SecureStorageService` (web uses `WebOptions`/IndexedDB); `VtcDio` attaches `Bearer` + clears storage on 401/403; `AuthFunctions` orchestrates login/logout/restoreSession; GoRouter `redirect` gates routes. **No token refresh wired in.**
   - **State:** Cubit states are abstract `Equatable` base + named concrete subclasses (e.g. `XLoaded`, `XError`); emit toasts (green success / red error) as the primary feedback. Errors normalized via `e.toString().replaceFirst('Exception: ', '')`.
   - **UI:** use `AppTheme.darkTheme` (dark theme only) + `AppColors` tokens + shared widgets in `core/widgets/` (`AppButton`, `AppTextField`, `StatusBadge`, `ShimmerLoader`); responsive via `DeviceTypeQuery`/`ResponsiveWidget` (1024px split).
   - **Imports:** relative imports inside `lib/`; `package:` only for external deps. File/class naming is snake_case / PascalCase with layer suffixes (`…Model`, `…RepositoryImpl`, `…RemoteDataSource`, `…Cubit`).
   - **Forms:** `Form` + `GlobalKey<FormState>` + inline validators.

6. **Gotchas** —
   - **API base URL is hardcoded** in `api_const.dart` (no env/flavor/`--dart-define`). Switching envs = edit source. **Never commit a localhost URL to the active line.**
   - `VtcDio` imports `dart:io` for `SocketException` on a web-only target — beware when extending.
   - JWT payload is decoded client-side without signature verification (`auth_repository_impl.dart`).
   - **No i18n** — UI strings are hardcoded English; `intl` is only for date formatting.
   - No real tests; `README.md` is unmodified boilerplate.
   - Mobile/desktop bundles still use `com.example.*` default IDs.

### Post-creation
Summarize the written sections and report the file path (`/Users/mac/Development/Projects/my/vtc_web/AGENTS.md`).