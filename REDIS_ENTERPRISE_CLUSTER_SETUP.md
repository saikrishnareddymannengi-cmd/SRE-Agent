# Redis Enterprise Cluster Setup Complete ✅

## Summary

Your Redis Enterprise 3-node cluster is now **fully configured and running**!

---

## Cluster Status

### ✅ All Nodes Running
- **Node 1** (Master): `redis-enterprise-node1` - Ports: 8443, 9443, 12000-12002
- **Node 2** (Slave): `redis-enterprise-node2` - Ports: 8444, 9444, 12003
- **Node 3** (Slave): `redis-enterprise-node3` - Ports: 8445, 9445, 12004

### ✅ Cluster Configuration
- **Cluster Name**: `cluster.local`
- **Admin Credentials**: 
  - Email: `admin@redis.com`
  - Password: `admin`
- **Status**: All nodes healthy and operational

### ✅ Test Database Created
- **Database Name**: `test-db`
- **Port**: `12000`
- **Memory**: 32MB
- **Sharding**: Enabled (2 shards)
- **Replication**: Enabled
- **Status**: Active

---

## Access Information

### Cluster Manager UI
- **Node 1**: https://localhost:8443
- **Node 2**: https://localhost:8444
- **Node 3**: https://localhost:8445

**Login Credentials**:
- Email: `admin@redis.com`
- Password: `admin`

### REST API
- **Node 1**: https://localhost:9443
- **Node 2**: https://localhost:9444
- **Node 3**: https://localhost:9445

**Authentication**: Basic Auth
- Username: `admin@redis.com`
- Password: `admin`

### Database Connection
- **Endpoint**: `redis://localhost:12000`
- **Internal Endpoint**: `redis-12000.cluster.local:12000`
- **Authentication**: Default user (no password required for default user)

---

## Shard Distribution

The `test-db` database has 2 shards distributed across 3 nodes:

| Shard | Master Node | Replica Node | Slots |
|-------|-------------|--------------|-------|
| Shard 1 | node:1 | node:2 | 0-8191 |
| Shard 2 | node:3 | node:1 | 8192-16383 |

This provides:
- **High Availability**: Each shard has a replica
- **Load Distribution**: Shards spread across all 3 nodes
- **Fault Tolerance**: Can survive single node failure

---

## Quick Commands

### Check Cluster Status
```bash
docker exec redis-enterprise-node1 rladmin status nodes
```

### Check Database Status
```bash
docker exec redis-enterprise-node1 rladmin status databases
```

### Check Shard Distribution
```bash
docker exec redis-enterprise-node1 rladmin status shards db test-db
```

### Connect to Database
```bash
# From host (if redis-cli installed)
redis-cli -h localhost -p 12000

# From container
docker exec redis-enterprise-node1 redis-cli -h localhost -p 12000
```

### Test Database
```bash
docker exec redis-enterprise-node1 redis-cli -h localhost -p 12000 SET test:key "Hello Redis Enterprise"
docker exec redis-enterprise-node1 redis-cli -h localhost -p 12000 GET test:key
```

### REST API Examples
```bash
# Get cluster info
curl -k -u "admin@redis.com:admin" https://localhost:9443/v1/cluster

# List databases
curl -k -u "admin@redis.com:admin" https://localhost:9443/v1/bdbs

# Get database details
curl -k -u "admin@redis.com:admin" https://localhost:9443/v1/bdbs/1
```

---

## Maintenance Mode Testing

### Put Node 2 in Maintenance Mode
```bash
docker exec redis-enterprise-node1 rladmin node 2 maintenance_mode on
```

### Exit Maintenance Mode
```bash
docker exec redis-enterprise-node1 rladmin node 2 maintenance_mode off
```

### Check Node Status
```bash
docker exec redis-enterprise-node1 rladmin status nodes
```

---

## SRE Agent Integration

The SRE Agent can now monitor and troubleshoot this Redis Enterprise cluster:

