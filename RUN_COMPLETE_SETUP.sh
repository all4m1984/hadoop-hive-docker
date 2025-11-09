#!/bin/bash

# ========================================
# COMPLETE AUTOMATED SETUP
# ========================================
# This script automates the entire process:
# 1. Build infrastructure
# 2. Create Hive table
# 3. Load CSV data
# 4. Verify setup
# ========================================

set -e

echo ""
echo "╔════════════════════════════════════════╗"
echo "║  Hadoop + Hive Complete Setup Script  ║"
echo "╚════════════════════════════════════════╝"
echo ""
echo "This will:"
echo "  ✓ Build Hadoop & Hive infrastructure"
echo "  ✓ Create CRM database table"
echo "  ✓ Load CSV data into Hive"
echo "  ✓ Verify the setup"
echo ""
echo "Estimated time: 3-5 minutes"
echo ""
read -p "Press Enter to continue or Ctrl+C to cancel..."

cd "$(dirname "$0")"

# ========================================
# STEP 1: BUILD INFRASTRUCTURE
# ========================================
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "STEP 1/4: Building Infrastructure"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

./00_BUILD_INFRASTRUCTURE.sh

if [ $? -ne 0 ]; then
    echo "❌ Infrastructure build failed!"
    exit 1
fi

# ========================================
# STEP 2: CREATE HIVE TABLE
# ========================================
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "STEP 2/4: Creating Hive Table"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

docker exec hive-server /opt/hive/bin/hive -f /opt/scripts/02_CREATE_CRM_TABLE.hql

if [ $? -ne 0 ]; then
    echo "❌ Table creation failed!"
    exit 1
fi

echo "✓ Table created successfully"

# ========================================
# STEP 3: LOAD CSV DATA
# ========================================
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "STEP 3/4: Loading CSV Data"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Upload CSV to HDFS staging area
echo "  - Copying CSV to NameNode..."
docker cp data_load/sample_hadoop_crm_table.csv namenode:/tmp/sample_hadoop_crm_table.csv

echo "  - Uploading to HDFS staging area..."
docker exec namenode hdfs dfs -mkdir -p /tmp/hive_staging
docker exec namenode hdfs dfs -put -f /tmp/sample_hadoop_crm_table.csv /tmp/hive_staging/

echo "  - Setting permissions..."
docker exec namenode hdfs dfs -chmod -R 777 /tmp/hive_staging
docker exec namenode hdfs dfs -chmod -R 777 /user/hive/warehouse

# Load data into table
echo "  - Loading data into Hive table..."
docker exec hive-server /opt/hive/bin/hive -f /opt/scripts/05_LOAD_CSV_TO_TABLE.hql

if [ $? -ne 0 ]; then
    echo "❌ Data loading failed!"
    exit 1
fi

echo "✓ Data loaded successfully"

# ========================================
# STEP 4: VERIFY SETUP
# ========================================
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "STEP 4/4: Verifying Setup"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# Run basic verification
echo "  - Counting records..."
RECORD_COUNT=$(docker exec hive-server /opt/hive/bin/hive -S -e "SELECT COUNT(*) FROM customer_crm_data;" 2>/dev/null | tail -1)

echo ""
echo "Verification Results:"
echo "  • Total Records: $RECORD_COUNT"

# Show sample data
echo ""
echo "Sample Data (first 5 records):"
docker exec hive-server /opt/hive/bin/hive -S -e "SELECT * FROM customer_crm_data LIMIT 5;" 2>/dev/null | tail -5

# ========================================
# COMPLETION
# ========================================
echo ""
echo "╔════════════════════════════════════════╗"
echo "║  ✓ SETUP COMPLETE!                     ║"
echo "╚════════════════════════════════════════╝"
echo ""
echo "Your Hadoop + Hive system is ready!"
echo ""
echo "Services:"
echo "  • NameNode UI:       http://localhost:9870"
echo "  • HiveServer2 Port:  localhost:10000"
echo "  • Total Records:     $RECORD_COUNT"
echo ""
echo "To connect to Hive CLI:"
echo "  ./01_CONNECT_TO_HIVE.sh"
echo ""
echo "To run verification queries:"
echo "  docker exec hive-server hive -f /opt/scripts/06_VERIFY_AND_QUERY.hql"
echo ""
echo "To stop services:"
echo "  docker-compose stop"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

