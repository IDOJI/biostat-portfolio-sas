# Psychosis Spectrum Classification

## Purpose

This portfolio project uses a copied synthetic psychosis MRI cohort derived from
the unified `psychosis_brain_volume_analysis` case study and reframes it as a
supervised classification workflow in SAS.

Research question:

> Can baseline MRI features classify psychosis spectrum patients, and can those
> same baseline features support multiclass separation of
> healthy controls, first-episode psychosis, and chronic psychosis?

## Classification Targets

Primary target:

- `PATIENT`: psychosis spectrum patient versus healthy control

Secondary targets:

- `GROUP`: healthy control, first-episode psychosis, and chronic psychosis

## Study Design

Source design:

- 270 synthetic subjects: 90 HC, 90 FEP, and 90 Chronic psychosis
- MRI visits are available in the source data, but this project uses baseline
  MRI features only so longitudinal and survival analyses remain in the
  dedicated projects

Feature families:

- Demographics and acquisition covariates: age, sex, handedness, site, TIV
- Baseline MRI: hippocampal volume, total brain volume, ventricle volume,
  hippocampal asymmetry

## Synthetic Datasets

```text
00_data/
  adsl.csv
  admri.csv
  admed.csv
  adae_visit.csv
  adtte.csv
  data_manifest.md
  00_derived/
```

The source CSV files are stored locally in this project so the workflow can run
independently after upload to SAS OnDemand. The SAS programs intentionally use
only `adsl.csv` and baseline records from `admri.csv`.

## SAS Programs

```text
01_programs/
  00_setup.sas
  01_import_feature_engineering.sas
  02_baseline_signal_screening.sas
  03_binary_logistic_classifier.sas
  04_multiclass_and_discriminant_models.sas
  05_model_reporting_qc.sas
  99_run_all.sas
```

Analysis coverage:

- CSV import, key checks, and subject-level feature engineering
- Stratified train/validation split by clinical group
- Baseline descriptive signal screening
- `PROC LOGISTIC` binary classifiers with validation ROC curves
- Stepwise logistic model as a compact feature-selection example
- Generalized logit model for 3-class group classification
- `PROC DISCRIM` baseline linear discriminant benchmark
- ROC overlays, confusion matrices, model summaries, and QC exports

## Run Order

1. Upload or keep this folder under `Projects/psychosis_spectrum_classification`.
2. Run `01_programs/99_run_all.sas` in SAS.
3. Review HTML, CSV, and PNG outputs under `02_results/`.

## Notes

- Medication, adverse-event, and relapse variables are intentionally not used
  in the SAS programs because medication exposure and survival-style analyses
  are covered in sibling portfolio projects.
- The project follows local Obsidian SAS notes under
  `SAS Certified Specialist Prep Guide` and `The Little SAS Book`, especially
  import/merge/reporting, ODS output, macro-driven reusable code,
  `PROC LOGISTIC`, `PROC GENMOD` logit thinking, and validation-style ROC
  summaries.
- All data are synthetic and non-identifying.
