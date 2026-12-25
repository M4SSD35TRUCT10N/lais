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

## 1.1.0 — queued operational improvements

- Metadata-only unregister and canonical ID rename; explicit verified Hot-to-Warm copy.
- [Agent implementation task](docs/agents/LAIS-1.1-STORAGE-LIFECYCLE-TASK.md) — CLI contract, safety, recovery and acceptance criteria.
- [Configurable coding benchmark fixtures](docs/agents/LAIS-1.1-BENCHMARK-FIXTURES-TASK.md) — owner-configured reference and work directories with unchanged integrity and acceptance safeguards; ship the [probe-c89 source fixture](fixtures/probe-c89/README.md) in the 1.1.0 distribution.
- [Coding benchmark evidence and compatibility diagnostics](docs/agents/LAIS-1.1-BENCHMARK-EVIDENCE-TASK.md) — separate autonomous iterations, human interventions and approvals; independently enforce authorized change scope and classify backend/agent failures.
- [Agent execution capabilities and shell preflight](docs/agents/LAIS-1.1-EXECUTION-CAPABILITIES-TASK.md) — discover the actual launcher/tool environment, hand off bounded capability evidence to agents, classify unavailable tools and shell mismatches, record skill loading separately from installation. No permission expansion or automatic tool installation.
- [Context and cache profiles](docs/agents/LAIS-1.1-CONTEXT-CACHE-TASK.md) — verified effective limits, bounded RAM prompt cache, separate prefill/compaction/reread measurements, 128k evaluation, no automatic disk cache or silent fallback.
- **Closed local coding comparison (2026-12-24):** prioritize reliable general-purpose model support and reproducible inference over maintaining extra specialized coding models in the tested lab. No fourth repetition of the same complex task; no default-model change or blanket model-quality claim. Carry forward bounded continuation diagnostics and independent cold acceptance, not the failed implementations. Further context/profile qualification is optional and separately authorized; see the linked evidence, capabilities and context tasks.
- Await explicit implementation authorization. The 1.0.1 feature freeze and existing release remain unchanged.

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

## After 1.1.0 — deferred architecture: machine-readable capability contracts (2026-12-25)

**Status:** OPEN / deferred until 1.1.0 has been fully accepted and released.
No change to the current candidate, C2 acceptance criteria, N1–N4 gates or
existing launcher runtime. No implementation or C89 rewrite is authorized
by this entry; approve a separate architecture decision and milestone first.

The 1.1.0 acceptance work revealed a recurring class of ambiguity when
machine decisions depend on human-facing backend help: aliases, line
wrapping, bracketed option references, conflicting declarations and the
scope of negations. A growing list of text-pattern patches cannot define
a reliable normative contract. These are synthetic acceptance findings,
not evidence of a fault in an installed backend.

- Prefer a versioned, bounded, explicitly specified INI capability contract
  (or a verified upstream structured capability interface) for
  machine decisions. Help text remains informational and may be retained
  as diagnostic evidence; its contents must not by themselves establish
  permission or verified support. Where no authoritative interface exists,
  qualify explicit backend/version-specific adapters using actual observed
  evidence instead of promising a universal help parser.
- Define a strict grammar, encoding, length and numeric limits, required
  fields, key/section uniqueness, canonical serialization, enumerated
  states (SUPPORTED, UNSUPPORTED, UNKNOWN), typed ranges and explicit
  semantics of zero/disabled values. Reject invalid, missing, stale,
  contradictory or ambiguous required evidence; no silent defaults,
  truncation, fallback or partial capability promotion.
- Bind capability evidence to actual executable identity (resolved path,
  version/build and integrity hash where applicable), backend/device,
  adapter/schema revision, qualification provenance and effective settings.
  A user-edited INI is desired configuration, not proof of support.
  Invalidate on identity/configuration drift; rediscovery is read-only and
  separately authorized where required. Keep capability separate from
  authorization and actual runtime success.
- Specify small, bounded functions with explicit inputs/outputs, error
  codes, ownership and side effects: parse -> validate -> establish
  capabilities -> plan -> execute. Validation/decision have no process
  or storage side effects. Start and Doctor consume one authoritative
  decision; execute only an independently authorized, validated plan.
- Evaluate an ISO C89 single-binary implementation or a small shared
  C89 component after 1.1.0 without changing the existing launcher or
  introducing Python/Node/package-manager dependencies. C89 alone does
  not guarantee safety; the formal contract and tested invariants do.
  Preserve CLI/config compatibility and storage/recovery invariants.
- Acceptance proposal: require real read-only backend identity and
  capability evidence, positive/negative/boundary fixtures, schema
  roundtrips, duplicates/unknowns/overflow/truncation, stale or substituted
  executable, conflicting evidence, and formatting-equivalence
  (metamorphic) tests for any remaining human-text adapter. A missing
  required capability blocks execution. Check Start/Doctor agreement and
  absence of side effects on rejection. Retain all earlier regressions;
  separate synthetic evidence from separately authorized native
  qualification. No production model, NAS, installation or download
  operations as part of this design task.

Principle: human-readable output informs; machine-readable contracts
control. Coordinate the versioned capability and acceptance interfaces
with NUNTIUS after release, without a new dependency or trust relationship.
