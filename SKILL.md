---
name: agent-cleaner
description: Use when the user wants to clean up junk/cache files from their project directory — __pycache__, .log, .zip, .tmp, .pyc, pytest/mypy/ruff caches, .egg-info, OS junk (.DS_Store, Thumbs.db) — or says "clean up", "clear cache", "tidy up", "remove junk files", or "deep clean"
---

# Agent-Cleaner

## Overview

One-shot cleanup of cache, log, temp, and OS junk files from a project directory. Preserves all important source files, configs, and data.

## When to Use

- User says "clean up", "clear cache", "tidy", "remove junk"
- After running crawlers, scrapers, or system scripts that leave artifacts
- Before committing code or sharing a project directory
- When disk space is cluttered with build/cache debris

**When NOT to use:** Git-managed changes, dependency updates, or code refactoring.

## What Gets Removed

| Category | Targets |
|----------|---------|
| Python cache | `__pycache__/`, `*.pyc`, `*.egg-info/` |
| Tool caches | `.pytest_cache/`, `.mypy_cache/`, `.ruff_cache/`, `.hypothesis/` |
| Log files | `*.log` |
| Temp downloads | `*.zip` (skips `skills/` — user keeps plugin zips there) |
| Temp files | `*.tmp` |
| Node cache | `.cache/` |
| OS junk | `.DS_Store`, `Thumbs.db`, `desktop.ini` |
| Empty dirs | Any empty directory left behind after cleanup |

## Quick Reference

```bash
# Dry run (preview what will be deleted)
bash agent-cleaner.sh /path/to/project --dry-run

# Clean for real
bash agent-cleaner.sh /path/to/project

# Clean current directory
bash agent-cleaner.sh .
```

**IMPORTANT:** Always confirm the target path with the user before running. Never run on `~` or `/` without explicit approval.

## How It Works

1. Recursively finds and removes all `__pycache__/` directories
2. Removes standalone `.pyc` files
3. Removes `.log`, `.zip`, `.tmp` files recursively (`.zip` skips `skills/`)
4. Removes Python tool caches (pytest, mypy, ruff, egg-info)
5. Removes Node/JS `.cache/` directories
6. Removes OS junk (`.DS_Store`, `Thumbs.db`, `desktop.ini`)
7. Cleans up any empty directories left behind

## Safety Rules

- **Never delete** source code, config files, data files, or `.git/`
- **Always show** what was removed (report each item)
- **Support dry-run** mode: `--dry-run` flag shows what would be deleted without touching anything
- **Confirm path** before running — show the user the target directory
- **Report summary** at end: total removed, total errors

## Common Mistakes

- Running without confirming the target path — always ask first
- `.zip` under `skills/` is already excluded; other `.zip` files outside skills/ are still removed — warn if any look important
- Running on directories with intentional `.log` files — some projects keep log directories; ask if unsure

## Integration

When invoked as a skill:
1. Ask the user which directory to clean (default: current working directory)
2. Offer dry-run first: "Want me to preview what will be removed?"
3. Run cleanup
4. Show summary of what was removed
