# UK Companies House Relational Data Platform

Advanced Database Management Systems semester project (Complex Computing Problem). This repository contains the SQL workflow and project communication artifacts for transforming a Companies House bulk company register extract into a relational MySQL database and stakeholder-oriented analytical views.

> **Evidence status:** SQL definitions are included, but this repository does not include the raw dataset or execution outputs. Fill in profiling results, row-count reconciliation, query outputs, chart findings, measured performance and concurrency evidence after running the project. Do not treat the SQL definitions or the commented `92,073 ms` reference as verified results.

## Dataset and scope

The project brief assigns UK Companies House bulk data. The brief lists the official download page as [Companies House bulk data](https://download.companieshouse.gov.uk/en_output.html). Record the exact file/version, download date, licence or reuse terms, file size and checksum used by your group. The current load script assumes a CSV at `D:/companies.csv`; edit that path for your environment.

The staging table mirrors 52 CSV fields as text. Production DDL defines four main relations: `company`, `sic_lookup`, `company_sic` and `previous_names`. The analytic SQL defines eight views. Three business questions address filing compliance, regional register activity and outstanding mortgage charge counts.

## Repository layout

```text
sql/          Numbered MySQL scripts
docs/         Data dictionary and evidence templates
deliverables/ Report and presentation
```

## Requirements

- MySQL or MariaDB with a version that supports the features used by the scripts. Record the exact server product and version in your submission.
- Permission to create the `companies_house` and `companies_house_prod` databases.
- `LOAD DATA LOCAL INFILE` enabled in the client and server for the staging load. Follow your lab or course instructions for this setting.
- The assigned Companies House extract, stored locally. Keep the raw data outside Git; it is excluded by `.gitignore`.

## Run order

Run these against a disposable project database and save the outputs for the report:

1. `sql/01_staging_ddl.sql` — creates the raw staging table. **It drops an existing `company_data` table.**
2. `sql/02_staging_load.sql` — bulk loads the CSV. Update the local file path first.
3. `sql/03_data_profiling.sql` — captures initial counts, selected missingness, lengths, duplicate IDs, status distribution and date bounds.
4. `sql/04_production_ddl.sql` — creates the production schema and constraints.
5. `sql/05_etl_transform_load.sql` — transforms and loads production tables; ends with row counts.
6. `sql/06_analytic_views.sql` — creates eight analytic views.
7. `sql/07_triggers_procedures.sql` — creates the status audit trigger and overdue-by-town procedure; includes a sample call.
8. `sql/08_indexes_partitions.sql` — creates the partitioned table and contains benchmark statements. Four index statements are currently commented out; enable selected indexes deliberately and capture plans before and after.
9. `sql/09_business_queries.sql` — runs the three stakeholder queries.

Optional review scripts:

- `sql/09_business_queries_alternative.sql` preserves the alternate query formulation from the supplied `09.sql` contents reviewed for this project. The original `09.sql` was not present in the source folder when this bundle was assembled, so this copy was reconstructed from the reviewed SQL. Compare it with `09_business_queries.sql`; use and document one canonical version in the final submission.
- `sql/10_anomaly_check.sql` selects examples of company numbers longer than ten characters from staging. Record the full affected count before deciding how to handle them.

The scripts use `CURDATE()`, so record an as-of date when capturing results. Review the scripts before execution and confirm database names, file paths and permissions.

## Current implementation notes

- The production ETL filters company numbers to nonblank values of at most 10 characters.
- SIC source slots 1–3 are loaded into `company_sic`; staging includes slot 4, but the ETL does not currently load it.
- The production ETL loads only `PreviousName_1`; staging includes ten previous-name pairs.
- The four `CREATE INDEX` statements in `08_indexes_partitions.sql` are commented out.
- The partitioned compliance table is created but is not populated by the supplied scripts.
- No two-session concurrency demonstration is included yet.
- The business queries count mortgage charges, not monetary debt balances.

## Evidence to add before submission

Use the templates in `docs/` to record dataset provenance, full field meanings, affected-row counts, raw/staging/final reconciliation, query outputs, chart findings, performance plans and concurrency observations. The CCP brief also asks for at least ten non-trivial SQL queries using the specified techniques and at least eight charts, including a data-quality chart. The supplied SQL does not yet demonstrate every one of those requirements.

## Academic and data use

Review and understand every query before presenting or submitting it. Preserve the dataset's terms and licence, cite its exact version and download date, and avoid committing raw company data or unnecessary personal-address extracts. Follow the course's rules for disclosing assistance and team contributions.

## Team details

Fill in group number, member names, student IDs, repository contributions, database version and plotting tool in the final project materials. Do not commit credentials or personal access tokens.
