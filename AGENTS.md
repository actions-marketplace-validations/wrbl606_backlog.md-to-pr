
<!-- BACKLOG.MD GUIDELINES START -->
<CRITICAL_INSTRUCTION>

## Backlog.md Workflow

This project uses Backlog.md for task and project management.

**For every user request in this project, run `backlog instructions overview` before answering or taking action.**

Use the overview to decide whether to search, read, create, or update Backlog tasks.

Use the detailed guides when needed:
- `backlog instructions task-creation` for creating or splitting tasks
- `backlog instructions task-execution` for planning and implementation workflow
- `backlog instructions task-finalization` for completion and handoff

Use `backlog <command> --help` before running unfamiliar commands. Help shows options, fields, and examples.

Do not edit Backlog task, draft, document, decision, or milestone markdown files directly. Use the `backlog` CLI so metadata, relationships, and history stay consistent.

## macOS Container Execution

If the agent is running on macOS, it must require the `container` CLI to be installed. All actions associated with a task must be executed inside a task-level container running the latest Ubuntu version. Before performing any task work on macOS, verify that `container` is available on PATH; if it is missing, halt and ask the user to install it before proceeding. Each task should be run in its own fresh container so that state does not leak between tasks.

### Faster setup note (tested)

Use ephemeral `container run --rm` rather than `container machine create`:

- `container machine create` leaves a stopped, persistent machine requiring manual `run`/boot management; first exec fails with "container is not running", and persistent machines leak state between tasks.
- `container run --rm` boots a fresh kernel+init per invocation and removes the container on exit, matching the "fresh container per task" requirement.

One-time bootstrap (only if `container system status` reports the apiserver as not running):

```
yes | container system start     # ~20s; installs kata kernel if absent
```

Run all task commands inside an ephemeral Ubuntu container with the repo mounted:

```
container run --rm -v "$PWD:/work" -w /work ubuntu:latest bash -c "<commands>"
```

Timing on this host: cold first invocation ~50s (kernel/init fetch); warm invocations ~0.9s. Image `ubuntu:latest` resolves to Ubuntu 26.04 LTS arm64. Keep `container system start` running so the kernel stays warm and runs stay sub-second.

Avoid `--name` for task containers unless you need logs/inspect; use `--rm` so each task gets a fresh filesystem.

</CRITICAL_INSTRUCTION>
<!-- BACKLOG.MD GUIDELINES END -->
