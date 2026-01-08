# Agent Mode Scenario Diagrams

## Complete System Flow

```
┌─────────────────────────────────────────────────────────────────┐
│                    USER INTERFACE LAYER                         │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐        │
│  │ Swagger  │  │   CLI    │  │   API    │  │  WebUI   │        │
│  │   UI     │  │  Tools   │  │  Client  │  │  (TODO)  │        │
│  └────┬─────┘  └────┬─────┘  └────┬─────┘  └────┬─────┘        │
└───────┼─────────────┼─────────────┼─────────────┼──────────────┘
        │             │             │             │
        └─────────────┴─────────────┴─────────────┘
                          │
                          ▼
        ┌─────────────────────────────────────┐
        │     POST /api/v1/tasks              │
        │  {                                  │
        │    "message": "user query",         │
        │    "context": {instance_id?: "..."} │
        │  }                                  │
        └──────────────┬──────────────────────┘
                       │
                       ▼
        ┌─────────────────────────────────────┐
        │     Task Queue (Docket)             │
        │     - Queues task                    │
        │     - Returns task_id                │
        └──────────────┬──────────────────────┘
                       │
                       ▼
        ┌─────────────────────────────────────┐
        │     Worker Process                  │
        │     process_agent_turn()            │
        └──────────────┬──────────────────────┘
                       │
                       ▼
        ┌─────────────────────────────────────┐
        │     ROUTER LOGIC                    │
        │     route_to_appropriate_agent()    │
        └──────────────┬──────────────────────┘
                       │
        ┌──────────────┴──────────────┐
        │                             │
        ▼                             ▼
┌───────────────┐          ┌──────────────────┐
│  Has          │          │  No instance_id   │
│  instance_id? │          │  + LLM Routing    │
└───────┬───────┘          └─────────┬────────┘
        │                             │
   YES  │                             │  NO
        │                             │
        ▼                             ▼
┌───────────────┐          ┌──────────────────┐
│ REDIS_FOCUSED │          │ KNOWLEDGE_ONLY    │
│ (Triage Mode) │          │ (Knowledge Mode)  │
└───────┬───────┘          └─────────┬────────┘
        │                             │
        │                             │
        ▼                             ▼
┌─────────────────────────────────────────────────┐
│         AGENT EXECUTION                         │
│                                                  │
│  ┌──────────────────┐  ┌──────────────────┐   │
│  │ Triage Agent     │  │ Knowledge Agent  │   │
│  │                  │  │                  │   │
│  │ • Prometheus     │  │ • Vector Search  │   │
│  │ • Loki           │  │ • KB Retrieval  │   │
│  │ • Redis CLI      │  │ • Doc Search    │   │
│  │ • Diagnostics    │  │ • Best Practices│   │
│  │ • Metrics        │  │                  │   │
│  └──────────────────┘  └──────────────────┘   │
└──────────────────┬──────────────────┬──────────┘
                   │                  │
                   ▼                  ▼
        ┌─────────────────────────────────────┐
        │     Response Generation              │
        │     - Analysis results               │
        │     - Recommendations                │
        │     - Metadata (agent_type)          │
        └──────────────┬──────────────────────┘
                       │
                       ▼
        ┌─────────────────────────────────────┐
        │     Task Result Storage             │
        │     - Thread updates                │
        │     - Task status                   │
        └──────────────┬──────────────────────┘
                       │
                       ▼
        ┌─────────────────────────────────────┐
        │     GET /api/v1/tasks/{task_id}     │
        │     Returns:                        │
        │     - status                        │
        │     - result                        │
        │     - metadata                      │
        └─────────────────────────────────────┘
```

---

## Scenario 1: Knowledge Mode (No Instance)

```
User Query: "What are Redis best practices?"
Context: {}

┌──────────────┐
│   API Call   │
│ POST /tasks  │
└──────┬───────┘
       │
       ▼
┌─────────────────────┐
│ Router Checks:      │
│ 1. instance_id? NO  │
│ 2. preferences? NO  │
│ 3. → LLM Route      │
└──────┬──────────────┘
       │
       ▼
┌─────────────────────┐
│ LLM Categorizes:    │
│ "best practices"    │
│ → KNOWLEDGE_ONLY    │
└──────┬──────────────┘
       │
       ▼
┌─────────────────────┐
│ Knowledge Agent     │
│                     │
│ 1. Search KB        │
│    - Vector search  │
│    - Similarity     │
│                     │
│ 2. Retrieve Docs    │
│    - Runbooks       │
│    - Best practices │
│                     │
│ 3. Generate Response│
│    - Summarize      │
│    - Format         │
└──────┬──────────────┘
       │
       ▼
┌─────────────────────┐
│ Response:           │
│ {                   │
│   "response": "...",│
│   "metadata": {     │
│     "agent_type":   │
│     "knowledge_only"│
│   }                 │
│ }                   │
└─────────────────────┘
```

---

## Scenario 2: Triage Mode (With Instance)

