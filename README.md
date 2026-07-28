<p align="center">
  <img src="docs/gemini_flash_lite_agent_banner.jpeg" alt="Always-On Agent Memory Layer" width="100%">
</p>

# Always-On-Memory Agent 🧠

[![Python 3.11+](https://img.shields.io/badge/python-3.11+-blue.svg)](https://www.python.org/downloads/)
[![Google ADK](https://img.shields.io/badge/powered%20by-Google%20ADK-green.svg)](https://google.github.io/adk-docs/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

**A persistent, evolving memory layer for AI agents built with [Google ADK](https://google.github.io/adk-docs/) + Gemini 1.5/2.0+ Flash.**

Most AI agents have amnesia. They process information in isolated bursts, then forget everything. **Always-On-Memory** transforms this by providing a lightweight, 24/7 background service that continuously ingests, consolidates, and synthesizes information into a semantic knowledge base.

No vector database. No embeddings. Just an LLM that reads, thinks, and writes structured memory.

## The Problem

Current approaches to LLM memory fall short:

| Approach | Limitation |
|---|---|
| **Vector DB + RAG** | Passive. Embeds once, retrieves later. No active processing. |
| **Conversation summary** | Loses detail over time. No cross-reference. |
| **Knowledge graphs** | Expensive to build and maintain. |

The gap: No system actively consolidates information like a human brain does. Humans don't just store memories. During sleep, the brain replays, connects, and compresses information. This agent does the same thing.

## Architecture

![Architecture](docs/architecture.png)

Each agent has its own tools for reading/writing the memory store. The orchestrator routes incoming requests to the right specialist.

## ✨ Hardened for Windows & REST-Ready

This version of the agent has been specifically hardened for 24/7 operation as a standalone background service:

- **Asyncio Stability**: Specialized handling for Windows signal interrupts and event loop cleanups to prevent `RuntimeError`.
- **Dynamic Port Hunting**: Automatically finds the next available port (starting at 8888) if the default is taken.
- **Auto-Discovery**: Writes active status and port information to `.agent_status.json` so clients (Dashboard/Scripts) connect instantly.
- **REST Discovery**: Full implementation of a low-latency API for external application integration.

---

## 🚀 Quick Start (Standalone Setup)

This kit is a self-contained environment designed for rapid deployment on Windows.

### 1. Installation

Use the provided batch scripts for automated environment setup:

**Using Standard Conda:**
1. Run `setup-always-on-memory.bat`.
2. This creates a `always-on-memory` environment and installs all dependencies.

**Using Mamba (Recommended for Speed):**
1. Read the [Mamba Setup Guide](Setup-Mamba-on-Windows.md) if you don't have Mamba.
2. Run `setup-always-on-memory-using-mamba.bat`.

### 2. Set your API key

Open the generated `.env` file in the root directory and add your key:
```env
GOOGLE_API_KEY="your-gemini-api-key"
MODEL="gemini-3.1-flash-lite"
```
Get your API key from [Google AI Studio](https://aistudio.google.com/).

### 3. Start the Agent

```powershell
conda activate always-on-memory
python agent.py
```
The agent is now watching `./inbox/` and serving queries.

### 4. Start the Dashboard

In a new terminal:
```powershell
conda activate always-on-memory
streamlit run dashboard.py
```

---

## 🛠️ How It Works

### 1. Ingest
Feed the agent **any file** — text, images, audio, video, or PDFs. The **IngestAgent** uses Gemini's multimodal capabilities to extract structured information.

| Modality | Examples |
|---|---|
| **Text** | `.txt`, `.md`, `.json`, `.csv`, `.log` |
| **Documents** | `.pdf`, `.docx`, `.pptx` |
| **Images** | `.jpg`, `.png`, `.webp`, `.heic` |
| **Audio** | `.mp3`, `.wav`, `.aac`, `.flac` |
| **Video** | `.mp4`, `.mov`, `.avi`, `.webm` |

**Three ways to ingest:**
- **File watcher**: Drop any supported file (27+ types) into the `./inbox` folder.
- **Dashboard upload**: Use the 📎 Upload button in the UI.
- **HTTP API**: `POST /ingest` with text or JSON content.

### 2. Consolidate
The **ConsolidateAgent** runs on a timer (default: every 30 minutes). Like the human brain during sleep, it reviews unconsolidated memories, finds connections, and generates insights.

### 3. Query
Ask natural language questions. The **QueryAgent** reads all memories and consolidation insights to synthesize an answer with citations.

---

## 📖 Documentation

- **[REST API User Guide](docs/Always-On-Memory-REST-APP-USER-GUIDE-v1.0.0.md)**: Developer guide for interacting with the agent. ([HTML Version](docs/Always-On-Memory-REST-APP-USER-GUIDE-v1.0.0.html))
- **[Technical Evolution](docs/TECHNICAL_EVOLUTION.md)**: Deep dive into the architectural decisions and hardening for Windows. ([HTML Version](docs/TECHNICAL_EVOLUTION.html))

## 📂 Project Structure

```text
always-on-memory/
├── agent.py          # Always-on ADK agent (Background Service)
├── dashboard.py      # Streamlit UI (Client for API)
├── docs/             # Visual assets and documentation
├── inbox/            # Auto-ingestion folder
├── memory.db         # Persistent SQLite storage
├── .agent_status.json # Active agent port & PID (Dynamic)
└── setup-*.bat       # Windows automation scripts
```

## 📜 License
MIT License. See [LICENSE](LICENSE) for details.

---

## 🛠️ Troubleshooting

- **Port Conflict**: If port 8888 is in use, the agent will automatically try 8889, 8890, etc. Check `.agent_status.json` or the terminal output to see which port was selected.
- **Event Loop Error**: On Windows, you might see a warning about the event loop being closed during shutdown. This is a known Windows-specific behavior; the agent implements a graceful cleanup to ensure data integrity.
- **API Quota**: If using `gemini-1.5-flash`, be mindful of rate limits for the free tier. The consolidation agent is optimized to respect these.


