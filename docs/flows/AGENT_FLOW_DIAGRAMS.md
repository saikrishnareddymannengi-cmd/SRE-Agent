# Redis SRE Agent - End-to-End Flow Diagrams

## Overview

This document provides comprehensive sequential diagrams for three key scenarios in the Redis SRE Agent system:
1. **Triage Mode Flow** - How prompts route to triage mode
2. **Knowledge Mode Flow** - How prompts route to knowledge mode
3. **Problem Resolution Flow** - How the agent provides recommendations and commands

---

## Scenario 1: Triage Mode Flow

### When Triage Mode is Selected

Triage mode is used when:
- Query requires access to a specific Redis instance
- User provides `instance_id` in context
- Query mentions specific instance diagnostics, monitoring, or troubleshooting
- LLM categorizes query as requiring live system access

### Sequential Flow Diagram

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         USER PROMPT RECEIVED                            │
│  Example: "Check memory usage on my Redis instance"                     │
│  or: "Why is Redis slow? instance_id=redis-development-123"              │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                    API ENDPOINT: POST /api/v1/tasks                      │
│  - Receives: message, context (may include instance_id)                 │
│  - Creates: Task and Thread in Redis                                    │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                    TASK QUEUE (Docket)                                  │
│  - Task queued with status: "queued"                                    │
│  - Worker picks up task                                                 │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│              WORKER: process_agent_turn()                                │
│  - Loads thread state from Redis                                        │
│  - Extracts context (instance_id, user_id, etc.)                        │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                    INSTANCE ID RESOLUTION                                │
│                                                                          │
│  ┌──────────────────────────────────────────────────────────────┐      │
│  │ Check 1: context.get("instance_id")?                         │      │
│  │   YES → Use provided instance_id                             │      │
│  │   NO  → Check 2: thread.context.get("instance_id")?         │      │
│  │          YES → Use thread instance_id                       │      │
│  │          NO  → Check 3: Extract from message?               │      │
│  │                 YES → Create new instance                   │      │
│  │                 NO  → Continue without instance              │      │
│  └──────────────────────────────────────────────────────────────┘      │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                    ROUTING DECISION (router.py)                          │
│                                                                          │
│  ┌──────────────────────────────────────────────────────────────┐      │
│  │ Step 1: Check explicit instance_id in context                │      │
│  │   → If present: REDIS_FOCUSED (TRIAGE MODE)                  │      │
│  │                                                                      │
│  │ Step 2: Check user preferences                                │      │
│  │   → If set: Use preferred agent                              │      │
│  │                                                                      │
│  │ Step 3: LLM Categorization (OpenAI nano model)              │      │
│  │   System Prompt: Categorize as REDIS_FOCUSED or            │      │
│  │                  KNOWLEDGE_ONLY                              │      │
│  │   Query Examples for REDIS_FOCUSED:                          │      │
│  │   - "Check memory usage of my Redis instance"               │      │
│  │   - "Why is Redis slow?"                                     │      │
│  │   - "Show me the slowlog"                                   │      │
│  │   - "Diagnose performance issues"                           │      │
│  │                                                              │      │
│  │   Response: "REDIS_FOCUSED" → TRIAGE MODE                  │      │
│  └──────────────────────────────────────────────────────────────┘      │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│              INITIALIZE REDIS-FOCUSED AGENT                              │
│  - SRELangGraphAgent instance created                                    │
│  - ToolManager loads instance-specific tools:                            │
│    • redis_command (diagnostics)                                        │
│    • prometheus (metrics)                                               │
│    • loki (logs)                                                       │
│    • redis_enterprise_admin (if enterprise)                            │
│    • redis_cloud_api (if cloud)                                        │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                    LANGGRAPH WORKFLOW EXECUTION                          │
│                                                                          │
│  ┌──────────────────────────────────────────────────────────────┐      │
│  │ Entry Point: agent_node                                       │      │
│  │   - Receives: query, conversation_history, context            │      │
│  │   - LLM decides: Continue or Call Tools                       │      │
│  └──────────────────────────────────────────────────────────────┘      │
│                               │                                          │
│                               ▼                                          │
│  ┌──────────────────────────────────────────────────────────────┐      │
│  │ Conditional Edge: should_continue()                           │      │
│  │   - Has tool calls? → tools_node                              │      │
│  │   - No tool calls & done? → END                               │      │
│  │   - Continue? → agent_node (loop)                             │      │
│  └──────────────────────────────────────────────────────────────┘      │
│                               │                                          │
│                               ▼                                          │
│  ┌──────────────────────────────────────────────────────────────┐      │
│  │ tools_node: Execute Tool Calls                                │      │
│  │   Examples:                                                   │      │
│  │   - redis_cli_xxxxxx_info(section="memory")                 │      │
│  │   - prometheus_xxxxxx_query(query="redis_memory_used")      │      │
│  │   - loki_xxxxxx_search(query="error", instance_id=...)       │      │
│  │   - redis_enterprise_xxxxxx_get_cluster_info()               │      │
│  └──────────────────────────────────────────────────────────────┘      │
│                               │                                          │
│                               ▼                                          │
│  ┌──────────────────────────────────────────────────────────────┐      │
│  │ Tool Results → agent_node                                     │      │
│  │   - LLM analyzes results                                      │      │
│  │   - Decides: More tools needed? Or synthesize response?      │      │
│  └──────────────────────────────────────────────────────────────┘      │
│                               │                                          │
│                               ▼                                          │
│  ┌──────────────────────────────────────────────────────────────┐      │
│  │ Recommendation Worker (if problems detected)                  │      │
│  │   - Searches knowledge base for solutions                     │      │
│  │   - Generates structured recommendations                      │      │
│  │   - Includes: steps, commands, citations                      │      │
│  └──────────────────────────────────────────────────────────────┘      │
│                               │                                          │
│                               ▼                                          │
│  ┌──────────────────────────────────────────────────────────────┐      │
│  │ Safety & Fact Corrector                                       │      │
│  │   - Validates recommendations                                 │      │
│  │   - Checks for unsafe commands                                │      │
│  │   - Corrects factual errors                                   │      │
│  └──────────────────────────────────────────────────────────────┘      │
│                               │                                          │
│                               ▼                                          │
│  ┌──────────────────────────────────────────────────────────────┐      │
│  │ Final Response Composition                                    │      │
│  │   - Combines: Initial Assessment                              │      │
│  │              What I'm Seeing                                  │      │
│  │              My Recommendation                                │      │
│  │              Supporting Info                                  │      │
│  │              Safety Notes (if any)                            │      │
│  └──────────────────────────────────────────────────────────────┘      │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                    SAVE RESULTS TO REDIS                                │
│  - Update thread with response                                           │
│  - Save task result                                                      │
│  - Update thread context (messages, metadata)                            │
│  - Status: "completed"                                                   │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                    RETURN RESPONSE TO USER                               │
│  - Response includes:                                                    │
│    • Initial Assessment                                                  │
│    • Diagnostic findings                                                 │
│    • Recommendations with steps                                          │
│    • Commands/scripts to execute                                         │
│    • Citations from knowledge base                                       │
└─────────────────────────────────────────────────────────────────────────┘
```

### Key Decision Points

1. **Instance ID Resolution** (3 checks)
   - Context → Thread → Message extraction

2. **Routing Logic** (3 steps)
   - Explicit instance_id → User preference → LLM categorization

3. **Tool Selection**
   - Based on instance_type (oss_single, redis_enterprise, redis_cloud)
   - Loads appropriate diagnostic tools

4. **Workflow Iteration**
   - Continues until max_iterations or agent decides to END
   - Each iteration may call multiple tools

---

## Scenario 2: Knowledge Mode Flow

### When Knowledge Mode is Selected

Knowledge mode is used when:
- Query seeks general knowledge, best practices, or guidance
- No instance_id provided and query doesn't require instance access
- Query asks about concepts, documentation, or methodologies
- LLM categorizes query as general knowledge-seeking

### Sequential Flow Diagram

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         USER PROMPT RECEIVED                            │
│  Example: "What are Redis best practices?"                              │
│  or: "How does Redis replication work?"                                │
│  or: "Explain Redis persistence options"                              │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                    API ENDPOINT: POST /api/v1/tasks                      │
│  - Receives: message, context (no instance_id)                         │
│  - Creates: Task and Thread in Redis                                    │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                    TASK QUEUE (Docket)                                  │
│  - Task queued with status: "queued"                                    │
│  - Worker picks up task                                                 │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│              WORKER: process_agent_turn()                                │
│  - Loads thread state from Redis                                        │
│  - Checks for instance_id: NOT FOUND                                    │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                    ROUTING DECISION (router.py)                          │
│                                                                          │
│  ┌──────────────────────────────────────────────────────────────┐      │
│  │ Step 1: Check explicit instance_id in context                │      │
│  │   → NOT FOUND                                                 │      │
│  │                                                                      │
│  │ Step 2: Check user preferences                                │      │
│  │   → NOT SET (or set to knowledge_only)                       │      │
│  │                                                                      │
│  │ Step 3: LLM Categorization (OpenAI nano model)              │      │
│  │   System Prompt: Categorize as REDIS_FOCUSED or            │      │
│  │                  KNOWLEDGE_ONLY                              │      │
│  │   Query Examples for KNOWLEDGE_ONLY:                         │      │
│  │   - "What are Redis best practices?"                         │      │
│  │   - "How does Redis replication work?"                       │      │
│  │   - "Explain Redis persistence options"                      │      │
│  │   - "What is an SRE runbook?"                                │      │
│  │   - "How should I configure Redis for HA?"                   │      │
│  │                                                              │      │
│  │   Response: "KNOWLEDGE_ONLY" → KNOWLEDGE MODE               │      │
│  └──────────────────────────────────────────────────────────────┘      │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│              INITIALIZE KNOWLEDGE-ONLY AGENT                             │
│  - KnowledgeOnlyAgent instance created                                   │
│  - ToolManager loads knowledge-only tools:                               │
│    • knowledge_base (search_knowledge_base)                             │
│    • NO instance-specific tools loaded                                  │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                    LANGGRAPH WORKFLOW EXECUTION                          │
│                                                                          │
│  ┌──────────────────────────────────────────────────────────────┐      │
│  │ Entry Point: agent_node                                       │      │
│  │   - Receives: query, conversation_history                     │      │
│  │   - System Prompt: KNOWLEDGE_SYSTEM_PROMPT                    │      │
│  │   - LLM decides: Search knowledge base or respond directly    │      │
│  └──────────────────────────────────────────────────────────────┘      │
│                               │                                          │
│                               ▼                                          │
│  ┌──────────────────────────────────────────────────────────────┐      │
│  │ Conditional Edge: should_continue()                           │      │
│  │   - Has tool calls? → tools_node                              │      │
│  │   - No tool calls & done? → END                               │      │
│  │   - Continue? → agent_node (loop)                             │      │
│  └──────────────────────────────────────────────────────────────┘      │
│                               │                                          │
│                               ▼                                          │
│  ┌──────────────────────────────────────────────────────────────┐      │
│  │ tools_node: Execute Knowledge Base Search                    │      │
│  │   Tool: search_knowledge_base(query, category, limit)         │      │
│  │   Process:                                                     │      │
│  │   1. Vectorize query using OpenAI embeddings                  │      │
│  │   2. Search Redis vector index (FT.SEARCH)                    │      │
│  │   3. Retrieve top N matching chunks                           │      │
│  │   4. Return: title, content, source, category, score        │      │
│  └──────────────────────────────────────────────────────────────┘      │
│                               │                                          │
│                               ▼                                          │
│  ┌──────────────────────────────────────────────────────────────┐      │
│  │ Tool Results → agent_node                                     │      │
│  │   - LLM analyzes search results                                │      │
│  │   - Decides: Need more searches? Or synthesize answer?       │      │
│  │   - May perform multiple searches for comprehensive answer   │      │
│  └──────────────────────────────────────────────────────────────┘      │
│                               │                                          │
│                               ▼                                          │
│  ┌──────────────────────────────────────────────────────────────┐      │
│  │ Final Response Generation                                     │      │
│  │   - Synthesizes information from knowledge base              │      │
│  │   - Cites sources (document titles, paths)                    │      │
│  │   - Provides educational, actionable guidance                │      │
│  │   - Format: Markdown with citations                           │      │
│  └──────────────────────────────────────────────────────────────┘      │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                    SAVE RESULTS TO REDIS                                │
│  - Update thread with response                                           │
│  - Save task result                                                      │
│  - Update thread context (messages)                                      │
│  - Status: "completed"                                                   │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                    RETURN RESPONSE TO USER                              │
│  - Response includes:                                                   │
│    • Answer based on knowledge base                                     │
│    • Citations (source documents)                                        │
│    • Educational content                                                 │
│    • Best practices and methodologies                                   │
└─────────────────────────────────────────────────────────────────────────┘
```

