# LAIS 1.1.0 · Operation and recovery

[Deutsch](CANDIDATE.de.md)

**Limited operational release.** Recovery after an actual host restart or physical power loss under load remains unqualified (N2).

## Offline benchmark enrollment

Use the absolute path of the bundled fixtures\probe-c89 directory as the reference. The examples use placeholders. Inspect without options. Plan or explicitly confirm one work directory at a time. With --prepare the parent must exist and the destination must be absent. Without it, provide an existing fresh equivalent copy. Only the three trusted inputs are copied. The first enrollment replaces the legacy directory list. Further enrollments append to the same reference in the local tools root's benchmark.json. Changing directory never enrolls it.

~~~powershell
.\lais.cmd bench fixtures
.\lais.cmd bench fixtures --reference C:\Lab\reference --work C:\Lab\trial01 --prepare --plan
.\lais.cmd bench fixtures --reference C:\Lab\reference --work C:\Lab\trial01 --prepare --apply
.\lais.cmd bench fixtures --reference C:\Lab\reference --work C:\Lab\trial02 --apply
~~~

Run lais init crush --ctx 65536 in the new work directory only after checking the actual server limit. Review local and inherited settings. Run lais bench coding --cache warm --agent crush there. Agents and compiled code have your rights. Never reuse a modified copy or work in the reference.

Use a local tools directory separate from the reference and work directories. Schema 1 records absolute paths and creation timestamps. Up to 48 work directories and 16 KiB of configuration are supported. Keep the reference available. Without configuration the four original directories under C:\Projects remain eligible. The reference itself is always excluded. Missing files, conflicting names, links, nested paths and changed hashes block use. If preparation stops, inspect the reported parent directory for a partial .lais-probe-* folder or an unenrolled copy. Never replace a used copy. Preserve the configuration before manually retiring it while LAIS is stopped.

## Storage and recovery

Before switching read the [local transaction proof requirements](../specs/ARCHITECTURE-STORAGE.md). Pending work from earlier launchers cannot be adopted without matching proof.

These examples are independent. Substitute an existing ID or alias. Choose a free lowercase canonical ID for rename.

~~~powershell
.\lais.cmd model rename voice voice-q8 --plan
.\lais.cmd model unregister voice-q8 --plan
.\lais.cmd sync --demote voice --plan
~~~

Plans leave locks and models untouched. Replace --plan with --apply only after reviewing the operation. Confirmation precedes the exclusive lock, idle checks and renewed validation. With configured Cold, rename and unregister require access to the adopted marker and transaction metadata even when the model is local. Missing Warm, uncertain ownership or an open transfer blocks the change.

Rename retains aliases, registration time, ordered files, manifest and policy. The old ID is retired. Unregister removes the catalogue entry, all aliases and its policy. Models, sidecars and historic receipts stay in place. Legacy file selection may still work. Both actions reset usage and residence for affected IDs, including future reuse. Observe again before reclaim. Demote copies every adopted file from Hot to Warm under the current policy, including Whisper assets. It retains Hot, verifies both copies and refuses conflicting files. No Cold access or automatic demotion.

A target remains Pending while either its journal or the local authorization for its ID and tier exists. Even complete files with matching hashes are ineligible. An explicit tier request fails. An automatic start may use another policy-permitted copy after checking it separately. If the journal is missing, preserve all evidence and stop for owner review.

Since K2, LAIS requires the matching local authorization record as well as the journal and digest. Finish verified pending work with its corresponding trusted launcher before switching. Candidates before K2 lack this record. If identity or transaction state is uncertain, stop for owner review. Never remove, reconstruct or restore individual proof files. A cleanup error can occur after data changes have completed. With a retired record only metadata cleanup is possible. Without a journal do not repeat the operation to clear an error.

After interruption repeat the exact command and selector with --apply --recover. Recover pending transfers first. A completed command has no journal to recover. Stop on mismatch. Never remove lock, epoch, journal or staging files to force progress. Keep a consistent backup of launcher, quickstart, catalogue, storage configuration and evidence before migration. No automatic migration or version bump. Never downgrade during a transaction. The old launcher ignores epochs. After lifecycle changes, restore only a consistent pre-change snapshot with matching files and evidence under owner supervision.

## Independent benchmark evidence

The three trusted inputs must match the shipped SHA-256 values. A fresh strict GCC build must reproduce 5/15 with exit 1. Close the agent to start independent validation. Only the body of range_valid may change. The signature, opening brace, final brace and CRLF, tests, task, reference and configuration are protected. The conservative ASCII subset rejects quoted literals, directives, line splicing, ambiguous punctuation, unbalanced blocks and unsupported artifacts. A generated check.exe is ignored during postcheck. Validation builds separately. Inspect global tool configuration yourself.

