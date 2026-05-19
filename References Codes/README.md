# SAS Reference Codes for Biostatistics

This folder is a practical SAS reference library for future biostatistics projects.
The code is organized by analysis task, not by textbook chapter, so you can start
from the folder that matches the problem in front of you.

## Folder map

| Folder | Use when you need |
|---|---|
| `00.Project setup` | project options, librefs, output paths, basic safety checks |
| `01.Data handling` | import, export, cleaning, date handling, formats, joins, append, transpose |
| `02.Descriptive analysis` | PROC CONTENTS, MEANS, UNIVARIATE, FREQ, baseline tables |
| `03.Statistical tests` | t tests, chi-square/Fisher tests, correlation, nonparametric tests, ANOVA |
| `04.Regression models` | linear regression, ANCOVA, model diagnostics |
| `05.Generalized Linear Model` | logistic, Poisson, negative binomial, GEE-style GLM/GENMOD |
| `06.Survival analysis` | Kaplan-Meier, log-rank, Cox PH, parametric survival, discrete-time survival, competing risks |
| `07.Longitudinal analysis` | repeated measures, mixed models, binary longitudinal outcomes |
| `08.Missing data` | missingness profiling, multiple imputation, MIANALYZE |
| `09.Sample Size Calculation` | PROC POWER templates and simulation-based power |
| `10.Visualization and ODS Reporting` | SGPLOT, ODS Excel/PDF, exporting analysis tables |
| `11.Macro utilities` | reusable project macros |

## How to use

1. Copy the relevant `.sas` template into your project `01_programs/` folder.
2. Replace the placeholder dataset names such as `analysis`, `adsl`, `labs`, or `surv`.
3. Replace placeholder variables such as `treatment`, `age`, `sex`, `baseline`, `outcome`, `time`, and `status`.
4. Run the setup section first, then run analysis sections one at a time.
5. Save final outputs into your project-specific `02_results/` and `04_interpretation/` folders.

## SAS OnDemand setup

Runnable `project_example_*.sas` files use
`00.Project setup/01_portfolio_common_setup.sas`. In SAS OnDemand, upload
`References Codes/` and `data/` under Files (Home). The shared setup resolves:

```sas
/home/&sysuserid/References Codes
/home/&sysuserid/data
```

It also supports the fallback layout
`/home/&sysuserid/biostat-portfolio-sas/...` if the full GitHub repository
folder is uploaded as a single folder.

## Source notes

These templates were organized from the SAS notes and code blocks in the Obsidian
vault folder:

`/Users/ido/Documents/GitHub/Obsidian/🟠📊Stat(통계학)_SAS`

Key source areas used:

- `The Little SAS Book(5th) (2012)`: data input, DATA step, sorting, summarizing, ODS, macros, basic statistics.
- `Exercises and Projects for The Little SAS Book (2020)`: practice-oriented data handling and reporting examples.
- `SAS Certified Specialist Prep Guide - Base Programming Using SAS (2019)`: Base SAS workflows, formats, dates, reports, descriptive statistics.
- `Survival Analysis Using SAS - A Practical Guide (2010)`: LIFETEST, LIFEREG, PHREG, discrete survival, competing risks concepts.
- `SAS Macro Programming Made Easy (2006)`: macro variables, macro programs, debugging and reusable utility patterns.

The files here are project templates adapted for reuse; they are not intended to
be a verbatim replacement for the textbook examples.

## Project-style examples

Files named `project_example_*.sas` were moved here from the old generic
`Projects/<analysis_area>/01_programs/` folders. They use the shared synthetic data
under `data/` and are kept as runnable examples, while `Projects/` is reserved
for complete portfolio case-study folders.
