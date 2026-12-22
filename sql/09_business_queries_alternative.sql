USE companies_house_prod;

-- Alternate form of the three stakeholder queries from the supplied 09.sql.
-- Kept separate so the project can select and document one canonical version.

-- Business question 1: compliance and regulatory monitoring
SELECT
    company_category,
    COUNT(*) AS active_companies,
    SUM(CASE WHEN conf_stmt_next_due_date < CURDATE() THEN 1 ELSE 0 END) AS overdue_conf_stmt,
    SUM(CASE WHEN accounts_next_due_date < CURDATE() THEN 1 ELSE 0 END) AS overdue_accounts,
    ROUND(SUM(CASE WHEN conf_stmt_next_due_date < CURDATE() THEN 1 ELSE 0 END) / COUNT(*) * 100, 2) AS overdue_conf_pct
FROM company
WHERE company_status = 'Active'
GROUP BY company_category
HAVING COUNT(*) >= 500
ORDER BY overdue_conf_pct DESC;

-- Business question 2: regional company activity
SELECT
    reg_address_post_town AS post_town,
    SUM(CASE WHEN incorporation_date >= DATE_SUB(CURDATE(), INTERVAL 5 YEAR) THEN 1 ELSE 0 END) AS new_incorporations_5yr,
    SUM(CASE WHEN dissolution_date >= DATE_SUB(CURDATE(), INTERVAL 5 YEAR) THEN 1 ELSE 0 END) AS dissolutions_5yr,
    SUM(CASE WHEN incorporation_date >= DATE_SUB(CURDATE(), INTERVAL 5 YEAR) THEN 1 ELSE 0 END)
      - SUM(CASE WHEN dissolution_date >= DATE_SUB(CURDATE(), INTERVAL 5 YEAR) THEN 1 ELSE 0 END) AS net_company_growth
FROM company
WHERE reg_address_post_town IS NOT NULL
GROUP BY reg_address_post_town
ORDER BY net_company_growth DESC
LIMIT 15;

-- Business question 3: credit risk and financial exposure assessment
SELECT
    s.sic_code,
    s.sic_description,
    COUNT(*) AS active_borrowing_firms,
    SUM(c.mortgages_num_charges) AS total_registered_charges,
    SUM(c.mortgages_num_outstanding) AS total_outstanding_charges,
    ROUND(SUM(c.mortgages_num_outstanding) / NULLIF(SUM(c.mortgages_num_charges), 0) * 100, 2) AS unpaid_charge_ratio_pct
FROM (
    SELECT company_number, mortgages_num_charges, mortgages_num_outstanding
    FROM company
    WHERE company_status = 'Active' AND mortgages_num_charges > 0
) c
JOIN company_sic cs ON c.company_number = cs.company_number AND cs.sic_rank = 1
JOIN sic_lookup s ON cs.sic_code = s.sic_code
GROUP BY s.sic_code, s.sic_description
HAVING COUNT(*) >= 100
ORDER BY total_outstanding_charges DESC
LIMIT 15;
