const support = @import("test_support.zig");

test "term expression AST snapshot" {
    try support.expectTermSnapshot("a + b",
        \\BinaryExpr(+, Identifier(a), Identifier(b))
        \\
    );

    try support.expectTermSnapshot("a - b + c",
        \\BinaryExpr(+, BinaryExpr(-, Identifier(a), Identifier(b)), Identifier(c))
        \\
    );

    try support.expectTermSnapshot("a * b + c",
        \\BinaryExpr(+, BinaryExpr(*, Identifier(a), Identifier(b)), Identifier(c))
        \\
    );

    try support.expectTermSnapshot("a + b * c",
        \\BinaryExpr(+, Identifier(a), BinaryExpr(*, Identifier(b), Identifier(c)))
        \\
    );
}

test "missing term operand reports diagnostic at end of input" {
    try support.expectTermError("a +", error.ExpectedExpression, .expected_expression, 1, 4);
}
