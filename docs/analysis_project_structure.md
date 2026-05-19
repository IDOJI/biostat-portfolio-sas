# SAS Analysis Project Structure

## Recommended pattern ✅

For portfolio work, each real project should be readable as a self-contained module:

```text
Projects/
  chrp_survival_analysis/
    00_data/
      private/        local-only raw or restricted input, ignored by Git
      00_derived/     analysis-ready exports or generated SAS datasets
    01_programs/      reproducible R/SAS programs
    02_results/       portfolio-ready tables, figures, HTML, CSV outputs
    03_logs/          run logs
    04_interpretation/ written notes for PPT and interview discussion
```

This keeps each portfolio case study self-contained while the numbered prefixes make the workflow order clear in Finder, GitHub, SAS OnDemand, and Codex.

Reusable SAS snippets and synthetic-data demonstrations belong in `References Codes/`, not in `Projects/`. Start from a reference template, then copy the adapted program into a project-specific `01_programs/` folder when it becomes a real portfolio case study.

## SAS OnDemand path convention

Project setup files assume SAS OnDemand's Files (Home) area:

```sas
/home/&sysuserid/Projects/<project_name>
```

The code also falls back to this layout when the full GitHub repository folder
is uploaded under Files (Home):

```sas
/home/&sysuserid/biostat-portfolio-sas/Projects/<project_name>
```

Keep all project-specific paths in `00_setup.sas`; analysis files should use
`&data_dir`, `&derived_dir`, `&program_dir`, `&result_dir`, and `&log_dir`.

## SAS-specific rationale

- Use a shared setup file for stable root paths and options.
- Use `LIBNAME` for durable SAS libraries and `FILENAME` or `PROC IMPORT` for external CSV inputs.
- Use ODS destinations to write reviewable HTML/PDF/RTF outputs into the module `02_results/` folder.
- Use `PROC PRINTTO` when a run needs a saved log file for QC.
- Keep private clinical source data outside Git; commit only synthetic data, metadata, code, and portfolio-ready non-identifying outputs.

## References

- [SAS Step-by-Step Programming with Base SAS](https://go.documentation.sas.com/api/collections/pgmmvacdc/9.4/docsets/basess/content/basess.pdf?locale=en) describes `FILENAME` and `LIBNAME` statements as session-level references to external files and SAS libraries.
- [SAS Output Delivery System documentation](https://documentation.sas.com/api/docsets/odsproc/v_004/content/odsproc.pdf?locale=en) describes using ODS destinations such as HTML, PDF, and RTF to generate procedure output files.
- [SAS/STAT PROC LIFETEST examples](https://documentation.sas.com/doc/en/statug/latest/statug_lifetest_examples.htm) and [PROC PHREG documentation](https://documentation.sas.com/api/docsets/statug/v_040/content/phreg.pdf?locale=en) support the Kaplan-Meier/log-rank/Cox workflow used in the survival modules.
