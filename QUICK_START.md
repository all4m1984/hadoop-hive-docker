# Quick Start Guide - Hadoop & Hive Setup

## ⚡ 3-Step Setup

### Step 1: Build Infrastructure (~2 minutes)
```bash
cd hadoop-docker
./00_BUILD_INFRASTRUCTURE.sh
```

Wait until you see: `✓ Infrastructure Build Complete!`

---

### Step 2: Create Table & Load Data

#### Option A: Bulk Load (Recommended)
```bash
# Load CSV to HDFS
./04_BULK_LOAD_FROM_CSV.sh

# Create table and load data
./01_CONNECT_TO_HIVE.sh
```

In Hive CLI:
```sql
source /opt/scripts/02_CREATE_CRM_TABLE.hql;
source /opt/scripts/05_LOAD_CSV_TO_TABLE.hql;
exit;
```

#### Option B: Manual Insert (Row by Row)
```bash
./01_CONNECT_TO_HIVE.sh
```

In Hive CLI:
```sql
source /opt/scripts/02_CREATE_CRM_TABLE.hql;
source /opt/scripts/03_INSERT_DATA.hql;
exit;
```

---

### Step 3: Verify & Query
```bash
./01_CONNECT_TO_HIVE.sh
```

In Hive CLI:
```sql
source /opt/scripts/06_VERIFY_AND_QUERY.hql;
```

---

## 🎯 Quick Commands

### Connect to Hive
```bash
./01_CONNECT_TO_HIVE.sh
```

### Common Hive Queries
```sql
-- Count records
SELECT COUNT(*) FROM customer_crm_data;

-- View data
SELECT * FROM customer_crm_data LIMIT 10;

-- By region
SELECT region, COUNT(*) as total FROM customer_crm_data GROUP BY region;

-- Exit Hive
exit;
```

### Access NameNode UI
Open browser: http://localhost:9870

### Stop Services
```bash
docker-compose stop
```

### Restart Services
```bash
docker-compose start
```

### Complete Cleanup
```bash
docker-compose down -v
```

---

## 🐛 Quick Troubleshooting

### Permission Issues
```bash
docker exec namenode hdfs dfs -chmod -R 777 /user/hive/warehouse
docker exec namenode hdfs dfs -chmod -R 777 /tmp
```

### Service Not Ready
```bash
docker-compose restart
sleep 30
```

### View Logs
```bash
docker logs hive-server
docker logs hive-metastore
docker logs namenode
```

---

## 📁 Key Files

- `00_BUILD_INFRASTRUCTURE.sh` - Setup everything
- `01_CONNECT_TO_HIVE.sh` - Connect to Hive CLI
- `02_CREATE_CRM_TABLE.hql` - Create table
- `03_INSERT_DATA.hql` - Insert sample rows
- `04_BULK_LOAD_FROM_CSV.sh` - Load CSV to HDFS
- `05_LOAD_CSV_TO_TABLE.hql` - Load CSV to table
- `06_VERIFY_AND_QUERY.hql` - Verification queries
- `COMPLETE_SETUP_GUIDE.md` - Detailed documentation

---

## ✅ Success Indicators

✓ All containers running: `docker-compose ps`  
✓ NameNode UI accessible: http://localhost:9870  
✓ Can connect to Hive CLI  
✓ Table created: `SHOW TABLES;`  
✓ Data loaded: `SELECT COUNT(*) FROM customer_crm_data;`  

---

**For detailed documentation, see COMPLETE_SETUP_GUIDE.md**

