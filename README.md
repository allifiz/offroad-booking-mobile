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

## Initial delivery order

1. Environment configuration and API client
2. Secure authentication/session handling
3. Customer package discovery
4. Customer booking and payment flow
5. Driver onboarding and assignment flow
