# Cẩm Nang Chi Tiết 100 GitHub Repositories: AI Agents, Token Efficiency & Finance Automation

Tài liệu này phân tích chi tiết toàn bộ **100 repositories** từ danh sách nguồn `100_github_repos_ai_agents_finance_automation.md`. Mỗi repository được trình bày theo cấu trúc chuẩn hoá:
- **Repo & Link**: Đường dẫn chính thức trên GitHub.
- **Mô tả cốt lõi**: Bản chất công cụ là gì, giải quyết bài toán nào.
- **Tính năng nổi bật (Key Features)**: Các khả năng kỹ thuật cốt lõi.
- **Ứng dụng thực tế & Finance Automation**: Áp dụng như thế nào vào tự động hoá, tài chính, kế toán hoặc phát triển phần mềm AI.
- **Ưu / Nhược điểm cần lưu ý**: Điểm mạnh và cảnh báo rủi ro khi triển khai.

---

## MỤC LỤC
1. [Phần A: Token Efficiency, Context Engineering & Memory (Repo 1 – 15)](#phan-a)
2. [Phần B: LLM Gateways, Local Models & Inference (Repo 16 – 30)](#phan-b)
3. [Phần C: Agent Frameworks, Orchestration & Skills (Repo 31 – 50)](#phan-c)
4. [Phần D: Coding Agents, Developer Tools & Codebase Understanding (Repo 51 – 70)](#phan-d)
5. [Phần E: RAG, Document Intelligence, OCR & Research (Repo 71 – 85)](#phan-e)
6. [Phần F: Data, Finance Automation, Analytics & Workflow Infrastructure (Repo 86 – 100)](#phan-f)

---

<a name="phan-a"></a>
# PHẦN A. TOKEN EFFICIENCY, CONTEXT ENGINEERING & MEMORY (1 – 15)

Nhóm công cụ giải quyết bài toán context bloat (tràn cửa sổ ngữ cảnh), chi phí token đắt đỏ, kỹ thuật nén prompt và quản lý bộ nhớ dài hạn (long-term memory) cho Agent.

---

### 1. [tiktoken](https://github.com/openai/tiktoken)
- **Mô tả cốt lõi**: Thư viện BPE (Byte Pair Encoding) tokeniser siêu nhanh của OpenAI viết bằng Rust kết hợp Python binding.
- **Tính năng nổi bật**:
  - Mã hoá và giải mã text sang tokens cực nhanh (nhanh gấp nhiều lần tokeniser chuẩn Hugging Face).
  - Hỗ trợ các chuẩn encoding của OpenAI: `cl100k_base` (GPT-4/3.5), `o200k_base` (GPT-4o, o1, o3).
  - Đếm chính xác số token của prompt trước khi đẩy lên API.
- **Ứng dụng Finance / Automation**:
  - Tính toán trước chi phí API cho báo cáo tài chính hàng triệu ký tự.
  - Cắt nhỏ (chunking) tài liệu kế toán đúng giới hạn token của model mà không bị cắt gãy giữa chữ.
- **Lưu ý**: Chỉ dùng để đếm/chia token; không xử lý embedding hay logic ngữ nghĩa.

---

### 2. [LLMLingua](https://github.com/microsoft/LLMLingua)
- **Mô tả cốt lõi**: Dự án nghiên cứu của Microsoft dùng mô hình ngôn ngữ nhỏ (SLM) để nén prompt dài lên tới 20x mà vẫn giữ nguyên ý nghĩa quan trọng.
- **Tính năng nổi bật**:
  - Tính toán độ hỗn loạn (perplexity) để loại bỏ các token dư thừa, từ ngữ phụ trợ mà không làm mất thông tin mấu chốt.
  - LLMLingua-2 tối ưu nén dựa trên dữ liệu gán nhãn thực tế, tăng tốc độ nén gấp 3-6 lần.
  - Phục hồi lại prompt có cấu trúc cho downstream LLM.
- **Ứng dụng Finance / Automation**:
  - Nén lịch sử hội thoại nhiều vòng của bot tư vấn tài chính hoặc nén chuỗi logs giao dịch ngân hàng trước khi gửi cho LLM.
- **Lưu ý**: **Tuyệt đối không dùng nén mất mát (lossy)** với các con số tài chính, số tài khoản, mã điều khoản hợp đồng vì có thể bị cắt nhầm số liệu.

---

### 3. [claude-mem](https://github.com/thedotmack/claude-mem)
- **Mô tả cốt lõi**: Hệ thống quản lý bộ nhớ cho coding agent (đặc biệt là Claude Code), lưu trữ ngữ cảnh dự án giữa các phiên làm việc.
- **Tính năng nổi bật**:
  - Ghi nhớ các quyết định kiến trúc, quy ước coding và lỗi thường gặp giữa các lần restart terminal.
  - Tự động nạp context quan trọng vào đầu phiên làm việc mới mà không phải đọc lại toàn bộ repo.
- **Ứng dụng Finance / Automation**:
  - Giúp agent phát triển hệ thống tài chính nhớ quy chuẩn kiểm toán, cấu trúc database và logic nghiệp vụ xuyên suốt các ngày làm việc.
- **Lưu ý**: Cần dọn dẹp định kỳ tránh nạp context lỗi thời hoặc sai lệch.

---

### 4. [context-mode](https://github.com/mksglu/context-mode)
- **Mô tả cốt lõi**: Công cụ sandbox và thu gọn kết quả của tools (tool output compression) để bảo vệ context window của Agent.
- **Tính năng nổi bật**:
  - Chặn các output khổng lồ (như `git diff` 5000 dòng hay JSON 20MB) đổ ập vào context.
  - Tóm tắt hoặc lọc ra phần liên quan trực tiếp đến câu hỏi hiện tại.
  - Lưu giữ session context bên ngoài bộ nhớ chính.
- **Ứng dụng Finance / Automation**:
  - Khi agent truy vấn bảng cân đối kế toán hoặc query cơ sở dữ liệu có hàng chục ngàn bản ghi, công cụ này tóm tắt kết quả tránh làm tràn context.
- **Lưu ý**: Cần giám sát xem phần lọc có vô tình bỏ qua dòng dữ liệu tài chính bất thường hay không.

---

### 5. [Headroom](https://github.com/chopratejas/headroom)
- **Mô tả cốt lõi**: Proxy thông minh đứng giữa ứng dụng và LLM, chuyên nén tool output, tài liệu RAG và logs.
- **Tính năng nổi bật**:
  - Tự động loại bỏ HTML thừa, khoảng trắng, định dạng lặp lại.
  - Nén nội dung log runtime trước khi chuyển tới model để debug.
  - Tiết kiệm 30-70% lượng token đầu vào một cách minh bạch.
- **Ứng dụng Finance / Automation**:
  - Lọc bỏ rác HTML/CSS khi crawl báo cáo tài chính từ website của Sở Giao dịch Chứng khoán, chỉ giữ lại bảng biểu và văn bản.
- **Lưu ý**: Cần kiểm thử cấu hình để đảm bảo bảng biểu không bị xô lệch cột.

---

### 6. [claude-mem](https://github.com/thedotmack/claude-mem) *(Mục bổ sung / biến thể kiến trúc)*
- **Mô tả cốt lõi**: Công cụ lưu trữ persistent memory dành riêng cho môi trường Agent đầu cuối.
- **Tính năng nổi bật**:
  - Lưu lại profile dự án dưới dạng markdown ngắn gọn.
  - Cho phép agent tìm kiếm semantic search vào các log phiên làm việc trước.
- **Ứng dụng Finance / Automation**:
  - Lưu lại checklist kiểm tra báo cáo định kỳ hàng tháng của doanh nghiệp.

---

### 7. [LlamaIndex](https://github.com/run-llama/llama_index)
- **Mô tả cốt lõi**: Framework hàng đầu thế giới về RAG (Retrieval-Augmented Generation), kết nối dữ liệu riêng với LLM.
- **Tính năng nổi bật**:
  - Data Connectors: Đọc hơn 100 định dạng dữ liệu (PDF, Excel, Notion, SQL, Slack,...).
  - Cấu trúc chỉ mục đa dạng: Vector Index, Tree Index, Keyword Index, Graph Index.
  - Cơ chế Retrieval & Query Engine nâng cao: HyDE, Sub-question query, Sentence Window Retrieval, Re-ranking.
- **Ứng dụng Finance / Automation**:
  - Xây dựng hệ thống hỏi đáp chuyên sâu trên toàn bộ báo cáo thường niên, báo cáo tài chính kiểm toán và cáo bạch niêm yết.
- **Lưu ý**: Cần tinh chỉnh chunk size và chiến lược metadata filtering phù hợp với bảng số liệu tài chính.

---

### 8. [RAGFlow](https://github.com/infiniflow/ragflow)
- **Mô tả cốt lõi**: Nền tảng RAG mã nguồn mở thế hệ mới dựa trên công nghệ nhận diện cấu trúc tài liệu sâu (Deep Document Understanding).
- **Tính năng nổi bật**:
  - Nhận diện và bóc tách bảng biểu, tiêu đề, chú thích từ PDF scan phức tạp cực kỳ chuẩn xác.
  - Cho phép người dùng xem trực tiếp đoạn văn bản gốc được trích dẫn (visual grounded citation).
  - Giao diện trực quan, hỗ trợ quy trình RAG low-code/no-code.
- **Ứng dụng Finance / Automation**:
  - Trích xuất và tra cứu dữ liệu từ các báo cáo tài chính dạng PDF quét mờ, scan lệch dòng của các công ty Việt Nam/quốc tế.
- **Lưu ý**: Đòi hỏi tài nguyên máy chủ (RAM, GPU) khá lớn nếu tự host toàn bộ hệ thống parsing sâu.

---

### 9. [Mem0](https://github.com/mem0ai/mem0)
- **Mô tả cốt lõi**: Nền tảng "Memory Layer" thông minh cho AI agents (trước đây là EmbedChain), tự động học và nhớ thông tin người dùng.
- **Tính năng nổi bật**:
  - Trích xuất thông tin người dùng theo thời gian thực (User Profile, Preferences, Session History).
  - Tự động cập nhật, hợp nhất hoặc huỷ bỏ các mẩu ký ức mâu thuẫn.
  - Tương thích tốt với LangChain, LlamaIndex, CrewAI.
- **Ứng dụng Finance / Automation**:
  - Xây dựng trợ lý tài chính cá nhân nhớ được: khẩu vị rủi ro, danh mục cổ phiếu hiện tại, ngưỡng cắt lỗ của từng khách hàng qua nhiều tháng.
- **Lưu ý**: Cần chú ý vấn đề tuân thủ bảo vệ dữ liệu cá nhân (GDPR/nghị định bảo vệ dữ liệu cá nhân).

---

### 10. [Zep](https://github.com/getzep/zep)
- **Mô tả cốt lõi**: Fast, scalable building blocks for LLM apps: bộ nhớ đệm và tìm kiếm ngữ cảnh hội thoại có độ trễ cực thấp.
- **Tính năng nổi bật**:
  - Tự động tóm tắt hội thoại liên tục (rolling summarization) mà không làm tăng độ trễ.
  - Tự động trích xuất entities (tên người, tổ chức, số tiền, ngày tháng).
  - Tích hợp sẵn vector search và temporal knowledge search.
- **Ứng dụng Finance / Automation**:
  - Xử lý các chatbot chăm sóc khách hàng ngân hàng/chứng khoán cần phản hồi dưới 1 giây với hàng triệu phiên đồng thời.
- **Lưu ý**: Triển khai tốt nhất trên kiến trúc microservices (Docker/Kubernetes).

---

### 11. [Letta](https://github.com/letta-ai/letta)
- **Mô tả cốt lõi**: Framework xây dựng Stateful LLM Agents với khả năng tự quản lý bộ nhớ (trước đây là dự án nổi tiếng **MemGPT**).
- **Tính năng nổi bật**:
  - Mô phỏng kiến trúc hệ điều hành: Bộ nhớ chính (RAM - context window) và Bộ nhớ phụ (Disk - database).
  - Agent có thể tự quyết định khi nào cần ghi nhớ (write memory) hoặc đọc từ bộ nhớ dài hạn (read external memory) qua tool calls.
  - Agent có thể tự phát triển nhân cách và năng lực qua thời gian.
- **Ứng dụng Finance / Automation**:
  - Xây dựng "Chuyên viên phân tích đầu tư ảo" có khả năng theo dõi một doanh nghiệp qua 5 năm, ghi nhớ từng sự kiện M&A và thay đổi ban lãnh đạo.
- **Lưu ý**: Tiêu tốn nhiều lượt gọi LLM bên dưới do agent liên tục thực hiện các thao tác quản lý bộ nhớ.

---

### 12. [txtai](https://github.com/neuml/txtai)
- **Mô tả cốt lõi**: AI-powered search engine và workflow framework all-in-one chạy hoàn toàn cục bộ (local-first).
- **Tính năng nổi bật**:
  - Kết hợp Vector search, Graph search và Tóm tắt văn bản chỉ trong một gói thư viện Python nhỏ gọn.
  - Chạy mượt mà trên SQLite, Faiss hoặc HNSW mà không cần dựng cụm server phức tạp.
  - Tích hợp audio transcription, pipeline xử lý tài liệu.
- **Ứng dụng Finance / Automation**:
  - Hệ thống tìm kiếm văn bản pháp luật kế toán, thuế và quy định ngân hàng nội bộ chạy offline tại trụ sở công ty.
- **Lưu ý**: Phù hợp quy mô tài liệu vừa và nhỏ; với hàng chục triệu bản ghi nên cân nhắc Milvus/Qdrant.

---

### 13. [Chroma](https://github.com/chroma-core/chroma)
- **Mô tả cốt lõi**: Vector database mã nguồn mở phổ biến nhất cho người mới bắt đầu và các ứng dụng AI nhỏ/vừa.
- **Tính năng nổi bật**:
  - Cài đặt và sử dụng chỉ với 3 dòng code Python (`pip install chromadb`).
  - Hỗ trợ lưu trữ in-memory, lưu file local hoặc chạy client/server qua Docker.
  - Tích hợp sẵn mô hình embedding mặc định.
- **Ứng dụng Finance / Automation**:
  - Làm kho lưu trữ embedding cho các script tự động phân loại hoá đơn và đối soát chứng từ hàng tuần.
- **Lưu ý**: Không thiết kế chuyên sâu cho tìm kiếm phân tán quy mô siêu lớn (hàng trăm triệu vector) với lưu lượng truy cập cao.

---

### 14. [Qdrant](https://github.com/qdrant/qdrant)
- **Mô tả cốt lõi**: Vector search engine cấp độ production viết bằng Rust, tối ưu hoá cho tốc độ và khả năng lọc dữ liệu phức tạp.
- **Tính năng nổi bật**:
  - Bộ lọc Payload cực mạnh: Kết hợp vừa tìm vector gần nhất vừa lọc chính xác theo metadata (ngày tháng, số tiền, danh mục).
  - Hỗ trợ Quantization (Scalar & Product Quantization) giúp giảm 70% dung lượng RAM cần dùng.
  - Khả năng scale ngang (clustering) sẵn sàng cho doanh nghiệp lớn.
- **Ứng dụng Finance / Automation**:
  - Hệ thống cảnh báo gian lận tài chính: Tìm kiếm mẫu giao dịch tương đồng kết hợp lọc theo khung giờ, mã quốc gia và số tiền giao dịch.
- **Lưu ý**: Cần cấu hình index và hardware phù hợp để đạt hiệu suất tối đa.

---

### 15. [Graphiti](https://github.com/getzep/graphiti)
- **Mô tả cốt lõi**: Đồ thị tri thức theo thời gian (Temporal Knowledge Graph) được phát triển bởi Zep dành cho bộ nhớ Agent.
- **Tính năng nổi bật**:
  - Không chỉ lưu quan hệ $A \to B$, mà còn lưu rõ quan hệ đó diễn ra **ở thời điểm nào** và **kéo dài bao lâu**.
  - Tự động phát hiện khi nào dữ liệu bị thay đổi để cập nhật trạng thái (ví dụ: "Ông A là CEO từ năm 2020 đến 2023, từ 2024 đổi sang Ông B").
- **Ứng dụng Finance / Automation**:
  - Theo dõi lịch sử sở hữu chéo giữa các công ty con, biến động cổ đông lớn và lịch sử trả cổ tức qua nhiều quý.
- **Lưu ý**: Là dự án đang phát triển nhanh (Rising); cần kiểm tra độ ổn định schema trước khi đưa vào sản xuất.

---

<a name="phan-b"></a>
# PHẦN B. LLM GATEWAYS, LOCAL MODELS & INFERENCE (16 – 30)

Nhóm công cụ quản lý hạ tầng mô hình ngôn ngữ: Gateway điều hướng API, quản lý chi phí, máy chủ suy luận (inference server) cục bộ và ứng dụng chạy model offline.

---

### 16. [LiteLLM](https://github.com/BerriAI/litellm)
- **Mô tả cốt lõi**: Proxy và thư viện Python chuẩn hoá hơn 100+ nhà cung cấp LLM (OpenAI, Anthropic, Gemini, Groq, vLLM, Ollama) về một chuẩn duy nhất của OpenAI.
- **Tính năng nổi bật**:
  - Tự động Load balancing và Fallback: Khi OpenAI bị lỗi 500 hoặc chạm Rate Limit, tự động chuyển ngay sang Anthropic hoặc Azure.
  - Quản lý Budget và Cost Tracking chi tiết đến từng API Key / User / Team.
  - Caching kết quả qua Redis giúp tiết kiệm chi phí gọi lại câu hỏi cũ.
- **Ứng dụng Finance / Automation**:
  - Làm "Tổng đài API AI" trung tâm cho toàn bộ doanh nghiệp tài chính, cấp hạn ngạch chi tiêu cho từng phòng ban và đảm bảo hệ thống không bao giờ sập do lỗi nhà cung cấp.
- **Lưu ý**: Cần bảo vệ an toàn cho LiteLLM Proxy vì đây là nơi tập trung toàn bộ Master API Keys.

---

### 17. [Ollama](https://github.com/ollama/ollama)
- **Mô tả cốt lõi**: Công cụ chạy mô hình ngôn ngữ lớn (Llama 3, Qwen 2.5, DeepSeek, Mistral) cục bộ trên máy tính đơn giản nhất hiện nay.
- **Tính năng nổi bật**:
  - Đóng gói toàn bộ model, weights và prompt template vào file Modelfile tương tự Dockerfile.
  - Cung cấp sẵn REST API tương thích OpenAI, tự động tối ưu GPU (NVIDIA CUDA, Apple Metal).
  - Tải và chạy model chỉ bằng một câu lệnh: `ollama run qwen2.5-coder`.
- **Ứng dụng Finance / Automation**:
  - Xử lý các tài liệu mật, hợp đồng mua bán doanh nghiệp và sao kê ngân hàng 100% offline tại mạng nội bộ không có Internet.
- **Lưu ý**: Tốc độ suy luận phụ thuộc hoàn toàn vào cấu hình phần cứng (VRAM GPU).

---

### 18. [llama.cpp](https://github.com/ggml-org/llama.cpp)
- **Mô tả cốt lõi**: Nền tảng suy luận LLM bằng C/C++ thuần túy do Georgi Gerganov khởi xướng, là "trái tim" của hầu hết các công cụ chạy local LLM hiện nay.
- **Tính năng nổi bật**:
  - Chạy mô hình trên CPU thông thường và GPU với độ trễ thấp nhất có thể.
  - Hỗ trợ định dạng lượng hoá GGUF (2-bit, 3-bit, 4-bit, 8-bit, 16-bit) giúp chạy model lớn trên máy ít RAM.
  - Tối ưu cho chip Apple Silicon (ARM NEON) và vi xử lý x86 AVX2/AVX-512.
- **Ứng dụng Finance / Automation**:
  - Nhúng trực tiếp suy luận AI vào các phần mềm kế toán desktop hoặc thiết bị máy chủ biên (edge server).
- **Lưu ý**: Cần biên dịch và hiểu rõ các cờ lệnh (flags) phần cứng để đạt hiệu năng tối ưu.

---

### 19. [vLLM](https://github.com/vllm-project/vllm)
- **Mô tả cốt lõi**: Thư viện phục vụ (serving) LLM hiệu năng cao dành cho trung tâm dữ liệu và môi trường production.
- **Tính năng nổi bật**:
  - Thuật toán **PagedAttention** giúp quản lý bộ nhớ KV Cache như bộ nhớ ảo trong hệ điều hành, giảm lãng phí VRAM gần như về 0.
  - Tốc độ thông lượng (throughput) phục vụ đồng thời cao hơn 10 - 20x so với Hugging Face Transformers.
  - Hỗ trợ Continuous batching, Tensor Parallelism và Chunked Prefill.
- **Ứng dụng Finance / Automation**:
  - Phục vụ API suy luận tập trung cho hàng trăm nhân viên phân tích tài chính gửi yêu cầu trích xuất dữ liệu đồng thời.
- **Lưu ý**: Đòi hỏi GPU máy chủ chuyên dụng (NVIDIA A100, H100, RTX 3090/4090).

---

### 20. [SGLang](https://github.com/sgl-project/sglang)
- **Mô tả cốt lõi**: Framework tăng tốc suy luận và sinh dữ liệu có cấu trúc (Structured Generation) cho LLM.
- **Tính năng nổi bật**:
  - Cơ chế RadixAttention: Tái sử dụng KV Cache từ các prompt có tiền tố giống nhau (multi-turn RAG, agent tool call).
  - Ép model sinh dữ liệu chuẩn xác 100% theo schema JSON/Regex với tốc độ cực nhanh.
  - Tối ưu hóa mạnh mẽ cho các tác vụ nhiều lượt (multi-turn reasoning) như DeepSeek-R1.
- **Ứng dụng Finance / Automation**:
  - Bắt buộc LLM trích xuất thông tin hoá đơn ra đúng định dạng JSON mà không bao giờ bị lỗi cú pháp ngoặc nhọn hay thừa text giải thích.
- **Lưu ý**: Cần làm quen với cú pháp lập trình frontend DSL nếu muốn tối ưu sâu luồng gọi model.

---

### 21. [Open WebUI](https://github.com/open-webui/open-webui)
- **Mô tả cốt lõi**: Giao diện người dùng web tự lưu trữ (self-hosted) đẹp mắt và giàu tính năng nhất cho Ollama và các OpenAI-compatible APIs.
- **Tính năng nổi bật**:
  - Trải nghiệm tương tự ChatGPT: Quản lý cuộc trò chuyện, upload file RAG, xuất chat.
  - Hỗ trợ Role-Based Access Control (RBAC), quản lý người dùng, phân quyền truy cập model.
  - Tích hợp Web Search (SearXNG, Google), Image Generation, Code execution và Custom Pipelines.
- **Ứng dụng Finance / Automation**:
  - Triển khai cổng ChatGPT nội bộ (Internal Enterprise AI Portal) cho công ty chứng khoán/ngân hàng dùng cả model cloud lẫn model local.
- **Lưu ý**: Cần cấu hình HTTPS và bảo mật tài khoản admin cẩn thận khi mở ra ngoài Internet.

---

### 22. [LocalAI](https://github.com/mudler/LocalAI)
- **Mô tả cốt lõi**: Giải pháp thay thế hoàn toàn OpenAI API chạy offline, không yêu cầu GPU cao cấp (hỗ trợ cả CPU thông thường).
- **Tính năng nổi bật**:
  - Hỗ trợ đa phương tiện: Text generation, Audio transcription (Whisper), Image generation (Stable Diffusion), Text-to-Speech.
  - Tương thích 100% các endpoint của OpenAI (`/v1/chat/completions`, `/v1/audio/transcriptions`,...).
- **Ứng dụng Finance / Automation**:
  - Dùng làm mock server hoặc server AI offline cho các ứng dụng backend tài chính đang viết theo chuẩn SDK OpenAI.
- **Lưu ý**: Tốc độ trên CPU sẽ chậm hơn đáng kể so với GPU.

---

### 23. [Jan](https://github.com/janhq/jan)
- **Mô tả cốt lõi**: Ứng dụng Desktop mã nguồn mở (thay thế ChatGPT app) chạy 100% ngoại tuyến trên Windows, Mac, Linux.
- **Tính năng nổi bật**:
  - Tải và cài đặt các model nguồn mở (DeepSeek, Llama, Mistral) chỉ bằng 1 cú nhấp chuột.
  - Tự động nhận diện cấu hình phần cứng để chọn phiên bản model phù hợp.
  - Cung cấp sẵn một Local API Server ngay trên máy tính cá nhân.
- **Ứng dụng Finance / Automation**:
  - Cài đặt cho các chuyên viên phân tích tài chính sử dụng trực tiếp trên máy trạm cá nhân để tóm tắt các biên bản họp kín.
- **Lưu ý**: Tiêu tốn RAM và dung lượng ổ đĩa của máy tính cá nhân.

---

### 24. [GPT4All](https://github.com/nomic-ai/gpt4all)
- **Mô tả cốt lõi**: Hệ sinh thái chatbot và thư viện mã nguồn mở của Nomic AI, hướng tới việc đưa AI đến mọi máy tính gia đình và văn phòng.
- **Tính năng nổi bật**:
  - Tính năng "LocalDocs": Cho phép chat trực tiếp với thư mục tài liệu (PDF, Word, TXT) trên máy mà không rò rỉ dữ liệu ra ngoài.
  - Tối ưu sâu cho CPU thông thường, không bắt buộc phải có card đồ hoạ rời.
- **Ứng dụng Finance / Automation**:
  - Tra cứu offline thư mục hồ sơ kiểm toán và sổ cái nội bộ trên laptop cá nhân.
- **Lưu ý**: Khả năng mở rộng cho API server nhiều người dùng thấp hơn so với vLLM hay LiteLLM.

---

### 25. [AnythingLLM](https://github.com/Mintplex-Labs/anything-llm)
- **Mô tả cốt lõi**: Nền tảng ứng dụng AI doanh nghiệp all-in-one: Chat, RAG, Agent, quản lý Workspace và phân quyền người dùng.
- **Tính năng nổi bật**:
  - Cơ chế Workspaces: Phân chia tài liệu theo từng phòng ban (Kế toán, Pháp chế, Nhân sự) riêng biệt.
  - Hỗ trợ chọn linh hoạt mọi mô hình LLM, Vector DB và Embedding Model.
  - Hỗ trợ tính năng Web Scraping và Agentic Tools trực tiếp trong chat.
- **Ứng dụng Finance / Automation**:
  - Xây dựng hệ thống tri thức tập trung cho phòng Kế toán - Tài chính: Tự động phân quyền ai được đọc báo cáo lương, ai được đọc báo cáo doanh thu.
- **Lưu ý**: Cần định cấu hình backup cơ sở dữ liệu định kỳ.

---

### 26. [llamafile](https://github.com/Mozilla-Ocho/llamafile)
- **Mô tả cốt lõi**: Dự án của Mozilla đóng gói LLM và toàn bộ runtime (llama.cpp) vào **duy nhất một file thực thi đa nền tảng** (.exe / binary).
- **Tính năng nổi bật**:
  - Nguyên lý Cosmopolitan Libc: Một file duy nhất chạy được trên Windows, macOS, Linux, FreeBSD.
  - Không cần cài Python, không cần cài Docker, chỉ cần tải về và nhấp đúp là có ngay API server.
- **Ứng dụng Finance / Automation**:
  - Đóng gói AI vào các USB bàn giao cho kiểm toán viên đi công tác tại các vùng không có mạng Internet.
- **Lưu ý**: File thực thi có dung lượng lớn (từ 4GB đến 8GB do chứa sẵn trọng số model).

---

### 27. [MLX](https://github.com/ml-explore/mlx)
- **Mô tả cốt lõi**: Framework machine learning mã nguồn mở do chính nhóm nghiên cứu của Apple phát triển, tối ưu riêng cho Apple Silicon (M1/M2/M3/M4).
- **Tính năng nổi bật**:
  - Kiến trúc Unified Memory: CPU và GPU dùng chung bộ nhớ RAM, cho phép Mac Studio/MacBook chạy các model khổng lồ (70B, 120B) với giá rẻ hơn nhiều so với mua card đồ hoạ chuyên dụng.
  - Tốc độ sinh token cực nhanh trên chip Apple M-series.
- **Ứng dụng Finance / Automation**:
  - Chạy các pipeline phân tích định lượng và mô hình xử lý ngôn ngữ tài chính trực tiếp trên MacBook của chuyên gia tài chính.
- **Lưu ý**: Chỉ hoạt động trên phần cứng của Apple (macOS).

---

### 28. [ExLlamaV2](https://github.com/turboderp-org/exllamav2)
- **Mô tả cốt lõi**: Thư viện suy luận LLM tối ưu hoá cực đại cho card đồ hoạ NVIDIA tiêu dùng (RTX 3060, 3090, 4090).
- **Tính năng nổi bật**:
  - Định dạng lượng hoá EXL2: Cho phép chọn số bit lẻ (ví dụ: 3.2 bit, 4.5 bit) để nhồi vừa khít mô hình vào VRAM có sẵn.
  - Tốc độ xử lý prompt (context processing) và sinh từ nhanh hàng đầu hiện nay trên GPU NVIDIA.
- **Ứng dụng Finance / Automation**:
  - Tối ưu hóa chi phí phần cứng cho các startup tài chính: Chạy model 70B trên 2 card RTX 3090 cũ thay vì phải thuê máy chủ đắt tiền.
- **Lưu ý**: Cài đặt phức tạp, đòi hỏi hiểu biết về CUDA và chỉ hỗ trợ GPU NVIDIA.

---

### 29. [KoboldCpp](https://github.com/LostRuins/koboldcpp)
- **Mô tả cốt lõi**: Trình chạy mô hình AI đóng gói tất cả trong một file đơn giản, tích hợp sẵn web UI và API tương thích KoboldAI/OpenAI.
- **Tính năng nổi bật**:
  - Hỗ trợ cả text model và multimodal (vision models: đọc hiểu hình ảnh, biểu đồ).
  - Tự động chia tải một phần model lên GPU, phần còn lại chạy trên CPU RAM nếu thiếu VRAM.
- **Ứng dụng Finance / Automation**:
  - Chạy mô hình Vision cục bộ để nhận diện các biểu đồ chứng khoán và bảng biểu scan một cách nhanh gọn.
- **Lưu ý**: Giao diện hướng về trải nghiệm viết văn/nhập vai nhiều hơn là giao diện doanh nghiệp.

---

### 30. [TensorRT-LLM](https://github.com/NVIDIA/TensorRT-LLM)
- **Mô tả cốt lõi**: Thư viện chính thức của NVIDIA tối ưu hoá hiệu năng suy luận LLM trên phần cứng NVIDIA Tensor Core.
- **Tính năng nổi bật**:
  - Tối ưu hoá kernel tính toán ở mức độ sâu nhất, hỗ trợ định dạng FP8 trên kiến trúc Ada Lovelace và Hopper.
  - Đạt thông lượng cao nhất và độ trễ thấp nhất có thể đạt được trên phần cứng NVIDIA.
  - Tích hợp sâu với Triton Inference Server.
- **Ứng dụng Finance / Automation**:
  - Hạ tầng xử lý lệnh giao dịch thuật toán AI và phân tích tin tức tài chính tần suất cao (HFT) tại các quỹ đầu tư lớn.
- **Lưu ý**: Quy trình biên dịch model thành TensorRT engine tốn nhiều thời gian và đòi hỏi kỹ năng DevOps/MLOps chuyên sâu.

---

<a name="phan-c"></a>
# PHẦN C. AGENT FRAMEWORKS, ORCHESTRATION & SKILLS (31 – 50)

Nhóm công cụ điều phối (orchestration), xây dựng Agent đa vai trò (Multi-agent), phân rã tác vụ và tích hợp kỹ năng thực thi.

---

### 31. [LangChain](https://github.com/langchain-ai/langchain)
- **Mô tả cốt lõi**: Hệ sinh thái framework phổ biến nhất thế giới để xây dựng ứng dụng với LLM thông qua các khối module ghép nối (Chains, Prompts, Tools, Agents).
- **Tính năng nổi bật**:
  - Kho tích hợp khổng lồ nhất thị trường: Hàng trăm vector store, nhà cung cấp model và công cụ bên thứ ba.
  - Hệ sinh thái mở rộng phong phú: LangGraph, LangSmith, LangServe.
- **Ứng dụng Finance / Automation**:
  - Làm cầu nối ban đầu để xây dựng các script lấy tin tức, tóm tắt và gửi email cảnh báo thị trường.
- **Lưu ý**: Các tầng trừu tượng hoá (abstraction) quá sâu đôi khi gây khó khăn cho việc debug khi có lỗi phát sinh.

---

### 32. [LangGraph](https://github.com/langchain-ai/langgraph)
- **Mô tả cốt lõi**: Framework điều phối Agent dựa trên đồ thị trạng thái (State Graph), kiểm soát chặt chẽ luồng rẽ nhánh, vòng lặp và can thiệp của con người (Human-in-the-loop).
- **Tính năng nổi bật**:
  - Quản lý trạng thái bền vững (State Persistence & Checkpointing): Có thể tạm dừng workflow, đợi người dùng phê duyệt rồi tiếp tục chạy.
  - Hỗ trợ "Time Travel": Cho phép quay ngược lại bước trước trong quá trình suy luận để thử lại phương án khác.
  - Kiến trúc phân nhánh và chu trình (cycles) rõ ràng, khắc phục nhược điểm "mất kiểm soát" của agent tự do.
- **Ứng dụng Finance / Automation**:
  - Cực kỳ lý tưởng cho quy trình phê duyệt thanh toán, đối soát sổ sách kế toán: Agent quét hóa đơn $\to$ đối chiếu $\to$ dừng lại xin chữ ký duyệt của Kế toán trưởng $\to$ đẩy lên ERP.
- **Lưu ý**: Đòi hỏi tư duy thiết kế đồ thị trạng thái (Nodes & Edges) chặt chẽ.

---

### 33. [CrewAI](https://github.com/crewAIInc/crewAI)
- **Mô tả cốt lõi**: Framework xây dựng hệ thống đa tác tử (Multi-Agent System) dựa trên tư duy phân vai trò (Role-playing), mục tiêu (Goals) và quy trình làm việc nhóm.
- **Tính năng nổi bật**:
  - Thiết lập Agent dễ hiểu: Định nghĩa `Role`, `Goal`, `Backstory` cho từng thành viên trong nhóm.
  - Phân công nhiệm vụ (Tasks) theo dạng tuần tự (Sequential) hoặc phân cấp (Hierarchical - có Manager điều phối).
  - Hỗ trợ cơ chế trao đổi, phản biện và uỷ quyền công việc giữa các agents.
- **Ứng dụng Finance / Automation**:
  - Mô phỏng một phòng phân tích đầu tư: Agent 1 (Chuyên viên cào dữ liệu) $\to$ Agent 2 (Chuyên viên định giá chiết khấu DCF) $\to$ Agent 3 (Trưởng phòng thẩm định rủi ro) $\to$ Viết báo cáo hoàn chỉnh.
- **Lưu ý**: Cần giám sát kỹ để tránh các agent trao đổi qua lại vô tận làm tăng chi phí token.

---

### 34. [Microsoft AutoGen](https://github.com/microsoft/autogen)
- **Mô tả cốt lõi**: Framework nghiên cứu và phát triển multi-agent hàng đầu của Microsoft, cho phép các agent hội thoại với nhau để giải quyết các bài toán phức tạp.
- **Tính năng nổi bật**:
  - Hỗ trợ các mẫu hội thoại phong phú: Dynamic Group Chat, Nested Chats, Sequential Chats.
  - Khả năng tự viết code và chạy code trong môi trường sandbox an toàn (Docker/Jupyter) để tự sửa lỗi.
  - Phiên bản AutoGen 0.4+ tái cấu trúc theo mô hình Event-driven và Asynchronous.
- **Ứng dụng Finance / Automation**:
  - Tự động phân tích dữ liệu giao dịch: Agent tự viết script Python truy vấn cơ sở dữ liệu, chạy thử, nếu báo lỗi thì tự sửa code cho đến khi ra biểu đồ đúng.
- **Lưu ý**: Cần bắt buộc chạy trong sandbox để tránh agent thực thi các lệnh xoá dữ liệu nguy hiểm.

---

### 35. [OpenAI Agents SDK](https://github.com/openai/openai-agents-python)
- **Mô tả cốt lõi**: SDK chính thức của OpenAI (kế thừa từ dự án Swarm) cung cấp giải pháp nhẹ, tinh gọn để xây dựng đa tác tử và cơ chế bàn giao việc (handoffs).
- **Tính năng nổi bật**:
  - Triết lý tối giản: Dễ hiểu, dễ bảo trì, không có các tầng trừu tượng quá mức.
  - Cơ chế Handoff: Một agent có thể chuyển quyền xử lý cho một agent chuyên trách khác mượt mà như chuyển cuộc gọi nội bộ.
  - Tích hợp sẵn tracing và kiểm soát context.
- **Ứng dụng Finance / Automation**:
  - Tổng đài trợ lý tài chính: Bot tiếp tân nhận câu hỏi $\to$ chuyển cho Bot tra cứu tỷ giá nếu hỏi ngoại tệ, hoặc chuyển cho Bot sao kê nếu hỏi số dư.
- **Lưu ý**: Phụ thuộc sâu vào hệ sinh thái và API của OpenAI.

---

### 36. [Google ADK (Agent Development Kit)](https://github.com/google/adk-python)
- **Mô tả cốt lõi**: Bộ công cụ phát triển Agent theo định hướng code-first của Google, kết nối sâu với Gemini và Google Cloud.
- **Tính năng nổi bật**:
  - Tận dụng thế mạnh cửa sổ ngữ cảnh khổng lồ (1M - 2M tokens) và khả năng đa phương tiện (Multimodal) của họ Gemini.
  - Tích hợp sẵn cơ chế gọi hàm (Function Calling) và Grounding với Google Search.
- **Ứng dụng Finance / Automation**:
  - Phân tích báo cáo tài chính dày 500 trang kèm video họp đại hội đồng cổ đông kéo dài 3 tiếng trong một prompt duy nhất.
- **Lưu ý**: Tối ưu nhất khi sử dụng trên nền tảng Google Cloud / Vertex AI.

---

### 37. [LlamaIndex Workflows](https://github.com/run-llama/llama_index)
- **Mô tả cốt lõi**: Hệ thống xây dựng quy trình làm việc theo hướng sự kiện (Event-driven Workflows) được tích hợp trong LlamaIndex.
- **Tính năng nổi bật**:
  - Xử lý các luồng dữ liệu bất đồng bộ không tuần tự dựa trên việc phát và bắt các Event.
  - Khả năng type-checking chặt chẽ bằng Python type hints, giúp code dễ bảo trì và kiểm thử đơn vị (Unit Test).
  - Thay thế trực quan và mềm dẻo hơn cho các DAG tĩnh truyền thống.
- **Ứng dụng Finance / Automation**:
  - Xử lý dòng chứng từ đầu vào theo thời gian thực: Khi có sự kiện hoá đơn mới $\to$ kích hoạt song song trích xuất OCR, kiểm tra mã số thuế và đối chiếu số dư tài khoản.
- **Lưu ý**: Cần làm quen với mô hình lập trình event-driven.

---

### 38. [PydanticAI](https://github.com/pydantic/pydantic-ai)
- **Mô tả cốt lõi**: Framework xây dựng AI Agent chuẩn công nghiệp từ đội ngũ sáng lập Pydantic (thư viện validation chuẩn của Python).
- **Tính năng nổi bật**:
  - Type-safe 100%: Dữ liệu đầu vào, đầu ra và tham số công cụ đều được kiểm soát chặt chẽ bởi Pydantic schema.
  - Thiết kế hướng đến khả năng kiểm thử (Test-driven development): Dễ dàng viết Unit test và Mocking các phản hồi của model.
  - Cơ chế Dependency Injection thanh lịch, truyền cấu hình DB và dịch vụ vào Agent dễ dàng.
- **Ứng dụng Finance / Automation**:
  - Bắt buộc phải dùng khi xây dựng các nghiệp vụ tài chính cốt lõi đòi hỏi tính chính xác tuyệt đối về kiểu dữ liệu (số thực, ngày tháng, mã tiền tệ ISO).
- **Lưu ý**: Đòi hỏi kỹ năng lập trình Python hiện đại (Type hints, Async).

---

### 39. [smolagents](https://github.com/huggingface/smolagents)
- **Mô tả cốt lõi**: Thư viện Agent siêu gọn nhẹ của Hugging Face, đặt trọng tâm vào việc Agent viết code trực tiếp bằng Python để gọi công cụ (Code Agents).
- **Tính năng nổi bật**:
  - Triết lý CodeAgent: Thay vì sinh JSON cồng kềnh để gọi tool, Agent viết một đoạn script Python ngắn $\to$ giảm số lượng token và xử lý được logic phức tạp (vòng lặp, điều kiện).
  - Mã nguồn vỏn vẹn khoảng 1000 dòng code, cực kỳ dễ đọc hiểu và tuỳ biến.
  - Tương thích tự nhiên với Hub của Hugging Face.
- **Ứng dụng Finance / Automation**:
  - Xử lý tính toán lãi suất kép, lịch trả nợ vay ngân hàng: Agent tự viết mã Python tính toán chính xác thay vì để LLM tự "đoán" kết quả số học.
- **Lưu ý**: Cần kích hoạt môi trường cách ly (sandbox) khi cho phép chạy code Python tự động.

---

### 40. [Agno](https://github.com/agno-agi/agno)
- **Mô tả cốt lõi**: Nền tảng xây dựng hệ thống đa tác tử đa phương tiện (trước đây là **PhiData**), chú trọng tốc độ và bộ nhớ.
- **Tính năng nổi bật**:
  - Tốc độ khởi tạo cực nhanh, độ trễ overhead nhỏ hơn nhiều so với LangChain.
  - Tích hợp sẵn bộ nhớ người dùng, vector database và lưu trữ tri thức ngay trong một object Agent duy nhất.
  - Hỗ trợ giao diện UI sẵn sàng để tương tác và theo dõi Agent.
- **Ứng dụng Finance / Automation**:
  - Xây dựng trợ lý ảo giao dịch chứng khoán hỗ trợ phân tích đồ thị kỹ thuật (hình ảnh) kết hợp đọc tin tức vĩ mô.
- **Lưu ý**: Đang trong giai đoạn phát triển nhanh, một số API có thể thay đổi giữa các phiên bản.

---

### 41. [CAMEL](https://github.com/camel-ai/camel)
- **Mô tả cốt lõi**: Dự án tiên phong mở đầu cho hướng nghiên cứu "Communicative Agents for 'Mind' Exploration" (giao tiếp giữa các Agent).
- **Tính năng nổi bật**:
  - Cơ chế Inception Prompting: Thiết lập hai agent tự đối thoại và hợp tác để hoàn thành mục tiêu mà không cần con người mớm lời liên tục.
  - Thư viện dồi dào về các kịch bản mô phỏng xã hội, kinh tế và giải quyết bài toán phức tạp.
- **Ứng dụng Finance / Automation**:
  - Mô phỏng kịch bản đàm phán hợp đồng hoặc thử nghiệm phản ứng của thị trường khi công ty điều chỉnh giá bán sản phẩm.
- **Lưu ý**: Thiên về nghiên cứu học thuật và mô phỏng hơn là xây dựng ứng dụng CRUD sản xuất thực tế.

---

### 42. [OWL](https://github.com/camel-ai/owl)
- **Mô tả cốt lõi**: Framework tự động hoá tác vụ thực tế trong môi trường số dựa trên kiến trúc Multi-Agent của CAMEL.
- **Tính năng nổi bật**:
  - Tương tác với môi trường hệ điều hành: Thao tác web, điều khiển ứng dụng văn phòng, xử lý tài liệu.
  - Phân rã mục tiêu lớn thành chuỗi các thao tác vi mô trên máy tính.
- **Ứng dụng Finance / Automation**:
  - Tự động mở trình duyệt nộp thuế điện tử, điền biểu mẫu báo cáo và tải giấy nộp tiền về lưu trữ.
- **Lưu ý**: Cần giám sát thao tác để tránh việc click nhầm vào các nút xác nhận giao dịch tài chính quan trọng.

---

### 43. [MetaGPT](https://github.com/FoundationAgents/MetaGPT)
- **Mô tả cốt lõi**: Framework đa tác tử mô phỏng một công ty phần mềm hoàn chỉnh, đưa quy trình SOPs (Standard Operating Procedures) vào AI.
- **Tính năng nổi bật**:
  - Phân vai chuẩn mực: Product Manager (viết PRD), Architect (thiết kế hệ thống), Project Manager, Engineer, QA.
  - Các agent giao tiếp qua tài liệu chuẩn hoá thay vì chat tự do $\to$ giảm thiểu đáng kể hiện tượng "nhiễu thông tin".
- **Ứng dụng Finance / Automation**:
  - Tự động thiết kế và tạo khung code cho các module báo cáo kế toán mới từ bản yêu cầu nghiệp vụ sơ bộ.
- **Lưu ý**: Tiêu hao lượng token tương đối lớn để hoàn thành một vòng đời phần mềm hoàn chỉnh.

---

### 44. [Dify](https://github.com/langgenius/dify)
- **Mô tả cốt lõi**: Nền tảng phát triển ứng dụng LLM trực quan (Visual LLM App Development Platform) hàng đầu hiện nay, kết hợp Backend-as-a-Service và LLMOps.
- **Tính năng nổi bật**:
  - Thiết kế quy trình Agent và RAG dạng kéo thả (Visual Workflow) cực kỳ trực quan và mạnh mẽ.
  - Quản lý kho tài liệu RAG thông minh với nhiều giải pháp phân đoạn văn bản và hybrid search.
  - Xuất bản ứng dụng thành Web App cho người dùng cuối hoặc cung cấp REST API chỉ trong vài phút.
- **Ứng dụng Finance / Automation**:
  - Lựa chọn số 1 cho các doanh nghiệp tài chính muốn trao quyền cho nhân viên phi kỹ thuật (kế toán, chuyên viên tín dụng) tự tạo các chatbot tra cứu quy định nội bộ.
- **Lưu ý**: Cần máy chủ cấu hình tốt (tối thiểu 8GB - 16GB RAM) để tự triển khai bản Docker Compose hoàn chỉnh.

---

### 45. [Flowise](https://github.com/FlowiseAI/Flowise)
- **Mô tả cốt lõi**: Công cụ mã nguồn mở dạng kéo thả UI dựa trên Node.js để xây dựng các luồng LangChain và tác tử AI.
- **Tính năng nổi bật**:
  - Trực quan hoá toàn bộ các thành phần của LangChain: LLM, Embeddings, Memory, Tools, Vector Stores.
  - Hỗ trợ tạo Custom Tool dễ dàng bằng JavaScript / TypeScript.
  - Nhúng giao diện chat widget vào trang web chỉ với một đoạn script ngắn.
- **Ứng dụng Finance / Automation**:
  - Nhanh chóng thử nghiệm và demo các ý tưởng chatbot tra cứu tỷ giá, tính lãi suất trên website nội bộ ngân hàng.
- **Lưu ý**: Với các luồng logic rẽ nhánh quá phức tạp thì giao diện kéo thả có thể trở nên rối rắm.

---

### 46. [n8n](https://github.com/n8n-io/n8n)
- **Mô tả cốt lõi**: Nền tảng tự động hoá quy trình làm việc (Workflow Automation) mã nguồn mở hàng đầu, phiên bản tự lưu trữ tương tự Zapier nhưng mạnh mẽ hơn nhiều lần.
- **Tính năng nổi bật**:
  - Hơn 400+ tích hợp sẵn có với các ứng dụng doanh nghiệp: Google Sheets, Slack, PostgreSQL, Hubspot, Telegram,...
  - Hỗ trợ node "AI Agent" và "LangChain nodes" cho phép nhúng trực tiếp tư duy AI vào quy trình API truyền thống.
  - Tự host hoàn toàn miễn phí, kiểm soát 100% dữ liệu nhạy cảm.
- **Ứng dụng Finance / Automation**:
  - Tự động hoá xử lý công nợ: Lắng nghe email có đính kèm hoá đơn $\to$ gọi AI bóc tách số liệu $\to$ ghi vào bảng Google Sheets $\to$ gửi thông báo nhắc nợ qua Telegram/Zalo.
- **Lưu ý**: Cần theo dõi tài nguyên bộ nhớ khi xử lý các workflow chạy file đính kèm dung lượng lớn.

---

### 47. [Anthropic Skills](https://github.com/anthropics/skills)
- **Mô tả cốt lõi**: Bộ hướng dẫn và chuẩn mực kỹ thuật từ Anthropic nhằm định nghĩa các "kỹ năng" tái sử dụng được cho Agent.
- **Tính năng nổi bật**:
  - Đưa ra mẫu thiết kế prompt và định nghĩa công cụ chuẩn mực cho các mô hình Claude 3.5 Sonnet / Opus.
  - Hướng dẫn cấu trúc hoá cách giải quyết vấn đề từ lập kế hoạch đến thực thi.
- **Ứng dụng Finance / Automation**:
  - Áp dụng các mẫu chuẩn để xây dựng kỹ năng "Phân tích bảng lưu chuyển tiền tệ" chuẩn mực cho agent.
- **Lưu ý**: Đòi hỏi người lập trình nghiên cứu kỹ để chuyển hoá thành code tương thích trong hệ thống của mình.

---

### 48. [Superpowers](https://github.com/obra/superpowers)
- **Mô tả cốt lõi**: Bộ khung kỹ năng và quy trình phát triển phần mềm có cấu trúc dành riêng cho các coding agent (như Claude Code / Cline).
- **Tính năng nổi bật**:
  - Bắt buộc Agent phải tuân thủ kỷ luật: Brainstorming $\to$ Lập kế hoạch chi tiết $\to$ Viết Test trước (TDD) $\to$ Thực thi $\to$ Review code.
  - Chống lại thói quen "tự tiện sửa code lung tung" của các mô hình AI.
- **Ứng dụng Finance / Automation**:
  - Đảm bảo các đoạn mã tính toán thuế thu nhập, trích khấu hao tài sản cố định được viết kèm đầy đủ bài kiểm tra tự động (Unit Test), không bao giờ tính sai số tiền.
- **Lưu ý**: Quy trình làm việc sẽ chậm hơn do đòi hỏi nhiều bước xác nhận trước khi gõ code.

---

### 49. [Awesome AI Agents](https://github.com/e2b-dev/awesome-ai-agents)
- **Mô tả cốt lõi**: Kho lưu trữ tuyển chọn (curated list) toàn diện nhất trên GitHub về tất cả các framework, công cụ, bài báo nghiên cứu về AI Agent được duy trì bởi E2B.
- **Tính năng nổi bật**:
  - Phân loại rõ ràng: Coding Agents, Gaming Agents, Operating System Agents, Research Agents.
  - Cập nhật liên tục những công cụ mới xuất hiện trên thị trường.
- **Ứng dụng Finance / Automation**:
  - Dùng làm kim chỉ nam để tra cứu công nghệ và giải pháp mới mỗi khi bắt đầu một dự án tự động hoá tài chính.
- **Lưu ý**: Là kho tài liệu tham khảo (README), không phải thư viện code thực thi.

---

### 50. [MCP Servers](https://github.com/modelcontextprotocol/servers)
- **Mô tả cốt lõi**: Kho các server mẫu chính thức triển khai chuẩn **Model Context Protocol (MCP)** do Anthropic khởi xướng, đang trở thành chuẩn kết nối chung toàn ngành.
- **Tính năng nổi bật**:
  - Chuẩn hoá cách Agent kết nối với dữ liệu: PostgreSQL, SQLite, Google Drive, Git, Slack, Puppeteer,...
  - Bảo mật an toàn: Phân quyền rõ ràng tài nguyên nào Agent được đọc, công cụ nào Agent được gọi.
- **Ứng dụng Finance / Automation**:
  - Cho phép Claude hoặc Agent nội bộ kết nối an toàn vào cơ sở dữ liệu kế toán PostgreSQL thông qua chuẩn MCP mà không sợ rò rỉ credential.
- **Lưu ý**: Cần cấu hình đúng file `mcp_config.json` và phân quyền người dùng cẩn trọng.

---

<a name="phan-d"></a>
# PHẦN D. CODING AGENTS, DEVELOPER TOOLS & CODEBASE UNDERSTANDING (51 – 70)

Nhóm công cụ lập trình tự động, trợ lý ảo trong IDE, hiểu sâu cấu trúc dự án (codebase awareness) và đảm bảo an toàn chất lượng mã nguồn.

---

### 51. [Aider](https://github.com/Aider-AI/aider)
- **Mô tả cốt lõi**: Trợ lý lập trình cặp (AI pair programmer) trên terminal được đánh giá cao nhất hiện nay, tích hợp sâu với Git.
- **Tính năng nổi bật**:
  - Cơ chế "Repo Map": Tự động tạo bản đồ toàn bộ dự án để LLM hiểu được các hàm và class liên quan mà không làm tràn context.
  - Tự động Commit Git: Mỗi khi chỉnh sửa code thành công, Aider tự tạo một commit Git với message mô tả rõ ràng.
  - Hỗ trợ chế độ đa mô hình: Dùng model mạnh (Claude 3.5 Sonnet / o1) để viết code, dùng model rẻ để làm kiến trúc.
- **Ứng dụng Finance / Automation**:
  - Xây dựng nhanh các script cào dữ liệu chứng khoán, tự động refactor các file tính toán báo cáo tài chính dài hàng nghìn dòng.
- **Lưu ý**: Cần làm quen với môi trường dòng lệnh (CLI).

---

### 52. [OpenHands](https://github.com/All-Hands-AI/OpenHands)
- **Mô tả cốt lõi**: Nền tảng kỹ sư phần mềm AI tự trị nguồn mở (trước đây là **OpenDevin**), đối trọng mã nguồn mở trực tiếp của Devin.
- **Tính năng nổi bật**:
  - Môi trường Sandbox hoàn chỉnh: Chạy trong Docker container với terminal riêng, trình duyệt web riêng và code editor riêng.
  - Khả năng tự cài thư viện, chạy thử nghiệm, đọc lỗi từ terminal và tự viết lại code cho đến khi chạy thông suốt.
- **Ứng dụng Finance / Automation**:
  - Giao toàn bộ việc xây dựng một dashboard tài chính bằng Streamlit từ file Excel đầu vào cho OpenHands tự thực hiện từ A đến Z.
- **Lưu ý**: Bắt buộc phải có Docker và cấu hình quyền hạn cẩn thận để tránh chiếm dụng tài nguyên máy.

---

### 53. [OpenCode](https://github.com/anomalyco/opencode)
- **Mô tả cốt lõi**: Trợ lý coding agent mã nguồn mở tập trung vào môi trường dòng lệnh với khả năng tự chủ cao.
- **Tính năng nổi bật**:
  - Quét mã nguồn nhanh chóng, phân tích ngữ cảnh dự án.
  - Hỗ trợ ra lệnh bằng ngôn ngữ tự nhiên để sửa lỗi và thêm chức năng mới trực tiếp trong terminal.
- **Ứng dụng Finance / Automation**:
  - Tự động hoá việc bảo trì và cập nhật các cronjob đồng bộ tỷ giá hối đoái trên server Linux.
- **Lưu ý**: Cần theo dõi các lệnh thực thi nhạy cảm trên máy chủ.

---

### 54. [Cline](https://github.com/cline/cline)
- **Mô tả cốt lõi**: Tiện ích mở rộng (Extension) hàng đầu trên VS Code biến editor thành một lập trình viên AI tự trị có khả năng can thiệp hệ thống.
- **Tính năng nổi bật**:
  - Khả năng thực thi lệnh terminal, tạo/sửa file và tương tác với trình duyệt để test web.
  - Cơ chế Human-in-the-loop: Bắt buộc hỏi ý kiến người dùng trước mỗi lần chạy lệnh terminal hoặc ghi đè file (trừ khi bật Auto-approve).
  - Tích hợp chuẩn giao thức MCP (Model Context Protocol).
- **Ứng dụng Finance / Automation**:
  - Phát triển ứng dụng tài chính trực tiếp trong VS Code: Cline tự tạo database, viết API FastAPI, viết giao diện React và mở trình duyệt bấm test thử nghiệm.
- **Lưu ý**: Chi phí token có thể tăng nhanh nếu để chế độ tự động chạy vòng lặp quá lâu.

---

### 55. [Roo Code](https://github.com/RooCodeInc/Roo-Code)
- **Mô tả cốt lõi**: Bản fork mạnh mẽ và giàu tính năng của Cline trên VS Code, bổ sung cơ chế đa chế độ (Custom Modes).
- **Tính năng nổi bật**:
  - Chế độ chuyên biệt (Modes): Code Mode, Architect Mode, Ask Mode và cho phép người dùng tự tạo Custom Mode riêng với system prompt riêng.
  - Kiểm soát ngân sách và token chặt chẽ hơn, hỗ trợ nhiều nhà cung cấp mô hình hơn.
- **Ứng dụng Finance / Automation**:
  - Tạo riêng một "Auditor Mode" trong VS Code: Chế độ này chỉ có quyền đọc code kế toán để kiểm tra bảo mật và phát hiện lỗi logic tính thuế, không được tự ý sửa code.
- **Lưu ý**: Cần tinh chỉnh cấu hình system prompt cho từng mode để đạt hiệu quả cao nhất.

---

### 56. [Continue](https://github.com/continuedev/continue)
- **Mô tả cốt lõi**: Trợ lý lập trình AI mã nguồn mở hàng đầu tích hợp bên trong VS Code và JetBrains (thay thế GitHub Copilot).
- **Tính năng nổi bật**:
  - Hoàn thành mã (Autocomplete) theo thời gian thực và chat hỏi đáp ngay cạnh màn hình soạn thảo.
  - Tự do kết nối với bất kỳ model nào: Dùng Ollama cục bộ hoàn toàn miễn phí hoặc kết nối Claude/OpenAI qua API.
  - Hỗ trợ context providers: `@codebase`, `@docs`, `@git` để đưa đúng ngữ cảnh vào câu hỏi.
- **Ứng dụng Finance / Automation**:
  - Viết code xử lý dữ liệu tài chính với tính riêng tư tuyệt đối: Code kế toán nội bộ không bao giờ bị gửi lên cloud nếu kết nối với Ollama local.
- **Lưu ý**: Tính năng autocomplete trên local model đòi hỏi máy có GPU đủ nhanh để không bị giật lag khi gõ phím.

---

### 57. [SWE-agent](https://github.com/SWE-agent/SWE-agent)
- **Mô tả cốt lõi**: Hệ thống tác tử giải quyết lỗi phần mềm do Đại học Princeton phát triển, biến LM thành kỹ sư giải quyết issue trên GitHub.
- **Tính năng nổi bật**:
  - Thiết kế giao diện ACI (Agent-Computer Interface) tối ưu riêng cho LLM thao tác với hệ thống tệp và trình duyệt code.
  - Tự động mở issue $\to$ tìm file bị lỗi $\to$ viết bản vá (patch) $\to$ chạy thử nghiệm $\to$ gửi Pull Request.
- **Ứng dụng Finance / Automation**:
  - Tự động sửa các lỗi tương thích thư viện hoặc lỗi cú pháp trong các kho code xử lý dữ liệu tài chính cũ.
- **Lưu ý**: Chủ yếu phục vụ nghiên cứu và giải quyết issue độc lập, không dùng cho việc chat hỗ trợ hàng ngày.

---

### 58. [SWE-bench](https://github.com/SWE-bench/SWE-bench)
- **Mô tả cốt lõi**: Bộ benchmark tiêu chuẩn vàng của ngành AI hiện nay để đánh giá năng lực giải quyết sự cố phần mềm thực tế của các mô hình LLM.
- **Tính năng nổi bật**:
  - Tuyển tập hàng ngàn issue có thật từ các dự án mã nguồn mở Python lớn (Django, SymPy, scikit-learn,...) kèm bài test kiểm tra.
  - Đánh giá khả năng viết code thật chứ không phải giải các bài tập trắc nghiệm lý thuyết.
- **Ứng dụng Finance / Automation**:
  - Dùng để tham chiếu và lựa chọn xem mô hình AI nào (Claude 3.5 Sonnet, o1, DeepSeek-V3) thực sự đủ năng lực code để đưa vào hệ thống của doanh nghiệp.
- **Lưu ý**: Là bộ dữ liệu kiểm thử (Evaluation benchmark), không phải công cụ lập trình.

---

### 59. [Mentat](https://github.com/AbanteAI/mentat)
- **Mô tả cốt lõi**: Trợ lý coding AI tương tác trực tiếp trên dòng lệnh, có khả năng điều phối sửa đổi trên nhiều file cùng lúc.
- **Tính năng nổi bật**:
  - Hiểu sâu ngữ cảnh dự án mà không cần cấu hình phức tạp.
  - Trực quan hoá các thay đổi (diff) trực tiếp trong terminal trước khi chấp nhận ghi đè.
- **Ứng dụng Finance / Automation**:
  - Nâng cấp đồng loạt các hàm tính toán tài chính trên hàng chục file script kế toán khi có luật thuế mới ban hành.
- **Lưu ý**: Dự án có nhịp độ phát triển chậm lại so với Aider và Cline gần đây.

---

### 60. [Plandex](https://github.com/plandex-ai/plandex)
- **Mô tả cốt lõi**: Coding agent mã nguồn mở trên terminal được thiết kế chuyên biệt cho các tác vụ lập trình quy mô lớn, phức tạp và trải dài nhiều module.
- **Tính năng nổi bật**:
  - Cơ chế Branching (nhánh) và Sandbox: Cho phép thử nghiệm các phương án kiến trúc khác nhau mà không làm hỏng thư mục làm việc chính.
  - Lập kế hoạch chi tiết từng bước trước khi bắt tay vào sửa code.
  - Quản lý context thông minh cho các dự án hàng chục ngàn dòng code.
- **Ứng dụng Finance / Automation**:
  - Viết lại toàn bộ kiến trúc (refactoring) của phân hệ kết nối cổng thanh toán ngân hàng từ kiến trúc monolith sang microservices.
- **Lưu ý**: Đòi hỏi quy trình làm việc theo kế hoạch chặt chẽ, không phù hợp cho việc fix nhanh 1-2 dòng code.

---

### 61. [gpt-pilot](https://github.com/Pythagora-io/gpt-pilot)
- **Mô tả cốt lõi**: Công cụ AI đồng hành phát triển phần mềm theo triết lý: AI viết 95% ứng dụng dưới sự giám sát từng bước của lập trình viên.
- **Tính năng nổi bật**:
  - Chia nhỏ dự án thành các bước cực nhỏ (micro-tasks): Thiết lập môi trường $\to$ tạo khung sườn $\to$ từng tính năng nhỏ.
  - Mỗi bước đều yêu cầu con người xác nhận hoặc test thử trước khi chuyển sang bước kế tiếp.
- **Ứng dụng Finance / Automation**:
  - Xây dựng từ đầu một ứng dụng Web nội bộ cho phòng Kế toán theo dõi hóa đơn đầu vào - đầu ra từ con số 0.
- **Lưu ý**: Đòi hỏi người dùng kiên nhẫn ngồi đồng hành và bấm xác nhận qua nhiều bước.

---

### 62. [Devika](https://github.com/stitionai/devika)
- **Mô tả cốt lõi**: Dự án nguồn mở mô phỏng kỹ sư phần mềm AI (tương tự Devin) có giao diện Web trực quan.
- **Tính năng nổi bật**:
  - Chia tách tư duy: Lập kế hoạch (Planning), Nghiên cứu ngữ cảnh (Researching), Viết code (Coding) và Kiểm thử (Testing).
  - Tích hợp sẵn trình duyệt để tự tìm kiếm tài liệu trên Google.
- **Ứng dụng Finance / Automation**:
  - Thử nghiệm tự động nghiên cứu API của một ngân hàng mới và viết code client kết nối.
- **Lưu ý**: Dự án mang tính chất thử nghiệm cộng đồng, tỷ lệ thành công trên các tác vụ khó chưa ổn định bằng Aider/Cline.

---

### 63. [Tabby](https://github.com/TabbyML/tabby)
- **Mô tả cốt lõi**: Trình phục vụ gợi ý mã nguồn tự lưu trữ (Self-hosted AI Coding Assistant) độc lập, giải pháp thay thế GitHub Copilot cho doanh nghiệp.
- **Tính năng nổi bật**:
  - Tự host hoàn toàn trên hạ tầng của công ty (Docker/Kubernetes), không một dòng code nào lọt ra ngoài.
  - Tối ưu hoá cho việc gợi ý code nhanh (low latency autocomplete) khi lập trình viên gõ phím trong VS Code / IntelliJ.
  - Hỗ trợ Fine-tuning trên chính kho mã nguồn riêng của doanh nghiệp.
- **Ứng dụng Finance / Automation**:
  - Cung cấp tính năng gõ code tự động cho đội ngũ IT ngân hàng/chứng khoán mà vẫn đáp ứng 100% quy định bảo mật thông tin khắt khe nhất.
- **Lưu ý**: Cần trang bị server có GPU để phục vụ gợi ý code tức thì cho nhiều lập trình viên cùng lúc.

---

### 64. [Sourcegraph Cody](https://github.com/sourcegraph/cody)
- **Mô tả cốt lõi**: Trợ lý coding AI sử dụng sức mạnh tìm kiếm đồ thị mã nguồn (Code Graph) khổng lồ của Sourcegraph để hiểu toàn bộ codebase doanh nghiệp.
- **Tính năng nổi bật**:
  - Hiểu sâu về ngữ cảnh dự án quy mô enterprise: Tìm đúng hàm, đúng định nghĩa class dù nó nằm ở repository khác trong công ty.
  - Hỗ trợ giải thích code, viết test và sửa lỗi với độ chính xác cao.
- **Ứng dụng Finance / Automation**:
  - Giúp các lập trình viên mới vào công ty nhanh chóng hiểu được hệ thống core banking hoặc luồng thanh toán phức tạp đã tồn tại 10 năm.
- **Lưu ý**: Phát huy sức mạnh tối đa khi kết hợp với máy chủ Sourcegraph Enterprise.

---

### 65. [Graphite](https://github.com/graphite-dev/graphite) *(CLI & Review Tooling)*
- **Mô tả cốt lõi**: Bộ công cụ quản lý quy trình phát triển theo phương pháp Stacked Pull Requests (chia nhỏ PR thành các tầng chồng lên nhau).
- **Tính năng nổi bật**:
  - Giúp lập trình viên tạo nhiều PR nhỏ liên tiếp mà không cần đợi PR trước được merge.
  - Tăng tốc độ review code của đội ngũ lên gấp 2-3 lần.
- **Ứng dụng Finance / Automation**:
  - Triển khai các tính năng tài chính nhạy cảm thành từng lát cắt nhỏ (ví dụ: Tạo bảng DB $\to$ Tạo hàm tính toán $\to$ Tạo API) để kiểm toán code dễ dàng.
- **Lưu ý**: Đội ngũ cần học cách tư duy theo mô hình stacked diffs thay vì nhánh Git truyền thống.

---

### 66. [Graphite](https://github.com/graphite-dev/graphite) *(Mục cấu hình workflow)*
- **Mô tả cốt lõi**: Hệ thống điều phối review và merge code tự động cho các nhóm phát triển phần mềm hiện đại.
- **Tính năng nổi bật**:
  - Merge queue tự động: Đảm bảo code trên nhánh main luôn xanh (pass test 100%), không bao giờ bị conflict ngầm.
- **Ứng dụng Finance / Automation**:
  - Đảm bảo hệ thống giao dịch tự động không bị gián đoạn do các commit lỗi lọt vào nhánh chính.

---

### 67. [Reviewdog](https://github.com/reviewdog/reviewdog)
- **Mô tả cốt lõi**: Công cụ tự động hoá việc gửi nhận xét của các linter trực tiếp vào dòng code trên GitHub Pull Requests / GitLab MRs.
- **Tính năng nổi bật**:
  - Tích hợp với bất kỳ linter nào: flake8, eslint, golangci-lint,...
  - Chỉ bình luận trên đúng những dòng code mới thay đổi (diff) chứ không làm phiền toàn bộ file cũ.
- **Ứng dụng Finance / Automation**:
  - Tự động chặn các đoạn code tính toán tài chính vi phạm chuẩn định dạng hoặc chứa rủi ro tiềm ẩn ngay trên GitHub Actions.
- **Lưu ý**: Cần cấu hình CI/CD pipeline hợp lý.

---

### 68. [Semgrep](https://github.com/semgrep/semgrep)
- **Mô tả cốt lõi**: Công cụ phân tích mã tĩnh (Static Analysis - SAST) cực nhanh, cho phép viết luật tìm kiếm lỗ hổng bảo mật dễ như viết code thông thường.
- **Tính năng nổi bật**:
  - Quét hàng ngàn file chỉ trong vài giây để tìm lỗ hổng bảo mật (SQL Injection, lộ secret key, XSS).
  - Viết custom rule bằng chính cú pháp của ngôn ngữ lập trình đó mà không cần học các khái niệm AST trừu tượng.
- **Ứng dụng Finance / Automation**:
  - Bắt buộc quét toàn bộ repo xử lý tài chính để phát hiện ngay: Hardcoded API keys ngân hàng, lỗ hổng làm tròn số tiền, hoặc câu lệnh SQL thiếu tham số binding.
- **Lưu ý**: Cần phân loại để tránh các cảnh báo giả (false positives).

---

### 69. [Biome](https://github.com/biomejs/biome)
- **Mô tả cốt lõi**: Bộ công cụ siêu tốc viết bằng Rust thay thế đồng thời cả Prettier và ESLint cho hệ sinh thái JavaScript/TypeScript/JSON.
- **Tính năng nổi bật**:
  - Tốc độ format và lint nhanh gấp 20 - 30 lần so với Prettier/ESLint cũ.
  - Cấu hình tất cả trong một file duy nhất (`biome.json`), zero-dependency.
- **Ứng dụng Finance / Automation**:
  - Chuẩn hoá định dạng toàn bộ mã nguồn frontend của các dashboard báo cáo kế toán trong nháy mắt trước khi build production.
- **Lưu ý**: Tập trung cho hệ sinh thái JS/TS, không dùng cho code Python/R.

---

### 70. [pre-commit](https://github.com/pre-commit/pre-commit)
- **Mô tả cốt lõi**: Framework quản lý và tự động chạy các Git pre-commit hooks đa ngôn ngữ trước khi lệnh `git commit` được thực thi.
- **Tính năng nổi bật**:
  - Tự động kích hoạt kiểm tra: Loại bỏ khoảng trắng thừa, kiểm tra file JSON/YAML hợp lệ, quét secret keys bị lộ, chạy linter.
  - Ngăn chặn triệt để việc đưa code lỗi lên máy chủ trung tâm.
- **Ứng dụng Finance / Automation**:
  - Chặn ngay lập tức lập trình viên vô tình commit file `.env` chứa mật khẩu database kế toán hoặc file `token.json` lên GitHub.
- **Lưu ý**: Mỗi lập trình viên trong nhóm cần chạy lệnh `pre-commit install` một lần khi clone repo.

---

<a name="phan-e"></a>
# PHẦN E. RAG, DOCUMENT INTELLIGENCE, OCR & RESEARCH (71 – 85)

Nhóm công cụ bóc tách dữ liệu từ tài liệu scan, PDF tài chính, nhận diện bảng biểu, cào dữ liệu web và đánh giá chất lượng hệ thống RAG.

---

### 71. [PaddleOCR](https://github.com/PaddlePaddle/PaddleOCR)
- **Mô tả cốt lõi**: Bộ công cụ OCR mã nguồn mở hàng đầu thế giới của Baidu, hỗ trợ hơn 80+ ngôn ngữ với độ chính xác cực cao trên văn bản thực tế.
- **Tính năng nổi bật**:
  - Nhận diện xuất sắc văn bản chữ Hán, tiếng Anh và đặc biệt là **tiếng Việt có dấu** từ tài liệu scan mờ hoặc chụp bằng điện thoại.
  - Phân hệ **PP-Structure**: Tự động nhận diện cấu trúc trang, layout phân cột và trích xuất bảng biểu (Table Extraction) thành file Excel/HTML.
  - Mô hình siêu nhẹ (Ultra Lightweight), chạy mượt mà trên cả CPU thông thường và thiết bị di động.
- **Ứng dụng Finance / Automation**:
  - Lựa chọn số 1 để số hoá hoá đơn đỏ (VAT), chứng từ ngân hàng scan, uỷ nhiệm chi và báo cáo tài chính của các công ty Việt Nam.
- **Lưu ý**: Cần tiền xử lý hình ảnh (xoay đúng chiều, tăng độ tương phản) nếu ảnh chụp quá tối hoặc cong vênh.

---

### 72. [Marker](https://github.com/datalab-to/marker)
- **Mô tả cốt lõi**: Công cụ chuyển đổi tài liệu PDF, sách và báo cáo học thuật thành định dạng Markdown chuẩn xác với tốc độ cao.
- **Tính năng nổi bật**:
  - Tự động bóc tách và định dạng công thức toán học phức tạp thành LaTeX.
  - Giữ nguyên cấu trúc phân cấp: Tiêu đề H1, H2, đoạn văn, danh sách và bảng biểu.
  - Tự động loại bỏ phần đầu trang (headers) và chân trang (footers) gây nhiễu context.
- **Ứng dụng Finance / Automation**:
  - Chuyển đổi toàn bộ sách nghiên cứu tài chính, cáo bạch chào bán cổ phiếu dài 300 trang thành Markdown sạch để nạp vào hệ thống RAG.
- **Lưu ý**: Tối ưu nhất khi chạy trên máy có card đồ hoạ GPU.

---

### 73. [Docling](https://github.com/docling-project/docling)
- **Mô tả cốt lõi**: Thư viện phân tích và bóc tách tài liệu hiện đại do IBM Research phát triển, chuyên xử lý các định dạng văn phòng phức tạp.
- **Tính năng nổi bật**:
  - Đọc hiểu sâu: PDF, DOCX, PPTX, XLSX, hình ảnh.
  - Mô hình nhận diện bảng biểu (TableFormer) độc quyền giúp bóc tách các bảng kế toán có cấu trúc ô gộp (merged cells) phức tạp mà các tool khác bó tay.
  - Xuất dữ liệu ra định dạng chuẩn `DoclingDocument` dễ dàng tích hợp với LangChain và LlamaIndex.
- **Ứng dụng Finance / Automation**:
  - Xử lý các bảng cân đối kế toán và báo cáo lưu chuyển tiền tệ dạng file Word/PDF có nhiều tầng tiêu đề lồng nhau.
- **Lưu ý**: Đang được cộng đồng đón nhận nồng nhiệt, tốc độ xử lý tài liệu lớn cần máy có dung lượng RAM đủ lớn.

---

### 74. [Unstructured](https://github.com/Unstructured-IO/unstructured)
- **Mô tả cốt lõi**: "Con dao pha" hàng đầu trong giới RAG chuyên bóc tách, làm sạch và phân loại dữ liệu phi cấu trúc (Unstructured Data).
- **Tính năng nổi bật**:
  - Hỗ trợ hầu như mọi định dạng: PDF, EML (email), MSG, HTML, Markdown, CSV, DOCX,...
  - Tự động phân đoạn tài liệu thành các phần tử ngữ nghĩa (Title, NarrativeText, Table, ListItem).
  - Cung cấp sẵn cả thư viện mã nguồn mở cục bộ lẫn dịch vụ API trên đám mây.
- **Ứng dụng Finance / Automation**:
  - Tự động đọc và phân loại các email thông báo giao dịch từ ngân hàng kèm sao kê đính kèm gửi về hòm thư công ty.
- **Lưu ý**: Gói cài đặt đầy đủ tất cả các định dạng (`pip install "unstructured[all-docs]"`) có dung lượng khá nặng.

---

### 75. [Surya](https://github.com/datalab-to/surya)
- **Mô tả cốt lõi**: Mô hình chuyên sâu đa ngôn ngữ về phân tích bố cục tài liệu (Layout Analysis), phát hiện thứ tự đọc và OCR.
- **Tính năng nổi bật**:
  - Nhận diện thứ tự đọc chính xác (Reading Order Detection) trong các tài liệu tài chính nhiều cột phức tạp.
  - Phát hiện vùng chứa văn bản (Line Detection) và nhận diện ngôn ngữ cực kỳ chuẩn xác.
- **Ứng dụng Finance / Automation**:
  - Xử lý các trang tạp chí kinh tế, tờ rơi tài chính hoặc báo cáo thường niên được thiết kế đồ hoạ nhiều cột đan xen nhau.
- **Lưu ý**: Cần kết hợp với pipeline bóc tách văn bản để xuất dữ liệu hoàn chỉnh.

---

### 76. [MinerU](https://github.com/opendatalab/MinerU)
- **Mô tả cốt lõi**: Công cụ trích xuất nội dung chuyên sâu từ các file PDF khoa học và tài liệu phức tạp thành định dạng Markdown/JSON có cấu trúc cao.
- **Tính năng nổi bật**:
  - Loại bỏ triệt để các yếu tố gây nhiễu: Chữ chìm bản quyền (watermark), số trang, ghi chú đầu trang/chân trang.
  - Phục hồi chuẩn xác các công thức toán tài chính và bảng biểu phức tạp.
- **Ứng dụng Finance / Automation**:
  - Chuyển đổi các bài báo nghiên cứu kinh tế lượng, tài liệu định giá phái sinh phức tạp thành dữ liệu sạch cho AI học.
- **Lưu ý**: Cấu hình cài đặt ban đầu đòi hỏi cài đặt môi trường PyTorch và CUDA tương thích.

---

### 77. [DeepDoctection](https://github.com/deepdoctection/deepdoctection)
- **Mô tả cốt lõi**: Pipeline điều phối thị giác máy tính và học sâu chuyên nghiệp để bóc tách tài liệu số lượng lớn trong doanh nghiệp.
- **Tính năng nổi bật**:
  - Kết hợp nhiều mô hình thị giác: LayoutLM, Tesseract, DocTr để phân tích tài liệu theo từng công đoạn.
  - Hỗ trợ xây dựng quy trình kiểm toán dữ liệu và dán nhãn bóc tách biểu mẫu tuỳ biến.
- **Ứng dụng Finance / Automation**:
  - Xây dựng dây chuyền tự động xử lý hàng triệu hồ sơ vay vốn, hợp đồng bảo hiểm cũ của ngân hàng trong các dự án chuyển đổi số lớn.
- **Lưu ý**: Đường cong học tập (learning curve) dốc, phù hợp cho các kỹ sư Data/AI chuyên nghiệp.

---

### 78. [DocTR](https://github.com/mindee/doctr)
- **Mô tả cốt lõi**: Thư viện OCR dựa trên học sâu hiện đại do Mindee phát triển, hỗ trợ cả TensorFlow và PyTorch.
- **Tính năng nổi bật**:
  - Tốc độ phát hiện và nhận diện chữ rất nhanh, kiến trúc module hoá rõ ràng.
  - Xử lý rất tốt các tài liệu chụp góc nghiêng, bị mờ hoặc bị nhoè mực.
- **Ứng dụng Finance / Automation**:
  - Nhận diện biên lai bán lẻ, hoá đơn ăn uống tiếp khách chụp vội bằng điện thoại gửi về để thanh toán công tác phí.
- **Lưu ý**: Cần kiểm tra độ chính xác trên dữ liệu tiếng Việt có dấu trước khi đưa vào dây chuyền sản xuất lớn.

---

### 79. [Tesseract](https://github.com/tesseract-ocr/tesseract)
- **Mô tả cốt lõi**: Động cơ OCR mã nguồn mở lâu đời và nổi tiếng nhất thế giới, được Google tài trợ phát triển qua nhiều năm.
- **Tính năng nổi bật**:
  - Hỗ trợ hơn 100+ ngôn ngữ, bao gồm cả gói dữ liệu tiếng Việt (`vie.traineddata`).
  - Chạy hoàn toàn trên CPU nhẹ nhàng, dễ dàng nhúng vào bất kỳ hệ thống nào từ Linux, Windows đến nhúng.
- **Ứng dụng Finance / Automation**:
  - Dùng làm bước nhận diện chữ nhanh cho các file PDF scan có chất lượng scan rõ nét, độ phân giải cao.
- **Lưu ý**: Độ chính xác trên bảng biểu phức tạp và tài liệu chụp nghiêng/mờ kém hơn so với PaddleOCR hoặc Docling.

---

### 80. [PyMuPDF](https://github.com/pymupdf/PyMuPDF)
- **Mô tả cốt lõi**: Thư viện Python siêu tốc (dựa trên MuPDF C library) để thao tác, trích xuất text, hình ảnh và phân tích file PDF.
- **Tính năng nổi bật**:
  - Tốc độ trích xuất văn bản từ PDF gốc (native digital PDF) nhanh gấp hàng chục lần các thư viện Python thuần như PyPDF2 hay pdfplumber.
  - Hỗ trợ tìm kiếm từ khoá, bôi đậm toạ độ (bounding box), chuyển đổi trang PDF thành hình ảnh chất lượng cao.
- **Ứng dụng Finance / Automation**:
  - Trích xuất dữ liệu thô tức thì từ các báo cáo tài chính điện tử do các công ty niêm yết phát hành (không phải dạng scan) chỉ trong vài mili-giây.
- **Lưu ý**: Nếu file PDF là dạng ảnh scan thuần túy, PyMuPDF chỉ trích xuất được ảnh chứ không tự có sẵn động cơ OCR nếu không gọi thêm module bổ trợ.

---

### 81. [LightRAG](https://github.com/HKUDS/LightRAG)
- **Mô tả cốt lõi**: Đột phá mới trong công nghệ Graph-based RAG do Đại học Hồng Kông (HKU) phát triển, giải quyết nhược điểm chậm và đắt của GraphRAG truyền thống.
- **Tính năng nổi bật**:
  - Cơ chế Dual-level Retrieval: Kết hợp truy xuất mức thấp (thực thể cụ thể) và mức cao (chủ đề tổng quát).
  - Tốc độ lập chỉ mục đồ thị nhanh hơn và chi phí token thấp hơn đáng kể so với Microsoft GraphRAG.
  - Cập nhật đồ thị tri thức linh hoạt theo thời gian thực mà không cần quét lại từ đầu.
- **Ứng dụng Finance / Automation**:
  - Trả lời các câu hỏi tài chính vĩ mô phức tạp cần liên kết nhiều sự kiện: "Chính sách tăng lãi suất của Fed ảnh hưởng thế nào đến nhóm ngành bất động sản Việt Nam trong năm qua?".
- **Lưu ý**: Dự án đang phát triển nhanh chóng, cần theo dõi các bản cập nhật để tối ưu cấu hình.

---

### 82. [Crawl4AI](https://github.com/unclecode/crawl4ai)
- **Mô tả cốt lõi**: Trình cào dữ liệu web (Web Crawler) mã nguồn mở số 1 hiện nay được tối ưu chuyên biệt cho các hệ thống AI Agents và LLM pipelines.
- **Tính năng nổi bật**:
  - Cào dữ liệu cực nhanh, hỗ trợ thực thi JavaScript, vượt qua các cơ chế kiểm tra bot cơ bản.
  - Xuất thẳng ra định dạng Markdown sạch hoặc trích xuất dữ liệu có cấu trúc theo đúng Pydantic schema mà không cần viết bộ parser thủ công.
  - Tiêu thụ ít tài nguyên RAM/CPU hơn nhiều so với việc dựng các cụm Puppeteer/Selenium nặng nề.
- **Ứng dụng Finance / Automation**:
  - Tự động cào tin tức giá vàng, tỷ giá ngoại tệ, giá hàng hoá và các bài phân tích kỹ thuật từ các diễn đàn/trang tin chứng khoán hàng ngày.
- **Lưu ý**: Cần tuân thủ chính sách robots.txt và quy định pháp lý của trang web mục tiêu.

---

### 83. [Firecrawl](https://github.com/firecrawl/firecrawl)
- **Mô tả cốt lõi**: Nền tảng cào dữ liệu web toàn diện, biến bất kỳ website nào thành tài liệu Markdown sạch sẽ phục vụ đào tạo LLM hoặc RAG.
- **Tính năng nổi bật**:
  - Tính năng Crawl toàn bộ sitemap chỉ bằng một URL gốc, tự động xử lý dynamic rendering, proxies, chống chặn IP.
  - Trích xuất thông tin có cấu trúc (Structured Extraction) trực tiếp theo JSON schema định sẵn.
  - Cung cấp API đơn giản và bản self-hosted bằng Docker.
- **Ứng dụng Finance / Automation**:
  - Thu thập toàn bộ các thông báo niêm yết, công bố thông tin cổ đông từ website quan hệ nhà đầu tư (IR) của một doanh nghiệp chỉ với một lệnh gọi.
- **Lưu ý**: Bản dịch vụ cloud có tính phí theo số lượng trang; bản self-host đòi hỏi hạ tầng Redis, Playwright.

---

### 84. [Haystack](https://github.com/deepset-ai/haystack)
- **Mô tả cốt lõi**: Framework cấp độ enterprise của deepset để xây dựng các đường ống tìm kiếm ngữ nghĩa, RAG và Agent có thể mở rộng quy mô lớn.
- **Tính năng nổi bật**:
  - Kiến trúc Pipeline 2.0 theo dạng DAG cực kỳ minh bạch, dễ kiểm soát luồng dữ liệu và bắt lỗi.
  - Tích hợp linh hoạt với mọi công nghệ tìm kiếm: Elasticsearch, OpenSearch, Qdrant, Milvus.
- **Ứng dụng Finance / Automation**:
  - Hệ thống tìm kiếm văn bản pháp quy nội bộ và quy trình kiểm toán ngân hàng phục vụ hàng chục nghìn nhân viên truy vấn đồng thời.
- **Lưu ý**: Quy trình thiết lập bài bản, phù hợp cho các dự án dài hơi hơn là làm prototype nhanh trong vài giờ.

---

### 85. [RAGAS](https://github.com/explodinggradients/ragas)
- **Mô tả cốt lõi**: Khung tiêu chuẩn hàng đầu để đánh giá tự động chất lượng của hệ thống Retrieval Augmented Generation (RAG) mà không cần bộ dữ liệu gán nhãn thủ công lớn.
- **Tính năng nổi bật**:
  - Các chỉ số đo lường cốt lõi:
    - *Faithfulness*: Câu trả lời có đúng với tài liệu trích xuất không (chống ảo giác - hallucination).
    - *Answer Relevance*: Câu trả lời có trả lời đúng trọng tâm câu hỏi không.
    - *Context Precision & Context Recall*: Khâu tìm kiếm có lấy đúng và đủ tài liệu cần thiết không.
- **Ứng dụng Finance / Automation**:
  - Đảm bảo chất lượng hệ thống hỏi đáp tài chính: Đo lường chính xác xem bot có "chém gió" số liệu tài chính nằm ngoài báo cáo kiểm toán hay không.
- **Lưu ý**: Quá trình đánh giá sử dụng một LLM mạnh làm giám khảo (LLM-as-a-judge), do đó sẽ tiêu tốn thêm chi phí token.

---

<a name="phan-f"></a>
# PHẦN F. DATA, FINANCE AUTOMATION, ANALYTICS & WORKFLOW INFRASTRUCTURE (86 – 100)

Nhóm công cụ nền tảng kỹ thuật dữ liệu: Xử lý DataFrame siêu tốc, cơ sở dữ liệu phân tích cục bộ, xác thực schema nghiêm ngặt, điều phối luồng dữ liệu và trực quan hoá báo cáo kinh doanh.

---

### 86. [pandas](https://github.com/pandas-dev/pandas)
- **Mô tả cốt lõi**: Thư viện tiêu chuẩn vàng của hệ sinh thái Python cho việc thao tác, làm sạch, biến đổi và phân tích dữ liệu dạng bảng.
- **Tính năng nổi bật**:
  - Hệ thống hàm phong phú bậc nhất để xử lý chuỗi thời gian (Time Series), nối bảng (merge/join), nhóm dữ liệu (groupby), bảng tổng hợp (pivot table).
  - Tích hợp sâu với mọi định dạng file kế toán: Excel (.xlsx), CSV, SQL, Parquet.
- **Ứng dụng Finance / Automation**:
  - Nền tảng cốt lõi để làm sạch dữ liệu sổ phụ ngân hàng, tính toán các chỉ số tài chính (ROA, ROE, P/E) và đối soát hai nguồn dữ liệu kế toán độc lập.
- **Lưu ý**: Xử lý dữ liệu đơn luồng (single-threaded) trên RAM; khi tập dữ liệu vượt quá dung lượng RAM có thể gặp lỗi Out-of-Memory.

---

### 87. [Polars](https://github.com/pola-rs/polars)
- **Mô tả cốt lõi**: Thư viện DataFrame thế hệ mới viết bằng Rust, tối ưu hoá cho tốc độ xử lý dữ liệu lớn với kiến trúc đa luồng và bộ nhớ Apache Arrow.
- **Tính năng nổi bật**:
  - Nhanh hơn pandas từ 5 đến 50 lần trên hầu hết các tác vụ tính toán.
  - Hỗ trợ Lazy Evaluation: Tối ưu hoá câu truy vấn trước khi thực thi thực sự, giảm tối đa lượng RAM tiêu thụ.
  - Khả năng xử lý tập dữ liệu lớn hơn dung lượng RAM (Streaming mode).
- **Ứng dụng Finance / Automation**:
  - Xử lý hàng chục triệu bản ghi giao dịch thẻ ngân hàng hoặc lịch sử giá tick-by-tick của thị trường chứng khoán trong vài giây.
- **Lưu ý**: Cú pháp biểu thức (Expression syntax) khác biệt so với pandas, cần thời gian làm quen ban đầu.

---

### 88. [DuckDB](https://github.com/duckdb/duckdb)
- **Mô tả cốt lõi**: Động cơ SQL phân tích cột (Columnar OLAP DBMS) nhúng trong tiến trình, được ví như "SQLite dành cho phân tích dữ liệu lớn".
- **Tính năng nổi bật**:
  - Không cần cài đặt server phức tạp: Chạy trực tiếp bên trong tiến trình Python (`import duckdb`).
  - Truy vấn trực tiếp trên file CSV, Excel, Parquet, JSON mà không cần nạp vào database trước.
  - Tốc độ xử lý truy vấn phân tích tổng hợp (Aggregations) siêu nhanh nhờ tối ưu hoá vector hoá (Vectorized execution).
- **Ứng dụng Finance / Automation**:
  - Phân tích báo cáo quản trị: Viết một câu lệnh SQL duy nhất để quét qua 50 file Excel doanh thu của 50 chi nhánh và nhóm doanh số theo từng quý trong nháy mắt.
- **Lưu ý**: Tối ưu cho tác vụ đọc và phân tích (OLAP), không phù hợp cho việc ghi giao dịch đơn lẻ tần suất cao (OLTP).

---

### 89. [dbt-core](https://github.com/dbt-labs/dbt-core)
- **Mô tả cốt lõi**: Công cụ biến đổi dữ liệu (Data Transformation) chuẩn công nghiệp, cho phép viết code chuyển đổi dữ liệu bằng SQL kết hợp triết lý công nghệ phần mềm (Version control, testing, documentation).
- **Tính năng nổi bật**:
  - Chuyển đổi dữ liệu theo mô hình ELT (Extract - Load - Transform), đẩy toàn bộ công việc tính toán xuống kho dữ liệu (Data Warehouse).
  - Tự động xây dựng đồ thị quan hệ phụ thuộc giữa các bảng (Data Lineage DAG).
  - Tích hợp sẵn cơ chế kiểm thử tính toàn vẹn của dữ liệu (Unique, Not Null, Relationship checks).
- **Ứng dụng Finance / Automation**:
  - Chuẩn hoá toàn bộ đường ống tính toán báo cáo tài chính doanh nghiệp: Từ dữ liệu thô ERP $\to$ bảng dữ liệu sạch $\to$ bảng chỉ số tài chính phục vụ ban giám đốc.
- **Lưu ý**: Đòi hỏi phải có kho dữ liệu đích (PostgreSQL, BigQuery, Snowflake, DuckDB).

---

### 90. [Apache Airflow](https://github.com/apache/airflow)
- **Mô tả cốt lõi**: Nền tảng điều phối luồng công việc (Workflow Orchestration) cấp doanh nghiệp nổi tiếng nhất thế giới do Apache quản lý.
- **Tính năng nổi bật**:
  - Định nghĩa quy trình hoàn toàn bằng code Python (Workflows as Code) dưới dạng đồ thị có hướng không chu trình (DAG).
  - Giao diện web quản trị mạnh mẽ: Theo dõi lịch trình, logs chi tiết, cơ chế thử lại tự động (retry) khi gặp sự cố mạng.
  - Khả năng mở rộng quy mô khổng lồ cho hàng ngàn tác vụ chạy song song trong ngân hàng.
- **Ứng dụng Finance / Automation**:
  - Xương sống điều phối hệ thống tài chính hàng đêm: 00:00 khóa sổ kế toán $\to$ 01:00 đồng bộ sao kê từ 5 ngân hàng $\to$ 02:00 chạy tính toán đối soát $\to$ 06:00 gửi báo cáo cho CEO.
- **Lưu ý**: Hạ tầng vận hành nặng nề (cần Webserver, Scheduler, Metadata Database, Celery/Redis workers).

---

### 91. [Prefect](https://github.com/PrefectHQ/prefect)
- **Mô tả cốt lõi**: Nền tảng điều phối luồng dữ liệu hiện đại, biến bất kỳ hàm Python nào thành một tác vụ tự động chỉ bằng một decorator `@flow` và `@task`.
- **Tính năng nổi bật**:
  - Cực kỳ thân thiện với lập trình viên Python, không cần viết DAG phức tạp như Airflow.
  - Quản lý trạng thái thông minh, tự động retry, cảnh báo tức thì qua Slack/Email khi xảy ra lỗi.
  - Tích hợp giao diện quản trị đám mây hoặc tự host rất nhẹ nhàng.
- **Ứng dụng Finance / Automation**:
  - Điều phối các script cào dữ liệu tài chính hàng giờ và kích hoạt các pipeline AI phân tích tin tức khi có biến động thị trường.
- **Lưu ý**: Phiên bản Prefect 2.x/3.x có sự thay đổi kiến trúc so với Prefect 1.x cũ.

---

### 92. [Dagster](https://github.com/dagster-io/dagster)
- **Mô tả cốt lõi**: Nền tảng điều phối dữ liệu thế hệ mới tập trung vào khái niệm "Tài sản dữ liệu" (Software-Defined Assets).
- **Tính năng nổi bật**:
  - Tư duy hướng tài sản: Lập trình viên định nghĩa dữ liệu cần tạo ra là gì, Dagster sẽ tự động tính toán cách thức và thứ tự chạy để tạo ra dữ liệu đó.
  - Tích hợp sẵn tính năng kiểm tra chất lượng dữ liệu và theo dõi dòng chảy dữ liệu (Data Lineage) ở mức độ chi tiết nhất.
- **Ứng dụng Finance / Automation**:
  - Quản trị các tài sản dữ liệu tài chính quan trọng: Định nghĩa bảng "Doanh thu hợp nhất" $\to$ Dagster tự đảm bảo mọi bảng chi nhánh đã được cập nhật trước khi tính toán.
- **Lưu ý**: Đòi hỏi chuyển đổi tư duy từ "chạy tác vụ theo giờ" sang "quản lý tài sản dữ liệu".

---

### 93. [Great Expectations](https://github.com/great-expectations/great_expectations)
- **Mô tả cốt lõi**: Bộ công cụ tiêu chuẩn hàng đầu để kiểm thử chất lượng, xác thực và ghi chép tài liệu cho dữ liệu (Data Quality Assertion).
- **Tính năng nổi bật**:
  - Định nghĩa các "kỳ vọng" (Expectations) bằng ngôn ngữ rõ ràng, ví dụ: `expect_column_values_to_not_be_null`, `expect_column_values_to_be_between(0, 100)`.
  - Tự động tạo các trang báo cáo chất lượng dữ liệu bằng HTML đẹp mắt (Data Docs).
- **Ứng dụng Finance / Automation**:
  - "Chốt chặn kiểm toán" ngăn chặn dữ liệu rác: Bắt buộc từ chối xử lý nếu file kế toán có cột "Số tiền" bị âm bất thường hoặc "Mã số thuế" không đúng 10 chữ số.
- **Lưu ý**: Thiết lập ban đầu cho các cấu hình Suite và Checkpoint có thể hơi phức tạp.

---

### 94. [Pandera](https://github.com/unionai-oss/pandera)
- **Mô tả cốt lõi**: Thư viện xác thực cấu trúc và kiểu dữ liệu (Schema Validation) nhẹ nhàng, thanh lịch dành riêng cho pandas và Polars DataFrames.
- **Tính năng nổi bật**:
  - Cho phép định nghĩa schema bằng cú pháp tương tự Pydantic hoặc Dataclass: Rõ ràng, sạch sẽ, chuẩn Python.
  - Kiểm tra kiểu dữ liệu của từng cột, khoảng giá trị hợp lệ, điều kiện logic tuỳ biến theo từng dòng.
  - Tự động tích hợp vào các hàm xử lý dữ liệu qua type annotations.
- **Ứng dụng Finance / Automation**:
  - Đặt ở đầu và cuối mọi hàm tính toán tài chính: Đảm bảo dữ liệu đầu vào luôn đúng cấu trúc cột và kết quả đầu ra không bao giờ chứa giá trị NaN/vô lý.
- **Lưu ý**: Phù hợp cho việc xác thực trực tiếp trong code Python runtime; với các kho dữ liệu lớn toàn diện thì Great Expectations sẽ cung cấp báo cáo rộng hơn.

---

### 95. [Streamlit](https://github.com/streamlit/streamlit)
- **Mô tả cốt lõi**: Framework phát triển ứng dụng web nhanh nhất dành cho các kỹ sư dữ liệu và chuyên gia Python, biến script phân tích thành web app chỉ trong vài chục dòng code.
- **Tính năng nổi bật**:
  - Zero frontend code: Không cần biết HTML, CSS hay JavaScript; chỉ cần viết mã Python thuần túy.
  - Kho widget tương tác phong phú: Nút bấm, thanh trượt, hộp chọn ngày, bảng dữ liệu chỉnh sửa được (`st.data_editor`), biểu đồ.
  - Hỗ trợ hiển thị Markdown, chat UI (`st.chat_message`) để làm chatbot AI cực nhanh.
- **Ứng dụng Finance / Automation**:
  - Xây dựng dashboard nội bộ cho Ban Giám đốc xem báo cáo dòng tiền, thử nghiệm các kịch bản dự báo kinh doanh hoặc làm giao diện rà soát hoá đơn trước khi duyệt thanh toán.
- **Lưu ý**: Mô hình thực thi chạy lại toàn bộ script từ đầu mỗi khi có tương tác (trừ khi dùng cache `st.cache_data`), cần tối ưu cache khi xử lý dữ liệu lớn.

---

### 96. [Evidence](https://github.com/evidence-dev/evidence)
- **Mô tả cốt lõi**: Nền tảng Business Intelligence (BI) dạng code-first, cho phép xây dựng báo cáo phân tích tương tác bằng Markdown kết hợp câu lệnh SQL.
- **Tính năng nổi bật**:
  - Nguyên lý BI-as-Code: Toàn bộ báo cáo được lưu trong file Markdown và quản lý bằng Git như mã nguồn phần mềm.
  - Tự động biên dịch ra trang web tĩnh siêu nhanh, an toàn và dễ dàng chia sẻ hoặc lưu trữ.
  - Kết nối trực tiếp vào DuckDB, PostgreSQL, BigQuery.
- **Ứng dụng Finance / Automation**:
  - Xây dựng báo cáo tài chính hàng tháng tự động cập nhật: Chỉ cần viết câu lệnh SQL lấy số liệu, Evidence tự động vẽ đồ thị và xuất ra trang báo cáo đẹp như một trang báo chuyên nghiệp.
- **Lưu ý**: Đòi hỏi người tạo báo cáo thành thạo kỹ năng viết SQL và Markdown.

---

### 97. [Metabase](https://github.com/metabase/metabase)
- **Mô tả cốt lõi**: Công cụ Business Intelligence và phân tích trực quan mã nguồn mở thân thiện nhất thế giới dành cho toàn bộ nhân sự trong công ty.
- **Tính năng nổi bật**:
  - Giao diện trực quan tuyệt đẹp: Bất kỳ nhân viên kế toán hay kinh doanh nào cũng có thể tự tạo biểu đồ và lọc dữ liệu mà không cần biết viết SQL.
  - Trình soạn thảo SQL Editor mạnh mẽ cho các chuyên viên dữ liệu chuyên sâu.
  - Thiết lập lịch tự động gửi biểu đồ báo cáo qua email hoặc Slack hàng tuần chỉ bằng vài cú nhấp chuột.
- **Ứng dụng Finance / Automation**:
  - Xây dựng trung tâm điều hành số liệu tài chính của doanh nghiệp: Kết nối vào database kế toán để hiển thị biểu đồ doanh thu theo ngày, tỷ lệ nợ xấu và chi phí vận hành.
- **Lưu ý**: Cần phân quyền cẩn thận để nhân viên không truy vấn trực tiếp vào các bảng dữ liệu nhạy cảm.

---

### 98. [Apache Superset](https://github.com/apache/superset)
- **Mô tả cốt lõi**: Nền tảng khám phá và trực quan hoá dữ liệu cấp độ doanh nghiệp quy mô lớn của Apache (ban đầu phát triển tại Airbnb).
- **Tính năng nổi bật**:
  - Khả năng xử lý dữ liệu lớn ở cấp độ petabyte với hàng chục loại biểu đồ nâng cao.
  - Trình khám phá dữ liệu SQL Lab mạnh mẽ và hệ thống phân quyền dữ liệu chi tiết đến từng dòng (Row-level security).
- **Ứng dụng Finance / Automation**:
  - Triển khai hệ thống dashboard phân tích kinh doanh quy mô toàn tập đoàn ngân hàng/chứng khoán với hàng ngàn người dùng truy cập.
- **Lưu ý**: Cài đặt và vận hành phức tạp hơn nhiều so với Metabase hay Streamlit.

---

### 99. [n8n](https://github.com/n8n-io/n8n) *(Khía cạnh Data & Finance Workflow)*
- **Mô tả cốt lõi**: Động cơ điều phối tự động hoá kết nối các hệ sinh thái tài chính, ngân hàng và ERP không đồng nhất.
- **Tính năng nổi bật**:
  - Tự động gọi API ngân hàng (qua Open Banking hoặc webhook), kiểm tra số dư và kích hoạt cảnh báo số dư thấp.
  - Tích hợp node xử lý mã JavaScript/Python để tính toán chiết khấu hoặc chuyển đổi tiền tệ tự động trước khi đồng bộ sang hệ thống kế toán.
- **Ứng dụng Finance / Automation**:
  - Tự động hoá quy trình chi trả lương và đối soát hoa hồng: Nhận kết quả tính toán $\to$ tạo lệnh thanh toán chờ duyệt $\to$ gửi email phiếu lương bảo mật cho từng nhân sự.

---

### 100. [OpenBB](https://github.com/OpenBB-finance/OpenBB)
- **Mô tả cốt lõi**: Nền tảng nghiên cứu đầu tư và dữ liệu tài chính mã nguồn mở hàng đầu thế giới, giải pháp thay thế mã nguồn mở cho Bloomberg Terminal ($25,000/năm).
- **Tính năng nổi bật**:
  - Tích hợp hơn 100+ nhà cung cấp dữ liệu tài chính toàn cầu: Cổ phiếu, Trái phiếu, Quyền chọn, Ngoại hối, Tiền điện tử, Dữ liệu vĩ mô (FRED, ECB,...).
  - OpenBB Platform: Thư viện Python chuẩn mực cung cấp API thống nhất cho mọi loại dữ liệu tài chính.
  - OpenBB Terminal Pro: Giao diện trực quan cho các nhà quản lý quỹ và chuyên gia phân tích đầu tư.
  - Tích hợp AI copilot chuyên sâu cho việc đọc và phân tích báo cáo SEC 10-K, 10-Q.
- **Ứng dụng Finance / Automation**:
  - Xây dựng hệ sinh thái tự động hoá phân tích đầu tư: Tự động tải báo cáo tài chính của các công ty niêm yết $\to$ tính toán mô hình định giá DCF $\to$ so sánh với các chỉ số ngành $\to$ xuất báo cáo khuyến nghị đầu tư tự động.
- **Lưu ý**: Một số nguồn dữ liệu chuyên sâu của bên thứ ba (như Bloomberg hay FactSet) yêu cầu người dùng phải có API key riêng từ các nhà cung cấp đó.

---

## TỔNG KẾT & LỜI KHUYÊN TRIỂN KHAI CHO DOANH NGHIỆP / DỰ ÁN TÀI CHÍNH

Khi kết hợp các công cụ này vào một dự án tự động hoá tài chính thực tế:
1. **Tính tất định (Deterministic First)**: Đối với các con số tài chính, bảng cân đối kế toán và tiền tệ, **luôn để code Python / SQL (pandas, Polars, DuckDB) tính toán chính xác 100%**. Tuyệt đối không để LLM làm phép tính cộng trừ nhân chia trực tiếp vì nguy cơ ảo giác số liệu.
2. **Vai trò của AI**: Chỉ sử dụng LLM cho các tác vụ phi cấu trúc như: Đọc hiểu văn bản, trích xuất thực thể, phân loại hóa đơn, giải thích nguyên nhân biến động chỉ số, và tóm tắt rủi ro.
3. **Cửa ngõ phê duyệt (Human-in-the-loop)**: Bất kỳ quy trình nào liên quan đến thanh toán, chuyển khoản, thay đổi sổ cái hoặc gửi thông báo ra bên ngoài đều phải có bước chặn phê duyệt của con người (thông qua LangGraph hoặc n8n approval nodes).
