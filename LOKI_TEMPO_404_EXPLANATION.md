# Loki and Tempo 404 on Root Path - Explanation ✅

## Summary

The 404 error on the root path (`/`) for Loki and Tempo is **expected behavior**. These services don't provide a web UI or root endpoint. They are API-only services that should be accessed through their specific API endpoints.

---

## ✅ Status

- **Loki**: ✅ Running and accessible via API endpoints
- **Tempo**: ✅ Running and accessible via API endpoints
- **Root Path (/)**: Returns 404 (expected - no web UI)

---

## 🔍 Why 404 on Root Path?

Loki and Tempo are **API-only services** - they don't have a web interface like Grafana or Prometheus. Accessing the root path (`http://localhost:3100/` or `http://localhost:3200/`) will return a 404 because there's no root endpoint defined.

This is **normal and expected behavior**.

---

## ✅ Correct Access Methods

### Loki (Port 3100)

**Health Check:**
```bash
curl http://localhost:3100/ready
# Returns: ready
```

**API Endpoints:**
```bash
# Get labels
curl http://localhost:3100/loki/api/v1/labels

# Query logs
curl -G "http://localhost:3100/loki/api/v1/query_range" \
  --data-urlencode 'query={job="promtail"}' \
  --data-urlencode 'start=1' \
  --data-urlencode 'end=999999999999999999'

# Get build info
curl http://localhost:3100/loki/api/v1/status/buildinfo

# Metrics endpoint
curl http://localhost:3100/metrics
```

**Via Grafana:**
- Access Grafana: http://localhost:3001
- Go to **Explore**
- Select **Loki** data source
- Query logs using LogQL

### Tempo (Port 3200)

**Health Check:**
```bash
curl http://localhost:3200/ready
# Returns: ready
```

**API Endpoints:**
```bash
# Search traces
curl http://localhost:3200/api/search

# Get trace by ID
curl http://localhost:3200/api/traces/{traceID}

# Metrics endpoint
curl http://localhost:3200/metrics
```

**Via Grafana:**
- Access Grafana: http://localhost:3001
- Go to **Explore**
- Select **Tempo** data source
- Search traces using TraceQL

---

## 📊 Available Endpoints

### Loki API Endpoints

| Endpoint | Purpose | Example |
|----------|---------|---------|
| `/ready` | Health check | `curl http://localhost:3100/ready` |
| `/metrics` | Prometheus metrics | `curl http://localhost:3100/metrics` |
| `/loki/api/v1/labels` | Get label names | `curl http://localhost:3100/loki/api/v1/labels` |
| `/loki/api/v1/query` | Query logs (instant) | `curl -G "http://localhost:3100/loki/api/v1/query?query={job=\"promtail\"}"` |
| `/loki/api/v1/query_range` | Query logs (range) | See example above |
| `/loki/api/v1/status/buildinfo` | Build information | `curl http://localhost:3100/loki/api/v1/status/buildinfo` |

### Tempo API Endpoints

| Endpoint | Purpose | Example |
|----------|---------|---------|
| `/ready` | Health check | `curl http://localhost:3200/ready` |
| `/metrics` | Prometheus metrics | `curl http://localhost:3200/metrics` |
| `/api/search` | Search traces | `curl http://localhost:3200/api/search` |
| `/api/traces/{traceID}` | Get trace by ID | `curl http://localhost:3200/api/traces/{traceID}` |
| `/api/echo` | Echo test | `curl http://localhost:3200/api/echo` |

---

## 🎯 How to Access Loki and Tempo

### Method 1: Via Grafana (Recommended)

**For Logs (Loki):**
1. Open http://localhost:3001
2. Login: `admin` / `admin`
3. Go to **Explore**
4. Select **Loki** data source
5. Enter LogQL query: `{job="promtail"}`

**For Traces (Tempo):**
1. Open http://localhost:3001
2. Login: `admin` / `admin`
3. Go to **Explore**
4. Select **Tempo** data source
5. Search traces: `{service.name="redis-sre-worker"}`

