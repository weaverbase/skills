---
name: executing-plans-with-ledger
description: Manual use only. Load only when the user explicitly asks to use executing-plans-with-ledger by name. Save a Git snapshot before each task in the requested plan.
disable-model-invocation: true
---

# Executing plans with a ledger

Only the plan owner records snapshots. Before the first edit of each task, save one line in the progress log:

```markdown
- Before T2 | git tree 9c1e0f6b2d8a4e7c3b5f1a0d6e2c8b4a7f3d9e1c
```

The snapshot records files as they appear on disk, including non-ignored untracked files. It leaves the staging area untouched.

## Choose the progress log

Use the active plan's selected progress log, such as `progress.md` in its directory. If the plan has no log, use `<plan-name>.progress.md` beside it. For example, `plans/auth.md` uses `plans/auth.progress.md`.

If the log or active phase is ambiguous, stop before editing. Never start a second log.

Label the line with the task's ID from the plan. If the task has no ID, use its phase and item, such as `Before Phase 2 / item 3`.

## Save the snapshot

1. Look for the task's `Before <task> |` entry. On resume, reuse its original tree. If the entry is missing for work already underway or the tree is unavailable, report it. Never replace the baseline with partial work.
2. For a new task, run [snapshot.sh](scripts/snapshot.sh) from the target Git worktree. It needs a commit at `HEAD`. Replace `<skill-dir>` with the absolute directory containing this `SKILL.md`. Pass the log and other planning files to exclude as repository-relative paths. Omit files outside the repository. Pass no arguments if nothing needs exclusion.

	```sh
	sh "<skill-dir>/scripts/snapshot.sh" plans/auth.progress.md
	```

3. Only on success, record the full tree ID printed by the script under the active phase. Leave phase status unchanged. If the log has no phase sections, append the line at the end. If capture or saving fails, stop before editing.

To compare snapshots, rerun the script with the same exclusions and use `git diff <saved-tree> <new-tree> --`. Git can prune unreferenced trees.
