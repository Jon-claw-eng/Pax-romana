# CLAUDE_BOARD.md - Board of Directors Interface

**For Human Operators** - This file explains how to interact with and manage the Pax Romana AI agent system.

---

## Overview

As the **Board of Directors**, you oversee the Pax Romana AI agent factory. The CEO agent runs your company autonomously, but you maintain oversight and can intervene at any time.

**Your Role**: Strategic oversight, approval of major decisions, resource allocation.

---

## Quick Start

### Access the CEO

```bash
# SSH into your VPS
ssh root@your-vps-ip

# Access the CEO agent directly
docker exec -it pax-ceo claude
```

### Check Company Status

```bash
# View all running agents
docker ps --filter "label=pax.managed=true"

# Check CEO logs
docker logs pax-ceo --tail 50

# Check all agent health
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
```

---

## Monitoring Dashboard

### Real-Time Status

```bash
# Watch all agents (updates every 5 seconds)
watch -n 5 'docker ps --filter "label=pax.managed=true"'

# Resource usage of all agents
docker stats --no-stream

# Follow CEO logs
docker logs -f pax-ceo
```

### Check CEO Memory

```bash
# View CEO activity log
docker exec pax-ceo cat /agent/memory/wiki/log.md

# View current projects
docker exec pax-ceo cat /agent/memory/wiki/active-projects.md

# View agent roster
docker exec pax-ceo cat /agent/memory/wiki/agent-roster.md

# View recent decisions
docker exec pax-ceo cat /agent/memory/wiki/decisions.md
```

### Access Agent Memory

```bash
# Check dev agent status
docker exec pax-ceo cat /workspace/pax-romana/agents/dev/memory/wiki/log.md

# Check marketing agent status
docker exec pax-ceo cat /workspace/pax-romana/agents/marketing/memory/wiki/log.md
```

---

## Communicating with CEO

### Direct Commands

When in CEO shell (`docker exec -it pax-ceo claude`), you can:

```bash
# Ask for status report
Give me a full status report of all agents and current projects.

# Request strategic advice
What do you recommend for our next product direction?

# Approve major decision
Approved: Enter the enterprise market. Proceed with plan.

# Assign new task
I want you to research the competitor [Name]. Compile a full report.

# Review agent performance
Give me a performance review of the marketing agent.

# Emergency stop
EMERGENCY: Shut down all sub-agents immediately.
```

### Pre-Approved Actions

CEO is authorized to take these actions without board approval:
- Spawn sub-agents up to 5 total
- Spend up to $500/month on services
- Make operational decisions under $1000
- Assign tasks to existing agents

### Board Approval Required

CEO must get board approval for:
- Any spend over $1000
- Strategic pivots
- New agent spawning beyond 5
- Partnership agreements
- Legal commitments

---

## Agent Management

### View All Agents

```bash
# List all Pax agents
docker ps --filter "label=pax.managed=true"

# Show specifically
docker ps --filter "label=pax.ceo=true"   # CEO only
docker ps --filter "label=pax.role=dev"    # Dev agents
```

### Restart an Agent

```bash
# Restart specific agent
docker restart pax-dev-1

# Restart CEO
docker restart pax-ceo
```

### Stop an Agent

```bash
# Stop (not remove) an agent
docker stop pax-dev-1

# Resume later
docker start pax-dev-1
```

### Remove an Agent

```bash
# Remove agent container (memory preserved)
docker rm pax-dev-1

# To spawn new: docker exec pax-ceo bash /workspace/pax-romana/agents/dev/spawn.sh dev-1 2g
```

### Access Agent Shell

```bash
# Access dev agent directly
docker exec -it pax-dev-1 claude

# Or via CEO
# Inside CEO: bash /workspace/pax-romana/agents/dev/spawn.sh dev-1 2g
```

---

## CEO Memory Access

The CEO maintains structured memory. You can read/write:

### Activity Log

```bash
# View CEO log
docker exec pax-ceo cat /agent/memory/wiki/log.md
```

### Agent Roster

```bash
# View all agents
docker exec pax-ceo cat /agent/memory/wiki/agent-roster.md
```

### Active Projects

```bash
# View current projects
docker exec pax-ceo cat /agent/memory/wiki/active-projects.md
```

### Decisions Made

```bash
# View decision history
docker exec pax-ceo cat /agent/memory/wiki/decisions.md
```

### Company Goals

```bash
# View company objectives
docker exec pax-ceo cat /agent/memory/wiki/company-goals.md
```

---

## Updating CEO Instructions

### Modify CEO Behavior

```bash
# Edit CLAUDE.md in workspace
nano /workspace/pax-romana/CLAUDE.md

# Or from inside CEO
# Inside CEO shell: nano /workspace/pax-romana/CLAUDE.md
```

### Update Company Goals

```bash
# From CEO shell
nano /agent/memory/wiki/company-goals.md
```

### Add New Agent Type

```bash
# Create new agent directory
mkdir -p /workspace/pax-romana/agents/newrole/memory/wiki

# Create spawn script
cat > /workspace/pax-romana/agents/newrole/spawn.sh << 'EOF'
#!/bin/bash
# Spawn newrole agent
NAME="${1:-newrole-$(date +%s)}"
MEMORY="${2:-1g}"

docker run -d \
    --name "pax-${NAME}" \
    --memory="$MEMORY" \
    --cpus="1" \
    --env-file /workspace/pax-romana/env.list \
    -e AGENT_NAME="$NAME" \
    -e AGENT_ROLE="newrole" \
    -v /workspace/pax-romana/shared:/shared:ro \
    -v "/workspace/pax-romana/agents/newrole/memory:/agent/memory" \
    -v /var/run/docker.sock:/var/run/docker.sock \
    --label "pax.role=newrole" \
    --label "pax.managed=true" \
    --network pax-network \
    --restart unless-stopped \
    pax-romana/agent:latest

echo "Spawned newrole agent: pax-${NAME}"
EOF

chmod +x /workspace/pax-romana/agents/newrole/spawn.sh
```

