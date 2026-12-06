# Vaalai Core Specification

Status: draft. Source of truth for the shared grammar. Copy the core grammar from the project report here.

## Lexical structure

### Number token

Token kind: `number`.

Rule: one or more decimal digits, optionally followed by `.` and one or more
decimal digits.

```ebnf
number = digit, { digit }, [ ".", digit, { digit } ];
digit  = "0" | "1" | "2" | "3" | "4" | "5" | "6" | "7" | "8" | "9";
```

Examples of valid numbers: `0`, `42`, `3.14`, `100.0`.

Rules and edge cases:

- A number always starts with a digit. A leading `.` does not begin a number.
- A trailing decimal point, such as `1.`, is rejected with diagnostic kind
  `invalid_number` (`InvalidNumber`). A `.` must be followed by at least one
  digit.
- A second dot, as in `1.2.3`, does not extend the number. The lexer emits a
  `number` token for `1.2`, then rejects the following `.` with diagnostic kind
  `invalid_character` (`InvalidCharacter`). The second dot is not reported as
  `InvalidNumber`.
- Empty input produces only an `eof` token at line 1, column 1.

Diagnostics:

- Invalid numbers are positioned at the start of the number token.
- Invalid characters are positioned at the offending character.
- Every diagnostic carries a kind, line, and column.

Numbers cover both integer and decimal literals; there is no separate integer
token.
