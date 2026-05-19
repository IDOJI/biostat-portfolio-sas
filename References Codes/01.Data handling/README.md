# 01.Data handling

Start here when raw data need to become analysis-ready SAS datasets.

## Files

- `01_import_and_export.sas`: CSV/XLSX import, raw text import, PROC EXPORT.
- `02_clean_transform_dates_formats.sas`: character/numeric conversion, dates, labels, formats, missing values.
- `03_sort_merge_append_transpose.sas`: SORT, MERGE, APPEND, SQL join, TRANSPOSE, duplicate checks.

## Typical workflow

1. Import raw files.
2. Standardize IDs, dates, treatment groups, and missing codes.
3. Sort by merge keys.
4. Merge subject-level and record-level datasets.
5. Export clean checks for review.

