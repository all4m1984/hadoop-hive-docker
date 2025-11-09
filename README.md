# Hadoop + Hive Containerized System

Complete Docker-based Hadoop and Hive infrastructure for CRM data processing and analytics.

> **Production-ready setup using bde2020 Docker images with local execution mode for optimal performance on small to medium datasets.**

---

## 🚀 Quick Start

### One-Command Setup (Recommended)
```bash
./RUN_COMPLETE_SETUP.sh
```

**What it does:**
- ✅ Builds Hadoop cluster (NameNode + DataNode)
- ✅ Builds Hive infrastructure (HiveServer2 + Metastore + PostgreSQL)
- ✅ Creates `customer_crm_data` table
- ✅ Loads 100 records from CSV
- ✅ Verifies everything works

**Time:** 3-5 minutes (first run), 1-2 minutes (subsequent runs)

---

### Alternative: Step-by-Step
```bash
# 1. Build infrastructure (~2 min)
./00_BUILD_INFRASTRUCTURE.sh

# 2. Load CSV to HDFS (~30 sec)
./04_BULK_LOAD_FROM_CSV.sh

# 3. Create table and load data
./01_CONNECT_TO_HIVE.sh
```

In Hive CLI:
```sql
source /opt/scripts/02_CREATE_CRM_TABLE.hql;
source /opt/scripts/05_LOAD_CSV_TO_TABLE.hql;
exit;
```

---

## 📁 Script Files

### Infrastructure Scripts
| Script | Purpose |
|--------|---------|
| `RUN_COMPLETE_SETUP.sh` | **One-click setup** - Automates everything |
| `00_BUILD_INFRASTRUCTURE.sh` | Build and start all services |
| `01_CONNECT_TO_HIVE.sh` | Connect to Hive CLI |
| `04_BULK_LOAD_FROM_CSV.sh` | Upload CSV to HDFS |
| `UTILS.sh` | Interactive utility menu |

### Hive SQL Scripts
| Script | Purpose |
|--------|---------|
| `02_CREATE_CRM_TABLE.hql` | Create customer_crm_data table |
| `03_INSERT_DATA.hql` | Insert sample records manually |
| `05_LOAD_CSV_TO_TABLE.hql` | Load CSV into table |
| `06_VERIFY_AND_QUERY.hql` | Verification and sample queries |

### Documentation
| File | Purpose |
|------|---------|
| `QUICK_START.md` | Quick reference guide |
| `COMPLETE_SETUP_GUIDE.md` | Detailed documentation |
| `README.md` | This file |

---

## 🎯 Common Operations

### Start/Stop Services
```bash
docker-compose start    # Start services
docker-compose stop     # Stop services
docker-compose restart  # Restart services
docker-compose ps       # Check status
```

### Connect to Hive
```bash
./01_CONNECT_TO_HIVE.sh
# or
docker exec -it hive-server hive
```

### Run SQL from Host
```bash
docker exec hive-server hive -f /opt/scripts/06_VERIFY_AND_QUERY.hql
docker exec hive-server hive -e "SELECT COUNT(*) FROM customer_crm_data;"
```

### Interactive Utility Menu
```bash
./UTILS.sh
```

---

## 🌐 Service Access

| Service | URL/Port | Purpose |
|---------|----------|---------|
| NameNode UI | http://localhost:9870 | HDFS web interface |
| HiveServer2 | localhost:10000 | Hive JDBC/Thrift |
| Metastore | localhost:9083 | Hive Metastore |

---

## 🗂️ Architecture

```
┌─────────────────────────────────────────┐
│         Docker Compose Stack            │
├─────────────────────────────────────────┤
│                                         │
│  ┌──────────┐      ┌──────────┐       │
│  │ NameNode │◄────►│ DataNode │       │
│  └────┬─────┘      └──────────┘       │
│       │                                │
│  ┌────▼─────────┐  ┌──────────────┐   │
│  │ Hive Server  │◄─┤ Hive         │   │
│  │ (Port 10000) │  │ Metastore    │   │
│  └──────────────┘  │ (PostgreSQL) │   │
│                    └──────────────┘   │
│                                         │
└─────────────────────────────────────────┘
           ▲
           │
      [Your Data]
```

### Services

1. **NameNode**: HDFS master node, manages file system namespace
2. **DataNode**: HDFS worker node, stores actual data blocks
3. **Hive Metastore**: Stores table schemas and metadata (PostgreSQL backend)
4. **HiveServer2**: Hive query execution engine

