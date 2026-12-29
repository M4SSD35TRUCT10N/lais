# LAIS 1.1.0 · Limited operational release

[Deutsch](RELEASENOTES.de.md) · 30 December 2026 · Windows 11 x64 · ISC

Enrico Lefass approved this release from K10-15F2E2800206 for the documented scope. **N2 remains BLOCKED for unrestricted operation.** Recovery after an actual host restart or physical power loss under load has not been qualified. Preserve the source, authorization records, journals and backup. A process restart cannot establish host-level recovery.

## Changes since 1.0.1

- Rename a canonical ID or unregister metadata without moving model files. Demote copies a verified bundle from Hot to Warm and keeps Hot. A pending transaction blocks the destination even if its journal disappears.
- Enroll separate coding benchmark work directories with immutable reference inputs. Schema 2 records independent checks, outcomes and human interventions. Tool discovery and skill delivery have separate evidence.
- Check effective context, output reservations and cache settings. The default RAM prompt cache is 1024 MiB. Explicit zero disables it on the qualified profile. KV and OS caches remain separate.
- Validate OpenCode 2.x through the authorized executable's bounded version output. Bun metadata alone cannot authorize a launch.

## Before upgrading

Verify `LAIS-v1.1.0.zip` against `LAIS-v1.1.0.zip.sha256`. Extract to a fresh local folder and run `.\lais.cmd selftest`. Finish pending transactions with the trusted launcher that created them before switching. Keep a consistent backup of launcher, quickstart, settings, catalogue and transaction evidence. Use `--plan` first. For rollback stop all operations, reconcile pending work and restore the matching set. Never mix transaction records from different snapshots.

Start and Doctor require the qualified llama.cpp b13642 Windows x64 Vulkan package, catalogue revision 2 and its 52 components. Keep the last working pair if verification fails. The archive is 31,158,122 bytes with SHA-256 `BC28E0F0D391E16449A807CEA6FF3AB49B036AAAB85C621F5E629D81A30DB3B8`. No independently verified publisher signature is available. Six metadata observations concern size encoded as text, fraction or exponent and singleton lists for tag_name, name and state. Digest and component checks remain mandatory.

## Acceptance

The independent matrix records **74 PASS, 0 FAIL, 5 BLOCKED**. N1 covers an isolated fresh setup and rollback with process-local PATH. N4 covers limited local inference and cache comparison on a 4B model. Neither establishes production migration or general capacity.

The owner accepts N3 technically with procedural deviations. The interactive OpenCode run passed 15/15 unchanged checks. Five project permissions persisted despite the one-time approval procedure. The exact approval count is unverified. Three shell syntax failures contradict the reported zero failures. The result cannot substantiate strictly one-time approvals or unattended performance. The retired lab must stay isolated until protected backup is confirmed.

Open items alongside N2 are F1a (contract chronology), E12 (additional coverage contract), K8 (automatic skill and shell handoff) and N5 (optional profiling). See [operating instructions](docs/guides/CANDIDATE.md), [test status](docs/TESTSTATUS.md) and [change history](CHANGELOG.md). Deployment remains separate.
