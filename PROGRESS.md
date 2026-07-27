# Mobile Progress Checkpoint

Last updated: 2026-07-27 (Asia/Jakarta)
Repository: `allifiz/offroad-booking-mobile`
Backend: `C:\Projects\offroad-booking-api`

## Current status

### Workspace foundation — complete

- Separate `customer_app` and `driver_app` Flutter applications.
- Shared packages for API client, authentication, models, and design-system foundation.
- Flutter project lives on `D:` to reduce pressure on the full system drive.
- `AGENTS.md` documents mobile architecture and API-contract rules.

### Shared API/auth foundation — complete

- Dio client uses `API_BASE_URL` and `APP_ENV` Dart defines.
- Sanctum Bearer token interceptor.
- Secure token storage using `flutter_secure_storage`.
- Explicit handling for 401, 403, 404, 422, 429, server, and network errors.
- Shared `User` and `AuthSession` models.

### Customer app — proof of concept complete

- Customer login verified against the local Laravel API.
- Valid credentials show the authenticated customer.
- Invalid password shows the backend validation message.
- API request and CORS preflight were observed in Laravel logs.
- Customer home, session gate, package discovery, booking, and payment UI remain pending.

### Driver app — core flows complete; endpoint parity in progress

- Driver login and logout implemented.
- Session restoration implemented.
- Role guard rejects customer accounts in the driver app.
- Driver profile loads from `/api/v1/driver/profile`.
- Assignment count loads from `/api/v1/driver/assignments`.
- Dashboard shows verification, availability, assignment count, and API-provided points.
- Dashboard assignment count and points refresh every 10 seconds, on app resume,
  tab changes, and manual pull-to-refresh without replacing the screen with a
  loading state.
- Ownership was verified with two driver accounts; each driver only sees its own profile.
- Assignment list supports loading, empty, error, refresh, and pagination states.
- Assignment detail shows booking, package, customer, and vehicle context.
- Offered assignments can be accepted or rejected with a required reason.
- Assignment actions surface backend validation messages and refresh server state.
- Accepted assignments expose only valid trip actions from the booking state.
- Confirmed trips can be started and ongoing trips can be completed.
- Trip actions use additive, ownership-protected Laravel endpoints and the existing booking lifecycle service.
- Trip completion keeps reward calculation entirely on the backend.
- Point summary loads available and held points plus API-provided rupiah values.
- Point ledger and withdrawal history load from driver-owned paginated endpoints.
- Drivers can submit withdrawals with bank and account information.
- Withdrawal confirmation does not simulate a PIN unsupported by the API.
- Minimum points, conversion, balance checks, and status remain server-owned.
- Withdrawal flow was manually verified in Microsoft Edge from submission
  through admin approval; balances, history, and status matched the backend.
- Web development skips Android-only Firebase Messaging initialization so
  feature testing can run quickly in Edge without changing Android push behavior.
- Vehicle list, create, detail, edit, and delete flows use driver-owned endpoints.
- Vehicle photos and documents support web/Android file selection and multipart upload.
- Vehicle and driver documents show pending, approved, and rejected states.
- Rejected driver and vehicle documents expose ownership-protected re-upload actions.
- Sensitive vehicle edits and media changes rely on the backend to reset verification.
- Verified against the local API: vehicle documents are nested under
  `driver_profile.vehicles[].documents`; `driver_profile.documents` is reserved
  for personal driver documents.
- Admin Web now supports opening and approving/rejecting each vehicle document,
  completing the mobile upload → admin decision → mobile status flow.
- Vehicle document upload now collects and sends `document_number` and optional
  `expires_at`; older records with NULL metadata remain valid and can be
  replaced through the upload/re-upload flow.
- New vehicle documents require an official number that the backend enforces as
  unique per document type. Expiry uses a date picker, and saved metadata is
  displayed read-only.
- Vehicle-document upload and admin approval were manually verified in Edge.
  The metadata dialog lifecycle fix also removed the disposed-controller red
  screen during upload selection.

Driver endpoint audit (Laravel routes vs mobile, 2026-07-27):

