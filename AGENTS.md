# AGENTS.md

## Project identity

- Project: Offroad Booking Mobile
- Framework: Flutter
- Applications: customer and driver
- Backend: `C:\Projects\offroad-booking-api`
- Canonical API contract: `C:\Projects\offroad-booking-api\docs\openapi.yaml`

## Architecture rules

- Keep customer and driver as separate applications with separate package IDs and release pipelines.
- Share networking, authentication, models, and design primitives through `packages/`.
- Preserve the Laravel API contract; prefer additive backend changes when integration reveals a verified gap.
- Treat the approved Figma driver-app design as the visual source of truth for new and redesigned mobile screens.
- Treat the existing Laravel backend and `docs/openapi.yaml` as the behavioral/data source of truth; never alter existing backend behavior to fit a visual design.
- When a Figma interaction or field is ambiguous, choose the closest workflow supported by the existing backend contract and document the assumption.
- Keep API/repository logic separate from presentation so visual refinements do not require changing backend integration.
- Store Sanctum tokens with secure device storage.
- Handle revoked tokens, inactive or suspended accounts, validation errors, pagination, uploads, retries, and offline failures explicitly.
- Never point normal development builds at production data.
- Do not hardcode driver reward points, conversion rates, fees, or withdrawal thresholds; consume versioned backend reward quotes.
- Current backend policy is `booking-v2`: participant count determines driver/vehicle slots, direct booking fee is 20%, and customer-selected Travel Group referral fee is 10% before organizer reward. Mobile must still consume quotes instead of duplicating these constants.

## Initial milestones

1. Environment configuration and shared API client.
2. Authentication and secure session foundation.
3. Customer package list and detail.
4. Customer booking, history, detail, and payment proof.
5. Driver onboarding, vehicles, assignments, trip lifecycle, balance, and withdrawals.

## Verification

- Run `flutter analyze` for every changed app or package.
- Add unit tests for shared packages and widget/integration tests for user flows.
- Verify integrations against staging or an explicitly configured local API.
