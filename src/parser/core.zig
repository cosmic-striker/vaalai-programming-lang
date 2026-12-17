// Shared core grammar (week 3). Matches docs/spec/00-core.md.

const std = @import("std");
const ast = @import("ast");
const diagnostics = @import("diagnostics");
const lexer = @import("lexer");

pub const Diagnostic = diagnostics.Diagnostic;
pub const DiagnosticKind = diagnostics.Kind;
pub const ParseError = error{
    ExpectedExpression,
    ExpectedIdentifier,
    ExpectedRParen,
    ExpectedRBracket,
} || std.mem.Allocator.Error;

pub const Parser = struct {
    arena: std.heap.ArenaAllocator,
    tokens: []const lexer.Token,
    diagnostic: *Diagnostic,
    index: usize = 0,

    pub fn init(
        backing_allocator: std.mem.Allocator,
        tokens: []const lexer.Token,
        diagnostic: *Diagnostic,
    ) Parser {
        return .{
            .arena = std.heap.ArenaAllocator.init(backing_allocator),
            .tokens = tokens,
            .diagnostic = diagnostic,
        };
    }

    pub fn deinit(self: *Parser) void {
        self.arena.deinit();
    }

    fn current(self: *const Parser) lexer.Token {
        return self.tokens[self.index];
    }

    fn advance(self: *Parser) lexer.Token {
        const tok = self.current();
        if (tok.kind != .eof) self.index += 1;
        return tok;
    }

    fn isOperator(self: *const Parser, text: []const u8) bool {
        const tok = self.current();
        return tok.kind == .operator and std.mem.eql(u8, tok.text, text);
    }

    fn setDiagnostic(self: *Parser, kind: DiagnosticKind, tok: lexer.Token) void {
        self.diagnostic.* = .{
            .kind = kind,
            .line = tok.line,
            .column = tok.column,
        };
    }

    fn allocExpr(self: *Parser, expr: ast.Expr) std.mem.Allocator.Error!*ast.Expr {
        const ptr = try self.arena.allocator().create(ast.Expr);
        ptr.* = expr;
        return ptr;
    }

    /// Parse a primary expression: a literal, identifier, or parenthesised
    /// expression. Grouping produces the inner expression with no wrapper.
    pub fn parsePrimary(self: *Parser) ParseError!ast.Expr {
        const tok = self.current();

        switch (tok.kind) {
            .number => {
                _ = self.advance();
                return .{ .number_lit = .{ .text = tok.text } };
            },
            .string => {
                _ = self.advance();
                return .{ .string_lit = .{ .value = tok.text[1 .. tok.text.len - 1] } };
            },
            .identifier => {
                _ = self.advance();
                return .{ .identifier = .{ .name = tok.text } };
            },
            .keyword => {
                if (std.mem.eql(u8, tok.text, "true")) {
                    _ = self.advance();
                    return .{ .bool_lit = .{ .value = true } };
                }
                if (std.mem.eql(u8, tok.text, "false")) {
                    _ = self.advance();
                    return .{ .bool_lit = .{ .value = false } };
                }
                if (std.mem.eql(u8, tok.text, "null")) {
                    _ = self.advance();
                    return .{ .null_lit = .{} };
                }

                self.setDiagnostic(.expected_expression, tok);
                return error.ExpectedExpression;
            },
            .operator => {
                if (std.mem.eql(u8, tok.text, "(")) {
                    _ = self.advance();
                    const inner = try self.parseExpr();

                    if (!self.isOperator(")")) {
                        self.setDiagnostic(.expected_rparen, self.current());
                        return error.ExpectedRParen;
                    }
                    _ = self.advance();
                    return inner;
                }

                self.setDiagnostic(.expected_expression, tok);
                return error.ExpectedExpression;
            },
            else => {
                self.setDiagnostic(.expected_expression, tok);
                return error.ExpectedExpression;
            },
        }
    }

    /// Parse a postfix expression: a primary followed by zero or more calls,
    /// member accesses, and index operations, applied left-to-right.
    pub fn parsePostfix(self: *Parser) ParseError!ast.Expr {
        var expr = try self.parsePrimary();

        while (true) {
            if (self.isOperator("(")) {
                _ = self.advance();
                const args = try self.parseArgs();

                if (!self.isOperator(")")) {
                    self.setDiagnostic(.expected_rparen, self.current());
                    return error.ExpectedRParen;
                }
                _ = self.advance();

                const callee = try self.allocExpr(expr);
                expr = .{ .call_expr = .{ .callee = callee, .args = args } };
            } else if (self.isOperator(".")) {
                _ = self.advance();
                const member = self.current();
                if (member.kind != .identifier) {
                    self.setDiagnostic(.expected_identifier, member);
                    return error.ExpectedIdentifier;
                }
                _ = self.advance();

                const object = try self.allocExpr(expr);
                expr = .{ .member_expr = .{ .object = object, .member = member.text } };
            } else if (self.isOperator("[")) {
                _ = self.advance();
                const index = try self.parseExpr();

                if (!self.isOperator("]")) {
                    self.setDiagnostic(.expected_rbracket, self.current());
                    return error.ExpectedRBracket;
                }
                _ = self.advance();

                const target = try self.allocExpr(expr);
                const index_ptr = try self.allocExpr(index);
                expr = .{ .index_expr = .{ .target = target, .index = index_ptr } };
            } else {
                break;
            }
        }

        return expr;
    }

    /// Parse a unary expression: prefix `!` or `-` applied to another unary
    /// expression, otherwise a postfix expression.
    pub fn parseUnary(self: *Parser) ParseError!ast.Expr {
        const tok = self.current();
        if (tok.kind == .operator and
            (std.mem.eql(u8, tok.text, "!") or std.mem.eql(u8, tok.text, "-")))
        {
            _ = self.advance();
            const operand = try self.parseUnary();
            const operand_ptr = try self.allocExpr(operand);
            return .{ .unary_expr = .{
                .operator = tok.text,
                .operand = operand_ptr,
            } };
        }

        return self.parsePostfix();
    }

    /// Parse a multiplicative expression: left-associative `*`, `/`, and `%`
    /// over unary operands.
    pub fn parseFactor(self: *Parser) ParseError!ast.Expr {
        var expr = try self.parseUnary();

        while (true) {
            const tok = self.current();
            if (tok.kind != .operator or
                !(std.mem.eql(u8, tok.text, "*") or
                    std.mem.eql(u8, tok.text, "/") or
                    std.mem.eql(u8, tok.text, "%")))
            {
                break;
            }

            _ = self.advance();
            const right = try self.parseUnary();
            const left_ptr = try self.allocExpr(expr);
            const right_ptr = try self.allocExpr(right);
            expr = .{ .binary_expr = .{
                .operator = tok.text,
                .left = left_ptr,
                .right = right_ptr,
            } };
        }

        return expr;
    }

    /// Parse an additive expression: left-associative `+` and `-` over factor
    /// operands.
    pub fn parseTerm(self: *Parser) ParseError!ast.Expr {
        var expr = try self.parseFactor();

        while (true) {
            const tok = self.current();
            if (tok.kind != .operator or
                !(std.mem.eql(u8, tok.text, "+") or std.mem.eql(u8, tok.text, "-")))
            {
                break;
            }

            _ = self.advance();
            const right = try self.parseFactor();
            const left_ptr = try self.allocExpr(expr);
            const right_ptr = try self.allocExpr(right);
            expr = .{ .binary_expr = .{
                .operator = tok.text,
                .left = left_ptr,
                .right = right_ptr,
            } };
        }

        return expr;
    }

    /// Parse a comparison expression: left-associative `<`, `>`, `<=`, and
    /// `>=` over term operands.
    pub fn parseCompare(self: *Parser) ParseError!ast.Expr {
        var expr = try self.parseTerm();

        while (true) {
            const tok = self.current();
            if (tok.kind != .operator or
                !(std.mem.eql(u8, tok.text, "<") or
                    std.mem.eql(u8, tok.text, ">") or
                    std.mem.eql(u8, tok.text, "<=") or
                    std.mem.eql(u8, tok.text, ">=")))
            {
                break;
            }

            _ = self.advance();
            const right = try self.parseTerm();
            const left_ptr = try self.allocExpr(expr);
            const right_ptr = try self.allocExpr(right);
            expr = .{ .binary_expr = .{
                .operator = tok.text,
                .left = left_ptr,
                .right = right_ptr,
            } };
        }

        return expr;
    }

    fn parseArgs(self: *Parser) ParseError![]const *ast.Expr {
        const allocator = self.arena.allocator();
        var args: std.ArrayList(*ast.Expr) = .empty;
        errdefer args.deinit(allocator);

        if (self.isOperator(")")) {
            return args.toOwnedSlice(allocator);
        }

        while (true) {
            const arg = try self.parseExpr();
            const arg_ptr = try self.allocExpr(arg);
            try args.append(allocator, arg_ptr);

            if (!self.isOperator(",")) break;
            _ = self.advance();
        }

        return args.toOwnedSlice(allocator);
    }

    // Temporary until equality expressions are implemented.
    fn parseExpr(self: *Parser) ParseError!ast.Expr {
        return self.parseCompare();
    }
};
