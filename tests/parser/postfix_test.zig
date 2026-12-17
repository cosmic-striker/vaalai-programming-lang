const support = @import("test_support.zig");

test "postfix expression AST snapshot" {
    try support.expectPostfixSnapshot("f(1, 2)",
        \\CallExpr(Identifier(f), [NumberLit(1), NumberLit(2)])
        \\
    );

    try support.expectPostfixSnapshot("a.b",
        \\MemberExpr(Identifier(a), b)
        \\
    );

    try support.expectPostfixSnapshot("a[0]",
        \\IndexExpr(Identifier(a), NumberLit(0))
        \\
    );

    try support.expectPostfixSnapshot("a.b(c)[d]",
        \\IndexExpr(CallExpr(MemberExpr(Identifier(a), b), [Identifier(c)]), Identifier(d))
        \\
    );
}

test "missing closing paren in argument list reports diagnostic" {
    try support.expectPostfixError("f(1, 2", error.ExpectedRParen, .expected_rparen, 1, 7);
}
