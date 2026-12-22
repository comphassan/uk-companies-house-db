USE companies_house;

-- Enable local file loading on the server
SET GLOBAL local_infile = 1;

-- Load the CSV (skips the header row with IGNORE 1 ROWS)
LOAD DATA LOCAL INFILE 'D:/companies.csv'
INTO TABLE company_data
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- Verify exact row count loaded
SELECT COUNT(*) AS total_staging_rows FROM company_data;