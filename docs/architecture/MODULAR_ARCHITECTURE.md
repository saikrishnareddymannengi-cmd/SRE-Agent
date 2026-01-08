# Redis SRE Agent - Modular Architecture & Reusability Guide

## Overview

This document provides a comprehensive guide for understanding the modular architecture of the Redis SRE Agent and how to adapt it for other products (e.g., Kafka, PostgreSQL, MongoDB, etc.). It covers libraries, custom code, component replacement strategies, development timelines, and training requirements.

---

## Table of Contents

1. [Libraries and Dependencies](#libraries-and-dependencies)
2. [Custom Code vs Open Source](#custom-code-vs-open-source)
3. [Component Architecture](#component-architecture)
4. [Reusability for Other Products](#reusability-for-other-products)
5. [Development Timeline Estimates](#development-timeline-estimates)
6. [Component Replacement Guide](#component-replacement-guide)
7. [Training Requirements](#training-requirements)
8. [Example: Kafka SRE Agent](#example-kafka-sre-agent)

---

## Libraries and Dependencies

### Core Framework Libraries

| Library | Version | Purpose | Reusable? |
|---------|---------|---------|-----------|
| **langgraph** | >=0.2.0 | Agent workflow orchestration | ✅ Yes - Core framework |
| **langchain** | >=0.3.25 | LLM integration and tool calling | ✅ Yes - Core framework |
| **langchain-openai** | >=0.2.0 | OpenAI API integration | ✅ Yes - Core framework |
| **openai** | >=1.0.0 | OpenAI client library | ✅ Yes - Core framework |
| **fastapi** | >=0.104.0 | Web API framework | ✅ Yes - Core framework |
| **uvicorn** | >=0.24.0 | ASGI server | ✅ Yes - Core framework |

### Data Storage & Vector Search

| Library | Version | Purpose | Reusable? |
|---------|---------|---------|-----------|
| **redis** | >=4.5.0 | Redis client and operations | ✅ Yes - Core storage |
| **redisvl** | >=0.9.0,<1.0 | Vector search and indexing | ✅ Yes - Core vector search |
| **sentence-transformers** | >=2.2.2 | Embedding generation (fallback) | ✅ Yes - Embeddings |
| **pydocket** | >=0.7.0 | Task queue (Redis-based) | ✅ Yes - Task queue |

### Configuration & Utilities

| Library | Version | Purpose | Reusable? |
|---------|---------|---------|-----------|
| **pydantic** | >=2.0.0 | Data validation and settings | ✅ Yes - Core validation |
| **pydantic-settings** | >=2.0.0 | Settings management | ✅ Yes - Core settings |
| **python-dotenv** | >=1.0.0 | Environment variable loading | ✅ Yes - Core config |
| **cryptography** | >=41.0.0 | Secret encryption | ✅ Yes - Security |
| **click** | >=8.0.0 | CLI framework | ✅ Yes - CLI |

### HTTP & Async

| Library | Version | Purpose | Reusable? |
|---------|---------|---------|-----------|
| **aiohttp** | >=3.8.0 | Async HTTP client | ✅ Yes - HTTP client |
| **httpx** | >=0.25.0 | Async HTTP client | ✅ Yes - HTTP client |
| **websockets** | >=12.0 | WebSocket support | ✅ Yes - Real-time |
| **requests** | >=2.31.0 | Sync HTTP client | ✅ Yes - HTTP client |

### Monitoring & Observability

| Library | Version | Purpose | Reusable? |
|---------|---------|---------|-----------|
| **prometheus-client** | >=0.19.0 | Prometheus metrics | ✅ Yes - Metrics |
| **opentelemetry-api** | >=1.21.0 | Observability framework | ✅ Yes - Observability |
| **opentelemetry-sdk** | >=1.21.0 | OpenTelemetry SDK | ✅ Yes - Observability |
| **prometheus-api-client** | >=0.6.0 | Prometheus query client | ✅ Yes - Metrics |

### Data Processing

| Library | Version | Purpose | Reusable? |
|---------|---------|---------|-----------|
| **beautifulsoup4** | >=4.12.0 | HTML parsing | ✅ Yes - Scraping |
| **markdownify** | >=0.11.6 | HTML to Markdown | ✅ Yes - Scraping |
| **PyPDF2** | >=3.0.0 | PDF parsing | ✅ Yes - Document processing |
| **nbformat** | >=5.9.0 | Jupyter notebook parsing | ✅ Yes - Document processing |

### Development Tools

| Library | Version | Purpose | Reusable? |
|---------|---------|---------|-----------|
| **pytest** | >=7.0.0 | Testing framework | ✅ Yes - Testing |
| **ruff** | >=0.3.0 | Linting | ✅ Yes - Code quality |
| **black** | >=23.0.0 | Code formatting | ✅ Yes - Code quality |
| **mypy** | >=1.8.0 | Type checking | ✅ Yes - Type safety |

---

## Custom Code vs Open Source

### Custom Code (Product-Specific)

These components are **Redis-specific** and need to be replaced for other products:

#### 1. **Tool Providers** (`redis_sre_agent/tools/`)

**Redis-Specific Tools:**
- `tools/diagnostics/redis_command/` - Redis CLI commands (INFO, SLOWLOG, etc.)
- `tools/admin/redis_enterprise/` - Redis Enterprise Admin API
- `tools/cloud/redis_cloud/` - Redis Cloud Management API

**Replacement Required:** ✅ **YES**
- Replace with product-specific diagnostic tools
- Example: For Kafka → `kafka_command`, `kafka_admin_api`, `confluent_cloud_api`

#### 2. **Scrapers** (`redis_sre_agent/pipelines/scraper/`)

**Redis-Specific Scrapers:**
- `scraper/redis_docs.py` - Redis documentation scraper
- `scraper/redis_docs_local.py` - Local Redis docs scraper
- `scraper/redis_kb.py` - Redis knowledge base scraper
- `scraper/redis_cloud_api.py` - Redis Cloud API scraper
- `scraper/runbook_generator.py` - Redis runbook generator

**Replacement Required:** ✅ **YES**
- Replace with product-specific documentation sources
- Example: For Kafka → `kafka_docs.py`, `confluent_docs.py`, `kafka_kb.py`

#### 3. **Prompts** (`redis_sre_agent/agent/prompts.py`)

**Redis-Specific Prompts:**
- `SRE_SYSTEM_PROMPT` - Contains Redis-specific instructions
- Redis Enterprise vs OSS differences
- Redis Cloud management guidance
- Redis command examples

**Replacement Required:** ✅ **YES**
- Replace with product-specific prompts
- Example: For Kafka → Kafka-specific system prompts

#### 4. **Instance Model** (`redis_sre_agent/core/instances.py`)

**Redis-Specific:**
- `RedisInstance` model with Redis-specific fields
- `RedisInstanceType` enum (oss_single, redis_enterprise, redis_cloud)
- Redis connection URL parsing
- Redis Enterprise admin API fields

**Replacement Required:** ✅ **YES**
- Replace with product-specific instance model
- Example: For Kafka → `KafkaInstance` with broker URLs, cluster configs

#### 5. **Router Logic** (`redis_sre_agent/agent/router.py`)

**Redis-Specific:**
- Examples in categorization prompt are Redis-focused
- Instance context detection is Redis-specific

**Replacement Required:** ⚠️ **PARTIAL**
- Core routing logic is reusable
- Update examples and context detection

### Reusable Code (Framework Components)

These components are **framework-level** and can be reused:

#### 1. **Agent Framework** (`redis_sre_agent/agent/`)

**Reusable Components:**
- `langgraph_agent.py` - Core LangGraph workflow (reusable)
- `knowledge_agent.py` - Knowledge-only agent (reusable)
- `router.py` - Routing logic (mostly reusable)
- `helpers.py` - Agent utilities (reusable)
- `models.py` - Data models (mostly reusable)

**Replacement Required:** ❌ **NO** (with minor prompt updates)

#### 2. **Tool Manager** (`redis_sre_agent/tools/manager.py`)

**Reusable Components:**
- Tool provider loading and lifecycle management
- Tool routing and execution
- Provider context management

**Replacement Required:** ❌ **NO** (fully reusable)

#### 3. **Tool Protocols** (`redis_sre_agent/tools/protocols.py`)

**Reusable Components:**
- `ToolProvider` ABC - Base class for all providers
- Protocol definitions (MetricsProvider, LogsProvider, etc.)
- Tool definition schemas

**Replacement Required:** ❌ **NO** (fully reusable)

#### 4. **Pipeline Framework** (`redis_sre_agent/pipelines/`)

**Reusable Components:**
- `orchestrator.py` - Pipeline orchestration (reusable)
- `ingestion/processor.py` - Document processing (reusable)
- `ingestion/deduplication.py` - Deduplication logic (reusable)
- `enrichment/document_enricher.py` - Document enrichment (reusable)

**Replacement Required:** ❌ **NO** (scrapers need replacement, but framework is reusable)

#### 5. **API Framework** (`redis_sre_agent/api/`)

**Reusable Components:**
- `app.py` - FastAPI application setup (reusable)
- `health.py` - Health check endpoints (reusable)
- `tasks.py` - Task management API (reusable)
- `threads.py` - Thread management API (reusable)
- `websockets.py` - WebSocket support (reusable)
- `middleware.py` - Middleware (reusable)

**Replacement Required:** ⚠️ **PARTIAL**
- Core API structure is reusable
- Instance-specific endpoints need updates

#### 6. **Core Infrastructure** (`redis_sre_agent/core/`)

**Reusable Components:**
- `config.py` - Configuration management (reusable)
- `redis.py` - Redis connection and vector search (reusable)
- `encryption.py` - Secret encryption (reusable)
- `keys.py` - Redis key management (reusable)
- `tasks.py` - Task management (reusable)
- `threads.py` - Thread management (reusable)
- `schedules.py` - Schedule management (reusable)

**Replacement Required:** ❌ **NO** (fully reusable)

#### 7. **CLI Framework** (`redis_sre_agent/cli/`)

**Reusable Components:**
- `main.py` - CLI entry point (reusable)
- Command structure and organization (reusable)

**Replacement Required:** ⚠️ **PARTIAL**
- Core CLI framework is reusable
- Product-specific commands need updates

---

## Component Architecture

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                    USER INTERFACE LAYER                         │
│  - Web UI (React/TypeScript)                                    │
│  - CLI (Click-based)                                            │
│  - API (FastAPI)                                                │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    API LAYER (FastAPI)                          │
│  - /api/v1/tasks - Task creation                                │
│  - /api/v1/threads - Thread management                          │
│  - /api/v1/instances - Instance CRUD                            │
│  - /api/v1/knowledge - Knowledge base operations                │
│  - /api/v1/health - Health checks                               │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    AGENT LAYER (LangGraph)                      │
│  ┌──────────────────┐  ┌──────────────────┐                       │
│  │ Router          │  │ Agent Types      │                       │
│  │ - Mode selection│  │ - Triage Agent   │                       │
│  │ - LLM routing   │  │ - Knowledge Agent│                       │
│  └──────────────────┘  └──────────────────┘                       │
│                             │                                     │
│                             ▼                                     │
│  ┌──────────────────────────────────────────┐                  │
│  │ LangGraph Workflow                         │                  │
│  │ - agent_node → tools_node → agent_node     │                  │
│  │ - Recommendation worker                    │                  │
│  │ - Safety & fact corrector                  │                  │
│  └──────────────────────────────────────────┘                  │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    TOOL LAYER (Tool Providers)                  │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐         │
│  │ Diagnostics  │  │ Metrics      │  │ Logs         │         │
│  │ - redis_cli  │  │ - Prometheus  │  │ - Loki       │         │
│  └──────────────┘  └──────────────┘  └──────────────┘         │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐         │
│  │ Knowledge    │  │ Admin APIs   │  │ Cloud APIs   │         │
│  │ - Vector     │  │ - Enterprise │  │ - Redis Cloud│         │
│  │   Search     │  │   Admin      │  │              │         │
│  └──────────────┘  └──────────────┘  └──────────────┘         │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    DATA LAYER                                    │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐         │
│  │ Redis        │  │ Vector Store │  │ Task Queue    │         │
│  │ - Instances  │  │ - Embeddings │  │ - Docket      │         │
│  │ - Threads    │  │ - Chunks     │  │               │         │
│  │ - Tasks      │  │ - Metadata   │  │               │         │
│  └──────────────┘  └──────────────┘  └──────────────┘         │
└─────────────────────────────────────────────────────────────────┘
```

---

## Reusability for Other Products

### Reusability Matrix

| Component | Reusability | Replacement Effort | Notes |
|-----------|-------------|-------------------|-------|
| **Agent Framework** | 90% | Low | Update prompts only |
| **Tool Manager** | 100% | None | Fully reusable |
| **Tool Protocols** | 100% | None | Fully reusable |
| **API Framework** | 85% | Low | Update instance endpoints |
| **Pipeline Framework** | 80% | Medium | Replace scrapers |
| **Core Infrastructure** | 100% | None | Fully reusable |
| **CLI Framework** | 80% | Low | Update commands |
| **Tool Providers** | 0% | High | Complete replacement |
| **Scrapers** | 0% | High | Complete replacement |
| **Prompts** | 10% | High | Product-specific |
| **Instance Model** | 0% | Medium | Product-specific |

### Reusability Score: **~65%**

Approximately **65% of the codebase is reusable** across different products. The remaining **35%** requires product-specific implementation.

---

## Development Timeline Estimates

### Scenario: Building Kafka SRE Agent from Redis SRE Agent

#### Phase 1: Planning & Setup (1-2 weeks)
- **Tasks:**
  - Analyze Kafka architecture and requirements
  - Design Kafka instance model
  - Plan tool provider replacements
  - Set up development environment
- **Effort:** 1-2 weeks
- **Reusable Components:** Project structure, CI/CD, Docker setup

#### Phase 2: Core Replacements (4-6 weeks)
- **Tasks:**
  - Replace `RedisInstance` with `KafkaInstance`
  - Create Kafka diagnostic tools (kafka_command provider)
  - Create Kafka admin API tools (if applicable)
  - Create Confluent Cloud API tools (if applicable)
  - Update prompts with Kafka-specific content
- **Effort:** 4-6 weeks
- **Custom Code:** ~15,000-20,000 lines

#### Phase 3: Scrapers & Knowledge Base (3-4 weeks)
- **Tasks:**
  - Create Kafka documentation scrapers
  - Create Confluent documentation scrapers
  - Create Kafka runbook generator
  - Ingest Kafka documentation into knowledge base
- **Effort:** 3-4 weeks
- **Custom Code:** ~8,000-12,000 lines

#### Phase 4: Integration & Testing (2-3 weeks)
- **Tasks:**
  - Integrate all components
  - End-to-end testing
  - Performance optimization
  - Documentation updates
- **Effort:** 2-3 weeks

#### Phase 5: Training & Fine-tuning (2-3 weeks)
- **Tasks:**
  - Fine-tune prompts based on testing
  - Create training datasets
  - Evaluate agent responses
  - Iterate on improvements
- **Effort:** 2-3 weeks

### **Total Estimated Timeline: 12-18 weeks (3-4.5 months)**

**With a team of 2-3 engineers:**
- 1 Senior Engineer (architecture, core replacements)
- 1-2 Mid-level Engineers (tools, scrapers, testing)

---

## Component Replacement Guide

### Component Replacement Flow Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│              START: New Product SRE Agent                        │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│              STEP 1: Instance Model Replacement                   │
│  File: redis_sre_agent/core/instances.py                        │
│                                                                  │
│  Replace:                                                        │
│  - RedisInstance → ProductInstance                               │
│  - RedisInstanceType enum → ProductInstanceType enum            │
│  - Redis connection URL → Product connection config            │
│  - Redis Enterprise fields → Product admin API fields          │
│                                                                  │
│  Example (Kafka):                                                │
│  - KafkaInstance with broker_urls, cluster_id                   │
│  - KafkaInstanceType: standalone, cluster, confluent_cloud      │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│              STEP 2: Tool Provider Replacement                   │
│  Directory: redis_sre_agent/tools/                              │
│                                                                  │
│  Replace:                                                        │
│  ┌────────────────────────────────────────────────────┐        │
│  │ diagnostics/redis_command/                          │        │
│  │   → diagnostics/kafka_command/                     │        │
│  │   - Replace Redis CLI commands                      │        │
│  │   - Implement Kafka diagnostic commands            │        │
│  │   - Examples: kafka-topics, kafka-consumer-groups  │        │
│  └────────────────────────────────────────────────────┘        │
│                                                                  │
│  ┌────────────────────────────────────────────────────┐        │
│  │ admin/redis_enterprise/                              │        │
│  │   → admin/kafka_admin/ (if applicable)              │        │
│  │   - Replace Redis Enterprise Admin API             │        │
│  │   - Implement Kafka Admin API                       │        │
│  └────────────────────────────────────────────────────┘        │
│                                                                  │
│  ┌────────────────────────────────────────────────────┐        │
│  │ cloud/redis_cloud/                                   │        │
│  │   → cloud/confluent_cloud/ (if applicable)          │        │
│  │   - Replace Redis Cloud API                        │        │
│  │   - Implement Confluent Cloud API                   │        │
│  └────────────────────────────────────────────────────┘        │
│                                                                  │
│  Keep (Reusable):                                                │
│  - tools/knowledge/ - Vector search (reusable)                  │
│  - tools/metrics/prometheus/ - Metrics (reusable)               │
│  - tools/logs/loki/ - Logs (reusable)                           │
│  - tools/utilities/ - Utilities (reusable)                     │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│              STEP 3: Scraper Replacement                         │
│  Directory: redis_sre_agent/pipelines/scraper/                  │
│                                                                  │
│  Replace:                                                        │
│  ┌────────────────────────────────────────────────────┐        │
│  │ scraper/redis_docs.py                              │        │
│  │   → scraper/kafka_docs.py                          │        │
│  │   - Scrape Kafka documentation                      │        │
│  └────────────────────────────────────────────────────┘        │
│                                                                  │
│  ┌────────────────────────────────────────────────────┐        │
│  │ scraper/redis_cloud_api.py                          │        │
│  │   → scraper/confluent_cloud_api.py                 │        │
│  │   - Scrape Confluent Cloud API docs                │        │
│  └────────────────────────────────────────────────────┘        │
│                                                                  │
│  ┌────────────────────────────────────────────────────┐        │
│  │ scraper/runbook_generator.py                       │        │
│  │   → Update prompts for Kafka runbooks              │        │
│  │   - Keep framework, update content                  │        │
│  └────────────────────────────────────────────────────┘        │
│                                                                  │
│  Keep (Reusable):                                                │
│  - scraper/base.py - Base scraper class (reusable)             │
│  - pipelines/orchestrator.py - Orchestration (reusable)         │
│  - pipelines/ingestion/ - Ingestion pipeline (reusable)        │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│              STEP 4: Prompt Updates                               │
│  File: redis_sre_agent/agent/prompts.py                          │
│                                                                  │
│  Replace:                                                        │
│  - SRE_SYSTEM_PROMPT: Update with product-specific content      │
│  - Remove Redis-specific examples                               │
│  - Add product-specific examples                                 │
│  - Update command guidance                                       │
│  - Update instance type handling                                 │
│                                                                  │
│  Example (Kafka):                                                │
│  - Replace "Redis" with "Kafka"                                 │
│  - Replace Redis commands with Kafka commands                   │
│  - Update instance types (standalone, cluster, confluent_cloud) │
│  - Update admin API guidance                                    │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│              STEP 5: Router Updates                               │
│  File: redis_sre_agent/agent/router.py                          │
│                                                                  │
│  Update:                                                         │
│  - Categorization examples (Redis → Product)                    │
│  - Instance context detection (if needed)                       │
│  - Keep core routing logic (reusable)                           │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│              STEP 6: API Endpoint Updates                         │
│  Directory: redis_sre_agent/api/                                │
│                                                                  │
│  Update:                                                         │
│  - api/instances.py: Update instance CRUD for new model         │
│  - Keep: tasks.py, threads.py, health.py (reusable)            │
│  - Keep: knowledge.py, metrics.py (reusable)                    │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│              STEP 7: Configuration Updates                       │
│  File: redis_sre_agent/core/config.py                           │
│                                                                  │
│  Update:                                                         │
│  - Add product-specific settings                                │
│  - Update tool provider defaults                                │
│  - Keep core settings (reusable)                                 │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│              STEP 8: Testing & Validation                         │
│  - Unit tests for new components                                │
│  - Integration tests                                            │
│  - End-to-end workflow tests                                    │
│  - Performance testing                                          │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│              COMPLETE: New Product SRE Agent                      │
└─────────────────────────────────────────────────────────────────┘
```

---

## Training Requirements

### Model Training Approach

The Redis SRE Agent uses **prompt engineering** rather than fine-tuning. However, for optimal performance with a new product, consider:

#### 1. **Prompt Engineering** (Required)
- **Effort:** 2-3 weeks
- **Tasks:**
  - Update system prompts with product-specific knowledge
  - Create product-specific examples
  - Test and iterate on prompts
  - Validate response quality

#### 2. **Knowledge Base Training** (Required)
- **Effort:** 3-4 weeks
- **Tasks:**
  - Ingest product documentation
  - Ingest runbooks and troubleshooting guides
  - Create product-specific runbooks
  - Validate search quality

#### 3. **Fine-tuning (Optional)**
- **Effort:** 4-6 weeks (if needed)
- **Tasks:**
  - Create training dataset from product-specific Q&A
  - Fine-tune base model (if response quality insufficient)
  - Evaluate fine-tuned model
  - A/B testing

### Training Data Requirements

#### For Prompt Engineering:
- Product documentation (comprehensive)
- Runbooks and troubleshooting guides
- Common problem scenarios
- Command reference documentation

#### For Knowledge Base:
- Official product documentation
- Community guides and tutorials
- Internal runbooks
- API reference documentation
- Best practices guides

#### For Fine-tuning (if needed):
- 500-1000 Q&A pairs
- Product-specific troubleshooting scenarios
- Command examples and outputs
- Error messages and resolutions

---

## Example: Kafka SRE Agent

### Component Replacement Map

| Redis Component | Kafka Replacement | Effort |
|----------------|-------------------|--------|
| `RedisInstance` | `KafkaInstance` | Medium |
| `redis_command` provider | `kafka_command` provider | High |
| `redis_enterprise` provider | `kafka_admin` provider | High |
| `redis_cloud` provider | `confluent_cloud` provider | High |
| `redis_docs` scraper | `kafka_docs` scraper | Medium |
| `redis_cloud_api` scraper | `confluent_cloud_api` scraper | Medium |
| Redis prompts | Kafka prompts | Medium |
| Redis router examples | Kafka router examples | Low |

### Kafka-Specific Components to Build

#### 1. **Kafka Instance Model**
```python
class KafkaInstance(BaseModel):
    id: str
    name: str
    broker_urls: List[str]  # ["broker1:9092", "broker2:9092"]
    cluster_id: Optional[str]  # For Confluent Cloud
    environment: str
    instance_type: KafkaInstanceType  # standalone, cluster, confluent_cloud
    zookeeper_urls: Optional[List[str]]  # For older Kafka
    schema_registry_url: Optional[str]  # For Confluent
    admin_api_url: Optional[str]  # For Kafka Admin API
    confluent_cloud_api_key: Optional[SecretStr]
    # ... other Kafka-specific fields
```

#### 2. **Kafka Command Provider**
```python
class KafkaCommandToolProvider(ToolProvider):
    """Kafka diagnostic commands provider."""
    
    Tools:
    - kafka_cli_xxxxxx_list_topics()
    - kafka_cli_xxxxxx_describe_topic(topic_name)
    - kafka_cli_xxxxxx_consumer_groups()
    - kafka_cli_xxxxxx_broker_info()
    - kafka_cli_xxxxxx_lag_analysis()
    # ... Kafka-specific diagnostics
```

#### 3. **Kafka Documentation Scraper**
```python
class KafkaDocsScraper(BaseScraper):
    """Scrape Kafka documentation."""
    
    Sources:
    - https://kafka.apache.org/documentation/
    - https://docs.confluent.io/
    - Local Kafka docs
```

### Reusable Components (No Changes)

- ✅ Agent framework (`langgraph_agent.py`, `knowledge_agent.py`)
- ✅ Tool manager (`manager.py`)
- ✅ Tool protocols (`protocols.py`)
- ✅ Pipeline framework (`orchestrator.py`, `ingestion/`)
- ✅ API framework (most endpoints)
- ✅ Core infrastructure (`config.py`, `redis.py`, `tasks.py`, etc.)
- ✅ Knowledge base tool (`knowledge_base.py`)
- ✅ Prometheus tool (`prometheus/`)
- ✅ Loki tool (`loki/`)

### Development Breakdown

| Phase | Components | Effort | Reusable % |
|-------|-----------|--------|------------|
| **Instance Model** | KafkaInstance, types | 1 week | 30% |
| **Tool Providers** | kafka_command, kafka_admin, confluent_cloud | 4 weeks | 0% |
| **Scrapers** | kafka_docs, confluent_docs | 3 weeks | 20% |
| **Prompts** | Update system prompts | 2 weeks | 10% |
| **Integration** | Testing, validation | 2 weeks | 80% |
| **Total** | | **12 weeks** | **~65% reusable** |

---

## Component Replacement Checklist

### For New Product (e.g., Kafka, PostgreSQL, MongoDB)

#### ✅ Must Replace (Product-Specific)

- [ ] **Instance Model** (`core/instances.py`)
  - [ ] Create `ProductInstance` class
  - [ ] Define `ProductInstanceType` enum
  - [ ] Update connection URL format
  - [ ] Add product-specific fields

- [ ] **Diagnostic Tools** (`tools/diagnostics/`)
  - [ ] Create `product_command` provider
  - [ ] Implement product CLI commands
  - [ ] Add product-specific diagnostics

- [ ] **Admin Tools** (`tools/admin/`)
  - [ ] Create product admin API provider (if applicable)
  - [ ] Implement admin API methods

- [ ] **Cloud Tools** (`tools/cloud/`)
  - [ ] Create cloud provider API client (if applicable)
  - [ ] Implement cloud management methods

- [ ] **Scrapers** (`pipelines/scraper/`)
  - [ ] Create product documentation scraper
  - [ ] Create cloud provider scraper (if applicable)
  - [ ] Update runbook generator prompts

- [ ] **Prompts** (`agent/prompts.py`)
  - [ ] Update `SRE_SYSTEM_PROMPT` with product content
  - [ ] Replace product-specific examples
  - [ ] Update command guidance
  - [ ] Update instance type handling

- [ ] **Router** (`agent/router.py`)
  - [ ] Update categorization examples
  - [ ] Update context detection (if needed)

#### ⚠️ Partial Updates (Framework Reusable)

- [ ] **API Endpoints** (`api/instances.py`)
  - [ ] Update instance CRUD for new model
  - [ ] Keep other endpoints (reusable)

- [ ] **CLI Commands** (`cli/instance.py`)
  - [ ] Update instance commands
  - [ ] Keep other commands (reusable)

- [ ] **Configuration** (`core/config.py`)
  - [ ] Add product-specific settings
  - [ ] Update tool provider defaults

#### ❌ Keep As-Is (Fully Reusable)

- [ ] **Agent Framework** (`agent/langgraph_agent.py`, `knowledge_agent.py`)
- [ ] **Tool Manager** (`tools/manager.py`)
- [ ] **Tool Protocols** (`tools/protocols.py`)
- [ ] **Pipeline Framework** (`pipelines/orchestrator.py`, `ingestion/`)
- [ ] **Core Infrastructure** (`core/redis.py`, `tasks.py`, `threads.py`, etc.)
- [ ] **Knowledge Base Tool** (`tools/knowledge/`)
- [ ] **Metrics Tool** (`tools/metrics/prometheus/`)
- [ ] **Logs Tool** (`tools/logs/loki/`)
- [ ] **Utilities Tool** (`tools/utilities/`)
- [ ] **API Framework** (most of `api/`)

---

## Summary

### Reusability Statistics

- **Fully Reusable:** ~65% of codebase
- **Partially Reusable:** ~20% of codebase (needs updates)
- **Must Replace:** ~15% of codebase (product-specific)

### Development Effort

- **New Product Agent:** 12-18 weeks (3-4.5 months)
- **Team Size:** 2-3 engineers
- **Custom Code:** ~25,000-35,000 lines

### Key Takeaways

1. **Framework is Highly Reusable:** The agent framework, tool manager, and core infrastructure can be reused across products.

2. **Product-Specific Components:** Tool providers, scrapers, and prompts need complete replacement.

3. **Modular Design:** The architecture supports easy component replacement without affecting the core framework.

4. **Training Approach:** Primarily prompt engineering and knowledge base ingestion, with optional fine-tuning.

5. **Cost Reduction:** Reusing ~65% of the codebase significantly reduces development time and cost for new products.

---

**Last Updated:** 2025-12-18






