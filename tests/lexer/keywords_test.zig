const std = @import("std");
const lexer = @import("lexer");
const token = @import("token");

test "lexer keywords" {
    try std.testing.expect(token.keywords.len == 10);

    for (token.keywords) |keyword| {
        var diagnostic: lexer.Diagnostic = undefined;
        const tokens = try lexer.lex(std.testing.allocator, keyword, &diagnostic);
        defer std.testing.allocator.free(tokens);

        try std.testing.expectEqual(@as(usize, 2), tokens.len);
        try std.testing.expect(tokens[0].kind == .keyword);
        try std.testing.expectEqualStrings(keyword, tokens[0].text);
        try std.testing.expect(tokens[1].kind == .eof);
    }
}
