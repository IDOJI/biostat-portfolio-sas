# Interpretation Notes

This folder stores portfolio-facing notes for explaining the classification
workflow.

Core talking points:

- The primary model asks whether MRI and baseline covariates distinguish
  psychosis spectrum patients from healthy controls.
- Medication, adverse-event, and relapse variables are excluded from the SAS
  programs because sibling projects already cover exposure and survival-style
  analyses.
- Validation performance should be read as a synthetic-data workflow check, not
  as clinical evidence.
- The secondary model is a baseline-only three-class classifier for healthy
  control, first-episode psychosis, and chronic psychosis.
