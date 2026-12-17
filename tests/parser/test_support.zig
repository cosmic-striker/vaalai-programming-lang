const std = @import("std");
const ast = @import("ast");
const core = @import("core");
const lexer = @import("lexer");

const ParseFn = *const fn (*core.Parser) core.ParseError!ast.Expr;

fn writeExpr(out: *std.Io.Writer.Allocating, expr: ast.Expr) !void {
    switch (expr) {
        .number_lit => |lit| try out.writer.print("NumberLit({s})", .{lit.text}),
        .string_lit => |lit| try out.writer.print("StringLit(\"{s}\")", .{lit.value}),
        .bool_lit => |lit| try out.writer.print("BoolLit({})", .{lit.value}),
        .null_lit => try out.writer.writeAll("NullLit"),
        .identifier => |ident| try out.writer.print("Identifier({s})", .{ident.name}),
        .call_expr => |call| {
            try out.writer.writeAll("CallExpr(");
            try writeExpr(out, call.callee.*);
            try out.writer.writeAll(", [");
            for (call.args, 0..) |arg, i| {
                if (i > 0) try out.writer.writeAll(", ");
                try writeExpr(out, arg.*);
            }
            try out.writer.writeAll("])");
        },
        .member_expr => |member| {
            try out.writer.writeAll("MemberExpr(");
            try writeExpr(out, member.object.*);
            try out.writer.print(", {s})", .{member.member});
        },
        .index_expr => |index| {
            try out.writer.writeAll("IndexExpr(");
            try writeExpr(out, index.target.*);
            try out.writer.writeAll(", ");
            try writeExpr(out, index.index.*);
            try out.writer.writeAll(")");
        },
        .unary_expr => |unary| {
            try out.writer.print("UnaryExpr({s}, ", .{unary.operator});
            try writeExpr(out, unary.operand.*);
            try out.writer.writeAll(")");
        },
        .binary_expr => |binary| {
            try out.writer.print("BinaryExpr({s}, ", .{binary.operator});
            try writeExpr(out, binary.left.*);
            try out.writer.writeAll(", ");
            try writeExpr(out, binary.right.*);
            try out.writer.writeAll(")");
        },
    }
}

fn dumpExpr(allocator: std.mem.Allocator, expr: ast.Expr) ![]u8 {
    var out: std.Io.Writer.Allocating = .init(allocator);
    errdefer out.deinit();

    try writeExpr(&out, expr);
    try out.writer.writeAll("\n");

    return out.toOwnedSlice();
}

fn expectSnapshotWith(parse: ParseFn, source: []const u8, expected: []const u8) !void {
    var lex_diagnostic: lexer.Diagnostic = undefined;
    const tokens = try lexer.lex(std.testing.allocator, source, &lex_diagnostic);
    defer std.testing.allocator.free(tokens);

    var diagnostic: core.Diagnostic = undefined;
    var parser = core.Parser.init(std.testing.allocator, tokens, &diagnostic);
    defer parser.deinit();

    const expr = try parse(&parser);
    const dump = try dumpExpr(std.testing.allocator, expr);
    defer std.testing.allocator.free(dump);

    try std.testing.expectEqualStrings(expected, dump);
}

fn expectErrorWith(
    parse: ParseFn,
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
    var parser = core.Parser.init(std.testing.allocator, tokens, &diagnostic);
    defer parser.deinit();

    try std.testing.expectError(expected_error, parse(&parser));
    try std.testing.expectEqual(expected_kind, diagnostic.kind);
    try std.testing.expectEqual(expected_line, diagnostic.line);
    try std.testing.expectEqual(expected_column, diagnostic.column);
}

pub fn expectPrimarySnapshot(source: []const u8, expected: []const u8) !void {
    return expectSnapshotWith(core.Parser.parsePrimary, source, expected);
}

pub fn expectPostfixSnapshot(source: []const u8, expected: []const u8) !void {
    return expectSnapshotWith(core.Parser.parsePostfix, source, expected);
}

pub fn expectUnarySnapshot(source: []const u8, expected: []const u8) !void {
    return expectSnapshotWith(core.Parser.parseUnary, source, expected);
}

pub fn expectFactorSnapshot(source: []const u8, expected: []const u8) !void {
    return expectSnapshotWith(core.Parser.parseFactor, source, expected);
}

pub fn expectTermSnapshot(source: []const u8, expected: []const u8) !void {
    return expectSnapshotWith(core.Parser.parseTerm, source, expected);
}

pub fn expectCompareSnapshot(source: []const u8, expected: []const u8) !void {
    return expectSnapshotWith(core.Parser.parseCompare, source, expected);
}

pub fn expectPrimaryError(
    source: []const u8,
    expected_error: core.ParseError,
    expected_kind: core.DiagnosticKind,
    expected_line: u32,
    expected_column: u32,
) !void {
    return expectErrorWith(
        core.Parser.parsePrimary,
        source,
        expected_error,
        expected_kind,
        expected_line,
        expected_column,
    );
}

pub fn expectPostfixError(
    source: []const u8,
    expected_error: core.ParseError,
    expected_kind: core.DiagnosticKind,
    expected_line: u32,
    expected_column: u32,
) !void {
    return expectErrorWith(
        core.Parser.parsePostfix,
        source,
        expected_error,
        expected_kind,
        expected_line,
        expected_column,
    );
}

pub fn expectUnaryError(
    source: []const u8,
    expected_error: core.ParseError,
    expected_kind: core.DiagnosticKind,
    expected_line: u32,
    expected_column: u32,
) !void {
    return expectErrorWith(
        core.Parser.parseUnary,
        source,
        expected_error,
        expected_kind,
        expected_line,
        expected_column,
    );
}

pub fn expectFactorError(
    source: []const u8,
    expected_error: core.ParseError,
    expected_kind: core.DiagnosticKind,
    expected_line: u32,
    expected_column: u32,
) !void {
    return expectErrorWith(
        core.Parser.parseFactor,
        source,
        expected_error,
        expected_kind,
        expected_line,
        expected_column,
    );
}

pub fn expectTermError(
    source: []const u8,
    expected_error: core.ParseError,
    expected_kind: core.DiagnosticKind,
    expected_line: u32,
    expected_column: u32,
) !void {
    return expectErrorWith(
        core.Parser.parseTerm,
        source,
        expected_error,
        expected_kind,
        expected_line,
        expected_column,
    );
}

pub fn expectCompareError(
    source: []const u8,
    expected_error: core.ParseError,
    expected_kind: core.DiagnosticKind,
    expected_line: u32,
    expected_column: u32,
) !void {
    return expectErrorWith(
        core.Parser.parseCompare,
        source,
        expected_error,
        expected_kind,
        expected_line,
        expected_column,
    );
}
