# Risks and guardrails

Agreed on 24 December 2026: what an agent must never do, and what enforces it.
Instructions alone do not count as enforcement.

| An agent never | Enforced by | Gap |
| --- | --- | --- |
| Merges a PR | Deny rule and hook | Scripts, other HTTP clients, other tools |
| Applies infrastructure | Deny rule and hook | Commands hidden in scripts |
| Force-pushes or deletes work | Deny rule and hook | Commands hidden in scripts |
| Holds production credentials | Partly: the hook blocks `.env` files and cloud CLIs | Nothing checks what is in the environment |
| Edits its own checks | Hook, on Bash and the edit tools | Scripts and symlinks |
| Sends data outside | Partly: package and image publishing is blocked | `curl` can post anywhere, so prompt injection could leak files |
| Adds a dependency unasked | Nothing | Supply chain risk |
| Goes past the cost cap | Advice only | Nothing stops the run |

## Where enforcement should come from next

- **Sending data outside:** a network allowlist on the machine or cloud environment.
  A hook that matches command text cannot do this.
- **Merging:** branch protection or a ruleset on the host, with a token that cannot
  merge. The hook is a second line, not the only one.
