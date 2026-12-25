# Contract

Rules every factory project follows. A project's own `AGENTS.md` wins where it is stricter.

- **Unit of work:** one issue, one branch, one draft PR. An issue with sub-issues gets its own branch; sub-issues branch from it, and CI runs on PRs into it.
- **Plan first:** the agent posts a plan on the issue and waits for approval before writing code.
- **Tests first:** a failing test for each acceptance criterion, then the implementation.
- **Humans merge and apply:** an agent never merges a PR or applies infrastructure.
- **Stop rules:** three failed attempts at one check, or the project's cost cap, stops the run with a report.
- **Secrets:** no production credentials in an agent environment.
- **Harness first:** when output is wrong, fix the instructions, checks or permissions before blaming the model.
