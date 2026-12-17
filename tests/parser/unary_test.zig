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

test "bare unary operator reports diagnostic at end of input" {
    try support.expectUnaryError("!", error.ExpectedExpression, .expected_expression, 1, 2);
}
