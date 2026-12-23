# LAIS documentation

[Deutsch](README.de.md)

## Usage
 
- [English user manual (Markdown)](guides/LAIS-1.0.1-User-Manual-EN.md)
- [English user manual (PDF)](guides/LAIS-1.0.1-User-Manual-EN.pdf)

- [German user manual (Markdown)](guides/LAIS-1.0.1-Anwenderhandbuch-DE.md)
- [German user manual (PDF)](guides/LAIS-1.0.1-Anwenderhandbuch-DE.pdf)
- [Quickstart](../lais_quickstart.md) — also copied by setup
- [FAQ](FAQ.md) — common operational questions
- [Agent matrix](guides/AGENT-MATRIX.md) — dated comparison, not a feature guarantee

## Repository truth

- [Architecture](ARCHITECTURE.md) — components and boundaries
- [Coding](CODING.md) — maintained implementation and test constraints
- [Security](SECURITY.md) — operational trust boundaries
- [ADR 0001](adr/0001-single-launcher-and-explicit-actions.md)
- [ADR 0002](adr/0002-storage-markers-and-recovery.md)
- [Storage specification](specs/ARCHITECTURE-STORAGE.md) — accepted storage design and historical A/B versus Phase C distinctions
- [Milestone 0001](milestones/0001-v1.0.0.md) — scope and release gates
- [Test status](TESTSTATUS.md) — native evidence and development checks
- [Release notes](../RELEASENOTES.md) · [Changelog](../CHANGELOG.md)

## Development

- [Build and test guide](guides/BUILDING.md)
- [Release checklist](guides/RELEASE-CHECKLIST.md)
- [Agent workflow](agents/README.md)
- [Agent handoff state](agents/STATE.md)
- [Agent task template](agents/TASK-TEMPLATE.md)
- [Queued 1.1 storage lifecycle task](agents/LAIS-1.1-STORAGE-LIFECYCLE-TASK.md) — requires separate authorization
- [Queued 1.1.0 coding benchmark fixtures task](agents/LAIS-1.1-BENCHMARK-FIXTURES-TASK.md) — requires separate authorization
- [Queued 1.1.0 coding benchmark evidence task](agents/LAIS-1.1-BENCHMARK-EVIDENCE-TASK.md) — requires separate authorization
- [Repository rules](../AGENTS.md)

## Private local history

`docs/history/` is an optional local-only area for working reports, tasks,
logs and snapshots. It is not created by a public source checkout and
MUST NOT be added to version control, uploaded or bundled with a release.
Keep its backups separate from the versioned source and under the owner's
control. All maintained specifications and consolidated, reviewed acceptance
evidence remain in the public documentation tree outside this directory.

A Git ignore entry, a Fossil ignore glob and Git export attributes provide
preventive safeguards. They do not remove previously tracked data. Review
the index and the exact archive contents before publication; do not rely
on a recursive ZIP of the working directory.

## Language policy

English is the default (`.md`); German companions use `.de.md`.
Both are maintained together. Manuals have explicit language identifiers
and separate PDFs. The installed quickstart has clearly separated languages.
Machine-facing agent skills, license and actual console excerpts retain
their original language.
