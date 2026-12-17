// Tagged-union AST nodes.

pub const Expr = union(enum) {
    number_lit: NumberLit,
    string_lit: StringLit,
    bool_lit: BoolLit,
    null_lit: NullLit,
    identifier: Identifier,
};

pub const NumberLit = struct {
    text: []const u8,
};

pub const StringLit = struct {
    /// The token text with its surrounding double quotes removed.
    value: []const u8,
};

pub const BoolLit = struct {
    value: bool,
};

pub const NullLit = struct {};

pub const Identifier = struct {
    name: []const u8,
};
