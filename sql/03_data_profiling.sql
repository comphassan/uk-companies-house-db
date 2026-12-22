USE companies_house;

-- 1. Check exact row count and column count
SELECT COUNT(*) AS total_rows FROM company_data;

SELECT COUNT(*) AS total_columns 
FROM information_schema.COLUMNS 
WHERE TABLE_SCHEMA = 'companies_house' AND TABLE_NAME = 'company_data';

-- 2. Check sparsity (% empty) on candidate columns to drop vs. keep
SELECT 
    ROUND(SUM(`RegAddress.POBox` = '' OR `RegAddress.POBox` IS NULL) / COUNT(*) * 100, 1) AS pobox_empty_pct,
    ROUND(SUM(`RegAddress.CareOf` = '' OR `RegAddress.CareOf` IS NULL) / COUNT(*) * 100, 1) AS careof_empty_pct,
    ROUND(SUM(`PreviousName_2.CompanyName` = '' OR `PreviousName_2.CompanyName` IS NULL) / COUNT(*) * 100, 1) AS prevname2_empty_pct,
    ROUND(SUM(`LimitedPartnerships.NumGenPartners` = '' OR `LimitedPartnerships.NumGenPartners` IS NULL) / COUNT(*) * 100, 1) AS lp_empty_pct
FROM company_data;

-- 3. Check max string lengths to size VARCHAR columns properly
SELECT 
    MAX(LENGTH(TRIM(CompanyNumber))) AS max_num_len,
    MAX(LENGTH(TRIM(CompanyName))) AS max_name_len,
    MAX(LENGTH(TRIM(`RegAddress.PostCode`))) AS max_postcode_len
FROM company_data;

-- 4. Index CompanyNumber prefix so duplicate checks run in seconds
ALTER TABLE company_data ADD INDEX idx_compnum (CompanyNumber(20));

-- 5. Verify primary key uniqueness (0 rows = 100% unique)
SELECT TRIM(CompanyNumber) AS comp_num, COUNT(*) AS cnt
FROM company_data
GROUP BY TRIM(CompanyNumber)
HAVING COUNT(*) > 1
LIMIT 10;

-- 6. Check category distribution & date range boundaries
SELECT TRIM(CompanyStatus) AS status, COUNT(*) AS cnt
FROM company_data
GROUP BY TRIM(CompanyStatus)
ORDER BY cnt DESC;

SELECT 
    MIN(STR_TO_DATE(NULLIF(TRIM(IncorporationDate), ''), '%d/%m/%Y')) AS earliest_incorp,
    MAX(STR_TO_DATE(NULLIF(TRIM(IncorporationDate), ''), '%d/%m/%Y')) AS latest_incorp
FROM company_data;