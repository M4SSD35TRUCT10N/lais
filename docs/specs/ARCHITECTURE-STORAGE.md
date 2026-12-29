# LAIS — Storage tiering (1.1.0)

[Deutsch](ARCHITECTURE-STORAGE.de.md)

## 1.1.0 lifecycle

See [commands and recovery](../guides/CANDIDATE.md). Under the exclusive local lock a bounded schema 1 .lais-lifecycle.json binds selector, IDs, operation, configuration and catalogue hashes before and after the change. The launcher blocks managed access until matching recovery. The journal precedes atomic publication of .lais-epoch-ID.json records for both affected IDs and the catalogue. Completion verifies the committed image and epochs. Preserve epoch files even after unregister. Without an epoch a legacy record still applies. With an epoch only matching receipts count. The digest detects inconsistent state and assumes trusted local ownership. Demote uses copy-1-2. Schema 2 transfer and reclaim journals require exact scalar types, ID, action, manifest fingerprint, epoch binding and token. Manifest members require exact names, role strings, positive integer lengths and SHA-256. A separate .lais-intent-TOKEN.json in the trusted local catalogue directory binds each transaction, including schema 1 lifecycle actions, to the SHA-256 of its exact UTF-8 journal bytes. LAIS verifies it before staging, publication, destructive steps and closure. An interruption can leave an orphan proof before journal creation or after removal. A proof alone never authorizes recovery.

### K3 source eligibility

Status, plans, verification, adoption, source selection and opening a backup check both the target journal and the trusted local active slot. Either blocks the affected copy, including malformed records. Active authorization without a journal still means Pending. A retired ticket with a journal permits only matching cleanup. After journal removal the retired ticket alone confers no authority. Only an independently checked copy on a policy-permitted tier may be used for automatic fallback. Explicit selection never falls back.

### K2 authorization and cleanup

The local catalogue also holds one active schema 1 record per ID and target tier (.lais-active-ID-TIER.json) or one catalogue record (.lais-active-catalog.json). Its slot, token and journal hash must match exactly. The exclusive lock covers reservation, journal publication and work. A confirmed failure before publication releases only a matching reservation. A process kill in this interval can leave a reservation without a journal. Preserve it for owner investigation. Never fabricate missing evidence.

Before removing the journal, LAIS atomically renames the active file in the same directory to .lais-retired-TOKEN.json. This consumes permission to change data. With the journal still present, matching recovery may verify the completed state and finish metadata cleanup only. A retired reclaim refuses any new bundle member or residence. Journal removal precedes deletion of the retired record and digest proof. An orphan proof after a sharing violation grants no authority, even with an exact copy of the old journal. The absence of both active and retired records blocks replay. Checksum staging, publication and cleanup each require renewed validation. These checks do not isolate concurrent native writers.

Preserve proofs, journals and stages. Before switching, resolve older pending operations with the corresponding trusted launcher after owner verification. Schema 1 transfer journals lack this proof and cannot be resumed by the new launcher. Existing catalogue and storage schemas remain unchanged. The local proof detects journal changes under trusted local ownership. It cannot authenticate against writers controlling both locations, prevent every concurrent filesystem race or guarantee durability across volumes.

**Date:** 22 December 2026 · implementation 1.0.0 (based on RC4), unchanged in 1.0.1.
**Authoritative requirements:** approved adaptive design; historical LAIS-0.6.0-TASK.md.
The old RC1 limit of 50 decimal GB and three model slots is superseded.

## Runtime and tiers

Tier 0 is runtime model placement (llama.cpp/Vulkan, explicit GPU profiles).
Tier 1 is the existing local `<Tools>/models` directory, Tier 2 the existing
local removable drive, Tier 3 the explicitly configured NAS archive.
In A/B there is no automatic directory migration, copy, deletion or
network operation. Legacy usage without a catalogue remains supported.

Tier 2 is identified via a random 32-character hexadecimal
`.lais-tier2-marker` in the models directory and its volume-relative path.
Drive letters are not identity. Only local Fixed/Removable volumes are
considered. Missing marker means Warm offline; multiple matches are an
error. Hot and Warm must have different volume paths. Reparse points are
rejected top-down before opening descendants. In A/B, ColdRoot remains a
lexically validated UNC string: no access, existence check or enumeration.
Mapped Windows network drives are not Hot/Warm tiers.

## Metadata and adoption

`catalog.json`, schema 1, contains stable IDs, aliases, complete file list,
backend, type, policy, registration time and an optional manifest for
adopted entries (Name, Role, Bytes, Sha256 per file). Legacy metadata
without manifest is readable but not adopted. Unknown fields/schemas,
duplicate JSON members (including ASCII Unicode escapes), unsafe filenames,
collisions and invalid manifest entries are rejected. Re-adoption cannot
overwrite expected hashes.

`model register` registers existing files in place after confirmation.
`model adopt` adds a manifest to a legacy metadata entry. The canonical
source MUST be complete on Tier 1 or 2. The main model is validated as
exactly one GGUF file or a complete split-GGUF group. A compatible MTP
draft (Qwen4) and projector-specific filename are separate roles.
Whisper is a BIN asset, not a llama-server model. The projector is not
loaded by llama.cpp in this release; `--no-mmproj` remains. The local
file-byte hash says nothing about original model provenance/authenticity.

