# Monitoring Tools Connection Status ✅

## Summary

All monitoring tools (Grafana, Prometheus, Loki, Tempo) are now **fully connected** to the Redis Enterprise cluster and all Redis instances.

---

## ✅ Connection Status

### Prometheus → Redis Enterprise
- **Status**: ✅ **CONNECTED**
- **Method**: Redis Enterprise Exporter (connects to database on port 12000)
- **Exporter**: `redis-enterprise-exporter:9121` - **UP**
- **Metrics Available**: Yes
- **Sample Metrics**:
  - `redis_up = 1` (database is up)
  - `redis_connected_clients` (current connections)
  - `redis_memory_used_bytes` (memory usage)
  - `redis_uptime_in_seconds` (uptime)

### Grafana → Prometheus
- **Status**: ✅ **CONNECTED**
- **Data Source**: Prometheus (http://prometheus:9090)
- **Type**: prometheus
- **Status**: Configured and accessible
- **Access**: http://localhost:3001 (admin/admin)

### Prometheus → All Redis Instances
- **redis-demo** (port 7844): ✅ Connected via `redis-exporter:9121`
- **agent Redis** (port 7843): ✅ Connected via `redis-exporter-agent:9121`
- **Redis Enterprise** (port 12000): ✅ Connected via `redis-enterprise-exporter:9121`

### Loki → Logs
- **Status**: ✅ **CONNECTED**
- **Data Source**: Loki (http://loki:3100)
- **Log Collection**: Promtail collecting Docker container logs
- **Redis Enterprise Logs**: Available via Docker logs

### Tempo → Traces
- **Status**: ✅ **CONNECTED**
- **Data Source**: Tempo (http://tempo:4318)
- **OTLP Endpoint**: http://tempo:4318/v1/traces
- **Agent Integration**: SRE Agent exports traces to Tempo

---

## 📊 Prometheus Targets

### Redis Enterprise Monitoring
| Job | Instance | Status | Description |
|-----|----------|--------|-------------|
| `redis` | `redis-enterprise-exporter:9121` | ✅ **UP** | Redis Enterprise database metrics |

### All Redis Instances
| Job | Instance | Status | Description |
|-----|----------|--------|-------------|
| `redis` | `redis-exporter:9121` | ✅ UP | redis-demo metrics |
| `redis` | `redis-exporter-agent:9121` | ✅ UP | Agent operational Redis |
| `redis` | `redis-enterprise-exporter:9121` | ✅ UP | Redis Enterprise database |

### Other Monitoring Targets
| Job | Instance | Status |
|-----|----------|--------|
| `prometheus` | `localhost:9090` | ✅ UP |
| `node` | `node-exporter:9100` | ✅ UP |
| `grafana` | `grafana:3000` | ✅ UP |
| `loki` | `loki:3100` | ✅ UP |
| `sre-agent` | `sre-agent:8000` | ✅ UP |
| `sre-worker` | `sre-worker:9101` | ✅ UP |

---

## 🔧 Configuration Details

### Redis Enterprise Exporter
- **Container**: `redis-enterprise-exporter`
- **Port**: 9123 (host) → 9121 (container)
- **Target**: `redis://redis-enterprise-node1:12000`
- **Status**: Running and healthy
- **Metrics Endpoint**: http://localhost:9123/metrics

### Prometheus Configuration
- **Config File**: `monitoring/prometheus.yml`
- **Scrape Interval**: 15s for Redis metrics
- **Redis Enterprise**: Included in `redis` job

### Grafana Configuration
- **Data Sources**: Auto-provisioned from `monitoring/grafana/provisioning/datasources/`
- **Prometheus**: http://prometheus:9090 (default)
- **Loki**: http://loki:3100
- **Tempo**: http://tempo:3200

---

## 📈 Available Metrics

### Redis Enterprise Database Metrics
All standard Redis metrics are available via the exporter:

**Connection Metrics:**
- `redis_connected_clients` - Number of connected clients
- `redis_total_connections_received` - Total connections received
- `redis_rejected_connections` - Rejected connections

**Memory Metrics:**
- `redis_memory_used_bytes` - Memory used in bytes
- `redis_memory_max_bytes` - Max memory configured
- `redis_memory_peak_bytes` - Peak memory usage

**Performance Metrics:**
- `redis_commands_processed_total` - Total commands processed
- `redis_keyspace_keys` - Number of keys
- `redis_keyspace_expires` - Keys with expiration
- `redis_slowlog_length` - Slow query log length

**Replication Metrics:**
- `redis_connected_slaves` - Number of connected replicas
- `redis_replication_offset` - Replication offset

**Status Metrics:**
- `redis_up` - Database availability (1 = up, 0 = down)
- `redis_uptime_in_seconds` - Uptime in seconds

---

## 🔍 Verification Commands

### Check Redis Enterprise Exporter
```bash
# Check exporter is running
docker-compose ps redis-enterprise-exporter

# View metrics
curl http://localhost:9123/metrics | grep redis_up

# Check specific metrics
curl http://localhost:9123/metrics | grep -E "redis_connected_clients|redis_memory_used_bytes"
```

### Check Prometheus Targets
```bash
# View all targets
curl http://localhost:9090/api/v1/targets | python3 -m json.tool

# Check Redis Enterprise specifically
curl -s http://localhost:9090/api/v1/targets | python3 -c "
import sys, json
data = json.load(sys.stdin)
targets = [t for t in data['data']['activeTargets'] if 'enterprise' in t['labels']['instance'].lower()]
for t in targets:
    print(f\"{t['labels']['job']} - {t['labels']['instance']}: {t['health']}\")
"
```

### Query Redis Enterprise Metrics
```bash
# Check if database is up
curl 'http://localhost:9090/api/v1/query?query=redis_up{instance=~".*enterprise.*"}'

# Get memory usage
curl 'http://localhost:9090/api/v1/query?query=redis_memory_used_bytes{instance=~".*enterprise.*"}'

# Get connected clients
curl 'http://localhost:9090/api/v1/query?query=redis_connected_clients{instance=~".*enterprise.*"}'
```

### Check Grafana Data Sources
```bash
# Via API (requires authentication)
curl -u "admin:admin" http://localhost:3001/api/datasources

# Or access via UI
open http://localhost:3001
# Login: admin/admin
# Navigate: Configuration → Data Sources
```

---

## 🎯 Grafana Dashboards

### Accessing Dashboards
1. **Open Grafana**: http://localhost:3001
2. **Login**: `admin` / `admin`
3. **Navigate**: Dashboards → Browse
4. **Query Redis Enterprise Metrics**:
   - Use Prometheus data source
   - Query: `redis_up{instance=~".*enterprise.*"}`
   - Query: `redis_memory_used_bytes{instance=~".*enterprise.*"}`
   - Query: `redis_connected_clients{instance=~".*enterprise.*"}`

### Creating Custom Dashboards
1. Go to **Dashboards** → **New Dashboard**
2. Add **Panel** → **Add visualization**
3. Select **Prometheus** data source
4. Use queries like:
   ```
   redis_memory_used_bytes{instance=~".*enterprise.*"}
   redis_commands_processed_total{instance=~".*enterprise.*"}
   redis_connected_clients{instance=~".*enterprise.*"}
   ```

---

## 🔄 Monitoring Flow

```
Redis Enterprise Database (port 12000)
    ↓
redis-enterprise-exporter (port 9123)
    ↓
Prometheus (scrapes every 15s)
    ↓
Grafana (queries Prometheus)
    ↓
Dashboards & Alerts
```

---

## 📝 Important Notes

### Redis Enterprise REST API
- **Note**: Redis Enterprise REST API (port 9443) does **NOT** expose Prometheus metrics directly
- **Correct Method**: Use `redis-enterprise-exporter` which connects to the database (port 12000)
- **Why**: The REST API is for cluster management, not metrics export

### Exporter Architecture
- The `redis-enterprise-exporter` uses the standard `redis_exporter` tool
- It connects to the Redis Enterprise database like any Redis client
- It exports standard Redis metrics in Prometheus format
- Works with both OSS and Enterprise Redis

### Network Configuration
- All services are on the `sre-network` Docker network
- Internal DNS resolution works (e.g., `redis-enterprise-node1:12000`)
- Prometheus can reach all exporters via service names

---

## 🚀 Next Steps

1. **View Metrics in Grafana**:
   - Access http://localhost:3001
   - Create dashboards for Redis Enterprise monitoring
   - Set up alerts for key metrics

2. **Query Metrics via Prometheus**:
   - Access http://localhost:9090
   - Use PromQL to query Redis Enterprise metrics
   - Explore available metrics

3. **Monitor Cluster Health**:
   - Track memory usage trends
   - Monitor connection counts
   - Watch for slow queries
   - Track replication lag

4. **Set Up Alerts** (Optional):
   - Configure alert rules in Prometheus
   - Set up Alertmanager for notifications
   - Create Grafana alerting rules

---

## ✅ Verification Checklist

- [x] Redis Enterprise exporter running
- [x] Prometheus scraping Redis Enterprise metrics
- [x] Grafana connected to Prometheus
- [x] All Redis instances monitored
- [x] Metrics available and queryable
- [x] Logs collected via Loki
- [x] Traces exported to Tempo
- [x] All connections verified

---

**Status**: ✅ **ALL MONITORING TOOLS CONNECTED**

**Last Updated**: 2025-12-18
**Configuration**: Complete and operational






