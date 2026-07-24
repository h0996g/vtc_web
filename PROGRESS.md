# PROGRESS.md

Admin API implementation status for `vtc_web`. Maps `swagger/api.json` against what's built,
and documents exactly how to implement each remaining gap.

- **Source of truth:** `swagger/api.json` (base path `/api/v1`, JWT bearer auth).
- **Architecture template:** copy `lib/features/gift_card/` for any new feature.
- **Layer rules:** datasource (raw `VtcDio` call) → domain entity (`Equatable`) + hand-written model
  (`extends` entity + `fromJson`, **no codegen**) → repository contract (abstract) + impl →
  cubit (`extends Cubit<State>`) + abstract `Equatable` state with named subclasses → views/pages.
- **DI:** datasources & repos = `registerLazySingleton`; cubits = `registerFactory`. Resolve via `sl`
  in `lib/core/di/injection_container.dart`.
- **Status:** `✅ Done` · `⏳ Not implemented` · `➖ N/A for admin`

---

## ✅ Implemented

| Feature | Endpoint | Data / Domain files | Presentation |
| --- | --- | --- | --- |
| **Auth** | `POST /admin/auth/login` | `features/auth/data/.../auth_remote_datasource.dart`, `auth_repository_impl.dart`, `admin_model.dart`, `domain/.../auth_repository.dart`, `admin_entity.dart` | `auth_cubit.dart` / `auth_state.dart`, `views/login_page.dart` |
| | `POST /admin/auth/register` (create admin) | *(same datasource/repo)* | `auth_cubit.dart` (reg. also via `driver_cubit.dart`), `views/register_admin_page.dart` |
| | `POST /admin/register-driver` | *(same datasource/repo)* | `views/register_driver_page.dart` |
| | `POST /admin/auth/change-password` | *(same datasource/repo)* | `views/change_password_page.dart` |
| **Profile** | `GET /admin/profile` | `features/profile/data/.../profile_remote_datasource.dart`, `profile_repository_impl.dart`, `domain/.../profile_repository.dart` | `profile_cubit.dart` / `profile_state.dart`, `views/profile_page.dart` |
| | `PUT /admin/profile` | *(same)* | *(same page)* |
| | `PUT /admin/profile/photo` (multipart) | *(same)* | *(same page)* |
| **Wallet** | `POST /wallet/credit` | `features/wallet/data/.../wallet_remote_datasource.dart`, `wallet_repository_impl.dart`, `wallet_operation_model.dart`, `domain/.../wallet_repository.dart`, `wallet_operation_entity.dart` | `wallet_cubit.dart` / `wallet_state.dart`, `views/wallet_management_page.dart` |
| | `POST /wallet/debit` | *(same)* | *(same page)* |
| **Gift Cards** | `GET /giftcards`, `POST /giftcards`, `GET /giftcards/{code}` | `features/gift_card/data/.../gift_card_remote_datasource.dart`, `gift_card_repository_impl.dart`, `gift_card_model.dart`, `domain/.../gift_card_repository.dart`, `gift_card_entity.dart` | `gift_card_cubit.dart` / `gift_card_state.dart`, `views/gift_card_list_page.dart`, `create_gift_card_page.dart` |

---

## ⏳ Not yet implemented

> For each item: (1) add endpoint(s) to `lib/core/constants/api_const.dart`; (2) build the feature
> stack under `lib/features/<name>/`; (3) register datasource/repo/cubit in
> `lib/core/di/injection_container.dart`; (4) add route to `lib/core/router/route_names.dart` +
> `app_router.dart`; (5) add nav entry to **both** `desktop/widgets/sidebar_nav_widget.dart` and
> `mobile/widgets/drawer_nav_mobile_widget.dart`; (6) `flutter analyze`.

### 1. Document review (driver verification) — highest priority

Admin workflow to review driver documents (`ID_CARD` / `DRIVER_LICENSE` / `INSURANCE`).

| Method | Path | Body | Response |
| --- | --- | --- | --- |
| `GET` | `/docs/admin` | query `?status=PENDING\|UNDER_REVIEW\|APPROVED\|REJECTED\|RESUBMIT` | `Verification[]` |
| `GET` | `/docs/admin/{userId}` | — | `Verification[]` |
| `PUT` | `/docs/admin/{id}/review` | `{ status: UNDER_REVIEW\|APPROVED\|REJECTED\|RESUBMIT }` | `Verification` |

- **Schema `Verification`:** `id, userId, documentType, documentUrl, status, reviewedBy, reviewedAt`
  + embedded `user { id, firstName, lastName, email }`. Status cannot be set back to `PENDING`.
- **Suggested feature:** `features/document/` (or `features/verification/`).
  - Entity: `VerificationEntity extends Equatable`; nested `VerificationUser` value object.
  - Cubit states: `Initial / Loading / Loaded(List<VerificationEntity>) / Error(String)`; plus a
    `review` action emitting `Reviewing / Reviewed / Error`.
  - UI: a filterable list (status chips) + a review dialog with 4 actions; render `documentUrl` as a
    link/preview.

### 2. Top-Up vouchers (QR)

Admin generates QR top-up vouchers. Mirrors the gift-card feature closely.

| Method | Path | Body | Response |
| --- | --- | --- | --- |
| `POST` | `/topup/voucher` | `{ amount: int, code?: string }` | `TopUpVoucher` (incl. base64 PNG `qrImage`) |
| `GET` | `/topup/vouchers` | — | `TopUpVoucher[]` (unused first) |
| `GET` | `/topup/voucher/{code}` | — | `TopUpVoucher` |

