# Registration fields and options — audit inventory

## Evidence boundary

The original registration form pages are unavailable. This inventory compares the field names in the user-provided brief with the current Flutter registration controller and form. The brief is not a substitute for the form; ordering, exact labels, required/optional status, and source options remain **NEEDS CONFIRMATION**. Current UI values below are code observations only.

## Field comparison

| Field requested in available brief | Current client representation | Audit |
|---|---|---|
| Gender | `gender` | Present; UI values `boy`, `girl`; source labels/options unknown |
| Marital status | `maritalStatus` | Present; UI values include `engagement`, `remarriage`; source options unknown |
| Applicant name | `name` | Present |
| Father's name | `fatherName` | Present |
| Mother's name | None found in registration controller | Missing from inspected form model |
| Grandfather's name | `grandfatherName` | Present |
| Applicant Gotra | `applicantGotra` | Separate text field; source options unverified |
| Father's Gotra | `fatherGotra` | Separate text field; source options unverified |
| Mother's Gotra | `motherGotra` | Separate text field; source options unverified |
| Address | `address` | Present as free text |
| Village/town/colony | `villageTownColony` | Selection from configured location master data; none loaded by default |
| City | `city` | Selection from configured location master data; none loaded by default |
| Tehsil | `tehsil` | Selection from configured master data; none loaded by default |
| District | `district` | Selection from configured master data; none loaded by default |
| State | `state` | Selection from configured master data; none loaded by default |
| PIN code | `pinCode` | Present |
| Financial/family status | `financialStatus` | Present; source options/meaning unverified |
| Date of birth | `birthDate` | Present |
| Birthplace | `birthPlace` | Present, conditionally shown for engagement |
| Birth time | `birthTime` | Present, conditionally shown for engagement |
| Parents' occupation | `fatherOccupation`, `motherOccupation`; `occupationType` still exists for remarriage | Separate parent text fields; labels and requiredness remain unverified |
| Education | `education` | Present |
| Height | `heightFeet`, `heightInches` | Present; current UI generates feet 3–7 and inches 0–11 |
| Weight | `weight` | Present |
| Complexion | `color` | Present; UI values include wheatish/fair |
| Maternal grandfather's village/address | `maternalAddress` | Present as one free-text value |
| Maternal grandfather's name | `maternalGrandfatherName` | Present |
| Maternal uncle's name | `maternalUncleName` | Present |
| Contact/mobile number | `mobile` | Present |
| Disability/special condition | `disabilityCategory` | Present; UI includes none, visual, hearing, mobility, speech, other |
| Disability details | `disabilityDetails` | Present |
| Aadhaar verification | Candidate/guardian Aadhaar numbers and document files are collected; no real verifier found | Collection is not verification; backend/provider blocked |
| Profile photographs | Passport/full-photo files | Present in form model |

The controller also contains `guardianName`, `guardianAadhaarNumber`, `guardianRelation`, `sons`, and `daughters`. Their source status and exact conditional behavior cannot be checked without the form pages.

## Current conditional behavior observed in code

- Birthplace, birth time, and maternal details are shown for engagement profiles.
- Children and occupation type are shown for remarriage profiles.
- Candidate Aadhaar data is requested; guardian Aadhaar data is conditionally requested for engagement.
- `RegistrationController.toJson()` omits candidate and guardian Aadhaar number strings. Numbers remain in memory for current form validation and are disposed with the controller. No registration API submission currently exists in this screen; document upload/verification remains blocked pending an approved backend contract.
- Religion and caste/community are editable text values; the previous hard-coded `hindu` and `khati` options were removed.
- Mandatory/optional rules, labels, ordering, and validity boundaries have not been compared with the original form.

## Gaps requiring source comparison

Mother's name remains absent from the inspected registration controller. New fields follow the user-provided brief's explicit list; original form spelling, exact types, options, and mandatory status remain unverified.