---

## 📊 Table Schema

**Table Name**: `customer_crm_data`

| Column | Type | Description |
|--------|------|-------------|
| customer_id | STRING | Unique customer identifier |
| email | STRING | Customer email |
| phone | STRING | Customer phone number |
| first_name | STRING | First name |
| last_name | STRING | Last name |
| credit_score | INT | Credit score (300-850) |
| num_dependents | INT | Number of dependents |
| loan_amount | DECIMAL(12,2) | Loan amount |
| application_channel | STRING | mobile/branch/web |
| postal_code | INT | Philippine postal code |
| region | STRING | Philippine region |
| application_date | STRING | Application date |
| approval_date | STRING | Approval date |

---

## 🐛 Troubleshooting

### Services won't start
```bash
docker-compose down -v
docker system prune -f
./00_BUILD_INFRASTRUCTURE.sh
```

### Permission denied errors
```bash
docker exec namenode hdfs dfs -chmod -R 777 /user/hive/warehouse
docker exec namenode hdfs dfs -chmod -R 777 /tmp
```

### Can't connect to Hive
```bash
# Check logs
docker logs hive-server
docker logs hive-metastore

# Restart services
docker-compose restart hive-metastore hive-server
sleep 30
```

### Data not showing
```sql
-- In Hive CLI
MSCK REPAIR TABLE customer_crm_data;
DESCRIBE FORMATTED customer_crm_data;
```

### Check HDFS files
```bash
docker exec namenode hdfs dfs -ls -R /user/hive/warehouse
docker exec namenode hdfs dfs -cat /user/hive/warehouse/customer_crm_data/*
```

---

## 🔧 Advanced Configuration

### Modify Hive Configuration
Edit `hadoop.env` for environment variables or `.hiverc` for session defaults:
```bash
# After editing
docker-compose restart hive-server hive-metastore
sleep 30
```

### Modify Hadoop Configuration
Edit `hadoop.env` for Hadoop settings:
```bash
# After editing
docker-compose restart namenode datanode
sleep 20
```

### Add Custom SQL Scripts
1. Create `.hql` file in this directory
2. Mount in `docker-compose.yml`:
   ```yaml
   volumes:
     - ./your_script.hql:/opt/scripts/your_script.hql
   ```
3. Restart: `docker-compose restart hive-server`
4. Run: `docker exec hive-server /opt/hive/bin/hive -f /opt/scripts/your_script.hql`

---

## 📈 Performance Tips

1. **Use Partitioning** for large datasets:
   ```sql
   CREATE TABLE partitioned_table (...) PARTITIONED BY (region STRING);
   ```

2. **Use Parquet format** for better compression:
   ```sql
   STORED AS PARQUET
   ```

3. **Enable compression**:
   ```sql
   SET hive.exec.compress.output=true;
   SET parquet.compression=SNAPPY;
   ```

4. **Increase container resources** in Docker Desktop settings

---

## 🧹 Cleanup

### Stop services (keep data)
```bash
docker-compose stop
```

### Remove containers (keep data)
```bash
docker-compose down
```

### Complete cleanup (removes all data)
```bash
docker-compose down -v
docker system prune -f
```

---

## 📚 Additional Resources

- [Apache Hive Documentation](https://hive.apache.org/)
- [Apache Hadoop Documentation](https://hadoop.apache.org/)
- [Hive Query Language Reference](https://cwiki.apache.org/confluence/display/Hive/LanguageManual)

---

## 🤝 Support

For issues or questions:
1. Check logs: `./UTILS.sh` → option 5 or 16
2. Review `COMPLETE_SETUP_GUIDE.md` for detailed troubleshooting
3. Check service status: `docker-compose ps`
4. Verify HDFS: http://localhost:9870

---

## ✅ Verification Checklist

- [ ] All 4 containers running: `docker-compose ps`
- [ ] NameNode UI accessible: http://localhost:9870
- [ ] Can connect to Hive: `./01_CONNECT_TO_HIVE.sh`
- [ ] Table exists: `SHOW TABLES;`
- [ ] Data loaded: `SELECT COUNT(*) FROM customer_crm_data;`
- [ ] Queries work: `SELECT * FROM customer_crm_data LIMIT 10;`

---

**Version**: 1.0  
**Last Updated**: November 9, 2025  
**Maintained by**: Data Engineering Team

