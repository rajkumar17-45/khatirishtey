# Requirements traceability — source availability and implementation audit

## Latest workspace audit (2026-12-01)

The complete workspace search found **zero original handwritten requirement pages**. The project brief says there should be 14 JPGs under `docs/source/handwritten/`, but that folder is absent. No JPG/JPEG scans, PDF, ZIP, DOC, or DOCX source package was found. Available PNGs are platform launcher/launch-screen artwork. No original page filename, page ordering, duplicate, handwriting, or printed table was available to inspect.

The 56 rows below are an inventory of requirements stated in the user-provided brief and the earlier project audit, **not 56 requirements transcribed from source pages**. Their source-page column intentionally records source unavailable. They cannot be marked verified against the original notes. The new transcription placeholder and structured audit documents are:

- `docs/HANDWRITTEN_REQUIREMENTS_TRANSCRIPTION.md` — records source absence; no fabricated page-by-page transcription.
- `docs/structured/REGISTRATION_FIELDS.md`
- `docs/structured/FAMILY_CATEGORIES.md`
- `docs/structured/GOTRA_REFERENCE.md`
- `docs/structured/COMMUNITY_REFERENCE.md`
- `docs/structured/LOCATION_REFERENCE.md`
- `docs/structured/MATCHING_RULES.md`
- `docs/structured/USER_POLICIES.md`
- `docs/structured/REGISTRATION_WORKFLOW.md`

The structured documents report audit observations. This phase also changed application logic as itemized below; those changes remove defaults and provide configurable fail-closed behavior, without claiming source verification.

## Implementation changes in this phase (source rules still unverified)

These changes remove assumptions and add configurable, fail-closed structures. They do not establish compliance with the missing handwritten pages.

| Change | Implementation | Result/status | Test coverage |
|---|---|---|---|
| Category criteria | `lib/core/constants/family_categories.dart`; category screen | Overlapping land thresholds removed. Criteria are unconfigured by default; unknown codes return `null`, with no E fallback. | `test/configurable_business_rules_test.dart` checks missing criteria and invalid configuration. |
| Gotra rules | `lib/core/business/gotra_verification.dart`; onboarding flow | Hard-coded Gotra list and inequality success check removed. Explicit approved-pair configuration required; absent configuration blocks flow. | New tests cover unconfigured, missing input, approval, rejection, and malformed configuration. |
| Matching and age | `lib/core/business/matching_rules.dart`; registration controller | Embedded age eligibility and matching boundaries removed. Matching/age APIs require valid configuration, including remarriage direction and activation, and fail closed when absent. | New tests cover missing/invalid configuration and configurable age boundaries; not source correctness. |
| Registration fields | Registration controller/form | Applicant/father/mother Gotras, village/city, and father/mother occupations are separate fields. Fixed religion/caste options removed. | Aadhaar payload omission tested; no full form-validation suite added. |
| Location data | `lib/core/models/location_master_data.dart`; registration form/controller | Hard-coded incomplete lists and fixed state removed. Hierarchical location data is empty by default, so the form has no invented options. | New tests cover empty and malformed data. |
| Aadhaar handling | Registration controller | Raw numbers are omitted from serialized payload; no Aadhaar logging found in inspected paths. Actual verifier/approved transfer contract remains absent. | New payload test verifies values and keys are omitted. |

The code behavior above is implemented/tested only to the extent stated. Corresponding business requirements remain `NEEDS CONFIRMATION`; no production source for rule/master-data configuration exists.

## Source coverage

The handwritten images, registration form scans, reference tables, and page numbers referenced in the task were not present in this workspace or its tracked files at audit time. The latest instruction identifies 14 JPGs expected in `docs/source/handwritten/`, but the directory and files are still absent; 0 of the stated 14 pages have been inspected. The entries below capture the individual requirements stated in the user brief so they are not lost; they are **not** a transcription of the handwritten source. Consequently, handwritten-page verification and implementation decisions remain pending. “Page unavailable” is deliberate, not an inferred page number.

Statuses describe the audit baseline, not an implementation claim. Existing code is only evidence that a related screen or model exists; it does not establish compliance with undocumented rules.

## Existing project inventory

