# Changelog

All notable changes to SentinelArena will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [Unreleased]

### Planned — Phase 2
- Real Minikube cluster integration
- Live Falco gRPC stream reading
- Live Trivy scan execution
- Real `kubectl` shell command executor

### Planned — Phase 3
- FastAPI backend with WebSocket streaming
- React + D3.js real-time dashboard
- JWT-authenticated API

---

## [0.1.0] — 2025-04-18

### Added
- **Red Agent**: Gemini-powered adversarial LangGraph node. Scans cluster, reasons over unpatched vulnerabilities, proposes chained attack scenarios.
- **Blue Agent**: Gemini-powered defensive LangGraph node. Reads Falco-simulated alerts, applies remediations via mock kubectl.
- **Safety Orchestrator**: Governance node with OPA-style policy enforcement, kill switch, spiral detection, and rate limiting.
- **ArenaState**: Central TypedDict shared across all LangGraph nodes.
- **BattleMemory**: Cross-round persistent learning. Red Agent avoids patched resources; Blue Agent pre-hardens expected targets.
- **Mock Kubernetes Cluster**: 5 pre-loaded vulnerability classes (CVE, RBAC, Secret, Privilege, Network).
- **Mock Scanner**: Simulated Trivy + kube-hunter vulnerability reporting.
- **Mock kubectl**: Simulated remediation commands (rbac_patch, secret_rotation, network_policy, pod_restart, image_update).
- **OPA Engine**: Python-based policy engine with blast radius cap, forbidden namespace enforcement, and escalation guards.
- **Rich Terminal UI**: Live battle feed, color-coded agents, attack surface score bar, round summary table, learning report.
- **CLI**: `--rounds`, `--reset` flags.
- **Dry-run test**: Verifies all module imports and logic without requiring an API key.
