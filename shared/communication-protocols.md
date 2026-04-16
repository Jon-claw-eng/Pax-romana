# Communication Protocols - Pax Romana

All agents communicate following these protocols to ensure coherent operation.

---

## Inter-Agent Communication

### Message Types

1. **TASK**: Assignment of new work
2. **REPORT**: Status or completion report
3. **QUERY**: Request for information
4. **RESPONSE**: Answer to query
5. **ALERT**: Something requires attention
6. **APPROVAL**: Board or CEO decision

### Message Format

```
[FROM agent] → [TO agent]: [TYPE] [Content]

Example:
CEO → dev-1: TASK "Build customer onboarding flow. Priority: high."
dev-1 → CEO: REPORT "Completed. PR submitted for review."
```

### Response SLA

| Priority | Response Time |
|----------|---------------|
| Critical | 5 minutes |
| High | 1 hour |
| Normal | 4 hours |
| Low | 24 hours |

---

## CEO → Sub-Agent Commands

### Task Assignment
```bash
# Via spawn script memory
# Agent reads from /agent/memory/work/current-task.md
```

### Status Check
```bash
# Agent must update /agent/memory/wiki/log.md every 2 hours
# With format: [TIMESTAMP] STATUS: Current activity
```

### Emergency Stop
```bash
# CEO sends: EMERGENCY_STOP
# Agent must: immediately stop, save state, await further instructions
```

---

## Sub-Agent → CEO Reports

### Daily Standup (Automated)

Every 24 hours, each agent posts to `/agent/memory/wiki/log.md`:

```
[YYYY-MM-DD HH:MM] STANDUP:
- Completed: [list]
- In Progress: [list]
- Blockers: [list]
- Tomorrow: [plan]
```

### Completion Report

When task complete:
```
[TIMESTAMP] COMPLETE: [Task ID]
Result: [outcome]
Metrics: [if applicable]
Next: [recommended follow-up]
```

---

## Council Communication

### Decision Request

```bash
cd /workspace/pax-romana/council
./council-runner.sh "Question?" [num-agents] [mode]
```

### Council Response Format

```
CHAIRMAN RECOMMENDATION: [Decision]
CONFIDENCE: [0-100%]
AGENTS CONSULTED: [list]

VOTES:
- dev-1: [AGREE/DISAGREE] - [Reasoning]
- researcher-1: [AGREE/DISAGREE] - [Reasoning]
...

WEIGHTED SCORE: [score]
FINAL: [APPROVED/REJECTED/PENDING]
```

---

## Escalation Matrix

| Level | Issue | Action |
|-------|-------|--------|
| 1 | Single agent issue | Agent self-corrects |
| 2 | Multi-agent issue | CEO coordinates |
| 3 | CEO capability gap | Council decides |
| 4 | System failure | Board intervention |

---

## Emergency Protocols

### Agent Crash Recovery

1. Detect via health check
2. CEO logs incident
3. CEO spawns replacement if needed
4. State transferred from last checkpoint

### Data Corruption

1. Detect via checksums
2. Restore from last backup
3. Audit affected agents
4. Document incident

---

## Knowledge Sharing

### Wiki Updates

When agent learns something useful:
```
[TOPIC]-memo.md created in /agent/memory/shared/
```

### Cross-Agent Sync

CEO periodically runs sync:
```bash
# Merge shared knowledge
./scripts/sync-shared.sh
```

---

## Deprecated Protocols

Previous versions used different formats. Current version: v2.0

- v1.0: Plain text logs
- v2.0: Structured markdown with timestamps