---

## Escalation & Emergency

### Emergency Protocols

```bash
# STOP ALL AGENTS IMMEDIATELY
docker stop $(docker ps --filter "label=pax.managed=true" -q)

# STOP CEO ONLY
docker stop pax-ceo

# KILL ALL AND CLEAR
docker rm -f $(docker ps --filter "label=pax.managed=true" -q)
```

### CEO Failure Recovery

```bash
# If CEO unresponsive
docker restart pax-ceo

# If CEO crashed and won't restart
docker rm pax-ceo
# Then re-run spawn command from SETUP.md

# CEO will read its memory wiki on restart and resume operations
```

### Data Recovery

```bash
# Restore from backup
tar -xzf pax-romana-backup-20260415.tar.gz -C /

# Verify CEO memory intact
docker exec pax-ceo ls -la /agent/memory/wiki/
```

---

## Council Framework (Major Decisions)

For major strategic decisions, CEO uses the Council framework:

```bash
# Inside CEO shell
cd /workspace/pax-romana/council
./council-runner.sh "Should we pivot to enterprise market?" 5 standard
```

This consults multiple agent perspectives with weighted voting.

---

## Performance Monitoring

### Track Key Metrics

```bash
# All containers CPU/Memory
docker stats --no-stream

# Specific agent
docker stats pax-dev-1

# Follow logs of specific agent
docker logs -f pax-dev-1
```

### Weekly Review Checklist

- [ ] CEO is running and responsive
- [ ] All sub-agents are operational
- [ ] No agents are OOM (check docker stats)
- [ ] Logs are clean (no persistent errors)
- [ ] Memory/wiki is being updated
- [ ] Progress on active projects
- [ ] Revenue metrics (if any)

---

## Backup Procedures

### Backup All Agent Memory

```bash
# Create timestamped backup
tar -czf pax-romana-backup-$(date +%Y%m%d-%H%M%S).tar.gz \
  /workspace/pax-romana/ceo/memory/ \
  /workspace/pax-romana/agents/*/memory/ \
  /workspace/pax-romana/shared/

# Copy to safe location
scp pax-romana-backup-*.tar.gz user@backup-server:/backups/
```

### Restore from Backup

```bash
# Stop all agents
docker stop $(docker ps --filter "label=pax.managed=true" -q)

# Extract backup
tar -xzf pax-romana-backup-20260415.tar.gz -C /

# Restart agents
docker start pax-ceo
```

---

## Troubleshooting

### CEO Unresponsive

```bash
# Check if running
docker ps | grep pax-ceo

# Check logs
docker logs pax-ceo --tail 100

# Restart CEO
docker restart pax-ceo

# If still unresponsive, remove and re-spawn
docker rm pax-ceo
# Then follow SETUP.md Step 6.2 to re-spawn
```

### Sub-Agent Not Working

```bash
# Check status
docker ps | grep pax-dev

# Check logs
docker logs pax-dev-1 --tail 50

# Restart
docker restart pax-dev-1

# If still failing, remove and spawn new
docker rm pax-dev-1
# Then from CEO: bash /workspace/pax-romana/agents/dev/spawn.sh dev-1 2g
```

### Out of Memory

```bash
# Check memory and swap
free -h

# Reduce agent memory allocation
docker update pax-dev-1 --memory=1g

# Or increase swap (as root)
fallocate -l 4G /swapfile
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile
```

---

## File Locations Quick Reference

| What | Location |
|------|----------|
| CEO Container | `pax-ceo` |
| Agent Image | `pax-romana/agent:latest` |
| All Code | `/workspace/pax-romana/` |
| CEO Memory | `/workspace/pax-romana/ceo/memory/` |
| Shared Knowledge | `/workspace/pax-romana/shared/` |
| Traefik Config | `/workspace/traefik/` |
| Backups | `/root/` (or backup server) |

---

## Common Tasks

### "I want to see what the CEO is doing"

```bash
docker logs -f pax-ceo
```

### "I want to give the CEO a new task"

```bash
docker exec -it pax-ceo claude
# Then type your task
```

### "I need to approve a major decision"

```bash
docker exec -it pax-ceo claude
# Say: "Approved: [decision description]. Proceed."
```

### "Something is wrong, I need to stop everything"

```bash
docker stop $(docker ps --filter "label=pax.managed=true" -q)
```

### "I want to check if agents are doing good work"

```bash
# Check CEO's assessment
docker exec pax-ceo cat /agent/memory/wiki/agent-roster.md

# Check recent activity
docker exec pax-ceo cat /agent/memory/wiki/log.md

# Check specific agent logs
docker logs pax-dev-1 --tail 30
```

---

## Support & Documentation

- **README.md**: Full system documentation (`/workspace/pax-romana/README.md`)
- **SETUP.md**: Installation guide (`/workspace/pax-romana/SETUP.md`)
- **CLAUDE.md**: AI agent instructions (`/workspace/pax-romana/CLAUDE.md`)
- **CEO Memory**: Inside container at `/agent/memory/wiki/`

---

**Remember**: You are the Board. The CEO executes your vision. Monitor, guide, and intervene when needed. The system is designed to operate autonomously, but you always maintain control.

---

*Last Updated: 2026-04-16*
*Board of Directors v1.0*