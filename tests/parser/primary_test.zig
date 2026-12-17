const std = @import("std");
const ast = @import("ast");
const core = @import("core");
const lexer = @import("lexer");

fn dumpExpr(allocator: std.mem.Allocator, expr: ast.Expr) ![]u8 {
    var out: std.Io.Writer.Allocating = .init(allocator);
    errdefer out.deinit();

    switch (expr) {
        .number_lit => |lit| try out.writer.print("NumberLit({s})\n", .{lit.text}),
        .string_lit => |lit| try out.writer.print("StringLit(\"{s}\")\n", .{lit.value}),
        .bool_lit => |lit| try out.writer.print("BoolLit({})\n", .{lit.value}),
        .null_lit => try out.writer.writeAll("NullLit\n"),
        .identifier => |ident| try out.writer.print("Identifier({s})\n", .{ident.name}),
    }

    return out.toOwnedSlice();
}

fn expectSnapshot(source: []const u8, expected: []const u8) !void {
    var lex_diagnostic: lexer.Diagnostic = undefined;
    const tokens = try lexer.lex(std.testing.allocator, source, &lex_diagnostic);
    defer std.testing.allocator.free(tokens);

    var diagnostic: core.Diagnostic = undefined;
    var parser = core.Parser.init(tokens, &diagnostic);
    const expr = try parser.parsePrimary();

    const dump = try dumpExpr(std.testing.allocator, expr);
    defer std.testing.allocator.free(dump);

    try std.testing.expectEqualStrings(expected, dump);
}

fn expectParseError(
    source: []const u8,
    expected_error: core.ParseError,
    expected_kind: core.DiagnosticKind,
    expected_line: u32,
    expected_column: u32,
) !void {
    var lex_diagnostic: lexer.Diagnostic = undefined;
    const tokens = try lexer.lex(std.testing.allocator, source, &lex_diagnostic);
    defer std.testing.allocator.free(tokens);

    var diagnostic: core.Diagnostic = undefined;
    var parser = core.Parser.init(tokens, &diagnostic);

    try std.testing.expectError(expected_error, parser.parsePrimary());
    try std.testing.expectEqual(expected_kind, diagnostic.kind);
    try std.testing.expectEqual(expected_line, diagnostic.line);
    try std.testing.expectEqual(expected_column, diagnostic.column);
}

test "primary expression AST snapshot" {
    try expectSnapshot("42",
        \\NumberLit(42)
        \\
    );

    try expectSnapshot("\"hi\"",
        \\StringLit("hi")
        \\
    );

    try expectSnapshot("(x)",
        \\Identifier(x)
        \\
    );

    try expectSnapshot("true",
        \\BoolLit(true)
        \\
    );

    try expectSnapshot("false",
        \\BoolLit(false)
        \\
    );

    try expectSnapshot("null",
        \\NullLit
        \\
    );
}

test "unclosed parenthesis reports diagnostic with position" {
    try expectParseError("(x", error.ExpectedRParen, .expected_rparen, 1, 3);
    try expectParseError("(", error.ExpectedExpression, .expected_expression, 1, 2);
}
