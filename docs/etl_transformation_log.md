# ETL transformation log

Populate **affected rows** and the run date from actual execution. The rules below are visible in the supplied SQL; counts are not included in the source scripts.

| Issue / field | Rule in current SQL | Rows affected | Reason / validation |
|---|---|---:|---|
| Whitespace in strings | `TRIM()` selected identity and attributes | Pending | Confirm with before/after counts |
| Blank optional values | `NULLIF(TRIM(value), '')` for selected attributes | Pending | Missingness should be profiled by field |
| Dates | `STR_TO_DATE(..., '%d/%m/%Y')` | Pending | Count invalid and blank values separately |
| Company number | Reject blank values and values with trimmed length >10 in production load | Pending | Inspect `10_anomaly_check.sql`; verify whether any values are valid |
| SIC text | Split at ` - `; trim code/description; load slots 1–3 | Pending | Slot 4 exists in staging but is not loaded |
| Mortgage counts | Cast to unsigned; `COALESCE(..., 0)` for missing counts | Pending | Verify zero is appropriate for missing source values |
| Duplicates / conflicts | `INSERT IGNORE` on production loads | Pending | Capture warnings and skipped rows; validate uniqueness and orphans |
| Previous names | Load only PreviousName_1 where name/date present and date parses | Pending | Slots 2–10 are not loaded; decide and document full handling |

## Reconciliation record

| Stage | Rows | Run date / evidence location |
|---|---:|---|
| Source file data rows | Pending | |
| Staging table | Pending | |
| Production company | Pending | |
| SIC lookup | Pending | |
| Company-SIC bridge | Pending | |
| Previous names | Pending | |
| Rejected overlength company numbers | Pending | |
| Duplicate / ignored rows | Pending | |
