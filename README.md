# Offroad Booking Mobile

Flutter workspace for the Offroad Booking customer and driver applications.

## Structure

- `apps/customer_app`: customer-facing Android/iOS application
- `apps/driver_app`: driver-facing Android/iOS application
- `packages/api_client`: shared HTTP and API contract integration
- `packages/auth_core`: shared authentication and secure-session behavior
- `packages/shared_models`: shared API/domain models
- `packages/app_design_system`: shared visual tokens and UI primitives

The Laravel API remains in `C:\Projects\offroad-booking-api`. Mobile clients must follow its `docs/openapi.yaml` contract and must not hardcode the pending driver reward policy.

Current implementation status is tracked in [PROGRESS.md](PROGRESS.md). The first verified mobile slice is driver authentication, session restore, role isolation, and driver profile loading.

## Driver app status

The driver app currently includes:

- secure Sanctum session storage
- driver dashboard and assignment list/detail
- accept, reject, start-trip, and complete-trip flows
- silent dashboard refresh on resume and assignment changes
- logout from the active driver profile
- Firebase Cloud Messaging registration for driver assignment push notifications
- foreground push notifications and background/terminated notification handling
- API-backed point summary and ledger
- withdrawal request and history screens with server-owned conversion and policy
- Edge-compatible web development mode; Android-only FCM is skipped on web
- driver vehicle CRUD, photo/document upload, verification status, and re-upload
- vehicle document number and optional expiry metadata

Manual verification steps are maintained in [TESTING.md](TESTING.md).

## Driver app setup

Place the Android Firebase config at:

- `apps/driver_app/android/app/google-services.json`

Run the driver app with:

```powershell
cd apps/driver_app
flutter run -d <device_id> --dart-define=APP_ENV=local --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1
```

If you need a clean restart after dependency changes, stop the app first and run the same command again.

## Initial delivery order

1. Environment configuration and API client
2. Secure authentication/session handling
3. Customer package discovery
4. Customer booking and payment flow
5. Driver onboarding and assignment flow
