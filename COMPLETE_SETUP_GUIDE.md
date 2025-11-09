# Complete Hadoop & Hive Setup Guide

This guide provides step-by-step instructions to build a containerized Hadoop + Hive system and load your CRM data.

---

## 📋 Prerequisites

- Docker Desktop installed and running
- Docker Compose installed
- At least 4GB of available RAM for Docker
- Terminal/Command Line access

---

## 🚀 Quick Start (Automated)

### Step 1: Build Infrastructure (5-10 minutes)
```bash
cd hadoop-docker
chmod +x *.sh
./00_BUILD_INFRASTRUCTURE.sh
```

**What this does:**
- Stops and cleans any existing containers
- Starts Hadoop (NameNode, DataNode)
- Starts Hive (HiveServer2, Metastore with PostgreSQL)
- Creates HDFS directories with proper permissions
- Waits for all services to be ready

**Expected output:**
```
✓ Infrastructure Build Complete!
Services running:
  • NameNode UI:       http://localhost:9870
  • HiveServer2 Port:  localhost:10000
  • Metastore Port:    localhost:9083
```

### Step 2: Create Hive Table
```bash
./01_CONNECT_TO_HIVE.sh
```

Once in Hive CLI, run:
```sql
source /opt/scripts/02_CREATE_CRM_TABLE.hql;
```

Or execute directly without entering CLI:
```bash
docker exec -it hive-server hive -f /opt/scripts/02_CREATE_CRM_TABLE.hql
```

### Step 3: Load Data (Choose ONE method)

#### Method A: Bulk Load (Recommended - Faster)
```bash
# Exit Hive CLI first (if you're in it)
exit;

# Run bulk load script
./04_BULK_LOAD_FROM_CSV.sh

# Connect to Hive and load into table
./01_CONNECT_TO_HIVE.sh
```

In Hive CLI:
```sql
source /opt/scripts/05_LOAD_CSV_TO_TABLE.hql;
```

#### Method B: Manual Insert (Row by Row)
```bash
./01_CONNECT_TO_HIVE.sh
```

In Hive CLI:
```sql
source /opt/scripts/03_INSERT_DATA.hql;
```

### Step 4: Verify Data
```sql
source /opt/scripts/06_VERIFY_AND_QUERY.hql;
```

---

## 📝 Manual Step-by-Step Instructions

If you prefer to understand each step:

### 1. Start Docker Services
```bash
cd hadoop-docker
docker-compose up -d
```

Wait 60-90 seconds for services to initialize.

### 2. Verify Services are Running
```bash
docker-compose ps
```

You should see 4 containers running:
- `namenode`
- `datanode`
- `hive-metastore`
- `hive-server`

### 3. Create HDFS Directories
```bash
docker exec namenode hdfs dfs -mkdir -p /user/hive/warehouse
docker exec namenode hdfs dfs -mkdir -p /tmp
docker exec namenode hdfs dfs -chmod -R 777 /user/hive/warehouse
docker exec namenode hdfs dfs -chmod -R 777 /tmp
```

### 4. Connect to Hive
```bash
docker exec -it hive-server hive
```

### 5. Create Database and Table
```sql
USE default;

CREATE TABLE IF NOT EXISTS customer_crm_data (
    customer_id STRING,
    email STRING,
    phone STRING,
    first_name STRING,
    last_name STRING,
    credit_score INT,
    num_dependents INT,
    loan_amount DECIMAL(12,2),
    application_channel STRING,
    postal_code INT,
    region STRING,
    application_date STRING,
    approval_date STRING
)
ROW FORMAT DELIMITED
FIELDS TERMINATED BY ','
STORED AS TEXTFILE;
```

### 6. Insert Sample Data Manually
```sql
INSERT INTO customer_crm_data VALUES
('CUST-1000', 'monica40@zohomail.com', '09207652630', 'Lori', 'Cook', 496, 4, 794060.53, 'mobile', 134808, 'Region III', '9/5/2025 14:25', '9/7/2025 14:25');

INSERT INTO customer_crm_data VALUES
('CUST-1001', 'mitchelljulie@cgsmanufacturing.com', '09068981336', 'Cody', 'Howell', 708, 1, 531541.06, 'branch', 22841, 'Region XI', '9/5/2025 10:01', '9/7/2025 10:01');
```

### 7. Verify Data
```sql
SELECT COUNT(*) FROM customer_crm_data;
SELECT * FROM customer_crm_data LIMIT 10;
```

---

## 🔍 Troubleshooting

### Problem: "Permission denied" errors

**Solution:**
```bash
docker exec namenode hdfs dfs -chmod -R 777 /user/hive/warehouse
docker exec namenode hdfs dfs -chmod -R 777 /tmp
```

### Problem: Hive CLI won't connect

**Solution:**
```bash
# Check if all containers are running
docker-compose ps

# Check logs
docker logs hive-server
docker logs hive-metastore

# Restart services
docker-compose restart
```

### Problem: Cannot create table

**Solution:**
```bash
# Check if metastore is accessible
docker exec hive-server hive --service metatool -listFSRoot

# Restart Hive services
docker-compose restart hive-metastore hive-server
sleep 30
```

### Problem: Data not showing after LOAD DATA

**Solution:**
```sql
-- Refresh table metadata
MSCK REPAIR TABLE customer_crm_data;

-- Check table location
DESCRIBE FORMATTED customer_crm_data;

-- Verify HDFS files
!hdfs dfs -ls /user/hive/warehouse/customer_crm_data;
```

---

## 🌐 Accessing Services