For coding schema 2, match begin.json and result.json by run_id. Require completed status, final=true, accepted=true and all gates. Interrupted and invalid runs cannot qualify. Preserve schema 1 counts verbatim. Their mixed semantics prevent automatic conversion. In schema 2, count one autonomous revision per distinct correction. Exclude reproduction, reads, tests, final validation and simple continuation. Count corrective guidance and manual approvals separately. A combined action counts once in each applicable category. Report automatic and manual continuations separately. Blank or invalid counts are unknown. Corrections append to the original before finalization. Use the latest correction for analysis. Documentation remains unreviewed.

LAIS observes process exits, build and test outcomes, hashes, scope and elapsed seconds. Agent time ends at process exit. TTCS runs from launch through independent validation on success only. Total time also includes preparation and operator reporting. Operator reports and time-bounded session diagnostics are separate. A role-template error in a shared server session does not establish causality. Missing telemetry stays null. No automatic retry. Local reports contain private paths. Do not publish them.

## Reading coding results across versions

Use a read-only projection. Keep both original files and import by integer `schema` and `kind`. Do not rewrite historical reports. These rules apply to coding only. API and cache evidence have their own contracts. Treat missing and null as unknown, reject duplicate keys, type coercion, negative counts and invalid durations. Ignore unknown optional keys. Quarantine unknown schemas and inconsistent pairs.

1. For schema 1 keep the original outcome, timing and counts in a legacy view. There is no schema 2 run identity, scope proof or independent way to split combined counts. Never promote a legacy pass to a schema 2 pass.
2. In schema 2 a lone start is in progress or abandoned. A standalone invalid preflight result records an abort. Read a completed pair from one run directory only. Check both schema numbers and kinds, identical lowercase 32-hex `run_id`, and SHA-256 of the exact begin.json bytes against `result.begin_sha256`. Earlier development pairs without that digest remain unverified. A digest needs trusted local storage and provides no signature.
3. Require start `status=in_progress`, false `final` and `accepted`, null `ttcs_s`. For success require result `status=completed`, true `final` and `accepted`, `outcome=pass`, empty `findings`, matching evidence below and finite nonnegative TTCS equal to `elapsed_to_validation_s`. A completed rejection can be final. Invalid or interrupted records are never final. Never combine partial runs or infer success from filenames, process exit alone or operator reports.

| Fields | Schema 1 to 2 projection and types |
|---|---|
| compiler_version, compiler, compiler_sha256, compiler_profile, inventory | Preserve the old line array separately. For comparison extract the first major.minor.patch on its first line, otherwise null. Version is now a single nullable string. Compiler path remains text. Digest, profile and case inventory are text. |
| server_session, startup_observation, listening_signal, buffer_evidence | Retain only started_utc (UTC text) from legacy metadata in the session object. Map memory and actual_devices to memory and devices in the startup object. Signal is now null and evidence list empty. Keep the originals in the legacy view. |
| profile, model_id, backend_version, backend_sha256, requested_context, effective_context, requested_kv, effective_kv, cache_ram_mib, effective_cache_mib | Profile object separates request and observation, device arrays, memory, capacity and conflicts. Map legacy model.catalog_id/context/kv and executable_sha256 where available. IDs, version, hashes and requested KV are text, effective KV is a k/v object, limits are integers. No effective value from a request. Missing template or quantization stays null. |
| agent_id, agent_path, agent_source, agent_exe_sha256, agent_version, agent_version_source, endpoint, capabilities | Existing identity strings plus nullable product version and source, endpoint string and inventory object. operator_confirmation holds source, tool_shell, delivery strings and loaded_skills string array when reported. agent_prompt_suggested becomes null, agent_prompt_verified stays false. |
| project, reference, fixture, baseline, protected_inputs, input_hashes, config_sha256, candidate_sha256 | Paths and fixture ID are strings. SHA-256 text for digests. Preserve filename-to-digest maps, including before/after and after_validation maps. Missing new evidence stays unknown. |
| precheck, postcheck, agent_exit, scope, reference_unchanged, test_identical, input_files_unchanged | Check objects carry integer compile_exit/test_exit, passed boolean, expected text and elapsed_s number plus fresh/reproduced booleans and source_sha256 text. Require fresh builds, baseline hash and 0/1 with 5/15 reproduced, changed candidate hash matching postcheck and 0/0 with 15/15 passed. Require integer agent exit zero and all four boolean gates true. documentation remains unreviewed. |
| preparation_s, agent_elapsed_s, elapsed_to_validation_s, ttcs_s, total_elapsed_s | Seconds as numbers, timing_source Stopwatch. Preparation precedes launch. Total begins after start publication and includes operator input through reporting. UTC timestamps are text. observation_source identifies LAIS. |
| correction_attempts_reported, human_interventions_reported, metrics | Preserve both legacy nullable integers exactly. New runs leave them null. Each of autonomous, guidance, approvals, automatic_continuations, operator_continuations, failed_tools and repeated_failures has value (integer 0–999999 or null), source (observed, operator, derived or unknown) and ordered corrections (value, source, utc). Count repeats within failures. Do not sum categories to reconstruct people or interactions. |
| phase, status, outcome, failure, findings | Text except findings (ordered unique text array). Old free-form failure stays separate. outcome is primary, failure is nullable, findings includes primary on rejection. Missing gates in early records stay unknown. |

