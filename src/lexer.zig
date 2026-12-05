const std = @import("std");
const token = @import("token.zig");

pub const Token = struct {
    kind: token.Kind,
    text: []const u8,
    line: u32,
    column: u32,
};

// TODO: implement tokenisation (week 1-2). Add token dump tests in tests/lexer/.
test "lexer placeholder" {
    try std.testing.expect(token.keywords.len == 10);
}
