# Knowledge Base Loading Guide

## Current Status

The Redis SRE Agent knowledge base needs to be loaded with Redis documentation. This guide explains how to check the status and load the knowledge base.

---

## Quick Check

### Check if Knowledge Base is Loaded

```bash
# Via CLI
docker-compose exec sre-agent redis-sre-agent knowledge search "memory" --limit 1

# Via API
curl http://localhost:8000/api/v1/knowledge/stats
```

If you see documents/chunks > 0, the knowledge base is loaded.

---

## Load Knowledge Base

### Option 1: Automated Script (Recommended)

```bash
./scripts/load_knowledge_base.sh
```

This script will:
1. ✅ Check if knowledge base is already loaded
2. ✅ Scrape Redis documentation from redis.io
3. ✅ Scrape Redis Knowledge Base articles
4. ✅ Generate sample runbooks
5. ✅ Ingest all documents into the vector knowledge base
6. ✅ Verify the loading was successful

**Time:** 10-30 minutes (depending on network speed)

### Option 2: Manual Steps

#### Step 1: Scrape Documentation

```bash
docker-compose exec sre-agent redis-sre-agent pipeline scrape \
    --scrapers redis_docs redis_kb redis_runbooks
```

Available scrapers:
- `redis_docs` - Scrapes from redis.io/docs
- `redis_kb` - Scrapes from redis.io/kb
- `redis_runbooks` - Generates sample runbooks
- `redis_docs_local` - Scrapes from local redis-docs repo (if cloned)
- `redis_cloud_api` - Scrapes Redis Cloud API docs

#### Step 2: Ingest Documents

```bash
docker-compose exec sre-agent redis-sre-agent pipeline ingest
```

This will:
- Process scraped documents
- Chunk them into smaller pieces
- Generate embeddings
- Index them in Redis vector store

#### Step 3: Verify

```bash
# Test search
docker-compose exec sre-agent redis-sre-agent knowledge search "memory optimization" --limit 5

# Check stats
curl http://localhost:8000/api/v1/knowledge/stats | python3 -m json.tool
```

---

## What Gets Loaded

The knowledge base includes:

1. **Redis Documentation** (redis.io/docs)
   - Getting started guides
   - Command reference
   - Data types
   - Management and operations
   - Redis Enterprise Software docs

2. **Redis Knowledge Base** (redis.io/kb)
   - Troubleshooting articles
   - Best practices
   - Common issues and solutions

3. **SRE Runbooks**
   - Sample operational runbooks
   - Troubleshooting procedures
   - Best practices

---

## Expected Results

After loading, you should see:
- **Documents:** 100-500+ documents
- **Chunks:** 1000-5000+ chunks
- **Storage:** 2-10 MB

---

## Troubleshooting

### Error: "No workers available"
```bash
docker-compose up -d sre-worker
```

### Error: "Redis connection failed"
```bash
docker-compose ps redis
docker-compose up -d redis
```

### Error: "OpenAI API key not set"
Make sure `.env` file has:
```
OPENAI_API_KEY=sk-your-key-here
```

### Knowledge base appears empty after loading
```bash
# Check ingestion logs
docker-compose logs sre-agent | grep -i ingest

# Re-run ingestion
docker-compose exec sre-agent redis-sre-agent pipeline ingest
```

---

## Force Reload

To reload the knowledge base (scrape and ingest again):

```bash
./scripts/load_knowledge_base.sh --force
```

---

## Next Steps

After loading the knowledge base:

1. **Test Knowledge Mode:**
   ```bash
   # Via UI: Go to Knowledge tab and search
   # Via API:
   curl -X POST http://localhost:8000/api/v1/tasks \
     -H "Content-Type: application/json" \
     -d '{"message": "What are Redis best practices?"}'
   ```

2. **Test Triage Mode:**
   The agent will automatically search the knowledge base when providing recommendations.

---

**Last Updated:** 2025-12-18






