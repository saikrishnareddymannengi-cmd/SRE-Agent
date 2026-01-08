# Knowledge Base Vectorization - Complete Documentation

## Overview

This document provides a comprehensive guide to how the Redis SRE Agent vectorizes and stores knowledge base data. It covers the entire pipeline from document ingestion to vector search.

---

## Table of Contents

1. [Vectorization Process](#vectorization-process)
2. [Data Sources](#data-sources)
3. [Storage Architecture](#storage-architecture)
4. [Vectorization Implementation](#vectorization-implementation)
5. [Search and Retrieval](#search-and-retrieval)

---

## Vectorization Process

### End-to-End Flow

```
┌─────────────────────────────────────────────────────────────────┐
│                    DOCUMENT SOURCES                             │
│  - Redis documentation (HTML/Markdown)                          │
│  - Runbooks (Markdown)                                          │
│  - Knowledge base articles                                      │
│  - API documentation                                            │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    SCRAPING PHASE                                │
│  Location: redis_sre_agent/pipelines/scraper/                   │
│                                                                  │
│  Scrapers:                                                       │
│  - redis_docs.py - Scrapes redis.io documentation               │
│  - redis_docs_local.py - Scrapes local documentation           │
│  - redis_kb.py - Scrapes knowledge base                        │
│  - redis_cloud_api.py - Scrapes API documentation              │
│  - runbook_generator.py - Generates runbooks                   │
│                                                                  │
│  Output: ScrapedDocument objects                                 │
│  - title, content, source_url, category, doc_type, severity      │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    ARTIFACT STORAGE                              │
│  Location: ./artifacts/{batch_date}/                             │
│                                                                  │
│  Structure:                                                      │
│  artifacts/                                                       │
│    └── 2025-12-18/                                              │
│        ├── redis_docs/                                          │
│        │   └── {document_hash}.json                             │
│        ├── redis_runbooks/                                      │
│        │   └── {document_hash}.json                             │
│        └── redis_kb/                                            │
│            └── {document_hash}.json                             │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    INGESTION PIPELINE                            │
│  Location: redis_sre_agent/pipelines/ingestion/processor.py     │
│                                                                  │
│  Steps:                                                          │
│  1. Load artifacts from batch folder                            │
│  2. Process each document                                       │
│  3. Chunk documents                                             │
│  4. Generate embeddings                                         │
│  5. Index in vector store                                       │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    DOCUMENT CHUNKING                             │
│  Location: redis_sre_agent/pipelines/ingestion/processor.py     │
│                                                                  │
│  Process:                                                        │
│  ┌────────────────────────────────────────────────────┐         │
│  │ DocumentProcessor.chunk_document()                 │         │
│  │                                                     │         │
│  │ 1. Extract content from ScrapedDocument            │         │
│  │ 2. Strip YAML front matter (if present)            │         │
│  │ 3. Apply chunking strategy:                         │         │
│  │    - recursive: Recursive text splitter             │         │
│  │    - semantic: Semantic chunking (if enabled)       │         │
│  │    - fixed: Fixed-size chunks                      │         │
│  │ 4. Create chunk objects with metadata               │         │
│  │    - id: {document_hash}_{chunk_index}              │         │
│  │    - title, content, source, category, severity    │         │
│  │    - chunk_index, metadata                          │         │
│  └────────────────────────────────────────────────────┘         │
│                                                                  │
│  Configuration:                                                 │
│  - chunk_size: 1000 characters (default)                        │
│  - chunk_overlap: 200 characters (default)                       │
│  - min_chunk_size: 100 characters                               │
│  - max_chunks_per_doc: 10 (default)                            │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    EMBEDDING GENERATION                          │
│  Location: redis_sre_agent/core/redis.py                        │
│                                                                  │
│  Vectorizer: OpenAITextVectorizer                               │
│  - Model: text-embedding-3-small (default)                      │
│  - Cache: Redis-backed embeddings cache                        │
│                                                                  │
│  Process:                                                        │
│  ┌────────────────────────────────────────────────────┐         │
│  │ 1. Extract text content from chunks                │         │
│  │    texts = [chunk["content"] for chunk in chunks]  │         │
│  │                                                     │         │
│  │ 2. Generate embeddings (batch)                      │         │
│  │    embeddings = await vectorizer.aembed_many(texts)│         │
│  │                                                     │         │
│  │ 3. Cache embeddings in Redis                         │         │
│  │    - Key: embeddings_cache:{content_hash}          │         │
│  │    - Reuses embeddings for identical content       │         │
│  │                                                     │         │
│  │ 4. Attach embeddings to chunks                      │         │
│  │    chunk["vector"] = embedding                      │         │
│  └────────────────────────────────────────────────────┘         │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    DEDUPLICATION                                 │
│  Location: redis_sre_agent/pipelines/ingestion/deduplication.py │
│                                                                  │
│  Process:                                                        │
│  ┌────────────────────────────────────────────────────┐         │
│  │ DocumentDeduplicator.replace_document_chunks()      │         │
│  │                                                     │         │
│  │ 1. Get existing chunks for document                 │         │
│  │    - Query by document_hash                         │         │
│  │    - Retrieve content_hash and embeddings          │         │
│  │                                                     │         │
│  │ 2. Compare content hashes                           │         │
│  │    - Unchanged chunks: Reuse embeddings            │         │
│  │    - Changed chunks: Generate new embeddings       │         │
│  │                                                     │         │
│  │ 3. Delete old chunks                                │         │
│  │    - Remove outdated chunks from index             │         │
│  │                                                     │         │
│  │ 4. Index new/updated chunks                         │         │
│  │    - Include reused and new embeddings             │         │
│  └────────────────────────────────────────────────────┘         │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    VECTOR INDEX STORAGE                          │
│  Location: Redis with RedisVL (Vector Search)                    │
│                                                                  │
│  Index: sre:knowledge                                           │
│  Schema:                                                         │
│  - id: Text (chunk ID)                                          │
│  - document_hash: Tag                                            │
│  - title: Text                                                   │
│  - content: Text                                                 │
│  - source: Text                                                  │
│  - category: Tag                                                 │
│  - doc_type: Tag                                                │
│  - severity: Tag                                                 │
│  - vector: Vector (1536 dimensions for text-embedding-3-small)  │
│  - metadata: JSON (flattened)                                   │
└────────────────────────────┬────────────────────────────────────┘
                             │
                             ▼
┌─────────────────────────────────────────────────────────────────┐
│                    SEARCH & RETRIEVAL                            │
│  Location: redis_sre_agent/tools/knowledge/knowledge_base.py    │
│                                                                  │
│  Process:                                                        │
│  ┌────────────────────────────────────────────────────┐         │
│  │ 1. Vectorize query                                  │         │
│  │    query_embedding = await vectorizer.aembed(query)│         │
│  │                                                     │         │
│  │ 2. Vector similarity search                        │         │
│  │    - FT.SEARCH with vector similarity              │         │
│  │    - Distance threshold: 0.7 (default)            │         │
│  │    - Return top N results                          │         │
│  │                                                     │         │
│  │ 3. Return results with metadata                     │         │
│  │    - title, content, source, category, score      │         │
│  └────────────────────────────────────────────────────┘         │
└─────────────────────────────────────────────────────────────────┘
```

---

## Data Sources

### What Data is Vectorized

#### 1. **Redis Documentation**
- **Source:** https://redis.io/documentation
- **Scraper:** `scraper/redis_docs.py`
- **Content:** Official Redis documentation
- **Categories:** documentation, tutorials, guides
- **Format:** HTML → Markdown

#### 2. **Runbooks**
- **Source:** `source_documents/runbooks/`
- **Scraper:** `scraper/runbook_generator.py` (generates) or local files
- **Content:** SRE runbooks for troubleshooting
- **Categories:** operational_runbook
- **Severity:** critical, warning, info
- **Format:** Markdown

#### 3. **Knowledge Base Articles**
- **Source:** https://redis.io/kb/
- **Scraper:** `scraper/redis_kb.py`
- **Content:** Knowledge base articles and FAQs
- **Categories:** knowledge_base
- **Format:** HTML → Markdown

#### 4. **API Documentation**
- **Source:** Redis Cloud API, Redis Enterprise Admin API
- **Scraper:** `scraper/redis_cloud_api.py`
- **Content:** API reference documentation
- **Categories:** api_reference
- **Format:** OpenAPI/Swagger → Markdown

#### 5. **Local Documentation**
- **Source:** Local documentation files
- **Scraper:** `scraper/redis_docs_local.py`
- **Content:** Local markdown files
- **Categories:** documentation
- **Format:** Markdown

---

## Storage Architecture

### Vector Store: Redis with RedisVL

#### Index Schema

**Index Name:** `sre:knowledge`

**Schema Definition:**
```python
SRE_KNOWLEDGE_SCHEMA = {
    "index": {
        "name": "sre:knowledge",
        "prefix": "sre:knowledge:",
        "storage_type": "hash",
    },
    "fields": [
        {"name": "id", "type": "text"},                    # Chunk ID
        {"name": "document_hash", "type": "tag"},         # Document identifier
        {"name": "title", "type": "text"},                 # Chunk title
        {"name": "content", "type": "text"},               # Chunk content
        {"name": "source", "type": "text"},                # Source URL
        {"name": "category", "type": "tag"},               # Category (documentation, runbook, etc.)
        {"name": "doc_type", "type": "tag"},              # Document type
        {"name": "severity", "type": "tag"},               # Severity level
        {
            "name": "vector",
            "type": "vector",
            "attrs": {
                "dims": 1536,                              # OpenAI text-embedding-3-small
                "algorithm": "HNSW",
                "distance_metric": "COSINE",
            },
        },
        # Metadata fields (flattened)
        {"name": "chunk_index", "type": "numeric"},
        {"name": "meta_*", "type": "text"},               # Flattened metadata
    ],
}
```

#### Storage Structure

**Redis Keys:**
- **Vector Index:** `sre:knowledge` (RediSearch index)
- **Document Chunks:** `sre:knowledge:{chunk_id}` (Hash)
- **Embedding Cache:** `embeddings_cache:{content_hash}` (String, JSON)

**Chunk Data Structure:**
```json
{
  "id": "abc123_0",
  "document_hash": "abc123",
  "title": "Redis Memory Optimization",
  "content": "Redis memory can be optimized by...",
  "source": "https://redis.io/docs/manual/memory-optimization/",
  "category": "documentation",
  "doc_type": "guide",
  "severity": "info",
  "chunk_index": 0,
  "vector": [0.123, 0.456, ...],  // 1536 dimensions
  "metadata": {
    "original_title": "Redis Memory Optimization",
    "chunk_size": 987,
    "processed_at": "2025-12-18T10:00:00Z"
  }
}
```

---

## Vectorization Implementation

### Code Locations

#### 1. **Vectorizer Initialization**
**File:** `redis_sre_agent/core/redis.py`
**Function:** `get_vectorizer()`

```python
def get_vectorizer() -> OpenAITextVectorizer:
    """Get OpenAI vectorizer with Redis-backed embeddings cache."""
    redis_url = settings.redis_url.get_secret_value()
    cache = EmbeddingsCache(name="sre_embeddings_cache", redis_url=redis_url)
    
    return OpenAITextVectorizer(
        model=settings.embedding_model,  # text-embedding-3-small
        cache=cache,
        api_config={"api_key": settings.openai_api_key},
    )
```

#### 2. **Document Chunking**
**File:** `redis_sre_agent/pipelines/ingestion/processor.py`
**Class:** `DocumentProcessor`
**Method:** `chunk_document()`

**Process:**
1. Extract content from `ScrapedDocument`
2. Strip YAML front matter
3. Apply chunking strategy:
   - **recursive**: RecursiveCharacterTextSplitter (default)
   - **semantic**: Semantic chunking (if enabled)
   - **fixed**: Fixed-size chunks
4. Create chunk objects with metadata

**Chunking Configuration:**
```python
{
    "chunk_size": 1000,              # Characters per chunk
    "chunk_overlap": 200,            # Overlap between chunks
    "min_chunk_size": 100,           # Minimum chunk size
    "max_chunks_per_doc": 10,        # Maximum chunks per document
    "splitting_strategy": "recursive", # Chunking strategy
}
```

#### 3. **Embedding Generation**
**File:** `redis_sre_agent/pipelines/ingestion/processor.py`
**Method:** `_index_chunks()`

**Process:**
```python
# Extract content for vectorization
texts = [chunk["content"] for chunk in chunks]

# Generate embeddings (batch processing)
embeddings = await vectorizer.aembed_many(texts)

# Attach embeddings to chunks
for chunk, embedding in zip(chunks, embeddings):
    chunk["vector"] = embedding
```

**Embedding Model:**
- **Default:** `text-embedding-3-small` (OpenAI)
- **Dimensions:** 1536
- **Caching:** Redis-backed cache for identical content

#### 4. **Deduplication**
**File:** `redis_sre_agent/pipelines/ingestion/deduplication.py`
**Class:** `DocumentDeduplicator`
**Method:** `replace_document_chunks()`

**Process:**
1. Get existing chunks with content hashes
2. Compare content hashes:
   - **Unchanged:** Reuse existing embeddings
   - **Changed:** Generate new embeddings
3. Delete old chunks
4. Index new/updated chunks

**Benefits:**
- Reduces API costs (reuses embeddings)
- Faster ingestion (skips unchanged chunks)
- Maintains consistency

#### 5. **Indexing**
**File:** `redis_sre_agent/pipelines/ingestion/processor.py`
**Method:** `_index_chunks()`

**Process:**
```python
# Prepare chunks with embeddings
indexed_chunks = []
keys = []
for chunk, embedding in zip(chunks, embeddings):
    chunk_with_embedding = {
        **chunk,
        "vector": embedding,
        "created_at": datetime.now(timezone.utc).isoformat(),
    }
    indexed_chunks.append(chunk_with_embedding)
    keys.append(RedisKeys.knowledge_document(chunk["id"]))

# Load chunks into index
await index.load(id_field="id", keys=keys, data=indexed_chunks)
```

---

## Search and Retrieval

### Vector Search Process

**File:** `redis_sre_agent/tools/knowledge/knowledge_base.py`
**Class:** `KnowledgeBaseToolProvider`
**Method:** `search_knowledge_base()`

#### Search Flow

```
1. Vectorize Query
   └─→ query_embedding = await vectorizer.aembed(query)

2. Build Search Query
   └─→ FilterQuery with:
       - Vector similarity search
       - Category filter (optional)
       - Distance threshold (default: 0.7)

3. Execute Search
   └─→ results = await index.query(query)

4. Process Results
   └─→ Format: title, content, source, category, score
```

#### Search Parameters

- **query**: User's search query (text)
- **category**: Optional category filter
- **limit**: Number of results (default: 10, max: 50)
- **distance_threshold**: Cosine distance threshold (default: 0.7)

#### Search Implementation

```python
async def search_knowledge_base(
    query: str,
    category: Optional[str] = None,
    limit: int = 10,
    distance_threshold: Optional[float] = None,
) -> List[Dict[str, Any]]:
    """Search knowledge base using vector similarity."""
    
    # 1. Vectorize query
    vectorizer = get_vectorizer()
    query_embedding = await vectorizer.aembed(query)
    
    # 2. Build filter expression
    filter_expr = "*"
    if category:
        filter_expr = f"@category:{{{category}}}"
    
    # 3. Build vector query
    query_obj = FilterQuery(
        filter_expression=filter_expr,
        vector=query_embedding,
        vector_field_name="vector",
        return_fields=["title", "content", "source", "category", "doc_type", "severity"],
        num_results=limit,
    )
    
    # 4. Set distance threshold if provided
    if distance_threshold is not None:
        query_obj.distance_threshold = distance_threshold
    
    # 5. Execute search
    results = await index.query(query_obj)
    
    # 6. Format results
    formatted_results = []
    for doc in results:
        formatted_results.append({
            "title": doc.get("title", ""),
            "content": doc.get("content", ""),
            "source": doc.get("source", ""),
            "category": doc.get("category", ""),
            "severity": doc.get("severity", ""),
            "score": doc.score if hasattr(doc, "score") else None,
        })
    
    return formatted_results
```

---

## Data Flow Summary

### Ingestion Pipeline

```
Document Sources
  ↓
Scrapers (redis_docs, redis_kb, etc.)
  ↓
Artifact Storage (./artifacts/{batch_date}/)
  ↓
Ingestion Pipeline
  ↓
Document Chunking (1000 chars, 200 overlap)
  ↓
Embedding Generation (OpenAI text-embedding-3-small)
  ↓
Deduplication (reuse unchanged embeddings)
  ↓
Vector Index Storage (Redis with RedisVL)
  ↓
Search & Retrieval (Vector similarity search)
```

### Storage Locations

1. **Artifacts:** `./artifacts/{batch_date}/` (JSON files)
2. **Vector Index:** Redis `sre:knowledge` (RediSearch index)
3. **Chunk Data:** Redis hashes `sre:knowledge:{chunk_id}`
4. **Embedding Cache:** Redis `embeddings_cache:{content_hash}`

---

## Configuration

### Embedding Model

**Default:** `text-embedding-3-small` (OpenAI)
- **Dimensions:** 1536
- **Cost:** Lower cost, good quality
- **Alternative:** `text-embedding-3-large` (3072 dimensions, higher cost)

**Configuration:**
```python
# redis_sre_agent/core/config.py
embedding_model: str = "text-embedding-3-small"
```

### Chunking Configuration

**Default Settings:**
```python
{
    "chunk_size": 1000,              # Characters
    "chunk_overlap": 200,            # Characters
    "min_chunk_size": 100,           # Characters
    "max_chunks_per_doc": 10,        # Maximum chunks
    "splitting_strategy": "recursive", # Strategy
}
```

**Configurable via:**
- Knowledge settings API (`/api/v1/knowledge/settings`)
- Pipeline configuration
- Environment variables

---

## Summary

### Key Points

1. **Vectorization Model:** OpenAI `text-embedding-3-small` (1536 dimensions)
2. **Storage:** Redis with RedisVL (RediSearch vector search)
3. **Chunking:** 1000 characters with 200 overlap (configurable)
4. **Deduplication:** Reuses embeddings for unchanged content
5. **Search:** Vector similarity search with cosine distance

### Data Processed

- **Documents:** Redis documentation, runbooks, knowledge base articles
- **Format:** HTML → Markdown → Chunks → Embeddings → Vector Index
- **Storage:** Redis vector index with metadata

### Performance

- **Embedding Generation:** Batch processing for efficiency
- **Caching:** Redis cache for identical content
- **Deduplication:** Reuses embeddings, reduces API costs
- **Search:** Fast vector similarity search (HNSW algorithm)

---

**Last Updated:** 2025-12-18