### Instance Type Detection
The agent will automatically detect this as `redis_enterprise` type and use appropriate tools:
- `get_cluster_info` - Cluster-level information
- `get_database` - Database configuration
- `list_nodes` - Node status
- `list_shards` - Shard distribution
- `get_database_stats` - Performance metrics

### Example Agent Queries
```bash
# Via API
curl -X POST http://localhost:8000/api/v1/threads \
  -H "Content-Type: application/json" \
  -d '{
    "message": "Check the health of my Redis Enterprise cluster",
    "instance_url": "redis://localhost:12000"
  }'
```

---

## Monitoring

### Prometheus Metrics
Redis Enterprise metrics are exposed via the `redis-enterprise-exporter` service:
- **Port**: 9121
- **Endpoint**: http://localhost:9121/metrics

### Grafana Dashboards
Access Grafana at http://localhost:3000 to view Redis Enterprise metrics.

---

## Troubleshooting

### Check Node Health
```bash
docker-compose ps redis-enterprise-node1 redis-enterprise-node2 redis-enterprise-node3
```

### View Node Logs
```bash
docker-compose logs redis-enterprise-node1
docker-compose logs redis-enterprise-node2
docker-compose logs redis-enterprise-node3
```

### Restart Cluster
```bash
docker-compose restart redis-enterprise-node1 redis-enterprise-node2 redis-enterprise-node3
```

### Full Cluster Reset
```bash
# Stop and remove containers
docker-compose stop redis-enterprise-node1 redis-enterprise-node2 redis-enterprise-node3
docker-compose rm -f redis-enterprise-node1 redis-enterprise-node2 redis-enterprise-node3

# Remove volumes (WARNING: This deletes all data)
docker volume rm sre_agent_redis_enterprise_node1_data
docker volume rm sre_agent_redis_enterprise_node2_data
docker volume rm sre_agent_redis_enterprise_node3_data

# Re-run setup script
bash scripts/setup_redis_enterprise_cluster.sh
```

---

## Resource Usage

### Memory Requirements
- Each node: 2-4GB RAM
- Total cluster: ~6-12GB RAM

### Current Usage
- Node 1: 2.66GB free / 4GB total
- Node 2: 2.75GB free / 4GB total
- Node 3: 2.76GB free / 4GB total

---

## Next Steps

1. **Access Cluster Manager UI**: Open https://localhost:8443 in your browser
2. **Test Database Operations**: Use `redis-cli` to test read/write operations
3. **Configure SRE Agent**: Add the cluster as an instance for monitoring
4. **Test Enterprise Features**: Try maintenance mode, shard rebalancing, etc.
5. **Run Enterprise Runbooks**: Test the agent's enterprise troubleshooting capabilities

---

## Configuration Details

### Cluster Settings
- **Cluster FQDN**: `cluster.local`
- **High Availability**: Enabled
- **Replication**: Enabled for all databases
- **Sharding**: Supported (OSS sharding enabled)

### Database Settings
- **Type**: Redis
- **Version**: 8.2.1
- **Modules**: 
  - RedisBloom (bf)
  - RedisSearch (search)
  - RedisTimeSeries (timeseries)
  - RedisJSON (ReJSON)
- **Persistence**: Disabled (for testing)
- **Replication**: Enabled
- **Sharding**: 2 shards with sparse placement

---

## Security Notes

⚠️ **Important**: This is a development/testing setup with default credentials. For production:
- Change default admin password
- Enable TLS/SSL
- Configure proper authentication
- Set up network security
- Enable audit logging

---

## Support

For issues or questions:
1. Check cluster status: `docker exec redis-enterprise-node1 rladmin status`
2. Review logs: `docker-compose logs redis-enterprise-node1`
3. Consult Redis Enterprise documentation
4. Use SRE Agent for automated troubleshooting

---

**Setup Date**: 2025-12-18
**Status**: ✅ Fully Operational






