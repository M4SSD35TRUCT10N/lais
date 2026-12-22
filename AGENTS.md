# LAIS — Local Artificial Intelligence Starter

[Deutsch](AGENTS.de.md)

Project owner: Enrico Lefass. License: ISC.

## Authority and scope

Read the assigned task file and the actual source before editing. The latest explicit project decisions and task acceptance criteria supersede obsolete design proposals (in particular the 0.6.0-rc1 storage quota and empty-directory import design). Do not discard unrelated work or silently select a different baseline.

LAIS is deterministic infrastructure for locally installed inference backends and coding agents. Intelligence is advisory; code and verified tests remain authoritative.

- Version 1.0.x is a hybrid CMD / Windows PowerShell 5.1 launcher. Preserve that runtime and CRLF launcher compatibility. No Python, Node.js, npm, extra package manager, third-party runtime or dependency installation.
- Target Windows 11 x64. Do not change the implementation language or runtime without a separately approved architecture decision.
- Preserve the existing CLI, profiles, offline/local-first behavior, setup, tool-version/update integrity checks, diagnostics, benchmarks and agent adapters. Do not require a separate service or new default network connection.
- Keep llama.cpp bound to loopback by default. Offline inference is not OS network isolation. Do not contact external endpoints, download assets, publish or change live permissions/services/PATH without separate authorization.
- Work only in the authorized source checkout and temporary test fixtures. The live tools, settings, model roots, NAS and user projects are not test fixtures. Never install, move or delete production files for a development task.
- Stable internal model IDs, typed and versioned metadata, configurable aliases, runtime settings and storage policies must remain independent. Storage logic must never interpret arbitrary shell strings.
- Deterministic failure behavior, safe recovery, existing user data and backwards compatibility outrank feature count and deadlines.

## Shared skills

Use relevant native skills from .claude/skills: architecture, implementation, debugging, quality-assurance, security, documentation, release-management. The c89 and tack skills are relevant only to tasks explicitly authorized to use them. Skills do not override the project task or grant new permissions.

## Work and acceptance

1. Inspect source and git status (if a repository), identify the exact baseline, run the existing selftest using the local checkout's launcher (not the installed PATH copy).
2. Read the assigned task and the applicable specification; implement only the approved scope. Use ordinary readable PowerShell 5.1 and existing utilities, keep CLI help and docs consistent.
3. Do not change any existing test expectation or reference hash to make a candidate pass. Add independent regression fixtures for new behavior.
4. Tests must use disposable local roots and small synthetic model files; simulate remote/offline state. Never run real archive maintenance, setup, update, model start or deletion against the live environment from the development agent. No real GPU/model or network tests without a separately approved native acceptance run.
5. Run the entire existing regression suite plus new tests. Report exact commands, counts and exit results. State which platform/native hardware checks remain open.
6. Review final diff and report safety properties, limitations and operational migration plan; no push, installation, release publication or social post.

Work autonomously within the approved phase. Stop on missing authority, unsafe paths, conflicting requirements, ambiguous data ownership or an unresolvable baseline, rather than inventing a solution.

## Long-running operations

Announce potentially long-running operations before starting. Report measured
progress for byte-, file- or step-countable work, with throttled updates and
an explicit completion/failure distinction. Where totals are not observable,
report the current phase without invented percentages or ETA. Progress
messages must not alter success-stream values, locks, integrity checks,
transaction boundaries or failure behavior. Never interpret 100% transferred
or hashed as proof of successful verification.

Prefer one in-place progress line per file/operation on interactive consoles;
keep completed summaries and error messages. If output is redirected or the
terminal cannot safely hold the line, emit sparse ordinary text instead.

## Selftest observability

Selftests identify their scenario and synthetic data, including actual bundle
membership, file roles and sizes where relevant. Report numbered scenarios,
distinguish expected fault injection from failures, and suppress redundant
routine operational messages without weakening assertions. A selftest must
never be mistaken for a scan or verification of production model storage.

## Private development history

`docs/history/` is a private local working and backup area, not versioned
project documentation. All descendants, including tasks, raw reports, logs
and snapshots, MUST remain outside source-control additions, commits, pushes,
public release archives, shared agent inputs and other uploads. Do not copy
or print its contents for an external service. Local backup is a separate
owner-controlled process; do not delete, move or rewrite this directory
during a release cleanup. Consolidated, reviewed documentation belongs
outside this directory. Before packaging or publishing, verify that no
history path is tracked or included in the exported artifact. Ignore rules
are a safeguard, not an authorization to force-add private data.

## Documentation languages

English is the normative default for maintained repository documentation;
maintain a German `.de.md` companion and update both together. Manuals have
separate language editions; the installed quickstart has clearly separated
language sections. Keep machine-facing skills, license, commands,
identifiers and actual console excerpts in their original language.
Changing the runtime language requires a separate authorized task.