| Area | Existing files / entry points | Phase 1 observation |
|---|---|---|
| Product scope documented in Markdown | `README.md` | Describes the app as parent-only and intentionally without chat; discovery, interests, notifications and family/profile management are in scope. Preserve this existing product boundary unless source notes clarify otherwise. |
| Documentation reviewed | `README.md`, `ios/Runner/Assets.xcassets/LaunchImage.imageset/README.md`, this file, `docs/UNCLEAR_REQUIREMENTS.md` | No business requirement document or handwritten-source transcription exists in the Markdown files. The iOS asset README only explains replacing the launch image. |
| App bootstrap and dependency wiring | `lib/main.dart` | Provider composition; static implementations are the default and `USE_STATIC_DATA=false` selects API repositories. |
| Configuration and routing | `lib/app/config/app_config.dart`, `lib/app/routing/app_router.dart` | GoRouter; API URL and registration fee default to unset, static/demo data is enabled by default; routes include auth, registration, category, payment, profile, discovery details, settings, and payment history. |
| Theme and localization | `lib/app/theme/*`, `lib/app/localization/*`, `assets/lang/en.json`, `assets/lang/hi.json` | Central light/dark themes and English/Hindi JSON resources exist. Completeness and exact wording against the source pages cannot be checked yet. |
| Auth | `lib/features/auth/{data,presentation}/*` | Login, OTP, onboarding, splash screens; API and no-op static repositories. |
| Pre-registration workflow | `lib/features/onboarding/{data,presentation}/*` | Five-step registration-flow screen remains. Gotra UI now accepts optional configuration-defined input labels and pair rules; default configuration is absent and the step remains blocked. |
| Registration | `lib/features/registration/{domain,data,presentation}/*` | Multi-step controller/form, image selection, profile submission and payment repository interface. Actual mandatory status/options require source comparison. |
| Categories and payment | `lib/core/constants/family_categories.dart`, `lib/features/registration/presentation/category_payment_screens.dart` | A–E labels and category/payment screens exist. Category criteria are absent by default and displayed as unconfigured. Payment remains gated on missing integrations. |
| Matching and discovery | `lib/core/business/matching_rules.dart`, `lib/features/discovery/*` | Central matching helper and discovery/profile screens exist. Discovery now filters self, blocked, duplicate, hidden and relationship-finalized entries client-side. Core business rules still require source-page validation; static discovery examples remain opt-in only. |
| Interests | `lib/features/interests/*` | Interest screen and API/static repository methods exist. Backend enforcement/privacy behavior is unverified. |
| Profile and membership | `lib/features/profile/*` | Models, profile edit, visibility, blocklist, membership/settings, payment history and profile switching repository methods exist. Backend behavior is not verifiable from this client alone. |
| Notifications and app shell | `lib/features/notifications/*`, `lib/features/shell/presentation/app_shell.dart` | Notification feature and shell navigation exist. |
| Shared infrastructure | `lib/core/services/*`, `lib/core/widgets/*`, `lib/core/constants/*` | Dio client, secure storage, preferences, notifications and shared UI components exist. |
| Assets and tests | `assets/lang/*`, platform launcher assets, `test/*` | No handwritten references found. Widget and focused safety/matching tests are present. `pubspec.yaml` declares `assets/images/` and `assets/icons/`; no source reference documents were found there. |
| Backend contract | API repositories under `lib/features/*/data` | Client calls endpoints for auth, registration, payments, onboarding, profiles, interests, notifications and membership. No backend implementation/schema or real endpoint configuration is in this repository. |

## Documentation audit status rollup

This rollup reflects behavior verified in the client code and current tests. The full source-page requirements remain unverified because the original documents are missing.

- **Implemented and tested:** no complete handwritten business requirement can be marked `TESTED`. Focused safety behaviors added in the prior phase (static payment fails closed, unconfigured API fails closed) and the discovery identity/visibility exclusions now have passing tests; their larger requirement rows remain `IN PROGRESS` or `BLOCKED BY BACKEND`.
- **Partially implemented (`IN PROGRESS`):** R-002 project audit; R-013 workflow payment gate; R-024 discovery exclusions; R-027 client filtering of discovery entries; R-030 profile blocking/hiding controls and discovery exclusion; R-040 some occupation/category filters; R-046 English/Hindi resource infrastructure; R-053 verification; R-054 traceability; R-056 parent-facing/no-chat product boundary.
- **Not implemented or source-dependent (`NEEDS CONFIRMATION`):** R-001, R-003–R-010, R-012, R-015–R-023, R-025–R-026, R-037–R-045, R-047, R-050–R-051, and R-055. These need the original pages for exact fields, options, policy and matching criteria; no generic rules have been substituted.
- **Backend-dependent (`BLOCKED BY BACKEND`):** R-011, R-014, R-028–R-029, R-031, R-034–R-036, R-048–R-049 and R-052. Client repository methods exist for some, but production verification, payment, privacy and authorization require the missing server/provider integrations.

