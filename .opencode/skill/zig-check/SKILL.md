---
name: zig-check
description: Run zig fmt, zig build, and zig build test, and report only failures.
---

1. Run zig fmt on every changed .zig file.
2. Run zig build test.
3. If a step fails, report the file, line, and error only. Do not paste full logs.
