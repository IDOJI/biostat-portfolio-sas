# Sample Size Computation

## Purpose

This small portfolio project is a shallow tour of how sample size planning changes
when the endpoint, study design, primary hypothesis, and planned statistical
analysis change.

The main point is not to memorize one formula. The point is to see that sample
size is usually driven by the primary objective and the primary analysis method.

## Project Structure

```text
sample-size computation/
  01_programs/
    00_setup.sas
    01_sample_size_overview.sas
    99_run_all.sas
  02_results/
  03_logs/
  04_interpretation/
    01_sample_size_quick_map.md
```

## What the SAS Program Covers

| Setting | SAS statement or calculation | Main planning inputs |
|---|---|---|
| Independent two-sample continuous endpoint | `PROC POWER` `TWOSAMPLEMEANS` | Mean difference, SD, alpha, power |
| Paired pre/post continuous endpoint | `PROC POWER` `PAIREDMEANS` | Mean difference, paired correlation, within-pair variability |
| Two independent binary proportions | `PROC POWER` `TWOSAMPLEFREQ` | Control rate, treatment rate, alpha, power |
| Time-to-event endpoint | `PROC POWER` `TWOSAMPLESURVIVAL` | Hazard ratio, baseline hazard or survival, accrual, follow-up |
| Baseline-adjusted continuous endpoint | Approximate residual-SD version of `TWOSAMPLEMEANS` | Mean difference, residual SD, baseline-outcome correlation |
| Non-inferiority mean comparison | `PROC POWER` `TWOSAMPLEMEANS` with `NULLDIFF=` and one-sided test | Margin, expected difference, SD, alpha, power |
| Cluster randomized design | Design-effect inflation after an individual-level calculation | Cluster size, ICC, dropout |

## Run Order

Run this file in SAS OnDemand or another SAS environment:

```sas
%include "/home/&sysuserid/Projects/sample-size computation/01_programs/99_run_all.sas";
```

If the whole GitHub repository was uploaded under `Files (Home)`, use:

```sas
%include "/home/&sysuserid/biostat-portfolio-sas/Projects/sample-size computation/01_programs/99_run_all.sas";
```

The main HTML output is written to `02_results/01_sample_size_overview.html`.

## Notes

- Inputs are illustrative only and should be replaced with protocol-specific
  clinical assumptions, pilot estimates, or literature-based estimates.
- For most real protocols, the sample size is calculated for one primary
  analysis. Secondary analyses are often checked separately or described as
  exploratory.
- ANCOVA and regression planning can be done with model-based tools or
  simulation. This project keeps the idea shallow by showing how baseline
  adjustment reduces the residual SD used for planning.
- Cluster randomized trials need inflation for within-cluster similarity through
  the design effect, not just a standard individual-level formula.
