# Agent Mode Testing Scenarios

## Overview
The Redis SRE Agent has **2 modes**:
1. **Triage Mode (REDIS_FOCUSED)**: Analyzes live Redis instances using metrics, logs, and diagnostics
2. **Knowledge Mode (KNOWLEDGE_ONLY)**: Searches knowledge base for general guidance and best practices

## Routing Logic

The agent routes queries based on:
1. **Explicit instance_id** in context → Always routes to Triage Mode
2. **User preferences** → Uses specified preference
3. **LLM categorization** → Analyzes query content to determine mode

## Test Scenarios

### Scenario 1: Knowledge Mode (No Instance)
**Purpose**: Test knowledge-only agent without Redis instance

**Test Prompt**:
```
"What are Redis best practices for memory management?"
```

**Expected Behavior**:
- Routes to KNOWLEDGE_ONLY agent
- Searches knowledge base
- Returns general guidance

**API Call**:
```bash
curl -X POST http://localhost:8000/api/v1/tasks \
  -H "Content-Type: application/json" \
  -d '{
    "message": "What are Redis best practices for memory management?",
    "context": {}
  }'
```

---

### Scenario 2: Triage Mode (With Instance)
**Purpose**: Test triage agent with explicit instance_id

**Test Prompt**:
```
"Check the memory usage and connection count of my Redis instance"
```

**Expected Behavior**:
- Routes to REDIS_FOCUSED agent
- Connects to specified Redis instance
- Gathers metrics, logs, diagnostics
- Provides analysis and recommendations

**API Call**:
```bash
curl -X POST http://localhost:8000/api/v1/tasks \
  -H "Content-Type: application/json" \
  -d '{
    "message": "Check the memory usage and connection count of my Redis instance",
    "context": {
      "instance_id": "<instance_id_from_scenario_1>"
    }
  }'
```

---

### Scenario 3: LLM-Based Routing (No Instance, Triage Query)
**Purpose**: Test LLM routing when query suggests triage but no instance provided

**Test Prompt**:
```
"Why is my Redis instance slow? Show me the slowlog"
```

**Expected Behavior**:
- LLM categorizes as REDIS_FOCUSED
- But no instance_id available
- May route to KNOWLEDGE_ONLY or request instance_id

**API Call**:
```bash
curl -X POST http://localhost:8000/api/v1/tasks \
  -H "Content-Type: application/json" \
  -d '{
    "message": "Why is my Redis instance slow? Show me the slowlog",
    "context": {}
  }'
```

---

### Scenario 4: LLM-Based Routing (No Instance, Knowledge Query)
**Purpose**: Test LLM routing for knowledge query without instance

**Test Prompt**:
```
"How does Redis replication work? Explain the master-replica architecture"
```

**Expected Behavior**:
- LLM categorizes as KNOWLEDGE_ONLY
- Routes to knowledge agent
- Searches knowledge base
- Returns educational content

**API Call**:
```bash
curl -X POST http://localhost:8000/api/v1/tasks \
  -H "Content-Type: application/json" \
  -d '{
    "message": "How does Redis replication work? Explain the master-replica architecture",
    "context": {}
  }'
```

---

### Scenario 5: Mode Switching in Conversation
**Purpose**: Test switching between modes in same thread

**Test Sequence**:
1. Start with knowledge query (no instance)
2. Then provide instance_id and ask triage question
3. Verify mode switches correctly

**API Calls**:
```bash
# Step 1: Knowledge query
curl -X POST http://localhost:8000/api/v1/tasks \
  -H "Content-Type: application/json" \
  -d '{
    "message": "What is Redis persistence?",
    "context": {}
  }'

# Step 2: Get thread_id from response, then triage query
curl -X POST http://localhost:8000/api/v1/tasks \
  -H "Content-Type: application/json" \
  -d '{
    "message": "Check memory pressure on my Redis instance",
    "thread_id": "<thread_id_from_step1>",
    "context": {
      "instance_id": "<instance_id>"
    }
  }'
```

---

### Scenario 6: Instance Auto-Creation from Message
**Purpose**: Test automatic instance creation from connection details in message

**Test Prompt**:
```
"I have a Redis instance at redis://localhost:7844. Check its health and memory usage."
```

**Expected Behavior**:
- Extracts connection details from message
- Creates instance automatically
- Routes to REDIS_FOCUSED agent
- Performs triage

**API Call**:
```bash
curl -X POST http://localhost:8000/api/v1/tasks \
  -H "Content-Type: application/json" \
  -d '{
    "message": "I have a Redis instance at redis://localhost:7844. Check its health and memory usage.",
    "context": {}
  }'
```






