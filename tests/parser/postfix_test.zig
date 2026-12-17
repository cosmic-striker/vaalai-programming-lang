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

test "missing member identifier reports diagnostic" {
    try support.expectPostfixError("a.", error.ExpectedIdentifier, .expected_identifier, 1, 3);
}

test "missing closing bracket reports diagnostic" {
    try support.expectPostfixError("a[0", error.ExpectedRBracket, .expected_rbracket, 1, 4);
}

test "empty argument list parses as a call with no arguments" {
    try support.expectPostfixSnapshot("f()",
        \\CallExpr(Identifier(f), [])
        \\
    );
}

test "trailing comma in argument list is rejected" {
    try support.expectPostfixError("f(1,)", error.ExpectedExpression, .expected_expression, 1, 5);
}
