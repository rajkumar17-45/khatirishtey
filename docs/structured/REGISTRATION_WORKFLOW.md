# Registration workflow — audit inventory

## Evidence boundary

No original workflow page was found. The sequence below is the sequence in the available project brief, not a transcription of handwritten pages.

## Brief-derived sequence

1. Install/open and splash.
2. Legal notice; accept or reject.
3. Two-Gotra verification; accept or reject result.
4. Introduction.
5. Terms and conditions; acceptance.
6. Profile registration.
7. Category selection.
8. Aadhaar verification.
9. Age verification.
10. Payment.
11. Registration success.
12. Profile display.

Failure, rejection, cancellation, retry, persistence, and mandatory-step behavior are source-dependent beyond the high-level statements above.

## Current client observations

- `registration_flow_screen.dart` presents legal, Gotra, introduction, terms, and profile-prompt steps before navigating to registration.
- `app_router.dart` defines the flow and registration routes, but `/registration` is directly addressable; the complete flow is not enforced as a route-wide gate.
- Onboarding repository methods exist for legal acceptance, Gotra selection, and terms acceptance. The inspected UI invokes Gotra persistence; legal and terms calls were not found as wired acceptance operations.
- Registration and category/payment routes exist. Category/payment completion is blocked while no actual Aadhaar verifier is configured. Payment completion depends on backend response and configured fee; no local fake success is used.
- Client navigation guards are not backend authorization and do not prove a paid membership or verified identity.

Source order and exact gate conditions must be reconciled with the missing pages before business logic is changed.
