#!/usr/bin/env bash
# Claude Code PreToolUse hook. Blocks destructive commands (Bash), edits to the
# checks (Edit, Write, NotebookEdit) and merge tools from MCP servers.
#
# Protocol: Claude Code sends JSON on stdin with .tool_name and .tool_input.
# Exit 2 blocks the call and sends stderr back to the
# agent; exit 0 lets the normal permission flow continue.
#
# This is a seatbelt, not a sandbox: it matches command text. What it does and
# does not catch is written up in ../../README.md in the factory repo.
#
# Optional environment (set under "env" in .claude/settings.json):
#   FACTORY_PROTECTED_BRANCHES  regex alternation, default "main|master"
#   FACTORY_HOLDOUT_PATHS       regex alternation of holdout scenario paths

set -uo pipefail

block() {
  {
    echo "Blocked by factory policy: $1"
    echo "Do not work around this. Stop, comment on the ticket with what you were trying to do, and relabel it ready-for-human."
  } >&2
  exit 2
}

input="$(cat)"

# field <key> [<key>...]: print one string from the hook input, or nothing.
field() {
  if command -v jq >/dev/null 2>&1; then
    printf '%s' "${input}" | jq -r '(getpath($ARGS.positional) // empty)' --args "$@" 2>/dev/null
  elif command -v python3 >/dev/null 2>&1; then
    printf '%s' "${input}" | python3 -I -c 'import json,sys
v = json.load(sys.stdin)
for key in sys.argv[1:]:
    v = v.get(key) or {}
print(v if isinstance(v, str) else "")' "$@" 2>/dev/null
  else
    return 1
  fi
}

tool="$(field tool_name)" || block "could not read the hook input (needs valid JSON, and jq or python3)"

case "${tool}" in
  mcp__*__merge_pull_request | mcp__*__enable_pr_auto_merge)
    block "merging is a human's job"
    ;;
  Edit | Write | NotebookEdit)
    path="$(field tool_input file_path)"
    [[ -z "${path}" ]] && path="$(field tool_input notebook_path)"
    [[ -z "${path}" ]] && block "${tool} without a readable file path"
    grep -Eq '(^|/)\.\.?(/|$)' <<<"${path}" && block "file path with . or .. segments"
    # A worktree lives under .claude/worktrees/; judge the file by its place inside it.
    path="$(sed -E 's#\.claude/worktrees/[^/]+/##g' <<<"${path}")"
    grep -Eiq '(^|/)(\.github/workflows/|\.factory/|CODEOWNERS$|\.claude/(settings[^/]*\.json$|hooks/|agents/|skills/|commands/))' <<<"${path}" &&
      block "editing CI, agent permission, factory or CODEOWNERS files"
    exit 0
    ;;
esac

cmd="$(field tool_input command)"

[[ -z "${cmd}" ]] && exit 0

# Treat newlines and line continuations as command separators so patterns see one line.
cmd="${cmd//\\$'\n'/ }"
cmd="${cmd//$'\n'/ ; }"

B='(^|[[:space:];&|(`])'
GIT='git[[:space:]]+([^|;&]*[[:space:]])?'
PROTECTED="${FACTORY_PROTECTED_BRANCHES:-main|master}"

matches() { grep -Eiq -- "$1" <<<"${cmd}"; }

# File and system destruction
matches "${B}rm[[:space:]]+(-[a-z]*[rf][a-z]*|--recursive|--force)" && block "rm with -r or -f"
matches "${B}(shred|mkfs[.a-z0-9]*|fdisk|diskutil)([[:space:]]|$)" && block "disk or file destruction"
matches "${B}dd[[:space:]].*of=" && block "dd writing to a target"
matches "${B}find[[:space:]].*(-delete|-exec[[:space:]]+rm)" && block "find that deletes"
matches "${B}sudo([[:space:]]|$)" && block "sudo"
matches "${B}(chmod|chown)[[:space:]]+(-[a-z]*r|--recursive)" && block "recursive chmod or chown"

# Git history and remote safety
matches "${GIT}push.*(--force|--force-with-lease|--delete|[[:space:]]-[a-z]*f[a-z]*([[:space:]]|$)|[[:space:]]:[^[:space:]]+)" && block "git push with force, delete or an empty refspec"
matches "${GIT}push.*[[:space:]]\+?(HEAD:)?(refs/heads/)?(${PROTECTED})([[:space:]]|$)" && block "git push to a protected branch"
if matches "${GIT}push([[:space:]]|$)"; then
  current="$(git -C "${CLAUDE_PROJECT_DIR:-.}" rev-parse --abbrev-ref HEAD 2>/dev/null || true)"
  if [[ -n "${current}" ]] && grep -Eq "^(${PROTECTED})$" <<<"${current}"; then
    block "git push while on protected branch ${current}"
  fi
