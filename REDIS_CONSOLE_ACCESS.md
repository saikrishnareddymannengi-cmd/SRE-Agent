# Redis Console Access Guide

## 🗄️ Available Redis Instances

Your setup has **3 Redis instances** running:

| Instance | Port | Purpose | Access Method |
|----------|------|---------|---------------|
| **redis** | 7843 | Agent operational database | `docker-compose exec redis redis-cli` |
| **redis-demo** | 7844 | Demo/testing Redis | `docker-compose exec redis-demo redis-cli` |
| **redis-demo-replica** | 7845 | Demo replica | `docker-compose exec redis-demo-replica redis-cli` |

---

## 🔧 Access Methods

### Method 1: Docker Compose Exec (Recommended)

**Agent Redis (port 7843)**:
```bash
docker-compose exec redis redis-cli
```

**Demo Redis (port 7844)**:
```bash
docker-compose exec redis-demo redis-cli
```

**Demo Replica (port 7845)**:
```bash
docker-compose exec redis-demo-replica redis-cli
```

### Method 2: Local redis-cli (if installed)

If you have `redis-cli` installed on your host machine:

**Agent Redis**:
```bash
redis-cli -h localhost -p 7843
```

**Demo Redis**:
```bash
redis-cli -h localhost -p 7844
```

**Demo Replica**:
```bash
redis-cli -h localhost -p 7845
```

### Method 3: Docker Run (One-time access)

```bash
# Access agent Redis
docker run -it --rm --network sre_agent_sre-network redis:8.2.1 redis-cli -h redis -p 6379

# Access demo Redis
docker run -it --rm --network sre_agent_sre-network redis:8.2.1 redis-cli -h redis-demo -p 6379
```

---

## 📝 Quick Commands

### Test Connection
```bash
# Test agent Redis
docker-compose exec redis redis-cli ping
# Expected: PONG

# Test demo Redis
docker-compose exec redis-demo redis-cli ping
# Expected: PONG
```

### Basic Redis Commands

Once connected to Redis console:

```redis
# Check server info
INFO

# Check memory
INFO memory

# Check clients
INFO clients

# List all keys
KEYS *

# Get a key value
GET <key>

# Set a key
SET test_key "Hello Redis"

# Check database size
DBSIZE

# Monitor commands in real-time
MONITOR

# Check slowlog
SLOWLOG GET 10

# Exit console
EXIT
```

---

## 🔍 Useful Redis Console Commands

### Check Instance Status
```redis
# Server information
INFO server

# Memory information
INFO memory

# Replication information
INFO replication

# Client information
INFO clients

# Statistics
INFO stats
```

### Key Operations
```redis
# List all keys (use with caution on large databases)
KEYS *

# Count keys
DBSIZE

# Check if key exists
EXISTS <key>

# Get key type
TYPE <key>

# Get key TTL
TTL <key>

# Delete key
DEL <key>
```

### Monitor & Debug
```redis
# Monitor all commands (press Ctrl+C to stop)
MONITOR

# Get slow queries
SLOWLOG GET 10

# Clear slowlog
SLOWLOG RESET

# Get client list
CLIENT LIST

# Get configuration
CONFIG GET *
```

---

## 🎯 Quick Access Scripts

### Access Agent Redis
```bash
#!/bin/bash
docker-compose exec redis redis-cli
```

### Access Demo Redis
```bash
#!/bin/bash
docker-compose exec redis-demo redis-cli
```

### Run Redis Command Directly
```bash
# Get a key value
docker-compose exec redis redis-cli GET mykey

# Set a key
docker-compose exec redis redis-cli SET mykey "value"

# Get info
docker-compose exec redis redis-cli INFO memory
```

---

## 🌐 Web-Based Redis Management (Optional)

### RedisInsight (Redis Official GUI)

You can install RedisInsight for a web-based Redis management interface:

1. **Download RedisInsight**: https://redis.com/redis-enterprise/redis-insight/
2. **Connect to your Redis instances**:
   - Host: `localhost`
   - Port: `7843` (agent), `7844` (demo), or `7845` (replica)
   - No password required (default setup)

### Alternative: Redis Commander (Docker)

Add to docker-compose.yml:
```yaml
redis-commander:
  image: rediscommander/redis-commander:latest
  ports:
    - "8081:8081"
  environment:
    - REDIS_HOSTS=local:redis:6379,demo:redis-demo:6379
  networks:
    - sre-network
```

Then access at: http://localhost:8081

---

## 📊 Check Redis Status

### From Host Machine
```bash
# Check if Redis is running
docker-compose ps redis redis-demo redis-demo-replica

# View Redis logs
docker-compose logs redis
docker-compose logs redis-demo

# Check Redis info
docker-compose exec redis redis-cli INFO server
```

### From Redis Console
```redis
# Once connected, run:
INFO
# This shows comprehensive server information
```

---

## 🔐 Authentication

**Current Setup**: No password required (default development setup)

If you need to add authentication:
1. Edit `monitoring/redis.conf`
2. Add: `requirepass yourpassword`
3. Restart: `docker-compose restart redis`
4. Connect with: `redis-cli -a yourpassword`

---

## 🎯 Recommended Access Method

**For Interactive Use**:
```bash
docker-compose exec redis-demo redis-cli
```

**For Scripting/One-off Commands**:
```bash
docker-compose exec redis-demo redis-cli GET mykey
docker-compose exec redis-demo redis-cli INFO memory
```

---

## 📋 Quick Reference

| Task | Command |
|------|---------|
| **Access Console** | `docker-compose exec redis-demo redis-cli` |
| **Test Connection** | `docker-compose exec redis-demo redis-cli ping` |
| **Get Info** | `docker-compose exec redis-demo redis-cli INFO` |
| **List Keys** | `docker-compose exec redis-demo redis-cli KEYS *` |
| **Monitor** | `docker-compose exec redis-demo redis-cli MONITOR` |
| **Check Memory** | `docker-compose exec redis-demo redis-cli INFO memory` |

---

## ✅ Verification

Test access to all Redis instances:

```bash
# Agent Redis
docker-compose exec redis redis-cli ping
# Should return: PONG

# Demo Redis
docker-compose exec redis-demo redis-cli ping
# Should return: PONG

# Demo Replica
docker-compose exec redis-demo-replica redis-cli ping
# Should return: PONG
```

All Redis instances are accessible via their respective console commands! 🎉






