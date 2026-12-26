# Quality gates

What a change passes before a human merges it, cheapest first.

| Gate | Catches | Misses | Set up in |
| --- | --- | --- | --- |
| 1. Types and lint | Type errors and the [principles](principles.md) a linter can see | Wrong behaviour | Project CI |
| 2. Tests | Behaviour that was asked for | Cases nobody wrote | Project CI |
| 3. Secret scan | Committed keys in formats the scanner knows | Unknown formats, secrets leaked another way | Project CI or host |
| 4. Dependency scan | Packages with published vulnerabilities | Unpublished or malicious ones | Project CI or host |
| 5. Definition of Done audit | Missing tests or docs | Subtle bugs | `dod-checker`, run by `run-ticket` |
| 6. Review by a second agent | Bugs and design problems | Mistakes both agents make | `run-ticket` |
| 7. Human review | Intent and judgement | Whatever gets skimmed | The human |

The factory ships gates 5 and 6. Gates 1 to 4 depend on the project's language and
host, so each project sets them up and lists their commands in its Definition of Done.

## Rules

- A change that fails a gate is fixed, never waved through. Skipping or loosening a
  check is not a fix.
- A project that lacks a gate says so, rather than letting the pull request imply it ran.
- An agent's review never approves a merge.
- Something that got past every gate is an [escaped bug](measures.md). Add the check
  that would have caught it to the cheapest gate that can.

## Proof that the gates work

In each project, break something on purpose for each gate it claims to have (a type
error, a failing assertion, a fake key, a missing test) and confirm the gate stops it
before human review.
