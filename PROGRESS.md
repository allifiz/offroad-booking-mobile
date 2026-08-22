# Mobile Progress Checkpoint

Last updated: 2026-08-23 (Asia/Jakarta)
Repository: `allifiz/offroad-booking-mobile`
Backend: `C:\Projects\offroad-booking-api`

## Driver app full UI/UX enhancement — implemented 2026-08-23

- Scope: replace the remaining default-Flutter look across authentication,
  dashboard, bottom navigation, assignments, Travel Group, vehicle/documents,
  wallet/withdrawal, profile, registration, and shared feedback states.
- Direction: retain the approved driver design's navy/blue/mint identity while
  strengthening hierarchy, spacing, icon treatment, responsive layout, and
  task-oriented copy. Backend behavior and API contracts remain unchanged.
- Implementation order: shared theme/primitives and shell first, followed by
  every list/detail/form flow, then widget regression and browser visual QA.
- Acceptance target: consistent branded headers/cards/buttons, clear primary
  actions and status states, no raw/default `Card`/`ListTile` appearance on key
  screens, and usable layouts on mobile plus Edge-width web testing.
- Added a dedicated driver design foundation with shared typography, spacing,
  palette, radii, surfaces, icon badges, status badges, page introductions,
  loading states, and actionable empty/error states.
- Rebuilt login as a branded responsive portal and replaced the stock Flutter
  registration `Stepper` with a compact four-stage progress flow.
- Redesigned dashboard, availability, assignment cards/detail, Travel Group
  list/detail/create, Profile, vehicle/document list/detail/forms, point ledger,
  withdrawal history/form, and shared confirmation/feedback presentation.
- Replaced the stock `NavigationBar` appearance with a custom four-destination
  driver navigation treatment and constrained desktop content to a readable
  960 px workspace while retaining full-width mobile layouts.
- Added a deterministic Offroad Driver route mark, generated Android launcher
  icons and web/PWA icons, changed the Android label to **Offroad Driver**, and
  replaced default Flutter web titles/descriptions.
- Visual browser QA passed at 390×844 and 1440×900 for login, registration,
  dashboard, assignments, Travel Group, Profile, wallet, vehicle list, and
  vehicle detail with no Flutter error overlay or horizontal overflow.
- Final verification passed: clean `flutter analyze`, all 19 driver tests, web
  release build, and Android debug APK build with the new native branding.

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

## Historical agent handoff — 2026-07-28 (superseded)

Completed mobile scope: driver onboarding/profile/availability, vehicles and
documents/photos, assignment and trip lifecycle, points, withdrawals, shared
API/auth foundation, Edge testing documentation, and targeted vehicle/wallet
tests.

The Travel Group gap recorded here was completed in later sections: driver API,
proposal screens, detail/progress, Customer referral linkage, leader vehicle,
Admin review, OpenAPI, tests, and Edge acceptance are implemented. This block
is retained only as historical context.

Do not hardcode reward/finance policy while product decisions are pending.

## Driver Travel Group — implemented 2026-08-14

- Added Travel Group entry in the driver profile menu.
- Added proposal list, create form, package/date selection, required vehicle
  count, review status, rejection reason, and pending/draft cancellation.
- Added repository/model separation using the new driver API contract.
- Driver app verification passed: 16 tests and `flutter analyze` with no issues.

Next manual Edge test:

1. Login as an approved driver and open Profile > Travel Group.
2. Submit a future trip proposal and confirm status `Menunggu review`.
3. Login to Admin, open Travel Groups, then approve or reject the proposal.
4. Refresh the driver page and verify status/rejection reason.
5. For an approved group, attach a paid booking in Admin and complete the
   required driver-vehicle assignments through the canonical booking flow.

- Edge local connectivity fix 2026-08-14: a plain `flutter run -d edge` now
  defaults to `http://127.0.0.1:8000/api/v1`; Android emulator keeps using
  `10.0.2.2`. Explicit `API_BASE_URL` still overrides both defaults.

## Driver UI/UX enhancement — batch 1 implemented 2026-08-14

- Introduced a consistent driver theme for canvas, cards, inputs, app bars,
  primary/secondary buttons, borders, radii, and operational status colors.
- Rebuilt the dashboard hierarchy around driver readiness, assignment workload,
  quick access, and concise verified-state communication.
