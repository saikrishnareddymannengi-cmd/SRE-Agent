# Problem Resolution - Scripts, Commands, and Steps

## Overview

This document explains how the Redis SRE Agent provides recommendations, scripts, and commands to resolve problems when an instance has issues. It covers the complete flow from problem detection to actionable resolution steps.

---

## Table of Contents

1. [Does the Agent Provide Scripts?](#does-the-agent-provide-scripts)
2. [How Recommendations are Generated](#how-recommendations-are-generated)
3. [Where Scripts Come From](#where-scripts-come-from)
4. [Response Format](#response-format)
5. [Example Scenarios](#example-scenarios)

---

## Does the Agent Provide Scripts?

### ✅ **YES** - The Agent Provides Executable Commands and Scripts

The agent provides:
1. **Executable Commands** - Ready-to-run CLI commands
2. **Step-by-Step Instructions** - Detailed procedures
3. **API Examples** - REST API calls with curl examples
4. **Safety Warnings** - Warnings before destructive operations
5. **Citations** - Source documents for traceability

### What the Agent Does NOT Do

- ❌ **Does NOT execute commands automatically** (safety)
- ❌ **Does NOT provide internal tool names** (translates to user-facing commands)
- ❌ **Does NOT guess commands** (only provides commands from knowledge base)

---

## How Recommendations are Generated

### Complete Flow

```
┌─────────────────────────────────────────────────────────────────┐
│                    PROBLEM DETECTED                              │
│  Example: High memory usage, slow queries, connection limits    │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│              AGENT IDENTIFIES PROBLEM                            │
│  Through diagnostic tools:                                        │
│  - redis_cli_xxxxxx_info() → Memory metrics                     │
│  - prometheus_xxxxxx_query() → Time series data                  │
│  - loki_xxxxxx_search() → Error logs                            │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│              RECOMMENDATION WORKER ACTIVATED                      │
│  Location: redis_sre_agent/agent/subgraphs/recommendation_worker.py│
│                                                                  │
│  Input:                                                          │
│  - topic: Problem category (e.g., "memory_optimization")        │
│  - instance: Instance metadata                                   │
│  - evidence: Diagnostic findings                                 │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│              KNOWLEDGE BASE SEARCH (Multiple)                     │
│  Location: redis_sre_agent/tools/knowledge/knowledge_base.py    │
│                                                                  │
│  Searches:                                                        │
│  1. Problem-specific runbooks                                    │
│     Query: "Redis memory optimization"                          │
│     Category: "operational_runbook"                              │
│                                                                  │
│  2. Documentation for commands                                   │
│     Query: "CONFIG SET maxmemory eviction policy"                │
│     Category: "documentation"                                     │
│                                                                  │
│  3. Best practices                                                │
│     Query: "Redis memory best practices production"              │
│     Category: "best_practices"                                   │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│              EVIDENCE COLLECTION                                  │
│  - Gathers relevant chunks from knowledge base                  │
│  - Extracts: commands, steps, thresholds, warnings              │
│  - Organizes by: diagnostic, remediation, prevention            │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│              STRUCTURED RECOMMENDATION GENERATION                │
│  Location: redis_sre_agent/agent/subgraphs/recommendation_worker.py│
│                                                                  │
│  Process:                                                         │
│  ┌────────────────────────────────────────────────────┐         │
│  │ 1. LLM with Structured Output                      │         │
│  │    - Uses Recommendation schema                    │         │
│  │    - Includes evidence from knowledge base        │         │
│  │                                                     │         │
│  │ 2. System Prompt Guidelines:                       │         │
│  │    - Provide clear descriptions                    │         │
│  │    - Include CLI/API examples as plain strings     │         │
│  │    - Use placeholders (<cluster-mgr>, <admin>)    │         │
│  │    - DO NOT include internal tool names            │         │
│  │    - Translate to operator-accessible forms       │         │
│  │                                                     │         │
│  │ 3. Output Schema: Recommendation                   │         │
│  │    {                                                │         │
│  │      "summary": "Brief overview",                   │         │
│  │      "steps": [                                     │         │
│  │        {                                            │         │
│  │          "description": "What to do",              │         │
│  │          "command": "CLI command (optional)",       │         │
│  │          "citations": ["source documents"]          │         │
│  │        }                                            │         │
│  │      ],                                             │         │
│  │      "warnings": ["Safety warnings"]               │         │
│  │    }                                                │         │
│  └────────────────────────────────────────────────────┘         │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│              SAFETY & FACT CORRECTOR                            │
│  Location: redis_sre_agent/agent/subgraphs/safety_fact_corrector.py│
│                                                                  │
│  Validation:                                                     │
│  ┌────────────────────────────────────────────────────┐         │
│  │ 1. Command Safety Check                              │         │
│  │    - No destructive commands (FLUSHALL, etc.)       │         │
│  │    - No production-breaking changes                 │         │
│  │                                                     │         │
│  │ 2. Fact Checking                                     │         │
│  │    - Verify commands against documentation         │         │
│  │    - Check instance_type compatibility             │         │
│  │    - Validate API endpoints                        │         │
│  │                                                     │         │
│  │ 3. Corrections                                       │         │
│  │    - Fix incorrect commands                        │         │
│  │    - Add missing parameters                        │         │
│  │    - Remove incompatible suggestions              │         │
│  └────────────────────────────────────────────────────┘         │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│              FINAL RESPONSE COMPOSITION                          │
│  Location: redis_sre_agent/agent/langgraph_agent.py             │
│  Method: _compose_final_markdown()                              │
│                                                                  │
│  Format: Markdown with sections:                                │
│  - Initial Assessment                                            │
│  - What I'm Seeing                                                │
│  - My Recommendation (with steps and commands)                  │
│  - Supporting Info (citations)                                   │
│  - Safety and Fact Checking (if any)                            │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│              RETURN TO USER                                      │
│  Complete markdown response with executable commands             │
└─────────────────────────────────────────────────────────────────┘
```

---

## Where Scripts Come From

### Source 1: Knowledge Base Runbooks

**Location:** `source_documents/runbooks/` or generated runbooks

**Content:**
- Diagnostic steps with commands
- Remediation procedures
- Prevention strategies
- Monitoring commands

**Example Runbook Content:**
```markdown
## Immediate Remediation

### Option 1: Set Eviction Policy
```bash
redis-cli CONFIG SET maxmemory-policy allkeys-lru
```
# This will automatically evict least recently used keys when memory limit is reached
```

**How Agent Uses It:**
1. Searches knowledge base for relevant runbooks
2. Extracts commands from runbook content
3. Includes in recommendations with citations

### Source 2: Documentation

**Location:** Scraped Redis documentation

**Content:**
- Command reference
- Configuration examples
- Best practices with commands

**Example Documentation Content:**
```markdown
## Memory Configuration

To set memory limit:
```bash
redis-cli CONFIG SET maxmemory 512mb
redis-cli CONFIG SET maxmemory-policy allkeys-lru
```
```

**How Agent Uses It:**
1. Searches documentation for command examples
2. Extracts relevant commands
3. Includes in recommendations

### Source 3: LLM Generation (Based on Knowledge)

**Location:** `redis_sre_agent/agent/subgraphs/recommendation_worker.py`

**Process:**
1. LLM receives evidence from knowledge base
2. LLM generates structured recommendations
3. Commands are based on knowledge base content
4. LLM does NOT invent commands - only formats from sources

**System Prompt:**
```
- Include CLI/API examples as plain strings only when supported by sources
- If sources are insufficient, add an Investigate step instead of guessing
- DO NOT include or suggest any internal agent tool names
- Translate verification and commands to operator-accessible forms only
```

---

## Response Format

### Complete Response Structure

```markdown
## Initial Assessment
Brief summary of the problem and urgency

## What I'm Seeing
Key findings from diagnostics:
- **Memory Usage**: 95% of 512MB limit
- **Eviction Policy**: noeviction (risky)
- **Slow Queries**: 15 queries > 100ms

## My Recommendation

### Immediate Actions
1. **Set eviction policy** to prevent OOM errors
   ```bash
   redis-cli CONFIG SET maxmemory-policy allkeys-lru
   ```
   According to Redis Memory Optimization Guide

2. **Monitor memory usage**
   ```bash
   redis-cli INFO memory | grep used_memory_human
   ```

3. **Check current memory**
   ```bash
   redis-cli CONFIG GET maxmemory
   ```

### Long-term Solutions
1. Increase memory limit or optimize data structures
2. Review and set TTLs on cache keys
3. Consider data archiving for old keys

## Supporting Info
- Based on runbook: Redis Memory Fragmentation Crisis (severity: high)
- From documentation: Redis Memory Optimization Guide

## Safety and Fact Checking
- Verified: CONFIG SET is safe for this instance type
- Warning: Test in staging before production
```

### Command Format

**CLI Commands:**
```bash
redis-cli CONFIG SET maxmemory-policy allkeys-lru
redis-cli INFO memory | grep used_memory_human
```

**API Calls:**
```bash
curl -X GET https://<admin-url>/v1/cluster \
  -u admin@redis.com:<password> \
  -k
```

**Note:** Commands are provided as **plain strings in code blocks** - operators can copy and execute directly.

---

## Example Scenarios

### Scenario 1: High Memory Usage

**Problem Detected:**
- Memory usage: 95% of 512MB
- Eviction policy: noeviction
- Risk: Out-of-memory errors

**Agent Response:**
```markdown
## Initial Assessment
Your Redis instance is at 95% memory capacity with no eviction policy, 
which risks out-of-memory errors.

## What I'm Seeing
- **Memory Usage**: 486 MB / 512 MB (95%)
- **Eviction Policy**: noeviction (no automatic key removal)
- **Keys**: 125,000 keys in db0

## My Recommendation

### Immediate Actions
1. **Set eviction policy** to prevent OOM errors
   ```bash
   redis-cli CONFIG SET maxmemory-policy allkeys-lru
   ```
   This will automatically evict least recently used keys when memory limit is reached.
   According to Redis Memory Optimization Guide

2. **Verify the change**
   ```bash
   redis-cli CONFIG GET maxmemory-policy
   ```
   Should return: "maxmemory-policy" "allkeys-lru"

3. **Monitor memory usage**
   ```bash
   redis-cli INFO memory | grep used_memory_human
   ```

### Long-term Solutions
1. **Increase memory limit** (if possible)
   ```bash
   redis-cli CONFIG SET maxmemory 1gb
   ```

2. **Review and optimize data structures**
   - Use appropriate data types
   - Consider compression for large values

## Supporting Info
- Based on runbook: Redis Memory Fragmentation Crisis (severity: high)
- From documentation: Redis Memory Optimization Guide

## Safety and Fact Checking
- ✅ Verified: CONFIG SET is safe for OSS instances
- ⚠️ Warning: Test in staging before production
- ⚠️ Note: For Redis Enterprise, use Admin API instead of CONFIG SET
```

### Scenario 2: Slow Queries

**Problem Detected:**
- 15 slow queries > 100ms
- High latency on GET operations

**Agent Response:**
```markdown
## Initial Assessment
Your Redis instance has 15 slow queries exceeding 100ms, indicating 
performance issues that need investigation.

## What I'm Seeing
- **Slow Queries**: 15 queries > 100ms
- **Average Latency**: 45ms (higher than normal)
- **Operations/sec**: 2,500

## My Recommendation

### Immediate Actions
1. **View slow query log**
   ```bash
   redis-cli SLOWLOG GET 20
   ```
   This shows the 20 most recent slow queries with details.

2. **Analyze slow queries**
   ```bash
   redis-cli SLOWLOG LEN
   ```
   Check how many slow queries are logged.

3. **Identify problematic keys**
   ```bash
   redis-cli --latency-history -i 1
   ```
   Monitor latency in real-time.

### Diagnostic Steps
1. **Check for large keys**
   ```bash
   redis-cli --bigkeys
   ```
   Identifies keys that might be causing performance issues.

2. **Check memory usage per key**
   ```bash
   redis-cli MEMORY USAGE <key-name>
   ```
   For specific keys identified in slowlog.

### Resolution Steps
1. **Optimize large keys** - Split into smaller keys if possible
2. **Add indexes** - Use appropriate data structures
3. **Review data access patterns** - Consider caching strategies

## Supporting Info
- Based on runbook: Redis Slow Query Analysis (severity: warning)
- From documentation: Redis Performance Optimization Guide

## Safety and Fact Checking
- ✅ Verified: SLOWLOG commands are read-only and safe
- ✅ Verified: --bigkeys is safe for production use
```

### Scenario 3: Connection Limit Issues

**Problem Detected:**
- Max clients: 10,000
- Connected clients: 9,850
- Risk: New connections will be rejected

**Agent Response:**
```markdown
## Initial Assessment
Your Redis instance is approaching the connection limit (9,850/10,000), 
which will cause new connection rejections if not addressed.

## What I'm Seeing
- **Max Clients**: 10,000
- **Connected Clients**: 9,850 (98.5%)
- **Available Connections**: 150
- **Risk**: Connection rejections imminent

## My Recommendation

### Immediate Actions
1. **Check current connection limit**
   ```bash
   redis-cli CONFIG GET maxclients
   ```
   Verify the current limit.

2. **Increase connection limit** (if possible)
   ```bash
   redis-cli CONFIG SET maxclients 20000
   ```
   ⚠️ **Warning**: Ensure system resources can support this increase.

3. **Monitor connections**
   ```bash
   redis-cli INFO clients
   ```
   Check connected_clients and rejected_connections.

### Diagnostic Steps
1. **List all clients**
   ```bash
   redis-cli CLIENT LIST
   ```
   Identify clients and their connection details.

2. **Check for idle connections**
   ```bash
   redis-cli CLIENT LIST | grep idle
   ```
   Find connections that can be closed.

3. **Close idle connections** (if safe)
   ```bash
   redis-cli CLIENT KILL TYPE normal
   ```
   ⚠️ **Warning**: This will disconnect clients. Use with caution.

### Long-term Solutions
1. **Implement connection pooling** in applications
2. **Set appropriate timeouts** to close idle connections
3. **Monitor connection usage** and set alerts

## Supporting Info
- Based on runbook: Redis Connection Limit Exceeded Troubleshooting (severity: critical)
- From documentation: Redis Client Management Guide

## Safety and Fact Checking
- ✅ Verified: CONFIG SET maxclients is safe
- ⚠️ Warning: CLIENT KILL will disconnect clients - use carefully
- ⚠️ Note: For Redis Enterprise, use Admin API for connection management
```

---

## Command Translation

### Internal Tools → User Commands

The agent **translates** internal tool calls to user-facing commands:

**Internal Tool Call:**
```
redis_cli_a3f2b1_info(section="memory")
```

**User-Facing Command:**
```bash
redis-cli INFO memory
```

**Internal Tool Call:**
```
redis_enterprise_ffffa3_get_cluster_info()
```

**User-Facing Command:**
```bash
curl -X GET https://<admin-url>/v1/cluster \
  -u admin@redis.com:<password> \
  -k
```

**System Prompt Guidance:**
```
- DO NOT include or suggest any internal agent tool names
- Translate verification and commands to operator-accessible forms only
- Use: redis-cli, rladmin, Redis Enterprise Admin API (curl), Redis Cloud UI/API
```

---

## Safety Mechanisms

### 1. Safety & Fact Corrector

**Location:** `redis_sre_agent/agent/subgraphs/safety_fact_corrector.py`

**Checks:**
- Command safety (no FLUSHALL, etc.)
- Instance type compatibility
- API endpoint validation
- Parameter correctness

### 2. Warnings in Response

**Format:**
```markdown
⚠️ **Warning**: This command will disconnect clients. Use with caution.
```

**Examples:**
- Destructive operations
- Production impact
- Testing recommendations

### 3. Citations

**Format:**
```markdown
According to Redis Memory Optimization Guide
Based on runbook: Redis Memory Fragmentation Crisis (severity: high)
```

**Purpose:**
- Traceability
- Verification
- Learning resource

---

## Summary

### ✅ What the Agent Provides

1. **Executable Commands** - Ready-to-run CLI commands
2. **Step-by-Step Instructions** - Detailed procedures
3. **API Examples** - REST API calls with curl
4. **Safety Warnings** - Warnings for risky operations
5. **Citations** - Source documents

### 📍 Where Scripts Come From

1. **Knowledge Base Runbooks** - Pre-written runbooks with commands
2. **Documentation** - Official documentation with examples
3. **LLM Generation** - Based on knowledge base (not invented)

### 🔒 Safety Features

1. **Safety & Fact Corrector** - Validates commands
2. **Warnings** - Alerts for risky operations
3. **Citations** - Traceability to sources
4. **No Auto-Execution** - Operator must execute manually

### 🎯 Response Format

- **Markdown** with clear sections
- **Code blocks** for commands
- **Step-by-step** instructions
- **Citations** for sources
- **Warnings** for safety

---

**Last Updated:** 2025-12-18






