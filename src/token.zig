pub const Kind = enum {
    identifier,
    /// An integer or decimal literal, such as `42` or `3.14`.
    number,
    string,
    keyword,
    operator,
    eof,
};

pub const keywords = [_][]const u8{
    "let", "const", "fn", "if", "else", "while", "return", "true", "false", "null",
};
