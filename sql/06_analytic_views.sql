USE companies_house_prod;

-- Chart 1: Company Operational Status Distribution
CREATE OR REPLACE VIEW vw_chart1_status_dist AS
SELECT 
    company_status, 
    COUNT(*) AS company_count
FROM company
GROUP BY company_status
ORDER BY company_count DESC;

-- Chart 2: Annual New Company Incorporations (2000 - Present)
CREATE OR REPLACE VIEW vw_chart2_incorporations_by_year AS
SELECT 
    YEAR(incorporation_date) AS incorp_year, 
    COUNT(*) AS new_companies
FROM company
WHERE incorporation_date BETWEEN '2000-01-01' AND CURDATE()
GROUP BY YEAR(incorporation_date)
ORDER BY incorp_year;

-- Chart 3: Top 15 Active UK Industry Sectors (Primary SIC Code)
CREATE OR REPLACE VIEW vw_chart3_top_sic_sectors AS
SELECT 
    s.sic_code, 
    s.sic_description, 
    COUNT(*) AS active_companies
FROM company_sic cs
JOIN company c ON cs.company_number = c.company_number
JOIN sic_lookup s ON cs.sic_code = s.sic_code
WHERE c.company_status = 'Active' 
  AND cs.sic_rank = 1
GROUP BY s.sic_code, s.sic_description
ORDER BY active_companies DESC
LIMIT 15;

-- Chart 4: Top 15 UK Towns/Cities by Active Companies
CREATE OR REPLACE VIEW vw_chart4_top_towns AS
SELECT 
    reg_address_post_town AS post_town, 
    COUNT(*) AS active_companies
FROM company
WHERE company_status = 'Active' 
  AND reg_address_post_town IS NOT NULL
GROUP BY reg_address_post_town
ORDER BY active_companies DESC
LIMIT 15;

-- Chart 5: Overdue Confirmation Statement Rate by Company Category
CREATE OR REPLACE VIEW vw_chart5_overdue_compliance AS
SELECT 
    company_category,
    COUNT(*) AS total_active,
    SUM(CASE WHEN conf_stmt_next_due_date < CURDATE() THEN 1 ELSE 0 END) AS overdue_count,
    ROUND(SUM(CASE WHEN conf_stmt_next_due_date < CURDATE() THEN 1 ELSE 0 END) / COUNT(*) * 100, 2) AS overdue_pct
FROM company
WHERE company_status = 'Active'
GROUP BY company_category
HAVING COUNT(*) > 1000
ORDER BY overdue_pct DESC;

-- Chart 6: Annual Accounts Filing Category Breakdown (Active Companies)
CREATE OR REPLACE VIEW vw_chart6_account_categories AS
SELECT 
    COALESCE(company.accounts_category, 'UNSPECIFIED') AS accounts_category,
    COUNT(*) AS total_companies
FROM company
WHERE company_status = 'Active'
GROUP BY COALESCE(company.accounts_category, 'UNSPECIFIED')
ORDER BY total_companies DESC;

-- Chart 7: Top 10 Sectors by Total Outstanding Mortgage Charges
CREATE OR REPLACE VIEW vw_chart7_mortgage_exposure AS
SELECT 
    s.sic_description,
    SUM(c.mortgages_num_outstanding) AS total_outstanding_mortgages,
    ROUND(AVG(c.mortgages_num_outstanding), 2) AS avg_outstanding_per_company
FROM company c
JOIN company_sic cs ON c.company_number = cs.company_number AND cs.sic_rank = 1
JOIN sic_lookup s ON cs.sic_code = s.sic_code
WHERE c.company_status = 'Active' 
  AND c.mortgages_num_charges > 0
GROUP BY s.sic_description
ORDER BY total_outstanding_mortgages DESC
LIMIT 10;

-- Chart 8: Company Age Cohort vs. Active Mortgage Debt Rate
CREATE OR REPLACE VIEW vw_chart8_age_vs_mortgages AS
SELECT 
    CASE 
        WHEN TIMESTAMPDIFF(YEAR, incorporation_date, CURDATE()) < 2 THEN '0-1 Years'
        WHEN TIMESTAMPDIFF(YEAR, incorporation_date, CURDATE()) BETWEEN 2 AND 5 THEN '2-5 Years'
        WHEN TIMESTAMPDIFF(YEAR, incorporation_date, CURDATE()) BETWEEN 6 AND 10 THEN '6-10 Years'
        WHEN TIMESTAMPDIFF(YEAR, incorporation_date, CURDATE()) BETWEEN 11 AND 20 THEN '11-20 Years'
        ELSE '20+ Years'
    END AS age_cohort,
    COUNT(*) AS total_active,
    SUM(CASE WHEN mortgages_num_outstanding > 0 THEN 1 ELSE 0 END) AS companies_with_debt,
    ROUND(SUM(CASE WHEN mortgages_num_outstanding > 0 THEN 1 ELSE 0 END) / COUNT(*) * 100, 2) AS pct_with_debt
FROM company
WHERE company_status = 'Active' 
  AND incorporation_date IS NOT NULL
GROUP BY age_cohort
ORDER BY MIN(incorporation_date) DESC;