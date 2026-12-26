# AGENTS

Reusable pieces of a light software factory: agents do the work, a human approves merges.

- `claude/` holds the `factory` plugin (skills and agents) and the files to copy into a project's `.claude/` (hooks and settings). Nothing here is loaded by agents working in this repo.
- Add a piece only after a real project used it. Generalise it only when a second project needs it.
- A change to the hook starts with a failing case in `claude/hooks/test-block-destructive.sh`.
- Run `claude/hooks/test-block-destructive.sh` before committing.
- Commits and PR titles follow Conventional Commits.