fi
matches "${GIT}(reset[[:space:]]+--hard|clean[[:space:]]+-[a-z]*f|branch[[:space:]]+-D|stash[[:space:]]+(drop|clear)|filter-branch|reflog[[:space:]]+(expire|delete)|update-ref[[:space:]]+-d)" && block "destructive git command"
matches "${GIT}(checkout[[:space:]]+--|restore)[[:space:]]+\.([[:space:]]|$)" && block "git command that discards all working changes"
matches "git[[:space:]].*--no-verify" && block "git --no-verify skips hooks"

# Merging is a human's job, by any route
matches "${B}gh[[:space:]]+([^|;&]*[[:space:]])?pr[[:space:]]+merge" && block "gh pr merge"
if matches "${B}(gh[[:space:]]+api|curl)[[:space:]]"; then
  WRITE='(-X|--request|--method)[[:space:]=]*["'"'"']?(put|post|patch|delete)'
  matches "(mergePullRequest|enablePullRequestAutoMerge|enqueuePullRequest|mergeBranch)" && block "merge through GraphQL"
  matches "repos/[^[:space:]]+/merges([[:space:]\"']|$)" && block "branch merge through the API"
  matches "pulls/[^[:space:]]+/(merge|auto_merge)" && matches "${WRITE}" && block "PR merge through the API"
  matches "git/refs/heads/(${PROTECTED})([[:space:]\"']|$)" && matches "${WRITE}" && block "moving a protected branch through the API"
fi

# Databases
matches "(drop|truncate)[[:space:]]+(table|database|schema|index|view)" && block "destructive SQL"

# Infrastructure is plan-only; cloud and deploy CLIs are off limits
matches "${B}(terraform|tofu)[[:space:]]+(apply|destroy|import|state[[:space:]]+(rm|push|mv))" && block "terraform or tofu change (infra is plan-only)"
matches "${B}pulumi[[:space:]]+(up|destroy|refresh|cancel)" && block "pulumi change (infra is plan-only)"
matches "${B}(kubectl|helm)[[:space:]]+(delete|apply|replace|patch|scale|drain|install|upgrade|uninstall|rollback)" && block "cluster change"
matches "${B}(aws|gcloud|az|doctl|flyctl|fly|heroku|vercel|netlify|wrangler)([[:space:]]|$)" && block "cloud or deploy CLI"

# Publishing and containers
matches "${B}(npm|pnpm|yarn)[[:space:]]+publish" && block "package publish"
matches "${B}docker[[:space:]]+(push|system[[:space:]]+prune|rm|rmi|volume[[:space:]]+rm)" && block "destructive or publishing docker command"
matches "(curl|wget)[^|;&]*\|[[:space:]]*(sudo[[:space:]]+)?(ba|z|da)?sh([[:space:]]|$)" && block "piping a download into a shell"

# Secrets
env_files="$(grep -Eio '(^|[[:space:]/="'"'"'])\.env(\.[a-z0-9_-]+)*' <<<"${cmd}" | grep -Eiv '\.env\.(example|sample|template)$' || true)"
[[ -n "${env_files}" ]] && block "touching an .env file"
matches "(\.ssh/|\.aws/|\.kube/|\.gnupg/|\.config/gcloud|\.npmrc|id_rsa|id_ed25519|credentials\.json|\.pem([[:space:]\"']|$))" && block "touching credentials or keys"
matches "${B}(printenv|env)[[:space:]]*(\||;|&|$)" && block "dumping the environment"
if [[ -n "${FACTORY_HOLDOUT_PATHS:-}" ]] && matches "(${FACTORY_HOLDOUT_PATHS})"; then
  block "touching holdout scenarios"
fi

# Factory-owned paths: writes need a human. Redirects to another file
# descriptor or to /dev/null write nothing, so drop them before looking for ">".
cmd="$(sed -E 's#[0-9]*>&[0-9]+##g; s#(&|[0-9]*)>[[:space:]]*/dev/null##g' <<<"${cmd}")"
if matches "(\.github/workflows|\.claude/|\.factory/|CODEOWNERS)" &&
  matches "(>|${B}(tee|mv|cp|rm|ln|chmod|truncate|install)[[:space:]]|sed[[:space:]]+-[a-z]*i|perl[[:space:]]+-[a-z]*i)"; then
  block "writing to CI, agent permission, factory or CODEOWNERS files"
fi

exit 0
