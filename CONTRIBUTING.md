# Contributing to SentinelArena

Thank you for your interest in contributing! SentinelArena is an open research project building toward production-ready autonomous AI security.

---

## How to Contribute

### Reporting Bugs
- Open an issue using the **Bug Report** template
- Include your Python version, OS, and the full error traceback

### Suggesting Features
- Open an issue using the **Feature Request** template
- Phase 2+ features (real Minikube, Falco, dashboard) are especially welcome

### Submitting Pull Requests

1. Fork the repository
2. Create a feature branch: `git checkout -b feat/your-feature-name`
3. Make your changes
4. Run the dry-run test: `python poc/test_dry_run.py`
5. Commit with a descriptive message following [Conventional Commits](https://www.conventionalcommits.org/)
6. Open a Pull Request against `main`

---

## Commit Message Format

```
<type>(<scope>): <short description>

Types: feat | fix | docs | test | chore | refactor | perf
Scopes: agents | graph | state | memory | tools | governance | main | config
```

Examples:
```
feat(agents): add Red Agent chain-of-thought reasoning step
fix(main): resolve Windows cp1252 encoding error in banner
docs(readme): add Phase 2 architecture diagram
test(dry_run): add network policy validation test case
```

---

## Development Setup

```bash
git clone https://github.com/Gpar377/SenitnelArena.git
cd SenitnelArena/poc
pip install -r requirements.txt
cp .env.example .env
# Add your GEMINI_API_KEY to .env
python test_dry_run.py    # verify setup
python main.py --rounds 3 # run the arena
```

---

## Code Style
- PEP 8 with 4-space indentation
- Type hints on all public functions
- Docstrings on all modules, classes, and public functions
- No bare `except:` — always specify the exception type

---

## License
By contributing, you agree your contributions will be licensed under the MIT License.
