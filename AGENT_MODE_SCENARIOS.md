# Agent Mode Scenarios & Flow Diagrams

## Agent Modes Overview

The Redis SRE Agent operates in **2 distinct modes**:

1. **🔍 Triage Mode (REDIS_FOCUSED)**
   - Analyzes live Redis instances
   - Uses metrics, logs, diagnostics
   - Provides actionable recommendations
   - Requires `instance_id` in context

2. **📚 Knowledge Mode (KNOWLEDGE_ONLY)**
   - Searches knowledge base
   - Provides general guidance and best practices
   - No instance access required
   - Works with or without `instance_id`

---

## Scenario Flow Diagrams

### Scenario 1: Knowledge Mode Flow

```
┌─────────────┐
│   User      │
│   Query     │
└──────┬──────┘
       │
       │ "What are Redis best practices?"
       │ context: {}
       ▼
┌─────────────────────┐
│  POST /api/v1/tasks │
└──────┬──────────────┘
       │
       ▼
┌─────────────────────┐
│  Router Logic       │
│  - No instance_id   │
│  - LLM categorizes  │
└──────┬──────────────┘
       │
       │ KNOWLEDGE_ONLY
       ▼
┌─────────────────────┐
│ Knowledge Agent     │
│ - Search KB         │
│ - Vector search     │
│ - Retrieve docs     │
└──────┬──────────────┘
       │
       ▼
┌─────────────────────┐
│  Response           │
│  - Best practices   │
│  - General guidance │
└─────────────────────┘
```

**Test Command**:
```bash
curl -X POST http://localhost:8000/api/v1/tasks \
  -H "Content-Type: application/json" \
  -d '{
    "message": "What are Redis best practices for memory management?",
    "context": {}
  }'
```

---

### Scenario 2: Triage Mode Flow

```
┌─────────────┐
│   User      │
│   Query     │
└──────┬──────┘
       │
       │ "Check memory usage"
       │ context: {instance_id: "..."}
       ▼
┌─────────────────────┐
│  POST /api/v1/tasks │
└──────┬──────────────┘
       │
       ▼
┌─────────────────────┐
│  Router Logic       │
│  - Has instance_id  │
└──────┬──────────────┘
       │
       │ REDIS_FOCUSED
       ▼
┌─────────────────────┐
│ Triage Agent        │
│ (SRELangGraphAgent) │
└──────┬──────────────┘
       │
       ├──► Prometheus (metrics)
       ├──► Loki (logs)
       ├──► Redis CLI (diagnostics)
       └──► Tool Providers
       │
       ▼
┌─────────────────────┐
│  Analysis           │
│  - Gather data      │
│  - Identify issues  │
│  - Generate report  │
└──────┬──────────────┘
       │
       ▼
┌─────────────────────┐
│  Response           │
│  - Current state    │
│  - Issues found     │
│  - Recommendations │
└─────────────────────┘
```

**Test Command**:
```bash
curl -X POST http://localhost:8000/api/v1/tasks \
  -H "Content-Type: application/json" \
  -d '{
    "message": "Check the memory usage and connection count",
    "context": {
      "instance_id": "redis-development-1766013265"
    }
  }'
```

---

### Scenario 3: LLM-Based Routing Flow

```
┌─────────────┐
│   User      │
│   Query     │
└──────┬──────┘
       │
       │ "Why is Redis slow?"
       │ context: {} (no instance_id)
       ▼
┌─────────────────────┐
│  POST /api/v1/tasks │
└──────┬──────────────┘
       │
       ▼
┌─────────────────────┐
│  Router Logic       │
│  Step 1: Check      │
│    instance_id? NO   │
│  Step 2: Check      │
│    preferences? NO   │
│  Step 3: LLM        │
│    Categorize        │
└──────┬──────────────┘
       │
       ├──► LLM (nano model)
       │    Analyzes query
       │    "Why is Redis slow?"
       │    → REDIS_FOCUSED
       │
       ▼
┌─────────────────────┐
│  Decision           │
│  - No instance_id   │
│  - Query suggests   │
│    triage needed    │
└──────┬──────────────┘
       │
       │ May route to KNOWLEDGE_ONLY
       │ or request instance_id
       ▼
┌─────────────────────┐
│  Response           │
│  - Suggests         │
│    providing        │
│    instance_id      │
└─────────────────────┘
```

**Test Command**:
```bash
curl -X POST http://localhost:8000/api/v1/tasks \
  -H "Content-Type: application/json" \
  -d '{
    "message": "Why is my Redis instance slow? Show me the slowlog",
    "context": {}
  }'
```

---

### Scenario 4: Mode Switching in Conversation

