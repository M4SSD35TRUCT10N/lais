# LAIS 1.1.0 — Context and cache profiles

[Deutsch](LAIS-1.1-CONTEXT-CACHE-TASK.de.md)

Status: proposed, awaiting implementation authorization. 1.0.1 remains frozen.

## Situation

The launcher already supports `--ctx` (1024–262144) and `--kv f16|q8_0|q4_0`; its server command uses one parallel slot, `--cache-ram 1024 --cache-prompt`. Agent compaction can rewrite a previously reusable prefix and trigger repeated prefill and file reads. Larger context can defer compaction but is not a cache fix. The requested context is not proof of effective capacity. LAIS owns provisioning and measurement, not an external agent's compaction algorithm.

## Implementation scope

- Add proposed `--cache-ram MIB` to applicable start/plan/doctor workflows, with default 1024 unchanged, nonnegative canonical integer, explicit finite upper bound (propose 16384 MiB; document final limit and rationale). Zero disables RAM prompt cache only if the installed backend documents that meaning. Validate availability and semantics from actual backend version/help; incompatible or unknown capability yields actionable diagnostics, no silent fallback. Keep one slot/defaults unchanged; no unlimited mode.
- Show requested/effective context, KV formats and configured RAM-cache capacity, model identity/hash where available, backend version, device assignment, per-device allocations/headroom and CPU fallback if observed. Distinguish planned estimates from observed values, allocated KV from RAM prompt cache and OS page cache. Reject invalid configurations; report insufficient/unverified resource capacity. No model-specific capacity promises, auto-reduction of context, KV precision, offload or cache, or uncontrolled changes to external agent configs.
- Align agent model limits with actual backend total context, allow reserve for output/tools. Inspect current agent/version capability and config; planning must not overwrite existing config. Explicit approved edits only; report known incompatibilities. Do not disable protective compaction to increase benchmark scores.
- Record cold start, exact same prompt, same prefix plus append, changed prefix and compaction/resume with bounded synthetic fixtures. For each, report available backend reuse/evaluated tokens, prefill duration, TTFT, wall-clock, memory by device, evictions, agent summary duration/tokens and repeated source file reads/bytes if instrumented. Separate UI-reported ratio from actual backend measurements; missing fields unknown (not zero), no raw prompts, credentials or private histories in reports. Schema/version and clock boundaries recorded.
- Optional, separately authorized performance qualification only: compare 64k Q8_0 reference, 96k Q8_0, 128k Q8_0, 128k Q4_0 (65536/98304/131072 actual tokens), fixed model, devices, load mode, output reserve, slot/batch, and task. First hold RAM cache at 1024 MiB; then isolated 1024→2048→4096 MiB tests only with measured headroom; one factor at a time, repeat matched cold/warm runs, abort OOM/paging severe degradation, compare independently checked coding correctness. No claim that Q4_0 is quality-neutral. Do not alter active runs; qualification separate from comparative coding.
- No default disk-persisted KV/slot/raw prompts. Persistent caching excluded until separate opt-in design for authorization, isolation, identity, integrity, local file permissions, secrets, retention, invalidation and deletion. No shared caches/logs between independent candidates. Agent checkpoint/selection belongs to NUNTIUS and skills.

### Scope refinement (2026-12-24)

The closed local coding comparison included a larger requested 96k context and revised skills; it still did not yield an acceptable candidate. Neither effective 96k capacity nor causal benefit/loss can be inferred from that observation. Prioritize robust provisioning and measured reuse for the owner's chosen general-purpose model portfolio; no dedicated coding model, 128k capacity, model purchase/download or new complex coding experiment is required for 1.1.0. Any future hardware/profile qualification is optional and needs separate approval with one variable changed at a time. Preserve existing defaults and limits. Separate observed cache metrics, active prefill/decode, compaction, source rereads, interruptions/continuations and operator wait; if telemetry cannot distinguish phases, mark unknown rather than attributing elapsed time. The existing synthetic acceptance fixtures remain mandatory.

## Acceptance

- Plan/help/doctor validation, omitted/valid/zero/invalid/too-large values, unsupported backend/flag, unknown effective limit, memory pressure/fallback, output reserve and agent mismatch. Fake backend fixtures: exact args, one slot, unchanged default 1.0.1 semantics, no process launch/network/config writes in plan.
- Deterministically test telemetry parser: missing/invalid/duplicate fields, redaction, cold/warm/changed prefix, compaction classification, no invented cache hit counts, no leaked prompts. Record commands/exit codes, resource peaks and profile/config fingerprints.
- Native Windows PowerShell supported profiles and selftest; offline synthetic tests first, explicit owner approval for real model runs; publish measured evidence with backend/version and separate no-run gates. Retain CMD/PowerShell architecture, no Python/Node/npm dependency, no automatic extra tool installation, DE/EN docs and versioned regression tests. No release without approved gates.

References: [llama.cpp server documentation](https://github.com/ggml-org/llama.cpp/tree/master/tools/server), [OpenCode configuration](https://opencode.ai/docs/config/). Installed versions and `--help` take precedence over current upstream docs.
