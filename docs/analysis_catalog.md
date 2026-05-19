# Analysis Catalog

This catalog maps common biostatistics tasks to example SAS programs and synthetic datasets.

| Area | Program | Data | Main SAS Procedures |
|---|---|---|---|
| Data handling | `References Codes/01.Data handling/04_project_example_import_clean_merge.sas` | `data/synthetic_clinical_trial/` | `PROC IMPORT`, `DATA`, `PROC SORT`, `PROC MEANS`, `PROC EXPORT` |
| Descriptive table | `References Codes/02.Descriptive analysis/03_project_example_baseline_table.sas` | `data/synthetic_clinical_trial/adsl.csv` | `PROC TABULATE`, `PROC FREQ` |
| Linear regression | `References Codes/04.Regression models/03_project_example_linear_regression_sbp_change.sas` | `data/synthetic_clinical_trial/` | `PROC GLM` |
| Logistic regression | `References Codes/05.Generalized Linear Model/03_project_example_logistic_regression_response.sas` | `data/synthetic_clinical_trial/` | `PROC LOGISTIC` |
| Classification | `References Codes/05.Generalized Linear Model/04_project_example_logistic_classifier_roc.sas` | `data/synthetic_screening/classification.csv` | `PROC LOGISTIC`, ROC, scoring |
| Survival analysis | `References Codes/06.Survival analysis/06_project_example_kaplan_meier_and_cox.sas` | `data/synthetic_survival/time_to_event.csv` | `PROC LIFETEST`, `PROC PHREG` |
| Sample size and power | `References Codes/09.Sample Size Calculation/` | `data/synthetic_power_examples/` | `PROC POWER` |
| Longitudinal analysis | `References Codes/07.Longitudinal analysis/02_project_example_mixed_model_repeated_measures.sas` | `data/synthetic_longitudinal/repeated_measures.csv` | `PROC MIXED` |
| Missing data | `References Codes/08.Missing data/03_project_example_missing_data_profile_and_mi.sas` | `data/synthetic_clinical_trial/adsl.csv` | `PROC MI` |
| CHR-P survival analysis | `Projects/chrp_survival_analysis/01_programs/99_run_all.sas` | `Projects/chrp_survival_analysis/00_data/` | `PROC IMPORT`, `PROC LIFETEST`, `PROC PHREG`, `PROC EXPORT`, `PROC PRINTTO` |
| Psychosis brain volume analysis | `Projects/psychosis_brain_volume_analysis/01_programs/99_run_all.sas` | `Projects/psychosis_brain_volume_analysis/00_data/` | `PROC IMPORT`, `PROC CONTENTS`, `DATA`, `PROC SQL`, `PROC FREQ`, `PROC MEANS`, `PROC POWER`, `PROC GLM`, `PROC REG`, `PROC LOGISTIC`, `PROC MIXED`, `PROC GENMOD`, `PROC LIFETEST`, `PROC PHREG`, `PROC PSMATCH`, `PROC MI`, `PROC MIANALYZE`, `PROC REPORT`, `PROC SGPLOT`, `PROC COMPARE`, `PROC PLAN` |
| Longitudinal brain volume analysis | `Projects/psychosis_brain_volume_analysis/01_programs/07_longitudinal_mmrm_gee.sas` | `Projects/psychosis_brain_volume_analysis/00_data/` | `PROC SQL`, `PROC MIXED`, `PROC GENMOD`, `PROC GLM`, `PROC SGPLOT`, `PROC EXPORT` |

## Portfolio Use

Each reference example is designed to show a reproducible workflow:

1. Import a documented synthetic dataset.
2. Prepare analysis-ready variables.
3. Run a standard biostatistical method.
4. Export an HTML or CSV result.
5. Copy the template into a real `Projects/<project_name>/01_programs/` folder when turning it into a case study.
