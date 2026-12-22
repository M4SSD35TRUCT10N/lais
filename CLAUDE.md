# LAIS — Claude Code project memory

[Deutsch](CLAUDE.de.md)

Read [AGENTS.md](AGENTS.md), [docs/README.md](docs/README.md),
[docs/agents/STATE.md](docs/agents/STATE.md), and the applicable ADRs,
specifications and approved task before editing.

Version 1.0: Windows 11 x64, CMD + Windows PowerShell 5.1 + .NET.
Preserve CRLF in the launcher. No external runtime, dependency installation,
live configuration changes or production model tests. Use native file tools
and Windows-compatible commands. Work in a disposable checkout, run the
checked-in selftest, preserve regression expectations, and report exact
evidence. Human approval is the final release and deployment gate.
