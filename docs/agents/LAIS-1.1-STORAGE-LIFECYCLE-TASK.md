# LAIS 1.1 — Storage lifecycle implementation task

[Deutsch](LAIS-1.1-STORAGE-LIFECYCLE-TASK.de.md)

## Identity and authorization

- Task ID: LAIS-1.1-STORAGE-LIFECYCLE.
- Repository: `M4SSD35TRUCT10N/lais`; baseline: feature-frozen LAIS 1.0.1 (source commit `2f3f85fb3b986624a07ed6cf00088b5cf5989d900676730588990e82d1d7ccaa`).
- Target: a separately authorized 1.1 development milestone. This specification is a queued assignment, not permission to start implementation, change 1.0.1, install or release anything.
- Before work: read [AGENTS.md](../../AGENTS.md), [STATE.md](STATE.md), [storage architecture](../specs/ARCHITECTURE-STORAGE.md), [ADR 0002](../adr/0002-storage-markers-and-recovery.md), [coding rules](../CODING.md), and relevant repository skills. Confirm the baseline and run the checkout's existing selftest.
- Allowed implementation scope upon assignment: `lais.cmd` (including embedded selftests), test fixtures and relevant paired English/German CLI, storage, agent and test documentation; installed quickstart if needed. No unrelated refactor or release/version bump without approval.

## Evidence and problem

A native Windows 11 acceptance session on 22 December 2026 used LAIS 1.0.1 to adopt and verify Whisper BIN assets, change aliases/policies and archive a Turbo Q8 bundle from Warm to Cold. Staging, complete SHA-256 verification before and after publication and source retention worked. The Q5 and Q8 Turbo assets were retained; the full-size experimental variants were removed from the catalogue. Three gaps required manual owner-controlled work:

1. There was no way to unregister a catalogue entry without editing JSON.
2. There was no native way to rename an internal ID (not merely an alias).
3. There was no native Hot-to-Warm copy; the owner staged a copy and checked its hash before publishing it, then used the existing archive command.

Do not reproduce live paths, private data, audio/transcripts or raw session logs in tests. The evidence motivates the task; it is not acceptance evidence for the new features.

## Required CLI contract

```text
lais model unregister ID|ALIAS --plan|--apply [--recover]
lais model rename ID|ALIAS NEWID --plan|--apply [--recover]
lais sync --demote ID|ALIAS --plan|--apply [--recover]
```

- Exactly one of plan/apply; recovery only with apply, for a matching pending operation. Reject missing, extra, incompatible, ambiguous and unsafe arguments before mutation. Keep the existing selector, ID/alias grammar and collision rules; no new force or deletion flag.
- All plans are read-only and local: no lock creation, NAS access, hashing model contents, writes, copy, deletion or runtime start. Report the exact proposed changes, affected IDs, direction/tier, unknown prerequisites and metadata consequences. Plans are not proof that apply will succeed.
- Apply requires explicit confirmation, exclusive existing LAIS storage lock, successful idle/process checks and reload/revalidation under the lock. Refusal, an occupied lock, uncertain identity, an unavailable required tier, unsafe paths or failed checks leave data intact. The catalogue lifecycle is distinct from transfer/reclaim; use existing safe primitives rather than shell string execution.

### A — Unregister (metadata only)

Resolve one registered entry deterministically by ID or alias; remove the entry and all of its aliases and policy from the catalogue in one validated, durable publication. Preserve other entries and all model files, sidecars and immutable historical logs in every tier. Never make an unregistered bundle eligible for managed reclaim. Deregistration is neither a deletion operation nor a guarantee that legacy filename-based inference is disabled.

Identify and guard against stale ID-keyed residence evidence, managed-ready usage receipts and pending transfer/reclaim journals; do not silently orphan a pending operation. Show that any associated usage/preferences will no longer be managed under the removed ID. A later registration must not inherit stale usage or residence as evidence for a new identity. No bulk/unregister-all action.

### B — Rename (metadata only)

The new canonical ID must be free and valid, including case-insensitive collisions with all canonical IDs and aliases, reserved names and the source entry's own aliases. Reject a same-ID or case-only rename with no changes. Move the catalogue map key and matching entry Id together; retain all aliases, backend/type, ordered file membership, manifest byte counts/roles/hashes, registration timestamp and policy. Model filenames and file contents remain unchanged. Old ID stops resolving as a canonical ID; do not automatically add it as an alias. Existing user aliases resolve to the new ID.

Handle all ID-keyed metadata affected by rename, including transaction and residence files and usage receipts. Do not rewrite immutable logs. As a conservative, explicitly reported policy for this milestone, start a new usage/residence epoch for the renamed identity if existing evidence cannot be transferred safely; document exactly what is retained or reset, prevent reuse of stale evidence (including when a retired ID is registered again), and require fresh observation before any residence-based reclaim. Do not fabricate historical counts or clock values. Do not silently change a storage policy.

### A/B — catalogue transaction and recovery

