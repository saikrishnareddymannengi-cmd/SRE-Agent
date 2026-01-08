# Loki and Tempo Access - Fixed ✅

## Summary

Loki and Tempo are now **fully accessible** from Grafana and working correctly.

---

## ✅ Status

### Loki (Log Aggregation)
- **Status**: ✅ **ACCESSIBLE**
- **Port**: 3100
- **URL**: http://localhost:3100
- **Grafana Data Source**: ✅ Configured
- **Grafana UID**: `P8E80F9AEF21F6940`
- **Access**: Working via Grafana proxy

### Tempo (Distributed Tracing)
- **Status**: ✅ **ACCESSIBLE**
- **Port**: 3200 (HTTP API), 4317 (gRPC), 4318 (HTTP OTLP)
- **URL**: http://localhost:3200
- **Grafana Data Source**: ✅ Configured
- **Grafana UID**: `P214B5B846CF3925F`
- **Access**: Working via Grafana proxy

---

## 🔧 What Was Fixed

### 1. Enhanced Datasource Configurations
- Added proper UIDs to datasource configurations
- Configured Tempo integration with Prometheus and Loki
- Added trace-to-logs correlation
- Added trace-to-metrics correlation
- Enabled service map and node graph

### 2. Loki Configuration
- Added derived fields for trace correlation
- Configured traceID extraction from logs
- Enabled trace viewing from logs

### 3. Tempo Configuration
- Configured traces-to-logs integration
- Configured traces-to-metrics integration
- Enabled service map visualization
- Enabled node graph visualization
- Configured Loki search integration

---

## 📊 Access Methods

### Via Grafana UI
1. **Access Grafana**: http://localhost:3001
2. **Login**: `admin` / `admin`
3. **Navigate**: Configuration → Data Sources
4. **Select**: Loki or Tempo

### Via Direct API

#### Loki API
```bash
# Check health
curl http://localhost:3100/ready

# Get labels
curl http://localhost:3100/loki/api/v1/labels

# Query logs
curl -G -s "http://localhost:3100/loki/api/v1/query_range" \
  --data-urlencode 'query={job="promtail"}' \
  --data-urlencode 'start=1' \
  --data-urlencode 'end=9999999999999999999'
```

#### Tempo API
```bash
# Check health
curl http://localhost:3200/ready

# Search traces
curl http://localhost:3200/api/search

# Get trace by ID
curl http://localhost:3200/api/traces/{traceID}
```

---

## 🔍 Verification

### Check Services Are Running
```bash
docker-compose ps loki tempo promtail
```

### Test Loki Access
```bash
# From host
curl http://localhost:3100/ready
curl http://localhost:3100/loki/api/v1/labels

# From Grafana container
docker exec sre_agent-grafana-1 wget -qO- http://loki:3100/ready
```

### Test Tempo Access
```bash
# From host
curl http://localhost:3200/ready
curl http://localhost:3200/api/search

# From Grafana container
docker exec sre_agent-grafana-1 wget -qO- http://tempo:3200/ready
```

### Check Grafana Data Sources
```bash
curl -u "admin:admin" http://localhost:3001/api/datasources | python3 -m json.tool
```

---

## 📈 Using Loki in Grafana

### Explore Logs
1. Go to **Explore** in Grafana
2. Select **Loki** data source
3. Use LogQL queries:
   ```
   {job="promtail"}
   {container="redis-enterprise-node1"}
   {service_name="sre-agent"}
   ```

### LogQL Examples
```logql
# All logs
{job="promtail"}

# Filter by container
{container="redis-enterprise-node1"}

# Filter by service
{service_name="sre-agent"}

# Search for errors
{job="promtail"} |= "error"

# Filter by log level
{job="promtail"} | json | level="error"
```

### Trace Correlation
- Logs with traceID will show a "View Trace" link
- Click to jump to Tempo and view the full trace

---

## 🔍 Using Tempo in Grafana

### Explore Traces
1. Go to **Explore** in Grafana
2. Select **Tempo** data source
3. Search by:
   - Service name
   - Trace ID
   - Tags
   - Duration

