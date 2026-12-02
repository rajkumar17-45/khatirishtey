# Gotra rules and reference data — audit inventory

## Evidence boundary

No Gotra list or handwritten Gotra reference table was found. The data below is only the current UI implementation and is **not** evidence of an approved community list or valid/invalid combination.

## Current code observation

`GotraVerificationConfiguration` accepts explicit input labels and approved ordered pairs. No values are loaded by default; onboarding remains blocked and no arbitrary Gotra list or inequality rule is used. The structure reports unconfigured, missing, not-approved, and approved outcomes. Input roles and approved combinations remain unknown. The onboarding widget accepts optional configuration for future wiring.

## Unverified/missing behavior

- Approved Gotra values and spelling variants.
- Which two Gotras are selected and whether they represent applicant, father, mother, or another relative.
- Permitted and prohibited combinations.
- Treatment of equal, duplicate, missing, or unknown values.
- Verification failure, rejection, and manual-review paths.
- Authoritative persistence and server-side decision contract.

No configuration endpoint or deployment configuration currently supplies approved pairs. Client-side configuration alone must not be treated as authoritative where a backend verification decision is required.

No combination rule is asserted by this document. See `docs/UNCLEAR_REQUIREMENTS.md`.
