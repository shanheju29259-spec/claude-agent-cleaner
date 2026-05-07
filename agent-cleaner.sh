#!/bin/bash
# agent-cleaner.sh — One-shot cleanup of cache, log, temp, and OS junk files
# Usage: bash agent-cleaner.sh <target_directory> [--dry-run]
set -uo pipefail

TARGET="${1:-.}"
DRY_RUN="${2:-}"
TARGET="$(cd "$TARGET" 2>/dev/null && pwd || echo "$TARGET")"

DELETED=0
ERRORS=0

log()  { echo "[clean] $*"; }
skip() { echo "[skip]  $*"; }

do_rm() {
    local path="$1"
    if [ "$DRY_RUN" = "--dry-run" ]; then
        skip "(dry-run) would remove: $path"
        return
    fi
    if rm -rf "$path" 2>/dev/null; then
        DELETED=$((DELETED+1))
        log "removed: $path"
    else
        ERRORS=$((ERRORS+1))
        echo "[ERR]  failed to remove: $path" >&2
    fi
}

# Validate target
if [ ! -d "$TARGET" ]; then
    echo "Error: '$TARGET' is not a directory" >&2
    exit 1
fi

# Exclude .git/ from all searches
FIND_EXCLUDE="-not -path '*/.git/*'"

echo "Agent-Cleaner: scanning $TARGET"
echo ""

# 1. __pycache__ directories (recursive)
while IFS= read -r -d '' d; do
    do_rm "$d"
done < <(find "$TARGET" -not -path "*/.git/*" -type d -name "__pycache__" -print0 2>/dev/null)

# 2. Standalone .pyc files
while IFS= read -r -d '' f; do
    do_rm "$f"
done < <(find "$TARGET" -not -path "*/.git/*" -type f -name "*.pyc" -print0 2>/dev/null)

# 3. .log files (recursive)
while IFS= read -r -d '' f; do
    do_rm "$f"
done < <(find "$TARGET" -not -path "*/.git/*" -type f -name "*.log" -print0 2>/dev/null)

# 4. .zip files (likely temp downloads from crawlers) — skip skills/ (user keeps plugin zips there)
while IFS= read -r -d '' f; do
    do_rm "$f"
done < <(find "$TARGET" -not -path "*/.git/*" -not -path "*/skills/*" -type f -name "*.zip" -print0 2>/dev/null)

# 5. .tmp files
while IFS= read -r -d '' f; do
    do_rm "$f"
done < <(find "$TARGET" -not -path "*/.git/*" -type f -name "*.tmp" -print0 2>/dev/null)

# 6. Python tool caches
for cache_dir in ".pytest_cache" ".mypy_cache" ".ruff_cache" ".hypothesis" "__pypackages__"; do
    while IFS= read -r -d '' d; do
        do_rm "$d"
    done < <(find "$TARGET" -not -path "*/.git/*" -maxdepth 4 -type d -name "$cache_dir" -print0 2>/dev/null)
done
# egg-info (pattern match)
while IFS= read -r -d '' d; do
    do_rm "$d"
done < <(find "$TARGET" -not -path "*/.git/*" -maxdepth 4 -type d -name "*.egg-info" -print0 2>/dev/null)

# 7. Node/JS caches
while IFS= read -r -d '' d; do
    do_rm "$d"
done < <(find "$TARGET" -not -path "*/.git/*" -maxdepth 3 -type d -name ".cache" -print0 2>/dev/null)

# 8. OS junk files
for junk in ".DS_Store" "Thumbs.db" "desktop.ini"; do
    while IFS= read -r -d '' f; do
        do_rm "$f"
    done < <(find "$TARGET" -not -path "*/.git/*" -type f -name "$junk" -print0 2>/dev/null)
done

# 9. Remove empty directories left behind (but NOT the target itself or .git)
find "$TARGET" -mindepth 1 -not -path "*/.git/*" -type d -empty -delete 2>/dev/null

echo ""
echo "Agent-Cleaner: done. removed=$DELETED errors=$ERRORS"