### Method 2: Via API (Direct)

**Loki:**
```bash
# Query logs
curl -G "http://localhost:3100/loki/api/v1/query_range" \
  --data-urlencode 'query={job="promtail"}' \
  --data-urlencode 'start=1' \
  --data-urlencode 'end=999999999999999999'
```

**Tempo:**
```bash
# Search traces
curl http://localhost:3200/api/search
```

### Method 3: Via Prometheus (Metrics)

Both Loki and Tempo expose Prometheus metrics:
```bash
# Loki metrics
curl http://localhost:3100/metrics

# Tempo metrics
curl http://localhost:3200/metrics
```

---

## ✅ Verification

### Check Services Are Running
```bash
docker-compose ps loki tempo
```

### Test Health Endpoints
```bash
# Loki
curl http://localhost:3100/ready
# Should return: ready

# Tempo
curl http://localhost:3200/ready
# Should return: ready
```

### Test API Endpoints
```bash
# Loki - Get labels
curl http://localhost:3100/loki/api/v1/labels
# Should return: {"status":"success","data":[...]}

# Tempo - Search traces
curl http://localhost:3200/api/search
# Should return: {"traces":[...]}
```

### Verify Grafana Access
```bash
# Check datasources
curl -u "admin:admin" http://localhost:3001/api/datasources | python3 -m json.tool
```

---

## 🔍 Understanding the 404

### Why No Root Path?

1. **API-First Design**: Loki and Tempo are designed as APIs, not web applications
2. **No Web UI**: Unlike Grafana or Prometheus, they don't have a built-in web interface
3. **Grafana Integration**: They're meant to be accessed through Grafana's Explore interface
4. **RESTful API**: All functionality is exposed through specific API endpoints

### What This Means

- ✅ **Services are working correctly** - The 404 is expected
- ✅ **API endpoints are functional** - Use specific endpoints
- ✅ **Grafana integration works** - Access via Grafana UI
- ❌ **No web UI available** - Use Grafana instead

---

## 📝 Quick Reference

### Loki Quick Commands
```bash
# Health check
curl http://localhost:3100/ready

# List labels
curl http://localhost:3100/loki/api/v1/labels

# Query logs (example)
curl -G "http://localhost:3100/loki/api/v1/query_range" \
  --data-urlencode 'query={job="promtail"}' \
  --data-urlencode 'start=1' \
  --data-urlencode 'end=999999999999999999'
```

### Tempo Quick Commands
```bash
# Health check
curl http://localhost:3200/ready

# Search traces
curl http://localhost:3200/api/search

# Get specific trace (replace {traceID})
curl http://localhost:3200/api/traces/{traceID}
```

### Grafana Access
```bash
# Open Grafana
open http://localhost:3001

# Login: admin / admin
# Navigate to Explore
# Select Loki or Tempo data source
```

---

## 🚀 Best Practices

1. **Use Grafana for Visualization**: Access Loki and Tempo through Grafana's Explore interface
2. **Use API for Automation**: Use direct API calls for scripts and automation
3. **Check Health Endpoints**: Use `/ready` endpoints for health checks
4. **Monitor Metrics**: Use `/metrics` endpoints for Prometheus scraping

---

## ⚠️ Important Notes

- **404 on `/` is normal** - These services don't have a root endpoint
- **Use specific API endpoints** - All functionality is via API
- **Access via Grafana** - Best way to interact with logs and traces
- **Services are healthy** - The 404 doesn't indicate a problem

---

## ✅ Verification Checklist

- [x] Loki service running
- [x] Tempo service running
- [x] `/ready` endpoints working
- [x] API endpoints functional
- [x] Grafana datasources configured
- [x] Can access via Grafana Explore
- [x] Metrics endpoints available

---

**Status**: ✅ **LOKI AND TEMPO WORKING CORRECTLY**

**Note**: The 404 on root path is expected behavior. Use API endpoints or access via Grafana.

**Last Updated**: 2025-12-18
**Configuration**: Complete and operational






