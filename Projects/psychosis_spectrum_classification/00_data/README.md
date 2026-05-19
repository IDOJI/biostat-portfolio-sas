# Data Folder

This folder stores synthetic input CSV files for the psychosis spectrum
classification project.

The source CSV files are copied from a psychosis MRI synthetic cohort now
maintained under:

```text
../psychosis_brain_volume_analysis/00_data/
```

Input files:

- `adsl.csv`: subject-level demographics and baseline clinical covariates
- `admri.csv`: long-format MRI measures across baseline, month 6, and month 12
- `admed.csv`: patient-only medication exposure over visits
- `adae_visit.csv`: repeated binary adverse event flag by visit
- `adtte.csv`: patient-only relapse or transition mini-dataset

Current SAS scope:

- The classification programs use `adsl.csv` and baseline records from
  `admri.csv`.
- `admed.csv`, `adae_visit.csv`, and `adtte.csv` remain available as copied
  source data, but they are not analyzed here because medication/exposure and
  survival-style analyses are covered in sibling portfolio projects.

Derived SAS datasets are written to `00_derived/` by
`01_programs/01_import_feature_engineering.sas`.