### Key Decision Points

1. **No Instance Context**
   - Query doesn't require live system access
   - Focus on documentation and best practices

2. **Routing Logic**
   - LLM categorizes as KNOWLEDGE_ONLY
   - No instance-specific tools loaded

3. **Knowledge Base Search**
   - Vector similarity search
   - Multiple searches possible for comprehensive answers

4. **Response Format**
   - Educational and informative
   - Always cites sources
   - No diagnostic commands (no instance access)

---

## Scenario 3: Problem Resolution Flow (Recommendations & Commands)

### When Recommendations are Generated

Recommendations are generated when:
- Triage mode detects problems or issues
- Agent identifies actionable remediation steps
- User asks for specific resolution steps
- Agent needs to provide commands/scripts for Ops engineers

### Sequential Flow Diagram

```
┌─────────────────────────────────────────────────────────────────────────┐
│                    PROBLEM DETECTED IN TRIAGE                            │
│  Example: High memory usage, slow queries, connection limits, etc.     │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│              AGENT IDENTIFIES PROBLEM CATEGORY                           │
│  Categories:                                                             │
│  - Memory Issues                                                         │
│  - Performance Issues                                                    │
│  - Connection Issues                                                     │
│  - Configuration Issues                                                  │
│  - Replication Issues                                                    │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│              RECOMMENDATION WORKER ACTIVATED                             │
│  (Subgraph in LangGraph workflow)                                       │
│                                                                          │
│  ┌──────────────────────────────────────────────────────────────┐      │
│  │ Input State:                                                  │      │
│  │   - topic: Problem category (e.g., "memory_optimization")    │      │
│  │   - instance: Instance metadata                               │      │
│  │   - evidence: Diagnostic findings                             │      │
│  └──────────────────────────────────────────────────────────────┘      │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│              KNOWLEDGE BASE SEARCH (Multiple Searches)                   │
│                                                                          │
│  ┌──────────────────────────────────────────────────────────────┐      │
│  │ Search 1: Problem-specific runbooks                          │      │
│  │   Query: "Redis memory optimization"                         │      │
│  │   Category: "operational_runbook"                            │      │
│  │   Returns: Runbooks with diagnostic steps and commands       │      │
│  │                                                               │      │
│  │ Search 2: Documentation for commands                          │      │
│  │   Query: "CONFIG SET maxmemory eviction policy"               │      │
│  │   Category: "documentation"                                  │      │
│  │   Returns: Command reference and examples                     │      │
│  │                                                               │      │
│  │ Search 3: Best practices                                      │      │
│  │   Query: "Redis memory best practices production"            │      │
│  │   Category: "best_practices"                                 │      │
│  │   Returns: Guidelines and recommendations                     │      │
│  └──────────────────────────────────────────────────────────────┘      │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│              EVIDENCE COLLECTION                                         │
│  - Gathers relevant chunks from knowledge base                         │
│  - Extracts: commands, steps, thresholds, warnings                     │
│  - Organizes by: diagnostic, remediation, prevention                   │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│              STRUCTURED RECOMMENDATION GENERATION                        │
│  (Using LLM with structured output)                                      │
│                                                                          │
│  ┌──────────────────────────────────────────────────────────────┐      │
│  │ System Prompt:                                                 │      │
│  │   "You are producing operator-facing recommendations.          │      │
│  │    - Provide clear descriptions of actions                    │      │
│  │    - Include CLI/API examples as plain strings                │      │
│  │    - Use placeholders like <cluster-mgr>, <admin>             │      │
│  │    - DO NOT include internal agent tool names                │      │
│  │    - Translate to operator-accessible forms only"              │      │
│  │                                                               │      │
│  │ Output Schema: Recommendation                                  │      │
│  │   - summary: Brief overview                                   │      │
│  │   - steps: List[RecommendationStep]                           │      │
│  │     • description: What to do                                 │      │
│  │     • command: CLI command or API call (optional)            │      │
│  │     • citations: Source documents                              │      │
│  │   - warnings: Safety warnings (if any)                        │      │
│  └──────────────────────────────────────────────────────────────┘      │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│              SAFETY & FACT CORRECTOR                                    │
│  (Subgraph for validation)                                               │
│                                                                          │
│  ┌──────────────────────────────────────────────────────────────┐      │
│  │ Validation Checks:                                            │      │
│  │   1. Command Safety:                                          │      │
│  │      - No destructive commands (FLUSHALL, etc.)              │      │
│  │      - No production-breaking changes                        │      │
│  │                                                               │      │
│  │   2. Fact Checking:                                           │      │
│  │      - Verify commands against documentation                 │      │
│  │      - Check instance_type compatibility                     │      │
│  │      - Validate API endpoints                                │      │
│  │                                                               │      │
│  │   3. Corrections:                                              │      │
│  │      - Fix incorrect commands                                │      │
│  │      - Add missing parameters                                 │      │
│  │      - Remove incompatible suggestions                       │      │
│  └──────────────────────────────────────────────────────────────┘      │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│              FINAL RESPONSE COMPOSITION                                  │
│  (Markdown formatting)                                                   │
│                                                                          │
│  ┌──────────────────────────────────────────────────────────────┐      │
│  │ Structure:                                                     │      │
│  │                                                               │      │
│  │ ## Initial Assessment                                         │      │
│  │ Brief summary of problem and urgency                          │      │
│  │                                                               │      │
│  │ ## What I'm Seeing                                            │      │
│  │ Key findings from diagnostics:                                │      │
│  │ - **Memory Usage**: 95% of 512MB limit                       │      │
│  │ - **Eviction Policy**: noeviction (risky)                     │      │
│  │ - **Slow Queries**: 15 queries > 100ms                        │      │
│  │                                                               │      │
│  │ ## My Recommendation                                          │      │
│  │                                                               │      │
│  │ ### Immediate Actions                                         │      │
│  │ 1. **Set eviction policy** to prevent OOM errors              │      │
│  │    ```bash                                                    │      │
│  │    redis-cli CONFIG SET maxmemory-policy allkeys-lru          │      │
│  │    ```                                                        │      │
│  │    According to Redis Memory Optimization Guide              │      │
│  │                                                               │      │
│  │ 2. **Monitor memory usage**                                   │      │
│  │    ```bash                                                    │      │
│  │    redis-cli INFO memory | grep used_memory_human            │      │
│  │    ```                                                        │      │
│  │                                                               │      │
│  │ ### Long-term Solutions                                       │      │
│  │ 1. Increase memory limit or optimize data                     │      │
│  │ 2. Review key expiration policies                             │      │
│  │                                                               │      │
│  │ ## Supporting Info                                             │      │
│  │ - Based on runbook: Redis Memory Fragmentation Crisis         │      │
│  │ - From documentation: Redis Memory Optimization Guide          │      │
│  │                                                               │      │
│  │ ## Safety and Fact Checking                                   │      │
│  │ - Verified: CONFIG SET is safe for this instance type        │      │
│  │ - Warning: Test in staging before production                 │      │
│  └──────────────────────────────────────────────────────────────┘      │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                    SAVE TO THREAD & TASK                                 │
│  - Response saved with full markdown                                    │
│  - Recommendations stored in structured format                           │
│  - Citations preserved for reference                                    │
└──────────────────────────────┬──────────────────────────────────────────┘
                               │
                               ▼
┌─────────────────────────────────────────────────────────────────────────┐
│                    RETURN TO USER (OPS ENGINEER)                         │
│  - Complete markdown response with:                                     │
│    • Problem assessment                                                 │
│    • Diagnostic findings                                                │
│    • Step-by-step recommendations                                       │
│    • Executable commands/scripts                                        │
│    • Source citations                                                   │
│    • Safety warnings                                                    │
│                                                                          │
│  Ops Engineer can:                                                      │
│  - Copy commands directly                                                │
│  - Follow step-by-step instructions                                     │
│  - Reference source documents                                           │
│  - Verify safety before execution                                       │
└─────────────────────────────────────────────────────────────────────────┘
```

