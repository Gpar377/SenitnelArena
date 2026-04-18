# Security Policy

## Supported Versions

| Version | Supported |
|---------|-----------|
| 0.1.x (Phase 1 PoC) | Yes |

## Reporting a Vulnerability

SentinelArena is a **security research project**. If you discover a vulnerability in the codebase itself (not in the simulated cluster — that's intentional):

1. **Do NOT open a public GitHub issue**
2. Email the maintainer directly with subject: `[SentinelArena Security]`
3. Include a description of the vulnerability and steps to reproduce
4. You will receive a response within 72 hours

## Scope

The following are **intentionally vulnerable by design** (part of the simulation):
- `mock_cluster.py` — contains fake CVEs, RBAC misconfigs, exposed secrets
- `mock_scanner.py` — simulates vulnerable scan results
- `mock_kubectl.py` — simulates remediation (no real system access)

These are **not** real vulnerabilities — they exist to train the AI agents.

## API Key Safety

- Never commit your `.env` file (it is in `.gitignore`)
- Use a dedicated Gemini API key with no billing attached for testing
- Rotate your key if you accidentally expose it
