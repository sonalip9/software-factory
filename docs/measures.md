# Measures

Agreed on 25 December 2026. One record per ticket, from the first ticket.

| Measure | Meaning | Recorded by |
| --- | --- | --- |
| My minutes | Time on plan approval and review | Me |
| First pass | Merged without my asking for a code change | Agent |
| Retries | Fix attempts on failing checks | Agent |
| Cost | Estimated list price of the session, in US$ | Agent |
| Overrides | Plan or code decisions I reversed | Agent |
| Rework | Later changes needed to work already delivered | Agent, on the original PR |
| Escaped bugs | Defects found after merge | Agent, on the original PR |

The [charter](charter.md) judges success by my minutes, rework and escaped bugs.
The other four help explain why those move.

## Where it is recorded

The agent posts one comment on the merged PR, in the project's own repo. My
minutes are the only number I give it. Nothing about a project is copied here.

The format of that comment, and of the later rework and escaped bug comments, is
in [`run-ticket`](../claude/skills/run-ticket/SKILL.md#factory-record).

A script can collect these comments once there are enough to compare.
