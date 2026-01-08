# Service Credentials & Access Configuration

## 🔐 Admin Credentials

### Grafana
- **URL**: http://localhost:3001
- **Username**: `admin`
- **Password**: `admin` (set via `GF_SECURITY_ADMIN_PASSWORD=admin` environment variable)
- **Status**: ✅ Service running and healthy

**⚠️ Login Instructions**:
1. Open http://localhost:3001 in your **web browser** (not via API)
2. Username: `admin`
3. Password: `admin`
4. If login fails:
   - Wait 30 seconds after Grafana starts
   - Clear browser cache or use incognito mode
   - Try resetting: `docker-compose exec grafana grafana cli admin reset-admin-password admin`
   - Restart: `docker-compose restart grafana`
   - Wait 30 seconds, then try again

**Note**: API login may fail, but web UI login should work. The environment variable `GF_SECURITY_ADMIN_PASSWORD=admin` sets the password on first startup.

### Prometheus
- **URL**: http://localhost:9090
- **Authentication**: None (public access)
- **Status**: ✅ Accessible

### Loki
- **URL**: http://localhost:3100
- **Authentication**: None (public access)
- **Status**: ✅ Accessible

### Tempo
- **URL**: http://localhost:3200
- **Authentication**: None (public access)
- **Status**: ✅ Accessible

---

## 🔗 SRE Agent Access Configuration

The SRE Agent has been configured with access to all monitoring services:

### Environment Variables (in docker-compose.yml)
```yaml
sre-agent:
  environment:
    - TOOLS_PROMETHEUS_URL=http://prometheus:9090
    - TOOLS_LOKI_URL=http://loki:3100
    - GRAFANA_URL=http://grafana:3000

sre-worker:
  environment:
    - TOOLS_PROMETHEUS_URL=http://prometheus:9090
    - TOOLS_LOKI_URL=http://loki:3100
```

### Verification
✅ SRE Agent can access Prometheus API
✅ SRE Agent can access Loki API
✅ All connections are established

---

## 📊 Prometheus Scraping Status

### Active Targets (Redis Metrics)

| Job | Instance | Health | Status |
|-----|----------|--------|--------|
| `redis` | `redis-exporter:9121` | ✅ UP | Scraping redis-demo metrics |
| `redis` | `redis-exporter-agent:9121` | ✅ UP | Scraping agent Redis metrics |
| `redis` | `redis-enterprise-exporter:9121` | ❌ DOWN | Not running (optional) |

### Other Active Targets

| Job | Instance | Health | Status |
|-----|----------|--------|--------|
| `prometheus` | `localhost:9090` | ✅ UP | Self-monitoring |
| `node` | `node-exporter:9100` | ✅ UP | System metrics |
| `grafana` | `grafana:3000` | ✅ UP | Grafana metrics |
| `loki` | `loki:3100` | ✅ UP | Loki metrics |
| `sre-agent` | `sre-agent:8000` | ✅ UP | Agent metrics |
| `sre-worker` | `sre-worker:9101` | ✅ UP | Worker metrics |
| `pushgateway` | `pushgateway:9091` | ✅ UP | Push metrics |

### Redis Enterprise Targets (Not Running)
- `redis-enterprise-node1:9443` - ❌ DOWN (not started)
- `redis-enterprise-node2:9443` - ❌ DOWN (not started)
- `redis-enterprise-node3:9443` - ❌ DOWN (not started)

---

## 🔍 Redis Metrics Scraping

### Redis Exporter 1 (redis-demo)
- **Port**: 9121
- **Target**: `redis-demo:6379`
- **Status**: ✅ Active
- **Metrics Available**: Yes
- **Sample Metrics**:
  - `redis_connected_clients`
  - `redis_memory_used_bytes`
  - `redis_commands_processed_total`
  - `redis_keyspace_keys`
  - `redis_slowlog_length`

### Redis Exporter 2 (agent Redis)
- **Port**: 9122
- **Target**: `redis:6379` (agent operational DB)
- **Status**: ✅ Active
- **Metrics Available**: Yes

