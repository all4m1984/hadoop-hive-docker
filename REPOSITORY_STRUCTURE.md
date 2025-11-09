# Repository Structure

Clean, production-ready Hadoop + Hive containerized setup.

---

## 📂 Directory Structure

```
hadoop-docker/
│
├── 🚀 Main Scripts
│   ├── RUN_COMPLETE_SETUP.sh          # ⭐ One-click automated setup
│   ├── 00_BUILD_INFRASTRUCTURE.sh     # Build Hadoop + Hive services
│   ├── 01_CONNECT_TO_HIVE.sh          # Connect to Hive CLI
│   ├── 04_BULK_LOAD_FROM_CSV.sh       # Upload CSV to HDFS
│   └── UTILS.sh                       # Interactive management menu
│
├── 📊 SQL Scripts
│   ├── 02_CREATE_CRM_TABLE.hql        # Create customer_crm_data table
│   ├── 03_INSERT_DATA.hql             # Manual insert (10 samples)
│   ├── 05_LOAD_CSV_TO_TABLE.hql       # Bulk load from CSV
│   └── 06_VERIFY_AND_QUERY.hql        # Verification & sample queries
│
├── ⚙️ Configuration
│   ├── docker-compose.yml             # Docker services configuration
│   ├── hadoop.env                     # Hadoop & Hive environment variables
│   ├── .hiverc                        # Hive CLI auto-configuration
│   ├── .gitignore                     # Git ignore rules
│   └── hive-site.xml                  # Hive site configuration (if exists)
│
├── 📚 Documentation
│   ├── START_HERE.md                  # ⭐ Quick start guide
│   ├── README.md                      # Complete documentation
│   ├── QUICK_START.md                 # Command reference
│   └── COMPLETE_SETUP_GUIDE.md        # Detailed guide with troubleshooting
│
├── 📁 Data
│   └── data_load/
│       └── sample_hadoop_crm_table.csv  # Sample CRM data (100 records)
│
└── 🐳 Docker Configurations (Optional)
    └── docker-hadoop/                 # bde2020 Hadoop Docker files (reference)
```

---

## 🎯 Quick Start

```bash
cd hadoop-docker
./RUN_COMPLETE_SETUP.sh
```

**That's it!** In 3-5 minutes you'll have:
- ✅ Hadoop cluster running
- ✅ Hive infrastructure ready
- ✅ Customer data loaded (100 records)
- ✅ Ready to query

---

## 📝 Key Files Explained

### Scripts

| File | Purpose | When to Use |
|------|---------|-------------|
| `RUN_COMPLETE_SETUP.sh` | Full automated setup | First time or after cleanup |
| `00_BUILD_INFRASTRUCTURE.sh` | Build services only | Manual step-by-step setup |
| `01_CONNECT_TO_HIVE.sh` | Open Hive CLI | Query data interactively |
| `04_BULK_LOAD_FROM_CSV.sh` | Upload CSV to HDFS | Load additional data |
| `UTILS.sh` | Management menu | Ongoing operations |

### SQL Scripts

| File | Purpose | Tables/Data |
|------|---------|-------------|
| `02_CREATE_CRM_TABLE.hql` | Create table schema | Creates `customer_crm_data` |
| `03_INSERT_DATA.hql` | Manual row insert | Inserts 10 sample rows |
| `05_LOAD_CSV_TO_TABLE.hql` | Bulk CSV load | Loads entire CSV file |
| `06_VERIFY_AND_QUERY.hql` | Data validation | Verification queries |

### Configuration

| File | Purpose | Contains |
|------|---------|----------|
| `docker-compose.yml` | Docker orchestration | 5 services configuration |
| `hadoop.env` | Environment variables | Hadoop & Hive settings |
| `.hiverc` | Hive CLI defaults | Auto-loaded on Hive start |
| `.gitignore` | Git exclusions | Ignore runtime data/logs |

---

## 🐳 Docker Services

The setup creates **5 containers**:

1. **namenode** - HDFS master node (Port: 9870)
2. **datanode** - HDFS data storage
3. **hive-server** - HiveServer2 query engine (Port: 10000)
4. **hive-metastore** - Metadata service (Port: 9083)
5. **hive-metastore-postgresql** - PostgreSQL backend

---

## 📊 Data Schema

**Table:** `customer_crm_data`

| Column | Type | Description |
|--------|------|-------------|
| customer_id | STRING | Unique customer ID |
| email | STRING | Email address |
| phone | STRING | Phone number |
| first_name | STRING | First name |
| last_name | STRING | Last name |
| credit_score | INT | Credit score (300-850) |
| num_dependents | INT | Number of dependents |
| loan_amount | DECIMAL(12,2) | Loan amount |
| application_channel | STRING | mobile/branch/web |
| postal_code | INT | Postal code |
| region | STRING | Philippine region |
| application_date | STRING | Application date |
| approval_date | STRING | Approval date |

**Sample Data:** 100 customer records from Philippines

---

## 🔧 Common Operations

### Start/Stop Services
```bash
docker-compose start     # Start
docker-compose stop      # Stop
docker-compose restart   # Restart
```

### Query Data
```bash
# Interactive
./01_CONNECT_TO_HIVE.sh

# One-off query
docker exec hive-server /opt/hive/bin/hive -e "SELECT COUNT(*) FROM customer_crm_data;"
```

### View Logs
```bash
docker logs namenode
docker logs hive-server
docker logs hive-metastore
```

### Complete Reset
```bash
docker-compose down -v   # Remove all data
./RUN_COMPLETE_SETUP.sh  # Rebuild
```

---

## 🚫 What's Excluded (.gitignore)

The following are **excluded from git**:

- `data/` - PostgreSQL database files (runtime)
- `hdfs/` - HDFS data files (runtime)
- `*.log` - Log files
- `.DS_Store` - OS files
- IDE configurations

These are generated at runtime and shouldn't be in version control.

---

## 📚 Documentation Hierarchy

1. **START_HERE.md** - Quick overview (read first!)
2. **README.md** - Complete reference
3. **QUICK_START.md** - Command cheatsheet
4. **COMPLETE_SETUP_GUIDE.md** - Detailed guide with troubleshooting

---

## ✅ Git-Ready Checklist

Before committing:

- [ ] All temporary fix scripts removed ✓
- [ ] `.gitignore` configured ✓
- [ ] Runtime data excluded ✓
- [ ] Documentation clean and updated ✓
- [ ] Scripts are executable ✓
- [ ] Configuration files present ✓

---

## 🎓 For New Users

1. **Clone the repository**
2. **Ensure Docker is running**
3. **Run:** `./RUN_COMPLETE_SETUP.sh`
4. **Wait:** 3-5 minutes
5. **Query:** `./01_CONNECT_TO_HIVE.sh`

That's it! No complex configuration needed.

---

## 🔗 Integration Points

This Hadoop/Hive setup can integrate with:

- **Snowflake** - Use scripts in `../ingestion/`
- **Python** - PyHive, JayDeBeApi
- **Spark** - Hive catalog integration
- **BI Tools** - Connect via JDBC (Port 10000)

---

## 📞 Support

- **Troubleshooting:** See `COMPLETE_SETUP_GUIDE.md`
- **Commands:** See `QUICK_START.md`
- **Management:** Run `./UTILS.sh`

---

**Version:** 1.0  
**Status:** Production-Ready  
**Last Updated:** November 2025

