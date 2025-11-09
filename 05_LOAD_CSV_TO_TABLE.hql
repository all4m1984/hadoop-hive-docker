-- ========================================
-- LOAD CSV FILE INTO HIVE TABLE
-- ========================================
-- This HQL script loads the CSV file that
-- has been uploaded to HDFS into the table
-- ========================================

USE default;

-- Enable local/fetch mode for queries (avoids MapReduce for simple queries)
SET hive.fetch.task.conversion=more;
SET hive.exec.mode.local.auto=true;
SET mapreduce.framework.name=local;

-- Load data from HDFS staging area into table
-- This will MOVE the file from staging to the table directory
LOAD DATA INPATH '/tmp/hive_staging/sample_hadoop_crm_table.csv'
OVERWRITE INTO TABLE customer_crm_data;

-- Verify data loaded
SELECT COUNT(*) as total_records FROM customer_crm_data;

-- Show sample records
SELECT * FROM customer_crm_data LIMIT 10;

-- Show data quality check
SELECT 
    COUNT(*) as total_records,
    COUNT(DISTINCT customer_id) as unique_customers,
    COUNT(DISTINCT region) as unique_regions,
    SUM(loan_amount) as total_loan_amount,
    AVG(loan_amount) as avg_loan_amount,
    MIN(loan_amount) as min_loan_amount,
    MAX(loan_amount) as max_loan_amount
FROM customer_crm_data;

-- Regional distribution
SELECT 
    region,
    COUNT(*) as customer_count,
    ROUND(AVG(loan_amount), 2) as avg_loan_amount,
    ROUND(AVG(credit_score), 2) as avg_credit_score
FROM customer_crm_data
WHERE region IS NOT NULL
GROUP BY region
ORDER BY customer_count DESC;

-- Channel distribution
SELECT 
    application_channel,
    COUNT(*) as applications,
    ROUND(SUM(loan_amount), 2) as total_amount
FROM customer_crm_data
WHERE application_channel IS NOT NULL
GROUP BY application_channel
ORDER BY applications DESC;

