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

fn expectDump(source: []const u8, expected: []const u8) !void {
    var diagnostic: lexer.Diagnostic = undefined;
    const tokens = try lexer.lex(std.testing.allocator, source, &diagnostic);
    defer std.testing.allocator.free(tokens);

    const dump = try dumpTokens(std.testing.allocator, tokens);
    defer std.testing.allocator.free(dump);

    try std.testing.expectEqualStrings(expected, dump);
}

test "operator token dump" {
    try expectDump("a < = b",
        \\identifier@1:1:a
        \\operator@1:3:<
        \\operator@1:5:=
        \\identifier@1:7:b
        \\eof@1:8:
        \\
    );

    try expectDump("a<=b",
        \\identifier@1:1:a
        \\operator@1:2:<=
        \\identifier@1:4:b
        \\eof@1:5:
        \\
    );

    try expectDump("a == !b",
        \\identifier@1:1:a
        \\operator@1:3:==
        \\operator@1:6:!
        \\identifier@1:7:b
        \\eof@1:8:
        \\
    );

    try expectDump("x && y || z",
        \\identifier@1:1:x
        \\operator@1:3:&&
        \\identifier@1:6:y
        \\operator@1:8:||
        \\identifier@1:11:z
        \\eof@1:12:
        \\
    );
}

test "remaining operator and punctuation token dump" {
    try expectDump("> >= !=",
        \\operator@1:1:>
        \\operator@1:3:>=
        \\operator@1:6:!=
        \\eof@1:8:
        \\
    );

    try expectDump("+ - * / %",
        \\operator@1:1:+
        \\operator@1:3:-
        \\operator@1:5:*
        \\operator@1:7:/
        \\operator@1:9:%
        \\eof@1:10:
        \\
    );

    try expectDump("( ) { } [ ]",
        \\operator@1:1:(
        \\operator@1:3:)
        \\operator@1:5:{
        \\operator@1:7:}
        \\operator@1:9:[
        \\operator@1:11:]
        \\eof@1:12:
        \\
    );

    try expectDump(", ; : .",
        \\operator@1:1:,
        \\operator@1:3:;
        \\operator@1:5::
        \\operator@1:7:.
        \\eof@1:8:
        \\
    );
}
