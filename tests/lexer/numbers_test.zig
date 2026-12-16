const std = @import("std");
const lexer = @import("lexer");

fn dumpTokens(allocator: std.mem.Allocator, tokens: []const lexer.Token) ![]u8 {
    var out: std.Io.Writer.Allocating = .init(allocator);
    errdefer out.deinit();

    for (tokens) |tok| {
        try out.writer.print("{s}@{d}:{d}:{s}\n", .{
            @tagName(tok.kind),
            tok.line,
            tok.column,
            tok.text,
        });
    }

    return out.toOwnedSlice();
}

fn expectDiagnostic(
    expected_kind: lexer.DiagnosticKind,
    expected_line: u32,
    expected_column: u32,
    diagnostic: lexer.Diagnostic,
) !void {
    try std.testing.expectEqual(expected_kind, diagnostic.kind);
    try std.testing.expectEqual(expected_line, diagnostic.line);
    try std.testing.expectEqual(expected_column, diagnostic.column);
}

test "number token dump" {
    const source = "0 42 3.14 100.0\n7";

    var diagnostic: lexer.Diagnostic = undefined;
    const tokens = try lexer.lex(std.testing.allocator, source, &diagnostic);
    defer std.testing.allocator.free(tokens);

    const dump = try dumpTokens(std.testing.allocator, tokens);
    defer std.testing.allocator.free(dump);

    try std.testing.expectEqualStrings(
        \\number@1:1:0
        \\number@1:3:42
        \\number@1:6:3.14
        \\number@1:11:100.0
        \\number@2:1:7
        \\eof@2:2:
        \\
    , dump);
}

test "invalid number diagnostic position" {
    var diagnostic: lexer.Diagnostic = undefined;

    try std.testing.expectError(
        error.InvalidNumber,
        lexer.lex(std.testing.allocator, "\n  12.", &diagnostic),
    );

    try expectDiagnostic(.invalid_number, 2, 3, diagnostic);
}

test "trailing decimal point is an invalid number" {
    var diagnostic: lexer.Diagnostic = undefined;

    try std.testing.expectError(
        error.InvalidNumber,
        lexer.lex(std.testing.allocator, "1.", &diagnostic),
    );

    try expectDiagnostic(.invalid_number, 1, 1, diagnostic);
}

test "unexpected character is invalid" {
    var diagnostic: lexer.Diagnostic = undefined;

    try std.testing.expectError(
        error.InvalidCharacter,
        lexer.lex(std.testing.allocator, "@", &diagnostic),
    );

    try expectDiagnostic(.invalid_character, 1, 1, diagnostic);
}

test "second dot is an operator token" {
    var diagnostic: lexer.Diagnostic = undefined;
    const tokens = try lexer.lex(std.testing.allocator, "1.2.3", &diagnostic);
    defer std.testing.allocator.free(tokens);

    const dump = try dumpTokens(std.testing.allocator, tokens);
    defer std.testing.allocator.free(dump);

    try std.testing.expectEqualStrings(
        \\number@1:1:1.2
        \\operator@1:4:.
        \\number@1:5:3
        \\eof@1:6:
        \\
    , dump);
}

test "invalid character after a number cleans up tokens" {
    var diagnostic: lexer.Diagnostic = undefined;

    try std.testing.expectError(
        error.InvalidCharacter,
        lexer.lex(std.testing.allocator, "1 @", &diagnostic),
    );
}

test "invalid number after a number cleans up tokens" {
    var diagnostic: lexer.Diagnostic = undefined;

    try std.testing.expectError(
        error.InvalidNumber,
        lexer.lex(std.testing.allocator, "1 2.", &diagnostic),
    );
}

test "empty input yields only an eof token" {
    var diagnostic: lexer.Diagnostic = undefined;
    const tokens = try lexer.lex(std.testing.allocator, "", &diagnostic);
    defer std.testing.allocator.free(tokens);

    try std.testing.expectEqual(@as(usize, 1), tokens.len);
    try std.testing.expect(tokens[0].kind == .eof);
    try std.testing.expectEqualStrings("", tokens[0].text);
    try std.testing.expectEqual(@as(u32, 1), tokens[0].line);
    try std.testing.expectEqual(@as(u32, 1), tokens[0].column);
}
