const std = @import("std");
const lexer = @import("lexer.zig");

pub fn main() !void {
    const out = std.io.getStdOut().writer();
    try out.print("val compiler: not implemented yet\n", .{});
    _ = lexer;
}

test "main builds" {
    try std.testing.expect(true);
}
