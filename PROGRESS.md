# Mobile Progress Checkpoint

Last updated: 2026-07-22 (Asia/Jakarta)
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

### Driver app — authentication slice complete

- Driver login and logout implemented.
- Session restoration implemented.
- Role guard rejects customer accounts in the driver app.
- Driver profile loads from `/api/v1/driver/profile`.
- Assignment count loads from `/api/v1/driver/assignments`.
- Dashboard shows verification, availability, assignment count, and API-provided points.
- Ownership was verified with two driver accounts; each driver only sees its own profile.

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
Laravel app:health              : healthy
Customer login API              : verified
Driver login/profile isolation  : verified with two accounts
```

Not yet complete:

- Android APK/device runtime verification after the first Android build cache is stabilized.
- Driver assignment list/detail and accept/reject actions.
- Driver trip lifecycle.
- Driver vehicle and document screens.
- Driver points ledger and withdrawal screens.
- Customer package, booking, and payment screens.
- Automated Flutter unit/widget test coverage.

## Next implementation slice

1. Driver assignment list with loading, empty, error, and pagination states.
2. Assignment detail with booking/package/vehicle context.
3. Accept and reject actions using existing backend endpoints.
4. Refresh/session invalidation behavior after each action.

## Product constraints

- `docs/openapi.yaml` in the backend repository is the mobile API contract.
- Do not hardcode driver reward values or show them as final policy.
- Do not add mobile-specific domain logic that duplicates Laravel services.
- Use staging for normal development; local API is currently used only for integration checks.
