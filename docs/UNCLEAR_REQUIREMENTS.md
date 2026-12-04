# Unclear requirements and audit blockers

## Workspace/source audit result (2026-12-01)

The complete workspace search found no original handwritten JPG/JPEG pages, PDF, ZIP, DOC, or DOCX files. The expected `docs/source/handwritten/` directory is absent. **0 of the expected 14 pages were available or inspected.** The only image files found were platform launcher/launch-screen PNG assets; they are not source documents. Therefore:

- Original page filenames, order, purpose, duplicates, and page count cannot be confirmed.
- No handwritten line, correction, arrow, number, option, or printed table has been read or transcribed.
- Unclear handwriting and conflicts are unknown, not resolved.
- The 56 inventory rows in `REQUIREMENTS_TRACEABILITY.md` are brief-derived, not extracted from those pages.
- `docs/HANDWRITTEN_REQUIREMENTS_TRANSCRIPTION.md` records the source absence. It deliberately does not fabricate 14 page sections or filename claims.

Project documentation available for this audit is `README.md`, `docs/REQUIREMENTS_TRACEABILITY.md`, `docs/UNCLEAR_REQUIREMENTS.md`, `ios/Runner/Assets.xcassets/LaunchImage.imageset/README.md`, plus the new audit-only structured files under `docs/structured/`. Localization JSON is application copy, not original policy documentation.

## Primary blocker: handwritten source documents are unavailable

The user brief refers to supplied handwritten images, a registration-form reference, handwritten workflow pages and reference tables. No such files were present in the repository or discoverable workspace file list during Phase 1. The source pages therefore cannot yet be read, deduplicated or transcribed. This prevents a reliable claim that the inventory in `REQUIREMENTS_TRACEABILITY.md` covers every individual handwritten point.

The latest upload instruction identifies 14 original JPG pages expected under `docs/source/handwritten/`. That directory is not present in the workspace as of this audit; a whole-workspace search also found no JPG/JPEG images or ZIP archive. Source transcription remains pending: 0 of the stated 14 pages inspected.

No upload request is made here; this report records that the files are not in the available workspace. Do not treat the summary in the brief as a substitute for missing source details where exact fields, wording, options, tables, or conditions are required.

### Files checked in this audit

The complete `docs/` directory currently contains only:

- `docs/REQUIREMENTS_TRACEABILITY.md`
- `docs/UNCLEAR_REQUIREMENTS.md`

The Markdown files also include root `README.md` and `ios/Runner/Assets.xcassets/LaunchImage.imageset/README.md`; the latter only describes replacing the iOS launch image. No handwritten image, scan, registration form reference, or reference table is in `docs/`, `assets/`, or elsewhere in the project. The following source document groups are therefore missing (the project contains no original filenames or page numbers to cite):

- All handwritten requirement/workflow/policy pages, including duplicates and corrections.
- Complete registration form pages and dropdown/options pages.
- Community/category and Gotra reference tables.
- Village, city, tehsil, district and other location tables.
- Original legal notice, terms, refund and support-contact pages.
- Backend API schema/contract, Aadhaar verification provider details and payment gateway contract/configuration.

## Decisions that must remain open

