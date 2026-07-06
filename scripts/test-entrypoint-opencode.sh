#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp_dir="$(mktemp -d)"
trap 'rm -rf "$tmp_dir"' EXIT

mkdir -p "$tmp_dir/bin" "$tmp_dir/workspace"

cat > "$tmp_dir/bin/npx" <<'STUB'
#!/usr/bin/env bash
set -euo pipefail

case "$*" in
  "--no-install --package backlog.md backlog --version")
    printf '1.47.1\n'
    ;;
  "--no-install --package backlog.md backlog task task-1 --plain")
    printf 'File: /home/runner/work/repo/repo/backlog/tasks/task-1 - Stub-task.md\n\nTask TASK-1 - Stub task\n==================================================\n\nStatus: ○ ToDo\nCreated: 2026-07-03 11:39\n\nDescription:\n--------------------------------------------------\nImplement the requested change.\n\nAcceptance Criteria:\n--------------------------------------------------\nNo acceptance criteria defined\n\nDefinition of Done:\n--------------------------------------------------\nNo Definition of Done items defined\n'
    ;;
  "--no-install --package backlog.md backlog instructions overview")
    printf 'Backlog workflow instructions.\n'
    ;;
  *)
    printf 'unexpected npx invocation: %s\n' "$*" >&2
    exit 1
    ;;
esac
STUB
chmod +x "$tmp_dir/bin/npx"

cat > "$tmp_dir/bin/opencode" <<'STUB'
#!/usr/bin/env bash
set -euo pipefail

if [[ "${OPENCODE_AUTH_CONTENT:-}" != *'"opencode-go"'* ]]; then
  echo "missing opencode auth content" >&2
  exit 1
fi

model=""
for ((i = 1; i <= $#; i++)); do
  if [[ "${!i}" == "--model" ]]; then
    next=$((i + 1))
    model="${!next}"
  fi
done

if [[ "$model" != "opencode-go/glm-5.2" ]]; then
  printf 'expected opencode-go model, got: %s\n' "$model" >&2
  exit 1
fi

prompt="${!#}"
if [[ "$prompt" != *"Stub task"* ]]; then
  echo "prompt did not include loaded task" >&2
  exit 1
fi

overview="$(backlog instructions overview)"
if [[ "$overview" != "Backlog workflow instructions." ]]; then
  printf 'expected backlog shim to expose workflow instructions, got: %s\n' "$overview" >&2
  exit 1
fi

printf 'opencode change\n' >> README.md
STUB
chmod +x "$tmp_dir/bin/opencode"

cat > "$tmp_dir/bin/gh" <<'STUB'
#!/usr/bin/env bash
set -euo pipefail
printf '%s\n' "$*" >> "$GH_ARGS_FILE"
printf 'https://github.com/example/repo/pull/1\n'
STUB
chmod +x "$tmp_dir/bin/gh"

export PATH="$tmp_dir/bin:$PATH"
export GH_ARGS_FILE="$tmp_dir/gh-args.txt"
: > "$GH_ARGS_FILE"
git init --bare "$tmp_dir/origin.git" >/dev/null
cd "$tmp_dir/workspace"
git init --initial-branch=main >/dev/null
git config commit.gpgsign false
git remote add origin "$tmp_dir/origin.git"
printf 'initial\n' > README.md
git add README.md
git -c user.name=test -c user.email=test@example.com commit -m initial >/dev/null
git push -q origin main >/dev/null

export GITHUB_WORKSPACE="$tmp_dir/workspace"
export GITHUB_ACTION_PATH="$repo_root"
export GITHUB_REF_NAME="main"
export GITHUB_REPOSITORY=""
export GITHUB_OUTPUT="$tmp_dir/github-output"
export INPUT_BACKLOG_TASK_ID="task-1"
export INPUT_PROVIDER="opencode"
export INPUT_GITHUB_TOKEN="dummy-token"
export INPUT_OPENCODE_MODEL="opencode-go/glm-5.2"
export INPUT_OPENCODE_GO_SUBSCRIPTION_KEY="dummy-opencode-key"
export INPUT_DRAFT="true"
export INPUT_FAIL_ON_EMPTY_DIFF="false"
# Mirror what action.yml injects: pr-title is set to the default template, not
# unset. Setting it explicitly exercises the `${var:-default}` parsing path that
# previously appended a stray `}` to the resolved title.
export INPUT_PR_TITLE="feat: {summary}"

bash "$repo_root/scripts/entrypoint.sh"

if ! grep -F 'branch=backlog-to-pr/task-1-' "$GITHUB_OUTPUT" >/dev/null; then
  echo "entrypoint opencode test failed: branch output was not written" >&2
  exit 1
fi

if ! grep -F -- '--title feat: Stub task' "$GH_ARGS_FILE" >/dev/null; then
  echo "entrypoint opencode test failed: PR title did not follow Conventional Commits" >&2
  cat "$GH_ARGS_FILE" >&2
  exit 1
fi
if grep -F -- '--title feat: Stub task}' "$GH_ARGS_FILE" >/dev/null; then
  echo "entrypoint opencode test failed: PR title has a trailing '}'}" >&2
  cat "$GH_ARGS_FILE" >&2
  exit 1
fi

echo "entrypoint opencode tests passed"
