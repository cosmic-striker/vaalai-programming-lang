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

test "identifier and keyword token dump" {
    const source = "let port _x1 1abc";

    var diagnostic: lexer.Diagnostic = undefined;
    const tokens = try lexer.lex(std.testing.allocator, source, &diagnostic);
    defer std.testing.allocator.free(tokens);

    const dump = try dumpTokens(std.testing.allocator, tokens);
    defer std.testing.allocator.free(dump);

    try std.testing.expectEqualStrings(
        \\keyword@1:1:let
        \\identifier@1:5:port
        \\identifier@1:10:_x1
        \\number@1:14:1
        \\identifier@1:15:abc
        \\eof@1:18:
        \\
    , dump);
}
