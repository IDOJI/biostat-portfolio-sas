# Biostat Portfolio SAS

SAS programs, outputs, and interpretation notes for a biostatistics portfolio.

## Purpose

This repository collects reproducible SAS analysis modules for biostatistics, including:

- SAS program files
- Exported analysis results
- Tables and figures
- Interpretation notes
- Supporting data documentation

## Repository Structure

```text
Projects/        Self-contained portfolio case-study projects
  <project>/     Each project keeps numbered data, programs, results, logs, and interpretation together
References Codes/ Reusable SAS reference templates and synthetic-data examples
data/            Shared synthetic datasets and data documentation
docs/            Supporting documentation and analysis catalog
```

Each analysis module follows this pattern:

```text
Projects/<project_name>/
  00_data/          Project-specific data, manifests, and generated analysis data
    00_derived/     Permanent SAS datasets and derived outputs
  01_programs/      Reproducible R/SAS programs
  02_results/       Output tables, figures, HTML, and exported results
  03_logs/          Saved SAS logs
  04_interpretation/ Written interpretation and portfolio notes
```

## Analysis Areas

Reusable code templates live under `References Codes/`; complete case-study analyses live under `Projects/`.

- Data handling and analysis-ready dataset creation
- Descriptive baseline tables
- Linear and logistic regression
- Classification and ROC assessment
- Kaplan-Meier and Cox survival analysis
- Sample size and power calculation
- Longitudinal repeated-measures models
- Missing data profiling and multiple imputation
- CHR-P survival analysis translated from an active research project
- Psychosis MRI case-study projects

## Suggested Workflow

1. Start from a matching template under `References Codes/`.
2. Create or open one folder under `Projects/`.
3. Save generated outputs under that module's `02_results/` folder.
4. Write interpretation notes under that module's `04_interpretation/` folder.
5. Document datasets, variables, and assumptions under module `00_data/`, shared root `data/`, or `docs/`.

## SAS OnDemand Execution

The SAS programs are written for SAS OnDemand paths. Upload the repository
contents so that Files (Home) contains `Projects/`, `References Codes/`, and
`data/`. The setup files also support uploading the full `biostat-portfolio-sas`
folder under Files (Home).

Project programs resolve paths from:

```sas
/home/&sysuserid/Projects/<project_name>
```

Run a project from its `01_programs/99_run_all.sas` file. Generated SAS datasets
go to `00_data/00_derived`, exported results go to `02_results`, and saved logs
go to `03_logs`.

See `docs/sas_ondemand_guide.md` for the detailed run pattern.

## Notes

Avoid committing private, identifiable, or restricted clinical data. Use synthetic data or public datasets when possible.