The row-level table below remains the authoritative item-by-item record.

## Implementation comparison from available project sources

| Area | Code behavior observed | Gap or unsupported assumption | Traceability |
|---|---|---|---|
| Registration form | Controller/form now separate applicant/father/mother Gotras, village/city, and father/mother occupations; religion/community options are no longer hard-coded. Raw Aadhaar number strings are omitted from `toJson()`. | Mother name remains absent. Requiredness, exact options/order, and master-data availability remain unverified. Aadhaar values remain in memory for local checks; no registration submit path/verifier exists. | R-003–R-011, R-048–R-049 |
| Family categories | `family_categories.dart` contains E–A labels and an empty default criteria configuration. | Criteria/assignment remain unconfigured; unknown codes return null; there is no E fallback. | R-015–R-016 |
| Gotra | UI accepts configured labels and exact configured approved pairs; defaults absent and flow blocked. | Approved source values, roles, persistence and server authority remain unknown. | R-025–R-026 |
| Matching | Pairwise helper reads explicit config for comparisons, age boundaries/directions, location and Gotra pairs. Missing/invalid config returns no match. | No production policy is loaded, and the helper is not the complete discovery pipeline. Source criteria and server enforcement remain unverified. | R-017–R-024 |
| Workflow | Five-step onboarding UI and related routes exist; Gotra gate now remains blocked without configured pairs; payment/Aadhaar completion fails closed without integrations. | Registration route is independently addressable. Legal/terms acceptance persistence was not found wired from the UI; the source-required gate order and state persistence are unverified. | R-012–R-014 |
| Community/location | Religion/community use text fields pending approved values. Hierarchical state/district/tehsil/city/village choices use injectable master data; default data is empty. | No original master table or production master-data source is available. | R-038–R-040 |
| Policies/support | English/Hindi client policy resources exist. Support screen has WhatsApp action without a number and hard-coded `support@khatirishtey.com`. | Original wording and actual configured contact details are missing. Client fee text says non-refundable except as required by law; this cannot be reconciled with the brief's one-year no-relationship refund mention. | R-037, R-041–R-043 |
| Backend-dependent behavior | Client repositories expose API calls for profiles, interests, membership, payment, and onboarding. | No server implementation/schema, configured endpoint, Aadhaar verifier, or gateway contract exists in this workspace; client presence does not establish enforcement. | R-011, R-014, R-028–R-036, R-048–R-049 |

## Status interpretation

`IMPLEMENTED` and `TESTED` in any audit record refer only to observed client behavior or tests, never to source compliance, unless the requirement has first been compared with an available original page. Current row statuses above remain conservative and source-dependent requirements remain `NEEDS CONFIRMATION` or `BLOCKED BY BACKEND`. The transcription itself is not completed because the originals are unavailable; its document records that fact.

## Requirement inventory

