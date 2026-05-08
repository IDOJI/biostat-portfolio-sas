# Analysis Catalog

This catalog maps common biostatistics tasks to example SAS programs and synthetic datasets.

| Area | Program | Data | Main SAS Procedures |
|---|---|---|---|
| Data handling | `programs/01_data_handling/01_import_clean_merge.sas` | `data/synthetic_clinical_trial/` | `PROC IMPORT`, `DATA`, `PROC SORT`, `PROC MEANS`, `PROC EXPORT` |
| Descriptive table | `programs/02_descriptive_tables/01_baseline_table.sas` | `data/synthetic_clinical_trial/adsl.csv` | `PROC TABULATE`, `PROC FREQ` |
| Linear regression | `programs/03_regression_models/01_linear_regression_sbp_change.sas` | `data/synthetic_clinical_trial/` | `PROC GLM` |
| Logistic regression | `programs/03_regression_models/02_logistic_regression_response.sas` | `data/synthetic_clinical_trial/` | `PROC LOGISTIC` |
| Classification | `programs/04_classification/01_logistic_classifier_roc.sas` | `data/synthetic_screening/classification.csv` | `PROC LOGISTIC`, ROC, scoring |
| Survival analysis | `programs/05_survival_analysis/01_kaplan_meier_and_cox.sas` | `data/synthetic_survival/time_to_event.csv` | `PROC LIFETEST`, `PROC PHREG` |
| Sample size and power | `programs/06_sample_size_power/` | `data/synthetic_power_examples/` | `PROC POWER` |
| Longitudinal analysis | `programs/07_longitudinal_analysis/01_mixed_model_repeated_measures.sas` | `data/synthetic_longitudinal/repeated_measures.csv` | `PROC MIXED` |
| Missing data | `programs/08_missing_data/01_missing_data_profile_and_mi.sas` | `data/synthetic_clinical_trial/adsl.csv` | `PROC MI` |

## Portfolio Use

Each example is designed to show a reproducible workflow:

1. Import a documented synthetic dataset.
2. Prepare analysis-ready variables.
3. Run a standard biostatistical method.
4. Export an HTML or CSV result.
5. Summarize interpretation in the matching `interpretation/` folder.
