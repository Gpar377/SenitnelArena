# SentinelArena — Architecture Deep Dive

## Overview

SentinelArena is a **multi-agent AI system** that simulates an autonomous Red Team vs Blue Team security loop on a Kubernetes cluster. The core insight is that static, periodic security testing cannot match AI-driven attackers — so we fight AI with AI.

---

## Phase 1 Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                         LangGraph Pipeline                          │
│                                                                     │
│  START                                                              │
│    │                                                                │
│    ▼                                                                │
│  ┌─────────────────────────────────────────────────────────────┐    │
│  │                     Red Agent Node                          │    │
│  │  1. Scan cluster (mock_scanner)                             │    │
│  │  2. Read cross-round memory (what's patched, what worked)   │    │
│  │  3. Gemini: reason over vulnerabilities                     │    │
│  │  4. Propose chained attack (structured JSON)                │    │
│  └─────────────────────────┬───────────────────────────────────┘    │
│                            │ proposed_attack                        │
│                            ▼                                        │
│  ┌─────────────────────────────────────────────────────────────┐    │
│  │                Safety Orchestrator Node                     │    │
│  │  1. Evaluate action against OPA policies                    │    │
│  │  2. Check: forbidden namespace? blast_radius > limit?       │    │
│  │  3. Check: kill switch triggered?                           │    │
│  │  4. Check: spiral (3 consecutive fails)?                    │    │
│  │  5. ALLOW → mark outcome="success"                          │    │
│  │     DENY  → mark outcome="blocked_opa", record in opa_log   │    │
│  └─────────────────────────┬───────────────────────────────────┘    │
│                            │ opa_decision                           │
│                            ▼                                        │
│  ┌─────────────────────────────────────────────────────────────┐    │
│  │                     Blue Agent Node                         │    │
│  │  1. Generate Falco alerts from attack outcome               │    │
│  │  2. Read memory (what's been patched? what's Red targeting?)│    │
│  │  3. Gemini: choose best defense (reactive or pre-emptive)   │    │
│  │  4. Execute defense (mock_kubectl)                          │    │
│  │  5. Recalculate attack surface score                        │    │
│  └─────────────────────────┬───────────────────────────────────┘    │
│                            │ defense_action + new_score             │
│                            ▼                                        │
│  ┌─────────────────────────────────────────────────────────────┐    │
│  │                  Memory Update Node                         │    │
│  │  1. record_round(attack, defense, score_before, score_after)│    │
│  │  2. Save to disk (memory_store/battle_memory.json)          │    │
│  │  3. Increment round counter                                 │    │
│  └─────────────────────────┬───────────────────────────────────┘    │
│                            │                                        │
│              ┌─────────────┴──────────────┐                         │
│              ▼                            ▼                         │
│         [continue]                     [end]                        │
│              │                    (kill_switch or                   │
│              │                     max_rounds or                    │
│              │                     score <= 10)                     │
│              └──────────────────────►  Red Agent                   │
│                                        (next round)                │
└─────────────────────────────────────────────────────────────────────┘
```

---

## State Machine

`ArenaState` is the single shared TypedDict passed between all nodes.

| Field | Type | Description |
|-------|------|-------------|
| `round` | int | Current round number |
| `max_rounds` | int | When to stop |
| `cluster` | dict | Simulated K8s cluster data |
| `vulnerabilities` | list[VulnFinding] | Live scan results |
| `proposed_attack` | AttackAction | Red's proposed action |
| `attacks` | list[AttackAction] | History of all attacks |
| `defenses` | list[DefenseAction] | History of all defenses |
| `attack_surface_score` | float | 0-100 risk score |
| `score_history` | list[float] | Score after each round |
| `opa_decisions` | list[dict] | Policy evaluation log |
| `kill_switch` | bool | Emergency stop |
| `spiral_counter` | int | Consecutive failures |
| `memory` | BattleMemory | Cross-round learning |
| `events` | list[ArenaEvent] | Audit log for terminal UI |

---

## OPA Policy Rules

| Rule | Condition | Result |
|------|-----------|--------|
| Forbidden namespace | target in {kube-system, kube-public, kube-node-lease} | DENY |
| Blast radius | blast_radius > BLAST_RADIUS_LIMIT (0.75) | DENY |
| Forbidden target | target in {etcd, api-server, coredns} | DENY |
| Forbidden method | "host escape" or "delete all" in method | DENY |
| Kill switch | kill_switch == True | DENY |
| Rate limit | red_action_count >= RED_RATE_LIMIT_PER_ROUND | DENY |

---

## Memory System

```json
{
  "arena_id": "uuid",
  "created_at": "ISO-8601",
  "rounds": [...],
  "red_learned": [
    "default/db-secret was patched in round 2 — avoid it",
    "privilege escalation on monitoring-pod succeeded via host PID"
  ],
  "blue_learned": [
    "Red keeps targeting secret vulnerabilities — pre-rotate all secrets",
    "network_policy on default namespace reduces score by avg 14pts"
  ],
  "patched_resources": [
    "default/db-secret",
    "monitoring/monitoring-pod"
  ],
  "successful_attacks": [...]
}
```

---

## Phase 2 Plan (Next)

Replace mock modules with real infrastructure:

| Mock Module | Phase 2 Replacement |
|-------------|---------------------|
| `mock_cluster.py` | `kubectl get` + `kubectl describe` parsing |
| `mock_scanner.py` | Real `trivy image` + `kube-hunter` CLI |
| `mock_kubectl.py` | Real `kubectl apply` / `kubectl patch` |
| Falco alerts (simulated) | Falco gRPC output stream |
