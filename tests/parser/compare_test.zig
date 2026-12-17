const support = @import("test_support.zig");

test "compare expression AST snapshot" {
    try support.expectCompareSnapshot("a < b",
        \\BinaryExpr(<, Identifier(a), Identifier(b))
        \\
    );

    try support.expectCompareSnapshot("a < b + c",
        \\BinaryExpr(<, Identifier(a), BinaryExpr(+, Identifier(b), Identifier(c)))
        \\
    );

    try support.expectCompareSnapshot("a < b < c",
        \\BinaryExpr(<, BinaryExpr(<, Identifier(a), Identifier(b)), Identifier(c))
        \\
    );

    try support.expectCompareSnapshot("a + b >= c",
        \\BinaryExpr(>=, BinaryExpr(+, Identifier(a), Identifier(b)), Identifier(c))
        \\
    );
}

test "remaining comparison operators AST snapshot" {
    try support.expectCompareSnapshot("a > b",
        \\BinaryExpr(>, Identifier(a), Identifier(b))
        \\
    );

    try support.expectCompareSnapshot("a <= b",
        \\BinaryExpr(<=, Identifier(a), Identifier(b))
        \\
    );
}

test "missing compare operand reports diagnostic at end of input" {
    try support.expectCompareError("a <", error.ExpectedExpression, .expected_expression, 1, 4);
}
