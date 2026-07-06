---
id: TASK-9
title: Use Backlog.md version from target repo via npx
status: Done
assignee:
  - '@opencode'
created_date: '2026-07-06 12:09'
updated_date: '2026-07-06 12:12'
labels: []
dependencies: []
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
<!-- SECTION:NOTES:END -->

## Final Summary

<!-- SECTION:FINAL_SUMMARY:BEGIN -->
Switched Backlog.md resolution from 'npx --no-install backlog' to 'npx --yes backlog' in scripts/load-backlog.sh and the runtime shim in scripts/entrypoint.sh, so the workflow uses the backlog.md version pinned in the target repository's package.json (auto-installing via npx when needed). Documented the new resolution order in README.md and action.yml. Updated all three test stubs to the npx --yes backlog invocation path; npm test passes with all suites green.
<!-- SECTION:FINAL_SUMMARY:END -->
