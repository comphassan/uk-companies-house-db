USE companies_house_prod;

SET SESSION sql_mode = 'NO_ENGINE_SUBSTITUTION';
SET FOREIGN_KEY_CHECKS = 0;
SET UNIQUE_CHECKS = 0;

-- 1. Populate SIC Lookup Table
INSERT IGNORE INTO sic_lookup (sic_code, sic_description)
SELECT DISTINCT
    LEFT(TRIM(SUBSTRING_INDEX(sic_raw, ' - ', 1)), 15) AS sic_code,
    LEFT(TRIM(SUBSTRING(sic_raw, LOCATE(' - ', sic_raw) + 3)), 255) AS sic_description
FROM (
    SELECT `SICCode.SicText_1` AS sic_raw FROM companies_house.company_data WHERE `SICCode.SicText_1` LIKE '% - %'
    UNION ALL
    SELECT `SICCode.SicText_2` FROM companies_house.company_data WHERE `SICCode.SicText_2` LIKE '% - %'
    UNION ALL
    SELECT `SICCode.SicText_3` FROM companies_house.company_data WHERE `SICCode.SicText_3` LIKE '% - %'
) all_sics
WHERE TRIM(SUBSTRING_INDEX(sic_raw, ' - ', 1)) != '';

-- 2. Populate Main Company Table in 4 balanced batches
INSERT IGNORE INTO company (
    company_number, company_name, company_category, company_status,
    country_of_origin, dissolution_date, incorporation_date, uri,
    reg_address_line1, reg_address_line2, reg_address_post_town,
    reg_address_county, reg_address_country, reg_address_post_code,
    accounts_ref_day, accounts_ref_month, accounts_next_due_date,
    accounts_last_made_up_date, accounts_category,
    returns_next_due_date, returns_last_made_up_date,
    mortgages_num_charges, mortgages_num_outstanding,
    mortgages_num_part_satisfied, mortgages_num_satisfied,
    conf_stmt_next_due_date, conf_stmt_last_made_up_date
)
SELECT
    LEFT(TRIM(CompanyNumber), 50), LEFT(TRIM(CompanyName), 200), LEFT(TRIM(CompanyCategory), 100), LEFT(TRIM(CompanyStatus), 60),
    LEFT(NULLIF(TRIM(CountryOfOrigin), ''), 60), STR_TO_DATE(NULLIF(TRIM(DissolutionDate), ''), '%d/%m/%Y'),
    STR_TO_DATE(NULLIF(TRIM(IncorporationDate), ''), '%d/%m/%Y'), LEFT(NULLIF(TRIM(URI), ''), 150),
    LEFT(NULLIF(TRIM(`RegAddress.AddressLine1`), ''), 200), LEFT(NULLIF(TRIM(`RegAddress.AddressLine2`), ''), 200),
    LEFT(NULLIF(TRIM(`RegAddress.PostTown`), ''), 80), LEFT(NULLIF(TRIM(`RegAddress.County`), ''), 80),
    LEFT(NULLIF(TRIM(`RegAddress.Country`), ''), 60), LEFT(NULLIF(TRIM(`RegAddress.PostCode`), ''), 30),
    CAST(NULLIF(TRIM(`Accounts.AccountRefDay`), '') AS UNSIGNED), CAST(NULLIF(TRIM(`Accounts.AccountRefMonth`), '') AS UNSIGNED),
    STR_TO_DATE(NULLIF(TRIM(`Accounts.NextDueDate`), ''), '%d/%m/%Y'), STR_TO_DATE(NULLIF(TRIM(`Accounts.LastMadeUpDate`), ''), '%d/%m/%Y'),
    LEFT(NULLIF(TRIM(`Accounts.AccountCategory`), ''), 60), STR_TO_DATE(NULLIF(TRIM(`Returns.NextDueDate`), ''), '%d/%m/%Y'),
    STR_TO_DATE(NULLIF(TRIM(`Returns.LastMadeUpDate`), ''), '%d/%m/%Y'),
    COALESCE(CAST(NULLIF(TRIM(`Mortgages.NumMortCharges`), '') AS UNSIGNED), 0),
    COALESCE(CAST(NULLIF(TRIM(`Mortgages.NumMortOutstanding`), '') AS UNSIGNED), 0),
    COALESCE(CAST(NULLIF(TRIM(`Mortgages.NumMortPartSatisfied`), '') AS UNSIGNED), 0),
    COALESCE(CAST(NULLIF(TRIM(`Mortgages.NumMortSatisfied`), '') AS UNSIGNED), 0),
    STR_TO_DATE(NULLIF(TRIM(ConfStmtNextDueDate), ''), '%d/%m/%Y'), STR_TO_DATE(NULLIF(TRIM(ConfStmtLastMadeUpDate), ''), '%d/%m/%Y')
FROM companies_house.company_data
WHERE TRIM(CompanyNumber) != '' AND LENGTH(TRIM(CompanyNumber)) <= 10;

-- 3. Populate Company_SIC Bridge Table
INSERT IGNORE INTO company_sic (company_number, sic_rank, sic_code)
SELECT LEFT(TRIM(CompanyNumber), 50), 1, LEFT(TRIM(SUBSTRING_INDEX(`SICCode.SicText_1`, ' - ', 1)), 15)
FROM companies_house.company_data WHERE `SICCode.SicText_1` LIKE '% - %' AND LENGTH(TRIM(CompanyNumber)) <= 10
UNION ALL
SELECT LEFT(TRIM(CompanyNumber), 50), 2, LEFT(TRIM(SUBSTRING_INDEX(`SICCode.SicText_2`, ' - ', 1)), 15)
FROM companies_house.company_data WHERE `SICCode.SicText_2` LIKE '% - %' AND LENGTH(TRIM(CompanyNumber)) <= 10
UNION ALL
SELECT LEFT(TRIM(CompanyNumber), 50), 3, LEFT(TRIM(SUBSTRING_INDEX(`SICCode.SicText_3`, ' - ', 1)), 15)
FROM companies_house.company_data WHERE `SICCode.SicText_3` LIKE '% - %' AND LENGTH(TRIM(CompanyNumber)) <= 10;

-- 4. Populate Previous Names Child Table
INSERT IGNORE INTO previous_names (company_number, change_date, previous_company_name)
SELECT
    LEFT(TRIM(CompanyNumber), 50),
    STR_TO_DATE(TRIM(`PreviousName_1.CONDATE`), '%d/%m/%Y'),
    LEFT(TRIM(`PreviousName_1.CompanyName`), 200)
FROM companies_house.company_data
WHERE TRIM(`PreviousName_1.CONDATE`) != ''
  AND TRIM(`PreviousName_1.CompanyName`) != ''
  AND STR_TO_DATE(TRIM(`PreviousName_1.CONDATE`), '%d/%m/%Y') IS NOT NULL
  AND LENGTH(TRIM(CompanyNumber)) <= 10;

SET FOREIGN_KEY_CHECKS = 1;
SET UNIQUE_CHECKS = 1;

-- Print final counts to terminal
SELECT 
    (SELECT COUNT(*) FROM company) AS clean_companies,
    (SELECT COUNT(*) FROM sic_lookup) AS sic_codes,
    (SELECT COUNT(*) FROM company_sic) AS company_sic_links,
    (SELECT COUNT(*) FROM previous_names) AS prev_names;
