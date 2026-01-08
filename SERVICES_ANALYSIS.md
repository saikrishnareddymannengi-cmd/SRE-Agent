# Redis SRE Agent - Complete Services Analysis

This document provides a comprehensive analysis of all services, components, and execution steps for the Redis SRE Agent project.

## Table of Contents

1. [Core Application Services](#core-application-services)
2. [Infrastructure Services](#infrastructure-services)
3. [CLI Commands](#cli-commands)
4. [API Endpoints](#api-endpoints)
5. [Background Tasks](#background-tasks)
6. [Execution Guide](#execution-guide)

---

## Core Application Services

### 1. SRE Agent API (`sre-agent`)

**Description:**
The main FastAPI application that provides REST API endpoints for interacting with the Redis SRE Agent. It handles task creation, thread management, instance management, knowledge base operations, and health checks.

**Key Features:**
- RESTful API with OpenAPI documentation
- WebSocket support for real-time updates
- OpenTelemetry tracing integration
- Prometheus metrics exposure
- Multi-threaded conversation management
- Redis instance management
- Knowledge base search and ingestion

**Port:** 8000

**Dependencies:**
- Redis (for state management)
- Prometheus (optional, for metrics)
- OpenAI API (for LLM functionality)

**Configuration:**
- `REDIS_URL`: Redis connection string (default: `redis://redis:6379/0`)
- `OPENAI_API_KEY`: Required for agent functionality
- `TOOLS_PROMETHEUS_URL`: Prometheus endpoint (optional)
- `TOOLS_LOKI_URL`: Loki endpoint (optional)
- `GRAFANA_URL`: Grafana endpoint (optional)
- `OTEL_EXPORTER_OTLP_ENDPOINT`: OpenTelemetry endpoint (optional)

**Execution Steps:**

**Using Docker Compose:**
```bash
# Start all services including API
docker-compose up -d sre-agent

# View logs
docker-compose logs -f sre-agent

# Check health
curl http://localhost:8000/api/v1/health
```

**Local Development:**
```bash
# Install dependencies
uv sync --dev

# Set environment variables
export REDIS_URL=redis://localhost:7843/0
export OPENAI_API_KEY=your-api-key

# Run API server
uv run uvicorn redis_sre_agent.api.app:app --host 0.0.0.0 --port 8000 --reload
```

**API Documentation:**
- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc

---

### 2. SRE Worker (`sre-worker`)

**Description:**
Background worker service that processes asynchronous tasks using Docket (a Redis-based task queue). It handles agent conversation turns, knowledge base operations, scheduled tasks, and document ingestion.

**Key Features:**
- Asynchronous task processing
- Concurrency control (default: 4 concurrent tasks)
- Automatic task retry with exponential backoff
- Scheduled task execution
- Prometheus metrics on port 9101
- OpenTelemetry tracing support

**Dependencies:**
- Redis (for task queue and state)
- OpenAI API (for agent processing)

**Configuration:**
- `REDIS_URL`: Redis connection string
- `OPENAI_API_KEY`: Required for agent functionality
- `OTEL_EXPORTER_OTLP_ENDPOINT`: OpenTelemetry endpoint (optional)

**Execution Steps:**

**Using Docker Compose:**
```bash
# Start worker
docker-compose up -d sre-worker

# View logs
docker-compose logs -f sre-worker

# Check worker metrics
curl http://localhost:9101/metrics
```

**Local Development:**
```bash
# Set environment variables
export REDIS_URL=redis://localhost:7843/0
export OPENAI_API_KEY=your-api-key

# Run worker
uv run redis-sre-agent worker

# Run with custom concurrency
uv run redis-sre-agent worker --concurrency 8
```

**Task Types Processed:**
- `process_agent_turn`: Main agent conversation processing
- `search_knowledge_base`: Knowledge base search operations
- `ingest_sre_document`: Document ingestion
- `scheduler_task`: Scheduled task execution (runs every 30 seconds)

---

### 3. SRE UI (`sre-ui`)

**Description:**
Web-based user interface for interacting with the SRE Agent. Built with modern frontend technologies (React/Vite) and provides a chat interface for agent interactions.

**Port:** 3002

**Dependencies:**
- SRE Agent API (backend)

**Execution Steps:**

**Using Docker Compose:**
```bash
# Start UI
docker-compose up -d sre-ui

# Access UI
open http://localhost:3002
```

**Local Development:**
```bash
# Install dependencies
cd ui && npm ci

# Run development server
npm run dev

# Build for production
npm run build
```

---

## Infrastructure Services

### 4. Redis (Agent Operational Database)

**Description:**
Primary Redis instance used by the SRE Agent for:
- Task queue storage (Docket)
- Thread and conversation state
- Vector search index (RedisVL)
- Instance metadata storage
- Knowledge base embeddings

**Port:** 7843 (mapped from container port 6379)

**Configuration:**
- Config file: `monitoring/redis.conf`
- Data persistence: Docker volume `redis_data`

**Execution Steps:**
```bash
# Start Redis
docker-compose up -d redis

# Connect via CLI
redis-cli -h localhost -p 7843

# Check health
docker-compose exec redis redis-cli ping
```

---

### 5. Redis Demo (`redis-demo`)

**Description:**
Demo Redis instance used for testing and demonstration purposes. This is the target instance that the agent monitors and troubleshoots.

**Port:** 7844

**Execution Steps:**
```bash
# Start demo Redis
docker-compose up -d redis-demo

# Connect and test
redis-cli -h localhost -p 7844
redis-cli -h localhost -p 7844 SET test "Hello World"
redis-cli -h localhost -p 7844 GET test
```

---

### 6. Redis Demo Replica (`redis-demo-replica`)

**Description:**
Replica instance that follows `redis-demo` for replication testing scenarios.

**Port:** 7845

**Execution Steps:**
```bash
# Start replica (automatically follows redis-demo)
docker-compose up -d redis-demo-replica

# Verify replication
redis-cli -h localhost -p 7844 SET key "value"
redis-cli -h localhost -p 7845 GET key  # Should return "value"
```

---

### 7. Redis Enterprise Cluster

**Description:**
Multi-node Redis Enterprise cluster for testing enterprise features and runbooks. Consists of 3 nodes with cluster management UI.

**Components:**
- `redis-enterprise-node1`: Primary node (ports: 8443, 9443, 12000-12002)
- `redis-enterprise-node2`: Secondary node (ports: 8444, 9444, 12003)
- `redis-enterprise-node3`: Tertiary node (ports: 8445, 9445, 12004)

**Ports:**
- Cluster Manager UI: https://localhost:8443 (self-signed cert)
- REST API: https://localhost:9443
- Database ports: 12000-12004

**Execution Steps:**
```bash
# Start all Redis Enterprise nodes
docker-compose up -d redis-enterprise-node1 redis-enterprise-node2 redis-enterprise-node3

# Wait for cluster initialization (60+ seconds)
docker-compose logs -f redis-enterprise-node1

# Access cluster manager
open https://localhost:8443
# Default credentials: admin@redis.com / admin

# Test REST API
curl -k -u admin@redis.com:admin https://localhost:9443/v1/cluster
```

**Note:** Redis Enterprise requires significant resources (4GB RAM per node). Ensure Docker has sufficient memory allocated.

---

### 8. Prometheus

**Description:**
Time-series metrics database that collects and stores metrics from all services. Used for monitoring Redis performance, agent metrics, and system health.

**Port:** 9090

**Configuration:**
- Config file: `monitoring/prometheus.yml`
- Data retention: 200 hours
- Storage: Docker volume `prometheus_data`

**Execution Steps:**
```bash
# Start Prometheus
docker-compose up -d prometheus

# Access UI
open http://localhost:9090

# Query metrics
curl "http://localhost:9090/api/v1/query?query=up"
```

**Scraped Targets:**
- Redis exporters (ports 9121, 9122, 9123)
- Node exporter (port 9100)
- SRE Agent metrics (port 8000/metrics)
- SRE Worker metrics (port 9101)

---

### 9. Grafana

**Description:**
Metrics visualization and dashboard platform. Pre-configured with dashboards for Redis monitoring, agent metrics, and system health.

**Port:** 3001

**Default Credentials:**
- Username: `admin`
- Password: `admin`

**Configuration:**
- Dashboards: `monitoring/grafana/provisioning/dashboards/`
- Data sources: `monitoring/grafana/provisioning/datasources/`

**Execution Steps:**
```bash
# Start Grafana
docker-compose up -d grafana

# Access UI
open http://localhost:3001

# Login and explore dashboards
```

**Pre-configured Dashboards:**
- Redis Performance
- Agent Metrics
- System Health
- Task Queue Status

---

### 10. Loki

**Description:**
Log aggregation system that collects logs from all services. Integrated with Grafana for log visualization.

**Port:** 3100

**Configuration:**
- Config file: `monitoring/loki/loki-config.yaml`
- Storage: Docker volume `loki_data`

**Execution Steps:**
```bash
# Start Loki
docker-compose up -d loki

# Query logs via API
curl "http://localhost:3100/loki/api/v1/query?query={job=\"sre-agent\"}"
```

---

### 11. Promtail

**Description:**
Log shipper that collects logs from Docker containers and sends them to Loki.

**Execution Steps:**
```bash
# Start Promtail (automatically collects logs)
docker-compose up -d promtail

# View logs in Grafana
# Navigate to Grafana > Explore > Loki data source
```

---

### 12. Tempo

**Description:**
Distributed tracing backend that receives OpenTelemetry traces from the SRE Agent and Worker.

**Ports:**
- HTTP API: 3200
- OTLP gRPC: 4317
- OTLP HTTP: 4318

**Configuration:**
- Config file: `monitoring/tempo/tempo-config.yaml`
- Storage: Docker volume `tempo_data`

**Execution Steps:**
```bash
# Start Tempo
docker-compose up -d tempo

# Query traces
curl "http://localhost:3200/api/search?limit=10"

# View traces in Grafana
# Navigate to Grafana > Explore > Tempo data source
```

---

### 13. Redis Exporters

**Description:**
Prometheus exporters that expose Redis metrics for scraping.

**Components:**
- `redis-exporter`: Exports metrics from `redis-demo` (port 9121)
- `redis-exporter-agent`: Exports metrics from agent Redis (port 9122)
- `redis-enterprise-exporter`: Exports metrics from Redis Enterprise (port 9123, optional)

**Execution Steps:**
```bash
# Start exporters
docker-compose up -d redis-exporter redis-exporter-agent

# View metrics
curl http://localhost:9121/metrics
curl http://localhost:9122/metrics
```

---

### 14. Node Exporter

**Description:**
Prometheus exporter for system metrics (CPU, memory, disk, network).

**Port:** 9100

**Execution Steps:**
```bash
# Start node exporter
docker-compose up -d node-exporter

# View metrics
curl http://localhost:9100/metrics
```

---

### 15. Pushgateway

**Description:**
Prometheus push gateway for short-lived jobs to push metrics.

**Port:** 9091

**Execution Steps:**
```bash
# Start pushgateway
docker-compose up -d pushgateway

# Push metrics
echo "test_metric 1" | curl --data-binary @- http://localhost:9091/metrics/job/test_job
```

---

## CLI Commands

The project provides a comprehensive CLI interface via `redis-sre-agent` command.

### Available Commands

#### 1. `worker`
Start the background task worker.

```bash
uv run redis-sre-agent worker [--concurrency N]
```

**Options:**
- `--concurrency, -c`: Number of concurrent tasks (default: 4)

---

#### 2. `thread`
Manage conversation threads.

```bash
# List threads
uv run redis-sre-agent thread list

# Get thread details
uv run redis-sre-agent thread get <thread_id>

# Create thread
uv run redis-sre-agent thread create --user-id <user_id> --session-id <session_id>
```

---

#### 3. `task`
Manage tasks.

```bash
# Get task status
uv run redis-sre-agent task get <task_id>

# List tasks
uv run redis-sre-agent task list
```

---

#### 4. `instance`
Manage Redis instances.

```bash
# List instances
uv run redis-sre-agent instance list

# Create instance
uv run redis-sre-agent instance create \
  --name "Production Redis" \
  --connection-url "redis://localhost:6379" \
  --environment production \
  --usage "Primary cache"

# Get instance
uv run redis-sre-agent instance get <instance_id>

# Update instance
uv run redis-sre-agent instance update <instance_id> --name "New Name"

# Delete instance
uv run redis-sre-agent instance delete <instance_id>
```

---

#### 5. `knowledge`
Manage knowledge base.

```bash
# Search knowledge base
uv run redis-sre-agent knowledge search "Redis memory issues"

# Ingest document
uv run redis-sre-agent knowledge ingest \
  --title "Redis Troubleshooting Guide" \
  --content "..." \
  --source "runbook" \
  --category "troubleshooting"

# Get stats
uv run redis-sre-agent knowledge stats
```

---

#### 6. `pipeline`
Run data ingestion pipelines.

```bash
# Full pipeline (scrape + ingest)
uv run redis-sre-agent pipeline full --scrapers redis_docs_local

# Scrape only
uv run redis-sre-agent pipeline scrape --scrapers redis_docs_local

# Ingest only
uv run redis-sre-agent pipeline ingest
```

---

#### 7. `schedule`
Manage scheduled tasks.

```bash
# List schedules
uv run redis-sre-agent schedule list

# Create schedule
uv run redis-sre-agent schedule create \
  --name "Daily Health Check" \
  --instructions "Check Redis cluster health" \
  --cron "0 9 * * *" \
  --instance-id <instance_id>

# Get schedule
uv run redis-sre-agent schedule get <schedule_id>

# Update schedule
uv run redis-sre-agent schedule update <schedule_id> --cron "0 10 * * *"

# Delete schedule
uv run redis-sre-agent schedule delete <schedule_id>
```

---

#### 8. `query`
Query the agent directly (CLI interface).

```bash
uv run redis-sre-agent query "Check Redis memory usage" --instance-id <instance_id>
```

---

#### 9. `runbook`
Generate and manage runbooks.

```bash
# Generate runbook
uv run redis-sre-agent runbook generate --topic "Redis Memory Issues"
```

---

## API Endpoints

### Health & Metrics

- `GET /api/v1/health` - Detailed health check
- `GET /api/v1/metrics` - Prometheus metrics
- `GET /api/v1/metrics/health` - Metrics health check

### Tasks

- `POST /api/v1/tasks` - Create a new task
- `GET /api/v1/tasks/{task_id}` - Get task status

### Threads

- `GET /api/v1/threads` - List threads
- `POST /api/v1/threads` - Create thread
- `GET /api/v1/threads/{thread_id}` - Get thread details
- `POST /api/v1/threads/{thread_id}/messages` - Send message to thread

### Instances

- `GET /api/v1/instances` - List Redis instances
- `POST /api/v1/instances` - Create instance
- `GET /api/v1/instances/{instance_id}` - Get instance
- `PUT /api/v1/instances/{instance_id}` - Update instance
- `DELETE /api/v1/instances/{instance_id}` - Delete instance
- `POST /api/v1/instances/{instance_id}/test-connection` - Test connection
- `POST /api/v1/instances/test-connection-url` - Test connection URL
- `POST /api/v1/instances/test-admin-api` - Test Redis Enterprise admin API

### Knowledge Base

- `GET /api/v1/knowledge/search` - Search knowledge base
- `POST /api/v1/knowledge/search` - Search (POST)
- `POST /api/v1/knowledge/ingest/document` - Ingest single document
- `POST /api/v1/knowledge/ingest/pipeline` - Start ingestion pipeline
- `POST /api/v1/knowledge/ingest/source-documents` - Ingest from source_documents
- `GET /api/v1/knowledge/jobs` - List ingestion jobs
- `GET /api/v1/knowledge/jobs/{job_id}` - Get job status
- `DELETE /api/v1/knowledge/jobs/{job_id}` - Cancel job
- `GET /api/v1/knowledge/stats` - Get knowledge base statistics
- `GET /api/v1/knowledge/settings` - Get settings
- `PUT /api/v1/knowledge/settings` - Update settings
- `POST /api/v1/knowledge/settings/reset` - Reset settings

### Schedules

- `GET /api/v1/schedules` - List schedules
- `POST /api/v1/schedules` - Create schedule
- `GET /api/v1/schedules/{schedule_id}` - Get schedule
- `PUT /api/v1/schedules/{schedule_id}` - Update schedule
- `DELETE /api/v1/schedules/{schedule_id}` - Delete schedule

### WebSockets

- `WS /api/v1/ws/{thread_id}` - Real-time thread updates

---

## Background Tasks

### 1. `process_agent_turn`

**Description:**
Main task that processes a single agent conversation turn. Routes queries to appropriate agent (Redis-focused or knowledge-only) and executes the LangGraph workflow.

**Parameters:**
- `thread_id`: Conversation thread ID
- `message`: User message
- `context`: Additional context (optional)
- `task_id`: Task ID (optional, auto-generated if not provided)

**Concurrency:** Limited to 1 per thread_id

**Retry:** 3 attempts with 5-second delay

**Execution:**
Automatically queued when:
- API creates a new task via `POST /api/v1/tasks`
- Scheduled task triggers
- CLI submits a query

---

### 2. `search_knowledge_base`

**Description:**
Searches the knowledge base using vector similarity search.

**Parameters:**
- `query`: Search query text
- `category`: Optional category filter
- `limit`: Maximum results (default: 5)
- `distance_threshold`: Optional cosine distance threshold

**Retry:** 2 attempts with 2-second delay

**Execution:**
- Called via API: `GET /api/v1/knowledge/search`
- Called via CLI: `redis-sre-agent knowledge search`
- Called internally by agent during processing

---

### 3. `ingest_sre_document`

**Description:**
Ingests a single document into the knowledge base.

**Parameters:**
- `title`: Document title
- `content`: Document content
- `source`: Source system or file
- `category`: Document category (default: "general")
- `severity`: Severity level (default: "info")
- `product_labels`: Optional product labels

**Retry:** 3 attempts with 2-second delay

**Execution:**
- Called via API: `POST /api/v1/knowledge/ingest/document`
- Called via CLI: `redis-sre-agent knowledge ingest`
- Called during pipeline ingestion

---

### 4. `scheduler_task`

**Description:**
Periodic task that runs every 30 seconds to check for scheduled tasks that need execution.

**Features:**
- Automatic rescheduling (Perpetual with automatic=True)
- Concurrency limit: 1 (only one scheduler runs at a time)
- Deduplication: Prevents duplicate task submissions
- Updates schedule timestamps

**Execution:**
Automatically started when worker starts. No manual intervention needed.

---

## Execution Guide

### Quick Start (Full Stack)

```bash
# 1. Clone and setup
git clone <repo-url>
cd redis-sre-agent

# 2. Install dependencies
uv sync --dev

# 3. Create .env file
cp .env.example .env
# Edit .env with your OPENAI_API_KEY

# 4. Start all services
docker-compose up -d

# 5. Wait for services to be healthy
docker-compose ps

# 6. Check API health
curl http://localhost:8000/api/v1/health

# 7. Access services
# - API: http://localhost:8000
# - UI: http://localhost:3002
# - Grafana: http://localhost:3001 (admin/admin)
# - Prometheus: http://localhost:9090
```

### Development Workflow

```bash
# Terminal 1: Start infrastructure
docker-compose up -d redis prometheus grafana loki tempo

# Terminal 2: Start API (with hot reload)
uv run uvicorn redis_sre_agent.api.app:app --host 0.0.0.0 --port 8000 --reload

# Terminal 3: Start Worker
uv run redis-sre-agent worker

# Terminal 4: Run tests
uv run pytest

# Terminal 5: View logs
docker-compose logs -f
```

### Production Deployment

```bash
# Build images
docker-compose build

# Start services
docker-compose up -d

# Scale workers
docker-compose up -d --scale sre-worker=4

# Monitor
docker-compose logs -f sre-agent sre-worker
```

### Testing Scenarios

```bash
# 1. Create a Redis instance
curl -X POST http://localhost:8000/api/v1/instances \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test Redis",
    "connection_url": "redis://localhost:7844",
    "environment": "test",
    "usage": "testing"
  }'

# 2. Submit a task
curl -X POST http://localhost:8000/api/v1/tasks \
  -H "Content-Type: application/json" \
  -d '{
    "message": "Check Redis memory usage and connections",
    "context": {"instance_id": "<instance_id>"}
  }'

# 3. Check task status
curl http://localhost:8000/api/v1/tasks/<task_id>

# 4. Search knowledge base
curl "http://localhost:8000/api/v1/knowledge/search?query=Redis%20memory%20issues"
```

---

## Service Dependencies

```
┌─────────────┐
│   sre-ui    │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│  sre-agent  │◄──┐
└──────┬──────┘   │
       │          │
       ▼          │
┌─────────────┐  │
│  sre-worker │──┘
└──────┬──────┘
       │
       ▼
┌─────────────┐
│    Redis     │
└──────┬──────┘
       │
       ├──► Prometheus ◄── redis-exporter
       ├──► Loki ◄── promtail
       └──► Tempo (traces)
```

---

## Troubleshooting

### Service Won't Start

1. Check Docker resources (especially for Redis Enterprise)
2. Verify environment variables in `.env`
3. Check port conflicts: `lsof -i :8000`
4. View logs: `docker-compose logs <service-name>`

### Worker Not Processing Tasks

1. Verify Redis connection: `redis-cli -h localhost -p 7843 ping`
2. Check worker logs: `docker-compose logs sre-worker`
3. Verify tasks are queued: Check Redis keys
4. Ensure OpenAI API key is set

### API Errors

1. Check API logs: `docker-compose logs sre-agent`
2. Verify Redis connectivity
3. Check OpenAI API key validity
4. Review OpenAPI docs: http://localhost:8000/docs

### Knowledge Base Issues

1. Verify Redis has RediSearch module
2. Check index exists: `redis-cli -h localhost -p 7843 FT._LIST`
3. Re-index if needed: Run ingestion pipeline

---

## Additional Resources

- **Documentation**: https://redis-applied-ai.github.io/redis-sre-agent/
- **API Docs**: http://localhost:8000/docs (when running)
- **Grafana Dashboards**: http://localhost:3001
- **Project README**: `README.md`
- **Development Guide**: `AGENTS.md`