Inspect existing journals for affected old/new IDs on every relevant tier. Where a potentially relevant Warm or Cold tier cannot be checked, fail closed; an absent or inaccessible directory is not evidence that no transaction exists. Ordinary plans never contact Cold. If an explicitly confirmed apply needs a Cold metadata check, state that fact before confirmation and use the adopted Cold identity/marker validation; no NAS model reads, transfers or deletion for A/B. Do not follow reparse points or trust arbitrary journal-provided paths. Reject pending transfer/reclaim operations rather than renaming their journals or bypassing recovery.

Use strictly validated, versioned transaction metadata, same-directory atomic publication, flushed writes and bounded files. If changes span catalogue and lifecycle metadata, journal intent before mutation, distinguish pre/post-commit state and keep pending identities inaccessible to unsafe managed operations until explicit matching recovery finishes. Preserve or safely invalidate evidence; never solve a partial update by deleting an unknown journal or staging directory. Recovery must be idempotent and reject wrong action, old/new identity, fingerprint/state or malformed journal. A failed operation must be demonstrably unchanged or explicitly recoverable; no silent half-renames. Retain schema-1 catalogue compatibility; use a separate validated local metadata record if needed. Stop for owner review if safe implementation requires an incompatible catalogue schema or a broader architecture change.

### C — Demote (copy only)

Add an explicit Tier 1 -> Tier 2 transfer to the existing sync engine. Despite the command name, demote means verified copy, never move, eviction, reclaim or source deletion. It is not a storage policy change and must work for an adopted, complete Whisper or llama bundle regardless of policy. The target must be an identified local Warm volume, not Hot, not a mapped network drive. No Cold access.

Reuse the transfer engine's bundle manifest/fingerprint, per-file byte count and hash checks, free-space plus headroom checks, progress, exclusive lock, source protection, staging on target volume, no-overwrite publication, full post-publication verification and residence evidence. Use a distinct direction/action in validated journal and matching recovery. Existing equal files may be reused after full verification; missing files are staged; a different or corrupt existing file is never overwritten. Reject incomplete/unadopted source, wrong marker, unsupported role or ambiguous tier. Apply never modifies the Hot source or starts inference, and does not add an automatic copy to maintain/start.

## Acceptance and tests (mandatory)

Use only disposable synthetic fixture roots, tiny synthetic BIN and GGUF bundles (including split, draft/projector where appropriate), simulated Cold and controlled fault injection. No production model data, network or GPU required for development. Keep existing test expectations, reference hashes, runtime and CRLF launcher behavior unchanged.

1. Baseline and final: run `.\lais.cmd selftest` from the exact checkout; all existing scenarios and independent new cases pass. Verify PowerShell 5.1 syntax/native Windows acceptance separately; if unavailable, report it as a release blocker, not a pass.
2. CLI matrix: positive/negative parse cases for each action, alias resolution, strict argument counts, missing/duplicate switches, plan/apply conflict and recover-without-apply; existing commands unchanged. Plans and declined confirmations leave fixture catalogue, metadata, lock and file hashes unchanged and have zero NAS accesses.
3. Unregister a manifest-backed entry by ID and alias; unregister a legacy entry without manifest. Other entries unaffected; all model bytes and sidecars unchanged. Missing ID, duplicate/invalid input, protected/active operation, pending journal, lock contention, inaccessible necessary tier and ownership/path failures are rejected. Re-registering the same ID cannot inherit stale safety evidence.
4. Rename a Whisper and a split-GGUF entry; compare exact manifest and retained fields, alias resolution and unchanged file hashes; test target collisions (including an existing alias), reserved/invalid/case-only IDs, pending old/new journals, lock contention and invalid tier identity. Verify documented usage/residence handling and stale-evidence non-reuse.
5. Fault injection around intent, catalogue publication, metadata transition and journal completion: each interruption is unchanged or Pending, blocks unsafe operations, and only matching explicit recovery completes it; repeat recovery, wrong arguments, unexpected files/journal tampering and interrupted recovery fail safely.
6. Hot -> Warm: success on empty destination with verified final bytes, source retained, exact policy; valid existing copy, partial destination, multi-file bundle and corrupt destination, wrong source hash, missing/duplicate marker, offline Warm, insufficient headroom, malformed/unadopted entry, unknown staging content; zero Cold accesses even when configured. Fault injection before/during staging, publication and final verification, then matching recovery. Prove no overwrite or source deletion and no implicit transfer from maintain/start. Verify existing archive/pull/promote/reclaim safety cases still pass.
7. Test progress and reporting: distinguish plan, refusal, failure, Pending and verified success; only verified completion claims success. Preserve success-stream values. Review help, EN/DE docs, compatibility and known limitations.

## Non-goals and handoff

No model-download feature, file deletion/uninstall, arbitrary migration, C89/runtime migration, native Whisper startup, microphone/TTS support, agent autonomy, model ranking or change to accepted 1.0.1 behavior. Listing Whisper BIN assets in the generic local-file inventory is a separate potential usability task, not part of this contract. Do not publish, push, install, update PATH, or run the candidate against the owner's live tools or NAS.

Report exact baseline, changes and rationale, commands, platforms, counts and exit codes, fault-injection outcomes, unsafe cases rejected, remaining native tests, rollback/recovery instructions and final diff review. Do not change the release version or tags. The owner separately approves native acceptance and release. Separate task execution from this documentation-only backlog commit.
