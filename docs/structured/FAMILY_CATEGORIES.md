# Family categories — audit inventory

## Evidence boundary

The category reference page is unavailable. The labels below are copied from `lib/core/constants/family_categories.dart`; descriptions/criteria have deliberately been removed and are not transcribed from handwritten pages. Treat assignment rules and thresholds as **NEEDS CONFIRMATION**.

| Code | Current code label | Current configured criteria | Source status |
|---|---|---|---|
| E | Sambhal Parivar | Not configured | No eligibility criteria loaded |
| D | Uttam Parivar | Not configured | No eligibility criteria loaded |
| C | Ati Uttam Parivar | Not configured | No eligibility criteria loaded |
| B | Param Uttam Pratishthit Parivar | Not configured | No eligibility criteria loaded |
| A | Sarvottam Parivar | Not configured | No eligibility criteria loaded |

## Code observations and open issues

- `FamilyCategoryConfiguration` stores explicit criteria configuration. Its built-in configuration is empty, so all five criteria display as unconfigured.
- Unknown category codes now return `null`; there is no fallback to E.
- No land/income thresholds or assignment algorithm are present in client defaults.
- No production configuration source currently supplies approved criteria.
- Reconcile category display, registration assignment, discovery, and matching only after the original category page is available.
