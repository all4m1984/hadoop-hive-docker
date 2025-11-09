# 🚀 START HERE - Hadoop & Hive Setup

## One Command to Rule Them All

```bash
cd hadoop-docker
./RUN_COMPLETE_SETUP.sh
```

**That's it!** This single command will:
- ✅ Build Hadoop + Hive infrastructure
- ✅ Create the customer_crm_data table  
- ✅ Load all 100 records from CSV
- ✅ Verify everything works

**Time Required**: 3-5 minutes

---

## After Setup is Complete

### Query Your Data

```bash
./01_CONNECT_TO_HIVE.sh
```

Then run queries:
```sql
-- How many records?
SELECT COUNT(*) FROM customer_crm_data;

-- Show me the data
SELECT * FROM customer_crm_data LIMIT 10;

-- Customers by region
SELECT region, COUNT(*) FROM customer_crm_data GROUP BY region;
```

### Use the Management Menu

```bash
./UTILS.sh
```

Interactive menu for all operations:
- Service management
- Data queries  
- HDFS operations
- Troubleshooting

### Access Web Interface

Open browser: **http://localhost:9870**

---

## Need More Details?

- **Quick Commands**: `QUICK_START.md`
- **Full Documentation**: `COMPLETE_SETUP_GUIDE.md`
- **Architecture Overview**: `README.md`

---

## Troubleshooting

### Services won't start?
```bash
docker-compose down -v
./00_BUILD_INFRASTRUCTURE.sh
```

### Permission errors?
```bash
docker exec namenode hdfs dfs -chmod -R 777 /user/hive/warehouse
```

### Can't connect to Hive?
```bash
docker-compose restart hive-server hive-metastore
sleep 30
./01_CONNECT_TO_HIVE.sh
```

---

## Project Structure

```
hadoop-docker/
│
├── START_HERE.md                    ← You are here!
├── RUN_COMPLETE_SETUP.sh           ← One-click setup
│
├── Infrastructure Scripts
│   ├── 00_BUILD_INFRASTRUCTURE.sh   
│   ├── 01_CONNECT_TO_HIVE.sh
│   ├── 04_BULK_LOAD_FROM_CSV.sh
│   └── UTILS.sh                     ← Management menu
│
├── Hive SQL Scripts
│   ├── 02_CREATE_CRM_TABLE.hql
│   ├── 03_INSERT_DATA.hql
│   ├── 05_LOAD_CSV_TO_TABLE.hql
│   └── 06_VERIFY_AND_QUERY.hql
│
├── Documentation
│   ├── QUICK_START.md
│   ├── COMPLETE_SETUP_GUIDE.md
│   └── README.md
│
└── Configuration
    ├── docker-compose.yml
    └── hive-site.xml
```

---

## What You're Building

```
Docker Containers
┌─────────────────────────────────────┐
│                                     │
│  📦 NameNode (HDFS Master)         │
│  └─ http://localhost:9870          │
│                                     │
│  📦 DataNode (HDFS Storage)        │
│                                     │
│  📦 Hive Server (Query Engine)     │
│  └─ Port: 10000                    │
│                                     │
│  📦 Hive Metastore (PostgreSQL)    │
│  └─ Port: 9083                     │
│                                     │
└─────────────────────────────────────┘
         ▲
         │
    Your Data: 100 customer records
```

---

## Success Checklist

After running `RUN_COMPLETE_SETUP.sh`, verify:

- [ ] Saw "✓ SETUP COMPLETE!" message
- [ ] All 4 containers running: `docker-compose ps`
- [ ] Can access UI: http://localhost:9870
- [ ] Can connect to Hive: `./01_CONNECT_TO_HIVE.sh`
- [ ] Data loaded: `SELECT COUNT(*) FROM customer_crm_data;` returns 100

---

## Getting Help

1. Check the logs: `docker logs hive-server`
2. Run diagnostics: `./UTILS.sh` → View logs
3. See troubleshooting: `COMPLETE_SETUP_GUIDE.md`

---

**Ready? Let's go!**

```bash
cd hadoop-docker
./RUN_COMPLETE_SETUP.sh
```

🎉