**Failure codes.** Before launch, invalid_preflight or api carries preflight_fixture, preflight_log, preflight_session, preflight_loopback or preflight_api. If safe, LAIS writes a standalone result.json. The error also contains compact JSON with log_unavailable if storage cannot be trusted or written. No fixture repair or retry. After start, distinguish invalid_precheck, agent_start, agent_process, timeout, interrupted, incomplete, output_limit, stream_error, template_role, backend, api, session_changed, stale_build, compile, test, scope, integrity (including run_identity), contract, conflict and unknown. Phase identifies preflight, agent, validation, report or the observed interruption. Keep backend_failure separate from reported_failure and failure_source. termination (normal, output_limit, stream_error, unknown), native_outcome (passed/failed) and tool_failure (unavailable, dialect, denied, start, nonzero, timeout, unknown) have separate termination_source, native_source and tool_source. A report never substitutes for independent checks.

## Capabilities and context

Only the first two examples below are offline previews. Doctor probes the installed tools. The last command requires a separately approved, freshly started owned server and sends five bounded synthetic requests to loopback.

~~~powershell
.\lais.cmd capabilities --agent crush --json
.\lais.cmd start dual --ctx 65536 --kv q8_0 --cache-ram 1024 --plan
.\lais.cmd doctor dual --cache-ram 1024
.\lais.cmd bench cache --cache cold
~~~

Inventory schema 1 checks local .exe files and PE metadata in the launcher environment and up to 32 project skills in .claude/skills. File versions may differ from product versions. The selected adapter is required for launch, GCC for coding. Optional tools and WSL grant no permissions. Copy the displayed preflight instruction manually. Confirm the actual tool shell and loaded skills inside the agent. Delivery, shell and skill use remain unknown without reports. Discovery and owner confirmation do not provide isolation.

RAM prompt cache accepts canonical decimal 0–16384 MiB. The finite 16 GiB ceiling bounds explicit requests without promising available RAM. Default 1024 MiB and one slot remain. Start and doctor require a matching local backend profile. Zero requires documented disable semantics. Plans skip probes. KV allocation, RAM prompt cache and OS cache have different meanings. Check effective n_ctx and device headroom. Unknown capacity requires manual review. New templates reserve the smaller of half the context (rounded down) and 8192 output tokens for OpenCode or 4096 for Crush. At 4096 both reserve 2048. All contexts from 1024 through 262144 remain selectable. Existing 1.0.1 templates with min(8192, floor(context/4)) retain their actual limits. Input including tools is context minus configured output. Even without an owned server the local budget is checked and the effective server limit remains unverified. [OpenCode 2.x](K10.md) requires verified CLI evidence. Unknown or incompatible OpenCode versions block launch. The Crush 1.1.0 check uses PE metadata. Unknown Crush versions require manual confirmation. Apogee has no LAIS-managed template. This checks configuration compatibility only. Conflicting startup evidence leaves the affected value unknown. Ambiguous disable semantics or inactive options block cache provisioning. No automated edits or fallback.

[K9](K9.md) qualifies the b13642 package. Start and doctor retain the [K8](K8.md) check of all 52 local EXE and DLL files. Use the separate devices command only on a verified installation. UNKNOWN blocks execution. Keep the last working backend and launcher together and request a reviewed profile for the changed build. Editing an INI or presenting help text cannot authorize it. The [K7 recording](K7.md) remains diagnostic evidence. The 32-line and 8192-character limits per option block remain in the offline text checks. Since K2, LAIS validates the integer context from both Crush templates before normal and coding launches.

The five cases are initial request, identical prompt, append, changed prefix and synthetic summary/resume. A cold declaration cannot prove a cold OS cache. Stopwatch measures wall seconds, backend timings supply evaluated and reused tokens and prefill/decode milliseconds when present. Load snapshots cannot establish peaks. Nonstreaming TTFT, evictions, agent compaction, UI ratios and rereads remain unknown without instrumentation. No persistent KV cache. Hardware qualification at 64k, 96k or 128k requires separate approval. See [test status](../TESTSTATUS.md).