- Removed the non-functional Messages destination and promoted Travel Group to
  a primary bottom-navigation destination.
- Redesigned assignment list cards for faster scanning of package, date,
  vehicle, booking code, and state.
- Existing backend behavior remains unchanged. Verification passed: 16 driver
  widget/unit tests and workspace `flutter analyze` with no issues.

Next UI/UX batches:

1. Assignment detail and trip action hierarchy.
2. Travel Group list/create/detail clarity and status language.
3. Vehicle/document list, upload, verification, and rejection recovery.
4. Wallet/withdrawal, profile/edit, registration, login, and final responsive
   Edge/mobile acceptance.

## Driver UI/UX enhancement — batch 2 implemented 2026-08-14

- Assignment detail now uses an operational hero, clear trip-state banner,
  grouped travel/customer/vehicle information, and persistent contextual trip
  actions.
- Travel Group now has a dashboard-style summary, scannable package/date/fleet
  rows, consistent status colors, safer cancellation confirmation, and clearer
  leader-first fleet explanation in the proposal form.
- Validation remains green: workspace `flutter analyze` has no issues and all
  16 driver tests pass.

Next: vehicle/document flows, followed by wallet/profile/auth and responsive
acceptance on Edge and mobile.

## Driver UI/UX enhancement — batch 3 implemented 2026-08-14

- Vehicle/document landing now summarizes fleet and verification readiness.
- Vehicle cards expose plate, capacity, document count, and verification state
  in a scannable hierarchy.
- Create/edit explains reverification consequences before submission.
- Vehicle detail separates actions, photos, and documents with guidance for
  each section. Rejected vehicles/documents show the reason prominently and a
  specific replacement-document action.
- Verification passed: all 16 driver tests, workspace `flutter analyze`, and
  `git diff --check`.

Next: wallet/withdrawal and profile/auth/registration visual pass, then final
responsive Edge/mobile acceptance.

## Driver UI/UX enhancement — batch 4 implemented 2026-08-15

- Wallet now presents available/held points, configurable backend-derived value,
  ledger, and withdrawals with clearer hierarchy and policy-neutral guidance.
- Withdrawal form separates destination-account details from the live estimate
  and preserves the confirmation step before submission.
- Login now uses a responsive split layout on Edge and a compact mobile layout,
  with clearer product positioning and form hierarchy.
- Profile is now an operational account hub with grouped navigation and visible
  verification context.
- Registration is organized into four explicit stages: account, identity,
  driver documents, and initial vehicle. File inputs show selected/replacement
  state clearly.
- Verification passed: workspace `flutter analyze` and all 16 driver tests.

Next: final Edge/mobile responsive acceptance, overflow checks, and manual
end-to-end walkthrough before considering the driver UI/UX MVP complete.

## Driver UI/UX enhancement — final automated acceptance 2026-08-15

- Driver web release compiled successfully with `flutter build web --release`.
- Workspace analysis remains clean and all 16 driver tests pass.
- `git diff --check` reports no whitespace errors; remaining messages are only
  Git's Windows LF-to-CRLF conversion warnings.
- Automated UI/UX work for the driver MVP is complete. The remaining gate is a
  manual Edge walkthrough against the running local Laravel API.

Manual Edge acceptance checklist:

1. Start Laravel with `php artisan serve` and start the driver app with
   `flutter run -d edge` (no `API_BASE_URL` is required for localhost).
2. Verify login, registration-stage scrolling, responsive dashboard navigation,
   availability changes, and logout.
3. Verify assignment detail and every enabled lifecycle action with real data.
4. Verify Travel Group proposal, admin review result, fleet progress, and
   cancellation confirmation.
5. Verify vehicle creation/editing, document upload/replacement, rejection
   reason, and approved read-only document metadata.
6. Verify wallet ledger, withdrawal estimate, account destination, submission,
   and status history using backend-configured finance values.

## Historical end-to-end driver flow audit — 2026-08-15 (superseded)

Automated baseline remains green: all 16 driver tests pass and `flutter analyze`
reports no issues. Every documented driver route has a mobile integration except
`GET /driver/travel-groups/{travelGroup}`; however, several product/UX gaps remain.

Priority findings:

1. **Travel Group detail/progress is incomplete.** The app lists and creates
   proposals, but does not call the available detail endpoint. It ignores
   booking/member counts and does not show the leader-filled fleet slot,
   additional offered/accepted driver-vehicle pairs, or actual `x/y` fleet
   readiness. The existing copy promises “kesiapan trip” without exposing it.
