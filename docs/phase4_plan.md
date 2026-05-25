# Phase 4 Plan — React Dashboard + D3.js Visualization

## Objective

Build a real-time visual dashboard that makes the arena battle tangible — 
something you can show in a 30-second demo and people immediately understand what's happening.

---

## Dashboard Layout

```
┌─────────────────────────────────────────────────────────────────┐
│  SentinelArena                          Round: 3/5   [STOP]     │
├────────────────────┬────────────────────┬───────────────────────┤
│                    │                    │                        │
│  ATTACK SURFACE    │  SCORE TIMELINE    │   LIVE BATTLE FEED    │
│  SCORE             │  (D3 line chart)   │                        │
│                    │                    │  [RED] Scanned: 5      │
│       52/100       │  87─72─57─52       │  vulns found          │
│  ████████░░░░░░░   │         ╲          │                        │
│  [IMPROVING]       │          ╲         │  [OPA] ALLOW | blast  │
│                    │           ╲        │  radius: 0.45          │
│                    │            ╲       │                        │
│                    │             ─      │  [BLU] Patched         │
│                    │                    │  db-deployment         │
├────────────────────┴────────────────────┤                        │
│                                         │  [SYS] Round 3 done   │
│    CLUSTER MAP (D3 force graph)         │  Score: 57 → 52       │
│                                         │                        │
│  [pod]──[secret]   [rbac]──[pod]        └────────────────────────┤
│     ↑attacked         ↑patched          │  OPA DECISIONS        │
│  [network]──[cve]                       │  ALLOW: 2  DENY: 1    │
│                                         │                        │
└─────────────────────────────────────────┴────────────────────────┘
```

---

## Tech Stack

| Component | Tech |
|-----------|------|
| Framework | React 18 + TypeScript |
| Build | Vite |
| Real-time | WebSocket (native) |
| Charts | D3.js v7 |
| Styling | Tailwind CSS |
| State | Zustand |

---

## Key Components

### `ScoreGauge.tsx`
Animated circular gauge showing attack surface score 0-100.
Color: red (>70) → yellow (>40) → green (<40).

### `ScoreTimeline.tsx`
D3 line chart showing score across all rounds.
Animated path drawing as new data arrives via WebSocket.

### `ClusterMap.tsx`
D3 force-directed graph showing:
- Nodes = pods/services/roles
- Red nodes = currently under attack
- Green nodes = patched
- Grey nodes = unpatched but not targeted

### `BattleFeed.tsx`
Real-time log of ArenaEvents, color coded by agent.
Auto-scrolls, max 100 entries.

### `OpaPanel.tsx`
Donut chart: ALLOW vs DENY decisions.
Running total per session.

---

## Phase 4 Checklist

- [ ] Initialize Vite + React + TypeScript project in `dashboard/`
- [ ] Configure Tailwind CSS dark theme
- [ ] `useArenaWebSocket.ts` — custom hook managing WS connection
- [ ] `useArenaStore.ts` — Zustand store for arena state
- [ ] `ScoreGauge.tsx` — animated SVG gauge
- [ ] `ScoreTimeline.tsx` — D3 line chart
- [ ] `ClusterMap.tsx` — D3 force graph
- [ ] `BattleFeed.tsx` — live event log
- [ ] `OpaPanel.tsx` — decision donut chart
- [ ] `ArenaControls.tsx` — Start / Stop / Reset buttons calling FastAPI
- [ ] Responsive layout (desktop first)
- [ ] WebSocket reconnect logic (exponential backoff)
- [ ] Demo mode — replay a pre-recorded battle (no API key needed)
