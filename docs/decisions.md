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
  unexpected character. **(Superseded by the 2026-12-16 number-dot revision:
  `.` is now an operator, so `1.2.3` lexes as number `1.2`, operator `.`,
  number `3`.)**
- Empty input yields only an `eof` token at line 1, column 1. Invalid numbers
  are reported at the start of the number token; invalid characters at the
  offending character.
- Added the core EBNF grammar (program, statements, expressions, and operator
  precedence) to `docs/spec/00-core.md`. The existing number token rule,
  examples, and edge cases are retained. Reason: establishes a parser baseline
  for the shared grammar.
- Comments, backend keywords (`route`, `serve`, `respond`), and the helper
  nonterminals `type`, `array_lit`, `object_lit`, and `fn_expr` remain open;
  they are referenced but not yet specified, and no productions were invented
  for them.

## 2026-12-14
- Defined identifier and keyword tokens in `docs/spec/00-core.md`: an identifier
  starts with an ASCII letter or underscore and continues with letters, digits,
  or underscores. The core keywords are exactly `let`, `const`, `fn`, `if`,
  `else`, `while`, `return`, `true`, `false`, and `null`; they are reserved and
  can never be identifiers. The lexer emits keywords with kind `keyword` and
  other identifiers with kind `identifier`. Reason: the lexer tokenises
  keywords and identifiers with distinct kinds, and the spec referred vaguely
  to the core keyword list while describing keywords as identifiers.
- Defined string literals in `docs/spec/00-core.md`: a string is a double quote,
  any characters other than a double quote, then a closing double quote, with no
  escape handling yet. The `string` token's text includes the surrounding
  quotes, so the parser must strip them. An unterminated string is
  `error.UnterminatedString`, reported at the opening quote with diagnostic kind
  `unterminated_string`. Reason: the lexer now tokenises double-quoted strings
  with no escapes, includes quotes in the token text, and reports unterminated
  strings at the opening quote.

## 2026-12-16
- Clarified in `docs/spec/00-core.md` that a string may span multiple lines,
  that `line` and `column` advance normally across a newline inside a string,
  and that columns count bytes rather than Unicode characters. Reason: the
  lexer allows newlines in double-quoted strings, updates line and column while
  scanning them, and increments columns per byte, so non-ASCII text affects the
  columns of later tokens.
- Defined the operator and punctuation tokens in `docs/spec/00-core.md`: the
  exact set is `+ - * / % = == != < > <= >= && || ! ( ) { } [ ] , ; : .`, all
  with kind `operator`. Lexing uses longest match, so `<=`, `>=`, `==`, `!=`,
  `&&`, and `||` are single tokens; single-character operators match only when
  no longer operator matches. Reason: `.` is needed for member access, and
  longest match keeps `<=` and `==` (and the other two-character operators) as
  single tokens.
- Revised the `1.2.3` rule in `docs/spec/00-core.md`: it now lexes as the number
  `1.2`, the operator `.`, and the number `3`. Reason: the dot is a valid
  operator token for member access, so it is no longer an invalid character.
  This supersedes the earlier rule that a second dot in `1.2.3` was
  `InvalidCharacter`.

## 2026-12-17
- Added a `Parser rules` section to `docs/spec/00-core.md` mapping each rule in
  the existing core expression chain (`assign` through `primary`) to its
  operators/tokens, precedence level, associativity, and AST node
  (`AssignExpr`, `BinaryExpr`, `UnaryExpr`, `CallExpr`, `MemberExpr`,
  `IndexExpr`, `NumberLit`, `StringLit`, `BoolLit`, `NullLit`, `Identifier`,
  `ArrayLit`, `ObjectLit`, `FnExpr`). Assignment is lowest and primary highest;
  binary operators are left-associative, assignment and unary are
  right-associative, and postfix chains apply left-to-right. Reason:
  establishes the parser implementation contract for the existing grammar
  without changing any grammar rule. The unspecified `array_lit`, `object_lit`,
  and `fn_expr` productions are named only, not invented.
- Defined `args` in `docs/spec/00-core.md` as `args = [ expr { "," expr } ] ;`.
  An empty argument list `()` is allowed, arguments are comma-separated
  expressions, and a trailing comma is not allowed. Reason: specifies the call
  argument list used by the implemented postfix parser and closes the `args`
  helper nonterminal.
- Commit `d3dc4aa` implemented `args` argument-list parsing before the spec
  defined it; the spec was updated in commit `65044e2` to match the
  implementation. Reason: records the ordering between implementation and
  specification without rewriting earlier entries.
