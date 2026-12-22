USE companies_house;

-- Inspect the exact anomalous rows where CompanyNumber is > 10 characters
SELECT CompanyNumber, CompanyName, `RegAddress.PostCode`, CompanyStatus
FROM company_data
WHERE LENGTH(TRIM(CompanyNumber)) > 10
LIMIT 10;