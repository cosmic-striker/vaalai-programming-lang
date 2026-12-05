pub const Kind = enum { identifier, number, string, keyword, operator, eof };

pub const keywords = [_][]const u8{
    "let", "const", "fn", "if", "else", "while", "return", "true", "false", "null",
};
