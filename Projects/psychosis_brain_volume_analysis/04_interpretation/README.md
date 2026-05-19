# Interpretation Notes

## Portfolio Message

This project frames a psychosis MRI cohort as a realistic clinical biostatistics workflow: data generation, analysis dataset preparation, sample size calculation, adjusted baseline modeling, patient-only medication exposure modeling, longitudinal trajectory analysis, and relapse-free survival analysis.

The portfolio message is now: one psychosis MRI case study can show baseline clinical reporting, a focused secondary exposure analysis, and longitudinal/survival methods without diluting the story with appendix-only analyses.

## Interview Talking Points

- Group comparison models exclude medication exposure to avoid mixing diagnosis and exposure effects.
- Medication exposure models are restricted to psychosis patients.
- Handedness, sex, TIV, and site are kept as adjustment covariates where relevant rather than expanded into separate interaction examples.
- `GROUP*VISIT` in the repeated-measures model is the main longitudinal interview term because it tests whether 12-month trajectories differ by clinical group.
- Kaplan-Meier and Cox analyses are restricted to dose-group patients so healthy controls are not mixed into medication-exposure survival questions.
- Multiple imputation, propensity score matching, randomization schedules, TLF production, and visit-level AE GEE are archived as optional technique examples, not part of the main analysis story.
