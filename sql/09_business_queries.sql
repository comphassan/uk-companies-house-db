USE companies_house_prod;

-- ============================================================================
-- BUSINESS QUESTION 1: Compliance & Regulatory Monitoring
-- Stakeholder: Companies House Compliance & Enforcement Officer
-- Question: Which active company categories and top towns have the highest 
--           overdue Confirmation Statement and Annual Accounts rates?
-- ============================================================================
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


-- ============================================================================
-- BUSINESS QUESTION 2: Regional & Sector Economic Growth
-- Stakeholder: Regional Economic Development Planner / Policy Analyst
-- Question: Which UK towns/cities generated the highest net company growth
--           (new incorporations minus dissolutions) over the past 5 years?
-- ============================================================================
SELECT 
    reg_address_post_town AS post_town,
    SUM(CASE WHEN incorporation_date >= DATE_SUB(CURDATE(), INTERVAL 5 YEAR) THEN 1 ELSE 0 END) AS new_incorporations_5yr,
    SUM(CASE WHEN dissolution_date >= DATE_SUB(CURDATE(), INTERVAL 5 YEAR) THEN 1 ELSE 0 END) AS dissolutions_5yr,
    (SUM(CASE WHEN incorporation_date >= DATE_SUB(CURDATE(), INTERVAL 5 YEAR) THEN 1 ELSE 0 END) -
     SUM(CASE WHEN dissolution_date >= DATE_SUB(CURDATE(), INTERVAL 5 YEAR) THEN 1 ELSE 0 END)) AS net_company_growth
FROM company
WHERE reg_address_post_town IS NOT NULL
GROUP BY reg_address_post_town
ORDER BY net_company_growth DESC
LIMIT 15;


-- ============================================================================
-- BUSINESS QUESTION 3: Credit Risk & Financial Exposure Assessment
-- Stakeholder: Commercial Bank Credit Risk Manager
-- Question: Which industry sectors carry the highest volume and average burden
--           of unpaid (outstanding) mortgage charges among active firms?
-- ============================================================================
SELECT 
    s.sic_code,
    s.sic_description,
    COUNT(DISTINCT c.company_number) AS active_borrowing_firms,
    SUM(c.mortgages_num_charges) AS total_registered_charges,
    SUM(c.mortgages_num_outstanding) AS total_outstanding_charges,
    ROUND(SUM(c.mortgages_num_outstanding) / NULLIF(SUM(c.mortgages_num_charges), 0) * 100, 2) AS unpaid_charge_ratio_pct
FROM company c
JOIN company_sic cs ON c.company_number = cs.company_number AND cs.sic_rank = 1
JOIN sic_lookup s ON cs.sic_code = s.sic_code
WHERE c.company_status = 'Active'
  AND c.mortgages_num_charges > 0
GROUP BY s.sic_code, s.sic_description
HAVING active_borrowing_firms >= 100
ORDER BY total_outstanding_charges DESC
LIMIT 15;