| ID | Source page | Original requirement (as stated in user brief; handwritten wording not yet available) | Application feature | Implementation file | Status | Test |
|---|---|---|---|---|---|---|
| R-001 | Handwritten pages unavailable; brief §1 | Inspect all source pages, notes, arrows, corrections, duplicates and tables before implementing. | Source audit | `docs/UNCLEAR_REQUIREMENTS.md` | NEEDS CONFIRMATION | Not run |
| R-002 | Handwritten pages unavailable; brief §2 | Audit the complete existing Flutter project and preserve working features. | Project audit | This document; project files listed above | IN PROGRESS | Not run |
| R-003 | Registration form pages unavailable; brief §3 | Preserve every registration field, option, order, condition and mandatory/optional distinction. | Registration form | `lib/features/registration/presentation/registration_screen.dart`; `lib/features/registration/domain/registration_controller.dart` | NEEDS CONFIRMATION | Not run |
| R-004 | Registration form pages unavailable; brief §3 | Support documented gender, marital status and applicant/family names including father, mother and grandfather. | Registration data | `lib/features/registration/domain/registration_controller.dart` | NEEDS CONFIRMATION | Not run |
| R-005 | Registration form pages unavailable; brief §3 | Support applicant, father's and mother's Gotra with the source-defined meaning. | Registration/Gotra | `lib/features/registration/domain/registration_controller.dart` | NEEDS CONFIRMATION | Not run |
| R-006 | Registration form pages unavailable; brief §3 | Support address hierarchy (address, village/town/colony, city, tehsil, district, state and PIN) as documented. | Registration/location | `lib/features/registration/domain/registration_controller.dart`; registration presentation | NEEDS CONFIRMATION | Not run |
| R-007 | Registration form pages unavailable; brief §3 | Support financial/family status and parents' occupation as documented. | Registration/family | Registration controller and form | NEEDS CONFIRMATION | Not run |
| R-008 | Registration form pages unavailable; brief §3 | Support DOB, birthplace, birth time, education, height, weight and complexion as documented. | Registration/profile | Registration controller and form | NEEDS CONFIRMATION | Not run |
| R-009 | Registration form pages unavailable; brief §3 | Support maternal grandfather's village/address, name and maternal uncle's name. | Registration/family | Registration controller and form | NEEDS CONFIRMATION | Not run |
| R-010 | Registration form pages unavailable; brief §3 | Support contact/mobile, disability/special condition and disability details. | Registration/privacy | Registration controller and form | NEEDS CONFIRMATION | Not run |
| R-011 | Registration form pages unavailable; brief §3 | Support Aadhaar verification and profile photographs without claiming verification from a local control. | Registration/verification | `lib/features/registration/*`; `lib/features/registration/presentation/category_payment_screens.dart` | BLOCKED BY BACKEND | `test/payment_safety_test.dart` does not cover Aadhaar provider behavior |
| R-012 | Workflow pages unavailable; brief §4 | Enforce the complete launch → legal notice → two-Gotra verification → introduction → terms → registration workflow. | Onboarding | `lib/features/auth/presentation/splash_screen.dart`; `lib/features/onboarding/presentation/registration_flow_screen.dart` | NEEDS CONFIRMATION | Not run |
| R-013 | Workflow pages unavailable; brief §4 | Enforce category → Aadhaar → age → payment → success → profile sequence, with persistence and no mandatory-step bypass. | Registration workflow | `lib/app/routing/app_router.dart`; `lib/features/registration/presentation/category_payment_screens.dart` | IN PROGRESS | Payment success route requires internal confirmation; Aadhaar, age, category selection persistence and full workflow guards remain incomplete |
| R-014 | Workflow pages unavailable; brief §4 | Handle rejection, cancellation, failure, retry and successful completion truthfully. | Workflow/payment | `lib/features/registration/presentation/category_payment_screens.dart`; backend callbacks still required | BLOCKED BY BACKEND | `test/payment_safety_test.dart` covers static payment failure only |
| R-015 | Family-category pages unavailable; brief §5 | Implement exactly Category E, D, C, B and A with original descriptions and criteria; no invented thresholds. | Categories | `lib/core/constants/family_categories.dart` | NEEDS CONFIRMATION | Not run |
| R-016 | Family-category pages unavailable; brief §5 | Keep category assignment configurable where source criteria are unclear and consistently apply categories across features. | Category assignment/matching | `lib/core/constants/family_categories.dart`; registration and matching | NEEDS CONFIRMATION | Not run |
| R-017 | Matching pages unavailable; brief §6 | Match by documented family category. | Matching | `lib/core/business/matching_rules.dart` | NEEDS CONFIRMATION | Not run |
| R-018 | Matching pages unavailable; brief §6 | Match Manglik profiles only under the documented condition. | Matching | `lib/core/business/matching_rules.dart` | NEEDS CONFIRMATION | Not run |
| R-019 | Matching pages unavailable; brief §6 | Apply gender, marital-status and remarriage/Natara rules exactly as documented. | Matching | `lib/core/business/matching_rules.dart` | NEEDS CONFIRMATION | Not run |
| R-020 | Matching pages unavailable; brief §6 | Apply ordinary age rule: boy's profile shows girls up to three years younger. | Matching | `lib/core/business/matching_rules.dart` | NEEDS CONFIRMATION | Not run |
| R-021 | Matching pages unavailable; brief §6 | Apply ordinary age rule: girl's profile shows boys up to three years older. | Matching | `lib/core/business/matching_rules.dart` | NEEDS CONFIRMATION | Not run |
| R-022 | Matching pages unavailable; brief §6 | Apply the documented three-year remarriage/Natara range for both genders without deciding whether it is symmetric until clarified. | Matching | `lib/core/business/matching_rules.dart` | NEEDS CONFIRMATION | Not run |
| R-023 | Matching pages unavailable; brief §6 | Apply Gotra restrictions, same-village exclusion, nearby-city/location rules and other source exclusions. | Matching | `lib/core/business/matching_rules.dart` | NEEDS CONFIRMATION | Not run |
| R-024 | Matching pages unavailable; brief §6 | Exclude self, duplicate, blocked, hidden, relationship-finalized and otherwise ineligible profiles; calculate DOB age correctly. | Matching | `lib/core/business/matching_rules.dart`; `lib/features/discovery/presentation/discovery_screen.dart`; `lib/features/discovery/presentation/profile_detail_screen.dart`; `lib/features/discovery/data/profile_repository.dart` | IN PROGRESS | `test/matching_rules_test.dart` covers identity/visibility exclusions; `test/configurable_business_rules_test.dart` covers configured age boundary and missing/invalid configuration; source semantics/backend eligibility remain unverified |
| R-025 | Gotra pages unavailable; brief §7 | Implement the two-Gotra process using applicant and relevant parental Gotra information exactly as specified. | Gotra verification | `lib/features/onboarding/presentation/registration_flow_screen.dart`; onboarding repository | NEEDS CONFIRMATION | Not run |
| R-026 | Gotra pages unavailable; brief §7 | Centralize configurable valid/invalid combinations and handle missing, duplicate, failed, rejected and manual-review cases. | Gotra rules | Onboarding repository/service (not currently identified) | NEEDS CONFIRMATION | Not run |
| R-027 | Discovery/interest pages unavailable; brief §8 | Display eligible profiles only and show correct details/category. | Discovery | `lib/features/discovery/presentation/discovery_screen.dart`; `lib/features/discovery/presentation/profile_detail_screen.dart`; `lib/core/business/matching_rules.dart` | IN PROGRESS | `test/matching_rules_test.dart` covers local identity/visibility exclusions; full business eligibility awaits backend/source rules |
| R-028 | Discovery/interest pages unavailable; brief §8 | Send, accept and reject interests; track status; prevent duplicate requests. | Interests | `lib/features/interests/*`; backend | BLOCKED BY BACKEND | Not run |
| R-029 | Privacy/interest pages unavailable; brief §8 | Hide mobile numbers until interest is accepted; enforce documented communication restrictions. | Profile privacy | Discovery/profile APIs and detail UI | BLOCKED BY BACKEND | Not run |
| R-030 | Privacy pages unavailable; brief §8 | Support relationship-finalized profile hiding and blocking, with blocked profiles excluded from future results. | Profile visibility/blocking | `lib/features/profile/*`; `lib/features/discovery/presentation/discovery_screen.dart`; matching/discovery backend | IN PROGRESS | `test/matching_rules_test.dart` verifies blocked/finalized exclusions; server-side enforcement remains unverified |
| R-031 | Profile management pages unavailable; brief §9 | Enforce profile edits no more than once per 24 hours. | Profile editing | `lib/features/profile/presentation/profile_edit_screen.dart`; profile API | BLOCKED BY BACKEND | Not run |
| R-032 | Profile management pages unavailable; brief §9 | Support visibility and activation/deactivation only where documented. | Profile management | `lib/features/profile/data/profile_repository.dart` | NEEDS CONFIRMATION | Not run |
| R-033 | Account workflow pages unavailable; brief §9 | Implement documented multiple-profile/account switching behavior with ownership checks. | Account/profile switching | Profile repository and profile screen | NEEDS CONFIRMATION | Not run |
| R-034 | Registration/payment pages unavailable; brief §§9–10 | Generate unique registration codes and enforce profile ownership/access control. | Registration/security | Registration API and profile repositories | BLOCKED BY BACKEND | Not run |
| R-035 | Membership pages unavailable; brief §10 | Implement one-year membership dates, active/expired status, expiry handling and visibility effects. | Membership | `lib/features/profile/presentation/settings_screens.dart`; profile repository | BLOCKED BY BACKEND | Not run |
| R-036 | Payment pages unavailable; brief §10 | Record payment history and handle failure, cancellation and verified success through a real gateway. | Payments | `lib/features/registration/data/registration_repository.dart`; `lib/features/registration/presentation/category_payment_screens.dart` | BLOCKED BY BACKEND | `test/payment_safety_test.dart` covers static payment failure only |
| R-037 | Refund policy pages unavailable; brief §10 | Reflect the stated one-year no-relationship refund policy without inventing eligibility or processing rules. | Refunds | Membership/payment backend (not present) | NEEDS CONFIRMATION | Not run |
| R-038 | Reference tables unavailable; brief §11 | Transcribe community/category, village, city, tehsil, district and other supplied master-data lists accurately. | Master data | No source tables or master-data module found | NEEDS CONFIRMATION | Not run |
| R-039 | Reference tables unavailable; brief §11 | Use reusable location dropdowns and apply documented location filters. | Registration/discovery | Registration form; `lib/core/business/matching_rules.dart` | NEEDS CONFIRMATION | Not run |
| R-040 | Filter pages unavailable; brief §12 | Implement only documented employment, business, agriculture, location, category and other filters. | Search/discovery | `lib/features/discovery/presentation/discovery_screen.dart`; `lib/features/discovery/data/profile_repository.dart` | IN PROGRESS | No targeted filter tests; backend occupation data/options and location master data remain unverified |
| R-041 | Legal/policy pages unavailable; brief §13 | Preserve source wording for legal notice, terms, age, Aadhaar, privacy, contact, interest, block, hiding, finalized relationship and family/Gotra responsibility. | Policies | `lib/features/profile/presentation/settings_screens.dart`; `assets/lang/*` | NEEDS CONFIRMATION | Not run |
| R-042 | Legal/policy pages unavailable; brief §13 | Include app-responsibility disclaimer, membership validity, refund policy and support details without unverified legal promises. | Policies/support | Policy screen and localization assets | NEEDS CONFIRMATION | Not run |
| R-043 | Support details unavailable; brief §14 | Configure WhatsApp/email support using actual supplied contact details only. | Support | Settings/support UI; no verified contact configuration found | NEEDS CONFIRMATION | Not run |
| R-044 | Visual references unavailable; brief §§15–16 | Apply the requested premium metropolitan luxury visual system across every existing screen and state, retaining brand colors and theme architecture. | All UI | `lib/app/theme/*`, `lib/core/widgets/*`, all feature presentation files | NEEDS CONFIRMATION | Not run |
| R-045 | Visual references unavailable; brief §16 | Include refined responsive layouts, transitions, dialogs, bottom sheets, loading, empty, error and success states throughout. | All UI | All feature presentation files | NEEDS CONFIRMATION | Not run |
| R-046 | Localization/accessibility requirements in brief §18 | Support English and Hindi across all user-facing text. | Localization | `assets/lang/en.json`; `assets/lang/hi.json`; localization service | IN PROGRESS | Not run |
| R-047 | Accessibility requirements in brief §18 | Meet readable typography, contrast, touch target and responsive-screen requirements. | Accessibility | Theme and presentation files | NEEDS CONFIRMATION | Not run |
| R-048 | Security requirements in brief §19 | Protect Aadhaar and other sensitive data; do not store verification secrets in plaintext or overstate verification. | Security | Registration UI no longer offers local Aadhaar verification; real verifier/backend remains absent | BLOCKED BY BACKEND | Not run |
| R-049 | Security requirements in brief §19 | Enforce server-side validation, authorization, ownership and contact-number privacy where backend support exists. | Security/API | Backend not present; API client/repositories are client only | BLOCKED BY BACKEND | Not run |
| R-050 | Testing requirements in brief §20 | Add tests for registration validation, age eligibility, Gotra, category and every matching condition/combination. | Automated tests | `test/configurable_business_rules_test.dart`; `test/matching_rules_test.dart`; registration validation tests remain absent | NEEDS CONFIRMATION | Configuration fail-safe and boundary tests pass; source-dependent business combinations and full registration validation remain untested |
| R-051 | Testing requirements in brief §20 | Add tests for interests, contact privacy, blocking, hiding and the 24-hour edit restriction. | Automated tests | `test/` | NEEDS CONFIRMATION | Not run |
| R-052 | Testing requirements in brief §20 | Add tests for membership expiry, payment outcomes and refund eligibility. | Automated tests | `test/`; payment/membership backend | BLOCKED BY BACKEND | Not run |
| R-053 | Build-quality requirements in brief §20 | Run `flutter pub get`, `flutter analyze` and `flutter test`, and report actual outcomes. | QA | Flutter project | IN PROGRESS | `flutter test` passed (18 tests); `flutter analyze` exits 1 with 10 existing diagnostics; `git diff --check` passed |
| R-054 | Traceability requirement in brief §21 | Maintain a traceability row for each confirmed source requirement and do not mark untested work tested. | Requirements tracking | This file | IN PROGRESS | Not run |
| R-055 | Audit requirement in brief §22 | Complete final comparison against every handwritten requirement and report remaining questions/backend work. | Final audit | `docs/UNCLEAR_REQUIREMENTS.md`; this file | NEEDS CONFIRMATION | Not run |
| R-056 | `README.md` (project scope) | Keep Khatirishtey parent-facing and without chat; retain discovery, interests, notifications and family/profile management. | Product scope/navigation | `README.md`; `lib/features/shell/presentation/app_shell.dart` | IN PROGRESS | Not run |