```
User Query: "Check memory usage"
Context: {instance_id: "redis-dev-123"}

┌──────────────┐
│   API Call   │
│ POST /tasks  │
└──────┬───────┘
       │
       ▼
┌─────────────────────┐
│ Router Checks:      │
│ 1. instance_id? YES │
│ 2. → REDIS_FOCUSED  │
└──────┬──────────────┘
       │
       ▼
┌─────────────────────┐
│ Triage Agent        │
│ (SRELangGraphAgent) │
└──────┬──────────────┘
       │
       ├──► Prometheus
       │    - Get metrics
       │    - Memory stats
       │
       ├──► Redis CLI
       │    - INFO memory
       │    - CONFIG GET
       │
       ├──► Loki
       │    - Search logs
       │    - Error patterns
       │
       └──► Diagnostics
            - Health check
            - Performance
       │
       ▼
┌─────────────────────┐
│ Analysis:           │
│ - Current state     │
│ - Issues found      │
│ - Recommendations   │
└──────┬──────────────┘
       │
       ▼
┌─────────────────────┐
│ Response:           │
│ {                   │
│   "response": "...",│
│   "metadata": {     │
│     "agent_type":   │
│     "redis_focused" │
│   }                 │
│ }                   │
└─────────────────────┘
```

---

## Scenario 3: Mode Switching in Thread

```
Thread: 01KCQ9GXYG3W2MGKH6BGQ5MZ2D

┌─────────────────────────────────────────┐
│ Turn 1: Knowledge Query                 │
│ Query: "What is Redis persistence?"     │
│ Context: {}                              │
│ → KNOWLEDGE_ONLY                         │
└─────────────────────────────────────────┘
              │
              ▼
┌─────────────────────────────────────────┐
│ Turn 2: Triage Query                    │
│ Query: "Check memory on my instance"    │
│ Context: {instance_id: "..."}           │
│ → REDIS_FOCUSED                         │
└─────────────────────────────────────────┘
              │
              ▼
┌─────────────────────────────────────────┐
│ Turn 3: Knowledge Query                 │
│ Query: "Explain replication"            │
│ Context: {} (instance_id not provided)  │
│ → KNOWLEDGE_ONLY                        │
└─────────────────────────────────────────┘
```

---

## Scenario 4: Auto Instance Creation

```
User Query: "I have Redis at redis://localhost:7844. Check health."
Context: {}

┌──────────────┐
│   API Call   │
│ POST /tasks  │
└──────┬───────┘
       │
       ▼
┌─────────────────────┐
│ Extract Instance    │
│ Details from Query  │
│                     │
│ Found:              │
│ - redis://localhost │
│   :7844             │
└──────┬──────────────┘
       │
       ▼
┌─────────────────────┐
│ Create Instance     │
│ - Generate ID       │
│ - Store in Redis    │
│ - Return instance_id│
└──────┬──────────────┘
       │
       │ instance_id created
       ▼
┌─────────────────────┐
│ Router Checks:      │
│ 1. instance_id? YES │
│ 2. → REDIS_FOCUSED  │
└──────┬──────────────┘
       │
       ▼
┌─────────────────────┐
│ Triage Agent        │
│ - Connect to        │
│   redis://localhost │
│   :7844             │
│ - Perform analysis  │
└─────────────────────┘
```

---

## Routing Decision Matrix

| Query Type | Has instance_id? | User Preference? | LLM Category | Final Route |
|------------|------------------|------------------|--------------|-------------|
| "Check memory" | ✅ YES | - | - | **REDIS_FOCUSED** |
| "Check memory" | ❌ NO | - | REDIS_FOCUSED | **REDIS_FOCUSED** |
| "Best practices" | ❌ NO | - | KNOWLEDGE_ONLY | **KNOWLEDGE_ONLY** |
| "Best practices" | ✅ YES | - | - | **REDIS_FOCUSED** (instance takes priority) |
| "How does X work?" | ❌ NO | KNOWLEDGE_ONLY | - | **KNOWLEDGE_ONLY** |
| "Diagnose issue" | ❌ NO | REDIS_FOCUSED | - | **REDIS_FOCUSED** |

---

## Tool Access by Mode

### Triage Mode (REDIS_FOCUSED)
```
Available Tools:
├── Prometheus Tools
│   ├── query_metrics
│   ├── query_range
│   └── get_metric_labels
├── Redis CLI Tools
│   ├── redis_info
│   ├── redis_config_get
│   ├── redis_slowlog
│   └── redis_memory_doctor
├── Loki Tools
│   ├── search_logs
│   └── query_logs
└── Host Telemetry
    └── get_system_metrics
```

### Knowledge Mode (KNOWLEDGE_ONLY)
```
Available Tools:
├── Knowledge Base
│   ├── search_knowledge_base
│   └── retrieve_documents
└── Utilities
    ├── date_converter
    └── calculator
```

---

## Testing Results Summary

After running tests, verify:

1. **Task Status**: Check `GET /api/v1/tasks/{task_id}`
2. **Agent Type**: Look in `result.metadata.agent_type`
3. **Worker Logs**: Check for routing messages
4. **Response Quality**: Verify appropriate tools were used






