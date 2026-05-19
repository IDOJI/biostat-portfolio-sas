# CHR-P Survival Data Contract

## Source context

This analysis mirrors the merged CHR-P survival schema documented in:

```text
/Users/ido/Documents/GitHub/Mixture-Cure-model-on-CHR-P/0.Data/3.Dictionary/Merged Data Dictionary_🇬🇧ENG.md
```

## Required columns

The SAS programs read the modified analysis dataset:

```text
Projects/chrp_survival_analysis/00_data/chrp_survival_analysis_data.csv
```

The real source CSV is read from its original local location and is not copied into this project.

| Variable | Type | Meaning |
|---|---:|---|
| `id` | character | Pseudonymized subject identifier |
| `site` | character | Recoded cohort label, expected `Cohort_A` or `Cohort_B` |
| `sex_num` | numeric | `0 = Female`, `1 = Male` |
| `age_exact_entry` | numeric | Jittered age at cohort entry |
| `days_followup` | numeric | Jittered follow-up time from entry to transition/censoring |
| `status_num` | numeric | `0 = right censoring`, `1 = transition` |

## Analysis convention

For this SAS analysis, `status_num = 1` is the event and `status_num = 0` is right censoring. Remission-coded source observations are recoded to censoring in the synthesized analysis dataset, so the committed CSV contains only `0` and `1`.

The synthesized cohort contrast assumes Cohort_A did not use medication and is intended to show relatively earlier transition. Cohort_A transition follow-up times are shifted earlier, and both cohorts are assigned the same maximum observed follow-up period.

## Git policy

Do not commit private source data. Keep raw clinical data in its original restricted location.

The committed analysis CSV is a modified derivative for demonstration, not an approved public clinical data release.