## Phase 1 progress checklist

- [x] Enumerate project files and Flutter feature architecture.
- [x] Inspect package configuration, routing, app bootstrap, theme/localization structure, key domain rules, models and repository interfaces.
- [x] Search workspace for source images, scans and reference PDFs; none were found beyond platform artwork.
- [x] Create an initial brief-based traceability inventory.
- [ ] Read/transcribe handwritten source pages and reconcile duplicates; blocked until source pages are available.
- [ ] Verify field sequence, options, mandatory status, exact policy wording, tables and all handwritten corrections.
- [ ] Resolve listed ambiguity before business-logic changes.

No business logic or application code was changed during this phase.

## Implementation progress based on the available docs

- [x] Static/mock data is enabled by default for offline use (`USE_STATIC_DATA=true`).
- [x] Empty API endpoint configuration now fails with an explicit client configuration error; no example.com backend is implied.
- [x] Static payment no longer returns a fabricated `paid` result.
- [x] Payment success requires a configured nonzero fee and a `paid` response; failed/unconfirmed operations remain on the payment screen.
- [x] Removed the local Aadhaar switch that previously allowed users to represent themselves as verified; the category-to-payment gate remains closed until an actual verifier exists.
- [x] Added English and Hindi messages for unavailable/unconfirmed verification and payment.
- [x] Added a unit test that ensures static payment cannot report success.
- [x] Added reusable discovery and profile-detail filters that remove self, blocked, duplicate, hidden and relationship-finalized profiles before rendering.
- [x] Parsed hidden/finalized flags and occupation-category flags from match API responses; missing hidden/finalized status is treated as excluded.
- [x] Added tests for discovery candidate exclusions and ID normalization.
- [x] Prevented direct navigation to the payment-success route without a successful payment result and kept payment blocked while Aadhaar verification is unavailable.
- [ ] Integrate the real Aadhaar verifier, payment gateway, backend payment status contract and approved fee before enabling registration completion.
- [ ] Apply the source-backed business rules after the handwritten requirements are available.

