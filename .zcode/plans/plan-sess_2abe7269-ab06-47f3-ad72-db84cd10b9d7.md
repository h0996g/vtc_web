## Plan: Create `PROGRESS.md` (documentation only — no code changes)

**Goal:** A single status/roadmap doc at `/Users/mac/Development/Projects/my/vtc_web/PROGRESS.md` that maps the VTC admin API (from `swagger/api.json`) against what's actually implemented, and documents exactly how to implement each remaining gap — written so a future agent (or human) can execute it without re-investigation.

**Constraint honored:** This is a docs-only task. No `.dart` files, `pubspec.yaml`, `injection_container.dart`, `route_names.dart`, or any code will be modified. The file will only *describe* the implementation steps.

### File structure

1. **Header** — Scope, source of truth (`swagger/api.json`), architecture reference (`lib/features/gift_card/` is the template), and the layer rules (datasource → repo contract + impl → cubit + state → views; hand-written models, no codegen; register in `injection_container.dart`).

2. **Status legend** — `✅ Done` / `⏳ Not implemented`.

3. **Implemented endpoints** — a compact table grouped by feature (Auth, Profile, Wallet, Gift Cards) with the method, path, and the datasource/repository/cubit/view file each maps to. Sourced from what I verified in the datasources + DI + routes.

4. **Not-yet-implemented endpoints** — one section per gap, each with:
   - **Endpoints** (method + path + tag), request body fields, and response schema name.
   - **Where it plugs in** — exact files to create, mirroring `lib/features/gift_card/`:
     - `features/<name>/{data/datasources, data/models, data/repositories, domain/entities, domain/repositories, presentation/cubit, presentation/views}`
     - endpoints to add to `lib/core/constants/api_const.dart`
     - DI registrations to add to `lib/core/di/injection_container.dart` (datasource + repo = `registerLazySingleton`, cubit = `registerFactory`)
     - routes + constants to add to `lib/core/router/route_names.dart` and `app_router.dart`
     - nav entries to add to both `desktop/widgets/sidebar_nav_widget.dart` and `mobile/widgets/drawer_nav_mobile_widget.dart`
   - **Priority + notes** (e.g. response-shape caveats, UI suggestions).

   The gaps (in suggested priority order):
   1. **Document review** — `GET /docs/admin`, `GET /docs/admin/{userId}`, `PUT /docs/admin/{id}/review` (status: UNDER_REVIEW/APPROVED/REJECTED/RESUBMIT). Returns `Verification`. Highest-value admin workflow.
   2. **Top-Up vouchers** — `POST /topup/voucher`, `GET /topup/vouchers`, `GET /topup/voucher/{code}`. Returns `TopUpVoucher` incl. base64 PNG `qrImage`. Mirrors gift cards closely.
   3. **Commission config** — `GET /admin/config/commission`, `PUT /admin/config/commission`. Returns `CommissionConfig`. Single settings page.
   4. **Forgot / reset password** — `POST /admin/auth/forgot-password`, `POST /admin/auth/reset-password`. Lives under `features/auth/` (extend existing datasource/repo/cubit, not a new feature).
   5. **Token refresh** — `POST /admin/auth/refreshToken` (declared in `ApiConst` but never called). Note that `VtcDio` currently just clears storage on 401/403; wiring refresh needs a 401-interceptor/retry, so it's an enhancement to `core/network/vtc_dio.dart`, not a new feature.

5. **N/A endpoints** — a short note on endpoints that exist in the API but are out of scope for the admin panel (`POST /giftcards/redeem`, `POST /topup/redeem`, `POST /topup/transfer`, passenger/driver/vendor auth & profile, `/wallet` & `/wallet/transactions` since those are scoped to the caller's own wallet, and the `/rides/*` family).

6. **When implementing, follow** — a 6-step checklist (add `ApiConst` entries → create entity/model → datasource → repo contract+impl → register in `injection_container.dart` → cubit+state → views → register route in `route_names.dart`+`app_router.dart` → add to both sidebar/drawer nav → `flutter analyze`).

The doc will use the project's actual conventions (relative imports, PascalCase layer suffixes, toast feedback pattern) so the "how to implement" sections are copy-paste-accurate. It will be kept concise (~150–200 lines) with tables, not prose.

### Post-creation
Report the file path and give a one-paragraph summary. No code touched.