# Biostat Portfolio SAS Projects

This folder contains complete portfolio case-study projects. Each project is meant
to show an end-to-end analysis workflow: data preparation, SAS programming,
statistical modeling, output generation, and interpretation notes.

Reusable snippets and generic examples live in `../References Codes/`; the folders
here are project-level analyses.

## Standard Project Folder Layout

New projects should use numbered folder prefixes so the analysis order is clear
in Finder, GitHub, SAS OnDemand, and Codex:

```text
project_name/
  00_data/
    00_derived/
  01_programs/
  02_results/
  03_logs/
  04_interpretation/
```

Folder roles:

- `00_data`: synthetic or transformed input data, manifests, and data-generation code
- `00_data/00_derived`: permanent SAS datasets and ODS output tables
- `01_programs`: R/SAS programs, numbered in execution order
- `02_results`: exported tables, figures, HTML/PDF/RTF, and TLF outputs
- `03_logs`: SAS logs and execution notes
- `04_interpretation`: slide-ready interpretation notes and portfolio talking points

## Project Overview

| Project | What it represents | Main analysis focus | Best starting point |
|---|---|---|---|
| `chrp_survival_analysis` | CHR-P transition-to-psychosis survival analysis translated into SAS | ADTTE-style dataset derivation, Kaplan-Meier, log-rank test, Cox proportional hazards model | `chrp_survival_analysis/README.md` |
| `psychosis_brain_volume_analysis` | Unified synthetic psychosis MRI cohort comparing clinical groups with healthy controls | Baseline summaries, sample size, adjusted group comparisons, medication effects, interactions, MMRM trajectory analysis, GEE safety model, survival, propensity score matching, missing data, TLF/QC | `psychosis_brain_volume_analysis/README.md` |
| `psychosis_spectrum_classification` | Synthetic MRI-based psychosis spectrum classification workflow | Train/validation split, feature engineering, logistic classifiers, generalized logit, discriminant benchmark, ROC/confusion reporting | `psychosis_spectrum_classification/README.md` |

## Quick Selection Guide

- Use `chrp_survival_analysis` when you want a survival-analysis portfolio example close to an active research workflow.
- Use `psychosis_brain_volume_analysis` when you want the broadest end-to-end clinical/statistical programming showcase, including the formerly separate longitudinal repeated-measures MRI example.
- Use `psychosis_spectrum_classification` when you want a supervised-learning style SAS example for classifying psychosis spectrum status.

## Current Project Roles

### `chrp_survival_analysis`

Purpose: build a SAS version of a CHR-P survival workflow where transition to
psychosis is the event and censored/remission-coded observations are handled in
an ADTTE-like time-to-event structure.

Key outputs:

- Subject disposition
- Kaplan-Meier estimates
- Log-rank comparison
- Cox hazard ratios
- Slide-ready interpretation notes

### `psychosis_brain_volume_analysis`

Purpose: demonstrate a larger SAS portfolio workflow using synthetic psychosis
MRI data with subject-level, MRI, event, adverse event, longitudinal trajectory,
and randomization-style appendix datasets.

Key outputs:

- Baseline Table 1
- Sample size calculation for hippocampal volume comparison
- Adjusted group comparison models
- Medication exposure and interaction analyses
- MMRM `GROUP*VISIT`, time-trend, and visit-level GEE safety models
- Survival, propensity score, missing data, safety, TLF, and QC outputs

### `psychosis_spectrum_classification`

Purpose: demonstrate a SAS classification workflow using synthetic psychosis
MRI data, with a primary binary psychosis-spectrum classifier and secondary
clinical-group/subtype classification models.

Key outputs:

- Stratified train/validation split
- Baseline and longitudinal MRI feature engineering
- Binary logistic classifier ROC and confusion-matrix summaries
- Stepwise logistic feature-selection example
- Generalized logit 3-class classifier
- Patient-only FEP versus Chronic classifier
- Linear discriminant benchmark

## How To Use This Folder

1. Open the project README first.
2. Review the data manifest or data README.
3. Run the project-level `99_run_all.sas` when available.
4. Review outputs under the project `02_results` folder.
5. Use `04_interpretation` for slide or interview-ready summaries.

## SAS OnDemand Notes

In SAS OnDemand, upload this folder under Files (Home) so project paths look like:

```text
/home/&sysuserid/Projects/<project_name>
```

Each project `00_setup.sas` defines `data_dir`, `derived_dir`, `program_dir`,
`result_dir`, and `log_dir`. Other SAS files use those macro variables, so avoid
hard-coding local Mac paths inside analysis programs.
