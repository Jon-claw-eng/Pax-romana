#!/bin/bash
# Autoresearch Runner - Self-Evolving Agent Improvement Loop
# Usage: ./runner.sh [topic] [iterations]
#
# This runs a research → analyze → improve → document cycle
# that makes agents progressively better at their jobs.

set -e

TOPIC="${1:-agent-capabilities}"
ITERATIONS="${2:-3}"
AGENT_NAME="autoresearch-$(date +%s)"
AGENT_DIR="/workspace/pax-romana/autoresearch"
OUTPUT_DIR="$AGENT_DIR/output/$(date +%Y%m%d-%H%M%S)"

mkdir -p "$OUTPUT_DIR"

echo "=========================================="
echo "PAX ROMANA AUTORESEARCH LOOP"
echo "=========================================="
echo ""
echo "Topic: $TOPIC"
echo "Iterations: $ITERATIONS"
echo "Output: $OUTPUT_DIR"
echo ""

# ============================================
# AUTORESEARCH FRAMEWORK
#
# The loop:
# 1. RESEARCH: Gather data on what works
# 2. ANALYZE: Find patterns, what's broken
# 3. IMPROVE: Update skills, scripts, processes
# 4. DOCUMENT: Log learnings for future agents
# ============================================

for i in $(seq 1 $ITERATIONS); do
    echo "=========================================="
    echo "ITERATION $i/$ITERATIONS"
    echo "=========================================="
    echo ""

    ITER_DIR="$OUTPUT_DIR/iteration-$i"
    mkdir -p "$ITER_DIR"

    # ---- PHASE 1: RESEARCH ----
    echo "[PHASE 1] RESEARCH"
    echo "-------------------"

    echo "Analyzing agent performance logs..."

    # Gather data from all agents
    declare -A AGENT_DATA

    for container in $(docker ps --filter "label=pax.managed=true" --format "{{.Names}}"); do
        ROLE=$(echo "$container" | sed 's/pax-\([a-z]*\)-.*/\1/')

        echo "  Collecting data from: $container ($ROLE)"

        # Get recent logs
        LOGS=$(docker logs "$container" --tail 100 2>&1 | tail -50)

        # Get memory wiki state
        WIKI_STATE=$(docker exec "$container" find /agent/memory/wiki -type f -name "*.md" 2>/dev/null | wc -l)

        # Get task completion rate (from log.md)
        TASK_COMPLETED=$(docker exec "$container" grep -c "COMPLETE:" /agent/memory/wiki/log.md 2>/dev/null || echo "0")
        TASK_FAILED=$(docker exec "$container" grep -c "FAILED:" /agent/memory/wiki/log.md 2>/dev/null || echo "0")

        AGENT_DATA[$container]="logs:$LOGS:wiki:$WIKI_STATE:tasks_completed:$TASK_COMPLETED:tasks_failed:$TASK_FAILED"

        echo "    - Wiki pages: $WIKI_STATE"
        echo "    - Tasks completed: $TASK_COMPLETED"
        echo "    - Tasks failed: $TASK_FAILED"
    done

    echo ""

    # ---- PHASE 2: ANALYZE ----
    echo "[PHASE 2] ANALYZE"
    echo "-------------------"

    # Query Researcher agent for market context
    RESEARCHER=$(docker ps --filter "label=pax.role=researcher" --format "{{.Names}}" | head -1)

    if [ -n "$RESEARCHER" ]; then
        echo "Consulting Researcher agent..."
        MARKET_INSIGHT=$(docker exec "$RESEARCHER" claude --print "Analyze current AI agent tooling market.
Focus on: What are top performers doing differently?
What new capabilities are emerging?
Provide 3 specific insights we should act on.
Format as bullet points." 2>/dev/null | head -20 || echo "Researcher unavailable")
        echo "$MARKET_INSIGHT" > "$ITER_DIR/market-insight.md"
    fi

    # Analyze agent-specific issues
    echo "Analyzing agent performance patterns..."

    # Build analysis report
    cat > "$ITER_DIR/analysis.md" << 'EOF'
# Iteration Analysis

## Agent Performance Review

EOF

    for container in $(docker ps --filter "label=pax.managed=true" --format "{{.Names}}"); do
        ROLE=$(echo "$container" | sed 's/pax-\([a-z]*\)-.*/\1/')

        cat >> "$ITER_DIR/analysis.md" << EOF

### $container ($ROLE)

EOF

        # Check for failure patterns
        FAILED=$(docker exec "$container" grep "FAILED:" /agent/memory/wiki/log.md 2>/dev/null | tail -5 || echo "")

        if [ -n "$FAILED" ]; then
            echo "**Recent Failures:**" >> "$ITER_DIR/analysis.md"
            echo "$FAILED" | while read line; do
                echo "- $line" >> "$ITER_DIR/analysis.md"
            done
        else
            echo "No recent failures detected." >> "$ITER_DIR/analysis.md"
        fi

        # Check for blockers
        BLOCKERS=$(docker exec "$container" grep "BLOCKER:" /agent/memory/wiki/log.md 2>/dev/null | tail -3 || echo "")

        if [ -n "$BLOCKERS" ]; then
            echo "**Active Blockers:**" >> "$ITER_DIR/analysis.md"
            echo "$BLOCKERS" | while read line; do
                echo "- $line" >> "$ITER_DIR/analysis.md"
            done
        fi
    done

    # Generate recommendations
    echo ""
    echo "[PHASE 3] IMPROVE"
    echo "------------------"

    # Run improvement recommendations
    IMPROVEMENTS=""

    for container in $(docker ps --filter "label=pax.managed=true" --format "{{.Names}}" 2>/dev/null); do
        ROLE=$(echo "$container" | sed 's/pax-\([a-z]*\)-.*/\1/')

        echo "Generating improvements for $container..."

        IMPROVEMENT=$(docker exec "$container" claude --print "You are improving your own capabilities.

Review your performance:
- What mistakes did you make this week?
- What skills gaps did you encounter?
- What would make you more effective?

Provide 3 SPECIFIC, ACTIONABLE improvements to your skills file at /agent/skills/[role]-improvements.md

Format:
## Week $(date +%Y-%m-%d) Improvements

### What to do differently
1. [Specific action]
2. [Specific action]
3. [Specific action]

### New capabilities to develop
1. [Skill]
2. [Skill]
3. [Skill]

### Resources needed
- [What you need]
" 2>/dev/null | head -40 || echo "Could not generate improvements")

        echo "$IMPROVEMENT" > "$ITER_DIR/improvement-$container.md"
        echo "  Saved to $ITER_DIR/improvement-$container.md"
    done

    # ---- PHASE 4: DOCUMENT ----
    echo ""
    echo "[PHASE 4] DOCUMENT"
    echo "------------------"

    # Create iteration summary
    cat > "$ITER_DIR/summary.md" << EOF
# Autoresearch Iteration $i Summary

**Date**: $(date '+%Y-%m-%d %H:%M')
**Topic**: $TOPIC
**Agents Analyzed**: $(docker ps --filter "label=pax.managed=true" --format "{{.Names}}" | wc -l)

## Key Findings

$(cat "$ITER_DIR/analysis.md" | grep -A 100 "## Agent Performance")

## Recommendations

$(cat "$ITER_DIR/improvement-"*.md 2>/dev/null | head -50 || echo "See individual agent improvement files")

## Next Steps

1. Review improvements with CEO
2. Apply agreed improvements to agent skills
3. Schedule follow-up in 1 week

EOF

    echo "Summary saved to: $ITER_DIR/summary.md"
    echo ""
    echo "Iteration $i complete."
    echo ""
done

# ============================================
# FINAL REPORT
# ============================================

echo "=========================================="
echo "AUTORESEARCH COMPLETE"
echo "=========================================="
echo ""
echo "Full reports at: $OUTPUT_DIR/"
echo ""
echo "Quick summary of iterations:"
for i in $(seq 1 $ITERATIONS); do
    ITER_DIR="$OUTPUT_DIR/iteration-$i"
    if [ -f "$ITER_DIR/summary.md" ]; then
        echo ""
        echo "--- Iteration $i ---"
        head -15 "$ITER_DIR/summary.md"
    fi
done

echo ""
echo "=========================================="
echo "RECOMMENDED ACTIONS"
echo "=========================================="
echo ""
echo "1. Review $OUTPUT_DIR/ for full details"
echo "2. CEO should read each agent's improvement file"
echo "3. Apply approved improvements to skills"
echo "4. Next autoresearch run in 1 week"
echo ""

# Create master learnings file
cat > "$AGENT_DIR/learnings.md" << 'EOF'
# Autoresearch Master Learnings

## Purpose
This file accumulates cross-agent learnings from all autoresearch iterations.

## Format
- Date
- What we learned
- Which agent(s) it affects
- Action taken

---
EOF

cat "$OUTPUT_DIR"/iteration-*/summary.md 2>/dev/null | grep -B5 -A15 "Key Findings" | head -50 >> "$AGENT_DIR/learnings.md"

echo "Learnings added to: $AGENT_DIR/learnings.md"
echo ""
echo "=========================================="
