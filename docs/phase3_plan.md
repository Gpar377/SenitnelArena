# Phase 3 Plan — FastAPI Backend + WebSocket Streaming

## Objective

Add a real-time API layer so the arena battle feed can be consumed by a dashboard, 
a monitoring system, or any external client.

---

## Architecture

```
                    Browser / Dashboard
                           │
                    WebSocket (ws://)
                           │
              ┌────────────▼────────────┐
              │      FastAPI Server      │
              │   (arena_api.py)         │
              │                         │
              │  GET  /status            │
              │  GET  /history           │
              │  POST /start             │
              │  POST /stop              │
              │  WS   /ws/live           │ ← streams ArenaEvents in real-time
              └────────────┬────────────┘
                           │
                  LangGraph Arena Runner
                  (runs in background thread)
```

---

## API Endpoints

### `POST /arena/start`
Start a new arena run.
```json
Request:  { "rounds": 5, "reset_memory": false }
Response: { "arena_id": "uuid", "status": "started", "initial_score": 87.0 }
```

### `GET /arena/status`
Current arena state.
```json
{
  "round": 3,
  "max_rounds": 5,
  "attack_surface_score": 52.0,
  "kill_switch": false,
  "status": "running"
}
```

### `POST /arena/stop`
Trigger kill switch.
```json
Response: { "status": "stopped", "final_score": 52.0 }
```

### `GET /arena/history`
Full battle history from memory.
```json
{
  "rounds": [...],
  "score_timeline": [...],
  "red_learned": [...],
  "blue_learned": [...]
}
```

### `WebSocket /ws/live`
Real-time ArenaEvent stream. Client receives one JSON message per event:
```json
{
  "timestamp": "2025-04-18T09:00:00",
  "round": 3,
  "agent": "red",
  "event_type": "propose_attack",
  "message": "[RED] Proposed attack → SECRET on default/db-deployment",
  "data": { ... }
}
```

---

## Implementation Sketch

```python
# arena_api.py
from fastapi import FastAPI, WebSocket
from fastapi.middleware.cors import CORSMiddleware
import asyncio, threading, queue

app = FastAPI(title="SentinelArena API")
app.add_middleware(CORSMiddleware, allow_origins=["*"])

event_queue: queue.Queue = queue.Queue()

@app.websocket("/ws/live")
async def live_feed(websocket: WebSocket):
    await websocket.accept()
    while True:
        try:
            event = event_queue.get_nowait()
            await websocket.send_json(event)
        except queue.Empty:
            await asyncio.sleep(0.1)

@app.post("/arena/start")
async def start_arena(rounds: int = 5, reset_memory: bool = False):
    # Run arena in a background thread, pump events into event_queue
    threading.Thread(
        target=_run_arena_thread,
        args=(rounds, reset_memory, event_queue),
        daemon=True
    ).start()
    return {"status": "started"}
```

---

## Dependencies to Add

```
fastapi>=0.110.0
uvicorn>=0.27.0
websockets>=12.0
```

---

## Phase 3 Checklist

- [ ] `poc/arena_api.py` — FastAPI app with all endpoints
- [ ] `poc/arena_runner.py` — Thread-safe arena runner that emits to queue
- [ ] `poc/websocket_handler.py` — WebSocket event broadcaster
- [ ] Update `requirements.txt` with FastAPI deps
- [ ] Add `run_api.bat` / `run_api.sh` launchers
- [ ] Postman collection for API testing
- [ ] Basic HTML test client for WebSocket
