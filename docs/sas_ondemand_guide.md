# SAS OnDemand Run Guide

## Upload layout

Recommended Files (Home) layout:

```text
Files (Home)
  Projects/
  References Codes/
  data/
  docs/
```

This makes project roots resolve as:

```sas
/home/&sysuserid/Projects/<project_name>
```

The code also supports uploading the full GitHub repository as:

```text
Files (Home)
  biostat-portfolio-sas/
    Projects/
    References Codes/
    data/
    docs/
```

## Project run pattern

Each project follows the same structure:

```text
Projects/<project_name>/
  00_data/
    00_derived/
  01_programs/
    00_setup.sas
    99_run_all.sas
  02_results/
  03_logs/
  04_interpretation/
```

Start by running `01_programs/00_setup.sas` to confirm the path notes in the SAS
log. Then run `01_programs/99_run_all.sas`.

## Output locations

- Permanent SAS datasets: `00_data/00_derived/`
- HTML, CSV, PDF, and figure outputs: `02_results/`
- Saved logs: `03_logs/`

## Coding rule

Do not hard-code local Mac paths such as `/Users/ido/...` in SAS programs.
Define paths in `00_setup.sas`, then use macro variables such as `&data_dir`,
`&derived_dir`, `&program_dir`, `&result_dir`, and `&log_dir`.
