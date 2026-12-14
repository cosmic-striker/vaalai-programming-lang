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

test "string token dump" {
    const source = "\"hi\"";

    var diagnostic: lexer.Diagnostic = undefined;
    const tokens = try lexer.lex(std.testing.allocator, source, &diagnostic);
    defer std.testing.allocator.free(tokens);

    const dump = try dumpTokens(std.testing.allocator, tokens);
    defer std.testing.allocator.free(dump);

    try std.testing.expectEqualStrings(
        \\string@1:1:"hi"
        \\eof@1:5:
        \\
    , dump);
}

test "unterminated string reports opening quote" {
    var diagnostic: lexer.Diagnostic = undefined;

    try std.testing.expectError(
        error.UnterminatedString,
        lexer.lex(std.testing.allocator, "\"abc", &diagnostic),
    );

    try std.testing.expectEqual(lexer.DiagnosticKind.unterminated_string, diagnostic.kind);
    try std.testing.expectEqual(@as(u32, 1), diagnostic.line);
    try std.testing.expectEqual(@as(u32, 1), diagnostic.column);
}

test "unterminated string after a number cleans up tokens" {
    var diagnostic: lexer.Diagnostic = undefined;

    try std.testing.expectError(
        error.UnterminatedString,
        lexer.lex(std.testing.allocator, "1 \"abc", &diagnostic),
    );

    try std.testing.expectEqual(lexer.DiagnosticKind.unterminated_string, diagnostic.kind);
    try std.testing.expectEqual(@as(u32, 1), diagnostic.line);
    try std.testing.expectEqual(@as(u32, 3), diagnostic.column);
}

test "empty string yields a string token with two quotes" {
    var diagnostic: lexer.Diagnostic = undefined;
    const tokens = try lexer.lex(std.testing.allocator, "\"\"", &diagnostic);
    defer std.testing.allocator.free(tokens);

    try std.testing.expectEqual(@as(usize, 2), tokens.len);
    try std.testing.expect(tokens[0].kind == .string);
    try std.testing.expectEqualStrings("\"\"", tokens[0].text);
    try std.testing.expect(tokens[1].kind == .eof);
}

test "backslash is ordinary string text" {
    var diagnostic: lexer.Diagnostic = undefined;
    const tokens = try lexer.lex(std.testing.allocator, "\"a\\b\"", &diagnostic);
    defer std.testing.allocator.free(tokens);

    try std.testing.expectEqual(@as(usize, 2), tokens.len);
    try std.testing.expect(tokens[0].kind == .string);
    try std.testing.expectEqualStrings("\"a\\b\"", tokens[0].text);
    try std.testing.expect(tokens[1].kind == .eof);
}
