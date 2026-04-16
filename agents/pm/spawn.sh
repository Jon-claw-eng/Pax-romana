#!/bin/bash
# Spawn a pm agent for Pax Romana
# Usage: ./spawn.sh [agent-name] [memory-limit]

set -e

NAME="${1:-pm-$(date +%s)}"
MEMORY="${2:-1g}"
AGENT_DIR="pm"

# Get CEO container ID if running
CEOPID=$(docker ps --filter "label=pax.ceo=true" --format "{{.ID}}" | head -1)
if [ -z "$CEOPID" ]; then
    CEOPID="self"
fi

# Ensure memory directory exists
mkdir -p "/workspace/pax-romana/agents/${AGENT_DIR}/memory/wiki"

# Spawn the pm agent
docker run -d \
    --name "pax-${NAME}" \
    --memory="$MEMORY" \
    --cpus="1" \
    --env-file /workspace/pax-romana/env.list \
    -e AGENT_NAME="$NAME" \
    -e AGENT_ROLE="pm" \
    -e PARENT_CEO_ID="$CEOPID" \
    -v /workspace/pax-romana/shared:/shared:ro \
    -v "/workspace/pax-romana/agents/${AGENT_DIR}/memory:/agent/memory" \
    -v /var/run/docker.sock:/var/run/docker.sock \
    --label "pax.role=pm" \
    --label "pax.managed=true" \
    --restart unless-stopped \
    --network pax-network \
    pax-romana/agent:latest ./start-agent.sh pax-${NAME}

echo "Spawned pm agent: pax-${NAME}"
echo "Memory: $MEMORY, CPU: 1 core"
echo "Logs: docker logs -f pax-${NAME}"
