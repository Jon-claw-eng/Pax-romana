# SETUP.md - Complete Setup Guide

**Version**: 1.0
**Last Updated**: 2026-04-16

This guide provides detailed, step-by-step instructions for setting up Pax Romana on a VPS.

---

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [VPS Preparation](#vps-preparation)
3. [Clone Repository](#clone-repository)
4. [Configure Environment](#configure-environment)
5. [Build Docker Images](#build-docker-images)
6. [Start Traefik](#start-traefik)
7. [Spawn CEO Agent](#spawn-ceo-agent)
8. [Verify Installation](#verify-installation)
9. [Configure Web Access](#configure-web-access)
10. [Next Steps](#next-steps)

---

## Prerequisites

### Hardware Requirements

| Resource | Minimum | Recommended |
|----------|---------|-------------|
| RAM | 16GB | 32GB+ |
| CPU | 8 cores | 16+ cores |
| Disk | 100GB | 500GB+ SSD |
| Swap | 4GB | 8GB |

### Software Requirements

- **OS**: Ubuntu 20.04+ (22.04 LTS recommended)
- **Docker**: 20.10+
- **Docker Compose**: 2.0+
- **Git**: Any recent version
- **curl**: For downloading files

### Access Requirements

- SSH access to VPS with sudo privileges
- Anthropic API key (get at https://console.anthropic.com)
- Domain name (optional, for web UI)

---

## VPS Preparation

### Step 1.1: Update System

```bash
# SSH into your VPS
ssh root@your-vps-ip

# Update system packages
apt update && apt upgrade -y

# Install essential packages
apt install -y \
  curl \
  git \
  jq \
  bash \
  ca-certificates \
  gnupg \
  lsb-release \
  unzip \
  wget
```

### Step 1.2: Install Docker

```bash
# Remove old Docker versions (if any)
apt remove -y docker docker-engine docker.io containerd runc || true

# Install dependencies
apt install -y \
  apt-transport-https \
  ca-certificates \
  curl \
  gnupg \
  lsb-release

# Add Docker GPG key
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

# Add Docker repository
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null

# Install Docker
apt update
apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

# Verify Docker installed
docker --version

# Enable Docker on boot
systemctl enable docker
```

### Step 1.3: Install Docker Compose

```bash
# Install Docker Compose v2
curl -L "https://github.com/docker/compose/releases/download/v2.24.0/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
chmod +x /usr/local/bin/docker-compose

# Verify
docker-compose --version
```

### Step 1.4: Configure Docker Socket

```bash
# Allow Docker socket access
chmod 666 /var/run/docker.sock

# Add docker group (if doesn't exist)
groupadd docker || true
usermod -aG docker $USER

# Test Docker
docker run hello-world
```

### Step 1.5: Configure Swap Space (CRITICAL)

AI agents need memory for long context windows and complex reasoning.

```bash
# Check current swap
free -h
swapon --show

# If no swap or less than 4GB, create/expand
# Create 4GB swap file
fallocate -l 4G /swapfile
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile

# Verify
free -h
swapon --show

# Make permanent (add to fstab)
echo '/swapfile none swap sw 0 0' >> /etc/fstab

# Set swappiness (for better memory management)
sysctl vm.swappiness=10
echo 'vm.swappiness=10' >> /etc/sysctl.conf
```

### Step 1.6: Configure Firewall

```bash
# Install ufw if not present
apt install -y ufw

# Allow SSH, HTTP, HTTPS
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp

# Enable firewall (BE CAREFUL - ensure SSH is allowed!)
ufw --force enable

# Check status
ufw status
```

### Step 1.7: Set Timezone

```bash
# Set timezone
timedatectl set-timezone UTC

# Verify
date
```

---

## Clone Repository

### Step 2.1: Create Directory

```bash
# Create workspace directory
mkdir -p /workspace
cd /workspace

# Verify space
df -h /workspace
```

### Step 2.2: Option A - If You Have a Git Repo

```bash
# Clone your repository
git clone https://github.com/your-org/pax-romana.git
cd pax-romana
```

### Option B - Create from Documentation

```bash
# Create directory structure
mkdir -p /workspace/pax-romana/{ceo/memory/{wiki,shared,programs},agents/{dev,trader,marketing,researcher,sales,pm,content,designer}/memory/wiki,council/templates,autoresearch,shared,docker}

# This creates the full structure from README.md
```

### Step 2.3: Copy Claude Binary

**IMPORTANT**: You need the Claude Code binary to build the agent image.

```bash
# If Claude Code is installed on your local machine, copy it
# On your LOCAL machine (not VPS):
scp $(which claude) root@your-vps-ip:/workspace/pax-romana/docker/

# OR download Claude Code binary (if available)
# Copy from another location where Claude Code is installed
```

The binary must be named `claude-code` and placed in `/workspace/pax-romana/docker/`

---

## Configure Environment

### Step 3.1: Create Environment File

```bash
cd /workspace/pax-romana

# Copy example environment file
cp env.list.example env.list

# Edit with your credentials
nano env.list
```

### Step 3.2: Required Variables

Edit `env.list` and set these values:

```bash
# === REQUIRED ===
ANTHROPIC_AUTH_TOKEN=sk-ant-your-actual-api-key-here
ANTHROPIC_BASE_URL=https://api.anthropic.com

# === AGENT CONFIGURATION ===
AGENT_ROLE=ceo
AGENT_NAME=ceo-1
PAX_ROMANA_MODE=production

# === PATHS ===
WIKI_ROOT=/agent/memory/wiki
SHARED_ROOT=/workspace/pax-romana/shared
DOCKER_HOST=unix:///var/run/docker.sock

# === PERMISSIONS ===
AGENT_YOLO=true

# === LOGGING ===
LOG_LEVEL=INFO
```

### Step 3.3: Get Your Anthropic API Key

1. Go to https://console.anthropic.com/
2. Navigate to API Keys section
3. Create a new API key
4. Copy and paste into `env.list` as `ANTHROPIC_AUTH_TOKEN`

**WARNING**: Never commit `env.list` to version control!

---

## Build Docker Images

### Step 4.1: Build Agent Image

```bash
cd /workspace/pax-romana

# Build the base agent image
docker build \
  -t pax-romana/agent:latest \
  -f docker/Dockerfile.agent .

# Verify image exists
docker images pax-romana/agent:latest
```

### Step 4.2: Create Docker Network

```bash
# Create network for Pax Romana agents
docker network create pax-network

# Verify
docker network ls | grep pax
```

### Step 4.3: Verify Image Tag

```bash
# Check the built image
docker images

# You should see:
# REPOSITORY          TAG       IMAGE ID       SIZE
# pax-romana/agent    latest    xxxxxxxx       ###MB
```

---

## Start Traefik

### Step 5.1: Create Traefik Configuration

```bash
# Create traefik directory
mkdir -p /workspace/traefik/{static,dynamic,letsencrypt}

# Create static configuration
cat > /workspace/traefik/static/traefik.yml << 'EOF'
# Static configuration
api:
  dashboard: false
  port: 8080

log:
  level: INFO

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
    directory: /etc/traefik/dynamic
    watch: true

certificatesResolvers:
  letsencrypt:
    acme:
      httpChallenge:
        entryPoint: web
      email: your-email@domain.com
      storage: /letsencrypt/acme.json
EOF

# Create dynamic configuration for agents
cat > /workspace/traefik/dynamic/agent-route.yml << 'EOF'
http:
  routers:
    agent-web:
      rule: "Host(`your-domain.com`)"
      entryPoints:
        - web
        - websecure
      service: agent-service
      tls:
        certResolver: letsencrypt

  services:
    agent-service:
      loadBalancer:
        servers:
          - url: "http://pax-ceo:58252"
EOF
```

### Step 5.2: Start Traefik

```bash
# Start Traefik
docker run -d \
  --name traefik \
  --restart unless-stopped \
  -p 80:80 \
  -p 443:443 \
  -p 8080:8080 \
  -v /var/run/docker.sock:/var/run/docker.sock:ro \
  -v /workspace/traefik/static:/etc/traefik \
  -v /workspace/traefik/dynamic:/etc/traefik/dynamic \
  -v /workspace/traefik/letsencrypt:/letsencrypt \
  --network pax-network \
  traefik:v2.11

# Verify Traefik is running
docker ps | grep traefik
```

---

## Spawn CEO Agent

### Step 6.1: Prepare CEO Memory Directories

```bash
cd /workspace/pax-romana

# Create CEO memory structure
mkdir -p ceo/memory/{wiki,shared,programs}

# Create wiki index
cat > ceo/memory/wiki/index.md << 'EOF'
# Pax Romana CEO Wiki

## Pages
- [log.md](./log.md) - Activity log
- [agent-roster.md](./agent-roster.md) - Agent status
- [active-projects.md](./active-projects.md) - Current projects
- [decisions.md](./decisions.md) - Decision history
- [company-goals.md](./company-goals.md) - Company objectives
- [strategy.md](./strategy.md) - Strategic approach
EOF

# Initialize empty log
cat > ceo/memory/wiki/log.md << 'EOF'
# Pax Romana CEO Activity Log

## Chronological Log of All Significant Events

Format: `[YYYY-MM-DD HH:MM] TYPE: Details`

---

EOF
```

### Step 6.2: Spawn CEO Container

```bash
cd /workspace/pax-romana

# Spawn the CEO agent
docker run -d \
  --name pax-ceo \
  --memory=4g \
  --cpus=2 \
  --env-file env.list \
  -e AGENT_ROLE=ceo \
  -e AGENT_NAME=ceo-1 \
  -e AGENT_YOLO=true \
  -e PAX_ROMANA_MODE=production \
  -e ANTHROPIC_AUTH_TOKEN=$ANTHROPIC_AUTH_TOKEN \
  -e ANTHROPIC_BASE_URL=$ANTHROPIC_BASE_URL \
  -v /workspace/pax-romana/shared:/workspace/pax-romana/shared:ro \
  -v /workspace/pax-romana/ceo/memory:/agent/memory \
  -v /workspace/pax-romana/agents:/workspace/pax-romana/agents \
  -v /workspace/pax-romana/council:/workspace/pax-romana/council \
  -v /workspace/pax-romana/autoresearch:/workspace/pax-romana/autoresearch \
  -v /var/run/docker.sock:/var/run/docker.sock \
  --label pax.ceo=true \
  --label pax.managed=true \
  --network pax-network \
  --restart unless-stopped \
  --health-cmd="claude --health" \
  --health-interval=60s \
  --health-timeout=30s \
  --health-retries=3 \
  -p 58252:58252 \
  pax-romana/agent:latest

# Check if started
docker ps | grep pax-ceo
```

### Step 6.3: Verify CEO is Running

```bash
# Check container status
docker ps | grep pax-ceo

# View logs
docker logs pax-ceo

# Check health
docker inspect --format='{{.State.Health.Status}}' pax-ceo
```

### Step 6.4: Access CEO Agent

```bash
# Via docker exec (most reliable)
docker exec -it pax-ceo claude

# You should now be talking to the CEO agent!
```

---

## Verify Installation

### Step 7.1: Check All Containers

```bash
# Should show pax-ceo and traefik
docker ps --filter "label=pax.managed=true"
docker ps | grep traefik
```

### Step 7.2: Test CEO Responsiveness

```bash
# Send a test message to CEO
docker exec pax-ceo claude --print "Hello, are you awake?" 2>&1 | head -20
```

### Step 7.3: Check CEO Memory

```bash
# Verify memory structure is mounted
docker exec pax-ceo ls -la /agent/memory/

# Check wiki
docker exec pax-ceo ls -la /agent/memory/wiki/
```

### Step 7.4: Check Docker Socket Access

```bash
# From inside CEO, check if can access Docker
docker exec pax-ceo docker ps

# Should list running containers
```

---

## Configure Web Access

### Step 8.1: Update DNS

Point your domain to your VPS IP:
```
A    @    your-vps-ip
A    *    your-vps-ip
```

### Step 8.2: Update Traefik Configuration

Edit `/workspace/traefik/dynamic/agent-route.yml`:
```yaml
http:
  routers:
    agent-web:
      rule: "Host(`your-actual-domain.com`)"
      ...
```

### Step 8.3: Restart Traefik

```bash
docker restart traefik
```

### Step 8.4: Test Web Access

```bash
# Should see Claude Code API response
curl -v https://your-domain.com/health
```

---

## Next Steps

### Initial CEO Configuration

Once CEO is running, from inside the CEO container:

```bash
# Update your memory with company info
cat > /agent/memory/wiki/company-goals.md << 'EOF'
# Company Goals

## Short Term (Q2 2026)
- Target: $10K MRR
- Focus: AI agent tooling market

## Mid Term (Q4 2026)
- Target: $100K MRR
- Expand to enterprise market

## Long Term (2027+)
- $1M ARR
- Global team of AI agents
EOF

# Update roster
cat > /agent/memory/wiki/agent-roster.md << 'EOF'
# Agent Roster

## CEO - Active
- Name: ceo-1
- Status: Active
- Role: Chief Executive Officer
- Spawned: $(date +%Y-%m-%d)
EOF
```

### Spawn First Sub-Agent

```bash
# From inside CEO
docker exec -it pax-ceo bash

# Then run:
bash /workspace/pax-romana/agents/dev/spawn.sh dev-1 2g

# Verify spawned
docker ps | grep pax-dev
```

---

## Troubleshooting

### CEO Container Won't Start

```bash
# Check logs
docker logs pax-ceo

# Common issues:
# - Missing ANTHROPIC_AUTH_TOKEN
# - Port 58252 already in use
# - Not enough memory
```

### Cannot Access Docker Socket

```bash
# Check socket permissions
ls -la /var/run/docker.sock

# Should be: srw-rw-rw- 1 root root ...

# Fix if needed
chmod 666 /var/run/docker.sock
```

### Out of Memory

```bash
# Check swap
free -h

# Add more swap
fallocate -l 4G /swapfile
chmod 600 /swapfile
mkswap /swapfile
swapon /swapfile
```

### Permission Denied Errors

```bash
# Check user is in docker group
groups

# Add if needed
usermod -aG docker agent
newgrp docker
```

---

## Maintenance

### Backup Agent Memory

```bash
# Create backup
tar -czf pax-romana-backup-$(date +%Y%m%d).tar.gz \
  /workspace/pax-romana/ceo/memory/ \
  /workspace/pax-romana/agents/*/memory/

# Store off-site or in object storage
```

### Update Agent Image

```bash
# Pull latest (if using remote image)
docker pull pax-romana/agent:latest

# Or rebuild locally
docker build -t pax-romana/agent:latest -f docker/Dockerfile.agent .

# Restart CEO
docker restart pax-ceo
```

---

## File Locations Reference

| File | Location |
|------|----------|
| CEO Container | `pax-ceo` |
| Agent Image | `pax-romana/agent:latest` |
| Shared Files | `/workspace/pax-romana/shared/` |
| CEO Memory | `/workspace/pax-romana/ceo/memory/` |
| Agent Definitions | `/workspace/pax-romana/agents/` |
| Traefik Config | `/workspace/traefik/` |
| Environment | `/workspace/pax-romana/env.list` |

---

**Setup Complete!** You now have a working Pax Romana CEO agent.

To continue, access the CEO and start spawning sub-agents:
```bash
docker exec -it pax-ceo claude
```

Then ask the CEO to spawn sub-agents for your business needs.