### NameNode Web UI
- URL: http://localhost:9870
- View HDFS file system, cluster status, logs

### Hive CLI Access (Multiple Methods)

**Method 1: Using provided script**
```bash
./01_CONNECT_TO_HIVE.sh
```

**Method 2: Direct Docker exec**
```bash
docker exec -it hive-server hive
```

**Method 3: Beeline (JDBC)**
```bash
docker exec -it hive-server beeline -u jdbc:hive2://localhost:10000
```

---

## 📊 Useful Hive Commands

### Database Operations
```sql
SHOW DATABASES;
CREATE DATABASE my_database;
USE my_database;
DROP DATABASE my_database;
```

### Table Operations
```sql
SHOW TABLES;
DESCRIBE customer_crm_data;
DESCRIBE FORMATTED customer_crm_data;
SHOW CREATE TABLE customer_crm_data;
```

### Data Operations
```sql
-- Count records
SELECT COUNT(*) FROM customer_crm_data;

-- View sample data
SELECT * FROM customer_crm_data LIMIT 10;

-- Aggregations
SELECT region, COUNT(*) as count 
FROM customer_crm_data 
GROUP BY region;

-- Complex queries
SELECT 
    region,
    AVG(loan_amount) as avg_loan,
    MAX(credit_score) as max_score
FROM customer_crm_data
GROUP BY region
ORDER BY avg_loan DESC;
```

### File Operations
```sql
-- Load data from HDFS
LOAD DATA INPATH '/path/to/file.csv' INTO TABLE customer_crm_data;

-- Load data from local (inside container)
LOAD DATA LOCAL INPATH '/tmp/file.csv' INTO TABLE customer_crm_data;

-- Export data
INSERT OVERWRITE DIRECTORY '/user/export/customers'
ROW FORMAT DELIMITED FIELDS TERMINATED BY ','
SELECT * FROM customer_crm_data;
```

---

## 🗂️ HDFS Commands (From Host)

```bash
# List files
docker exec namenode hdfs dfs -ls /user/hive/warehouse

# Upload file
docker exec namenode hdfs dfs -put /local/path /hdfs/path

# Download file
docker exec namenode hdfs dfs -get /hdfs/path /local/path

# View file content
docker exec namenode hdfs dfs -cat /hdfs/path/file.txt
docker exec namenode hdfs dfs -tail /hdfs/path/file.txt

# Delete file
docker exec namenode hdfs dfs -rm /hdfs/path/file.txt

# Check disk usage
docker exec namenode hdfs dfs -du -h /user/hive/warehouse
```

---

## 🛑 Stopping and Cleaning Up

### Stop services
```bash
docker-compose stop
```

### Stop and remove containers (keeps volumes)
```bash
docker-compose down
```

### Stop, remove containers and volumes (complete cleanup)
```bash
docker-compose down -v
```

### Restart services
```bash
docker-compose restart
```

---

## 📁 Project Structure

```
hadoop-docker/
├── 00_BUILD_INFRASTRUCTURE.sh     # Main setup script
├── 01_CONNECT_TO_HIVE.sh         # Connect to Hive CLI
├── 02_CREATE_CRM_TABLE.hql       # Table creation script
├── 03_INSERT_DATA.hql            # Manual insert script
├── 04_BULK_LOAD_FROM_CSV.sh      # Bulk load helper
├── 05_LOAD_CSV_TO_TABLE.hql      # Load CSV into table
├── 06_VERIFY_AND_QUERY.hql       # Verification queries
├── COMPLETE_SETUP_GUIDE.md       # This file
├── docker-compose.yml            # Docker configuration
├── hive-site.xml                 # Hive configuration
└── data_load/
    └── sample_hadoop_crm_table.csv  # Sample data
```

---

## ✅ Success Checklist

- [ ] All 4 Docker containers running
- [ ] Can access NameNode UI at http://localhost:9870
- [ ] Can connect to Hive CLI
- [ ] Table `customer_crm_data` created successfully
- [ ] Data inserted/loaded without errors
- [ ] Can query data with SELECT statements
- [ ] No permission errors when accessing HDFS

---

## 💡 Tips & Best Practices

1. **Always wait for services to fully initialize** (60-90 seconds after `docker-compose up`)

2. **Set HDFS permissions properly** to avoid "Permission denied" errors:
   ```bash
   docker exec namenode hdfs dfs -chmod -R 777 /user/hive/warehouse
   ```

3. **Use EXTERNAL tables** when you want to keep data in HDFS even after dropping table:
   ```sql
   CREATE EXTERNAL TABLE ...
   ```

4. **For large datasets**, use LOAD DATA instead of INSERT:
   ```sql
   LOAD DATA INPATH '/path/to/file' INTO TABLE table_name;
   ```

5. **Monitor resources**: Keep an eye on Docker Desktop resource usage

6. **Regular cleanup**: Remove old containers and volumes periodically

---

## 📞 Support

If you encounter issues:

1. Check container logs:
   ```bash
   docker logs namenode
   docker logs hive-server
   docker logs hive-metastore
   ```

2. Verify network connectivity:
   ```bash
   docker network ls
   docker network inspect hadoop-docker_default
   ```

3. Check HDFS status:
   ```bash
   docker exec namenode hdfs dfsadmin -report
   ```

---

## 🎉 Next Steps

Once your system is running:

1. Load the full CSV dataset
2. Create additional tables as needed
3. Experiment with Hive queries
4. Set up partitioning for better performance
5. Integrate with Snowflake (see project's ingestion scripts)
6. Set up monitoring and logging

---

**Happy Data Engineering! 🚀**

