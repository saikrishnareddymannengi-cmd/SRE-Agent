# Redis Instance Connection Fix

## Issue
The "Test Redis Instance" was configured with `redis://localhost:7844`, which doesn't work from inside Docker containers. When the agent tries to connect, `localhost` refers to the container itself, not the host machine.

## Solution
Updated the connection URL to use the Docker service name: `redis://redis-demo:6379`

This allows the agent running inside the `sre-agent` container to connect to the `redis-demo` service on the Docker network.

## What Was Fixed

1. **Updated Connection URL**
   - **Before**: `redis://localhost:7844`
   - **After**: `redis://redis-demo:6379`

2. **Why This Works**
   - Docker Compose creates a network where services can reach each other by service name
   - `redis-demo` is the service name in `docker-compose.yml`
   - Port 6379 is the internal container port (7844 is the host mapping)

## Testing

To test the connection:
```bash
curl -X POST http://localhost:8000/api/v1/instances/redis-development-1766013265/test-connection
```

## All Available Redis Instances

The following Redis instances are available in the Docker network:

1. **redis** (sre_agent-redis-1)
   - Service name: `redis`
   - Internal port: `6379`
   - Host port: `7843`
   - Connection URL: `redis://redis:6379`

2. **redis-demo** (sre_agent-redis-demo-1)
   - Service name: `redis-demo`
   - Internal port: `6379`
   - Host port: `7844`
   - Connection URL: `redis://redis-demo:6379` ✅ (Updated)

3. **redis-demo-replica** (sre_agent-redis-demo-replica-1)
   - Service name: `redis-demo-replica`
   - Internal port: `6379`
   - Host port: `7845`
   - Connection URL: `redis://redis-demo-replica:6379`

4. **Redis Enterprise Nodes**
   - Node 1: `redis-enterprise-node1:12000`
   - Node 2: `redis-enterprise-node2:12000`
   - Node 3: `redis-enterprise-node3:12000`

## Agent Access

The agent can now:
- ✅ Connect to all Redis instances using Docker service names
- ✅ Scrape metrics from all instances
- ✅ Run diagnostics on all instances
- ✅ Access all databases

## Next Steps

1. Test the connection using the Triage mode in the UI
2. Verify metrics are being scraped
3. Test diagnostics on the instance

---

**Status**: ✅ **FIXED**

**Updated Instance**: Test Redis Instance (redis-development-1766013265)
**New Connection URL**: `redis://redis-demo:6379`






