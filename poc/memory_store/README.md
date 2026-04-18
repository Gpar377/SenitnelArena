# memory_store

This directory holds the persistent battle memory JSON file generated at runtime.

**`battle_memory.json`** is created automatically when `main.py` runs.  
It stores cross-round learning including:

- What vulnerabilities Red Agent has already exploited
- What resources Blue Agent has already patched
- Score trajectories over all rounds
- Adaptive context that improves agent decisions each run

The file is excluded from git (see `.gitignore`) since it is generated runtime data.

To reset it, run:
```bash
python main.py --reset
```
