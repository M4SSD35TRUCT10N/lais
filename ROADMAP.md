# LAIS — Roadmap

[Deutsch](ROADMAP.de.md)

## 1.0.0 — baseline

Local inference and browser chat, optional coding-agent adapters, model
catalogue and explicit three-tier storage maintenance. Scope is frozen.
See [Release Notes](RELEASENOTES.md) and [test status](docs/TESTSTATUS.md).

## 1.0 maintenance

- Correct reproducible defects without breaking existing configuration formats.
- Maintain English and German documentation together, including original
  Windows screenshots later. 1.0.1 corrects documentation language separation.
- Extend validation on supported hardware and backend/agent versions when
  evidence is available.

Future features and architectural changes require an approved specification
and a distinct milestone; there are no committed dates or compatibility
promises beyond the documented release.

## 1.1.0 — limited release

- Metadata-only unregister and canonical ID rename; explicit verified Hot-to-Warm copy.
- [Agent implementation task](docs/agents/LAIS-1.1-STORAGE-LIFECYCLE-TASK.md) — CLI contract, safety, recovery and acceptance criteria.
- [Configurable coding benchmark fixtures](docs/agents/LAIS-1.1-BENCHMARK-FIXTURES-TASK.md) — owner-configured reference and work directories with unchanged integrity and acceptance safeguards; ship the [probe-c89 source fixture](fixtures/probe-c89/README.md) in the 1.1.0 distribution.
- [Coding benchmark evidence and compatibility diagnostics](docs/agents/LAIS-1.1-BENCHMARK-EVIDENCE-TASK.md) — separate autonomous iterations, human interventions and approvals; independently enforce authorized change scope and classify backend/agent failures.
- [Agent execution capabilities and shell preflight](docs/agents/LAIS-1.1-EXECUTION-CAPABILITIES-TASK.md) — discover the actual launcher/tool environment, hand off bounded capability evidence to agents, classify unavailable tools and shell mismatches, record skill loading separately from installation. No permission expansion or automatic tool installation.
- [Context and cache profiles](docs/agents/LAIS-1.1-CONTEXT-CACHE-TASK.md) — verified effective limits, bounded RAM prompt cache, separate prefill/compaction/reread measurements, 128k evaluation, no automatic disk cache or silent fallback.
- **Closed local coding comparison (2026-12-24):** prioritize reliable general-purpose model support and reproducible inference over maintaining extra specialized coding models in the tested lab. No fourth repetition of the same complex task; no default-model change or blanket model-quality claim. Carry forward bounded continuation diagnostics and independent cold acceptance, not the failed implementations. Further context/profile qualification is optional and separately authorized; see the linked evidence, capabilities and context tasks.
- **Limited operational release.** Recovery after an actual host restart or physical power loss under load remains unqualified (N2). [F1a, E12, K8, N2, N5](RELEASENOTES.md).

## After 1.1.0 — deferred research: Colibrì (2026-12-25)

**Status:** deferred; not an implementation task, release requirement or
compatibility promise. Complete the independent acceptance and closure of
1.1.0 first. No changes to its scope, candidate, fixtures or acceptance gates.
Start this research only after explicit authorization.

