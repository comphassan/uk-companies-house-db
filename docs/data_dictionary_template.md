# Data dictionary (complete before submission)

The entries below are a schema-level starting point from the DDL. Verify field definitions, allowed values and source meanings against the exact extract documentation and observed data. Add every field used by the final database and queries.

| Table | Field | Type | Key / nullability | Meaning / valid values | Source field | Cleaning / notes |
|---|---|---|---|---|---|---|
| company | company_number | VARCHAR(50) | PK, NOT NULL | Companies House identifier; validate length rule | CompanyNumber | Trimmed; ETL currently keeps nonblank values of length <=10 |
| company | company_name | VARCHAR(200) | NOT NULL | Registered company name | CompanyName | Trimmed; target length check pending |
| company | company_category | VARCHAR(100) | NOT NULL | Company type/category; document all observed values | CompanyCategory | Trimmed |
| company | company_status | VARCHAR(60) | NOT NULL | Status; document all observed values | CompanyStatus | Trimmed |
| company | incorporation_date | DATE | NULL | Incorporation date | IncorporationDate | Parsed from dd/mm/yyyy |
| company | dissolution_date | DATE | NULL | Dissolution date | DissolutionDate | Parsed from dd/mm/yyyy |
| company | reg_address_post_town | VARCHAR(80) | NULL | Registered-office post town | RegAddress.PostTown | Current register address; not necessarily operating location |
| company | conf_stmt_next_due_date | DATE | NULL | Next confirmation statement due date | ConfStmtNextDueDate | Parsed from dd/mm/yyyy |
| company | mortgages_num_charges | SMALLINT UNSIGNED | NOT NULL, default 0 | Count of registered mortgage/charge records | Mortgages.NumMortCharges | Missing values are defaulted to zero in ETL |
| company | mortgages_num_outstanding | SMALLINT UNSIGNED | NOT NULL, default 0 | Count of outstanding charges | Mortgages.NumMortOutstanding | Must not exceed total charges |
| sic_lookup | sic_code | VARCHAR(15) | PK, NOT NULL | SIC code | SICCode.SicText_1..3 | Extracted before ` - ` |
| sic_lookup | sic_description | VARCHAR(255) | NOT NULL | SIC description | SICCode.SicText_1..3 | Extracted after ` - ` |
| company_sic | company_number | VARCHAR(50) | PK part, FK | Parent company | CompanyNumber | Composite PK with sic_rank |
| company_sic | sic_rank | TINYINT UNSIGNED | PK part, CHECK 1–4 | Source SIC position | SIC slots 1..4 | ETL currently loads ranks 1–3 only |
| company_sic | sic_code | VARCHAR(15) | FK | SIC classification | SIC code text | Verify code exists in lookup |
| previous_names | company_number | VARCHAR(50) | PK part, FK | Parent company | CompanyNumber | Composite PK with change_date |
| previous_names | change_date | DATE | PK part, NOT NULL | Date of prior-name change | PreviousName_n.CONDATE | ETL currently loads slot 1 only |
| previous_names | previous_company_name | VARCHAR(200) | NOT NULL | Earlier registered name | PreviousName_n.CompanyName | ETL currently loads slot 1 only |

Add the remaining retained address, accounts, returns, mortgage, URI and confirmation-statement fields. Include source-code definitions, observed distinct values and missingness after profiling.
