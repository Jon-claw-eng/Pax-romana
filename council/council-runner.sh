#!/bin/bash
# Council Runner - Pax Romana Decision Making Framework
# Usage: ./council-runner.sh "Question?" [num-agents] [mode]
# Modes: standard, conservative, aggressive

set -e

QUESTION="$1"
NUM_AGENTS="${2:-5}"
MODE="${3:-standard}"

if [ -z "$QUESTION" ]; then
    echo "Usage: ./council-runner.sh \"Question?\" [num-agents] [mode]"
    echo "Example: ./council-runner.sh \"Should we pivot to enterprise?\" 5 standard"
    echo ""
    echo "Modes:"
    echo "  standard    - Balanced decision making"
    echo "  conservative - Err on side of caution"
    echo "  aggressive  - Willing to take bigger risks"
    exit 1
fi

COUNCIL_DIR="/workspace/pax-romana/council"
OUTPUT_DIR="/workspace/pax-romana/council/decisions/$(date +%Y%m%d-%H%M%S)"
TEMPLATES_DIR="$COUNCIL_DIR/templates"
TEMPLATE_FILE="$TEMPLATES_DIR/agent-vote-template.md"
CHAIRMAN_PROMPT="$COUNCIL_DIR/chairman-prompt.md"

mkdir -p "$OUTPUT_DIR"

# Scoring weights by mode
case "$MODE" in
    conservative)
        THRESHOLD=0.6
        WEIGHT_MODIFIER=0.8
        ;;
    aggressive)
        THRESHOLD=0.5
        WEIGHT_MODIFIER=1.2
        ;;
    *)
        THRESHOLD=0.55
        WEIGHT_MODIFIER=1.0
        ;;
esac

echo "=========================================="
echo "PAX ROMANA COUNCIL - DECISION REQUEST"
echo "=========================================="
echo ""
echo "Question: $QUESTION"
echo "Council Size: $NUM_AGENTS agents"
echo "Mode: $MODE"
echo "Threshold: $(echo "$THRESHOLD * 100" | bc)%"
echo "Output: $OUTPUT_DIR"
echo ""
echo "Assembling council..."
echo ""

# Save question
echo "$QUESTION" > "$OUTPUT_DIR/question.txt"

# Get available sub-agents (exclude CEO)
AGENTS=$(docker ps --filter "label=pax.managed=true" --format "{{.Names}}" | grep -v pax-ceo | head "$NUM_AGENTS")

if [ -z "$AGENTS" ]; then
    echo "WARNING: No sub-agents available. Using CEO as sole council member."
    AGENTS="pax-ceo"
    NUM_AGENTS=1
fi

AGENT_LIST=($AGENTS)
NUM_ACTUAL=${#AGENT_LIST[@]}

echo "Council members: ${AGENT_LIST[*]}"
echo ""

# Role weights based on expertise
declare -A ROLE_WEIGHTS=(
    ["dev"]=2.0
    ["trader"]=2.0
    ["researcher"]=1.5
    ["marketing"]=1.5
    ["sales"]=1.5
    ["pm"]=1.0
    ["content"]=1.0
    ["designer"]=1.0
)

declare -A VOTES
declare -A REASONS
declare -A WEIGHTS

TOTAL_WEIGHT=0
MAX_POSSIBLE=0

# Collect votes from each agent
for AGENT in "${AGENT_LIST[@]}"; do
    echo "Consulting $AGENT..."

    # Extract role from agent name (e.g., "pax-dev-1" -> "dev")
    ROLE=$(echo "$AGENT" | sed 's/pax-\([a-z]*\)-.*/\1/')

    # Get base weight and apply mode modifier
    BASE_WEIGHT=${ROLE_WEIGHTS[$ROLE]:-1.0}
    WEIGHT=$(echo "$BASE_WEIGHT * $WEIGHT_MODIFIER" | bc)
    WEIGHTS[$AGENT]=$WEIGHT
    MAX_POSSIBLE=$(echo "$MAX_POSSIBLE + ($WEIGHT * 5)" | bc)

    # Query the agent for their vote
    # Using docker exec to have the agent analyze and respond
    VOTE_RESPONSE=$(docker exec "$AGENT" claude --print "You are a member of the Pax Romana council.
Review this question from your role as $ROLE and provide your vote.

Question: $QUESTION

Respond with ONLY this format (no other text):
VOTE: [AGREE/DISAGREE/ABSTAIN]
CONFIDENCE: [1-5]
REASONING: [2-3 sentences max]" 2>/dev/null || echo "VOTE: ABSTAIN
CONFIDENCE: 1
REASONING: Agent unavailable")

    # Parse response
    VOTE=$(echo "$VOTE_RESPONSE" | grep "^VOTE:" | sed 's/VOTE: //' | tr -d ' ')
    CONFIDENCE=$(echo "$VOTE_RESPONSE" | grep "^CONFIDENCE:" | sed 's/CONFIDENCE: //' | tr -d ' ')
    REASONING=$(echo "$VOTE_RESPONSE" | grep "^REASONING:" | sed 's/REASONING: //')

    # Handle parse failures
    if [ -z "$VOTE" ]; then VOTE="ABSTAIN"; fi
    if [ -z "$CONFIDENCE" ]; then CONFIDENCE=1; fi
    if [ -z "$REASONING" ]; then REASONING="No reasoning provided"; fi

    VOTES[$AGENT]=$VOTE
    REASONS[$AGENT]=$REASONING

    # Calculate weighted score
    case "$VOTE" in
        AGREE)
            WEIGHTED_SCORE=$(echo "$WEIGHT * $CONFIDENCE" | bc)
            ;;
        DISAGREE)
            WEIGHTED_SCORE=$(echo "$WEIGHT * $CONFIDENCE * -0.5" | bc)
            ;;
        *)
            WEIGHTED_SCORE=0
            ;;
    esac

    TOTAL_WEIGHT=$(echo "$TOTAL_WEIGHT + $WEIGHTED_SCORE" | bc)

    echo "  Vote: $VOTE (confidence: $CONFIDENCE, weight: $WEIGHT)"

    # Save individual vote
    cat > "$OUTPUT_DIR/vote-${AGENT}.md" << EOF
