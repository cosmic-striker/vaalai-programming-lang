const support = @import("test_support.zig");

test "factor expression AST snapshot" {
    try support.expectFactorSnapshot("a * b",
        \\BinaryExpr(*, Identifier(a), Identifier(b))
        \\
    );

    try support.expectFactorSnapshot("a * b / c",
        \\BinaryExpr(/, BinaryExpr(*, Identifier(a), Identifier(b)), Identifier(c))
        \\
    );

    try support.expectFactorSnapshot("a % b * c",
        \\BinaryExpr(*, BinaryExpr(%, Identifier(a), Identifier(b)), Identifier(c))
        \\
    );

    try support.expectFactorSnapshot("-a * b",
        \\BinaryExpr(*, UnaryExpr(-, Identifier(a)), Identifier(b))
        \\
    );
}

test "factor nesting and unary right operand AST snapshot" {
    try support.expectFactorSnapshot("(a * b)",
        \\BinaryExpr(*, Identifier(a), Identifier(b))
        \\
    );

    try support.expectFactorSnapshot("f(a * b)",
        \\CallExpr(Identifier(f), [BinaryExpr(*, Identifier(a), Identifier(b))])
        \\
    );

    try support.expectFactorSnapshot("a[b * c]",
        \\IndexExpr(Identifier(a), BinaryExpr(*, Identifier(b), Identifier(c)))
        \\
    );

    try support.expectFactorSnapshot("a * -b",
        \\BinaryExpr(*, Identifier(a), UnaryExpr(-, Identifier(b)))
        \\
    );
}

test "missing factor operand reports diagnostic at end of input" {
    try support.expectFactorError("a *", error.ExpectedExpression, .expected_expression, 1, 4);
}
