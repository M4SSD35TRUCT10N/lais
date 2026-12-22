# Agent workflow

[Deutsch](README.de.md)

1. Read [AGENTS.md](../../AGENTS.md), [STATE.md](STATE.md), architecture,
   the assigned task and the relevant project skills.
2. Identify the exact source baseline. Work only in a disposable checkout
   and run the existing `.\lais.cmd selftest` before editing.
3. Make one scoped change. No Python, Unix-only commands on Windows,
   dependency installs, live tool/model operations or policy bypasses.
4. Add independent regression fixtures when changing behavior. Do not
   weaken existing assertions. Re-run the complete suite and inspect
   the final diff, line endings and file integrity.
5. Report evidence, unresolved tests, changes and explicit stop conditions.

A model or skill cannot grant permissions. Default to fail-closed; do not
assume network isolation or an OS sandbox. Publication, installation and
live operations require separate authorization.

Use [TASK-TEMPLATE.md](TASK-TEMPLATE.md) to define future assignments.
