#!/bin/bash
# init-agent-wiki.sh - Initialize wiki structure for all agents
# Run this once when setting up Pax Romana
#
# Usage: bash scripts/init-agent-wiki.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PAX_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

AGENTS_DIR="$PAX_ROOT/agents"
CEO_DIR="$PAX_ROOT/ceo"

echo "=========================================="
echo "INITIALIZING WIKI STRUCTURES"
echo "=========================================="
echo ""
echo "Root: $PAX_ROOT"
echo ""

# Function to create wiki for an agent
init_agent_wiki() {
    local AGENT_DIR="$1"
    local ROLE="$2"

    mkdir -p "$AGENT_DIR/memory/wiki"
    mkdir -p "$AGENT_DIR/memory/shared"
    mkdir -p "$AGENT_DIR/memory/work"

    # Skip if already initialized (has index.md)
    if [ -f "$AGENT_DIR/memory/wiki/index.md" ]; then
        echo "  $ROLE: Already initialized, skipping"
        return
    fi

    echo "  $ROLE: Creating wiki structure..."

    # Create index
    cat > "$AGENT_DIR/memory/wiki/index.md" << EOF
# $ROLE Agent Wiki

## Pages
- [log.md](./log.md) - Activity log
- [knowledge.md](./knowledge.md) - Role knowledge
- [tasks.md](./tasks.md) - Current tasks
- [decisions.md](./decisions.md) - Decisions
- [improvements.md](./improvements.md) - Self-improvement

## Quick Commands
\`\`\`bash
# View log
cat /agent/memory/wiki/log.md

# Add entry
echo "[$(date '+%Y-%m-%d %H:%M')] TYPE: Details" >> /agent/memory/wiki/log.md
\`\`\`

---
*Last updated: $(date '+%Y-%m-%d %H:%M')*
EOF

    # Create log
    cat > "$AGENT_DIR/memory/wiki/log.md" << EOF
# $ROLE Activity Log

Format: \`[YYYY-MM-DD HH:MM] TYPE: Details\`

## Types
- START, TASK, DECISION, ISSUE, RESOLVED, REVIEW, ALERT

---

## Entries

[$(date '+%Y-%m-%d %H:%M')] START: $ROLE agent initialized

EOF

    # Create knowledge
    cat > "$AGENT_DIR/memory/wiki/knowledge.md" << EOF
# $ROLE Knowledge Base

## Role Summary
$ROLE agent for Pax Romana.

## Core Responsibilities
See: /agent/skills/${ROLE}-core.md

## Key Learnings

## Contacts
- CEO: pax-ceo

## Notes

---
*Last updated: $(date '+%Y-%m-%d %H:%M')*
EOF

    # Create tasks
    cat > "$AGENT_DIR/memory/wiki/tasks.md" << EOF
# $ROLE Tasks

## Active Tasks

| ID | Task | Status | Priority | Assigned |
|----|------|--------|----------|----------|

## Completed

| ID | Task | Completed | Result |
|----|------|-----------|--------|

---
*Last updated: $(date '+%Y-%m-%d %H:%M')*
EOF

    # Create decisions
    cat > "$AGENT_DIR/memory/wiki/decisions.md" << EOF
# $ROLE Decision History

## Decisions Made

| Date | Decision | Rationale | Outcome |
|------|----------|-----------|---------|

---
*Last updated: $(date '+%Y-%m-%d %H:%M')*
EOF

    # Create improvements
    cat > "$AGENT_DIR/memory/wiki/improvements.md" << EOF
# Self-Improvement Log

## Week $(date '+%Y-%m-%d')

### What to do differently
1.

### New capabilities to develop
1.

### Resources needed
-

---
*Last updated: $(date '+%Y-%m-%d %H:%M')*
EOF

    echo "    ✓ $ROLE wiki initialized"
}

# Initialize CEO wiki
echo "Initializing CEO wiki..."
init_agent_wiki "$CEO_DIR" "CEO"

# Initialize all agent wikis
echo ""
echo "Initializing agent wikis..."
for role in dev trader marketing researcher sales pm content designer; do
    init_agent_wiki "$AGENTS_DIR/$role" "$role"
done

echo ""
echo "=========================================="
echo "DONE"
echo "=========================================="
echo ""
echo "Wiki structures created at:"
echo "  CEO: $CEO_DIR/memory/wiki/"
echo "  Agents: $AGENTS_DIR/*/memory/wiki/"
echo ""
echo "Each wiki has: index, log, knowledge, tasks, decisions, improvements"
echo ""
