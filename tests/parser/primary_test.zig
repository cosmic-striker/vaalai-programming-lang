const support = @import("test_support.zig");

test "primary expression AST snapshot" {
    try support.expectPrimarySnapshot("42",
        \\NumberLit(42)
        \\
    );

    try support.expectPrimarySnapshot("\"hi\"",
        \\StringLit("hi")
        \\
    );

    try support.expectPrimarySnapshot("(x)",
        \\Identifier(x)
        \\
    );

    try support.expectPrimarySnapshot("true",
        \\BoolLit(true)
        \\
    );

    try support.expectPrimarySnapshot("false",
        \\BoolLit(false)
        \\
    );

    try support.expectPrimarySnapshot("null",
        \\NullLit
        \\
    );
}

test "unclosed parenthesis reports diagnostic with position" {
    try support.expectPrimaryError("(x", error.ExpectedRParen, .expected_rparen, 1, 3);
    try support.expectPrimaryError("(", error.ExpectedExpression, .expected_expression, 1, 2);
}
