# Synthetic Psychosis MRI Data Manifest

Generated: 2026-05-12 15:18:02 KST

## Design

- 270 synthetic subjects: 90 healthy controls, 90 first-episode psychosis, 90 chronic psychosis.
- MRI visits: Baseline, Month 6, Month 12.
- Medication exposure variables are populated only for psychosis patients.
- Healthy controls have missing medication variables rather than zero dose.
- ADTTE and ADAE are patient-only datasets.

## Primary Endpoint

- HIPPO_TOT: total hippocampal volume, generated with lower mean values in psychosis groups.

## Synthetic Assumptions

- Chronic psychosis has longer illness duration and higher CPZ-equivalent dose on average.
- Higher medication exposure and longer illness duration are mildly associated with lower hippocampal volume among patients.
- Relapse risk is associated with chronic group, high dose, lower baseline hippocampal volume, and longer illness duration.
- Adverse events are more frequent in the high-dose group.

These data are simulated for portfolio programming practice and are not suitable for scientific inference.