2. **Dashboard assignment summary is misleading.** It uses the total of all
   assignment statuses and labels it “tugas tersedia”. “Kelola Trip” and
   “Riwayat Trip” currently open the exact same unfiltered list. The assignment
   list itself has no active/history/status filters.
3. **Initial registration loses document metadata.** Laravel accepts optional
   `document_number` and `expires_at` for driver and vehicle documents, but the
   Flutter registration model/repository sends only type and file. Consequently
   initial KTP, SIM, and STNK metadata is stored as `NULL`. Driver-document
   reupload also sends only the replacement file, so missing metadata cannot be
   repaired from the driver app.
4. **Registration UX is still one long form.** The four visual headings are not
   an actual step flow; date of birth is a free-text `YYYY-MM-DD` field, file
   labels are generic, client-side validation is minimal, and password fields
   have no visibility control. This is error-prone on mobile.
5. **Verification/availability language is incomplete.** Every non-approved
   driver is described as “Menunggu verifikasi”, including rejected/suspended
   states. The availability switch remains interactive for drivers who cannot
   become available, so the user learns the restriction only after an API error.
6. **Freshness and navigation need refinement.** Assignment and Travel Group
   pages are preserved in an `IndexedStack` and do not reload when their tab is
   revisited; new admin offers/reviews require pull-to-refresh. Travel Group is
   also duplicated as both a primary tab and a Profile menu entry.
7. **Document proof cannot be opened from the app.** Document cards show status
   and metadata but provide no preview/open action for the uploaded JPG/PDF, so
   the driver cannot verify which file is currently under review.
8. **Login contains development data.** The email field is prefilled with
   `driver1@offroad.test`; this must be limited to explicit local/debug builds or
   removed before release.
9. **OpenAPI registration contract is incomplete.** The backend request requires
   driver documents, a vehicle, vehicle documents, and vehicle photos, while the
   current `/driver/register` schema documents only the basic identity/profile
   fields. Update the contract before treating registration integration as final.
10. **Finance remains intentionally provisional.** Current withdrawal estimates
    use the backend conversion rate, but gross/admin-fee/net policy and minimum
    withdrawal presentation must wait for the pending product decision.

All ten findings and the former implementation sequence were resolved in the
later dated sections. This audit is retained to explain why those changes were
made and is not an active TODO list.

## Driver Travel Group operational detail — implemented 2026-08-15

- Connected the previously unused `GET /driver/travel-groups/{id}` endpoint.
- Every proposal card now opens a dedicated operational detail page.
- Detail shows proposal/package/date/status, linked booking code, leader, notes,
  rejection reason, and driver–vehicle assignment statuses.
- Fleet readiness follows the Admin rule: the proposing leader automatically
  fills the first slot; only additional `offered` or `accepted` assignments fill
  more slots. Rejected/cancelled assignments remain visible but do not count.
- The page explicitly distinguishes waiting for admin review, waiting for a
  customer booking, missing additional armada, and fully satisfied fleet states.
- Model and widget coverage includes the previously reported leader plus one
  offered driver case (`2/2 terpenuhi`).

Next: correct dashboard/assignment active-versus-history counts, add status
filters, and refresh assignment/Travel Group data when tabs are revisited.

## Driver Assignment active/history UX — implemented 2026-08-15

- Added an additive backend query contract: `scope=active|history` on
  `GET /driver/assignments`, including OpenAPI documentation and feature tests.
- Active means offered/accepted assignments whose booking is not completed or
  cancelled. History contains rejected/cancelled assignments and assignments
  attached to completed/cancelled bookings.
- Dashboard now counts only active work and labels the value `tugas aktif`.
- “Kelola Trip” opens the Active scope; “Riwayat Trip” opens History instead of
  routing both actions to an identical list.
- The Trip page now exposes Active, History, and All filters backed by the API,
  preserving correct pagination and scope-specific empty-state language.
- Assignment and Travel Group tabs are reconstructed/refetched when revisited,
  so new Admin offers and reviews no longer rely solely on manual pull-to-refresh.
- Verification passed: 9 backend assignment-flow tests (47 assertions), all 17
  driver tests, and driver `flutter analyze`.

Next: fix initial-registration document metadata and rebuild registration as a
validated mobile step flow with date pickers and clearer document identities.

