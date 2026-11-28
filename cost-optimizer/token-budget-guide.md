# Token Budget Guide

## Why Token Budget Matters
Every LLM has a context window limit. Exceeding it causes truncation (losing information) or errors. Even within limits, more tokens = more cost + slower responses.

## Typical Token Counts

| Content | Approx Tokens |
|---------|--------------|
| 1 word (English) | 1.3 tokens |
| 1 line of code | 10-15 tokens |
| 100 lines of code | 800-1200 tokens |
| 1 page of text | 500-700 tokens |
| This file (1KB) | ~250 tokens |
| Average README | 1,000-3,000 tokens |
| Large source file (500 lines) | 4,000-6,000 tokens |

## Budget Allocation (for a 128k context)

```
System prompt:         ≤ 500 tokens   (guardrails, persona, format)
Conversation history:  ≤ 20,000 tokens (summarize older turns)
Task context (code):   ≤ 50,000 tokens (relevant files only)
User message:          ≤ 2,000 tokens
Output budget:         ≤ 4,000 tokens (set max_tokens)
Safety buffer:         ~52,000 tokens
```

## Strategies to Reduce Tokens

### 1. Send Only Relevant Context
❌ Send entire repository  
✅ Send only the files touched by the task

### 2. Summarize Conversation History
After 10 turns, summarize previous turns:
```
"Previous context summary: We designed a user auth system using JWT + Postgres. 
Main decisions: refresh tokens stored in DB, access tokens expire in 15min."
```

### 3. Strip Unnecessary Content
- Remove comments if the code is self-explanatory
- Remove import statements if not relevant to the question
- Remove whitespace-only lines in large files

### 4. Use Structured Prompts
Structured prompts (with clear sections) need fewer clarifying follow-ups → fewer total tokens across the conversation.

### 5. Chunk Large Files
Instead of sending 1,000 lines at once, send:
- Lines 1-200 (ask question about this chunk)
- Lines 201-400 (if needed)

## Tools to Count Tokens
- OpenAI: `tiktoken` library — `tiktoken.encoding_for_model("gpt-4o").encode(text)`
- Anthropic: `anthropic.count_tokens()`  
- Google: `genai.count_tokens()`
- Quick estimate: `len(text.split()) * 1.3`
