Adapt the `document_review` feature to the updated `/docs/admin` contract: the list screen becomes a **users** list (distinct submitters), and a new per-user screen loads that user's documents via `GET /docs/admin/{userId}` and hosts the review actions.

## Data layer

1. **New model** `data/models/verification_user_model.dart` — `VerificationUserModel extends VerificationUser` + hand-written `fromJson` (`firstName`/`lastName` are nullable per spec → default `''`). Reuses the existing `VerificationUser` entity (its fields match the new response exactly).

2. **Datasource** `document_review_remote_datasource.dart`:
   - Rename `getAll` → `getUsers(String? statusApiValue)` (same endpoint/query, updated doc comment: returns distinct users).
   - Re-add `getByUser(String userId)` → `GET /docs/admin/{userId}` (`ApiConst.documentsAdminByUser` already exists).
   - `review` unchanged.

3. **Repository** (contract + impl):
   - `getUsers({VerificationStatus? status})` → `List<VerificationUser>`
   - `getUserDocuments(String userId)` → `List<VerificationEntity>` (parses with existing `VerificationModel`, incl. `resolveUrl` and embedded `user`)
   - `review` unchanged.

## State layer — split into two cubits

The list page stays mounted while the detail page is pushed, so one shared cubit would force every state to carry both users and documents. Instead:

4. **`DocumentReviewCubit`** (shell-provided, users list only):
   - States: `DocumentReviewInitial`, `DocumentReviewLoading(filter)`, `DocumentReviewLoaded(users, filter)`, `DocumentReviewError(message, filter)` — same sealed-base pattern as now.
   - Methods: `loadUsers({status})`, `applyFilter(status)`. Review logic moves out.

5. **New `UserDocumentsCubit` + `UserDocumentsState`** (per-route, like `DriverCubit`/`ProfileCubit`):
   - States: `UserDocumentsInitial`, `UserDocumentsLoading`, `UserDocumentsLoaded(documents)`, `UserDocumentsReviewing(documents, targetId)`, `UserDocumentsError(message)`.
   - Methods: `loadDocuments(userId)`, `reviewDocument(id, status)` — success replaces the doc in place + green toast; failure returns to `Loaded` + red toast. No auto-pop (admin can process the user's remaining docs).

## Presentation

6. **List page**: switch over the new states; empty-state copy "No users …". Filter chips unchanged (semantics: users having a document in that status).

7. **Table widgets** (`document_review_table_widget.dart`, `document_review_table_mobile_widget.dart`): take `List<VerificationUser>`; columns become DRIVER (name+email) + ACTION ("Review" → `documentReviewDetail(user.id)`). Drop TYPE / STATUS / REVIEWED AT — not present in the new response.

8. **Detail page** `document_review_detail_page.dart` → keyed by `userId`:
   - `initState` → `loadDocuments(userId)` (deep-link safe, no dependency on list state).
   - Driver header built from the first document's embedded `user`.
   - One card per document reusing the existing widgets: `DocumentTypeChip` + `VerificationStatusBadge` + `_DocumentPreview` + `_ReviewMeta` + the 4-action `_ActionRow`.
   - While `UserDocumentsReviewing` is active, action buttons disable.
   - Remove the auto-pop `BlocListener`.

## Wiring & docs

9. **Router** `app_router.dart`: detail route (`:id` → userId) wraps the page in `BlocProvider(create: (_) => sl<UserDocumentsCubit>())`.
10. **DI** `injection_container.dart`: `registerFactory<UserDocumentsCubit>` (repository is already registered).
11. **PROGRESS.md**: update the Document Review row to the new contract (distinct users list + per-user documents).

## Out of scope

Notifications/Activity endpoints, ride `breakdown` renames, `clientCancellationPercent` — spec additions for features the app doesn't implement yet (tracked in PROGRESS.md).

## Verify

`flutter analyze` clean (only the pre-existing `wilaya_commune_selector` deprecation).