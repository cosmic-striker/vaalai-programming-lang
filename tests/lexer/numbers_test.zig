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

    try std.testing.expectEqual(lexer.DiagnosticKind.invalid_number, diagnostic.kind);
    try std.testing.expectEqual(@as(u32, 2), diagnostic.line);
    try std.testing.expectEqual(@as(u32, 3), diagnostic.column);
}
