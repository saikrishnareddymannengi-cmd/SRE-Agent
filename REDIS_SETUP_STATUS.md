# Current Redis Setup Status

## Summary

You currently have **Redis Open Source (OSS) standalone instances** running. A **Redis Enterprise cluster** is configured but **not currently running**.

---

## Currently Running: Redis OSS Standalone Instances

### 1. Agent Redis (Primary Operational Database)
- **Type**: Redis OSS 8.2.1 - Standalone
- **Port**: 7843
- **Mode**: `standalone` (master, no replicas)
- **Purpose**: 
  - Agent operational database
  - Task queue storage (Docket)
  - Thread and conversation state
  - Vector search index (RedisVL)
  - Knowledge base embeddings
- **Status**: ✅ Running and healthy
- **Access**: 
  ```bash
  docker-compose exec redis redis-cli
  # or
  redis-cli -h localhost -p 7843
  ```

### 2. Demo Redis (Testing Target)
- **Type**: Redis OSS 8.2.1 - Standalone
- **Port**: 7844
- **Mode**: `standalone` (master)
- **Purpose**: Target instance for agent monitoring and troubleshooting tests
- **Status**: ✅ Running and healthy
- **Access**: 
  ```bash
  docker-compose exec redis-demo redis-cli
  # or
  redis-cli -h localhost -p 7844
  ```

### 3. Demo Replica (Replication Testing)
- **Type**: Redis OSS 8.2.1 - Standalone (configured as replica)
- **Port**: 7845
- **Mode**: `standalone` (replica of redis-demo)
- **Purpose**: Replication testing scenarios
- **Status**: ✅ Running and healthy
- **Access**: 
  ```bash
  docker-compose exec redis-demo-replica redis-cli
  # or
  redis-cli -h localhost -p 7845
  ```

---

## Available but Not Running: Redis Enterprise Cluster

### Redis Enterprise 3-Node Cluster
- **Type**: Redis Enterprise Software (multi-node cluster)
- **Nodes**: 3 nodes (redis-enterprise-node1, node2, node3)
- **Status**: ⚠️ **Not currently running** (defined in docker-compose.yml but not started)
- **Ports**:
  - Node 1: 
    - Cluster Manager UI: `https://localhost:8443`
    - REST API: `https://localhost:9443`
    - Database: `localhost:12000-12002`
  - Node 2:
    - Cluster Manager UI: `https://localhost:8444`
    - REST API: `https://localhost:9444`
    - Database: `localhost:12003`
  - Node 3:
    - Cluster Manager UI: `https://localhost:8445`
    - REST API: `https://localhost:9445`
    - Database: `localhost:12004`
- **Purpose**: Testing enterprise features and runbooks
- **Resource Requirements**: 
  - Each node: 2-4GB RAM
  - Total: ~6-12GB RAM

### To Start Redis Enterprise Cluster:
```bash
# Start all 3 nodes
docker-compose up -d redis-enterprise-node1 redis-enterprise-node2 redis-enterprise-node3

# Check status
docker-compose ps redis-enterprise-node1 redis-enterprise-node2 redis-enterprise-node3

# Access Cluster Manager UI (after nodes are up)
open https://localhost:8443
```

**Note**: Redis Enterprise requires significant resources and takes 1-2 minutes to fully initialize.

---

## Redis Types Supported by SRE Agent

The agent can work with multiple Redis deployment types:

1. **`oss_single`** - Redis OSS Standalone (what you currently have)
2. **`oss_cluster`** - Redis OSS Cluster Mode
3. **`redis_enterprise`** - Redis Enterprise Software/Cloud
4. **`redis_cloud`** - Redis Cloud (managed service)

The agent automatically detects the instance type and uses appropriate tools:
- **OSS instances**: Standard Redis commands (CONFIG, INFO, etc.)
- **Enterprise instances**: Admin REST API tools (get_cluster_info, get_database, list_nodes, etc.)

---

## Quick Verification Commands

### Check All Running Redis Instances:
```bash
docker-compose ps | grep redis
```

### Test Each Instance:
```bash
# Agent Redis
docker-compose exec redis redis-cli PING

# Demo Redis
docker-compose exec redis-demo redis-cli PING

# Demo Replica
docker-compose exec redis-demo-replica redis-cli PING
```

### Check Instance Types:
```bash
# Agent Redis
docker-compose exec redis redis-cli INFO server | grep redis_mode

# Demo Redis
docker-compose exec redis-demo redis-cli INFO server | grep redis_mode
```

---

## Current Setup Summary

| Instance | Type | Status | Port | Purpose |
|----------|------|--------|------|---------|
| `redis` | OSS Standalone | ✅ Running | 7843 | Agent operations |
| `redis-demo` | OSS Standalone | ✅ Running | 7844 | Testing target |
| `redis-demo-replica` | OSS Standalone (replica) | ✅ Running | 7845 | Replication tests |
| `redis-enterprise-node1` | Enterprise | ⚠️ Not running | 8443/9443/12000 | Enterprise cluster |
| `redis-enterprise-node2` | Enterprise | ⚠️ Not running | 8444/9444/12003 | Enterprise cluster |
| `redis-enterprise-node3` | Enterprise | ⚠️ Not running | 8445/9445/12004 | Enterprise cluster |

---

## Recommendations

1. **For Basic Testing**: Your current OSS standalone instances are sufficient
2. **For Enterprise Testing**: Start the Redis Enterprise cluster if you need to test enterprise-specific features
3. **Resource Considerations**: Redis Enterprise requires significant RAM (6-12GB total), so only start it when needed

---

## Next Steps

If you want to start the Redis Enterprise cluster:
1. Ensure you have enough system resources (RAM)
2. Run: `docker-compose up -d redis-enterprise-node1 redis-enterprise-node2 redis-enterprise-node3`
3. Wait 1-2 minutes for initialization
4. Access Cluster Manager UI at `https://localhost:8443`
5. Use the setup scripts: `scripts/setup_redis_enterprise_cluster.sh`






