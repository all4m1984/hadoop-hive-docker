#!/bin/bash

# ========================================
# BULK LOAD DATA FROM CSV FILE
# ========================================
# This script loads the entire CSV file into Hive
# It's faster than manual INSERT statements
# ========================================

set -e

echo "========================================="
echo "Bulk Loading CSV Data into Hive"
echo "========================================="

cd "$(dirname "$0")"

# Step 1: Copy CSV file to NameNode container
echo ""
echo "[1/4] Copying CSV file to NameNode container..."
docker cp data_load/sample_hadoop_crm_table.csv namenode:/tmp/sample_hadoop_crm_table.csv

# Step 2: Upload CSV to HDFS staging area (not directly to table directory)
echo ""
echo "[2/4] Uploading CSV to HDFS staging area..."
docker exec namenode hdfs dfs -mkdir -p /tmp/hive_staging
docker exec namenode hdfs dfs -put -f /tmp/sample_hadoop_crm_table.csv /tmp/hive_staging/

# Step 3: Set proper permissions
echo ""
echo "[3/4] Setting HDFS permissions..."
docker exec namenode hdfs dfs -chmod -R 777 /tmp/hive_staging
docker exec namenode hdfs dfs -chmod -R 777 /user/hive/warehouse

# Step 4: Verify upload
echo ""
echo "[4/4] Verifying file in HDFS..."
docker exec namenode hdfs dfs -ls /tmp/hive_staging/
echo ""
docker exec namenode hdfs dfs -tail /tmp/hive_staging/sample_hadoop_crm_table.csv

echo ""
echo "========================================="
echo "✓ CSV File Uploaded to HDFS Successfully!"
echo "========================================="
echo ""
echo "The data is now in HDFS staging area at:"
echo "  /tmp/hive_staging/sample_hadoop_crm_table.csv"
echo ""
echo "To query the data in Hive:"
echo "  1. Connect to Hive: ./01_CONNECT_TO_HIVE.sh"
echo "  2. Create table: source /opt/scripts/02_CREATE_CRM_TABLE.hql;"
echo "  3. Query data: SELECT COUNT(*) FROM customer_crm_data;"
echo ""
echo "Note: If table already exists and was created as EXTERNAL,"
echo "      the data will be automatically available for querying."
echo "========================================="

