# Weaverbase Skills

Public agent skills for applying practical engineering defaults across projects. The guidance is general-purpose and not limited to any specific codebase.

## Included Skills

Each skill is self-contained and can be installed independently. None requires another skill or a third-party skill collection.

### `writing-commit-messages`

Use when writing, amending, or reviewing git commit messages.

- Format messages as `<type>(<optional scope>): <short description>`
- Add an optional body and footers after a blank line

### `designing-cohesive-services`

Use when adding business logic to the service layer or deciding how it is grouped.

- Choosing between a cohesive service method, standalone function, query module, and pure helper
- Grouping operations by shared state, resource, or invariant
- Avoiding pass-through wrappers, class-per-action services, and mandatory layers

### `keeping-entry-points-thin`

Use when implementing or changing HTTP handlers, server actions, CLI commands, jobs, or workers.

- Business logic in the service layer; entry points validate, call the service, and map output
- Litmus: callable unchanged from CLI, API, and job means it belongs in the service layer
- Services take domain types, return typed results, and raise domain errors, never transport exceptions
- Interfaces map domain errors to HTTP status or exit code; a new interface never changes a service

### `handling-distributed-consistency`

Advanced. Use when effects must not be lost, code retries automatically, concurrent requests contend for the same data, or a workflow changes an external system in several steps.

- Use an outbox when an effect must survive a crash after commit
- Make automatic retries safe; leave user-initiated retry policy to the project
- Guard races only on contended, costly data, and reconcile multi-step external changes

### `validating-at-boundaries`

Use when defining request/response schemas, parsing external payloads, forms, or environment configuration.

- Put shape and format constraints on schemas at real boundaries
- Pass typed values inward while keeping current-state business rules in the service layer
- Default to Pydantic v2 or Zod 4 and derive related shapes without duplicating fields

### `writing-python`

Use when changing Python code, FastAPI dependencies, Python contracts, PDF processing, logging, or tests.

- Use modern type hints, dictionary merging, and `pytest`
- Prefer `pypdfium2` for reading and rendering PDFs; avoid `pdf2image` and PyMuPDF for license reasons
- Prefer discoverable nominal contracts over internal `Protocol` abstractions
- Use async FastAPI database access and apply the bundled logging template as app-local configuration

### `writing-typescript`

Use when changing TypeScript/JavaScript, React/Next.js, Node.js file operations, or tests.

- Use ESM, `const`/`let`, `async`/`await`, and `vitest` or `jest`
- Follow function-component and App Router conventions for new work
- Use `node:` built-in imports and promise-based filesystem APIs

### `writing-rust`

Use when changing Rust error handling, string ownership, or async runtime code.

- Propagate errors with `Result` and `?`
- Borrow strings where practical instead of allocating or cloning unnecessarily
- Follow current Tokio patterns without production `unwrap`/`expect`

### `writing-go`

Use when changing Go error handling, concurrency, HTTP servers, logging, tests, or module tooling.

- Use the newest idioms the module's `go` directive allows (`any`, `slices`, `slog`, method-aware `ServeMux`)
- Wrap errors with `%w`, pass `context.Context` through I/O, and give every goroutine an exit
- Prefer the standard library, keep the project's existing choices, and start with a flat layout

### `writing-container-configs`

Use when changing Dockerfiles or Docker Compose configuration.

- Use specific image tags, multi-stage builds, and non-root runtime users
- Follow the current Compose Specification without a top-level `version`
- Use mappings for environment variables and labels, quoting YAML-sensitive values
- Limit container log growth with `json-file` `max-size` and `max-file`

### `designing-sql-schemas`

Use when changing SQL schemas, migrations, transactions, JSON/timestamp columns, or database query APIs.

- Prefer PostgreSQL `JSONB` and timezone-aware timestamps
- Let the owning operation commit, and keep external effects before or after the transaction
- Add migrations rather than editing applied ones, and prefer additive steps over data-losing ones
- Default to async database APIs (context-aware calls in Go) and parameterize SQL

### `writing-implementation-plans`

Use when writing, repairing, or revising a multi-step implementation plan, not when executing one or making a straightforward edit.

- Ground the design in the repository and discuss material choices and the scope with the user before finalizing
- Define bounded tasks with explicit dependencies, observable acceptance criteria, and planned checks

### `executing-plans-with-subagents`

Use when executing an approved multi-task plan with implementer and reviewer subagents.

- One implementer and one initial bounded, read-only review per task
- Confirmed in-scope blockers can receive up to three fix waves by default, each with focused checks and a targeted re-review; wave 3 uses `escalation-fixer` when available and eligible
- Blockers that cannot be resolved within scope and budget stop the affected task instead of shipping

### `executing-plans-with-ledger`

Use when executing an approved multi-step plan yourself, without subagents, and the work may be interrupted or span sessions.

- A durable, bounded execution ledger lets work resume after a restart or context compaction without repeating valid work
- Up to three fix attempts per task by default; the attempt counter survives recovery
- One agent implements and self-checks; delivery states that no independent review happened

## Works Well Together

For an endpoint backed by a database, service design, thin entry points, boundary validation, and transaction handling cover different decisions. Add the relevant language skill for stack conventions. These combinations are suggestions, not dependencies.

Optionally pair `writing-implementation-plans` with either `executing-plans-with-subagents` or `executing-plans-with-ledger`: the former writes a reviewable plan; the latter two each use a durable execution ledger to track evidence and resume work. Either executor also accepts compatible, approved plans written independently, with no required template or authoring skill.

## Migration

`using-weaverbase` has been replaced by the focused skills above and is no longer provided. Existing users should install the full set or select the skills relevant to their work. The former shared references now live inside their owning skills.

`commit-messages` has been renamed to `writing-commit-messages`. Existing users should reinstall it under the new name, for example `npx skills add weaverbase/skills@writing-commit-messages`.

## Install

Install the full skill set:

```bash
npx skills add weaverbase/skills
```

Install only `designing-cohesive-services`:

```bash
npx skills add weaverbase/skills@designing-cohesive-services
```

Install for a specific agent:

```bash
npx skills add weaverbase/skills --agent codex
```
