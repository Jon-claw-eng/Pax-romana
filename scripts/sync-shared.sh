#!/bin/bash
# sync-shared.sh - Synchronize shared knowledge across all agents
# This script merges agent learnings into the shared knowledge base

set -e

SHARED_DIR="/workspace/pax-romana/shared"
AGENTS_DIR="/workspace/pax-romana/agents"
CEO_DIR="/workspace/pax-romana/ceo"

echo "=========================================="
echo "PAX ROMANA - SHARED KNOWLEDGE SYNC"
echo "=========================================="
echo ""

# Ensure shared directories exist
mkdir -p "$SHARED_DIR"/{learnings,memos,updates}

SYNC_COUNT=0

# Sync from each agent's shared memory
for agent_dir in "$AGENTS_DIR"/*/; do
    AGENT_NAME=$(basename "$agent_dir")
    AGENT_SHARED="$agent_dir/memory/shared"

    if [ -d "$AGENT_SHARED" ]; then
        echo "Checking $AGENT_NAME..."

        # Find new memos
        for memo in "$AGENT_SHARED"/*.md 2>/dev/null; do
            if [ -f "$memo" ]; then
                MEMO_NAME=$(basename "$memo")

                # Copy to shared if newer or doesn't exist
                if [ ! -f "$SHARED_DIR/memos/$MEMO_NAME" ] || \
                   [ "$memo" -nt "$SHARED_DIR/memos/$MEMO_NAME" ]; then
                    cp "$memo" "$SHARED_DIR/memos/$MEMO_NAME"
                    echo "  Synced: $MEMO_NAME"
                    SYNC_COUNT=$((SYNC_COUNT + 1))
                fi
            fi
        done
    fi
done

# Sync CEO learnings
if [ -d "$CEO_DIR/memory/shared" ]; then
    echo "Checking CEO..."

    for memo in "$CEO_DIR/memory/shared"/*.md 2>/dev/null; do
        if [ -f "$memo" ]; then
            MEMO_NAME=$(basename "$memo")
            if [ ! -f "$SHARED_DIR/memos/$MEMO_NAME" ] || \
               [ "$memo" -nt "$SHARED_DIR/memos/$MEMO_NAME" ]; then
                cp "$memo" "$SHARED_DIR/memos/$MEMO_NAME"
                echo "  Synced: $MEMO_NAME"
                SYNC_COUNT=$((SYNC_COUNT + 1))
            fi
        fi
    done
fi

# Update shared index
cat > "$SHARED_DIR/index.md" << EOF
# Shared Knowledge Base

## Overview
Central repository of knowledge shared across all agents.

## Memos
$(ls -1 "$SHARED_DIR/memos"/*.md 2>/dev/null | while read f; do
    echo "- $(basename "$f"): $(head -1 "$f" | sed 's/^# //')"
done || echo "No memos yet")

## Learnings
$(ls -1 "$SHARED_DIR/learnings"/*.md 2>/dev/null | while read f; do
    echo "- $(basename "$f"): $(head -1 "$f" | sed 's/^# //')"
done || echo "No learnings yet")

## Updates
$(ls -1 "$SHARED_DIR/updates"/*.md 2>/dev/null | while read f; do
    echo "- $(basename "$f"): $(head -1 "$f" | sed 's/^# //')"
done || echo "No updates yet")

---
*Last synced: $(date '+%Y-%m-%d %H:%M')*
EOF

echo ""
echo "=========================================="
echo "SYNC COMPLETE"
echo "=========================================="
echo "Items synced: $SYNC_COUNT"
echo "Shared index: $SHARED_DIR/index.md"
echo ""
