# 06.Survival analysis

Use these templates for time-to-event endpoints.

## Core variable convention

- `time`: follow-up time.
- `status`: event indicator. Use `1=event`, `0=censored` for standard survival.
- `event_code`: competing-risk status. Commonly `0=censored`, `1=event of interest`, `2=competing event`.
- `treatment`, `age`, `sex`, `baseline`: example covariates to replace.

## Files

- `00_survival_data_template.sas`: derive time, status, and event labels.
- `01_kaplan_meier_lifetest.sas`: Kaplan-Meier curves and log-rank tests.
- `02_cox_phreg_template.sas`: Cox proportional hazards model and PH checks.
- `03_parametric_lifereg_template.sas`: Weibull/lognormal/exponential AFT models.
- `04_discrete_time_logistic_survival.sas`: person-period data and pooled logistic survival models.
- `05_competing_risks_template.sas`: cumulative incidence, cause-specific Cox, Fine-Gray skeleton.

