#!/bin/bash

# ========================================
# UTILITY SCRIPT - Common Operations
# ========================================
# Helpful commands for managing your
# Hadoop + Hive environment
# ========================================

show_menu() {
    clear
    echo "╔════════════════════════════════════════╗"
    echo "║  Hadoop + Hive Utility Menu            ║"
    echo "╚════════════════════════════════════════╝"
    echo ""
    echo "Infrastructure Management:"
    echo "  1) Check service status"
    echo "  2) Start all services"
    echo "  3) Stop all services"
    echo "  4) Restart all services"
    echo "  5) View service logs"
    echo ""
    echo "Hive Operations:"
    echo "  6) Connect to Hive CLI"
    echo "  7) Show tables"
    echo "  8) Count records in table"
    echo "  9) View sample data"
    echo ""
    echo "HDFS Operations:"
    echo "  10) List HDFS directories"
    echo "  11) Check HDFS storage"
    echo "  12) Fix permissions"
    echo ""
    echo "Data Operations:"
    echo "  13) Reload CSV data"
    echo "  14) Export data from Hive"
    echo ""
    echo "Troubleshooting:"
    echo "  15) Full system reset"
    echo "  16) View all logs"
    echo ""
    echo "  0) Exit"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    read -p "Select option [0-16]: " choice
    echo ""
}

cd "$(dirname "$0")"

# Check service status
check_status() {
    echo "Checking service status..."
    docker-compose ps
    echo ""
    read -p "Press Enter to continue..."
}

# Start services
start_services() {
    echo "Starting all services..."
    docker-compose start
    echo "✓ Services started"
    sleep 5
    docker-compose ps
    read -p "Press Enter to continue..."
}

# Stop services
stop_services() {
    echo "Stopping all services..."
    docker-compose stop
    echo "✓ Services stopped"
    read -p "Press Enter to continue..."
}

# Restart services
restart_services() {
    echo "Restarting all services..."
    docker-compose restart
    echo "Waiting for services to be ready..."
    sleep 30
    docker-compose ps
    echo "✓ Services restarted"
    read -p "Press Enter to continue..."
}

# View logs
view_logs() {
    echo "Which service logs do you want to view?"
    echo "1) NameNode"
    echo "2) DataNode"
    echo "3) Hive Server"
    echo "4) Hive Metastore"
    echo "5) All services"
    read -p "Select [1-5]: " log_choice
    
    case $log_choice in
        1) docker logs namenode --tail 50 ;;
        2) docker logs datanode --tail 50 ;;
        3) docker logs hive-server --tail 50 ;;
        4) docker logs hive-metastore --tail 50 ;;
        5) docker-compose logs --tail 20 ;;
        *) echo "Invalid choice" ;;
    esac
    
    echo ""
    read -p "Press Enter to continue..."
}

# Connect to Hive
connect_hive() {
    echo "Connecting to Hive CLI..."
    docker exec -it hive-server /opt/hive/bin/hive
}

# Show tables
show_tables() {
    echo "Tables in Hive:"
    docker exec hive-server /opt/hive/bin/hive -e "SHOW TABLES;"
    echo ""
    read -p "Press Enter to continue..."
}

# Count records
count_records() {
    echo "Counting records in customer_crm_data..."
    docker exec hive-server /opt/hive/bin/hive -S -e "SELECT COUNT(*) as total_records FROM customer_crm_data;"
    echo ""
    read -p "Press Enter to continue..."
}

# View sample data
view_sample() {
    echo "First 10 records from customer_crm_data:"
    docker exec hive-server /opt/hive/bin/hive -S -e "SELECT * FROM customer_crm_data LIMIT 10;"
    echo ""
    read -p "Press Enter to continue..."
}

# List HDFS directories
list_hdfs() {
    echo "HDFS directory listing:"
    docker exec namenode hdfs dfs -ls -R /user/hive/warehouse
    echo ""
    read -p "Press Enter to continue..."
}

