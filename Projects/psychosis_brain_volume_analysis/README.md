# SAS-Based Analysis of Brain Volume in Psychosis Spectrum Patients

Korean title: Psychosis Spectrum 환자군과 정상군의 Brain Volume 비교, 종단 변화, 약물 노출 영향 분석

## Purpose

This portfolio project simulates an observational psychosis MRI cohort and demonstrates a focused SAS clinical/statistical programming workflow. The main analysis is intentionally lean so the code supports one coherent case study instead of showcasing every possible technique:

- Synthetic ADSL, ADMRI, ADTTE, and supporting safety/randomization source files
- Data import, validation, derivation, and analysis-ready dataset creation
- Sample size calculation for hippocampal volume group difference
- Baseline table and adjusted hippocampal volume group comparison
- Patient-only medication exposure secondary analysis
- Repeated measures MRI analysis with a `GROUP*VISIT` trajectory model
- Kaplan-Meier and Cox survival analysis for relapse or hospitalization

## Study Design

Synthetic observational case-control cohort with 12-month follow-up.

Groups:

- Healthy control
- First-episode psychosis
- Chronic psychosis

Primary endpoint:

- Total hippocampal volume (`HIPPO_TOT`)

Secondary endpoints:

- Medication exposure among psychosis patients
- Longitudinal hippocampal volume trajectory
- Relapse or psychiatric hospitalization

## Project Structure

```text
psychosis_brain_volume_analysis/
  00_data/
    00_generate_synthetic_psychosis_mri_data.R
    adsl.csv
    admri.csv
    adtte.csv
    adae.csv
    adrand.csv
    generation_summary.csv
    data_manifest.md
    00_derived/
  01_programs/
    00_setup.sas
    01_import_and_prepare_adam.sas
    02_baseline_sample_size_primary.sas
    03_medication_exposure.sas
    04_longitudinal_survival.sas
    99_run_all.sas
    archive/
  02_results/
  03_logs/
  04_interpretation/
```

## Analysis Modules

| Program | Role |
|---|---|
| `01_import_and_prepare_adam.sas` | Import CSV files, validate keys, derive analysis-ready datasets |
| `02_baseline_sample_size_primary.sas` | Baseline Table 1, sample size, primary adjusted GLM, three-group comparison |
| `03_medication_exposure.sas` | Patient-only medication exposure model and dose-response plot |
| `04_longitudinal_survival.sas` | Repeated MRI model, Kaplan-Meier curve, Cox model |

Exploratory appendices that are not part of the main run are kept under
`01_programs/archive/` for reference.

## Run Order

1. Run `00_data/00_generate_synthetic_psychosis_mri_data.R` to regenerate CSV inputs.
2. Run `01_programs/99_run_all.sas` in SAS.
3. Review generated HTML, CSV, and ODS graphics outputs under `02_results/`.

## Notes

- Healthy controls have missing medication exposure values, not zero dose. Medication analyses are restricted to psychosis patients.
- Propensity score matching, multiple imputation, TLF generation, randomization schedules, and visit-level AE GEE were moved out of the main workflow because they made this observational MRI example look over-specified.
- This is synthetic, non-identifying portfolio data.
- SAS program structure follows the repository's module pattern and uses concepts from the Obsidian SAS notes under `🟠📊Stat(통계학)_SAS`, especially Base SAS import/derivation/reporting, ODS output, mixed models, and survival analysis with `PROC LIFETEST` and `PROC PHREG`.

## Local References Used

- Obsidian SAS notes: `🟠📊Stat(통계학)_SAS/📗(교재)The Little SAS Book(5th) (2012)` for `PROC FORMAT`, `PROC TABULATE`, and ODS reporting patterns.
- Obsidian SAS notes: `🟠📊Stat(통계학)_SAS/📗(교재)Survival Analysis Using SAS - A Practical Guide (2010)` for `PROC LIFETEST` and `PROC PHREG` survival workflow.
- Existing portfolio references: `References Codes/00.Project setup/01_portfolio_common_setup.sas`, descriptive analysis, longitudinal analysis, and `chrp_survival_analysis`.