### Verification record

- `flutter pub get` — succeeded.
- `flutter test` — passed (18 tests, including category/Gotra/matching/location configuration behavior and Aadhaar payload omission).
- `flutter analyze` — exited 1 with 10 existing diagnostics: five in `immersive_widgets.dart`, one in `premium_ui.dart`, three in `profile_detail_screen.dart`, and one in `interests_screen.dart`. No diagnostics were reported in files changed for this phase.
- `git diff --check` — passed.
- `dart format` — formatted the changed Dart files successfully.

## User-facing availability and state handling update (2026-12-01)

This update audits configured and unconfigured client behavior. `USE_STATIC_DATA=true` enables explicitly labeled, in-memory development interactions; it does not implement or claim production backend services. Original handwritten pages remain unavailable, so source-page compliance is still unverified.

| Area / requirement | Previous behavior or gap | Current client behavior | Status | Test |
|---|---|---|---|---|
| Auth / OTP | Static mode had no usable login OTP; login showed an English-only error and resend had no error/loading feedback. | Static mode accepts and displays the fixed development OTP `123456`, explicitly states no SMS was sent, and only applies when `USE_STATIC_DATA=true`. Normal API mode retains the backend OTP request. Resend has loading/error handling. | IMPLEMENTED (local development only); production auth BLOCKED BY BACKEND | `test/user_facing_availability_test.dart` verifies valid/invalid static OTP and malformed mobile behavior |
| Onboarding acceptance | Static legal/Gotra/terms methods returned success without persistence. | Static mode stores consent and Gotra input in process memory for local UI use; this is not server persistence. Unconfigured Gotra policy still prevents verification. | IMPLEMENTED (local development only); production persistence BLOCKED BY BACKEND | `test/user_facing_availability_test.dart` |
| Profile creation/payment | Static registration generated a synthetic registration code/profile and membership expiry. | Static profile creation and payment now throw unavailable errors; no registration success is fabricated. | IMPLEMENTED (client behavior) | `test/user_facing_availability_test.dart` |
| Interests | Static discovery reported success without recording the action; the Interests tab was unavailable in static mode. | Static discovery and Interests share an in-memory session store. The demo includes a labeled sample incoming request; send/accept/reject and duplicate handling affect session data only. API mode remains server-backed. | IMPLEMENTED (local development only); production requests BLOCKED BY BACKEND | `test/user_facing_availability_test.dart` |
| Notifications | Static mode showed configuration pending even though it can provide an empty local inbox. | Static mode reports the repository available and renders a genuine empty state; it has no fabricated notification records. API mode remains server-backed. | IMPLEMENTED (client UI); production notifications BLOCKED BY BACKEND | `test/user_facing_availability_test.dart` |
| Registration UI progress | Unconfigured age and location master data prevented moving through the form even to review, although final enrollment was gated separately. | Missing/invalid age configuration and absent location master data no longer prevent local form review. This does not mark age/location eligible or submit the profile; the category/payment step continues to show its configuration gate. | IMPLEMENTED (client behavior) | Full suite result below; source age/location rules remain NEEDS CONFIRMATION |
| Registration completion status | Legacy profile-success screen asserted registration and Aadhaar success and showed placeholder community values. | Legacy target now displays pending status rather than success; it is no longer redirected to Home. | IMPLEMENTED (client behavior) | Code review; registration remains BLOCKED BY BACKEND |
| Profile editing and blocklist | Error states gave plain text without recovery; profile-switch failures were uncaught. | Profile load and blocklist failures have retry states; static edits, visibility, relationship state and blocklist changes persist in session memory. | IMPLEMENTED (client UI/local development); production persistence BLOCKED BY BACKEND | Full suite and analyze results below |
| Membership/payment history | Missing membership fields could be interpreted as false/inactive; payment history showed a fabricated fee row/security claim. | Unknown membership is presented as unavailable; membership load can retry; payment history states that the service is not connected and shows no fabricated entries. | IMPLEMENTED (client UI); actual records/status BLOCKED BY BACKEND | Full suite and analyze results below |
| Support | WhatsApp had no target and email target was unverified/hard-coded. | Both actions explain that official contact details are not configured and do not open invented contacts. | IMPLEMENTED (client UI); actual support BLOCKED BY CONFIGURATION | Code review |

