# Data README

This folder contains synthetic, non-identifying data for the psychosis brain volume SAS portfolio project.

## Files

- `00_generate_synthetic_psychosis_mri_data.R`: Base R script that generates all CSV inputs.
- `adsl.csv`: Subject-level dataset.
- `admri.csv`: MRI longitudinal dataset.
- `adtte.csv`: Patient-only time-to-event dataset.
- `adae.csv`: Patient-only adverse event dataset.
- `adrand.csv`: Optional appendix randomization-style dataset.
- `generation_summary.csv`: Row counts for generated datasets.
- `data_manifest.md`: Data generation assumptions and variable notes.

## Key Design Choice

Medication variables are missing for healthy controls. They are intentionally not coded as zero because healthy controls are not untreated psychosis patients.

