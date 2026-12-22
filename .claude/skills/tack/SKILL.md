---
name: tack
description: "Use the project's existing tack build configuration and native build/test targets without introducing another build system."
---

# tack build discipline

- Read AGENTS.md, README and the checked-in tack configuration. Inspect actual target names and options before invoking tack. Do not assume syntax from another project.
- Use the existing toolchain and reproducible target sequence. No package installation, compiler download, replacement build system or new dependency without explicit approval.
- Capture baseline build/test results before edits. Execute the smallest relevant target after a change, then the documented full regression target.
- Keep generated objects, executables, logs and temporary fixtures in the documented build/test directories. Do not overwrite reference inputs or checksums to make a run green.
- Do not use clobber or broad removal unless the project requires and the user approves that destructive action. Prefer scoped clean targets in a disposable copy.
- If a native tool or configuration is missing, report the exact blocker and stop that validation step; never fabricate a passing build.
- Record command, exit result, test count, compiler/target and any unverified configurations. Leave the existing release artifacts intact.
