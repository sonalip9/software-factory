# software-factory

My light software factory. It holds only what a real project has used, plus the guardrails.

What it is for, and what it is not: [`docs/charter.md`](docs/charter.md).
Rules for code and documentation: [`docs/principles.md`](docs/principles.md).
What a change passes before merge: [`docs/quality-gates.md`](docs/quality-gates.md).

| File | What it is | Where it has been used |
| --- | --- | --- |
| `CONTRACT.md` | The short rules | Practised on a real project |
| `claude/skills/run-ticket/` | One issue, from plan to merge and its record | Adapted from a real project; sub-issue handling not used yet |
| `claude/agents/dod-checker.md` | Read-only Definition of Done audit | Adapted from a real project |
| `claude/settings.json` | Deny list and hook registration | Deny list from a real project |
| `claude/hooks/` | Guardrail hook and its test | Not used on a project yet |

## Install as a plugin

The skill and the agent also install as the `factory` plugin, so they are not copied
into each project. Not used on a project yet.

1. Open [claude.ai/customize/plugins](https://claude.ai/customize/plugins).
2. Select **Add**, then **Add marketplace**, and enter `sonalip9/software-factory`.
3. Add the `factory` plugin, then start a new session.
4. Run `/factory:run-ticket <number>`.

Rules that only one project needs go in that project's `AGENTS.md`, which the skill
reads first. The plugin does not carry the hook or the deny list.

## Add to a project

1. From this repo, copy the files (this overwrites files of the same name):

   ```sh
   cp -R claude/hooks claude/agents claude/skills /path/to/project/.claude/
   ```

2. Merge `claude/settings.json` into the project's `.claude/settings.json` by hand.
3. Copy the rules you need from `CONTRACT.md` into the project's `AGENTS.md`.
4. In the project, run `.claude/hooks/test-block-destructive.sh`.

Files are copied, not linked: a private repo under a personal account cannot share
[Actions workflows](https://docs.github.com/en/actions/how-tos/reuse-automations/share-across-private-repositories)
with an organization's repos.

## What the guardrails catch and miss

- **Catch:** obvious destructive commands, force pushes, pushes to `main`, `--no-verify`,
  `.env` and key access through Bash, cloud CLIs, infrastructure apply and destroy,
  merges through `gh`, `curl` or an MCP merge tool, and edit-tool changes to CI, hooks,
  settings, agents, skills and `CODEOWNERS`.
- **Miss:** commands hidden in scripts or encodings, the same effect through another
  tool, and symlinks to a protected file. The hook matches text; it is not a sandbox.
- **False positives:** a commit message that mentions destructive SQL or `gh pr merge`
  is blocked.

The full list of rules and gaps is in [`docs/guardrails.md`](docs/guardrails.md).