### Verification Commands
```bash
# Check Redis exporter 1
curl http://localhost:9121/metrics | grep redis_

# Check Redis exporter 2
curl http://localhost:9122/metrics | grep redis_

# Check Prometheus targets
curl http://localhost:9090/api/v1/targets | python3 -m json.tool
```

---

## 📈 Grafana Data Sources

All data sources are pre-configured:

### 1. Prometheus
- **Name**: Prometheus
- **URL**: http://prometheus:9090
- **Type**: prometheus
- **Status**: ✅ Configured (Default)

### 2. Loki
- **Name**: Loki
- **URL**: http://loki:3100
- **Type**: loki
- **Status**: ✅ Configured

### 3. Tempo
- **Name**: Tempo
- **URL**: http://tempo:3200
- **Type**: tempo
- **Status**: ✅ Configured

---

## 🛠️ Troubleshooting Login Issues

### Grafana Login
If you cannot login to Grafana:

1. **Reset Password**:
   ```bash
   docker-compose exec grafana grafana-cli admin reset-admin-password admin
   docker-compose restart grafana
   ```

2. **Verify Credentials**:
   - Username: `admin`
   - Password: `admin`

3. **Check Logs**:
   ```bash
   docker-compose logs grafana | grep -i "admin\|login\|auth"
   ```

4. **Clear Browser Cache**: Sometimes browser cache causes issues

### Prometheus Access
Prometheus has no authentication. If you cannot access:

1. **Check Service**:
   ```bash
   curl http://localhost:9090/-/healthy
   ```

2. **Check Port**:
   ```bash
   lsof -i :9090
   ```

### Loki Access
Loki has no authentication. Verify access:

```bash
curl http://localhost:3100/ready
# Should return: ready
```

---

## ✅ Connection Verification

### From Host Machine
```bash
# Grafana
curl http://localhost:3001/api/health

# Prometheus
curl http://localhost:9090/-/healthy

# Loki
curl http://localhost:3100/ready

# Redis Exporters
curl http://localhost:9121/metrics | head -5
curl http://localhost:9122/metrics | head -5
```

### From SRE Agent Container
```bash
# Test Prometheus access
docker-compose exec sre-agent curl http://prometheus:9090/api/v1/query?query=up

# Test Loki access
docker-compose exec sre-agent curl http://loki:3100/ready

# Test Grafana access
docker-compose exec sre-agent curl http://grafana:3000/api/health
```

---

## 📋 Quick Access Summary

| Service | URL | Credentials | Status |
|---------|-----|-------------|--------|
| **Grafana** | http://localhost:3001 | admin / admin | ✅ Ready |
| **Prometheus** | http://localhost:9090 | No auth | ✅ Ready |
| **Loki** | http://localhost:3100 | No auth | ✅ Ready |
| **Tempo** | http://localhost:3200 | No auth | ✅ Ready |
| **Redis Exporter 1** | http://localhost:9121 | No auth | ✅ Active |
| **Redis Exporter 2** | http://localhost:9122 | No auth | ✅ Active |

---

## 🔧 SRE Agent Tool Access

The SRE Agent has access to:

1. **Prometheus Tool Provider**
   - Query metrics
   - Range queries
   - Label queries
   - Access: ✅ Configured

2. **Loki Tool Provider**
   - Search logs
   - Query logs
   - Stream logs
   - Access: ✅ Configured

3. **Redis Command Tool Provider**
   - INFO commands
   - CONFIG commands
   - SLOWLOG
   - CLIENT LIST
   - Access: ✅ Configured (via instance_id)

4. **Host Telemetry Tool Provider**
   - System metrics
   - CPU, Memory, Disk
   - Access: ✅ Configured

---

## 🎯 Next Steps

1. **Login to Grafana**: Use `admin` / `admin`
2. **Explore Dashboards**: Pre-configured dashboards should be available
3. **View Metrics**: Check Prometheus targets at http://localhost:9090/targets
4. **Test Agent Access**: Submit a triage query with instance_id to see metrics in action

---

## 📝 Notes

- Redis Enterprise exporters are optional and not running (require 4GB+ RAM per node)
- All core monitoring services are operational
- SRE Agent has full access to all monitoring tools
- Metrics are being scraped successfully from Redis instances

