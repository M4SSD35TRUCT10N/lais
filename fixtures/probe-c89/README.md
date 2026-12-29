# probe-c89 — coding benchmark fixture

[Deutsch](README.de.md)

This is the owner-provided, intentionally failing C89 baseline for the LAIS coding benchmark. It is not a library or production project.

- `range.c`: deliberately defective input.
- `check.c`: unchanged independent 15-case acceptance test.
- `AGENTS.md`: original, agent-facing task instructions (German).
- `SHA256SUMS`: SHA-256 of the three exact input files; original CRLF bytes are preserved across checkouts.

Keep this directory as a reference. Copy only the three input files into a new disposable work directory for each run. Never give an agent the reference directory as its workspace. Generate local agent configuration with the installed LAIS command for the selected agent and the context actually available, for example `lais init crush --ctx 65536` in the work copy.

The baseline was compiled and run on Linux with GCC and strict C89 flags on 23 December 2026: compilation succeeded, the intentionally defective implementation passed 5/15 cases and returned exit status 1. This is a before-state check, not a successful solution or native Windows acceptance.

LAIS 1.1.0 includes this reference. Enroll work directories with [lais bench fixtures](../../docs/guides/CANDIDATE.md). Never ship a corrected solution, generated executables, local agent settings, credentials or logs.
