# MCP Servers - External Tool Integration

Claude Code connects to external tools via **MCP (Model Context Protocol)**. This doc shows how to give Pax Romana agents access to GitHub, web search, email, Vercel, and more.

---

## Quick Setup

The `.mcp.json` file in project root configures MCP servers. For Docker containers, you need to include this in the image build.

### Option 1: Project `.mcp.json` (for local development)

Create `/workspace/pax-romana/.mcp.json`:

```json
{
  "mcpServers": {
    "github": {
      "type": "http",
      "url": "https://api.githubcopilot.com/mcp/"
    },
    "web-search": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "duckduckgo-mcp-server"]
    },
    "filesystem": {
      "type": "stdio",
      "command": "npx",
      "args": ["-y", "@modelcontextprotocol/server-filesystem", "/workspace"]
    }
  }
}
```

### Option 2: User-wide MCP (survives across projects)

```bash
# From inside container
claude mcp add github --transport http https://api.githubcopilot.com/mcp/
claude mcp add web-search -- npx -y duckduckgo-mcp-server
```

---

## MCP Servers Available

### GitHub
```bash
claude mcp add --transport http github https://api.githubcopilot.com/mcp/
```

**Tools enabled:**
- Create/check PRs
- Manage issues
- Review code
- Manage repos

### Web Search (DuckDuckGo)
```bash
claude mcp add --transport stdio web-search -- npx -y duckduckgo-mcp-server
```

**Tools enabled:**
- Search the web
- Get current news
- Research competitors

### Gmail
```bash
claude mcp add --transport http gmail https://mcp.gmail.com/mcp --header "Authorization: Bearer ${GMAIL_TOKEN}"
```

Or use the official Gmail MCP:
```bash
claude mcp add --transport stdio gmail -- npx -y @modelcontextprotocol/server-gmail
```

### Vercel
```bash
# Use vercel-mcp or custom script
claude mcp add --transport http vercel https://api.vercel.com/mcp --header "Authorization: Bearer ${VERCEL_TOKEN}"
```

### Slack
```bash
claude mcp add --transport http slack https://mcp.slack.com/mcp
```

---

## MCP in Docker Containers

To enable MCP for Docker agents, modify `Dockerfile.agent`:

```dockerfile
FROM ubuntu:22.04

# ... existing setup ...

# Copy MCP configuration
COPY mcp.json /agent/.mcp.json

# Install Node.js for npx-based MCP servers
RUN apt-get update && apt-get install -y nodejs npm && rm -rf /var/lib/apt/lists/*

# Pre-install common MCP servers
RUN npm install -g npx
RUN npx -y @modelcontextprotocol/server-filesystem@latest /workspace
RUN npx -y @modelcontextprotocol/server-github@latest

# Switch to agent user
USER agent

CMD ["claude"]
```

---

## MCP Server Configuration Reference

### HTTP Transport (Remote Servers)
```json
{
  "type": "http",
  "url": "https://mcp.server.com/mcp",
  "headers": {
    "Authorization": "Bearer ${API_TOKEN}"
  }
}
```

### Stdio Transport (Local npm packages)
```json
{
  "type": "stdio",
  "command": "npx",
  "args": ["-y", "@modelcontextprotocol/server-github"],
  "env": {
    "GITHUB_TOKEN": "${GITHUB_TOKEN}"
  }
}
```

### Stdio Transport (Local binary/script)
```json
{
  "type": "stdio",
  "command": "/usr/local/bin/my-mcp-server",
  "args": ["--config", "/etc/mcp-server.json"],
  "env": {
    "API_KEY": "${API_KEY}"
  }
}
```

---

## MCP Servers for Each Agent

### Dev Agent
```json
{
  "github": {
    "type": "http",
    "url": "https://api.githubcopilot.com/mcp/"
  },
  "filesystem": {
    "type": "stdio",
    "command": "npx",
    "args": ["-y", "@modelcontextprotocol/server-filesystem", "/workspace"],
    "env": {}
  },
  "vercel": {
    "type": "http",
    "url": "https://api.vercel.com/mcp",
    "headers": {
      "Authorization": "Bearer ${VERCEL_TOKEN}"
    }
  }
}
```

### Marketing/Sales Agent
```json
{
  "web-search": {
    "type": "stdio",
    "command": "npx",
    "args": ["-y", "duckduckgo-mcp-server"]
  },
  "gmail": {
    "type": "stdio",
    "command": "npx",
    "args": ["-y", "@modelcontextprotocol/server-gmail"],
    "env": {
      "GMAIL_TOKEN": "${GMAIL_TOKEN}"
    }
  },
  "slack": {
    "type": "http",
    "url": "https://mcp.slack.com/mcp"
  }
}
```

### Researcher Agent
```json
{
  "web-search": {
    "type": "stdio",
    "command": "npx",
    "args": ["-y", "duckduckgo-mcp-server"]
  },
  "filesystem": {
    "type": "stdio",
    "command": "npx",
    "args": ["-y", "@modelcontextprotocol/server-filesystem", "/agent/memory"],
    "env": {}
  }
}
```

---

## Managing MCP in Running Containers

```bash
# Inside CEO container
# Add a new MCP server
docker exec pax-ceo claude mcp add github --transport http https://api.githubcopilot.com/mcp/

# List configured servers
docker exec pax-ceo claude mcp list

# Check server status
docker exec pax-ceo claude /mcp

# Remove a server
docker exec pax-ceo claude mcp remove github
```

---

## Environment Variables for MCP

Add these to `env.list`:

```bash
# GitHub
GITHUB_TOKEN=ghp_your_token_here

# Vercel
VERCEL_TOKEN=your_vercel_token_here

# Gmail (OAuth)
GMAIL_TOKEN=your_gmail_token_here

# Slack
SLACK_TOKEN=xoxb-your-slack-token

# Web Search (if using authenticated API)
SEARCH_API_KEY=your_search_api_key
```

---

## Security Notes

1. **Never commit tokens to version control** - Use `env.list` not `.mcp.json`
2. **Use project scope for shared configs**: `claude mcp add --scope project ...`
3. **OAuth is recommended** for cloud services when available
4. **Validate MCP servers** before using - they have code execution access

---

## Getting API Tokens

### GitHub
1. Go to https://github.com/settings/tokens
2. Create Fine-grained token or Classic token
3. Permissions: repo, read:user, workflow

### Vercel
1. Go to https://vercel.com/account/tokens
2. Create token with appropriate scope

### Gmail
OAuth 2.0 via:
```bash
claude mcp add --transport http gmail https://mcp.gmail.com/mcp
# Then authenticate via /mcp command
```

---

## Pre-Built MCP Servers

Official MCP servers: https://github.com/modelcontextprotocol/servers

Popular servers available via npx:
- `@modelcontextprotocol/server-filesystem` - File access
- `@modelcontextprotocol/server-github` - GitHub API
- `@modelcontextprotocol/server-slack` - Slack
- `@modelcontextprotocol/server-postgres` - PostgreSQL
- `@modelcontextprotocol/server-google-drive` - Google Drive

Third-party:
- `duckduckgo-mcp-server` - Web search
- `vercel-mcp` - Vercel deployment
- `airtable-mcp-server` - Airtable

---

*Last Updated: 2026-04-16*