## Driver registration metadata and guided flow — implemented 2026-08-22

- Registration remains the existing onboarding feature, now presented as a real
  four-step flow: account, identity, driver documents, and initial vehicle.
- Forward navigation is gated by step-specific validation; completed steps can
  be revisited without losing entered values or selected files.
- Date of birth, SIM expiry, and STNK expiry use date pickers. Password fields
  include visibility controls, optional vehicle fields are no longer falsely
  required, and numeric vehicle inputs receive numeric keyboards/validation.
- Upload labels now explicitly identify profile photo, KTP, SIM, STNK, and
  vehicle photo instead of generic numbered documents.
- KTP/SIM document numbers are derived from the already entered NIK/SIM values
  and displayed read-only in the document step. STNK number is collected once
  before upload; saved document metadata remains read-only in vehicle detail.
- Flutter multipart registration now sends `document_number` and `expires_at`
  for driver/vehicle documents, fixing initial metadata being stored as `NULL`.
- Backend registration now requires document numbers, validates uniqueness, and
  includes a composite unique index for driver document type/number, matching
  the existing vehicle-document protection.
- `/driver/register` OpenAPI now documents all required nested documents,
  vehicle data, photos, confirmation password, and metadata.
- Local database was checked for duplicate driver document numbers and the new
  migration applied successfully without changing existing rows.
- Verification passed: 131 backend tests (815 assertions), all 19 driver tests,
  clean `flutter analyze`, clean diff checks, and a successful web release build.

Next: make rejected/suspended verification states and availability restrictions
explicit, add document preview/open behavior, and remove seed login credentials
from non-local builds.

## Driver verification clarity and document opening — implemented 2026-08-22

- Dashboard verification labels now distinguish approved, pending, and rejected
  states; suspended availability is presented as an account suspension instead
  of being mislabeled as an ordinary unavailable state.
- Rejected drivers see the backend rejection reason prominently. Pending,
  rejected, and suspended drivers receive contextual guidance explaining why
  availability cannot be enabled, and the switch is disabled before an invalid
  API request can be made.
- Driver and vehicle document API payloads now include a `file_url`. Document
  cards expose **Buka dokumen**, using the platform browser/viewer for images and
  PDFs. Local Android host normalization keeps Laravel storage URLs reachable
  when the API is configured through `10.0.2.2`.
- Added `url_launcher` and generated platform registration for web/mobile/desktop.
- The seeded `driver1@offroad.test` login value is now restricted to debug
  development builds; release/staging/production login starts empty.
- Removed the unrelated untracked `resources/views/public/time.ts` generated
  file from the backend workspace as explicitly requested.
- Verification passed: backend document-registration coverage, all 19 driver
  tests, and clean driver `flutter analyze`.

Superseded: the rejected/suspended, responsive, and document-opening acceptance
was completed in the following dated sections; Driver MVP is closed.

## Driver browser acceptance and availability invariant — 2026-08-22

- Automated browser acceptance ran against Flutter web on port 5200 and the
  local Laravel API on port 8000 with Flutter accessibility semantics enabled.
- Approved-driver login, dashboard, active/history server filters, Travel Group
  detail (`2/2` leader + accepted driver), Profile navigation, vehicle detail,
  and opening a real PNG storage URL in a new browser tab all passed without
  page errors. All observed API requests returned successful responses.
- Browser testing exposed a legacy-data edge case: a pending driver could still
  have `status=available`, causing a disabled switch to appear ON with “ready”
  copy. The UI now uses effective availability (approved + available), so a
  pending account renders an unchecked disabled switch with approval guidance.
- Added a backend invariant to Admin API verification: approved sets available,
  rejected sets unavailable. A data-correction migration normalizes existing
  non-approved/available profiles to unavailable; it was applied locally.
- Re-tested a real pending account in a fresh browser session: it shows
  **Menunggu verifikasi**, an unchecked disabled switch, and the correct
  availability explanation.

Superseded: rejected/suspended fixtures and the final responsive pass were
completed in the following section.

## Driver rejected/suspended responsive acceptance — 2026-08-22

- Used a reversible local `driver4@offroad.test` fixture to exercise the two
  remaining account restrictions against the real Laravel API. The fixture was
  restored to its original `pending/unavailable` state after verification.
