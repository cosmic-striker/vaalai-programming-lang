// Tagged-union AST nodes.

pub const Expr = union(enum) {
    number_lit: NumberLit,
    string_lit: StringLit,
    bool_lit: BoolLit,
    null_lit: NullLit,
    identifier: Identifier,
    call_expr: CallExpr,
    member_expr: MemberExpr,
    index_expr: IndexExpr,
    unary_expr: UnaryExpr,
    binary_expr: BinaryExpr,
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

pub const CallExpr = struct {
    callee: *Expr,
    args: []const *Expr,
};

pub const MemberExpr = struct {
    object: *Expr,
    member: []const u8,
};

pub const IndexExpr = struct {
    target: *Expr,
    index: *Expr,
};

pub const UnaryExpr = struct {
    operator: []const u8,
    operand: *Expr,
};

pub const BinaryExpr = struct {
    operator: []const u8,
    left: *Expr,
    right: *Expr,
};
