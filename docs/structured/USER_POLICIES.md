# User policies and support — audit inventory

## Evidence boundary

Original legal notice, terms, privacy, refund, support, and policy pages are absent. Current client wording is not source-approved and is not represented as legal advice or as an exact transcription.

## Current localization text observed

English resources currently state, in summary, that users confirm submitted information is true and consent to verification/processing; false, fraudulent, or misleading information should not be submitted; Aadhaar/identity checks are for legal eligibility and safety; fees are non-refundable except where law requires otherwise; and families should independently verify Gotra, background, and profile information. Privacy copy says information is used for matching, verification, and safety and shared where required, with interest visibility controlled by the user.

These client statements have not been checked against Hindi wording or original pages. In particular, the non-refundable wording cannot be reconciled with the available brief's statement about a refund if no relationship is found in one year. No refund eligibility logic is inferred.

## Aadhaar data handling change

Registration still holds entered Aadhaar numbers in memory for existing local field validation, but `RegistrationController.toJson()` no longer serializes either number. No Aadhaar value is written to logs by the inspected registration/API client paths. The registration screen currently does not submit the form payload. Selected Aadhaar image files also are not part of `toJson()`. There is no approved backend contract or verifier; verification and any future document transfer remain blocked. In-memory collection itself remains pending privacy/source review.

## Support code observations

- WhatsApp action opens `https://wa.me/` without a configured number.
- Email action currently uses `support@khatirishtey.com`.
- Neither contact was established by an original source document or verified configuration in this audit. Treat both as unverified, not approved contact details.

## Policy implementation boundaries

The backend is absent, so client screens cannot establish server-side contact privacy, authorization, identity checks, or policy enforcement. Do not claim actual Aadhaar verification from collected values/files or a local UI state. Legal wording, membership validity, refund eligibility, responsibility disclaimer, communication restrictions, and approved support contacts remain open for source comparison and, where appropriate, legal review.