- Rejected state passed: the dashboard shows **Verifikasi ditolak**, the Admin
  reason (`Foto SIM belum terbaca.`), an unchecked disabled availability switch,
  and guidance to correct the rejected data before accepting a trip.
- Suspended state passed: the dashboard shows **Akun driver ditangguhkan**, an
  unchecked disabled availability switch, and guidance to contact Admin for
  reactivation. An approved verification badge remains distinct from the
  operational suspension state.
- Repeated both states at 390×844 and desktop browser sizes. There was no
  horizontal overflow, Flutter error overlay, or blank/error page.
- Browser evidence is stored outside the repository under the Codex
  visualization workspace. The automated browser uses Chromium; an exact Edge
  smoke test remains available through the checklist in `TESTING.md` if needed.

**Driver MVP status:** the audited onboarding, verification, availability,
vehicle/document, assignment lifecycle, Travel Group, point balance, and
withdrawal surfaces are integrated with the backend and have automated coverage.
Reward policy `booking-v2` is approved and integrated. Later payout/tax policy
and notifications are explicitly deferred post-MVP scopes, not active TODOs.
No known blocking Driver MVP flow remains. Customer bank-transfer instructions
and Admin-managed payment destination were completed in the subsequent work.

## Driver registration limiter removed — completed 2026-08-23

- Android registration surfaced HTTP 429 (`Too Many Attempts`) after normal form
  retries. The supplied IME, file-picker, and buffer logs are normal Android
  lifecycle output and are not the failure source.
- Trace confirmed the app sends one multipart request and disables submission
  while it is in flight. The backend instead allowed only three combined driver
  or customer registration attempts per IP per hour, including validation
  failures.
- Per product direction, driver and customer registration endpoints are no
  longer rate-limited. Backend validation and unique identity/document rules
  remain active, and the app still ignores a duplicate submit while a request
  is already running.
- Verification passed: repeated unthrottled registration coverage and the full
  backend suite (`132 tests`, `836 assertions`).

## Driver reward quote policy — implemented 2026-08-23

- Approved calculation order: paid booking total minus application fee minus
  approved Travel Group leader organizer reward, then divide the operational
  pool equally across required driver slots including the leader.
- The leader receives both the approved organizer reward and one normal trip
  share. Points remain unearned until booking completion; accepting an offer
  locks the backend snapshot.
- Implemented integer-only points, stable division by required vehicle count,
  and backend-persisted snapshots. The owner selected application ownership of
  division remainder: driver shares stay equal whole points, while the leftover
  is shown separately from the percentage fee as `division_remainder_points`.
  Driver proposal now sends the requested rupiah reward, Travel Group detail
  shows requested/approved/total leader reward, and assignment detail shows the
  backend estimate or locked points before acceptance. Verification: clean
  analyze and all 19 driver tests.

## Travel Group completion ownership — implemented 2026-08-23

- Assignment parsing now identifies bookings linked to a Travel Group from
  `booking.travel_group_id`.
- Accepted drivers may start the trip, but an ongoing Travel Group assignment
  no longer exposes **Selesaikan perjalanan**. An informational card explains
  that Admin closes the shared multi-vehicle trip after the fleet finishes.
- The Laravel API independently rejects direct driver completion attempts, so
  this rule does not rely on UI hiding alone. Non-Travel Group assignments keep
  their existing driver completion action.
- Verification passed: clean `flutter analyze` and all 20 driver tests; backend
  coverage passed at `137 tests / 875 assertions`.

## Booking-v2 referral and fleet revision — 2026-08-23

- Backend reward quotes now use participant count as the required fleet size:
  one booking participant equals one driver/vehicle slot, including on direct
  bookings without a Travel Group.
- Direct bookings use a 20% application fee. Customer-selected Travel Group
  referrals use 10%, then deduct the approved organizer reward before equal
  operational division. Flutter continues rendering backend quotes and does not
  embed either percentage.
- Customer Web owns the referral link during booking and may select an unused
  pending/open driver proposal for the same package and date. Driver Travel
  Group detail receives the linked booking through its existing API relation.
- Driver proposal creation now requires the leader to select one of their own
  approved and available vehicles. The chosen vehicle is shown on proposal
  detail and becomes the leader's accepted assignment when a customer links the
  referral, preventing a misleading implicit first fleet slot.
- Verification: root `flutter analyze` clean and driver app `20/20` tests.
