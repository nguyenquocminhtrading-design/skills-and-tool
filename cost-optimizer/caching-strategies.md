# Caching Strategies for AI Calls

## Why Cache?
LLM calls are expensive and slow. Many inputs are repeated or semantically similar. Caching eliminates redundant calls.

## Strategy 1: Exact Match Cache (Simplest)

Use for: Identical prompts called repeatedly (e.g., fixed templates)

```python
import hashlib, json
from functools import lru_cache

def cache_key(prompt: str, model: str) -> str:
    return hashlib.sha256(f"{model}:{prompt}".encode()).hexdigest()

# In-memory LRU (process lifetime)
@lru_cache(maxsize=1000)
def cached_llm_call(prompt: str, model: str) -> str:
    return llm_client.complete(prompt, model=model)

# Persistent: Redis
def redis_cached_call(prompt, model, redis_client, ttl=3600):
    key = cache_key(prompt, model)
    if cached := redis_client.get(key):
        return cached.decode()
    result = llm_client.complete(prompt, model=model)
    redis_client.setex(key, ttl, result)
    return result
```

## Strategy 2: Semantic Cache (Smarter)

Use for: Queries that mean the same thing even if worded differently

```python
# Using qdrant for semantic similarity cache
from qdrant_client import QdrantClient
import numpy as np

SIMILARITY_THRESHOLD = 0.95  # Tune this

def semantic_cache_lookup(query: str, embedder, qdrant: QdrantClient):
    query_vector = embedder.embed(query)
    results = qdrant.search(
        collection_name="llm_cache",
        query_vector=query_vector,
        limit=1
    )
    if results and results[0].score >= SIMILARITY_THRESHOLD:
        return results[0].payload["response"]  # Cache hit
    return None  # Cache miss
```

## Strategy 3: Prefix Caching (OpenAI / Anthropic native)

OpenAI and Anthropic automatically cache repeated prompt prefixes.
To maximize benefit:
- Put static content (system prompt, guardrails, persona) at the START
- Put dynamic content (user message, variable data) at the END
- Keep static prefix ≥ 1024 tokens for caching to activate

```
System prompt (static, cached) → 500 tokens
Design system context (static, cached) → 2000 tokens  
User question (dynamic, NOT cached) → 100 tokens
```

## Strategy 4: Embedding Cache

Don't re-embed unchanged documents.

```python
# Track content hash → embedding mapping
embedding_cache = {}

def get_or_embed(text: str, embedder) -> list[float]:
    key = hashlib.md5(text.encode()).hexdigest()
    if key not in embedding_cache:
        embedding_cache[key] = embedder.embed(text)
    return embedding_cache[key]
```

## Strategy 5: Batch Processing

Instead of 100 sequential calls, batch:
```python
# OpenAI batch API (50% discount, 24h turnaround)
# Use for non-realtime tasks: data labeling, embeddings, evals

responses = openai.beta.batches.create(
    input_file_id=file_id,
    endpoint="/v1/chat/completions",
    completion_window="24h"
)
```

## Cache TTL Guidelines

| Content Type | Recommended TTL |
|-------------|----------------|
| Static reference docs | 7 days |
| Code analysis results | 1 day |
| Conversation summaries | 1 hour |
| Real-time user queries | No cache |
| Product descriptions | 24 hours |
