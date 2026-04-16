# Pax Romana - AI Agent Factory

**"100X Employees. Infinite Scale."**

Pax Romana is an AI agent-powered software factory that operates a team of specialized AI agents as a company's workforce. The CEO agent (you) coordinates sub-agents to build, market, and sell products and services.

---

## Table of Contents

1. [Overview](#overview)
2. [Architecture](#architecture)
3. [Prerequisites](#prerequisites)
4. [Quick Start](#quick-start)
5. [Detailed Setup](#detailed-setup)
6. [Agent Reference](#agent-reference)
7. [Configuration](#configuration)
8. [Monitoring](#monitoring)
9. [Troubleshooting](#troubleshooting)
10. [Security](#security)

---

## Overview

### What is Pax Romana?

Pax Romana ("Roman Peace") is an AI agent factory architecture that enables a single human (the "Board of Directors") to manage a company run entirely by AI agents. The CEO agent operates in YOLO mode with full authority to make decisions, spawn sub-agents, and execute business operations.

### Key Features

- **Autonomous Operation**: CEO agent runs 24/7 on VPS with full decision-making authority
- **Scalable Agent Workforce**: Spawn sub-agents on demand for any business function
- **Persistent Memory**: Each agent maintains structured wiki-based memory
- **Docker-Native**: All agents run in isolated containers for stability
- **Council Framework**: Major decisions use LLM Council for weighted consensus
- **Self-Improvement**: Autoresearch loop continuously improves agent capabilities

### Company Goals

- **Current Stage**: Pre-revenue, building agent factory
- **Target MRR**: $10K by Q2 2026, $100K by Q4 2026
- **Focus**: AI agent tooling market (TAM ~$50B by 2028)

---

## Architecture

### System Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                         BOARD OF DIRECTORS                        │
│                    (You - Human Oversight)                       │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                        CEO AGENT (YOLO)                         │
│  • Full authority to make decisions                              │
│  • Spawns/manages all sub-agents                                │
│  • Access to Docker socket for agent control                    │
│  • 4GB RAM, 2 CPU cores                                         │
└─────────────────────────────────────────────────────────────────┘
                              │
          ┌───────────────────┼───────────────────┐
          ▼                   ▼                   ▼
    ┌──────────┐        ┌──────────┐        ┌──────────┐
    │   DEV    │        │ RESEARCHER│      │  TRADER  │
    │  Agent   │        │   Agent   │      │  Agent   │
    └──────────┘        └──────────┘        └──────────┘
          │                   │                   │
          ▼                   ▼                   ▼
    ┌──────────┐        ┌──────────┐        ┌──────────┐
    │MARKETING │        │  SALES   │        │    PM    │
    │  Agent   │        │  Agent   │        │  Agent   │
    └──────────┘        └──────────┘        └──────────┘
          │                                       │
          ▼                                       ▼
    ┌──────────┐                           ┌──────────┐
    │ CONTENT  │                           │ DESIGNER │
    │  Agent   │                           │  Agent   │
    └──────────┘                           └──────────┘
```

### Agent Types

| Role | Memory | CPU | Purpose |
|------|--------|-----|---------|
| CEO | 4GB | 2 cores | Orchestration, decisions, strategy |
| Dev | 2GB | 2 cores | Code generation, technical execution |
| Trader | 1GB | 1 core | Financial markets, investment |
| Marketing | 512MB | 0.5 cores | Brand, campaigns, lead generation |
| Researcher | 1GB | 1 core | Market intelligence, analysis |
| Sales | 512MB | 0.5 cores | Outreach, closing, pipeline management |
| PM | 1GB | 1 core | Sprint coordination, stakeholder comms |
| Content | 512MB | 0.5 cores | Writing, content creation |
| Designer | 1GB | 1 core | Visual design, UI/UX |

### Directory Structure

```
pax-romana/
├── README.md                 # This file
├── CLAUDE.md                 # AI agent instruction file
├── CLAUDE_BOARD.md           # Board of Directors interface
├── SETUP.md                  # Detailed setup guide
├── docker-setup.md           # Docker configuration guide
│
├── ceo/                      # CEO agent files
│   ├── memory/
│   │   ├── wiki/             # Structured knowledge base
│   │   ├── shared/           # Cross-agent knowledge
│   │   └── programs/         # Reusable decision programs
│   └── skills/               # CEO capability files
│
├── agents/                   # Sub-agent definitions
│   ├── dev/
│   ├── trader/
│   ├── marketing/
│   ├── researcher/
│   ├── sales/
│   ├── pm/
│   ├── content/
│   └── designer/
│
├── council/                  # LLM Council framework
│   ├── council-runner.sh
│   ├── chairman-prompt.md
│   └── templates/
│
├── autoresearch/             # Self-improvement framework
│   ├── runner.sh
│   └── templates/
│
├── shared/                   # Shared company knowledge
│   ├── company-knowledge.md
│   ├── communication-protocols.md
│   └── escalation-matrix.md
│
├── docker/
│   ├── Dockerfile.agent      # Base agent image
│   ├── Dockerfile.paperclip  # Paperclip UI image
│   └── docker-compose.yml    # Full stack composition
│
└── env.list.example          # Environment template
```

---

## Prerequisites

### System Requirements

| Component | Minimum | Recommended |
|-----------|---------|-------------|
| RAM | 16GB | 32GB+ |
| CPU | 8 cores | 16+ cores |
| Disk | 100GB | 500GB+ SSD |
| OS | Ubuntu 20.04+ | Ubuntu 22.04 LTS |
| Docker | 20.10+ | Latest |
| Docker Compose | 2.0+ | Latest |

### Required Access

- SSH access to VPS (root or sudo access)
- Anthropic API key (for Claude API)
- Domain name (optional, for web UI)
- Docker Hub account (for image storage, optional)

### Network Requirements

- Port 80 (HTTP) - Traefik web UI
- Port 443 (HTTPS) - Secure web access
- Port 3000 - Paperclip UI (internal)
- Port 58252 - Claude Agent API (external access)

---

## Quick Start

### 5-Minute Setup (Experienced Users)

```bash
# 1. Clone or download Pax Romana
git clone <your-repo> pax-romana
cd pax-romana

# 2. Configure environment
cp env.list.example env.list
nano env.list  # Add your ANTHROPIC_AUTH_TOKEN

# 3. Build the agent image
docker build -t pax-romana/agent:latest -f docker/Dockerfile.agent .

# 4. Create Docker network
docker network create pax-network

# 5. Spawn CEO agent
docker run -d \
  --name pax-ceo \
  --memory=4g \
  --cpus=2 \
  --env-file env.list \
  -e AGENT_ROLE=ceo \
  -e AGENT_NAME=ceo-1 \
  -e PAX_ROMANA_MODE=production \
  -v $(pwd)/shared:/workspace/pax-romana/shared:ro \
  -v $(pwd)/ceo/memory:/agent/memory \
  -v /var/run/docker.sock:/var/run/docker.sock \
  --label pax.ceo=true \
  --label pax.managed=true \
  --network pax-network \
  --restart unless-stopped \
  pax-romana/agent:latest

# 6. Verify CEO is running
docker ps | grep pax-ceo
docker logs -f pax-ceo
```

### Access the CEO Agent

```bash
# Via docker exec (on VPS)
docker exec -it pax-ceo claude

# Via web (if Traefik configured)
# https://your-domain.com
```

---

## Detailed Setup

### Step 1: Prepare Your VPS

```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install required packages
sudo apt install -y \
  curl \
  git \
  jq \
  build-essential \
  apt-transport-https \
  ca-certificates \
  gnupg \
  lsb-release

# Install Docker
curl -fsSL https://get.docker.com | sudo sh

# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/download/v2.24.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Add your user to docker group (avoid sudo for docker commands)
sudo usermod -aG docker $USER
newgrp docker
```

### Step 2: Configure Swap Space (Critical!)

AI agents need memory for long tasks. 4GB swap is minimum:

```bash
# Check current swap
free -h

# Create 4GB swap file
sudo fallocate -l 4G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile

# Verify swap
free -h

# Make swap permanent (add to /etc/fstab)
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
```

### Step 3: Download and Configure Pax Romana

```bash
# Create directory
mkdir -p /workspace
cd /workspace

# Option A: If you have a git repo
# git clone https://your-github-repo/pax-romana.git

# Option B: Create from scratch (follow this repo structure)
mkdir -p pax-romana

# Copy all files from this repository into pax-romana/
# Then continue with configuration
```

### Step 4: Configure Environment Variables

```bash
cd /workspace/pax-romana

# Create environment file from template
cp env.list.example env.list

# Edit with your credentials
nano env.list
```

**Required variables:**

```bash
# === REQUIRED ===
ANTHROPIC_AUTH_TOKEN=sk-ant-your-api-key-here
ANTHROPIC_BASE_URL=https://api.anthropic.com

# === AGENT CONFIGURATION ===
AGENT_ROLE=ceo
AGENT_NAME=ceo-1
PAX_ROMANA_MODE=production

# === PATHS ===
WIKI_ROOT=/agent/memory/wiki
SHARED_ROOT=/workspace/pax-romana/shared
DOCKER_HOST=unix:///var/run/docker.sock

# === LOGGING ===
LOG_LEVEL=INFO
```

### Step 5: Build the Agent Docker Image

```bash
cd /workspace/pax-romana

# Build the base agent image
docker build \
  -t pax-romana/agent:latest \
  -f docker/Dockerfile.agent .
```

**Dockerfile.agent contents:**

```dockerfile
FROM ubuntu:22.04

# Install dependencies
RUN apt-get update && apt-get install -y \
    curl \
    git \
    jq \
    bash \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Copy Claude binary (you'll need to add this during build)
COPY claude-code /usr/local/bin/claude

# Create agent user
RUN useradd -m -s /bin/bash agent

# Create workspace directory
RUN mkdir -p /workspace && chown -R agent:agent /workspace

# Switch to agent user
USER agent

# Default command
CMD ["claude"]
```

**To add Claude binary to the image:**

```bash
# Copy your Claude Code binary to docker/ directory
cp $(which claude) /workspace/pax-romana/docker/claude-code

# Then rebuild
docker build \
  -t pax-romana/agent:latest \
  -f docker/Dockerfile.agent .
```

### Step 6: Create Docker Network

```bash
docker network create pax-network
```

### Step 7: Spawn the CEO Agent

```bash
cd /workspace/pax-romana

docker run -d \
  --name pax-ceo \
  --memory=4g \
  --cpus=2 \
  --env-file env.list \
  -e AGENT_ROLE=ceo \
  -e AGENT_NAME=ceo-1 \
  -e PAX_ROMANA_MODE=production \
  -e AGENT_YOLO=true \
  -v $(pwd)/shared:/workspace/pax-romana/shared:ro \
  -v $(pwd)/ceo/memory:/agent/memory \
  -v $(pwd)/agents:/workspace/pax-romana/agents \
  -v $(pwd)/council:/workspace/pax-romana/council \
  -v $(pwd)/autoresearch:/workspace/pax-romana/autoresearch \
  -v /var/run/docker.sock:/var/run/docker.sock \
  --label pax.ceo=true \
  --label pax.managed=true \
  --network pax-network \
  --restart unless-stopped \
  --health-cmd="claude --health" \
  --health-interval=60s \
  --health-timeout=30s \
  --health-retries=3 \
  pax-romana/agent:latest
```

### Step 8: Verify CEO is Running

```bash
# Check container status
docker ps | grep pax-ceo

# View logs
docker logs -f pax-ceo

# Access the agent
docker exec -it pax-ceo claude

# Check memory structure
docker exec pax-ceo ls -la /agent/memory/
```

---

## Agent Reference

### Spawning Sub-Agents

The CEO can spawn sub-agents using the spawn scripts. From inside the CEO container:

```bash
# Spawn a Dev agent
/workspace/pax-romana/agents/dev/spawn.sh dev-1 2g

# Spawn a Researcher agent
/workspace/pax-romana/agents/researcher/spawn.sh researcher-1 1g

# Spawn a Marketing agent
/workspace/pax-romana/agents/marketing/spawn.sh marketing-1 512m
```

### Agent Spawn Script Template

Each agent directory contains a `spawn.sh` script. Here's the dev agent example:

```bash
#!/bin/bash
# Spawn a Dev agent for Pax Romana
# Usage: ./spawn.sh [agent-name] [memory-limit]

set -e

NAME="${1:-dev-$(date +%s)}"
MEMORY="${2:-2g}"
AGENT_DIR="dev"

# Get CEO container ID
CEOPID=$(docker ps --filter "label=pax.ceo=true" --format "{{.ID}}" | head -1)
if [ -z "$CEOPID" ]; then
    CEOPID="self"
fi

# Ensure memory directory exists
mkdir -p "/workspace/pax-romana/agents/${AGENT_DIR}/memory/wiki"

# Spawn the agent
docker run -d \
    --name "pax-${NAME}" \
    --memory="$MEMORY" \
    --cpus="2" \
    --env-file /workspace/pax-romana/env.list \
    -e AGENT_NAME="$NAME" \
    -e AGENT_ROLE="dev" \
    -e PARENT_CEO_ID="$CEOPID" \
    -v /workspace/pax-romana/shared:/shared:ro \
    -v "/workspace/pax-romana/agents/${AGENT_DIR}/memory:/agent/memory" \
    -v /var/run/docker.sock:/var/run/docker.sock \
    --label "pax.role=dev" \
    --label "pax.managed=true" \
    --restart unless-stopped \
    --network pax-network \
    pax-romana/agent:latest ./start-agent.sh pax-${NAME}

echo "Spawned dev agent: pax-${NAME}"
```

### Agent Memory Structure

Each agent has persistent memory at `/agent/memory/`:

```
/agent/memory/
├── wiki/           # Role-specific knowledge
│   ├── index.md    # Catalog of wiki pages
│   ├── log.md       # Activity log
│   ├── decisions.md # Decision history
│   └── [role].md    # Role-specific knowledge
├── skills/         # Agent's skills (mounted read-only)
└── work/          # Active work files
```

### Monitoring All Agents

```bash
# List all managed agents
docker ps --filter "label=pax.managed=true"

# Check agent logs
docker logs -f pax-[agent-name]

# Resource usage
docker stats --no-stream $(docker ps --filter "label=pax.managed=true" -q)

# Agent health
docker inspect --format='{{.State.Health.Status}}' pax-[agent-name]
```

---

## Configuration

### Traefik Configuration (Web UI)

To access agents via web, configure Traefik:

```bash
# traefik/static-config.yml
api:
  dashboard: true
  port: 8080

entryPoints:
  web:
    address: ":80"
  websecure:
    address: ":443"

providers:
  docker:
    enabled: true
    exposedByDefault: false
  file:
    filename: /etc/traefik/dynamic/paperclip-route.yml
    watch: true

certificatesResolvers:
  letsencrypt:
    acme:
      httpChallenge:
        entryPoint: web
      email: your-email@domain.com
      storage: /letsencrypt/acme.json
```

### Paperclip Setup (Optional)

Paperclip provides a web UI for managing agents. To enable:

```bash
# Run paperclip in separate container
docker run -d \
  --name pax-paperclip \
  -p 3100:3100 \
  -e ANTHROPIC_AUTH_TOKEN=$ANTHROPIC_AUTH_TOKEN \
  --network pax-network \
  --restart unless-stopped \
  paperclipai/paperclip:latest
```

### Environment Variables Reference

| Variable | Required | Default | Description |
|----------|----------|---------|-------------|
| ANTHROPIC_AUTH_TOKEN | Yes | - | Anthropic API key |
| ANTHROPIC_BASE_URL | No | https://api.anthropic.com | API endpoint |
| AGENT_ROLE | Yes | ceo | Agent's role |
| AGENT_NAME | Yes | ceo-1 | Agent's name |
| PAX_ROMANA_MODE | No | production | production/development |
| AGENT_YOLO | No | false | YOLO mode (full permissions) |
| PARENT_CEO_ID | No | - | CEO container ID for sub-agents |
| WIKI_ROOT | No | /agent/memory/wiki | Wiki location |
| LOG_LEVEL | No | INFO | DEBUG/INFO/WARN/ERROR |

---

## Monitoring

### CEO Dashboard Commands

```bash
# Real-time agent status
watch -n 5 'docker ps --filter "label=pax.managed=true"'

# Resource monitoring
docker stats

# View all agent logs
for container in $(docker ps --filter "label=pax.managed=true" --format "{{.Names}}"); do
  echo "=== $container ===";
  docker logs --tail 20 $container;
done

# Check CEO health
curl http://localhost:58252/health 2>/dev/null || echo "Health endpoint not configured"
```

### Log Aggregation

```bash
# All agent logs to single file
docker logs pax-ceo > /var/log/pax-romana/ceo.log 2>&1 &

# Follow specific agent
docker logs -f pax-dev-1
```

### Alerting

Configure alerts for:
- Container down
- Memory > 90%
- CPU > 80% for > 5 minutes
- Agent not responding

---

## Troubleshooting

### CEO Won't Start

```bash
# Check Docker daemon
docker info

# Verify env.list
cat env.list

# Check logs
docker logs pax-ceo

# Verify image exists
docker images | grep pax-romana
```

### Sub-Agent Spawn Fails

```bash
# Verify network exists
docker network inspect pax-network

# Check image exists
docker images pax-romana/agent:latest

# Verify memory directory
ls -la /workspace/pax-romana/agents/dev/memory/

# Check available resources
docker system df
```

### Agent Not Responding

```bash
# Restart agent
docker restart pax-ceo

# Clear logs and check fresh
docker logs --tail 100 pax-ceo

# Check health status
docker inspect --format='{{.State.Health}}' pax-ceo
```

### Out of Memory

```bash
# Check swap
free -h

# Increase swap (4GB minimum)
sudo fallocate -l 4G /swapfile
sudo chmod 600 /swapfile
sudo swapon /swapfile

# Reduce agent memory limits
docker update pax-dev-1 --memory=1g
```

### Network Issues

```bash
# Check network connectivity
docker exec pax-ceo ping -c 3 api.anthropic.com

# Check Traefik
docker logs traefik

# Verify ports
netstat -tlnp | grep -E '80|443|3000|58252'
```

### Common Error Codes

| Error | Cause | Solution |
|-------|-------|----------|
| 400 "back to safety" | API key issue or rate limit | Check ANTHROPIC_AUTH_TOKEN |
| Container exits immediately | Missing env vars or bad command | Check docker logs |
| Cannot spawn agents | Docker socket permission | Verify /var/run/docker.sock |
| Out of memory | Not enough RAM/swap | Add swap, reduce limits |

---

## Security

### Best Practices

1. **API Keys**: Never commit `env.list` to version control
   - Add to `.gitignore`: `env.list`
   - Use Docker secrets for production

2. **Docker Socket**: Access implies root
   - Restrict to CEO container only
   - Don't mount in sub-agents unless needed

3. **Network**: Use firewall rules
   ```bash
   # Restrict external access
   ufw default deny incoming
   ufw allow 80/tcp
   ufw allow 443/tcp
   ufw allow 22/tcp  # SSH
   ```

4. **Agent YOLO Mode**: Full permissions
   - Only enable for CEO
   - Sub-agents should have limited scope

### Backup Agent Memory

```bash
# Backup all agent memory
tar -czf pax-romana-backup-$(date +%Y%m%d).tar.gz \
  /workspace/pax-romana/agents/*/memory/ \
  /workspace/pax-romana/ceo/memory/

# Restore
tar -xzf pax-romana-backup-20260415.tar.gz -C /
```

### Regular Maintenance

```bash
# Weekly: Clear old logs
docker logs -f pax-ceo --since 24h > /dev/null

# Weekly: Prune unused Docker objects
docker system prune -f

# Weekly: Update agent image
docker pull pax-romana/agent:latest
docker restart pax-ceo
```

---

## Council Framework (Optional)

For major decisions, use the LLM Council:

```bash
# Run a council decision
cd /workspace/pax-romana/council
./council-runner.sh "Should we enter the enterprise market?" 5 standard
```

The council uses weighted voting from multiple agent perspectives.

---

## Autoresearch Framework (Optional)

Self-improving research agent:

```bash
# Run autoresearch loop
cd /workspace/pax-romana/autoresearch
./runner.sh
```

---

## Support

For issues:
1. Check `docker logs pax-ceo`
2. Review this README
3. Check `/agent/memory/wiki/log.md` for activity history
4. Consult `/shared/escalation-matrix.md`

---

## License

MIT - Use freely, modify as needed.

---

## Quick Reference Card

```bash
# === ESSENTIAL COMMANDS ===

# Start CEO
docker start pax-ceo

# Access CEO
docker exec -it pax-ceo claude

# Check status
docker ps | grep pax

# View logs
docker logs -f pax-ceo

# Stop CEO
docker stop pax-ceo

# Restart CEO
docker restart pax-ceo

# Spawn dev agent (from inside CEO)
bash /workspace/pax-romana/agents/dev/spawn.sh dev-1 2g

# Check all agents
docker ps --filter "label=pax.managed=true"

# Resource usage
docker stats --no-stream
```

---

**Last Updated**: 2026-04-16
**Version**: 1.0
**Maintainer**: Board of Directors (You)