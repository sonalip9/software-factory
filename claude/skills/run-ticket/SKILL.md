---
name: run-ticket
description: "Run one ready-for-agent GitHub issue from plan to draft PR: plan on the issue, human approval, tests first, checks, review agent. Use when asked to work an issue end to end."
disable-model-invocation: true
---

# run-ticket

Take one issue through plan, tests first, checks and a draft PR. A human approves the plan and merges. Read the root `AGENTS.md` and the `AGENTS.md` of each workspace the issue touches first. They win over this file.

## Steps

1. Read the issue with `gh issue view <number> --comments`. Stop and say what is missing if an acceptance criterion could not become a test, or if the issue is not labelled `ready-for-agent` and the user did not name it.
2. Post a plan as a comment on the issue, then stop and wait for approval. The plan lists the files to change, the tests to write first, what is out of scope, the human steps and the risks. Write no code and create no branch before the user approves it.
3. Create a branch linked to the issue: `gh issue develop <number> --name <type>/<slug> --base main`, with `<type>` a Conventional Commits type. If that fails, create the branch with git and say so.
4. Write the failing tests for the acceptance criteria and run them. Confirm they fail for the right reason. Then write the smallest implementation that passes. Do not edit a test to make it pass unless the test is wrong, and say so when you do.
5. Run the checks in the project's Definition of Done, scoped to what changed first, then all of them. If one check still fails after three fix attempts, stop and report the output and what you tried. Never skip, disable or loosen a check, and never use `--no-verify`.
6. Run the `dod-checker` agent. Fix what is real and say what you left and why.
7. Commit with Conventional Commits, push, and open a **draft** PR. Do not mark it ready and do not merge.

## PR body

- `Closes #<number>`.
- What changed and why, in a few lines.
- The checks you ran, their results, and what they do not cover.
- The human steps still to do.
- How many fix attempts each failing check took.

## Finish

Report the PR link, the check results, anything skipped, and the human steps.
