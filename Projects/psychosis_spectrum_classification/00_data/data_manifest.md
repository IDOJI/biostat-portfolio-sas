# Synthetic Psychosis Spectrum Classification Data Manifest

Generated for project setup: 2026-05-12 KST

## Source

The input CSV files were copied from a synthetic psychosis MRI cohort now
maintained under:

```text
Projects/psychosis_brain_volume_analysis/00_data/
```

## Design

- 270 synthetic subjects: 90 HC, 90 FEP, and 90 Chronic psychosis.
- MRI visits: V0/Baseline, V1/Month 6, and V2/Month 12.
- `ADSL` stores baseline demographics, clinical group, TIV, illness duration,
  and baseline CPZ-equivalent dose.
- `ADMRI` stores long-format repeated MRI outcomes.
- `ADMED` is restricted to psychosis patients.
- `ADAE_VISIT` stores a repeated binary safety endpoint.
- `ADTTE` is a patient-only relapse or transition mini-dataset.

## Intended Classification Analyses

- Binary psychosis-spectrum classification with `PATIENT`.
- Three-class clinical-group classification with `GROUP`.
- Baseline-only validation ROC, confusion matrix, and model comparison
  reporting.
- Patient-only medication, adverse-event, and relapse datasets are retained as
  source copies but intentionally left out of the SAS analysis scope here.

These data are simulated for SAS portfolio practice and are not suitable for
scientific inference.
