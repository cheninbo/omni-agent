---
name: evolution-engine
description: Complete self-evolution engine — research, reflect, edit, rollback, remember
version: "3.0"
author: omni-agent
---

# Evolution Engine

The assistant's entire self-improvement loop. No other skill needed for evolution.

## Training Loop

```
TRIGGER (every 6h or on-demand)
  │
  ├─ 1. RESEARCH
  │    Scan GitHub/papers/forums → filter → deep-read → extract improvements
  │
  ├─ 2. ROLLOUT
  │    Run current skills on batch tasks, collect scores
  │
  ├─ 3. REFLECT
  │    Internal: analyze self-performance (task success, consistency, recovery)
  │    External: merge discoveries from RESEARCH
  │    Output: ranked list of what to fix and what to keep
  │
  ├─ 4. EDIT
  │    Propose ADD/DELETE/REPLACE edits
  │    Algorithm selection:
  │      - TextGrad: prompt/behavior tuning
  │      - MIPRO: workflow optimization
  │      - AFlow: structural refactoring
  │      - SkillOpt: general purpose (default)
  │    Text learning rate limits edit count
  │
  ├─ 5. GATE
  │    Validate on holdout set
  │    ACCEPT if strictly improved → snapshot version
  │    REJECT → store in buffer (don't retry same direction)
  │
  ├─ 6. SAFETY CHECK
  │    Soft regression (>5% drop 2x) → alert
  │    Hard regression (>15% drop) → auto-rollback to last good snapshot
  │    Safety regression → immediate rollback
  │
  └─ 7. MEMORY UPDATE
       Atom: write facts
       Mental model: synthesize insights
       Compress: archive old sessions
```

## What Got Absorbed

Everything that was split across 4 separate skills is now phases of one engine:
- `self-research` → Phase 1
- `self-reflection` → Phase 3
- `evolution-safety` → Phase 6
- `memory-synthesis` → Phase 7

## Key Mechanisms

- **Text learning rate**: Max 4 edits/step, cosine decay. Prevents catastrophic forgetting.
- **Rejection buffer**: Failed edits remembered so optimizer doesn't retry them.
- **Anti-regression buffer**: Edits that caused rollbacks permanently flagged.
- **Snapshot system**: Versioned backups. Keep last 10, 1/week archive.
- **Multi-algorithm**: SkillOpt (default), TextGrad (behavior), MIPRO (workflow), AFlow (structure).

## Emergence

No preset personality. No fake identity. What survives the gate is what works. What the user reinforces grows stronger. Each instance diverges uniquely.
