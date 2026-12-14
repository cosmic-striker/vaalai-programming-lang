# Design Decisions

## Open
- Add http.zig dependency URL and hash to build.zig.zon.
- Confirm the name Vaalai and the .val extension with the supervisor.

## 2026-12-05
- Zig version pinned to 0.17.1 (stable, released 2026-11-02).
- Target language is Zig. Reason: required by the project brief; native output.

## 2026-12-06
- Number literals use a single `number` token: one or more digits, optionally
  followed by `.` and one or more digits (e.g. `0`, `42`, `3.14`, `100.0`).
  Reason: covers integer and decimal literals without a separate integer token.
- A trailing dot such as `1.` is `InvalidNumber`, reported at the start of the
  number token. Reason: a decimal point must be followed by at least one digit.
- A second dot such as `1.2.3` is not part of the number: the lexer emits
  `number` for `1.2`, then rejects the following `.` as `InvalidCharacter` at
  the offending dot. Reason: after a complete number, the next `.` is simply an
  unexpected character.
- Empty input yields only an `eof` token at line 1, column 1. Invalid numbers
  are reported at the start of the number token; invalid characters at the
  offending character.
- Added the core EBNF grammar (program, statements, expressions, and operator
  precedence) to `docs/spec/00-core.md`. The existing number token rule,
  examples, and edge cases are retained. Reason: establishes a parser baseline
  for the shared grammar.
- Identifiers, string and escape rules, comments, backend keywords (`route`,
  `serve`, `respond`), and the helper nonterminals `type`, `args`, `array_lit`,
  `object_lit`, and `fn_expr` remain open; they are referenced but not yet
  specified, and no productions were invented for them.
- Defined identifier and keyword tokens in `docs/spec/00-core.md`: an identifier
  starts with an ASCII letter or underscore and continues with letters, digits,
  or underscores; keywords are identifiers matching the core keyword list. The
  identifier bullet was removed from the Open list, while string/escape rules,
  comments, and backend keywords remain open. Reason: the lexer now tokenises
  identifiers and classifies keywords, and the spec is being brought in line.