# Vote: $AGENT

**Role**: $ROLE
**Question**: $QUESTION

**Vote**: $VOTE
**Confidence**: $CONFIDENCE
**Weight**: $WEIGHT
**Weighted Score**: $WEIGHTED_SCORE

## Reasoning
$REASONING

---
*Voted at: $(date '+%Y-%m-%d %H:%M')*
EOF
done

echo ""
echo "=========================================="
echo "COUNCIL RESULTS"
echo "=========================================="
echo ""

# Calculate final score
PERCENTAGE=$(echo "scale=2; ($TOTAL_WEIGHT / $MAX_POSSIBLE) * 100" | bc)

# Determine decision
PASS_THRESHOLD=$(echo "$MAX_POSSIBLE * $THRESHOLD" | bc)

if (( $(echo "$TOTAL_WEIGHT > 0" | bc -l) )) && [ "$(echo "$TOTAL_WEIGHT > $PASS_THRESHOLD" | bc -l)" = "1" ]; then
    DECISION="APPROVED"
elif (( $(echo "$TOTAL_WEIGHT < 0" | bc -l) )) && [ "$(echo "$TOTAL_WEIGHT < (-1 * $PASS_THRESHOLD)" | bc -l)" = "1" ]; then
    DECISION="REJECTED"
else
    DECISION="DEFERRED"
fi

# Calculate confidence based on agreement
CONFIDENCE=$(echo "scale=0; $PERCENTAGE" | bc)

# Generate summary
echo "Weighted Score: $TOTAL_WEIGHT / $MAX_POSSIBLE"
echo "Approval: $PERCENTAGE%"
echo ""
echo "DECISION: $DECISION"
echo "Confidence: $CONFIDENCE%"
echo ""

# Check if needs board approval
SPENDING_CHECK=$(echo "$QUESTION" | grep -iE "spend|cost|budget|buy|\$[0-9]" || true)
STRATEGIC_CHECK=$(echo "$QUESTION" | grep -iE "pivot|acquire|partner|exit|fire|hiring" || true)

if [ -n "$SPENDING_CHECK" ] || [ -n "$STRATEGIC_CHECK" ]; then
    echo "⚠️  This decision may require BOARD APPROVAL"
    echo "   Flag for board review before execution"
fi

# Save final decision
cat > "$OUTPUT_DIR/decision.md" << EOF
# Council Decision

**Question**: $QUESTION
**Date**: $(date '+%Y-%m-%d %H:%M')
**Mode**: $MODE
**Council Size**: $NUM_ACTUAL agents

## Vote Summary

| Agent | Role | Vote | Confidence | Weight | Weighted |
|-------|------|------|------------|--------|----------|
$(for AGENT in "${AGENT_LIST[@]}"; do
    ROLE=$(echo "$AGENT" | sed 's/pax-\([a-z]*\)-.*/\1/')
    echo "| $AGENT | $ROLE | ${VOTES[$AGENT]} | ${WEIGHTS[$AGENT]} | $(echo "${WEIGHTS[$AGENT]} * ${CONFIDENCE:-1}" | bc) |"
done)

**Total Weighted Score**: $TOTAL_WEIGHT / $MAX_POSSIBLE
**Approval**: $PERCENTAGE%

## Decision

**DECISION**: $DECISION
**Confidence**: $CONFIDENCE%

## Summary

The council has $DECISION this proposal with $CONFIDENCE% confidence.

EOF

echo "Full decision saved to: $OUTPUT_DIR/decision.md"
echo "Individual votes saved to: $OUTPUT_DIR/"
echo ""
echo "=========================================="
