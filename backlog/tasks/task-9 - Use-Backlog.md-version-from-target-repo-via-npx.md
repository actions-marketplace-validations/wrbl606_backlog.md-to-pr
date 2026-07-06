---
id: TASK-9
title: Use Backlog.md version from target repo via npx
status: Done
assignee:
  - '@opencode'
created_date: '2026-07-06 12:09'
updated_date: '2026-07-06 12:53'
labels: []
dependencies: []
modified_files:
  - scripts/load-backlog.sh
  - scripts/entrypoint.sh
  - action.yml
  - README.md
  - scripts/test-load-backlog.sh
  - scripts/test-entrypoint-opencode.sh
  - scripts/test-entrypoint-provider-commit.sh
ordinal: 9000
---

## Description

<!-- SECTION:DESCRIPTION:BEGIN -->
The action currently uses 'npx --no-install backlog', which only works when backlog.md is already installed in the target repository's node_modules. When the checked out repository declares backlog.md in package.json but has not run 'npm install', loading fails and falls back to a global install, ignoring the version pinned by the target repo. The action should use npx so it resolves and uses the backlog.md version declared in the target repository's package.json, and the resolution order and shim should be documented in README.md.
<!-- SECTION:DESCRIPTION:END -->

## Acceptance Criteria
<!-- AC:BEGIN -->
- [x] #1 The Backlog CLI loader resolves 'npx --yes backlog' (auto-installing the package declared in the target repo's package.json when needed)
- [x] #2 The runtime backlog shim exposed to provider subprocesses uses 'npx --yes backlog'
- [x] #3 Existing fallbacks (backlog binary on PATH, backlog-install-command) remain as secondary paths
- [x] #4 README.md documents that npx resolves the backlog.md version stored in the target repository, including the backlog-install-command input description
- [x] #5 Test stubs and assertions are updated to cover the npx --yes backlog invocation path and npm test passes
<!-- AC:END -->

## Implementation Plan

<!-- SECTION:PLAN:BEGIN -->
1. Update scripts/load-backlog.sh: resolve 'npx --yes backlog' first (lets npx install/use the version declared in the target repo package.json), keep backlog binary and install-command as fallbacks. 2. Update the runtime shim in scripts/entrypoint.sh to call 'npx --yes backlog'. 3. Update test stubs/assertions in scripts/test-load-backlog.sh, test-entrypoint-opencode.sh, test-entrypoint-provider-commit.sh to expect 'npx --yes backlog'. 4. Update README.md (shim section, backlog-install-command input row, action.yml input description). 5. Run npm test.
<!-- SECTION:PLAN:END -->

## Implementation Notes

<!-- SECTION:NOTES:BEGIN -->
Changed loader and runtime shim from 'npx --no-install backlog' to 'npx --yes backlog' so npx resolves the backlog.md version declared in the checked out repository's package.json (installing it on demand when node_modules is not populated). Updated action.yml input description, README.md shim and input documentation, and the npx stubs/assertions in test-load-backlog.sh, test-entrypoint-opencode.sh, and test-entrypoint-provider-commit.sh. Validation passed: npm test (provider tests passed, load-backlog tests passed, entrypoint opencode tests passed, entrypoint provider-commit tests passed).

Root cause of the 0.0.5 runner failure: 'npx --yes backlog' (no --package) resolves the UNRELATED npm package named 'backlog' (an 'orchestrator for AI coding agents', v1.4.56), not 'backlog.md' (v1.47.1). That package's 'task' subcommand syntax differs ('backlog task task-6 --plain' -> 'unknown command task-6'). Fix: resolve via 'npx --no-install --package backlog.md backlog' so npx pulls the correct package, and add install_backlog_from_repo which reads the backlog.md version range from the target repo's package.json and runs 'npm install -g backlog.md@<range>' when the package is not already installed locally or globally. Updated entrypoint runtime shim, action.yml, README.md, and all three test stubs to the --package backlog.md invocation. Verified end-to-end with an isolated PATH: spec extraction yields '^1.47.0', npm install -g backlog.md@^1.47.0 runs, and subsequent npx resolution + task/instructions loading succeed. npm test green.
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Fixed the 0.0.5 runner failure where 'npx --yes backlog' resolved the unrelated npm 'backlog' orchestrator package instead of 'backlog.md'. The action now resolves Backlog.md via 'npx --no-install --package backlog.md backlog' and, when backlog.md is not installed, installs the version range declared in the target repository's package.json globally before retrying. Updated the runtime shim, action.yml, README.md, and all three test stubs. Verified end-to-end with an isolated PATH and npm test (all suites green).
<!-- SECTION:FINAL_SUMMARY:END -->