1. **Age eligibility:** The former hard-coded 21+ and under-14 checks have been removed. `RegistrationAgeConfiguration.minimumAge` is required; no production value is loaded, so registration fails closed. The approved minimum and date-boundary policy remain unknown.
2. **Ordinary versus remarriage age matching:** The former embedded boundaries, including absolute ±3 for remarriage, were removed. `MatchingConfiguration` requires explicit boundaries/directions; no production configuration is loaded. Exact direction, inclusivity and status activation remain unknown.
3. **Two-Gotra verification:** The hard-coded values and inequality success check were removed. `GotraVerificationConfiguration` supports explicit ordered pairs, but no source-defined values or input roles are available. Default onboarding remains blocked.
4. **Family categories:** Overlapping/gapped thresholds were removed. Category labels remain; all criteria are unconfigured by default. No assignment rules or configuration endpoint are supplied.
5. **Registration form:** The field inventory in the brief may omit fields. Source order, exact Hindi/English labels, dropdown choices, conditional fields and mandatory/optional markings are unknown.
6. **Location/community master data:** No handwritten reference tables or source-backed lists are present. Fixed location lists/state were removed; the registration location step requires injected hierarchical master data. No approved data source is supplied.
7. **Payment and membership:** No real gateway configuration or backend is included. Static profile mode still fabricates membership dates; these are not evidence of a real membership. Static payment now fails. Amounts, start date, expiry boundary, cancellation/refund procedure, eligibility and visibility consequences require the source plus server/gateway contracts.
8. **Refund:** The brief says refund if no relationship is found during the one-year membership period, but provides no definition of “relationship found,” request window, partial/full amount, exclusions, proof, or processing timeline. Do not calculate or promise a refund until confirmed.
9. **Aadhaar:** No provider/backend verification integration is present in this repository. Local number/document collection must not be represented as successful Aadhaar verification. Required provider, data handling, retention and verification status contract are unknown.
10. **Privacy/contact rules:** Raw Aadhaar number strings are omitted from `RegistrationController.toJson()` and no Aadhaar logging was found in inspected paths. Numbers remain in memory for local validation. No registration submission path is present in the form; future transfer, authorization, response redaction, and retention remain unverified without an approved backend contract.
11. **Account/profile model:** Repository methods support associated profiles and switching, but the documented ownership/sharing rules are missing. Do not assume how several profiles relate to one mobile/account.
12. **Support:** The UI has WhatsApp/email labels, but verified contact details were not found. No number or email should be invented.
13. **Legal text:** Existing localized terms/policy text includes non-refundable fee wording and other statements. Its relationship to the notes is unknown; legal wording needs the exact source and appropriate review before being treated as approved policy.
14. **Backend API:** `API_BASE_URL` has no default; client endpoint paths exist but there is no server contract/schema, configured production URL, gateway, master-data endpoint specification or verification provider configuration in this workspace.
15. **Visual references:** The supplied registration reference images were not found, so form-specific visual details cannot be compared. The requested general aesthetic can be assessed later, after source audit.

16. **Registration field details:** Applicant/father/mother Gotras, village/city, and father/mother occupations have been separated based on the brief-derived list. Mother's name remains absent. Exact spelling, order, requiredness, types/options, and conditional behavior remain unknown without the form pages.
17. **Community/reference tables:** No original printed community/category, Gotra, or location table is present. Hard-coded religion/caste and location choices were removed; free-text community fields remain pending source/master-data requirements.
18. **Support contacts:** Current WhatsApp action has no number; current email is `support@khatirishtey.com`. Neither value is verified against an original source or configuration and should not be represented as source-approved.
19. **Source page inventory:** Duplicate pages and page-specific unclear/conflicting statements cannot be counted or listed without the 14 images. These are unknown, not zero.

## Existing implementation flags for later reconciliation

These were baseline observations before the documented safety changes below; remaining cautions are noted:

- Static discovery includes sample profiles only under the explicit developer flag. Static authentication offers a clearly labeled local OTP; profile, interests and onboarding changes are in-memory only. Registration and payment success remain unavailable.
- `MatchingRules.profileMatches` now requires a complete `MatchingConfiguration` and returns false when it is absent or invalid. No production policy configuration is supplied; the helper is not wired as the full discovery engine. Server-side eligibility remains a backend responsibility.
- Registration now separates applicant/father/mother Gotras, village/city, and father/mother occupations based on the brief-derived list. Mother's name remains absent. Exact completeness must wait for the form pages.
- Static data and current policy copy must not be presented as real user/backend/payment verification.

Additional implementation observations are itemized in `docs/structured/`. Category criteria, Gotra pairs, age policy, matching policy, and locations now have no assumed built-in values. Current localized terms still include non-refundable wording while the brief mentions a possible one-year refund. None of these behaviors has been compared with original pages.

## Verification findings: behavior that is not verified against original notes

No handwritten source is available in this project, so none of the following should be reported as compliant with the original notes:

- The matching helper now reads all business comparisons from explicit configuration and fails closed when it is absent/invalid. Its semantics are still unverified against original source and it is not wired into the complete discovery fetch path.
- The new discovery exclusions (self, blocked ID, duplicate ID, hidden, and relationship-finalized) implement the high-level brief's explicit safety list, but have not been compared with the handwritten notes. The unit tests verify only the helper behavior.
- The client parses API keys named `hidden`, `relationshipCompleted`, `governmentJob`, `business`, and `farming` because these names already appear in client models. No backend schema confirms those wire keys. Unknown `hidden` and relationship status now fail closed (excluded); occupation filter flags still default false when missing. The API must confirm the fields and types.
- Payment success currently expects the response field `status` to equal `paid`. This is a client-side placeholder contract based on the old static stub, not a verified gateway contract. The actual payment path is disabled because Aadhaar verification is unavailable, and the approved fee/backend are absent.
- The `/payment-success` route's `extra == true` check is an in-app navigation guard only. It does not replace backend payment verification or authorization.
- `aadhaarVerificationAvailable` is hard-coded false because there is no verifier/provider integration; it does not claim that Aadhaar has been verified.