### Key Components

1. **Problem Detection**
   - Agent identifies issues from diagnostics
   - Categorizes problem type

2. **Knowledge Base Search**
   - Multiple searches for comprehensive coverage
   - Searches runbooks, documentation, best practices

3. **Structured Generation**
   - LLM generates Recommendation schema
   - Includes: steps, commands, citations

4. **Safety Validation**
   - Checks command safety
   - Validates against instance type
   - Corrects factual errors

5. **Final Formatting**
   - Markdown with clear sections
   - Executable commands in code blocks
   - Citations for traceability

---

## Mode Selection Decision Tree

```
                    USER PROMPT
                         │
                         ▼
        ┌────────────────┴────────────────┐
        │                                  │
        ▼                                  ▼
  Has instance_id?                  No instance_id
        │                                  │
        YES                                │
        │                                  ▼
        │                          ┌───────────────┐
        │                          │ User          │
        │                          │ Preference?   │
        │                          └───────┬───────┘
        │                                  │
        │                                  │ NO
        │                                  │
        │                                  ▼
        │                          ┌───────────────┐
        │                          │ LLM           │
        │                          │ Categorize     │
        │                          └───────┬───────┘
        │                                  │
        │                                  │
        │        ┌─────────────────────────┴─────────────────────────┐
        │        │                                                   │
        ▼        ▼                                                   ▼
  REDIS_FOCUSED                                          KNOWLEDGE_ONLY
  (TRIAGE MODE)                                          (KNOWLEDGE MODE)
        │                                                   │
        │                                                   │
        ▼                                                   ▼
  Load instance tools                              Load knowledge tools only
  - redis_command                                  - knowledge_base
  - prometheus                                     - NO instance tools
  - loki
  - redis_enterprise_admin
  - redis_cloud_api
        │                                                   │
        │                                                   │
        ▼                                                   ▼
  Execute diagnostics                            Search knowledge base
  Run tools on live instance                    Return educational content
  Generate recommendations                      Cite sources
  Provide commands/scripts
```

