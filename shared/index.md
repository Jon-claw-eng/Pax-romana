# Shared Knowledge Base

Central repository for knowledge shared across all Pax Romana agents.

## Contents

### Company Knowledge
- [company-knowledge.md](./company-knowledge.md) - Core company information
- [escalation-matrix.md](./escalation-matrix.md) - Issue severity and response

### Communication
- [communication-protocols.md](./communication-protocols.md) - Agent communication standards

### Memos
*Agent-generated memos appear here*

### Learnings
*Cross-agent learnings appear here*

---

## Sync Protocol

When an agent learns something useful for other agents:
1. Write to `/agent/memory/shared/[topic]-memo.md`
2. CEO runs `bash /workspace/pax-romana/scripts/sync-shared.sh`
3. Memo appears in shared/memos/ for all agents

---

*Last synced: Never (run sync-shared.sh to initialize)*