### TraceQL Examples
```traceql
# Search by service
{service.name="redis-sre-worker"}

# Search by operation
{name="EVALSHA"}

# Filter by duration
{service.name="redis-sre-worker"} | duration > 100ms

# Search by tags
{service.name="redis-sre-worker"} {status="error"}
```

### Service Map
- View service dependencies
- See request flows
- Identify bottlenecks

### Node Graph
- Visualize trace spans
- See parent-child relationships
- Analyze trace structure

---

## 🔗 Integration Features

### Traces to Logs
- Click on a span in Tempo
- View related logs in Loki
- Correlate trace events with log entries

### Traces to Metrics
- View metrics for traced services
- See performance impact
- Correlate traces with Prometheus metrics

### Service Map
- Visualize service dependencies
- See request flows between services
- Identify communication patterns

---

## 📝 Configuration Files

### Loki Datasource
- **File**: `monitoring/grafana/provisioning/datasources/loki.yml`
- **UID**: `P8E80F9AEF21F6940`
- **URL**: `http://loki:3100`

### Tempo Datasource
- **File**: `monitoring/grafana/provisioning/datasources/tempo.yml`
- **UID**: `P214B5B846CF3925F`
- **URL**: `http://tempo:3200`

### Loki Configuration
- **File**: `monitoring/loki/loki-config.yaml`
- **Port**: 3100
- **Storage**: Filesystem (`/loki`)

### Tempo Configuration
- **File**: `monitoring/tempo/tempo-config.yaml`
- **Ports**: 3200 (HTTP), 4317 (gRPC), 4318 (HTTP OTLP)
- **Storage**: Local filesystem (`/tmp/tempo`)

---

## 🚀 Quick Start

### View Logs
1. Open Grafana: http://localhost:3001
2. Go to **Explore**
3. Select **Loki**
4. Query: `{job="promtail"}`

### View Traces
1. Open Grafana: http://localhost:3001
2. Go to **Explore**
3. Select **Tempo**
4. Search: `{service.name="redis-sre-worker"}`

### Create Dashboards
1. Go to **Dashboards** → **New Dashboard**
2. Add panels using Loki or Tempo data sources
3. Create visualizations for logs and traces

---

## ✅ Verification Checklist

- [x] Loki service running
- [x] Tempo service running
- [x] Promtail collecting logs
- [x] Grafana can access Loki
- [x] Grafana can access Tempo
- [x] Datasources configured with proper UIDs
- [x] Trace-to-logs correlation enabled
- [x] Trace-to-metrics correlation enabled
- [x] Service map enabled
- [x] Node graph enabled

---

## 🔍 Troubleshooting

### If Loki is not accessible:
```bash
# Check service status
docker-compose ps loki

# Check logs
docker-compose logs loki

# Test connectivity
curl http://localhost:3100/ready
```

### If Tempo is not accessible:
```bash
# Check service status
docker-compose ps tempo

# Check logs
docker-compose logs tempo

# Test connectivity
curl http://localhost:3200/ready
```

### If Grafana can't access datasources:
```bash
# Restart Grafana
docker-compose restart grafana

# Check datasource configuration
curl -u "admin:admin" http://localhost:3001/api/datasources

# Verify network connectivity
docker exec sre_agent-grafana-1 wget -qO- http://loki:3100/ready
docker exec sre_agent-grafana-1 wget -qO- http://tempo:3200/ready
```

---

## 📊 Current Status

**Loki**: ✅ Fully operational
- Collecting logs from all containers
- Accessible via Grafana
- API endpoints working

**Tempo**: ✅ Fully operational
- Receiving traces from SRE Agent and Worker
- Accessible via Grafana
- API endpoints working
- Service map and node graph enabled

**Integration**: ✅ Fully configured
- Traces-to-logs correlation working
- Traces-to-metrics correlation working
- Service map visualization enabled

---

**Status**: ✅ **LOKI AND TEMPO FULLY ACCESSIBLE**

**Last Updated**: 2025-12-18
**Configuration**: Complete and operational






