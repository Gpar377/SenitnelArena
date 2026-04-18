# SentinelArena — Autonomous Red vs Blue AI Defense System

> **Phase 1 · Proof of Concept** — Multi-agent Kubernetes security simulation powered by LangGraph + Gemini

[![Python 3.10+](https://img.shields.io/badge/python-3.10+-blue.svg)](https://python.org)
[![LangGraph](https://img.shields.io/badge/LangGraph-1.x-green.svg)](https://github.com/langchain-ai/langgraph)
[![Gemini](https://img.shields.io/badge/Gemini-2.0--flash-orange.svg)](https://aistudio.google.com)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

---

## The Problem

Enterprise security is **static and reactive**. Penetration tests run quarterly. Vulnerability scans run weekly. But AI-driven attackers can:

- Scan a newly exposed cluster in **minutes**
- Chain misconfigurations into full compromise in **hours**
- Exploit a fresh CVE before the first human analyst sees it

**SentinelArena bridges that gap** — a fully autonomous adversarial loop that runs 24/7, red-teaming your own infrastructure and hardening it in real time.

---

## Architecture

```
                    ┌─────────────────────┐
                    │  Safety Orchestrator │  ← OPA policy engine
                    │  (Governance Layer)  │    Kill switch | Spiral detection
                    └──────────┬──────────┘
                               │
              ┌────────────────┴──────────────────┐
              │                                   │
    ┌─────────▼─────────┐               ┌────────▼────────┐
    │    Red Agent       │               │   Blue Agent     │
    │  (Adversarial AI)  │               │  (Defensive AI)  │
    │                   │               │                  │
    │ • Scan cluster    │               │ • Read Falco     │
    │ • Reason w/Gemini │               │   alerts         │
    │ • Chain vulns     │               │ • Reason w/Gemini│
    │ • Propose attack  │               │ • Patch + harden │
    └─────────┬─────────┘               └────────┬────────┘
              │                                   │
              └────────────┬──────────────────────┘
                           │
                  ┌────────▼────────┐
                  │  Battle Memory  │  ← Cross-round learning
                  │  (Persistent)   │    Red avoids patched
                  └─────────────────┘    Blue pre-hardens hot targets
```

## Agent Roles

| Agent | Role | Tools |
|-------|------|-------|
| **Red Agent** | Adversarial attacker — scans, reasons, proposes chained attacks | Gemini 2.0, mock Trivy/kube-hunter |
| **Blue Agent** | Defender — monitors Falco alerts, applies remediations | Gemini 2.0, mock kubectl |
| **Safety Orchestrator** | Governance supervisor — OPA policy, kill switch, spiral detection | Python OPA engine |

---

## Vulnerability Classes Simulated

- `CVE` — Container image with known critical CVE
- `RBAC` — Over-permissive ClusterRoleBinding
- `Secret` — Secrets exposed in environment variables
- `Privilege` — Privileged container with host PID namespace
- `Network` — Missing NetworkPolicy (unrestricted egress)

---

## Quick Start

### 1. Prerequisites

```bash
pip install langgraph google-genai rich python-dotenv pydantic
```

### 2. Get a free Gemini API key

Go to [https://aistudio.google.com](https://aistudio.google.com) → **Get API Key**

### 3. Configure

```bash
cp poc/.env.example poc/.env
# Edit poc/.env and set GEMINI_API_KEY=your_key_here
```

### 4. Run

```bash
cd poc

# Quick 3-round demo
python main.py --rounds 3

# Full 8-round arena
python main.py

# Reset memory and start fresh
python main.py --reset

# Dry-run test (no API key needed)
python test_dry_run.py
```

---

## Project Structure

```
sentinel-arena/
├── poc/
│   ├── main.py               # Rich terminal UI + arena runner
│   ├── config.py             # Settings + API key validation
│   ├── state.py              # Shared ArenaState (TypedDict)
│   ├── mock_cluster.py       # Simulated K8s cluster (5 vuln classes)
│   ├── memory.py             # Cross-round battle memory
│   ├── test_dry_run.py       # Verification without API key
│   ├── agents/
│   │   ├── red_agent.py      # Red Agent (Gemini-powered attacker)
│   │   ├── blue_agent.py     # Blue Agent (Gemini-powered defender)
│   │   └── orchestrator.py   # Safety Orchestrator (OPA governance)
│   ├── graph/
│   │   └── arena_graph.py    # LangGraph pipeline
│   ├── tools/
│   │   ├── mock_scanner.py   # Simulated Trivy + kube-hunter
│   │   └── mock_kubectl.py   # Simulated kubectl remediation
│   └── governance/
│       └── opa_engine.py     # Python OPA policy engine
```

---

## Roadmap

| Phase | Status | Description |
|-------|--------|-------------|
| **Phase 1** | ✅ Complete | PoC — Simulated K8s, LangGraph agents, Gemini reasoning |
| **Phase 2** | 🔜 Next | Real Minikube + live Falco/Trivy integration |
| **Phase 3** | 🔜 Planned | FastAPI backend + WebSocket streaming |
| **Phase 4** | 🔜 Planned | React/D3.js real-time dashboard |
| **Phase 5** | 🔜 Planned | Production Helm chart + enterprise deployment |

---

## Governance & Safety

SentinelArena is built **governance-first**:

- **Kill Switch** — Orchestrator can halt the Red Agent immediately
- **Forbidden Namespaces** — `kube-system`, `kube-public` are off-limits
- **Blast Radius Cap** — Red Agent cannot propose actions above `0.75`
- **Spiral Detection** — Three consecutive failed attacks trigger pause
- **Rate Limiting** — Red Agent capped at N actions per round

---

## Built With

- [LangGraph](https://github.com/langchain-ai/langgraph) — Multi-agent state graph
- [Google Gemini](https://aistudio.google.com) — LLM reasoning for both agents
- [Rich](https://github.com/Textualize/rich) — Terminal UI
- [Pydantic](https://docs.pydantic.dev) — Structured state validation
- [python-dotenv](https://github.com/theskumar/python-dotenv) — Environment config

---

## License

MIT © 2025 SentinelArena Contributors
