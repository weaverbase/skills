---
name: executing-plans-with-ledger
description: Use when executing an approved multi-step implementation plan yourself, without dispatching implementer or reviewer subagents, when the work may be interrupted, restarted, or span sessions or context compactions. Not for writing plans or one-off edits.
---

# Executing Plans with a Ledger

This skill is self-contained. Do not load other code-review or TDD skills as implicit dependencies. One agent implements, verifies, and self-checks every task, and keeps a durable ledger so work survives interruption, restart, and context compaction.

## Mission

Deliver the approved feature accurately and safely. The goal is **verified acceptance**, not eliminating every possible concern or improving the entire codebase.

**Non-negotiable:** confirmed security/data-loss flaws, unmet acceptance criteria, and regressions introduced by this change cannot be silently deferred. If they cannot be resolved within the budget, stop the affected task and report the blocker; do not mark it done.

## Inputs

Use an approved repository-local Markdown plan at a stable path with unique, stable task IDs, observable acceptance criteria, and focused checks per task. If none exists, draft a minimal plan with task IDs and acceptance criteria at a stable path and get approval before executing it. The plan holds intent, never progress; the ledger holds progress. Never overwrite or revert unrelated user changes. Committing is outside this skill.

## Fix-attempt budget

Per task, up to **three fix attempts** by default. An attempt is one correction made after a required check or the self-check fails with an in-scope cause. Diagnostics alone do not consume one.

- Increment the counter in the ledger **before** changing files. Recovery continues the reserved attempt and never resets the counter.
- Each attempt needs new evidence or a changed approach. Never repeat a failed correction on unchanged evidence.
- After the third unresolved attempt, persist `BLOCKED` with evidence and the smallest next step, then ask the user. Only explicit user authorization extends the limit, by a finite amount recorded before the next attempt.

## Procedure

Before any task, decision, or status report, reread the task's acceptance criteria and its ledger record.

Follow the ledger's [checkpoint protocol](references/progress-ledger.md#checkpoint-protocol): save material facts before relying on them, keep `progress.md` within its [size budget](references/progress-ledger.md#placement-size-budget-and-compaction), and move superseded detail to `journal.md`. Record only material evidence, not every tool call.

**Recovery.** On every new session, restart, or context compaction, run [resume](references/progress-ledger.md#resume-and-plan-revisions) before any edit. Answer five questions from the ledger and Git: where execution is, what is still valid, what is blocked or deferred, how many attempts remain, and the one next action. Skip still-valid completed work. Never reset the attempt counter or retry a recorded failed correction on unchanged evidence.

### 0. Preflight

1. Use the [ledger protocol](references/progress-ledger.md#locate-or-initialize) to bind the target worktree and approved plan path and locate or initialize the ledger.
2. For each **new** task, snapshot and persist its original baseline before the first edit; on recovery reuse it. Run this from the target repository root; it needs an existing `HEAD` commit. A temporary index leaves the working tree and the user's staging untouched, and both snapshots exclude the entire runtime subtree, even tracked files:
   ```sh
   REPO_ROOT=$(git rev-parse --show-toplevel) || exit 1
   snap() (
     cd "$REPO_ROOT" || exit 1
     snap_dir=$(mktemp -d) || exit 1
     export GIT_INDEX_FILE="$snap_dir/index"
     trap 'rm -f "$GIT_INDEX_FILE" "$GIT_INDEX_FILE.lock"; rmdir "$snap_dir"' 0
     trap 'exit 1' HUP INT TERM
     git read-tree HEAD || exit 1
     git add -A -- . ':(top,exclude,literal).agent-work/executing-plans-with-ledger' || exit 1
     git rm -r -f --cached --ignore-unmatch -- ':(top,literal).agent-work/executing-plans-with-ledger' >/dev/null || exit 1
     git write-tree || exit 1
   )
   BASE=$(snap) || exit 1       # original baseline, new task only; persist before editing
   ```
3. Identify the task's acceptance criteria, in-scope files, and mandatory verification.
4. Do not undertake general refactors, test harness construction, framework migration, or unrelated failing-test repair without explicit authorization.

### 1. Per task

1. Checkpoint the baseline, then implement within the task's scope.
2. Checkpoint the result, then run the focused checks.
3. If a check fails, triage the cause (*introduced / pre-existing / environment / unknown*) with minimal diagnosis. Fix in-scope causes under the [budget](#fix-attempt-budget), checkpointing each step. Defer unrelated failures; do not fix them.
4. Self-check once checks pass: reread the acceptance criteria and inspect the task-only diff for unmet criteria and out-of-scope edits.
   ```sh
   AFTER=$(snap) || exit 1
   git diff "$BASE" "$AFTER" --
   ```
   If changes are not separable from existing work, disclose that; do not imply perfect isolation.
5. If the [completion criteria](#completion-criteria) are met, persist `DONE` and compact the record. Otherwise continue or block. Never silently pass a blocking dependency; unaffected tasks may continue if safe.

### 2. Final verification and delivery

Verify behavior across tasks once, using existing tools and tests, and checkpoint the results in `Feature Verification`. Classify a broader failure by evidence rather than rewriting the test framework. Final verification adds no fix attempts. Do not declare full success with unresolved required checks.

Report: implemented scope; acceptance criteria; tests passed, failed, or not run; remaining blockers; actionable deferred observations. State that verification was **self-check only, with no independent review**. Never claim tests passed without results.

## Completion criteria

Task `DONE` requires all of:
1. Its acceptance criteria met.
2. Focused verification passing, or an explicit justified alternative that establishes acceptance if not executable; merely documenting an unavailable check is insufficient, and mandatory verification failures remain blocking.
3. Self-check completed against the baseline-to-current diff, with no required acceptance left unverified.
4. No unresolved blockers.
5. No unapproved scope expansion; evidence and final task state persisted.

Feature `DONE` additionally requires integration of tasks and required feature-level verification. Never claim independent review.

## Hard stop rules

- Ambiguous ledger identity, plan binding, or authority: stop and clarify.
- Edits that cannot be attributed to you or the user: stop; never revert user work.
- A required criterion cannot be verified with existing tests/tools or a justified acceptance-establishing alternative → mark `BLOCKED` and ask the user to accept it unverified or authorize the tooling. Never build a harness on your own judgment.
- Newly discovered requirements or a needed framework migration: record and propose a plan revision; do not expand scope.

## Related files

- [references/progress-ledger.md](references/progress-ledger.md)