### Screen-by-screen availability audit

| Screen/area | Current user-facing status | Remaining work |
|---|---|---|
| Splash/onboarding/login/OTP | Static builds display a clearly labeled development OTP; API builds use backend OTP calls. Static onboarding consent is local-only; the unconfigured Gotra gate remains closed. | Real auth/OTP backend, delivery provider and production session contract. |
| Legal/Gotra/terms workflow | Static mode keeps consent in memory; source-dependent Gotra verification remains gated. | Approved Gotra rules and backend persistence. |
| Registration/profile/category | User may review form data when age/location master data are absent; Aadhaar, category, age and payment completion remain blocked. | Approved source rules, verified master data, Aadhaar provider and registration backend. |
| Payment/success | Payment is gated; confirmation copy distinguishes payment confirmation from profile registration. | Approved fee, gateway verification/webhook contract; `status == paid` wire predicate needs backend confirmation. |
| Home/discovery/profile details | Static mode uses sample profiles; normal mode uses API data. Static interests are session-local; banner labels the demo. | Production profile/matching service and server authorization/privacy enforcement. |
| Interests | API-backed requests in normal mode; session-local sample requests and actions in static mode. | Interest service, duplicate prevention, acceptance and contact-privacy enforcement. |
| Notifications | API-backed in normal mode; available empty local inbox in static mode. | Notification service and read-state persistence. |
| Profile/settings/edit/blocklist | Static profile edits, visibility, relationship state and blocklist are session-local; unknown membership remains unavailable. | Backend ownership, persistence, edit-window enforcement, visibility/blocklist and linked-profile contracts. |
| Membership/payment history | Unknown service is explicitly unavailable; no demo expiry or ledger record shown. | Membership/payment-history API, verified records and approved refund policy. |
| Support/privacy/policies | Unconfigured contacts are not launched; policy content remains current client copy. | Verified contacts and legal/source wording review. |

### Verification record for this update

Exact results for `flutter test`, `flutter analyze`, and `git diff --check` are recorded at the end of this section after execution. No item is marked TESTED unless the associated test passes. The source audit still found no handwritten images or reference tables.

#### Executed verification results — 2026-12-01

- `flutter test` — **PASS**, all 25 tests passed (includes two new registration review tests, static repository fail-closed tests, and the existing safety/matching/configuration suite).
- `flutter analyze` — **EXIT 1**, 9 existing diagnostics remain: 5 in `lib/core/widgets/immersive_widgets.dart`, 1 in `lib/core/widgets/premium_ui.dart`, and 3 in `lib/features/discovery/presentation/profile_detail_screen.dart`. No remaining diagnostic points to a file changed in this user-facing availability pass.
- `git diff --check` — **PASS**, no whitespace errors.
- English/Hindi localization resources — **PASS**, both contain 457 keys with no missing counterpart keys.

No test was interpreted as confirming handwritten business-rule correctness. Original handwritten pages and their tables remain unavailable.
