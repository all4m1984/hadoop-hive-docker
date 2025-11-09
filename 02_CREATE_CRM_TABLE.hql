-- ========================================
-- HIVE TABLE CREATION SCRIPT
-- Table: customer_crm_data
-- Source: CRM customer data from CSV file
-- ========================================

-- Use default database
USE default;

-- Drop table if exists (for clean setup)
DROP TABLE IF EXISTS customer_crm_data;

-- Create table matching the CSV structure
CREATE TABLE IF NOT EXISTS customer_crm_data (
    customer_id STRING COMMENT 'Unique customer identifier',
    email STRING COMMENT 'Customer email address',
    phone STRING COMMENT 'Customer phone number',
    first_name STRING COMMENT 'Customer first name',
    last_name STRING COMMENT 'Customer last name',
    credit_score INT COMMENT 'Customer credit score',
    num_dependents INT COMMENT 'Number of dependents',
    loan_amount DECIMAL(12,2) COMMENT 'Loan amount requested',
    application_channel STRING COMMENT 'Application channel (mobile/branch/web)',
    postal_code INT COMMENT 'Postal code',
    region STRING COMMENT 'Philippine region',
    application_date STRING COMMENT 'Application submission date',
    approval_date STRING COMMENT 'Application approval date'
)
COMMENT 'Customer CRM data from application system'
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE
TBLPROPERTIES (
    'creator'='data_engineering',
    'created_at'='2025-11-09',
    'source_system'='crm_application_system',
    'skip.header.line.count'='0'
);

-- Verify table creation
SHOW TABLES;

-- Display table schema
DESCRIBE customer_crm_data;

-- Show extended table information
DESCRIBE FORMATTED customer_crm_data;