---

## Data Flow Summary

### Triage Mode Data Flow
```
User Prompt
  → API (/api/v1/tasks)
  → Task Queue (Docket)
  → Worker (process_agent_turn)
  → Router (route_to_appropriate_agent)
  → SRELangGraphAgent
  → Tool Execution (Redis, Prometheus, Loki, etc.)
  → Recommendation Worker
  → Knowledge Base Search
  → Safety & Fact Corrector
  → Final Response (Markdown)
  → Thread/Task Storage
  → User Response
```

### Knowledge Mode Data Flow
```
User Prompt
  → API (/api/v1/tasks)
  → Task Queue (Docket)
  → Worker (process_agent_turn)
  → Router (route_to_appropriate_agent)
  → KnowledgeOnlyAgent
  → Knowledge Base Search (Vector Search)
  → Response Synthesis
  → Thread/Task Storage
  → User Response
```

### Recommendation Generation Data Flow
```
Problem Detected
  → Recommendation Worker
  → Knowledge Base Search (Multiple)
  → Evidence Collection
  → Structured LLM Generation
  → Safety & Fact Correction
  → Markdown Composition
  → Final Response
```

---

## Tool Execution Flow (Triage Mode)

```
Agent Node
  │
  ├─→ redis_cli_xxxxxx_info(section="memory")
  │     → Redis Connection
  │     → Execute INFO memory
  │     → Return metrics
  │
  ├─→ prometheus_xxxxxx_query(query="redis_memory_used_bytes")
  │     → Prometheus API
  │     → Execute PromQL query
  │     → Return time series data
  │
  ├─→ loki_xxxxxx_search(query="error", instance_id=...)
  │     → Loki API
  │     → Search logs
  │     → Return log entries
  │
  ├─→ redis_enterprise_xxxxxx_get_cluster_info()
  │     → Redis Enterprise Admin API
  │     → GET /v1/cluster
  │     → Return cluster status
  │
  └─→ search_knowledge_base(query="memory optimization")
        → Vector Search
        → Redis Vector Index
        → Return relevant chunks
```

