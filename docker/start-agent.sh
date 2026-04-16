#!/bin/bash
# start-agent.sh - Entry point for spawned Pax Romana agents
# This script initializes an agent when its container starts

set -e

AGENT_NAME="${1:-unknown}"
AGENT_ROLE="${AGENT_ROLE:-unknown}"

echo "=========================================="
echo "PAX ROMANA AGENT STARTING"
echo "=========================================="
echo "Agent Name: $AGENT_NAME"
echo "Agent Role: $AGENT_ROLE"
echo "Container ID: $(hostname)"
echo "=========================================="

# Create required directories if they don't exist
mkdir -p /agent/memory/{wiki,shared,programs,work}
mkdir -p /agent/skills

# Initialize wiki index if empty
if [ ! -f /agent/memory/wiki/index.md ]; then
    cat > /agent/memory/wiki/index.md << 'EOF'
# Agent Wiki Index

## Pages
- [log.md](./log.md) - Activity log
- [decisions.md](./decisions.md) - Decision history
- [tasks.md](./tasks.md) - Current tasks
- [knowledge.md](./knowledge.md) - Role-specific knowledge

---
*Last updated: $(date '+%Y-%m-%d %H:%M')*
EOF
fi

# Initialize log if empty
if [ ! -f /agent/memory/wiki/log.md ]; then
    cat > /agent/memory/wiki/log.md << 'EOF'
# Activity Log

## Chronological Log

Format: `[YYYY-MM-DD HH:MM] TYPE: Details`

---
EOF
fi

# Initialize decisions if empty
if [ ! -f /agent/memory/wiki/decisions.md ]; then
    cat > /agent/memory/wiki/decisions.md << 'EOF'
# Decision History

## Decisions Made

| Date | Decision | Rationale | Outcome |
|------|----------|-----------|---------|

---
EOF
fi

# Initialize tasks if empty
if [ ! -f /agent/memory/wiki/tasks.md ]; then
    cat > /agent/memory/wiki/tasks.md << 'EOF'
# Current Tasks

## Active Tasks

| ID | Task | Status | Priority | Assigned |
|----|------|--------|----------|----------|

## Completed Tasks

| ID | Task | Completed | Result |
|----|------|-----------|--------|

---
EOF
fi

# Initialize knowledge if empty
if [ ! -f /agent/memory/wiki/knowledge.md ]; then
    cat > /agent/memory/wiki/knowledge.md << 'EOF'
# Role Knowledge Base

## About This Role

[Document role-specific knowledge, best practices, and learnings here]

## Skills
- [List of capabilities]

## Tools
- [Tools available to this agent]

## Contacts
- CEO: pax-ceo

## Notes

---
*Last updated: $(date '+%Y-%m-%d %H:%M')*
EOF
fi

# Log agent startup
echo "[$(date '+%Y-%m-%d %H:%M')] START: Agent $AGENT_NAME ($AGENT_ROLE) container started" >> /agent/memory/wiki/log.md

# ===========================================
# MCP Server Setup
# ===========================================
echo ""
echo "Configuring MCP servers for $AGENT_ROLE..."

# Copy MCP config if it exists
if [ -f /workspace/pax-romana/mcp.json ]; then
    cp /workspace/pax-romana/mcp.json /home/agent/.mcp.json
    chown agent:agent /home/agent/.mcp.json
    echo "  MCP config loaded from /workspace/pax-romana/mcp.json"
fi

# Role-specific MCP servers
case "$AGENT_ROLE" in
    dev)
        # GitHub MCP for code operations
        if ! claude mcp list 2>/dev/null | grep -q github; then
            claude mcp add github --transport http https://api.githubcopilot.com/mcp/ 2>/dev/null || true
        fi
        # Filesystem MCP for workspace
        if ! claude mcp list 2>/dev/null | grep -q filesystem; then
            claude mcp add filesystem -- npx -y @modelcontextprotocol/server-filesystem /workspace 2>/dev/null || true
        fi
        echo "  Dev MCP tools: GitHub, Filesystem"
        ;;

    marketing|content|sales)
        # Web search
        if ! claude mcp list 2>/dev/null | grep -q web-search; then
            claude mcp add web-search -- npx -y duckduckgo-mcp-server 2>/dev/null || true
        fi
        echo "  Marketing MCP tools: Web Search"
        ;;

    researcher)
        # Web search for research
        if ! claude mcp list 2>/dev/null | grep -q web-search; then
            claude mcp add web-search -- npx -y duckduckgo-mcp-server 2>/dev/null || true
        fi
        echo "  Researcher MCP tools: Web Search"
        ;;

    trader)
        # Could add financial data MCPs here
        echo "  Trader MCP tools: (configure as needed)"
        ;;

    ceo)
        # CEO gets broad access
        if ! claude mcp list 2>/dev/null | grep -q github; then
            claude mcp add github --transport http https://api.githubcopilot.com/mcp/ 2>/dev/null || true
        fi
        if ! claude mcp list 2>/dev/null | grep -q web-search; then
            claude mcp add web-search -- npx -y duckduckgo-mcp-server 2>/dev/null || true
        fi
        echo "  CEO MCP tools: GitHub, Web Search"
        ;;
esac

echo ""
echo "Agent initialization complete."
echo "Wiki root: /agent/memory/wiki"
echo ""
echo "MCP servers available:"
claude mcp list 2>/dev/null | grep -E "^\s+[a-z]" || echo "  (none configured)"
echo ""

# Check if this is CEO or sub-agent
if [ "$AGENT_ROLE" = "ceo" ]; then
    echo "CEO mode: Full authority enabled (YOLO)"
    echo "Starting Claude in YOLO mode..."
    exec claude --yolo
else
    echo "Sub-agent mode: Operating under CEO direction"
    echo "Starting Claude..."
    exec claude
fi
