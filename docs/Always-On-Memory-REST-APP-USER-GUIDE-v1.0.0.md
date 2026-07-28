# Always-On-Memory REST API User Guide

> **Version:** v1.0.0 | **Created:** 2026-07-27T22:56:00Z | **Modified:** 2026-07-27T22:56:00Z

This guide provides step-by-step instructions and Python examples for interacting with the **Always-On-Memory** agent via its REST API.

---

## 🚀 Setup & Discovery

The agent uses a dynamic port-hunting system. Before running scripts, check the active port in the `.agent_status.json` file located in the project root.

### Base URL Discovery (Python)

```python
import json
from pathlib import Path

def get_base_url():
    status_file = Path(".agent_status.json")
    port = 8888
    if status_file.exists():
        data = json.loads(status_file.read_text())
        port = data.get("port", 8888)
    return f"http://127.0.0.1:{port}"

BASE_URL = get_base_url()
print(f"Connecting to Agent at: {BASE_URL}")
```

---

## 📊 1. Check System Status
**Endpoint:** `GET /status`

Retrieves real-time statistics about the memory bank and consolidation state.

```python
import requests

def check_status():
    response = requests.get(f"{BASE_URL}/status")
    if response.status_code == 200:
        stats = response.json()
        print(f"Total Memories: {stats.get('total_memories')}")
        print(f"Pending Consolidation: {stats.get('unconsolidated')}")
    else:
        print("Failed to reach agent.")

check_status()
```

---

## 📥 2. Ingest Information
**Endpoint:** `POST /ingest`

Sends raw text to the agent to be processed into semantic memory.

```python
def ingest_text(text, source="python_script"):
    payload = {"text": text, "source": source}
    response = requests.post(f"{BASE_URL}/ingest", json=payload)
    
    if response.status_code == 200:
        result = response.json()
        print(f"Status: {result['status']}")
        print(f"Agent Summary: {result['response']}")
    
ingest_text("The project deadline is Friday at 5 PM.", "reminders")
```

---

## 🔍 3. Query Memory
**Endpoint:** `GET /query?q=...`

Ask the agent questions based on its stored history.

```python
def ask_question(question):
    params = {"q": question}
    response = requests.get(f"{BASE_URL}/query", params=params)
    
    if response.status_code == 200:
        data = response.json()
        print(f"Q: {data['question']}")
        print(f"A: {data['answer']}")

ask_question("When is the project deadline?")
```

---

## 🧠 4. List Recent Memories
**Endpoint:** `GET /memories`

Retrieves the 50 most recent semantic memory records.

```python
def list_memories():
    response = requests.get(f"{BASE_URL}/memories")
    memories = response.json().get("memories", [])
    
    for m in memories:
        print(f"[{m['id']}] {m['summary'][:60]}... (Impact: {m['importance']})")

list_memories()
```

---

## 🔄 5. Trigger Consolidation
**Endpoint:** `POST /consolidate`

Forces the agent to look for patterns and connections across memories immediately.

```python
def run_consolidation():
    response = requests.post(f"{BASE_URL}/consolidate")
    if response.status_code == 200:
        print("Consolidation successful.")
        print(response.json().get("response"))

run_consolidation()
```

---

## 🗑️ 6. Delete or Clear Data

### Delete a Single Memory
**Endpoint:** `POST /delete`

```python
def delete_memory(memory_id):
    payload = {"memory_id": memory_id}
    requests.post(f"{BASE_URL}/delete", json=payload)
    print(f"Requested deletion of memory #{memory_id}")
```

### Full Factory Reset
**Endpoint:** `POST /clear`

*Warning: This wipes the database and the `./inbox/` folder.*

```python
def factory_reset():
    response = requests.post(f"{BASE_URL}/clear")
    print(response.json().get("message", "System wiped."))
```
