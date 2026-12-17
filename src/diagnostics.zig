/// The category of a lexical or syntactic problem.
pub const Kind = enum {
    invalid_character,
    invalid_number,
    unterminated_string,
    expected_expression,
    expected_rparen,
};

/// A problem at a source position. The file name will be added later.
pub const Diagnostic = struct {
    kind: Kind,
    line: u32,
    column: u32,
};
