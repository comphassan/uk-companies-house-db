CREATE DATABASE IF NOT EXISTS companies_house_prod;
USE companies_house_prod;

-- 1. Lookup Table for UK SIC 2007 Codes (3NF / BCNF)
CREATE TABLE sic_lookup (
    sic_code VARCHAR(15) NOT NULL,
    sic_description VARCHAR(255) NOT NULL,
    PRIMARY KEY (sic_code)
) ENGINE=InnoDB;

-- 2. Main Entity Table (Sized using verified profiling max lengths)
CREATE TABLE company (
    company_number VARCHAR(50) NOT NULL,
    company_name VARCHAR(200) NOT NULL,
    company_category VARCHAR(100) NOT NULL,
    company_status VARCHAR(60) NOT NULL,
    country_of_origin VARCHAR(60) NULL,
    dissolution_date DATE NULL,
    incorporation_date DATE NULL,
    uri VARCHAR(150) NULL,

    -- Registered Office Address (Deliberately denormalized for fast regional queries)
    reg_address_line1 VARCHAR(200) NULL,
    reg_address_line2 VARCHAR(200) NULL,
    reg_address_post_town VARCHAR(80) NULL,
    reg_address_county VARCHAR(80) NULL,
    reg_address_country VARCHAR(60) NULL,
    reg_address_post_code VARCHAR(30) NULL,

    -- Accounting & Returns
    accounts_ref_day TINYINT UNSIGNED NULL,
    accounts_ref_month TINYINT UNSIGNED NULL,
    accounts_next_due_date DATE NULL,
    accounts_last_made_up_date DATE NULL,
    accounts_category VARCHAR(60) NULL,
    returns_next_due_date DATE NULL,
    returns_last_made_up_date DATE NULL,

    -- Mortgages / Charges
    mortgages_num_charges SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    mortgages_num_outstanding SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    mortgages_num_part_satisfied SMALLINT UNSIGNED NOT NULL DEFAULT 0,
    mortgages_num_satisfied SMALLINT UNSIGNED NOT NULL DEFAULT 0,

    -- Confirmation Statements
    conf_stmt_next_due_date DATE NULL,
    conf_stmt_last_made_up_date DATE NULL,

    -- Primary Key, Unique Key & CHECK Constraints
    PRIMARY KEY (company_number),
    UNIQUE KEY uq_company_uri (uri),
    CONSTRAINT chk_acc_day CHECK (accounts_ref_day BETWEEN 1 AND 31 OR accounts_ref_day IS NULL),
    CONSTRAINT chk_acc_month CHECK (accounts_ref_month BETWEEN 1 AND 12 OR accounts_ref_month IS NULL),
    CONSTRAINT chk_mortgages_valid CHECK (mortgages_num_outstanding <= mortgages_num_charges)
) ENGINE=InnoDB;

-- 3. Bridge Table for 1:N Company-to-SIC Relationships (1NF / 3NF)
CREATE TABLE company_sic (
    company_number VARCHAR(50) NOT NULL,
    sic_rank TINYINT UNSIGNED NOT NULL,
    sic_code VARCHAR(15) NOT NULL,
    PRIMARY KEY (company_number, sic_rank),
    CONSTRAINT chk_sic_rank CHECK (sic_rank BETWEEN 1 AND 4),
    CONSTRAINT fk_company_sic_comp FOREIGN KEY (company_number) 
        REFERENCES company(company_number) ON DELETE CASCADE,
    CONSTRAINT fk_company_sic_code FOREIGN KEY (sic_code) 
        REFERENCES sic_lookup(sic_code) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 4. Child Table for Historical Company Names (1NF / 3NF)
CREATE TABLE previous_names (
    company_number VARCHAR(50) NOT NULL,
    change_date DATE NOT NULL,
    previous_company_name VARCHAR(200) NOT NULL,
    PRIMARY KEY (company_number, change_date),
    CONSTRAINT fk_prev_names_comp FOREIGN KEY (company_number) 
        REFERENCES company(company_number) ON DELETE CASCADE
) ENGINE=InnoDB;