```
┌─────────────┐
│   Thread    │
│  (Session)  │
└──────┬──────┘
       │
       ├──► Turn 1: Knowledge Query
       │    "What is Redis persistence?"
       │    context: {}
       │    → KNOWLEDGE_ONLY
       │
       ├──► Turn 2: Triage Query
       │    "Check memory on my instance"
       │    context: {instance_id: "..."}
       │    → REDIS_FOCUSED
       │
       └──► Turn 3: Knowledge Query
            "Explain replication"
            context: {} (instance_id cleared)
            → KNOWLEDGE_ONLY
```

**Test Sequence**:
```bash
# Turn 1: Knowledge
TASK1=$(curl -s -X POST http://localhost:8000/api/v1/tasks \
  -H "Content-Type: application/json" \
  -d '{
    "message": "What is Redis persistence?",
    "context": {}
  }' | python3 -c "import sys, json; print(json.load(sys.stdin)['thread_id'])")

# Turn 2: Triage (same thread)
curl -X POST http://localhost:8000/api/v1/tasks \
  -H "Content-Type: application/json" \
  -d "{
    \"message\": \"Check memory usage on my Redis instance\",
    \"thread_id\": \"$TASK1\",
    \"context\": {
      \"instance_id\": \"redis-development-1766013265\"
    }
  }"
```

---

### Scenario 5: Auto Instance Creation Flow

```
┌─────────────┐
│   User      │
│   Query     │
└──────┬──────┘
       │
       │ "I have Redis at redis://localhost:7844.
       │  Check its health"
       │ context: {}
       ▼
┌─────────────────────┐
│  POST /api/v1/tasks │
└──────┬──────────────┘
       │
       ▼
┌─────────────────────┐
│  Instance Extractor │
│  - Parse message    │
│  - Find connection  │
│    details          │
└──────┬──────────────┘
       │
       │ Found: redis://localhost:7844
       ▼
┌─────────────────────┐
│  Create Instance    │
│  - Auto-generate ID │
│  - Store in Redis   │
└──────┬──────────────┘
       │
       │ instance_id created
       ▼
┌─────────────────────┐
│  Router Logic       │
│  - Has instance_id  │
└──────┬──────────────┘
       │
       │ REDIS_FOCUSED
       ▼
┌─────────────────────┐
│  Triage Agent       │
│  - Connect to       │
│    instance         │
│  - Perform analysis │
└─────────────────────┘
```

**Test Command**:
```bash
curl -X POST http://localhost:8000/api/v1/tasks \
  -H "Content-Type: application/json" \
  -d '{
    "message": "I have a Redis instance at redis://localhost:7844. Check its health and memory usage.",
    "context": {}
  }'
```

---

## Complete Routing Decision Tree

```
                    ┌─────────────┐
                    │   Query     │
                    │  + Context  │
                    └──────┬──────┘
                           │
                           ▼
                    ┌──────────────┐
                    │ Has           │
                    │ instance_id? │
                    └──┬────────┬──┘
                       │        │
                  YES  │        │  NO
                       │        │
                       ▼        ▼
            ┌──────────────┐   ┌──────────────┐
            │ REDIS_FOCUSED│   │ Check user   │
            │ (Triage)     │   │ preferences? │
            └──────────────┘   └──┬────────┬──┘
                                  │        │
                             YES  │        │  NO
                                  │        │
                                  ▼        ▼
                         ┌──────────────┐ ┌──────────────┐
                         │ Use          │ │ LLM          │
                         │ preference   │ │ Categorize   │
                         └──────────────┘ └──┬───────────┘
                                             │
                                             ▼
                                    ┌──────────────┐
                                    │ REDIS_FOCUSED│
                                    │ or           │
                                    │ KNOWLEDGE_   │
                                    │ ONLY         │
                                    └──────────────┘
```

---

## Testing Checklist

- [ ] **Knowledge Mode**: Query without instance_id → KNOWLEDGE_ONLY
- [ ] **Triage Mode**: Query with instance_id → REDIS_FOCUSED
- [ ] **LLM Routing (Triage)**: Triage query without instance → LLM categorizes
- [ ] **LLM Routing (Knowledge)**: Knowledge query → KNOWLEDGE_ONLY
- [ ] **Mode Switching**: Same thread, different modes
- [ ] **Auto Instance Creation**: Extract connection from message
- [ ] **Verify Mode in Logs**: Check which agent was used
- [ ] **Verify Mode in Response**: Check response metadata

---

## How to Verify Which Mode Was Used

### Check Task Response
```bash
curl http://localhost:8000/api/v1/tasks/<task_id> | python3 -m json.tool
```

Look for `metadata.agent_type` in the response.

### Check Worker Logs
```bash
docker-compose logs sre-worker | grep -i "routing\|agent_type"
```

Look for log messages like:
- `"Routing query to redis_focused agent"`
- `"Routing query to knowledge_only agent"`

### Check API Logs
```bash
docker-compose logs sre-agent | grep -i "routing\|agent"
```






