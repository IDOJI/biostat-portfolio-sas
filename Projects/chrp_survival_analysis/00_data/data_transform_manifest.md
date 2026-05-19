# CHR-P Analysis Data Transform Manifest

Generated: 2026-05-12 18:27:23 KST

## Files

- Source CSV read in place: /Users/ido/Library/CloudStorage/Dropbox/Data Analysis/Survival Analysis of CHR-P Using a Mixture Cure Model/0.Data/2.Preprocessed data/Preprocessed_Merged_PNUH_SNUH_Data.csv
- Analysis CSV: /Users/ido/Documents/GitHub/biostat-portfolio-sas/Projects/chrp_survival_analysis/00_data/chrp_survival_analysis_data.csv
- Transform summary: /Users/ido/Documents/GitHub/biostat-portfolio-sas/Projects/chrp_survival_analysis/00_data/data_transform_summary.csv

## Transformations

- Read the local private source CSV in place; no raw source copy is stored in this project.
- Kept only the variables needed for the SAS survival analysis.
- Replaced original subject identifiers with CHRPP-0001 style pseudonyms after row shuffling.
- Recoded source site labels to Cohort_A and Cohort_B.
- Dropped direct date variables and original status label text.
- Added small deterministic jitter to age at entry and follow-up days.
- Recoded remission-coded observations to right censoring so status_num contains only 0 and 1.
- Shifted Cohort_A transition times earlier to represent faster onset under the no-medication-use demonstration scenario.
- Set both cohorts to the same maximum observed follow-up period.
- Preserved sex coding and transition/censoring status coding for reproducible survival analysis.

## Caution

This transformed file is a derived analysis dataset. Treat it as restricted clinical data unless a formal data-sharing review approves public release.
