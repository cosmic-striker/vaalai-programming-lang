---
name: golden-test
description: Create a .val input and its expected .zig output for codegen tests.
---

1. Add the input program to tests/golden/input/<name>.val.
2. Compile it with zig build run -- <path>.
3. Save the output to tests/golden/expected/<name>.zig after checking it by hand.
4. Run zig build test.
