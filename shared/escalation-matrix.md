# Escalation Matrix

## Issue Severity Levels

| Level | Severity | Definition | Response Time | Action Required |
|-------|----------|------------|---------------|-----------------|
| 1 | Minor | Single agent issue, no business impact | 4 hours | Agent self-corrects |
| 2 | Moderate | Multiple agents affected or degraded performance | 2 hours | CEO coordinates |
| 3 | Major | CEO system failure or significant business impact | 30 min | Council + Board notified |
| 4 | Critical | Data breach, legal issue, or complete system failure | 5 min | Board immediate notification |

---

## Level 1 - Minor Issues

**Examples**:
- Single agent returns errors occasionally
- Minor memory warning
- Slow response times

**Response**:
1. Agent attempts self-correction
2. Log issue for review
3. Continue operations

---

## Level 2 - Moderate Issues

**Examples**:
- Multiple agents showing errors
- Resource exhaustion on host
- Failed agent spawns

**Response**:
1. CEO pauses non-critical tasks
2. Restart affected agents
3. Notify board via shared memory
4. Investigate root cause

---

## Level 3 - Major Issues

**Examples**:
- CEO container crash
- Major data loss threat
- Extended outage (>1 hour)

**Response**:
1. Restart CEO immediately
2. Consult Council for triage
3. Board notification required
4. Document incident
5. Implement prevention measures

---

## Level 4 - Critical Issues

**Examples**:
- Security breach
- Data corruption
- Legal/compliance violation
- Catastrophic hardware failure

**Response**:
1. STOP ALL AGENTS IMMEDIATELY
2. Board immediate notification
3. Engage emergency protocols
4. Assess damage
5. Restore from backups
6. Post-mortem analysis

---

## Emergency Contacts

| Role | Contact | Protocol |
|------|---------|----------|
| Board of Directors | [Configured externally] | Primary oversight |
| CEO Agent | pax-ceo | Internal operations |

---

## Recovery Procedures

### CEO Crash Recovery
```bash
docker restart pax-ceo
# Wait 30 seconds
docker exec pax-ceo ls /agent/memory/wiki/
```

### Sub-Agent Recovery
```bash
docker logs pax-[agent]
docker restart pax-[agent]
```

### Full System Recovery
```bash
docker stop $(docker ps -q --filter "label=pax.managed=true")
docker rm $(docker ps -aq --filter "label=pax.managed=true")
# Review SETUP.md for re-deployment
```

---

## Post-Incident Review

For Level 3+ incidents, document:
1. Timeline of events
2. Root cause analysis
3. Impact assessment
4. Response effectiveness
5. Prevention measures
6. Lessons learned

---

*Last reviewed: $(date '+%Y-%m-%d %H:%M')*
