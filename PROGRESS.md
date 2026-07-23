# Mobile Progress Checkpoint

Last updated: 2026-07-23 (Asia/Jakarta)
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

### Driver app — authentication, assignment, and trip lifecycle slices complete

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
flutter test (driver_app)       : 5 passed
Laravel app:health              : healthy
Laravel driver assignment tests: 8 passed, 40 assertions
Customer login API              : verified
Driver login/profile isolation  : verified with two accounts
```

Not yet complete:

- Android APK/device runtime verification after the first Android build cache is stabilized.
- Driver vehicle and document screens.
- Driver points ledger and withdrawal screens.
- Customer package, booking, and payment screens.
- Broader automated Flutter unit/widget test coverage.

## Next implementation slice

1. Verify assignment and trip lifecycle flows against a seeded local or staging API on an Android device.
2. Implement driver vehicle and document screens.
3. Implement driver points ledger and withdrawal screens.

## Product constraints

- `docs/openapi.yaml` in the backend repository is the mobile API contract.
- Assignment response and trip lifecycle routes are documented in the canonical backend `docs/openapi.yaml`.
- The approved Figma driver-app screens are the visual source of truth; ambiguous interactions follow the closest existing backend workflow.
- Mobile presentation may be refined to match Figma without changing existing backend behavior or API semantics.
- Do not hardcode driver reward values or show them as final policy.
- Do not add mobile-specific domain logic that duplicates Laravel services.
- Use staging for normal development; local API is currently used only for integration checks.