# Check HDFS storage
check_storage() {
    echo "HDFS storage report:"
    docker exec namenode hdfs dfsadmin -report
    echo ""
    echo "Disk usage by directory:"
    docker exec namenode hdfs dfs -du -h /user/hive/warehouse
    echo ""
    read -p "Press Enter to continue..."
}

# Fix permissions
fix_permissions() {
    echo "Fixing HDFS permissions..."
    docker exec namenode hdfs dfs -chmod -R 777 /user/hive/warehouse
    docker exec namenode hdfs dfs -chmod -R 777 /tmp
    docker exec namenode hdfs dfs -chmod -R 777 /user
    echo "✓ Permissions fixed"
    read -p "Press Enter to continue..."
}

# Reload CSV data
reload_data() {
    echo "Reloading CSV data..."
    docker cp data_load/sample_hadoop_crm_table.csv namenode:/tmp/sample_hadoop_crm_table.csv
    docker exec namenode hdfs dfs -mkdir -p /tmp/hive_staging
    docker exec namenode hdfs dfs -put -f /tmp/sample_hadoop_crm_table.csv /tmp/hive_staging/
    docker exec namenode hdfs dfs -chmod -R 777 /tmp/hive_staging
    docker exec hive-server /opt/hive/bin/hive -f /opt/scripts/05_LOAD_CSV_TO_TABLE.hql
    echo "✓ Data reloaded"
    read -p "Press Enter to continue..."
}

# Export data
export_data() {
    echo "Exporting data from Hive..."
    TIMESTAMP=$(date +%Y%m%d_%H%M%S)
    EXPORT_DIR="/tmp/export_${TIMESTAMP}"
    
    docker exec namenode hdfs dfs -mkdir -p $EXPORT_DIR
    docker exec hive-server /opt/hive/bin/hive -e "INSERT OVERWRITE DIRECTORY '$EXPORT_DIR' ROW FORMAT DELIMITED FIELDS TERMINATED BY ',' SELECT * FROM customer_crm_data;"
    
    echo "✓ Data exported to HDFS: $EXPORT_DIR"
    echo ""
    echo "To copy to local machine:"
    echo "  docker exec namenode hdfs dfs -getmerge $EXPORT_DIR ./exported_data.csv"
    echo ""
    read -p "Press Enter to continue..."
}

# Full reset
full_reset() {
    echo "⚠️  WARNING: This will delete all data and containers!"
    read -p "Are you sure? (yes/no): " confirm
    
    if [ "$confirm" == "yes" ]; then
        echo "Performing full reset..."
        docker-compose down -v
        docker volume prune -f
        echo "✓ System reset complete"
        echo ""
        echo "To rebuild, run: ./00_BUILD_INFRASTRUCTURE.sh"
    else
        echo "Reset cancelled"
    fi
    read -p "Press Enter to continue..."
}

# View all logs
view_all_logs() {
    echo "Viewing logs from all services (last 50 lines each)..."
    echo ""
    echo "=== NAMENODE ==="
    docker logs namenode --tail 50
    echo ""
    echo "=== DATANODE ==="
    docker logs datanode --tail 50
    echo ""
    echo "=== HIVE-SERVER ==="
    docker logs hive-server --tail 50
    echo ""
    echo "=== HIVE-METASTORE ==="
    docker logs hive-metastore --tail 50
    echo ""
    read -p "Press Enter to continue..."
}

# Main loop
while true; do
    show_menu
    
    case $choice in
        1) check_status ;;
        2) start_services ;;
        3) stop_services ;;
        4) restart_services ;;
        5) view_logs ;;
        6) connect_hive ;;
        7) show_tables ;;
        8) count_records ;;
        9) view_sample ;;
        10) list_hdfs ;;
        11) check_storage ;;
        12) fix_permissions ;;
        13) reload_data ;;
        14) export_data ;;
        15) full_reset ;;
        16) view_all_logs ;;
        0) 
            echo "Exiting..."
            exit 0
            ;;
        *)
            echo "Invalid option. Please try again."
            sleep 2
            ;;
    esac
done