- **Schema `TopUpVoucher`:** `id, code, amount, isUsed, createdBy, usedBy, usedAt, createdAt,
  qrImage (base64 data URL — present on create/get)`.
- **Suggested feature:** `features/topup/` (copy `gift_card/`).
  - Entity: `TopUpVoucherEntity`; model `TopUpVoucherModel.fromJson` (decode `qrImage` to render an
    `Image.memory` via base64 decode — bytes `Uint8List.fromList(base64Decode(split(',').last))`).
  - UI: list page + a "create" form (amount, optional code); show QR for each voucher.

### 3. Commission config (platform rates)

A single settings page to read/update the platform commission rates.

| Method | Path | Body | Response |
| --- | --- | --- | --- |
| `GET` | `/admin/config/commission` | — | `CommissionConfig` |
| `PUT` | `/admin/config/commission` | any of `rideCommissionPercent, deliveryCommissionPercent, driverCancellationPercent, transferCommissionPercent` (each `0..1`, e.g. `0.10`) | `CommissionConfig` |

- **Schema `CommissionConfig`:** `id, rideCommissionPercent, deliveryCommissionPercent,
  driverCancellationPercent, transferCommissionPercent, updatedBy, updatedAt`.
- **Suggested feature:** `features/commission/`.
  - Small surface: one entity/model, one cubit, one page (form pre-filled by GET, PUT on save).
  - Display rates as percentages in the UI, convert to/from the `0..1` decimals on send/receive.

### 4. Forgot / reset password

Extend the existing `features/auth/` stack (not a new feature).

| Method | Path | Body | Response |
| --- | --- | --- | --- |
| `POST` | `/admin/auth/forgot-password` | `{ email }` | `MessageResponse` (reset link valid 15 min) |
| `POST` | `/admin/auth/reset-password` | `{ token, newPassword, confirmPassword }` | `MessageResponse` |

- Add `forgotPassword` / `resetPassword` to `AuthRemoteDataSource`, `AuthRepository(Impl)`,
  `AuthCubit` (+ states e.g. `AuthPasswordResetRequested`, `AuthPasswordReset`).
- Add a "Forgot password?" link on `login_page.dart` and a reset page (route receives the `token`,
  e.g. `/forgot-password`, `/reset-password`).

### 5. Token refresh (enhancement, not a feature)

`POST /admin/auth/refreshToken` (`{ refreshToken }` → `{ accessToken, refreshToken }`) is declared
in `ApiConst.refreshToken` but **never called**. Currently `core/network/vtc_dio.dart` just clears
secure storage on `401`/`403` (forcing re-login).

- To wire it: add a Dio `onError` interceptor in `vtc_dio.dart` that, on `401`, calls refresh once,
  updates the stored tokens + `Authorization` header, and retries the original request; fall back to
  clearing storage only if refresh fails.
- Requires `SecureStorageService.getRefreshToken` (already present) + `saveTokens` on success.

---

## ➖ N/A for the admin panel

Present in `swagger/api.json` but not admin-scoped (skip unless the backend adds admin variants):

- `POST /giftcards/redeem`, `POST /topup/redeem` — passenger/driver self-redeem.
- `POST /topup/transfer` — driver-to-client cash top-up (driver only).
- Passenger / Driver / Vendor auth & profile (`/passenger/*`, `/driver/*`, `/vendor/*`).
- `/wallet` & `/wallet/transactions` — scoped to the **caller's own** wallet, so they don't give the
  admin visibility into arbitrary users' wallets (admin wallet control = `credit`/`debit` only).
- `/rides/*`, `/ratings/*`, `/docs` (driver self-submit), `/docs/me`, `/docs/{id}/resubmit`.

---

## When implementing any ⏳ item, follow

1. **Endpoints** → add `static` fields/methods to `lib/core/constants/api_const.dart`
   (parameterised paths = static methods, e.g. `documentById(String id)`).
2. **Entity** → `domain/entities/<name>_entity.dart` (`Equatable`, `props` on all fields).
3. **Model** → `data/models/<name>_model.dart` (`extends <Name>Entity`, `factory fromJson`).
4. **Datasource** → `data/datasources/<name>_remote_datasource.dart` (returns raw `Map`/`List`).
5. **Repository** → abstract contract in `domain/repositories/` + `…Impl` in `data/repositories/`
   (maps JSON → model, returns entity type).
6. **DI** → register datasource & repo (`registerLazySingleton`) and cubit (`registerFactory`) in
   `lib/core/di/injection_container.dart`.
7. **Cubit + State** → `presentation/cubit/`; state = abstract `Equatable` base + named subclasses;
   surface success/error via `Fluttertoast` and normalize errors with
   `e.toString().replaceFirst('Exception: ', '')`.
8. **Views** → `presentation/views/` (+ `widgets/`, and responsive `desktop/` & `mobile/` if needed);
   reuse `core/widgets/` (`AppButton`, `AppTextField`, `StatusBadge`, `ShimmerLoader`) and
   `AppColors`/`AppTheme.darkTheme`.
9. **Routing** → add path to `lib/core/router/route_names.dart` and a `GoRoute` in `app_router.dart`
   (inside the `ShellRoute` for authenticated pages).
10. **Nav** → add an entry to **both** `desktop/widgets/sidebar_nav_widget.dart` and
    `mobile/widgets/drawer_nav_mobile_widget.dart`.
11. **Verify** → `flutter analyze` (must be clean) and `flutter run -d chrome` to smoke-test.
