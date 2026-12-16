const std = @import("std");
const diagnostics = @import("diagnostics.zig");
const token = @import("token");

pub const Token = struct {
    kind: token.Kind,
    text: []const u8,
    line: u32,
    column: u32,
};

pub const Diagnostic = diagnostics.Diagnostic;
pub const DiagnosticKind = diagnostics.Kind;

fn isKeyword(text: []const u8) bool {
    for (token.keywords) |keyword| {
        if (std.mem.eql(u8, keyword, text)) return true;
    }
    return false;
}

fn isIdentifierContinue(char: u8) bool {
    return std.ascii.isAlphanumeric(char) or char == '_';
}

// Longest operators must come first so `<=` wins over `<`.
const operators = [_][]const u8{
    "==", "!=", "<=", ">=", "&&", "||",
    "+",  "-",  "*",  "/",  "%",  "=",
    "<",  ">",  "!",  "(",  ")",  "{",
    "}",  "[",  "]",  ",",  ";",  ":",
    ".",
};

fn operatorLength(source: []const u8) ?usize {
    for (operators) |operator| {
        if (std.mem.startsWith(u8, source, operator)) return operator.len;
    }
    return null;
}

/// Tokenise `source`. The returned tokens reference `source`; the caller owns
/// only the token slice and must free it with `allocator`. On a lexical error,
/// `diagnostic` is set to the position of the offending token.
pub fn lex(
    allocator: std.mem.Allocator,
    source: []const u8,
    diagnostic: *Diagnostic,
) (error{ InvalidCharacter, InvalidNumber, UnterminatedString } || std.mem.Allocator.Error)![]Token {
    var tokens: std.ArrayList(Token) = .empty;
    errdefer tokens.deinit(allocator);

    var index: usize = 0;
    var line: u32 = 1;
    var column: u32 = 1;

    while (index < source.len) {
        const char = source[index];
        switch (char) {
            ' ', '\t', '\r' => {
                index += 1;
                column += 1;
            },
            '\n' => {
                index += 1;
                line += 1;
                column = 1;
            },
            '0'...'9' => {
                const start = index;
                const token_line = line;
                const token_column = column;

                while (index < source.len and std.ascii.isDigit(source[index])) : (index += 1) {
                    column += 1;
                }

                if (index < source.len and source[index] == '.') {
                    if (index + 1 >= source.len or !std.ascii.isDigit(source[index + 1])) {
                        diagnostic.* = .{
                            .kind = .invalid_number,
                            .line = token_line,
                            .column = token_column,
                        };
                        return error.InvalidNumber;
                    }
                    index += 1;
                    column += 1;
                    while (index < source.len and std.ascii.isDigit(source[index])) : (index += 1) {
                        column += 1;
                    }
                }

                try tokens.append(allocator, .{
                    .kind = .number,
                    .text = source[start..index],
                    .line = token_line,
                    .column = token_column,
                });
            },
            'a'...'z', 'A'...'Z', '_' => {
                const start = index;
                const token_line = line;
                const token_column = column;

                index += 1;
                column += 1;
                while (index < source.len and isIdentifierContinue(source[index])) : (index += 1) {
                    column += 1;
                }

                const text = source[start..index];
                try tokens.append(allocator, .{
                    .kind = if (isKeyword(text)) .keyword else .identifier,
                    .text = text,
                    .line = token_line,
                    .column = token_column,
                });
            },
            '"' => {
                const start = index;
                const token_line = line;
                const token_column = column;

                index += 1;
                column += 1;
                while (index < source.len and source[index] != '"') {
                    if (source[index] == '\n') {
                        line += 1;
                        column = 1;
                    } else {
                        column += 1;
                    }
                    index += 1;
                }

                if (index >= source.len) {
                    diagnostic.* = .{
                        .kind = .unterminated_string,
                        .line = token_line,
                        .column = token_column,
                    };
                    return error.UnterminatedString;
                }

                index += 1;
                column += 1;
                try tokens.append(allocator, .{
                    .kind = .string,
                    .text = source[start..index],
                    .line = token_line,
                    .column = token_column,
                });
            },
            else => {
                if (operatorLength(source[index..])) |length| {
                    try tokens.append(allocator, .{
                        .kind = .operator,
                        .text = source[index .. index + length],
                        .line = line,
                        .column = column,
                    });
                    index += length;
                    column += @intCast(length);
                    continue;
                }

                diagnostic.* = .{
                    .kind = .invalid_character,
                    .line = line,
                    .column = column,
                };
                return error.InvalidCharacter;
            },
        }
    }

    try tokens.append(allocator, .{
        .kind = .eof,
        .text = source[source.len..],
        .line = line,
        .column = column,
    });

    return tokens.toOwnedSlice(allocator);
}
