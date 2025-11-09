-- ========================================
-- VERIFICATION AND SAMPLE QUERIES
-- ========================================
-- Use this script to verify your setup
-- and explore the data with sample queries
-- ========================================

USE default;

-- Enable local/fetch mode for queries (avoids MapReduce for simple queries)
SET hive.fetch.task.conversion=more;
SET hive.exec.mode.local.auto=true;
SET mapreduce.framework.name=local;

-- 1. Verify database and tables
SHOW DATABASES;
SHOW TABLES;

-- 2. Check table schema
DESCRIBE customer_crm_data;
DESCRIBE FORMATTED customer_crm_data;

-- 3. Count total records
SELECT COUNT(*) as total_records FROM customer_crm_data;

-- 4. Show sample records
SELECT * FROM customer_crm_data LIMIT 5;

-- 5. Data quality checks
SELECT 
    'Total Records' as metric,
    CAST(COUNT(*) as STRING) as value
FROM customer_crm_data

UNION ALL

SELECT 
    'Unique Customers' as metric,
    CAST(COUNT(DISTINCT customer_id) as STRING) as value
FROM customer_crm_data

UNION ALL

SELECT 
    'Records with NULL Credit Score' as metric,
    CAST(COUNT(*) as STRING) as value
FROM customer_crm_data
WHERE credit_score IS NULL

UNION ALL

SELECT 
    'Records with NULL Email' as metric,
    CAST(COUNT(*) as STRING) as value
FROM customer_crm_data
WHERE email IS NULL OR email = '';

-- 6. Customer distribution by region
SELECT 
    region,
    COUNT(*) as customer_count,
    CONCAT(CAST(ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) as STRING), '%') as percentage
FROM customer_crm_data
GROUP BY region
ORDER BY customer_count DESC;

-- 7. Loan amount analysis
SELECT 
    region,
    COUNT(*) as total_applications,
    ROUND(MIN(loan_amount), 2) as min_loan,
    ROUND(AVG(loan_amount), 2) as avg_loan,
    ROUND(MAX(loan_amount), 2) as max_loan,
    ROUND(SUM(loan_amount), 2) as total_loan_amount
FROM customer_crm_data
GROUP BY region
ORDER BY total_loan_amount DESC;

-- 8. Credit score analysis by application channel
SELECT 
    application_channel,
    COUNT(*) as applications,
    ROUND(AVG(credit_score), 2) as avg_credit_score,
    ROUND(AVG(loan_amount), 2) as avg_loan_amount
FROM customer_crm_data
WHERE credit_score IS NOT NULL
GROUP BY application_channel
ORDER BY avg_credit_score DESC;

-- 9. High-value customers (loan > 500,000)
SELECT 
    customer_id,
    first_name,
    last_name,
    region,
    credit_score,
    loan_amount,
    application_channel
FROM customer_crm_data
WHERE loan_amount > 500000
ORDER BY loan_amount DESC
LIMIT 20;

-- 10. Customer segmentation by credit score
SELECT 
    CASE 
        WHEN credit_score >= 700 THEN 'Excellent (700+)'
        WHEN credit_score >= 600 THEN 'Good (600-699)'
        WHEN credit_score >= 500 THEN 'Fair (500-599)'
        WHEN credit_score >= 400 THEN 'Poor (400-499)'
        ELSE 'Very Poor (<400)'
    END as credit_category,
    COUNT(*) as customer_count,
    ROUND(AVG(loan_amount), 2) as avg_loan_amount
FROM customer_crm_data
WHERE credit_score IS NOT NULL
GROUP BY 
    CASE 
        WHEN credit_score >= 700 THEN 'Excellent (700+)'
        WHEN credit_score >= 600 THEN 'Good (600-699)'
        WHEN credit_score >= 500 THEN 'Fair (500-599)'
        WHEN credit_score >= 400 THEN 'Poor (400-499)'
        ELSE 'Very Poor (<400)'
    END
ORDER BY 
    CASE 
        WHEN credit_category = 'Excellent (700+)' THEN 1
        WHEN credit_category = 'Good (600-699)' THEN 2
        WHEN credit_category = 'Fair (500-599)' THEN 3
        WHEN credit_category = 'Poor (400-499)' THEN 4
        ELSE 5
    END;