- All 27 driver API operations now have a mobile integration path, including
  the multipart driver registration/onboarding form.
- Profile editing, persisted availability, and vehicle-photo reorder/delete are
  implemented and use the ownership-protected Laravel endpoints.
- Driver registration is available from the login screen and submits the
  required account, identity, document, vehicle, and photo payload. New
  registrations remain pending admin approval.
- Admin availability audit: Laravel admin dashboard and booking assignment
  queries read `driver_profiles.status` directly without application caching.
  An already-open admin page must be refreshed after a driver toggles
  availability; stale in-memory page data is not a database mismatch.
- Admin driver management now includes a dedicated **Driver Available** menu
  shortcut plus availability filtering and a visible availability column.
- Admin driver detail now supports approving or rejecting personal driver
  documents, including rejection reasons and ownership validation.
- The seven previously undocumented driver operations are now present in the
  canonical backend OpenAPI contract; Redocly lint passes.
- The canonical OpenAPI file is also missing seven existing route operations:
  availability, personal-document re-upload, vehicle-photo upload/reorder/delete,
  and point summary/ledger.

Verified local driver account:

```text
driver1@offroad.test / password
```

The account is approved and available. At the checkpoint it has no assignments.

## Verification

Passed:

```text
flutter analyze (customer_app) : clean
flutter analyze (driver_app)   : clean
flutter analyze (shared packages): clean
flutter build web (driver_app)  : successful
flutter test (driver_app)       : 14 passed
Laravel app:health              : healthy
Laravel driver assignment tests: 8 passed, 40 assertions
Customer login API              : verified
Driver login/profile isolation  : verified with two accounts
Driver withdrawal lifecycle     : verified in Edge through approved status
Flutter web runtime (Edge)      : verified
```

- The vehicle-document metadata dialog now owns its text controller for the
  complete dialog-route lifecycle. This prevents the Edge red screen caused by
  a disposed controller while the dialog exit animation is still running.

Not yet complete:

- Android APK/device runtime verification after the first Android build cache is stabilized.
- Customer-facing web package, booking, and payment screens (customer mobile
  app is out of scope).
- Broader automated Flutter unit/widget test coverage.

## Next implementation slice

1. Build a public customer marketing web that can be browsed without login:
   landing page, trip/package discovery, package detail, benefits, itinerary,
   gallery, pricing, and booking CTA.
2. Require customer login/registration only when the visitor starts booking.
3. Continue into authenticated customer booking creation, history/detail, and
   payment-proof upload.
4. Verify completed driver flows on an Android device after the build cache is
   stabilized.

Public customer web checkpoint:

- Guest landing page, active trip catalog, trip detail, and booking auth gate
  are implemented in the Laravel project.
- Public MVP enhancement first slice is implemented: responsive/auth-aware
  navigation, mobile menu, stronger hero/CTA sections, clearer discovery copy,
  package count cue, and detail-page booking guidance.
- Public/customer creative UX pass adds an editorial offroad hero asset,
  stronger travel-style storytelling, customer dashboard action cards, and
  configurable payment destination instructions.
- Draft/inactive packages are excluded from public pages.
- Admin-uploaded tour-package cover images are displayed on public trip cards
  and detail heroes; the API exposes an additive `cover_image_url`.
- Customer authentication and transactional booking UI remain the next slice.
- Customer Web registration/login/logout, active-customer guard, selected
  package preservation, and dashboard baseline are implemented. Transactional
  booking creation, participant entry, server-owned totals, history, and detail
  are implemented.
- Customer Web payment-proof upload, status/history/detail, rejection reason,
  and replacement after rejection are implemented.

After all customer/admin/driver functional flows are complete:

- Execute the planned Admin Web UI/UX enhancement tracked in
  `C:\Projects\offroad-booking-api\docs\ADMIN_UI_UX_ENHANCEMENT_PROGRESS.md`.
- Run a final driver-app UI/UX clarity pass against the approved Figma so
  operational status, document actions, assignments, points, and withdrawals
  are easy to understand.
- Preserve the backend as the workflow source of truth during both redesigns.

