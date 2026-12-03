---
name: executing-plans-with-subagents
description: Use when executing an approved multi-task implementation plan by dispatching implementer and reviewer subagents; when deciding whether to act on reviewer findings; when a review/fix loop keeps expanding; or when a subagent edits outside its task.
---

# Executing Plans with Subagents

This skill is self-contained. Do not load other code-review or TDD skills as implicit dependencies.

## Mission

Deliver the approved feature accurately and safely. The goal is **verified acceptance**, not eliminating every possible concern or improving the entire codebase.

**Non-negotiable:** confirmed security/data-loss flaws, unmet acceptance criteria, and regressions introduced by this change cannot be silently deferred. If they cannot be resolved within the budget, stop the affected task and report the blocker; do not mark it done.

## Roles and authority

- **Coordinator (you):** owns scope, triage, budget, decisions, persistent task ledger (sole writer), and final delivery. Authorize in-scope fixes within the saved budget without asking the user per wave. Only the user can approve a material scope or plan change or extend the saved budget.
- **Implementer subagent:** implements exactly one task, runs focused verification and self-checks; does not spawn reviewers or other subagents.
- **Reviewer subagent:** independently reviews **only the task's baseline-to-current diff**, the task brief, and relevant immediate context. Read-only; reports findings and evidence; never edits code, dispatches agents, or creates new requirements.
- **Fixer:** makes **only coordinator-approved corrections**. Prefer the same implementer if resumable, except on wave 3 when an eligible `escalation-fixer` is available. No opportunistic cleanup.

If independent subagents are unavailable, state that limitation and execute the same roles sequentially without claiming independent review or marking its completion requirement met.

## Inputs / prerequisites

Use any approved repository-local Markdown plan at a stable path that supplies the content below. No particular filename, headings, template, or authoring skill is required. If missing, first write a minimal plan with acceptance criteria and obtain approval where required by the user's instruction. Do not treat reviewer suggestions as changes to an approved plan.

- **Feature:** goal, in/out of scope, applicable shared constraints and repository context, material assumptions or risks, observable acceptance criteria, and planned integration verification where applicable.
- **Tasks:** ordered, bounded tasks with unique, stable IDs. Each exact brief includes the objective, dependencies (or none), affected files or components, relevant interfaces, explicit out-of-scope boundaries, observable acceptance criteria, and focused checks with expected results. Include applicable shared constraints when dispatching the brief.
- **Revisions:** keep the same path and IDs for the same logical tasks, assign fresh IDs to new tasks, and explain material changes, removals or mappings, and affected dependencies.

The plan states approved intent and planned verification, not live baselines, actual results, review state, or progress. The coordinator captures and persists that evidence in the ledger. Approval comes from the user or a user-authorized workflow, not from a filename, revision digest, or recorded next action.

Never overwrite or revert unrelated user changes. Committing is outside this skill; leave it to the user or their workflow.

## Review budget

Per task: **one initial read-only review, up to three fix waves by default, and one independent targeted re-review per wave.** Use wave 2 or 3 only for confirmed in-scope blockers that remain or directly related blocking regressions from a fix. Use `escalation-fixer` on wave 3 when available and eligible; otherwise use the normal fixer. Blockers that cannot be resolved within the approved scope and saved budget → `BLOCKED`, **never accept**. Details and templates: [references/triage-and-fix.md](references/triage-and-fix.md).

## Execution procedure

