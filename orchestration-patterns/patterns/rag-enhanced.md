# RAG-Enhanced Pattern

## When to Use
- Task requires grounding in specific documents, codebase, or knowledge base
- LLM's training data is insufficient or potentially outdated
- Need citation/attribution for answers
- Example: "What does our API documentation say about rate limits?"

## Diagram
```
Query → [Embed Query] → Vector Search → [Retrieve top-k docs]
                                              ↓
                              [LLM: answer using retrieved context]
                                              ↓
                              Answer + Citations
```

## Standard RAG Pipeline

### Step 1: Index Documents (one-time setup)
```python
from chromadb import Client
import openai

def index_documents(docs: list[dict], collection_name: str):
    client = Client()
    collection = client.get_or_create_collection(collection_name)
    
    for doc in docs:
        embedding = openai.embeddings.create(
            model="text-embedding-3-small",
            input=doc["content"]
        ).data[0].embedding
        
        collection.add(
            ids=[doc["id"]],
            embeddings=[embedding],
            documents=[doc["content"]],
            metadatas=[{"source": doc["source"], "title": doc["title"]}]
        )
```

### Step 2: Query
```python
def rag_query(question: str, collection, top_k: int = 5) -> str:
    # Embed query
    query_embedding = openai.embeddings.create(
        model="text-embedding-3-small",
        input=question
    ).data[0].embedding
    
    # Retrieve
    results = collection.query(
        query_embeddings=[query_embedding],
        n_results=top_k
    )
    
    # Build context
    context = "\n\n".join([
        f"[Source: {meta['source']}]\n{doc}"
        for doc, meta in zip(results["documents"][0], results["metadatas"][0])
    ])
    
    # Answer
    response = openai.chat.completions.create(
        model="gpt-4o-mini",
        messages=[
            {"role": "system", "content": "Answer using only the provided context. If unsure, say so."},
            {"role": "user", "content": f"Context:\n{context}\n\nQuestion: {question}"}
        ]
    )
    return response.choices[0].message.content
```

## MCP Servers for RAG
From `mcp-registry/registry.json`:
- Local: `chromadb` or `qdrant-client`
- Cloud: `pinecone-mcp`

## Tips
- Chunk size: 512 tokens with 50-token overlap
- Rerank results before passing to LLM (Cohere Rerank API)
- Always include source attribution in final answer
- For code repos, use AST-aware chunking (keep functions intact)