MVP enhancement execution order (approved):

1. Public marketing web.
2. Admin Web, following the documented Admin Figma and
   `ADMIN_UI_UX_ENHANCEMENT_PROGRESS.md`.
3. Customer Web, following its Figma reference while preserving existing
   booking/payment behavior.
4. Driver App, following the approved driver Figma.

Known UX gaps to include:

- Public navigation must show the authenticated customer/account state instead
  of always displaying **Masuk**.
- Customer payment instructions must show a configurable admin destination
  bank/account before proof upload; bank details must not be hardcoded in Blade.
- Public/customer/admin/driver status labels and next actions must be clear,
  contextual, responsive, and consistent.

Pending reward-policy requirement:

- The finalized driver reward/withdrawal model must include a transparent
  application/admin fee deduction with gross, fee, and net values.
- The rate/formula, deduction timing, rounding, reversals, and override rules
  still require an explicit product decision; no fee value may be hardcoded.
- All point, reward, application/admin fee, conversion, withdrawal, and other
  finance-policy expansion remains paused until an explicit final product
  decision is approved.

## Cross-project UI/UX status (2026-07-27)

- Public marketing web redesign is implemented in Laravel.
- Customer Web MVP visual pass is complete: auth, dashboard, booking guidance,
  live price estimate, histories, and payment-status communication are upgraded.
- Admin Web redesign is active; its Figma-aligned login, global shell/navigation,
  operational dashboard, booking workspace, payment verification workspace,
  driver verification, withdrawal workspace, master-data workspaces, reports,
  audit logs, and final Admin acceptance are complete. Admin Web UI/UX MVP is
  complete.

- Admin CRUD/detail UX follow-up is active after usability review. Driver detail,
  Vehicle create/edit, and Tour Package create/edit are structured; remaining
  Admin detail/form screens are queued in the same pass.
- Admin state actions now hide final/approved mutations and only expose valid
  next transitions; this is a Web Admin UX change with no mobile API impact.
- Admin Travel Group create and Booking detail workspace enhancements are
  complete; no mobile contract changed.
- Driver App clarity pass remains queued after Admin Web; no mobile API behavior
  changed during this public/customer work.
- Travel Group capability audit completed 2026-07-28: driver app has no Travel
  Group menu/screen/route/repository, and the backend exposes Travel Group API
  routes only under the admin role. Driver proposal flow is a queued contract
  gap, not an existing mobile feature.

## Product constraints

- `docs/openapi.yaml` in the backend repository is the mobile API contract.
- Assignment response and trip lifecycle routes are documented in the canonical backend `docs/openapi.yaml`.
- The approved Figma driver-app screens are the visual source of truth; ambiguous interactions follow the closest existing backend workflow.
- Mobile presentation may be refined to match Figma without changing existing backend behavior or API semantics.
- Do not hardcode driver reward values or show them as final policy.
- Do not add mobile-specific domain logic that duplicates Laravel services.
- The running backend exposes point summary/ledger and driver document/media
  routes not yet fully described in `docs/openapi.yaml`; document those routes
  additively before treating the mobile integration contract as complete.
- Use staging for normal development; local API is currently used only for integration checks.

## Agent handoff — 2026-07-28

Completed mobile scope: driver onboarding/profile/availability, vehicles and
documents/photos, assignment and trip lifecycle, points, withdrawals, shared
API/auth foundation, Edge testing documentation, and targeted vehicle/wallet
tests.

Audited gap: no Travel Group feature exists in the driver app. Existing backend
Travel Group endpoints are admin-only at `/api/v1/admin/travel-groups`; driver
APIs cover profile, availability, vehicles, documents, assignments, points,
withdrawals, and device tokens.

Next sequence:

1. Add backend driver proposal contract, authorization, OpenAPI, notifications,
   and feature tests.
2. Add mobile Travel Group models/repository, menu entry, create proposal,
   detail/status, and assignment-progress screens.
3. Verify with `flutter analyze`, `flutter test`, and `flutter run -d edge`
   against local/staging API.

Do not hardcode reward/finance policy while product decisions are pending.
