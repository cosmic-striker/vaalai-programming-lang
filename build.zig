const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    // One token module instance keeps token types identical everywhere.
    const token_module = b.createModule(.{
        .root_source_file = b.path("src/token.zig"),
        .target = target,
        .optimize = optimize,
    });

    const diagnostics_module = b.createModule(.{
        .root_source_file = b.path("src/diagnostics.zig"),
        .target = target,
        .optimize = optimize,
    });

    const root_module = b.createModule(.{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
    });
    root_module.addImport("token", token_module);
    root_module.addImport("diagnostics", diagnostics_module);

    const exe = b.addExecutable(.{
        .name = "val",
        .root_module = root_module,
    });
    b.installArtifact(exe);

    const run = b.addRunArtifact(exe);
    run.addPassthruArgs();
    b.step("run", "Run the Vaalai compiler").dependOn(&run.step);

    const tests = b.addTest(.{ .root_module = root_module });
    const test_step = b.step("test", "Run tests");
    test_step.dependOn(&b.addRunArtifact(tests).step);

    const lexer_module = b.createModule(.{
        .root_source_file = b.path("src/lexer.zig"),
        .target = target,
        .optimize = optimize,
    });
    lexer_module.addImport("token", token_module);
    lexer_module.addImport("diagnostics", diagnostics_module);
    const lexer_root = b.createModule(.{
        .root_source_file = b.path("tests/lexer/numbers_test.zig"),
        .target = target,
        .optimize = optimize,
    });
    lexer_root.addImport("lexer", lexer_module);

    const lexer_tests = b.addTest(.{ .root_module = lexer_root });
    test_step.dependOn(&b.addRunArtifact(lexer_tests).step);

    const identifiers_root = b.createModule(.{
        .root_source_file = b.path("tests/lexer/identifiers_test.zig"),
        .target = target,
        .optimize = optimize,
    });
    identifiers_root.addImport("lexer", lexer_module);

    const identifier_tests = b.addTest(.{ .root_module = identifiers_root });
    test_step.dependOn(&b.addRunArtifact(identifier_tests).step);

    const strings_root = b.createModule(.{
        .root_source_file = b.path("tests/lexer/strings_test.zig"),
        .target = target,
        .optimize = optimize,
    });
    strings_root.addImport("lexer", lexer_module);

    const string_tests = b.addTest(.{ .root_module = strings_root });
    test_step.dependOn(&b.addRunArtifact(string_tests).step);

    const operators_root = b.createModule(.{
        .root_source_file = b.path("tests/lexer/operators_test.zig"),
        .target = target,
        .optimize = optimize,
    });
    operators_root.addImport("lexer", lexer_module);

    const operator_tests = b.addTest(.{ .root_module = operators_root });
    test_step.dependOn(&b.addRunArtifact(operator_tests).step);

    const keywords_root = b.createModule(.{
        .root_source_file = b.path("tests/lexer/keywords_test.zig"),
        .target = target,
        .optimize = optimize,
    });
    keywords_root.addImport("token", token_module);
    keywords_root.addImport("lexer", lexer_module);

    const keyword_tests = b.addTest(.{ .root_module = keywords_root });
    test_step.dependOn(&b.addRunArtifact(keyword_tests).step);

    const ast_module = b.createModule(.{
        .root_source_file = b.path("src/ast.zig"),
        .target = target,
        .optimize = optimize,
    });
    const parser_core_module = b.createModule(.{
        .root_source_file = b.path("src/parser/core.zig"),
        .target = target,
        .optimize = optimize,
    });
    parser_core_module.addImport("ast", ast_module);
    parser_core_module.addImport("diagnostics", diagnostics_module);
    parser_core_module.addImport("lexer", lexer_module);

    const primary_root = b.createModule(.{
        .root_source_file = b.path("tests/parser/primary_test.zig"),
        .target = target,
        .optimize = optimize,
    });
    primary_root.addImport("ast", ast_module);
    primary_root.addImport("core", parser_core_module);
    primary_root.addImport("lexer", lexer_module);

    const primary_tests = b.addTest(.{ .root_module = primary_root });
    test_step.dependOn(&b.addRunArtifact(primary_tests).step);

    const postfix_root = b.createModule(.{
        .root_source_file = b.path("tests/parser/postfix_test.zig"),
        .target = target,
        .optimize = optimize,
    });
    postfix_root.addImport("ast", ast_module);
    postfix_root.addImport("core", parser_core_module);
    postfix_root.addImport("lexer", lexer_module);

    const postfix_tests = b.addTest(.{ .root_module = postfix_root });
    test_step.dependOn(&b.addRunArtifact(postfix_tests).step);

    const unary_root = b.createModule(.{
        .root_source_file = b.path("tests/parser/unary_test.zig"),
        .target = target,
        .optimize = optimize,
    });
    unary_root.addImport("ast", ast_module);
    unary_root.addImport("core", parser_core_module);
    unary_root.addImport("lexer", lexer_module);

    const unary_tests = b.addTest(.{ .root_module = unary_root });
    test_step.dependOn(&b.addRunArtifact(unary_tests).step);

    const factor_root = b.createModule(.{
        .root_source_file = b.path("tests/parser/factor_test.zig"),
        .target = target,
        .optimize = optimize,
    });
    factor_root.addImport("ast", ast_module);
    factor_root.addImport("core", parser_core_module);
    factor_root.addImport("lexer", lexer_module);

    const factor_tests = b.addTest(.{ .root_module = factor_root });
    test_step.dependOn(&b.addRunArtifact(factor_tests).step);

    const term_root = b.createModule(.{
        .root_source_file = b.path("tests/parser/term_test.zig"),
        .target = target,
        .optimize = optimize,
    });
    term_root.addImport("ast", ast_module);
    term_root.addImport("core", parser_core_module);
    term_root.addImport("lexer", lexer_module);

    const term_tests = b.addTest(.{ .root_module = term_root });
    test_step.dependOn(&b.addRunArtifact(term_tests).step);

    const compare_root = b.createModule(.{
        .root_source_file = b.path("tests/parser/compare_test.zig"),
        .target = target,
        .optimize = optimize,
    });
    compare_root.addImport("ast", ast_module);
    compare_root.addImport("core", parser_core_module);
    compare_root.addImport("lexer", lexer_module);

    const compare_tests = b.addTest(.{ .root_module = compare_root });
    test_step.dependOn(&b.addRunArtifact(compare_tests).step);
}
