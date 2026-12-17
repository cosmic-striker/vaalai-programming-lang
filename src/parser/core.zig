// Shared core grammar (week 3). Matches docs/spec/00-core.md.

const std = @import("std");
const ast = @import("ast");
const diagnostics = @import("diagnostics");
const lexer = @import("lexer");

pub const Diagnostic = diagnostics.Diagnostic;
pub const DiagnosticKind = diagnostics.Kind;
pub const ParseError = error{
    ExpectedExpression,
    ExpectedRParen,
};

pub const Parser = struct {
    tokens: []const lexer.Token,
    index: usize = 0,
    diagnostic: *Diagnostic,

    pub fn init(tokens: []const lexer.Token, diagnostic: *Diagnostic) Parser {
        return .{
            .tokens = tokens,
            .diagnostic = diagnostic,
        };
    }

    fn current(self: *const Parser) lexer.Token {
        return self.tokens[self.index];
    }

    fn advance(self: *Parser) lexer.Token {
        const tok = self.current();
        if (tok.kind != .eof) self.index += 1;
        return tok;
    }

    fn setDiagnostic(self: *Parser, kind: DiagnosticKind, tok: lexer.Token) void {
        self.diagnostic.* = .{
            .kind = kind,
            .line = tok.line,
            .column = tok.column,
        };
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

                    const closing = self.current();
                    if (closing.kind != .operator or !std.mem.eql(u8, closing.text, ")")) {
                        self.setDiagnostic(.expected_rparen, closing);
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

    // Temporary until the rest of the core expression chain is implemented.
    fn parseExpr(self: *Parser) ParseError!ast.Expr {
        return self.parsePrimary();
    }
};
