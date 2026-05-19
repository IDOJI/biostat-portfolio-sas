# CHR-P Survival Analysis Interpretation Notes

## Analysis framing

This module should be presented as a real-world survival-analysis workflow, not as a list of SAS procedures.

## Analysis question

Among individuals at clinical high risk for psychosis, estimate time to transition and compare survival/risk patterns by cohort/site.

## Endpoint

- Time origin: CHR-P cohort entry.
- Time scale: years since entry.
- Event: transition to psychosis.
- Censoring: right censoring. Remission-coded source observations are recoded to censoring before analysis, leaving only `0 = censored` and `1 = transition` in the synthesized dataset.

The synthesized comparison assumes Cohort_A did not use medication and is shaped to show relatively earlier transition while keeping the maximum observed follow-up period identical across cohorts.

## Methods

- Kaplan-Meier curve and survival estimates by site.
- Log-rank test for unadjusted site comparison.
- Cox proportional hazards model adjusted for age and sex.

## Slide-ready outputs

- Cohort/event/censoring table.
- Kaplan-Meier curve with number at risk.
- Median time-to-transition if estimable.
- Cox model hazard ratio table.
- QC notes for event coding, censoring rule, follow-up range, and duplicate subject IDs.