---

## Response Format Examples

### Triage Mode Response
```markdown
## Initial Assessment
Your Redis instance is experiencing high memory usage (95% of 512MB limit) 
with no eviction policy configured, which risks out-of-memory errors.

## What I'm Seeing
- **Memory Usage**: 486 MB / 512 MB (95%)
- **Eviction Policy**: noeviction (no automatic key removal)
- **Keys**: 125,000 keys in db0
- **TTL Keys**: Only 2% have expiration set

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

### Long-term Solutions
1. Increase memory limit or optimize data structures
2. Review and set TTLs on cache keys
3. Consider data archiving for old keys

## Supporting Info
- Based on runbook: Redis Memory Fragmentation Crisis (severity: high)
- From documentation: Redis Memory Optimization Guide
```

### Knowledge Mode Response
```markdown
## Redis Best Practices

Based on the Redis documentation and SRE runbooks in our knowledge base:

### Memory Management
- Always configure an eviction policy (allkeys-lru recommended for caches)
- Set maxmemory to prevent OOM errors
- Monitor memory usage regularly

### Persistence
- Use AOF for durability (appendonly yes)
- Configure RDB snapshots for backups
- Balance between performance and durability

### High Availability
- Set up replication (REPLICAOF)
- Use Redis Sentinel for automatic failover
- Consider Redis Cluster for horizontal scaling

**Sources:**
- Redis Best Practices Guide (source: redis-best-practices.md)
- Redis High Availability Runbook (severity: critical)
```

---

## Summary

This document provides complete end-to-end flow diagrams for:
1. **Triage Mode**: Instance-specific diagnostics and troubleshooting
2. **Knowledge Mode**: General knowledge and best practices
3. **Problem Resolution**: Recommendation generation with commands and steps

Each flow shows:
- Entry points and decision points
- Data transformations
- Tool executions
- Response generation
- Storage and return paths

All flows are designed to be traceable, with clear decision points and comprehensive error handling.






