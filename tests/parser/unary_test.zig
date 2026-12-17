const support = @import("test_support.zig");

test "unary expression AST snapshot" {
    try support.expectUnarySnapshot("!x",
        \\UnaryExpr(!, Identifier(x))
        \\
    );

    try support.expectUnarySnapshot("-42",
        \\UnaryExpr(-, NumberLit(42))
        \\
    );

    try support.expectUnarySnapshot("!-x",
        \\UnaryExpr(!, UnaryExpr(-, Identifier(x)))
        \\
    );
}

test "unary precedence and nesting AST snapshot" {
    try support.expectUnarySnapshot("!f()",
        \\UnaryExpr(!, CallExpr(Identifier(f), []))
        \\
    );

    try support.expectUnarySnapshot("-a.b[0]",
        \\UnaryExpr(-, IndexExpr(MemberExpr(Identifier(a), b), NumberLit(0)))
        \\
    );

    try support.expectUnarySnapshot("(!x)",
        \\UnaryExpr(!, Identifier(x))
        \\
    );

    try support.expectUnarySnapshot("f(-x)",
        \\CallExpr(Identifier(f), [UnaryExpr(-, Identifier(x))])
        \\
    );

    try support.expectUnarySnapshot("a[!i]",
        \\IndexExpr(Identifier(a), UnaryExpr(!, Identifier(i)))
        \\
    );
}

test "bare unary operator reports diagnostic at end of input" {
    try support.expectUnaryError("!", error.ExpectedExpression, .expected_expression, 1, 2);
    try support.expectUnaryError("-", error.ExpectedExpression, .expected_expression, 1, 2);
    try support.expectUnaryError("!-", error.ExpectedExpression, .expected_expression, 1, 3);
}
