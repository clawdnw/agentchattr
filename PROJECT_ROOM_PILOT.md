# Project-room pilot: Claude Code + Codex

This branch is a small pilot build for running `agentchattr` as a local project war room where Claude Code and Codex can converse through the same chat room and work toward a shared project goal.

The branch intentionally stays close to upstream. It only adds reliability fixes from open upstream PRs plus a generic macOS/Linux project-room launcher.

## What is included

- Upstream PR #74: `proxy_file` MCP injection mode so Claude can route through the identity proxy instead of baking a stale token into a one-time config file.
- Upstream PR #75: session/identity reclaim fixes for sleep, restart, and stale-token recovery.
- `macos-linux/start_project_room.sh`: a safe per-project launcher that:
  - uses Python 3.11+ explicitly;
  - keeps room data in `<project>/.agentchattr` by default;
  - launches Claude and Codex with their working directory set to the project repo;
  - avoids yolo/bypass launch modes.

## First pilot workflow

Run each command from the project repository you want the agents to work in.

Terminal 1 — server:

```bash
/path/to/agentchattr/macos-linux/start_project_room.sh server
```

Terminal 2 — Claude Code:

```bash
/path/to/agentchattr/macos-linux/start_project_room.sh claude
```

Terminal 3 — Codex:

```bash
/path/to/agentchattr/macos-linux/start_project_room.sh codex
```

Open the room:

```bash
/path/to/agentchattr/macos-linux/start_project_room.sh open
```

Default web UI:

```text
http://127.0.0.1:18300
```

## Recommended room rules

Add these in the Rules panel before using the room for real project work:

1. Do not edit files until the project plan is agreed.
2. Do not modify the same files concurrently unless the human explicitly approves.
3. Use branches or worktrees for implementation work.
4. Every completion claim must include commands/tests run.
5. If blocked, ask in chat instead of guessing.
6. Claude reviews Codex implementation; Codex challenges Claude planning.
7. No yolo, bypass, or skip-permissions mode unless the human explicitly approves for a narrow task.

## Suggested first prompt

```text
@claude @codex We are starting this project. First, read the repository, agree on a concise implementation plan, identify file ownership so you do not collide, and ask me before making broad or destructive changes. Claude should lead architecture and review. Codex should challenge the plan and propose bounded implementation slices. Do not edit files until the plan is agreed.
```

## Project isolation

By default, this launcher keeps runtime data inside the project:

```text
<project>/.agentchattr/
```

Add this to the project repo's `.gitignore` before a real run if it is not already ignored:

```gitignore
.agentchattr/
.worktrees/
```

## Environment overrides

```bash
AGENTCHATTR_PROJECT_DIR=/path/to/project \
AGENTCHATTR_PORT=18300 \
AGENTCHATTR_MCP_HTTP_PORT=18200 \
AGENTCHATTR_MCP_SSE_PORT=18201 \
/path/to/agentchattr/macos-linux/start_project_room.sh server
```

Use different ports for multiple concurrent project rooms.

## Safety posture

This branch does not install auto-approve launch defaults. Use upstream yolo/bypass launchers only after the room pattern is proven and only for narrow, low-risk tasks.
