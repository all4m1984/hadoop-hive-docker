#!/bin/bash

# ========================================
# Connect to Hive CLI Script
# ========================================
# This script connects you to the Hive CLI
# where you can run SQL commands interactively
# ========================================

echo "========================================="
echo "Connecting to Hive CLI"
echo "========================================="
echo ""
echo "You are about to enter the Hive CLI."
echo ""
echo "Useful commands:"
echo "  SHOW DATABASES;               - List all databases"
echo "  USE default;                  - Switch to default database"
echo "  SHOW TABLES;                  - List all tables"
echo "  DESCRIBE table_name;          - Show table schema"
echo "  SELECT * FROM table LIMIT 10; - Query data"
echo "  source filename.hql;          - Execute HQL file"
echo "  !quit or exit;                - Exit Hive CLI"
echo ""
echo "To execute the table creation script:"
echo "  hive> source /opt/scripts/02_CREATE_CRM_TABLE.hql;"
echo ""
echo "To execute the data insert script:"
echo "  hive> source /opt/scripts/03_INSERT_DATA.hql;"
echo ""
echo "========================================="
echo "Press Enter to continue..."
read

# Check if hive-server container is running
if ! docker ps | grep -q hive-server; then
    echo "ERROR: hive-server container is not running!"
    echo "Please run ./00_BUILD_INFRASTRUCTURE.sh first"
    exit 1
fi

# Connect to Hive CLI (use beeline for more reliable connection)
echo "Connecting to Hive via Beeline..."
echo ""
echo "Note: If connection fails, wait 30 seconds and try again."
echo ""
docker exec -it hive-server /opt/hive/bin/beeline -u jdbc:hive2://localhost:10000

