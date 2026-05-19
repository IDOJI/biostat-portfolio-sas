# Modeling Notes

## Primary Classifier

The primary endpoint is `PATIENT`, where `1` represents FEP or Chronic
psychosis and `0` represents healthy controls.

The primary candidate feature set uses:

- age, sex, handedness, site, and TIV
- baseline hippocampal volume
- baseline total brain volume
- baseline ventricle volume
- hippocampal asymmetry

## Multiclass Classifier

The secondary endpoint is `GROUP`, modeled as HC, FEP, or Chronic psychosis.
It reuses the same baseline-only feature set to keep the project focused on
supervised classification rather than longitudinal MRI modeling.

## Leakage Guardrail

Medication exposure, adverse-event summaries, and relapse time-to-event fields
are available in the source data but intentionally excluded from this project.
Those topics are handled by sibling portfolio projects, and medication variables
would leak the patient-versus-control target.

## Portfolio Interpretation

The project is meant to demonstrate SAS classification workflow design:

- feature engineering
- stratified train/validation splitting
- logistic model fitting
- ROC and confusion-matrix reporting
- baseline discriminant-analysis benchmarking
- transparent synthetic-data limitations
