# Agent Notes

Maintain the package boundaries in `docs/ai/package-contracts.md`. Do not add a
second AWK parser, evaluator, regex engine, field engine, or shell-based
fallback. Host command execution is allowed only for awklib's `command |
getline` callback path through `Awk_CLI.Platform` and `hostkit`.

## Ada automation

Use Ada 2022 for automation, including builds, tests, fixture generators,
benchmarks, release checks and CI helpers. Do not create, generate, restore
or run scripts. This includes temporary wrappers and inline interpreter
commands. Use the existing compiled tools and pass arguments directly.
If a tool is missing, implement it in Ada and document how to build and
test it. Keep test inputs as data and use compiled helpers for executable
fixtures.

Keep AWK language examples as inputs to the implementation under test.
Run the compiled conformance cases described in [testing](docs/testing.md).
