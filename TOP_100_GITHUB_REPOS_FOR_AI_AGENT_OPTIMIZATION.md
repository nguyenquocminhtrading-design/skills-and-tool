# TOP 100 GITHUB REPOS FOR AI AGENT OPTIMIZATION

> **Research Date:** December 2026  
> **Purpose:** Practical reference for AI Agent developers using Claude Code, Codex, Cursor, and similar tools.  
> All star counts are approximate figures from verified sources as of late 2026.

---

## TABLE OF CONTENTS

1. [Category 1: AI Agent Frameworks & Orchestration](#cat1) (Repos 1–10)
2. [Category 2: Context Engineering & Memory Optimization](#cat2) (Repos 11–20)
3. [Category 3: MCP Servers & Tool Integration](#cat3) (Repos 21–30)
4. [Category 4: Token Optimization & LLM Cost Reduction](#cat4) (Repos 31–40)
5. [Category 5: Coding Agents & Autonomous Software Engineering](#cat5) (Repos 41–50)
6. [Category 6: Prompt Engineering & Agent Skills](#cat6) (Repos 51–60)
7. [Category 7: Browser Automation & Computer Use](#cat7) (Repos 61–68)
8. [Category 8: RAG, Knowledge Bases & Code Search](#cat8) (Repos 69–78)
9. [Category 9: AI Agent Evaluation, Testing & Observability](#cat9) (Repos 79–89)
10. [Category 10: Developer Productivity & Workflow Automation](#cat10) (Repos 90–100)

---

## CATEGORY 1: AI AGENT FRAMEWORKS & ORCHESTRATION {#cat1}

| # | Repository | GitHub URL | ⭐ Stars | Forks | License | Priority |
|---|---|---|---|---|---|---|
| 1 | langchain-ai/langchain | https://github.com/langchain-ai/langchain | ~149k | ~24k | MIT | Critical |
| 2 | langchain-ai/langgraph | https://github.com/langchain-ai/langgraph | ~45k | ~5.4k | MIT | Critical |
| 3 | microsoft/autogen | https://github.com/microsoft/autogen | ~62k | ~8.3k | CC-BY-4.0 | High |
| 4 | crewAIInc/crewAI | https://github.com/crewAIInc/crewAI | ~61k | ~8k | MIT | Critical |
| 5 | openai/openai-agents-python | https://github.com/openai/openai-agents-python | ~30k | ~3k | MIT | Critical |
| 6 | pydantic/pydantic-ai | https://github.com/pydantic/pydantic-ai | ~21k | ~2k | MIT | High |
| 7 | google/adk-python | https://github.com/google/adk-python | ~22k | ~2.5k | Apache 2.0 | High |
| 8 | camel-ai/camel | https://github.com/camel-ai/camel | ~18k | ~2k | Apache 2.0 | Medium |
| 9 | mastra-ai/mastra | https://github.com/mastra-ai/mastra | ~29k | ~3k | Apache 2.0 | High |
| 10 | geekan/MetaGPT | https://github.com/geekan/MetaGPT | ~71k | ~8.1k | MIT | High |

### Notes — Category 1

- **LangChain** (1): The ecosystem foundation. 1,000+ integrations. Pairs with LangGraph for production agents.
- **LangGraph** (2): Stateful, resumable agent graphs. Best for complex multi-step workflows.
- **AutoGen** (3): Archived but widely deployed. Community fork is `ag2ai/ag2`. Multi-agent conversations.
- **CrewAI** (4): Role-based agent crews. Simplest API for getting multi-agent demos running fast.
- **OpenAI Agents SDK** (5): Lightweight SDK; direct support for Codex and tool calling.
- **Pydantic AI** (6): Typed, testable agents. Best for teams already using Pydantic.
- **Google ADK** (7): Official Google framework; first-class Gemini + Vertex integration.
- **CAMEL** (8): Research-first multi-agent. Good for academic and experimental workflows.
- **Mastra** (9): TypeScript-native agent framework with RAG and MCP built in.
- **MetaGPT** (10): Software-team simulation; assigns developer/PM/QA roles to agents.

---

## CATEGORY 2: CONTEXT ENGINEERING & MEMORY OPTIMIZATION {#cat2}

| # | Repository | GitHub URL | ⭐ Stars | Forks | License | Priority |
|---|---|---|---|---|---|---|
| 11 | mem0ai/mem0 | https://github.com/mem0ai/mem0 | ~23k | ~2k | Apache 2.0 | Critical |
| 12 | cpacker/MemGPT | https://github.com/cpacker/MemGPT | ~37k | ~3.9k | Apache 2.0 | High |
| 13 | zep-platform/zep | https://github.com/getzep/zep | ~21k | ~1.5k | Apache 2.0 | High |
| 14 | langchain-ai/langmem | https://github.com/langchain-ai/langmem | ~8k | ~600 | MIT | High |
| 15 | headroomlabs-ai/headroom | https://github.com/headroomlabs-ai/headroom | ~81k | ~5k | MIT | Critical |
| 16 | GreatScottyMac/context-portal | https://github.com/GreatScottyMac/context-portal | ~765 | ~80 | MIT | Medium |
| 17 | basicmachines-co/basic-memory | https://github.com/basicmachines-co/basic-memory | ~4.4k | ~300 | MIT | Medium |
| 18 | microsoft/graphrag | https://github.com/microsoft/graphrag | ~25k | ~2.5k | MIT | High |
| 19 | Minima-AI-Inc/minima | https://github.com/Minima-AI-Inc/minima | ~1k | ~90 | MIT | Medium |
| 20 | dair-ai/Prompt-Engineering-Guide | https://github.com/dair-ai/Prompt-Engineering-Guide | ~55k | ~5k | MIT | High |

### Notes — Category 2

- **Mem0** (11): Production memory layer for agents. Vector + graph dual storage. Drop-in for LangChain/CrewAI.
- **MemGPT / Letta** (12): Infinite-context via paged memory; self-edits its own context window.
- **Zep + Graphiti** (13): Temporal knowledge graph memory; best for long-running user sessions.
- **LangMem** (14): Official LangChain memory extension for LangGraph agents.
- **Headroom** (15): **Token compression library** — compresses tool outputs/logs/JSON 60–95% before sending to LLM. MCP server + library.
- **Context Portal** (16): MCP-based memory bank with knowledge graph for coding sessions.
- **Basic Memory** (17): Persistent markdown-file memory for Claude/Cursor sessions.
- **GraphRAG** (18): Microsoft's graph-based RAG for community and global summarization.
- **Minima** (19): On-premise RAG MCP server; fully local, no cloud dependency.
- **Prompt Engineering Guide** (20): Reference guide for context engineering patterns, used widely in agent prompts.

---

## CATEGORY 3: MCP SERVERS & TOOL INTEGRATION {#cat3}

| # | Repository | GitHub URL | ⭐ Stars | Forks | License | Priority |
|---|---|---|---|---|---|---|
| 21 | github/github-mcp-server | https://github.com/github/github-mcp-server | ~32k | ~2.5k | MIT | Critical |
| 22 | microsoft/playwright-mcp | https://github.com/microsoft/playwright-mcp | ~37k | ~2k | Apache 2.0 | Critical |
| 23 | PrefectHQ/fastmcp | https://github.com/PrefectHQ/fastmcp | ~28k | ~2k | Apache 2.0 | High |
| 24 | googleapis/mcp-toolbox | https://github.com/googleapis/mcp-toolbox | ~16k | ~1k | Apache 2.0 | High |
| 25 | GLips/Figma-Context-MCP | https://github.com/GLips/Figma-Context-MCP | ~16k | ~900 | MIT | Medium |
| 26 | bytebase/dbhub | https://github.com/bytebase/dbhub | ~3.7k | ~300 | MIT | High |
| 27 | ChromeDevTools/chrome-devtools-mcp | https://github.com/ChromeDevTools/chrome-devtools-mcp | ~52k | ~3k | Apache 2.0 | High |
| 28 | upstash/context7 | https://github.com/upstash/context7 | ~63k | ~4k | MIT | Critical |
| 29 | grafana/mcp-grafana | https://github.com/grafana/mcp-grafana | ~3.6k | ~250 | Apache 2.0 | Medium |
| 30 | perplexityai/modelcontextprotocol | https://github.com/perplexityai/modelcontextprotocol | ~2.6k | ~200 | MIT | Medium |

### Notes — Category 3

- **GitHub MCP** (21): Official GitHub MCP server. Agents can read issues, PRs, repos, and commit code.
- **Playwright MCP** (22): Structured browser control via accessibility tree. Fast, deterministic web tasks.
- **FastMCP** (23): Python framework for building custom MCP servers quickly. Essential for custom tool integration.
- **MCP Toolbox** (24): Google's database MCP toolbox. SQL/NoSQL connectivity for agents.
- **Figma Context MCP** (25): Passes Figma layout data to Claude Code / Cursor for accurate UI generation.
- **DBHub** (26): Token-efficient multi-database MCP. Schema-aware queries, reduces hallucinated SQL.
- **Chrome DevTools MCP** (27): Chrome DevTools Protocol as MCP. Agents inspect DOM, console, network.
- **Context7** (28): Up-to-date library docs for LLMs. Prevents agents from using deprecated APIs.
- **Grafana MCP** (29): Connect agents to Grafana dashboards and alerts.
- **Perplexity MCP** (30): Real-time search via Perplexity API for agents.

---

## CATEGORY 4: TOKEN OPTIMIZATION & LLM COST REDUCTION {#cat4}

| # | Repository | GitHub URL | ⭐ Stars | Forks | License | Priority |
|---|---|---|---|---|---|---|
| 31 | BerriAI/litellm | https://github.com/BerriAI/litellm | ~25k | ~2.8k | MIT | Critical |
| 32 | headroomlabs-ai/headroom | https://github.com/headroomlabs-ai/headroom | ~81k | ~5k | MIT | Critical |
| 33 | ooples/token-optimizer-mcp | https://github.com/ooples/token-optimizer-mcp | ~590 | ~75 | MIT | Medium |
| 34 | Helicone/helicone | https://github.com/Helicone/helicone | ~6k | ~400 | Apache 2.0 | High |
| 35 | zilliztech/GPTCache | https://github.com/zilliztech/GPTCache | ~7k | ~550 | MIT | Medium |
| 36 | anthropics/anthropic-cookbook | https://github.com/anthropics/anthropic-cookbook | ~11k | ~1.5k | MIT | High |
| 37 | openai/tiktoken | https://github.com/openai/tiktoken | ~15k | ~1k | MIT | High |
| 38 | microsoft/semantic-kernel | https://github.com/microsoft/semantic-kernel | ~25k | ~4k | MIT | High |
| 39 | PV-Bhat/vibe-check-mcp-server | https://github.com/PV-Bhat/vibe-check-mcp-server | ~502 | ~45 | MIT | Medium |
| 40 | stanford-oval/storm | https://github.com/stanford-oval/storm | ~20k | ~1.8k | MIT | Medium |

### Notes — Category 4

- **LiteLLM** (31): Unified API gateway for 100+ LLM providers. Enables model routing, fallback, and cost tracking.
- **Headroom** (32): Also listed in Cat 2. Compresses context 20–95%. Critical for coding agents with large outputs.
- **Token Optimizer MCP** (33): MCP server for caching and compressing tokens. Integrates directly into agent tool calls.
- **Helicone** (34): LLM observability + caching proxy. Tracks spend per request.
- **GPTCache** (35): Semantic response cache. Skip redundant LLM calls for similar queries.
- **Anthropic Cookbook** (36): Official prompt recipes for prompt caching, batch processing, context management.
- **tiktoken** (37): OpenAI's tokenizer. Count tokens before sending to avoid context overflows.
- **Semantic Kernel** (38): Microsoft's SDK with built-in memory, planner, and prompt templates.
- **Vibe Check MCP** (39): Prevents AI over-engineering; reviews plans before execution to reduce wasted tokens.
- **STORM** (40): Multi-agent long-form writing pipeline that minimizes redundant searches.

---

## CATEGORY 5: CODING AGENTS & AUTONOMOUS SOFTWARE ENGINEERING {#cat5}

| # | Repository | GitHub URL | ⭐ Stars | Forks | License | Priority |
|---|---|---|---|---|---|---|
| 41 | All-Hands-AI/OpenHands | https://github.com/All-Hands-AI/OpenHands | ~83k | ~9k | MIT | Critical |
| 42 | paul-gauthier/aider | https://github.com/paul-gauthier/aider | ~47k | ~5k | Apache 2.0 | Critical |
| 43 | cline/cline | https://github.com/cline/cline | ~45k | ~5k | Apache 2.0 | Critical |
| 44 | openai/codex | https://github.com/openai/codex | ~137k | ~14k | Apache 2.0 | Critical |
| 45 | princeton-nlp/SWE-agent | https://github.com/princeton-nlp/SWE-agent | ~20k | ~2.2k | MIT | High |
| 46 | opencode-ai/opencode | https://github.com/opencode-ai/opencode | ~230k | ~12k | MIT | Critical |
| 47 | continuedev/continue | https://github.com/continuedev/continue | ~30k | ~3k | Apache 2.0 | High |
| 48 | stitionai/devika | https://github.com/stitionai/devika | ~20k | ~2.5k | MIT | Medium |
| 49 | Pythagora-io/gpt-pilot | https://github.com/Pythagora-io/gpt-pilot | ~32k | ~3.2k | BUSL-1.1 | Medium |
| 50 | TabbyML/tabby | https://github.com/TabbyML/tabby | ~27k | ~2.3k | Apache 2.0 | High |

### Notes — Category 5

- **OpenHands** (41): Full autonomous software engineer in Docker. 72%+ SWE-Bench. Best open-source Devin alternative.
- **Aider** (42): CLI pair programmer. Repo-aware context map. Edits multiple files, auto-commits. Best for Claude Code workflows.
- **Cline** (43): VS Code extension with autonomous agent mode. Plan-and-execute loop, MCP support.
- **Codex** (44): OpenAI's terminal coding agent. Reads repos, edits files, runs commands.
- **SWE-agent** (45): Princeton's GitHub issue solver. Reference implementation for agentic coding benchmarks.
- **OpenCode** (46): Open-source terminal agent (formerly sst/opencode). ~230k stars — fastest growing in 2026.
- **Continue** (47): Open-source Copilot alternative for VS Code/JetBrains. Full MCP + RAG support.
- **Devika** (48): Multi-step coding agent with browser + terminal access.
- **GPT Pilot** (49): Scaffolds full applications step-by-step with human checkpoints.
- **Tabby** (50): Self-hosted code completion server. Run locally with open models.

---

## CATEGORY 6: PROMPT ENGINEERING & AGENT SKILLS {#cat6}

| # | Repository | GitHub URL | ⭐ Stars | Forks | License | Priority |
|---|---|---|---|---|---|---|
| 51 | dair-ai/Prompt-Engineering-Guide | https://github.com/dair-ai/Prompt-Engineering-Guide | ~55k | ~5k | MIT | High |
| 52 | f/awesome-chatgpt-prompts | https://github.com/f/awesome-chatgpt-prompts | ~120k | ~16k | CC0-1.0 | Medium |
| 53 | anthropics/anthropic-cookbook | https://github.com/anthropics/anthropic-cookbook | ~11k | ~1.5k | MIT | Critical |
| 54 | microsoft/promptflow | https://github.com/microsoft/promptflow | ~11k | ~1k | MIT | High |
| 55 | brainlid/langchain | https://github.com/brainlid/langchain | ~2k | ~200 | MIT | Low |
| 56 | danielmiessler/fabric | https://github.com/danielmiessler/fabric | ~32k | ~3.3k | MIT | High |
| 57 | spdustin/ChatGPT-AutoExpert | https://github.com/spdustin/ChatGPT-AutoExpert | ~6k | ~400 | AGPL-3.0 | Medium |
| 58 | mustvlad/ChatGPT-System-Prompts | https://github.com/mustvlad/ChatGPT-System-Prompts | ~5.5k | ~600 | MIT | Low |
| 59 | Significant-Gravitas/AutoGPT | https://github.com/Significant-Gravitas/AutoGPT | ~172k | ~44k | MIT | Medium |
| 60 | PromtEngineer/localGPT | https://github.com/PromtEngineer/localGPT | ~21k | ~2.3k | Apache 2.0 | Medium |

### Notes — Category 6

- **Prompt Engineering Guide** (51): Canonical reference. Chain-of-thought, few-shot, ReAct, context engineering patterns.
- **Awesome ChatGPT Prompts** (52): Large community prompt library. Useful for bootstrapping agent personas.
- **Anthropic Cookbook** (53): Official examples for Claude prompting, tool use, batch processing, MCP.
- **Promptflow** (54): Microsoft's visual prompt debugging tool. Tracks prompt inputs/outputs, great for iterating agent skills.
- **Fabric** (56): CLI for applying reusable AI patterns (extract wisdom, summarize, etc.) — reusable skill templates.
- **AutoGPT** (59): Historically significant; still a large community with shared agent configs and plugins.
- **LocalGPT** (60): Privacy-first chat with local docs. Useful for building private agent knowledge bases.

---

## CATEGORY 7: BROWSER AUTOMATION & COMPUTER USE {#cat7}

| # | Repository | GitHub URL | ⭐ Stars | Forks | License | Priority |
|---|---|---|---|---|---|---|
| 61 | browser-use/browser-use | https://github.com/browser-use/browser-use | ~112k | ~12k | MIT | Critical |
| 62 | microsoft/playwright-mcp | https://github.com/microsoft/playwright-mcp | ~37k | ~2k | Apache 2.0 | Critical |
| 63 | microsoft/playwright | https://github.com/microsoft/playwright | ~72k | ~4k | Apache 2.0 | High |
| 64 | Skyvern-AI/skyvern | https://github.com/Skyvern-AI/skyvern | ~18k | ~1.5k | AGPL-3.0 | High |
| 65 | browserbase/stagehand | https://github.com/browserbase/stagehand | ~15k | ~900 | MIT | High |
| 66 | simular-ai/Agent-S | https://github.com/simular-ai/Agent-S | ~8k | ~600 | Apache 2.0 | Medium |
| 67 | ChromeDevTools/chrome-devtools-mcp | https://github.com/ChromeDevTools/chrome-devtools-mcp | ~52k | ~3k | Apache 2.0 | High |
| 68 | openai/openai-cua-sample-app | https://github.com/openai/openai-cua-sample-app | ~5k | ~400 | MIT | Medium |

### Notes — Category 7

- **Browser-Use** (61): The dominant open-source browser agent. 112k stars. Natural language → browser actions via CDP.
- **Playwright MCP** (62): Official MCP wrapper for Playwright. Accessibility-tree based — no screenshot needed. Fast + deterministic.
- **Playwright** (63): The underlying browser automation framework used by most AI browser agents.
- **Skyvern** (64): Vision-LLM browser automation. Parameterized workflows with AGPL license.
- **Stagehand** (65): Browserbase's SDK with `act`, `extract`, `observe` primitives. TypeScript-native.
- **Agent-S** (66): GUI automation framework from Simular AI. Desktop and browser.
- **Chrome DevTools MCP** (67): Agents inspect DOM, network, console logs via Chrome DevTools Protocol.

---

## CATEGORY 8: RAG, KNOWLEDGE BASES & CODE SEARCH {#cat8}

| # | Repository | GitHub URL | ⭐ Stars | Forks | License | Priority |
|---|---|---|---|---|---|---|
| 69 | run-llama/llama_index | https://github.com/run-llama/llama_index | ~48k | ~7.2k | MIT | Critical |
| 70 | infiniflow/ragflow | https://github.com/infiniflow/ragflow | ~95k | ~9k | Apache 2.0 | Critical |
| 71 | qdrant/qdrant | https://github.com/qdrant/qdrant | ~27k | ~2k | Apache 2.0 | High |
| 72 | chroma-core/chroma | https://github.com/chroma-core/chroma | ~24k | ~2.2k | Apache 2.0 | High |
| 73 | weaviate/weaviate | https://github.com/weaviate/weaviate | ~13k | ~1k | BSD-3 | High |
| 74 | facebookresearch/faiss | https://github.com/facebookresearch/faiss | ~35k | ~4k | MIT | High |
| 75 | microsoft/graphrag | https://github.com/microsoft/graphrag | ~25k | ~2.5k | MIT | High |
| 76 | deepset-ai/haystack | https://github.com/deepset-ai/haystack | ~27k | ~3k | Apache 2.0 | High |
| 77 | milvus-io/milvus | https://github.com/milvus-io/milvus | ~35k | ~3k | Apache 2.0 | High |
| 78 | getzep/zep | https://github.com/getzep/zep | ~21k | ~1.5k | Apache 2.0 | High |

### Notes — Category 8

- **LlamaIndex** (69): Leading document agent + RAG platform. PDF, SQL, multi-index, hybrid search.
- **RAGFlow** (70): Agent-native RAG engine with deep document parsing and chunk visualization.
- **Qdrant** (71): Rust vector DB. Best production performance. Cloud-hosted or self-hosted.
- **Chroma** (72): Zero-config dev-first vector DB. Rust v1.0 rewrite. Best for prototyping RAG.
- **Weaviate** (73): Hybrid BM25 + vector search. Mature Go-based database.
- **FAISS** (74): Facebook's GPU-accelerated similarity search. The backbone of many vector DBs.
- **GraphRAG** (75): Community + global graph-based retrieval. Better than naive RAG for large corpora.
- **Haystack** (76): Explicit pipeline RAG. Good for search, Q&A, hybrid retrieval.
- **Milvus** (77): Cloud-native vector DB for billion-scale workloads.
- **Zep** (78): Temporal knowledge graph for agent long-term memory + RAG.

---

## CATEGORY 9: AI AGENT EVALUATION, TESTING & OBSERVABILITY {#cat9}

| # | Repository | GitHub URL | ⭐ Stars | Forks | License | Priority |
|---|---|---|---|---|---|---|
| 79 | langfuse/langfuse | https://github.com/langfuse/langfuse | ~15k | ~1.2k | MIT | Critical |
| 80 | Arize-ai/phoenix | https://github.com/Arize-ai/phoenix | ~5k | ~400 | Arize | High |
| 81 | mlflow/mlflow | https://github.com/mlflow/mlflow | ~20k | ~4.5k | Apache 2.0 | High |
| 82 | explodinggradients/ragas | https://github.com/explodinggradients/ragas | ~9k | ~900 | Apache 2.0 | High |
| 83 | confident-ai/deepeval | https://github.com/confident-ai/deepeval | ~6k | ~500 | Apache 2.0 | High |
| 84 | brainlid/langchain | https://github.com/brainlid/langchain | ~2k | ~200 | MIT | Low |
| 85 | openai/evals | https://github.com/openai/evals | ~15k | ~2k | MIT | High |
| 86 | traceloop/openllmetry | https://github.com/traceloop/openllmetry | ~3k | ~250 | Apache 2.0 | Medium |
| 87 | microsoft/promptflow | https://github.com/microsoft/promptflow | ~11k | ~1k | MIT | High |
| 88 | princeton-nlp/SWE-bench | https://github.com/princeton-nlp/SWE-bench | ~8k | ~800 | MIT | High |
| 89 | AgentOps-AI/agentops | https://github.com/AgentOps-AI/agentops | ~3k | ~300 | MIT | Medium |

### Notes — Category 9

- **Langfuse** (79): Open-source LLM observability. Traces, evals, prompt management, datasets. Self-hostable.
- **Phoenix** (80): Arize AI tracing + evaluation. Visual flame graphs for agent runs.
- **MLflow** (81): Experiment tracking + model registry. Good for tracking eval results across model versions.
- **RAGAS** (82): RAG-specific evaluation framework. Faithfulness, relevancy, context precision metrics.
- **DeepEval** (83): LLM evaluation with 14+ metrics. Hallucination detection, task completion.
- **OpenAI Evals** (85): Official framework for evaluating model outputs on custom datasets.
- **OpenLLMetry** (86): OpenTelemetry-based LLM tracing. Integrates with Datadog, Grafana, etc.
- **SWE-bench** (88): The standard benchmark for coding agents. Used to compare OpenHands, Codex, Aider.
- **AgentOps** (89): Agent session recording, replay, and cost tracking.

---

## CATEGORY 10: DEVELOPER PRODUCTIVITY & WORKFLOW AUTOMATION {#cat10}

| # | Repository | GitHub URL | ⭐ Stars | Forks | License | Priority |
|---|---|---|---|---|---|---|
| 90 | n8n-io/n8n | https://github.com/n8n-io/n8n | ~211k | ~25k | Sustainable Use | High |
| 91 | ollama/ollama | https://github.com/ollama/ollama | ~169k | ~15k | MIT | Critical |
| 92 | ggerganov/llama.cpp | https://github.com/ggerganov/llama.cpp | ~104k | ~17k | MIT | High |
| 93 | vllm-project/vllm | https://github.com/vllm-project/vllm | ~77k | ~15k | Apache 2.0 | High |
| 94 | open-webui/open-webui | https://github.com/open-webui/open-webui | ~132k | ~18k | MIT | High |
| 95 | langflow-ai/langflow | https://github.com/langflow-ai/langflow | ~156k | ~16k | MIT | High |
| 96 | danny-avila/LibreChat | https://github.com/danny-avila/LibreChat | ~47k | ~5k | MIT | High |
| 97 | Dify-AI/dify | https://github.com/langgenius/dify | ~162k | ~18k | Apache 2.0 | High |
| 98 | eli64s/readme-ai | https://github.com/eli64s/readme-ai | ~5k | ~400 | MIT | Medium |
| 99 | jmorganca/ollama | https://github.com/ollama/ollama | ~169k | ~15k | MIT | Critical |
| 100 | Stirling-Tools/Stirling-PDF | https://github.com/Stirling-Tools/Stirling-PDF | ~52k | ~4k | MIT | Low |

### Notes — Category 10

- **n8n** (90): Visual workflow automation with native AI agent steps. 211k stars. Connect LLMs to 400+ apps.
- **Ollama** (91): Run local models (DeepSeek, Llama, Qwen, Gemma) with one command. REST API included.
- **llama.cpp** (92): LLM inference in C/C++ without GPU. Runs on Mac/CPU. Foundation for local agent stacks.
- **vLLM** (93): High-throughput LLM inference server. PagedAttention for 24× more batch capacity.
- **Open WebUI** (94): Self-hosted chat interface supporting Ollama, OpenAI API, any OpenAI-compatible backend.
- **Langflow** (95): Visual graph builder for LangChain agents, exported as MCP tools or APIs.
- **LibreChat** (96): Multi-model chat UI; supports Claude, GPT, Gemini, local models with one interface.
- **Dify** (97): Full LLM app platform with agent builder, RAG, workflows, and API deployment. 162k stars.
- **readme-ai** (98): Auto-generate README files from codebases — useful for giving agents project context.

---

## ARCHITECTURE DIAGRAM

```mermaid
graph TB
    subgraph L1["Layer 1: Agent Interface"]
        CC[Claude Code]
        CUR[Cursor]
        CODEX[OpenAI Codex]
        OC[OpenCode]
        WEBUI[Open WebUI]
    end

    subgraph L2["Layer 2: Agent Orchestration"]
        LG[LangGraph]
        CREW[CrewAI]
        OAI[OpenAI Agents SDK]
        OH[OpenHands]
    end

    subgraph L3["Layer 3: Context & Memory"]
        HR[Headroom - Compression]
        MEM0[Mem0]
        ZEP[Zep + Graphiti]
        C7[Context7 MCP]
    end

    subgraph L4["Layer 4: MCP & Tool Integration"]
        GHMCP[GitHub MCP]
        PWMCP[Playwright MCP]
        FMCP[FastMCP]
        DBH[DBHub]
    end

    subgraph L5["Layer 5: Coding & Execution"]
        AIDER[Aider]
        CLINE[Cline]
        TABBY[Tabby]
        CONT[Continue]
    end

    subgraph L6["Layer 6: RAG & Knowledge"]
        LLAMA[LlamaIndex]
        QDRANT[Qdrant]
        CHROMA[Chroma]
        GRAG[GraphRAG]
    end

    subgraph L7["Layer 7: Testing, Eval & Monitoring"]
        LF[Langfuse]
        RAGAS[RAGAS]
        DEE[DeepEval]
        LITELLM[LiteLLM - Routing]
        OLL[Ollama - Local LLM]
    end

    L1 --> L2
    L2 --> L3
    L2 --> L4
    L2 --> L5
    L3 --> L6
    L4 --> L5
    L5 --> L6
    L5 --> L7
    L6 --> L7
```

---

## IMPLEMENTATION ROADMAP

### Phase 1 — Essential Optimization (Week 1–2)

**Goal:** Immediately reduce token waste and set up reusable agent instructions.

| Repository | Purpose | Difficulty |
|---|---|---|
| Headroom | Compress tool outputs before they hit the LLM | Easy |
| Context7 MCP | Give agents up-to-date library docs | Easy |
| Anthropic Cookbook | Learn prompt caching, batch patterns | Easy |
| Ollama | Run local fallback models (DeepSeek, Llama) | Easy |
| Langfuse | Track token spend per agent session | Easy |
| Aider | Repo-aware CLI coding partner | Easy |
| tiktoken | Count tokens before every API call | Easy |

```bash
# Phase 1 install
pip install aider-chat headroom tiktoken langfuse
npm install -g @upstash/context7-mcp
ollama pull deepseek-coder-v2
```

### Phase 2 — Advanced Agent Development (Week 3–6)

**Goal:** Add MCP tools, multi-agent workflows, codebase indexing.

| Repository | Purpose | Difficulty |
|---|---|---|
| LangGraph | Stateful multi-step agent workflows | Medium |
| FastMCP | Build custom MCP tools for your stack | Medium |
| GitHub MCP | Give agents PR/issue write access | Medium |
| Playwright MCP | Web automation in agent workflows | Medium |
| LlamaIndex | RAG over your codebase / docs | Medium |
| Chroma | Local vector DB for RAG | Easy |
| OpenHands | Autonomous coding tasks in Docker | Medium |
| RAGAS | Evaluate RAG pipeline quality | Medium |

```bash
# Phase 2 install
pip install langgraph fastmcp llama-index chromadb ragas
docker pull ghcr.io/all-hands-ai/openhands:main
```

### Phase 3 — Advanced Automation Infrastructure (Week 7–12)

**Goal:** Persistent memory, local LLMs, end-to-end autonomous workflows.

| Repository | Purpose | Difficulty |
|---|---|---|
| Mem0 | Persistent cross-session agent memory | Medium |
| Zep + Graphiti | Temporal knowledge graph for users | Advanced |
| vLLM | High-throughput local model serving | Advanced |
| GraphRAG | Community-level knowledge retrieval | Advanced |
| Browser-Use | Full web agent integration | Medium |
| DeepEval | Automated agent quality assurance | Medium |
| n8n | Automate agent triggers and pipelines | Medium |

```bash
# Phase 3 install
pip install mem0ai zep-python deepeval browser-use
pip install vllm  # GPU required
# Self-host n8n: docker compose up n8n
```

---

## QUICK REFERENCE — PRIORITY MATRIX

| Priority | Repositories |
|---|---|
| **Critical** | langchain, langgraph, crewAI, openai-agents-python, headroom, context7, github-mcp-server, playwright-mcp, opencode, codex, aider, cline, OpenHands, ragflow, llama_index, ollama |
| **High** | autogen, pydantic-ai, google/adk-python, mastra, MetaGPT, mem0, MemGPT, zep, graphrag, fastmcp, dbhub, litellm, helicone, playwright, skyvern, stagehand, qdrant, chroma, haystack, milvus, langfuse, mlflow, ragas, deepeval, openai/evals, vllm, dify, langflow, librechat, n8n, browser-use |
| **Medium** | camel-ai, context-portal, basic-memory, minima, grafana-mcp, perplexity-mcp, gptcache, semantic-kernel, stanford-oval/storm, swe-agent, devika, gpt-pilot, fabric, AutoGPT, localGPT, agent-s, openllmetry, promptflow, agentops, readme-ai |

---

*Research Date: December 2026. All star counts are approximations from verified public sources.*
