# AGENTS.md

Rules for AI agents working in the Vaalai repository.

## Project
Vaalai is a small multi-paradigm web-oriented language. Source files use .val. A Zig transpiler translates them into Zig, built with build.zig and using http.zig.

## Commands
zig fmt <file>        format
zig build             build the compiler
zig build test        run all tests
zig build run -- examples/hello.val

## Specs and References
- Core grammar: docs/spec/00-core.md
- Functional: docs/spec/01-functional.md
- Backend: docs/spec/04-backend.md
- Full design: docs/report/

## Rules
- Read AGENTS.md and the matching docs/spec/ file before editing.
- One grammar rule or token rule per change. Each change has a test.
- Run zig fmt and zig build test before committing.
- Commit immediately when the change passes. Never run git push.
- Commit format: type(scope): short imperative subject
  Types: feat, fix, add, docs, test, refactor, style, chore, build, ci, perf
  Subject: lowercase, no full stop, at most 72 characters.
- CI: never trigger CI on your own. Ask the developer first. Add [ci] to the end of a commit subject only when the developer asks for it.
- Keep core keywords and operators unchanged in specification modules.
- If the spec and the code disagree, stop and ask.
- Out of scope for version 1: classes, modules, imports, async/await, regex, generics.