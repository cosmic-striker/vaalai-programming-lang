const std = @import("std");
const token = @import("token");

test "lexer keywords" {
    try std.testing.expect(token.keywords.len == 10);
}
