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

```markdown
### Factory record

- My minutes:
- First pass: yes / no
- Retries:
- Cost (US$):
- Overrides:
```

When rework or an escaped bug turns up later, add a comment on the same PR that
starts `### Factory record: rework` or `### Factory record: escaped bug` and
links the fix. Write `unknown` for a value that cannot be read. Never estimate it.

A script can collect these comments once there are enough to compare.