Catalogue mutations and managed starts use an exclusive file handle
on `.lais-storage.lock`; a leftover empty lock filename does not mean
the lock is held. JSON publication uses a unique temporary file in
the same directory, flush and Replace/Move. Requires a suitable local
filesystem and unchanged ownership. Unrelated programs are not constrained
by this lock. It is not deletion authorization.

## Source selection

1. Catalogue ID/alias (case-insensitive), known legacy key, optionally
   unique catalogued main filename. A known catalogue entry must not silently
   redirect to a different cache/download. Unregistered legacy names
   retain behavior. Qwen4 MTP requires matching draft and dual.
2. Explicit `--tier 1|2` precedes policy. A one-time override changes
   neither persistent policy nor protection rules. Tier 3 is never an
   inference source.
3. Fixed: assigned tier only, no automatic fallback. Manual: explicit
   tier required. Persistent: configured required tiers; local startup
   remains possible when Warm is absent; storage status shows missing
   required copies (Cold remains unknown). Adaptive: preferred local tiers,
   then Hot/Warm; direct Warm startup instead of transfer in A/B.
4. Actual managed start freshly checks length and full SHA-256 of all
   required main/draft files. Missing or corrupt sources are not used.
   SizeOnly in plan/doctor explicitly means **no hash verification**.
   `model verify` verifies the complete bundle in a requested local tier,
   including optional files; no permanent backup proof is stored. Hashing
   adds a complete read pass; the target <25 s is not guaranteed. External
   replacement between verification and native open cannot be ruled out.

## Policy and usage

`storage.json`, schema 1, configured with `storage configure` and explicitly
editable when LAIS activity is stopped, contains:

| Field | Initial default | Unit |
|---|---:|---|
| HotReserveGiB | 50 | GiB actual minimum free space |
| HotGoalGiB | 80 | GiB desired free space |
| HotBudgetGiB | 0 | optional managed Hot file budget; 0=disabled |
| MinResidenceHours | 24 | h |
| PromoteCount | 3 | successful sessions |
| UsageWindowDays | 7 | days |
| HotIdleDays | 3 | days |
| WarmIdleDays | 30 | days |

At most one local `managed-ready.json` record is written per observed
managed server start, when native Ready/Listening log evidence, LAIS-owned
process and loopback listener, and `/health` and `/v1/models` prove success.
No count for requests, plans or unrelated servers. Without proof, no record.
The most recent 4096 session directories are evaluated for usage planning.
This conservative limit may undercount older usage; no retroactively
invented statistics.

`storage maintain --plan` displays observed sizes, actual free space,
reserve/goal reclaim in bytes, optional managed byte budget, LFU/LRU
ordering (then ID), usage window and candidate reasons. Prerequisites
such as fresh independent backup verification, live lock and actual
residence remain unproven. Registration time is only a provisional lower
historical bound, not proof of residence of later copies. Unmanaged files
are never reclaim candidates. No transfers or eviction.

## Phase C: transactions and maintenance

The older A/B limits above describe the historical baseline. Phase C adds:

- Optional ColdMarker in schema 1 (empty by default, explicitly adopted
  separately) and TransferHeadroomGiB (1 GiB).
- Before any actual maintenance: global local exclusive LAIS lock,
  successful native process inventory, no port 8080 listener and no known
  inference processes. If proof fails, abort.
- `storage cold-adopt --apply`: explicit NAS confirmation and root marker.
  Cold is never part of ordinary local tier resolution.
- `sync --archive|--pull|--promote ID --apply`: fresh hash checks of all
  parts, sources in identified tiers, actual free space including headroom
  and Hot reserve/budget. Identical existing files may be reused;
  differing files are never overwritten.
- `.lais-txn-ID.json` is published before staging. Journal contains action,
  ID, manifest fingerprint and UUID token. `.lais-stage-TOKEN` on target
  volume; exact known part names, flush, verified Move without overwrite.
  Cold sidecars are also staged and atomically published. Cold Pull requires
  sidecar AND actual file hash. Transaction completes only after full
  verification/publication. A Pending copy cannot serve as an inference source.
- Same command plus `--recover` after interruption. No arbitrary journal
  paths, overwriting or deletion of unknown contents.
- Residence evidence per bundle/tier, initially verified transfer or
  explicit `storage observe ID --tier 1|2 --apply` or maintenance.
  Newer file timestamp invalidates old evidence. Observation is not
  permanent backup proof. No automatic eviction without evidence.
- Usage-driven local promotion (adaptive; actual Ready sessions, threshold
  and free space); no reclaim during interactive startup. If safe promotion
  fails, freshly verify local Warm source.
- `storage maintain --apply` observes, verifies and adapts without reclaim.
  Explicit `--reclaim` enables Hot reclaim; `--include-cold` additionally
  permits Warm reclaim. LFU, then LRU, then ID; minimum residence and idle
  thresholds. No implicit NAS, no Cold reclaim. Protected persistent,
  fixed and manual policies remain excluded.
- Targeted reclaim `storage reclaim ID --tier 1|2 --apply` plus confirmation:
  fresh full independent backup hash and sidecar where applicable, open
  backup reads, quarantine, exact deletion. Interruptions remain Pending
  and require explicit recovery. No true multi-file ACID transaction over
  multiple filesystems; recovery is roll-forward. No forced eviction if
  reserve goal cannot safely be reached. HotGoalGiB is a planning hint;
  explicit reclaim may remove idle candidates even without storage pressure.

All plans stay read-only and have no NAS I/O. No background processes.
Native acceptance and remaining limits: [test status](../TESTSTATUS.md).
