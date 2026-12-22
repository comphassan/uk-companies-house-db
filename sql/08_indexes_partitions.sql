USE companies_house_prod;

-- 1. Check your 4 final production row counts (save these numbers for your report!)
SELECT 
    (SELECT COUNT(*) FROM company) AS clean_companies,
    (SELECT COUNT(*) FROM sic_lookup) AS sic_codes,
    (SELECT COUNT(*) FROM company_sic) AS company_sic_links,
    (SELECT COUNT(*) FROM previous_names) AS prev_names;

-- 2. BEFORE INDEXES: Run EXPLAIN ANALYZE on Query 1 (Copy output as "Before Query 1")
EXPLAIN ANALYZE
SELECT reg_address_post_town, COUNT(*) AS new_active_firms
FROM company
WHERE company_status = 'Active'
  AND incorporation_date >= '2020-01-01'
GROUP BY reg_address_post_town
ORDER BY new_active_firms DESC
LIMIT 10;

-- 3. BEFORE INDEXES: Run EXPLAIN ANALYZE on Query 2 (Copy output as "Before Query 2")
EXPLAIN ANALYZE
SELECT company_number, company_name, conf_stmt_next_due_date
FROM company
WHERE company_status = 'Active'
  AND conf_stmt_next_due_date < '2026-01-01'
LIMIT 100;

USE companies_house_prod;

-- Apply the 4 Composite Indexes + Partitioned Table
-- CREATE INDEX idx_status_incorp ON company (company_status, incorporation_date);
-- CREATE INDEX idx_geo_town ON company (reg_address_country, reg_address_post_town);
-- CREATE INDEX idx_compliance_due ON company (company_status, conf_stmt_next_due_date, accounts_next_due_date);
-- CREATE INDEX idx_company_sic_code ON company_sic (sic_code);

CREATE TABLE IF NOT EXISTS company_compliance_partitioned (
    company_number VARCHAR(50) NOT NULL,
    company_status VARCHAR(60) NOT NULL,
    incorp_year INT NOT NULL,
    conf_stmt_next_due_date DATE NULL,
    mortgages_num_outstanding SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    PRIMARY KEY (company_number, incorp_year)
) ENGINE=InnoDB
PARTITION BY RANGE (incorp_year) (
    PARTITION p_pre_2000 VALUES LESS THAN (2000),
    PARTITION p_2000_2009 VALUES LESS THAN (2010),
    PARTITION p_2010_2019 VALUES LESS THAN (2020),
    PARTITION p_2020_plus VALUES LESS THAN MAXVALUE
);

-- AFTER INDEXES: Re-run Query 1 (Compare against 92,073 ms!)
EXPLAIN ANALYZE
SELECT reg_address_post_town, COUNT(*) AS new_active_firms
FROM company
WHERE company_status = 'Active'
  AND incorporation_date >= '2020-01-01'
GROUP BY reg_address_post_town
ORDER BY new_active_firms DESC
LIMIT 10;

-- AFTER INDEXES: Run Query 2 (Uses idx_compliance_due directly!)
EXPLAIN ANALYZE
SELECT company_number, company_name, conf_stmt_next_due_date
FROM company
WHERE company_status = 'Active'
  AND conf_stmt_next_due_date < '2026-01-01'
ORDER BY conf_stmt_next_due_date ASC
LIMIT 100;