Before any dispatch, triage decision, or status report, reread the relevant approved scope, acceptance criteria, and ledger record, and [reconcile plan or evidence changes](references/progress-ledger.md#resume-and-plan-revisions).

Follow the ledger's [checkpoint protocol](references/progress-ledger.md#checkpoint-protocol): save material facts before relying on them, keep `progress.md` within its [size budget](references/progress-ledger.md#placement-size-budget-and-compaction), and move superseded detail to `journal.md`. Record only material evidence: no log of every tool call, and no dispatch prompts. Carry the bound worktree and plan path through any handoff.

### 0. Preflight

1. Use the [ledger protocol](references/progress-ledger.md#locate-or-initialize) to bind the target worktree and approved plan path and locate the ledger. On every new session and context recovery, [resume](references/progress-ledger.md#resume-and-plan-revisions) before selecting work; skip still-valid completed work.
2. For each **new** task, snapshot and persist its original baseline before dispatch; on recovery reuse it. Run this from the target repository root; it needs an existing `HEAD` commit. A temporary index leaves the working tree and the user's staging untouched, and both snapshots exclude the entire runtime subtree, even tracked files:
   ```sh
   REPO_ROOT=$(git rev-parse --show-toplevel) || exit 1
   snap() (
     cd "$REPO_ROOT" || exit 1
     snap_dir=$(mktemp -d) || exit 1
     export GIT_INDEX_FILE="$snap_dir/index"
     trap 'rm -f "$GIT_INDEX_FILE" "$GIT_INDEX_FILE.lock"; rmdir "$snap_dir"' 0
     trap 'exit 1' HUP INT TERM
     git read-tree HEAD || exit 1
     git add -A -- . ':(top,exclude,literal).agent-work/executing-plans-with-subagents' || exit 1
     git rm -r -f --cached --ignore-unmatch -- ':(top,literal).agent-work/executing-plans-with-subagents' >/dev/null || exit 1
     git write-tree || exit 1
   )
   BASE=$(snap) || exit 1       # original baseline, new task only; persist before dispatch
   ```
3. Identify the task's acceptance criteria, in-scope files, and mandatory verification.
4. Do not undertake general refactors, test harness construction, framework migration, or unrelated failing-test repair without explicit authorization.

### 1. Dispatch implementer

Read [implementer-prompt.md](implementer-prompt.md). Supply **the exact task brief**, relevant architectural constraints, the expected result, out-of-scope constraints, and the intended verification. Keep context concise. One implementer writes at a time; avoid concurrent edits to a shared worktree.

Checkpoint before dispatch, and pass the runtime subtree as out of scope; implementers report evidence and never update the ledger.

On report:
- `DONE`: checkpoint the result before review; this is not task `DONE`.
- `NEEDS_CONTEXT`: answer essential questions before implementation resumes.
- `BLOCKED`: identify the precise blocker; don't silently pivot into infrastructure work.
- `DONE_WITH_CONCERNS`: triage concerns before review; do not automatically enlarge scope.

### 2. Construct bounded review package

Include only:
- Task brief and acceptance criteria
- Task-only diff against the saved original baseline (new files included; runtime subtree excluded):
  ```sh
  AFTER=$(snap) || exit 1
  git diff "$BASE" "$AFTER" -- || exit 1
  ```
- Changed-file list and key interfaces
- Implementer's test command/results and known limitations

If task changes are not separable from existing work, disclose that and review manually scoped changed files/hunks; do not imply perfect isolation.

### 3. Dispatch the one initial task review

Read [task-reviewer-prompt.md](task-reviewer-prompt.md). Make it **read-only** if tooling permits. Reviewer returns `PASS`, `PASS_WITH_NOTES`, or `BLOCK`, with evidence for every `BLOCKER`. No reviewer-written patches.

Reviewer may report a necessary critical issue discovered nearby, but it must show a concrete affected path or exploit/data-loss scenario. Broad architecture/performance speculation is not a blocker.

Checkpoint the review before advancing. Never repeat the initial review after fixes.

### 4. Coordinator triage (mandatory; never auto-fix a review list)

Classify every finding as `BLOCKER`, `UNKNOWN`, or `DEFER` using [references/triage-and-fix.md](references/triage-and-fix.md). Dispatch the fixer only for approved `BLOCKER`s, with exact file/line, reproduction, expected result, and boundaries.

Checkpoint the outcome, decisions, and deferred evidence before any fix dispatch.

### 5. Bounded fix waves → targeted re-review

Use the fix-wave and re-review templates in [references/triage-and-fix.md](references/triage-and-fix.md); **do not reopen a broad quality hunt**.

Reserve each wave in the ledger before dispatch and checkpoint each step after it, per the [checkpoint protocol](references/progress-ledger.md#checkpoint-protocol). Recovery never resets the budget.

If the completion criteria below are met, persist `DONE` and compact the record. Otherwise triage the targeted review, then continue or block under the fix policy. Never silently pass a blocking dependency; unaffected tasks may continue if safe.

### 6. Final feature verification and delivery

Read [references/final-verification.md](references/final-verification.md). Verify behavior across tasks once, using existing tools/tests. If a broader test suite fails, classify the failure by evidence rather than rewriting the test framework. Do not declare full success with unresolved required checks.

Resume outstanding feature checks instead of repeating valid ones, and checkpoint the results before delivery. Final verification adds no fix waves and no mandatory final reviewer.

Report: implemented scope; acceptance criteria; tests passed/failed/not run; remaining blockers; deferred observations (limited to actionable items). Never claim tests passed without results.

## Completion criteria

Task `DONE` requires all of:
1. Its acceptance criteria met.
2. Focused verification passing, or an explicit justified alternative that establishes acceptance if not executable; merely documenting an unavailable check is insufficient, and mandatory verification failures remain blocking.
3. Independent task review completed with no required acceptance left `UNVERIFIED`, including targeted re-review after a fix wave.
4. No unresolved `BLOCKER`s.
5. No unapproved scope expansion; evidence and final task state persisted.

Feature `DONE` additionally requires integration of tasks and required feature-level verification.

## Hard stop rules

- Reviewer creates a new requirement or recommends a framework migration → defer and return to approved scope.
- New failure appears → first classify *introduced / pre-existing / environment / unknown* with minimal diagnosis.
- Reviewer demands more edge-case tests without a concrete failure mode material to the task → defer.
- A required criterion cannot be verified with existing tests/tools or a justified acceptance-establishing alternative → mark `BLOCKED` and ask the user to accept it unverified or authorize the tooling. Never build a harness on your own judgment.
- Any subagent edits outside its assigned task → stop and inspect the saved-original-baseline-to-current diff as in step 2. Revert only hunks proven to be the subagent's out-of-scope edits; never revert user work. The snapshot cannot distinguish concurrent user edits, so stop for clarification if attribution is ambiguous.

## Related files

- [implementer-prompt.md](implementer-prompt.md)
- [task-reviewer-prompt.md](task-reviewer-prompt.md)
- [references/triage-and-fix.md](references/triage-and-fix.md)
- [references/progress-ledger.md](references/progress-ledger.md)
- [references/final-verification.md](references/final-verification.md)
