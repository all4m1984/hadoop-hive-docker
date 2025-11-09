-- ========================================
-- DATA INSERT SCRIPT
-- Manually insert sample records from CSV
-- ========================================

USE default;

-- Enable local/fetch mode for queries
SET hive.fetch.task.conversion=more;
SET hive.exec.mode.local.auto=true;
SET mapreduce.framework.name=local;

-- Verify table exists
SHOW TABLES;

-- Insert first 10 records from the CSV (for demonstration)
-- Note: Hive doesn't require quotes around strings in INSERT VALUES

INSERT INTO customer_crm_data VALUES
('CUST-1000', 'monica40@zohomail.com', '09207652630', 'Lori', 'Cook', 496, 4, 794060.53, 'mobile', 134808, 'Region III', '9/5/2025 14:25', '9/7/2025 14:25');

INSERT INTO customer_crm_data VALUES
('CUST-1001', 'mitchelljulie@cgsmanufacturing.com', '09068981336', 'Cody', 'Howell', 708, 1, 531541.06, 'branch', 22841, 'Region XI', '9/5/2025 10:01', '9/7/2025 10:01');

INSERT INTO customer_crm_data VALUES
('CUST-1002', 'mcconnellmelissa@sdmequities.org.ph', '09356341151', 'Steven', 'Ramirez', 394, 5, 325488.78, 'branch', 78875, 'Region XI', '9/5/2025 00:02', '9/7/2025 00:02');

INSERT INTO customer_crm_data VALUES
('CUST-9003', 'schroederkerry@slmmining.org', '09479676777', 'Bryan', 'Jennings', 508, 5, 188737.62, 'branch', 128084, 'Region III', '9/5/2025 16:17', '9/7/2025 16:17');

INSERT INTO customer_crm_data VALUES
('CUST-1004', 'adavis@yahoo.com', '09981286827', 'Katrina', 'Lopez', 520, 4, 22216.11, 'web', 104388, 'Region IV-A', '9/5/2025 21:37', '9/7/2025 21:37');

INSERT INTO customer_crm_data VALUES
('CUST-1005', 'osmith@bkmmining.org', '09064962109', 'Christine', 'Mcgrath', 508, 0, 197785.93, 'web', 139850, 'Region XI', '9/5/2025 18:00', '9/7/2025 18:00');

INSERT INTO customer_crm_data VALUES
('CUST-1006', 'kroberson@gmail.com', '09064306768', 'Melissa', 'Shaw', NULL, 0, 139773.64, 'branch', 134345, 'Region VII', '9/5/2025 10:18', '9/7/2025 10:18');

INSERT INTO customer_crm_data VALUES
('a61b2960-1068-4186-b2d8-628754debd59', 'yangwilliam@mdutrust.net.ph', '09207897118', 'Mindy', 'Fitzgerald', 548, 5, 34546.36, 'web', 142623, 'Region VII', '9/5/2025 18:14', '9/7/2025 18:14');

INSERT INTO customer_crm_data VALUES
('CUST-1008', 'catherine59@yahoo.com', '09175160138', 'Melissa', 'Bell', 445, 4, 58330.80, 'branch', 34279, 'Region XI', '9/5/2025 09:51', '9/7/2025 09:51');

INSERT INTO customer_crm_data VALUES
('CUST-1009', 'brittanyroberts@yahoo.com', '09177325010', 'David', 'Ellis', 769, 2, 166107.51, 'branch', 83579, 'Region III', '9/5/2025 14:28', '11/15/25 2:52');

-- Query the inserted data
SELECT COUNT(*) as total_records FROM customer_crm_data;

-- Display first 10 records
SELECT * FROM customer_crm_data LIMIT 10;

-- Display summary by region
SELECT region, COUNT(*) as customer_count, AVG(loan_amount) as avg_loan_amount
FROM customer_crm_data
GROUP BY region
ORDER BY customer_count DESC;

-- Display summary by application channel
SELECT application_channel, COUNT(*) as application_count
FROM customer_crm_data
GROUP BY application_channel;