These items remain in `NEEDS CONFIRMATION` or `BLOCKED BY BACKEND` as reflected in the traceability table. This phase removed assumed age, category, Gotra and location defaults, but no replacement business values were invented.

## Changes made from the available documentation

- `USE_STATIC_DATA` now defaults to `true`; static/demo repositories allow offline UI exploration and API mode requires `USE_STATIC_DATA=false`.
- The default API URL is empty rather than `api.example.com`; API calls fail with a configuration error until an endpoint is supplied.
- Static payment now throws an unavailable error instead of returning a fabricated paid result.
- The payment screen requires a configured fee and a backend response with `status: paid` before showing payment success. This status contract still needs backend confirmation.
- The category screen no longer has a local Aadhaar “verified” toggle and cannot continue to payment until a real verification integration is connected.
- The payment-success route now redirects to payment unless entered with the in-process confirmation marker set after a backend response reports `paid`; the payment screen also checks Aadhaar availability to prevent direct-route bypass.
- Discovery now loads the current profile and blocklist before rendering candidates, removing self, blocked, duplicate, hidden, and relationship-finalized profiles. API match parsing now retains those status fields plus occupation filter flags.
- Direct profile-detail loads apply the same self/block/visibility exclusions. Missing or malformed `hidden` or `relationshipCompleted` values are treated as excluded, so the API must return these booleans for discovery details to appear.
- English/Hindi unavailable and unconfirmed messages were added. These are implementation status messages, not new policy terms.
- Tests cover static payment rejection, missing-backend failure, discovery identity/visibility exclusion, and ID normalization.

The original findings above describe the pre-change baseline. Payment, Aadhaar, registration completion, profile activation, and server-side privacy remain blocked by missing integrations.

## Required source package checklist

- [ ] Every handwritten requirement page, front/back, including arrows and corrections.
- [ ] Complete registration form and all option/reference pages.
- [ ] Community/category, Gotra, location and other lookup tables.
- [ ] Policy/legal notice, terms, refund and support pages.
- [ ] Any duplicate pages retained so their revision/order can be reconciled.
- [ ] Backend API contract and sandbox/production integration details when available.

## User-facing availability audit update (2026-12-01)

The client now presents absent integrations as unavailable/pending and does not silently report operation success. These client changes do not resolve source or backend questions.

1. **Authentication:** Which OTP provider, retry/cooldown limits, verification response, and logout/session contract should production use? Local development mode uses the fixed OTP `123456` without SMS; it is not production authentication.
2. **Onboarding persistence:** What backend should persist legal-notice, Gotra and terms acceptance, and what are its response/error semantics? Static mode stores these values only in memory for the current session.
3. **Profile registration:** What is the authoritative create-profile response, and when is a registration code issued? Static profile generation was removed; no production registration confirmation is available.
4. **Age and location gates:** The form can be locally reviewed with missing age/location configuration, but no eligibility is inferred. Approved age rules and production master data are required before submission can be enabled.
5. **Payment confirmation:** The current UI trusts only `status == paid` after payment is reached; this wire predicate is unverified and Aadhaar gating currently prevents reaching it. Provide gateway, server verification/webhook, fee and cancellation contract before enablement.
6. **Interests and privacy:** Provide server contracts for request status, duplicate handling, accept/reject, mobile-number authorization, and blocking. The client now displays configured API data only.
7. **Notifications:** Provide list/read API schema and persistence contract.
8. **Membership and refunds:** Provide authoritative start/end/active/refund fields and refund eligibility/processing policy. Unknown membership is no longer shown as inactive, and no refund status is inferred.
9. **Profile management:** Provide authorization/persistence contracts for edits, visibility, finalized relationships, blocklist and linked-profile switching.
10. **Support:** Provide verified WhatsApp and email contact values; current UI does not launch guessed contacts.
11. **Source wording:** Original handwritten scans/reference tables remain absent, so exact policy strings and business requirements cannot be compared or verified.

The earlier baseline observations mentioning no-op static authentication and the unverified email action are superseded for current client behavior by `docs/REQUIREMENTS_TRACEABILITY.md`. Static sample data is enabled by default (`USE_STATIC_DATA=true`) for offline UI exploration and is not production data.

### Verification outcome for the user-facing update

- `flutter test`: all 25 tests passed.
- `flutter analyze`: exit 1 with 9 diagnostics in existing shared widgets and `profile_detail_screen.dart`; changed files from this UI availability pass had no remaining analyzer diagnostics.
- `git diff --check`: passed.
- English and Hindi localization keys: 457 each, key sets match.
- No user-facing backend operation is considered complete solely because its screen exists. See the screen-by-screen statuses in `docs/REQUIREMENTS_TRACEABILITY.md`.
