# Matching rules — source comparison inventory

## Evidence boundary

Original matching pages are absent. This file separates the high-level conditions stated in the project brief from the current implementation. No matching behavior below is verified against handwritten source.

## Brief-derived conditions (not source transcription)

The available brief mentions category, Manglik, age, gender, marital status, remarriage/Natara, Gotra restrictions, village exclusion, nearby-city/location, visibility, and other documented exclusions. It states ordinary directional age differences (boys' profiles: girls up to three years younger; girls' profiles: boys up to three years older) and says a three-year range applies to remarriage/Natara without authorizing interpretation as ±3.

## Current implementation observations

`lib/core/business/matching_rules.dart` now:

- Takes a `MatchingConfiguration`. Missing or malformed configuration returns no match; no matching policy is supplied by default.
- Allows configuration of equal-field checks, gender pairs, ordinary/remarriage age boundaries and directions, which profile's remarriage status activates that rule, same-village handling, location requirements/city lists, and prohibited Gotra pairs/data requirements.
- Removes the assumed absolute three-year remarriage range and all embedded matching boundaries. Values must be explicitly supplied.
- Keeps self/blocked/duplicate/hidden/finalized filtering as a separate safety filter.
- Has a separate `eligibleCandidates` helper that removes empty IDs, self, blocked IDs, duplicates, hidden profiles, and relationship-completed profiles.
- Calculates completed-year age. Source date-boundary and leap-day behavior are unknown.
- Registration age validation now requires `RegistrationAgeConfiguration.minimumAge`; absent or invalid configuration fails closed. The former embedded age ≥21 / under-14 rules are removed.

The pairwise helper is not the complete discovery-fetch matching pipeline. Discovery separately applies identity/visibility exclusions. Configuration values and profile-field mappings still require an approved backend/configuration contract and source comparison.

## Verification status

Tests exercise missing/invalid configuration and configurable age boundaries. They verify configuration behavior only, not business correctness against unavailable source pages. The pairwise helper remains disconnected from the full discovery-fetch pipeline.