- Evaluate [Colibrì](https://justvugg.github.io/colibri/)
  ([source](https://github.com/JustVugg/colibri), Apache-2.0) as an optional
  inference backend alongside llama.cpp, not as a replacement for LAIS.
  Its VRAM/RAM/NVMe expert placement is distinct from LAIS's persistent
  Hot/Warm/Cold model lifecycle and MUST NOT bypass storage safeguards.
- In an isolated lab, pin the engine versions and model hashes. Compare
  the same supported Qwen4 GGUF and quantization with llama.cpp using matched
  prompts, context, sampling, output limits, cache state and MTP settings.
  Measure CPU, AMD Vulkan (including the RX 6900 XT eGPU), NVIDIA Vulkan
  and CUDA, hybrid CPU/GPU, and multi-GPU only if supported; verify actual
  device selection, transfer overhead and CPU fallback. A larger MoE model
  with controlled NVMe streaming and distributed expert workers are separate,
  optional research cases, not prerequisites.
- Record cold/warm startup, prefill/decode, TTFT, TTCS with independently
  validated correctness, peak RAM/VRAM, storage I/O and cache hit rates,
  long-context and restart behavior, repeated runs and raw evidence.
  Record unsupported or blocked combinations explicitly. Validate numerical
  drift independently; throughput alone does not establish a benefit.
- Study hardware-aware placement planning, measured tuning, versioned
  hardware/model/backend-specific profiles, expert caching/prefetch and
  CPU/GPU/SSD overlap; evaluate multiple independent NVMe drives and KV-cache
  reuse. Consider a separate backend-agnostic planning/tuning specification
  even if Colibrì is not adopted.
- Keep production LAIS local-first and dependency-free under the existing
  runtime constraints. The C inference core does not establish ISO C89
  compatibility; the upstream Python launcher/gateway conflicts with LAIS
  requirements. Do not introduce Python, Node.js/npm, automatic installs,
  downloads, new default services or silent precision/routing changes.
  Review upstream licensing and model terms before any reuse.
- Deliver a reproducible comparative report and an explicit GO/NO-GO
  recommendation. Only a demonstrated benefit and separately approved
  architecture decision may authorize an optional native adapter or any
  implementation. No full inference-engine rewrite is planned.

Research references: [tuning and placement](https://github.com/JustVugg/colibri/blob/main/docs/tuning.md),
[benchmark protocol](https://github.com/JustVugg/colibri/blob/main/docs/benchmarking.md),
[cluster mode](https://github.com/JustVugg/colibri/blob/main/docs/cluster.md).

## After 1.1.0 — machine-readable capability contracts (2026-12-30)

**Open backlog.** These requirements refine the proposal of 2026-12-25.
Implementation requires a separate architecture decision and an approved
milestone. The launcher, C2 criteria, N1–N4 gates and limited operational
approval for 1.1.0 remain unchanged. N2 remains open.

Synthetic acceptance tests for 1.1.0 showed how aliases, line breaks,
bracketed option references, conflicting declarations and negations can
make backend help ambiguous. The tests established no fault in an installed
backend.

- Decisions MUST use versioned, size-limited INI capability profiles.
  Qualified backend and version adapters may supply verified structured
  evidence. Help text may inform diagnostics. Free-form interpretation of
  help MUST NOT grant permission or establish support.
- The LAIS update path MUST migrate INI profiles automatically. Verify the
  integrity of the update and migration rules before use. Validate the source
  schema, preserve the original bytes and user settings, then validate the
  staged result against the target schema before activation. On failure or
  interruption, retain or restore the last verified version. Test upgrades,
  repeat runs, tampering, interruption and byte-for-byte rollback.
- Validate the declared types of all external metadata before use. Reject
  type mismatches without coercion, including strings supplied as numbers
  or booleans. Test missing values, nulls and unexpected arrays or objects.
- Define a strict grammar, encoding, length and numeric limits, required
  fields, key/section uniqueness, canonical serialization, enumerated
  states (SUPPORTED, UNSUPPORTED, UNKNOWN), typed ranges and explicit
  semantics of zero/disabled values. Reject invalid, missing, stale,
  contradictory or ambiguous required evidence. Prohibit silent defaults,
  truncation, fallback and partial capability promotion.
- Bind capability evidence to actual executable identity (resolved path,
  version/build and integrity hash where applicable), backend/device,
  adapter/schema revision, qualification provenance and effective settings.
  User edits express desired settings and cannot prove support.
  Invalidate on identity/configuration drift. Rediscovery is read-only and
  separately authorized where required. Keep capability separate from
  authorization and actual runtime success.
- Use ISO C89 as the basis for deterministic function contracts. Separate
  parsing, validation, capability assessment, planning and execution.
  Define inputs, outputs, bounds, error codes, ownership and side effects
  for each function. Validation and decisions MUST have no process or
  storage side effects. For identical evidence, `start`, `doctor` and
  `devices` MUST return the same capability state and reason. Execution
  requires a validated plan and independent authorization.
- Evaluate an ISO C89 single-binary implementation or a small shared
  C89 component after 1.1.0 without changing the existing launcher or
  introducing Python/Node/package-manager dependencies. Verify safety
  through the formal contract and tests of its invariants.
  Preserve CLI/config compatibility and storage/recovery invariants.
- Proposed acceptance tests require real read-only backend identity and
  capability evidence, positive/negative/boundary fixtures, schema
  roundtrips, duplicates/unknowns/overflow/truncation, stale or substituted
  executable, conflicting evidence, and formatting-equivalence
  (metamorphic) tests for any remaining human-text adapter. A missing
  required capability blocks execution. Check agreement across all three
  commands and absence of side effects on rejection. Retain all earlier
  regressions. Separate synthetic evidence from separately authorized native
  qualification. No production model, NAS, installation or download
  operations as part of this design task.

Coordinate the versioned capability and acceptance interfaces
with NUNTIUS after release, without a new dependency or trust relationship.

## Future test and evidence directories

All future test runs and evidence MUST use `C:\Temp\LAIS\<Version>\`.
Place candidate builds in `Candidates\`, independent reviews in `Reviews\`,
native acceptance runs in `Native\` and closure records in `Closure\`.
Reserve the project's `dist\` directory exclusively for distribution
artifacts. This convention leaves existing evidence in place.

## After 1.1.0 — benchmark evidence follow-up (2026-12-30)

**Open backlog; documentation only.** During the successful Muse Glimmer 1.5
probe-c89/v1 run two remaining evidence defects were identified. Do not
reinterpret the accepted run or change the 1.1.0 release approval. N2 stays
open. Implement only in a separately approved milestone.

- **Agent program identity.** The benchmark's `agent_version` reported Bun
  PE ProductVersion 1.4.4 even though the verified OpenCode program version
  was 2.6.7. Use the same authoritative, identity-bound program version
  evidence as Doctor, update and agent preflight for benchmark records;
  store runtime/product version and source separately. Unknown or
  conflicting program evidence must not become a verified program version.
  Test differing program/runtime versions, unavailable/stale evidence,
  substituted executables, repeated runs and compatibility with historical
  schema-2 records; preserve original evidence.
- **Effective runtime profile.** Requested context 16384 and Q8_0 KV were
  recorded, but effective context/KV and actual placement were unknown.
  Collect and bind native runtime evidence to the exact server session,
  executable, model/bundle and profile. Distinguish requested from effective
  context, K/V types, cache settings, actual devices/layer allocation,
  CPU fallback and observed RAM/VRAM; snapshots are not peak measurements.
  Missing, stale, ambiguous or contradictory evidence remains UNKNOWN/null
  with provenance and reasons. Never infer capability from requested values
  or a successful text response. Test synthetic and separately authorized
  real startup, missing logs, replaced processes, conflict and fallback;
  preserve existing benchmark integrity, timing and acceptance rules.

## 1.2.0 — Cold catalogue registration and DSpark (2027-01-01)

**Open backlog; documentation only.** Target release 1.2.0. Implement only
against a separately approved specification and acceptance milestone. Preserve
the storage/security architecture, all existing acceptance gates and the
limited operational approval of 1.1.0; N2 remains open. The DeepSeek
V4.1 Flash 1214 IQ2_XXS and MXFP4 downloads and verification are pending
owner evidence, not an accepted model or backend qualification.

- **LAIS-1.2-COLD-REGISTER — explicit first registration from Tier 3.**
  Specify a controlled alternative to first adoption from Tier 1/2 for
  complete, already archived bundles, without copying the model to local
  storage. Plans remain local and offline; execution requires explicit
  confirmation, the configured and adopted Cold root/marker, an idle
  inference environment, the existing exclusive catalogue lock, complete
  split-file membership, strict manifest/role/name/size validation, matching
  Cold SHA-256 sidecars and a fresh full SHA-256 read of every required file.
  Where a publisher manifest is supplied, independently validate and bind
  its expected hashes and pinned revision; sidecars alone do not prove
  provenance. Reject missing, corrupt, ambiguous, substituted or colliding
  files, unsafe/reparse paths, stale markers and pending transactions.
  Preserve existing journal/intent/epoch, atomic catalogue publication,
  recovery, ownership, policy and independently verified backup safeguards.
  No import by scanning, no silent adoption, storage transfer, source
  modification, deletion, reclaim or permission expansion. A Cold-only
  catalogue entry is not a local inference source: startup may use only a
  fully verified local Tier 1/2 copy after an explicit supported pull/promote;
  no fallback to NAS or network download.
- **LAIS-1.2-DSPARK — independently qualified speculative draft support.**
  Specify DSpark as a distinct, typed draft role and explicit runtime
  capability, not a filename heuristic or a synonym for existing MTP.
  Verify main/draft pairing, immutable model identities/revisions, complete
  manifests, architecture, tokenizer compatibility, and the actual backend
  executable/build/device and verified structured capability evidence.
  Unsupported, unknown, ambiguous or mismatched combinations must fail
  closed; no automatic enablement, downloads, backend replacement, silent
  MTP substitution or runtime flags inferred from free-form help.
  Preserve unique bundle-file ownership: a shared drafter across
  quantizations must not bypass collision, verification or lifecycle
  safeguards; use separate copies or specify a separately reviewed explicit
  ownership design before any shared-file support. Optional vision assets
  do not imply vision support. Qualify DeepSeek V4.1 Flash 1214 IQ2_XXS and
  MXFP4 separately; preserve existing MTP and non-draft behavior.

Acceptance: independent positive, negative, boundary and interruption/recovery
fixtures on disposable roots, including incomplete shards, hash/sidecar
mismatch, foreign markers, aliases/collisions, wrong draft pairing, absent
capabilities, interrupted publication and unchanged catalogue on rejection.
Retain existing regressions, local-first/offline behavior and all security
invariants. Separately authorize native acceptance on real hardware only
after the owner confirms the verified downloads; compare DSpark off/on
using matched model, prompts, sampling, context, backend and device, recording
effective placement, TTFT, prefill/decode, acceptance rate, RAM/VRAM, SSD
I/O and output correctness. No claimed speed or support before evidence.
