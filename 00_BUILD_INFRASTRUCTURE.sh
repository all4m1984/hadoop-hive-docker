#!/bin/bash

# ========================================
# Hadoop + Hive Infrastructure Build Script
# ========================================
# This script will:
# 1. Stop and clean any existing containers
# 2. Build the infrastructure from scratch
# 3. Wait for all services to be ready
# 4. Prepare HDFS directories with proper permissions
# ========================================

set -e  # Exit on error

echo "========================================="
echo "Building Hadoop + Hive Infrastructure"
echo "========================================="

# Navigate to the hadoop-docker directory
cd "$(dirname "$0")"

# Step 1: Clean up existing containers and volumes
echo ""
echo "[1/6] Cleaning up existing containers and volumes..."
docker-compose down -v 2>/dev/null || true
docker volume prune -f

# Step 2: Pull latest images
echo ""
echo "[2/6] Pulling Docker images..."
docker-compose pull

# Step 3: Start services
echo ""
echo "[3/6] Starting Docker services..."
docker-compose up -d

# Step 4: Wait for services to be ready
echo ""
echo "[4/6] Waiting for services to initialize (this may take 60-90 seconds)..."
echo "  - Waiting for NameNode to be ready..."
sleep 20

# Check NameNode is ready
for i in {1..15}; do
    if docker exec namenode hdfs dfsadmin -safemode get 2>/dev/null | grep -q "OFF"; then
        echo "  ✓ NameNode is ready"
        break
    fi
    echo "    Still waiting for NameNode... ($i/15)"
    sleep 5
done

echo "  - Waiting for Hive Metastore to be ready..."
sleep 15

# Check Hive Metastore is ready
for i in {1..10}; do
    if docker logs hive-metastore 2>&1 | grep -q "Starting Hive Metastore Server" || \
       docker exec hive-metastore pg_isready -U hive 2>/dev/null; then
        echo "  ✓ Hive Metastore is ready"
        break
    fi
    echo "    Still waiting for Hive Metastore... ($i/10)"
    sleep 3
done

echo "  - Waiting for HiveServer2 to be ready..."
sleep 10

# Step 5: Create HDFS directories with proper permissions
echo ""
echo "[5/6] Setting up HDFS directories..."

# Wait a bit more for namenode to exit safe mode
echo "  - Waiting for NameNode to exit safe mode..."
sleep 10
docker exec namenode hdfs dfsadmin -safemode wait

docker exec namenode hdfs dfs -mkdir -p /user/hive/warehouse || true
docker exec namenode hdfs dfs -mkdir -p /tmp || true
docker exec namenode hdfs dfs -mkdir -p /user/root || true

# Set permissions (crucial to avoid permission issues)
echo "  - Setting directory permissions..."
docker exec namenode hdfs dfs -chmod -R 777 /user/hive/warehouse
docker exec namenode hdfs dfs -chmod -R 777 /tmp
docker exec namenode hdfs dfs -chmod -R 777 /user

# Verify directories
echo ""
echo "  - Verifying HDFS directories:"
docker exec namenode hdfs dfs -ls /user/hive/ || echo "  (Directories will be created on first use)"

# Step 6: Display service status
echo ""
echo "[6/6] Checking service status..."
docker-compose ps

echo ""
echo "========================================="
echo "✓ Infrastructure Build Complete!"
echo "========================================="
echo ""
echo "Services running:"
echo "  • NameNode UI:       http://localhost:9870"
echo "  • HiveServer2 Port:  localhost:10000"
echo "  • Metastore Port:    localhost:9083"
echo ""
echo "Container names:"
echo "  • namenode"
echo "  • datanode"
echo "  • hive-metastore"
echo "  • hive-server"
echo ""
echo "Next steps:"
echo "  1. Run: ./01_CONNECT_TO_HIVE.sh"
echo "  2. Create tables using: source 02_CREATE_CRM_TABLE.hql"
echo "  3. Insert data using: source 03_INSERT_DATA.hql"
echo "========================================="

