# Always-On-Memory: Technical Evolution & Lessons Learned

> **Version:** v1.0.0 | **Created:** 2026-07-27T10:00:00Z | **Modified:** 2026-07-27T10:00:00Z

This document outlines the architectural changes, technical challenges, and key learnings discovered during the development of the Always-On-Memory standalone application.

## 1. Architectural Evolution

Originally conceived as a script within a larger research repository, Always-On-Memory was extracted into a standalone project to support production-grade reliability and extensibility.

### From Notebook to Background Service
- **Transitioning from Jupyter focus**: The logic was moved into `agent.py`, a persistent background process.
- **REST API Integration**: By wrapping the Google ADK `Agent` in an `aiohttp` server, the system became accessible to any HTTP client (curl, Python `requests`, Slack integrations).
- **Frontend/Backend Decoupling**: The Streamlit `dashboard.py` was separated from the core logic, communicating solely via the REST API.

### Dynamic Service Discovery
- **Port Hunting**: To prevent `OSError: [WinError 10048]`, the agent now automatically searches for an available port starting at `8888`.
- **Status Persistence**: The agent writes its active port and status to `.agent_status.json`. The dashboard reads this file on startup to automatically configure its connection, eliminating manual setup.

## 2. Windows-Specific Hardening

Developing an asynchronous background service on Windows presented unique challenges regarding the `asyncio` event loop and process signals.

### Asyncio & OS Integration
- **Signal Handling**: `loop.add_signal_handler` is not supported on Windows. The architecture was updated to use `asyncio.Event` and graceful exception handling (`KeyboardInterrupt`) to ensure clean shutdowns without crashing.
- **Resource Cleanup**: We discovered that failing to call `runner.cleanup()` on the ADK `Runner` led to `RuntimeError: Event loop is closed` during script exit. The code now uses a rigorous `try...finally` structure.
- **IPv4 vs IPv6**: We switched from `localhost` to `127.0.0.1` after observing that Windows DNS resolution for `localhost` occasionally defaulted to IPv6 (`::1`), causing connection timeouts and 300-500ms latencies in API requests.

## 3. Multimodal Memory Management

The memory layer was expanded to handle more than just text.

- **Unified Ingestion**: The `watch_folder` task and the `ingest` API now support images, audio, video, and PDFs.
- **Context Preservation**: The `ingest_agent` was prompted to provide a "Thorough Description" for non-text assets, which is stored as `raw_text`. This ensures the semantic search/query agent can "see" or "hear" the contents of the file when answering questions.

## 4. Lessons Learned

### Development Patterns
- **API-First Design**: Building the REST API before the UI made debugging significantly easier. We could verify core logic with simple `curl` commands before worrying about Streamlit rendering.
- **State Serialization**: Storing complex objects (entities, topics, connections) as JSON strings in SQLite provided a good balance between the simplicity of SQL and the flexibility of NoSQL.

### Troubleshooting Asyncio
- **Loop Lifecycle**: Managing the lifecycle of multiple background tasks (File Watcher, API Server, Consolidation Loop) requires a central `asyncio.Event` to coordinate a "poison pill" shutdown signal.
- **Background Tasks**: Ensure all background tasks are properly awaited or gathered during shutdown to prevent leaked resources.

## 5. Future Considerations
- **Scalability**: While SQLite is excellent for local use, moving to a vector database (e.g., Vertex AI Vector Search) would be necessary for memory banks exceeding 10,000 entries.
- **Active Forgetting**: Implementing a mechanism to prune low-importance memories to keep the context window focused.
optimized for the `query_agent`.
