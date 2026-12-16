# Vaalai Core Specification

Status: draft. Source of truth for the shared grammar.

## Grammar

The core grammar is expressed in EBNF. Terminals are written as quoted
literals; `IDENT` and `NUMBER`/`STRING` are token classes defined elsewhere in
the spec.

```ebnf
program     = { statement } ;
statement   = var_decl | expr_stmt | block | if_stmt | while_stmt | return_stmt ;
var_decl    = ( "let" | "const" ) IDENT [ ":" type ] "=" expr ";" ;
block       = "{" { statement } "}" ;
if_stmt     = "if" "(" expr ")" block [ "else" ( if_stmt | block ) ] ;
while_stmt  = "while" "(" expr ")" block ;
return_stmt = "return" [ expr ] ";" ;
expr_stmt   = expr ";" ;
expr        = assign ;
assign      = IDENT "=" assign | logic_or ;
logic_or    = logic_and { "||" logic_and } ;
logic_and   = equality { "&&" equality } ;
equality    = compare { ( "==" | "!=" ) compare } ;
compare     = term { ( "<" | ">" | "<=" | ">=" ) term } ;
term        = factor { ( "+" | "-" ) factor } ;
factor      = unary { ( "*" | "/" | "%" ) unary } ;
unary       = ( "!" | "-" ) unary | postfix ;
postfix     = primary { "(" args ")" | "." IDENT | "[" expr "]" } ;
primary     = NUMBER | STRING | "true" | "false" | "null" | IDENT | "(" expr ")" | array_lit | object_lit | fn_expr ;
```

Helper nonterminals `type`, `args`, `array_lit`, `object_lit`, and `fn_expr`
are referenced by the grammar above but are not yet specified.

## Open

The following are not yet defined:

- comments
- backend keywords: `route`, `serve`, `respond`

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
  `number` token for `1.2`, then an `operator` token for `.`, then a `number`
  token for `3`. The second dot is not reported as `InvalidNumber` or
  `InvalidCharacter`.
- Empty input produces only an `eof` token at line 1, column 1.

Diagnostics:

- Invalid numbers are positioned at the start of the number token.
- Invalid characters are positioned at the offending character.
- Every diagnostic carries a kind, line, and column.

Numbers cover both integer and decimal literals; there is no separate integer
token.

### Operator and punctuation tokens

Token kind: `operator`.

The exact set of operator and punctuation tokens is:

`+ - * / % = == != < > <= >= && || ! ( ) { } [ ] , ; : .`

Rules:

- All of these tokens have kind `operator`.
- Lexing uses longest match: `<=`, `>=`, `==`, `!=`, `&&`, and `||` are each
  single tokens.
- A single-character operator or punctuation token matches only when no longer
  operator matches. For example, `<` followed by `=` is the single token `<=`,
  while a standalone `<` is the token `<`.

### Identifier and keyword tokens

Token kinds: `identifier` and `keyword`.

Rule: an identifier starts with a letter (`a-z`, `A-Z`) or underscore (`_`), and
continues with letters, digits (`0-9`), or underscores.

- The first character is a letter (`a-z`, `A-Z`) or underscore (`_`).
- Subsequent characters are letters, digits (`0-9`), or underscores.
- The core keywords are exactly: `let`, `const`, `fn`, `if`, `else`, `while`,
  `return`, `true`, `false`, and `null`. These keywords are reserved and can
  never be identifiers.
- The lexer emits a keyword with kind `keyword`; any other identifier uses kind
  `identifier`.
- Edge case: `1abc` is tokenised as the number `1` followed by the identifier
  `abc`, not as a single token.

### String token

Token kind: `string`.

Rule: a string is a double quote (`"`), then any characters other than a double
quote, then a closing double quote. There is no escape handling yet, so a
backslash has no special meaning and `\"` does not embed a quote.

```ebnf
string = '"', { any character except '"' }, '"';
```

Rules and edge cases:

- A string may span multiple lines: a newline is any other character except a
  double quote, so it is permitted inside a string.
- Line and column advance normally across a newline inside a string: `line`
  increments by one, `column` resets to 1, then continues on the new line.
- Columns count bytes, not characters. A non-ASCII character inside or outside
  a string therefore affects the columns of later tokens.
- The token's text includes the surrounding quotes (for example, the source
  `"hi"` produces a `string` token whose text is `"hi"`). The parser must strip
  the surrounding quotes to obtain the string value.
- An unterminated string, such as `"abc` with no closing quote, is rejected with
  `error.UnterminatedString`. The diagnostic has kind `unterminated_string` and
  is positioned at the opening quote.

Diagnostics:

- Unterminated strings are positioned at the opening quote of the string token.
