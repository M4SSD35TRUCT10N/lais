# LAIS — Changelog

[Deutsch](CHANGELOG.de.md)

## 1.1.0 · 2026-12-30

**Limited operational release.** Recovery after an actual host restart or physical power loss under load remains unqualified (N2). [74 PASS, 0 FAIL, 5 BLOCKED](RELEASENOTES.md)

- [K10](docs/guides/K10.md) checks OpenCode 2.x through its authorized CLI and binds the result to the executable. Bun PE metadata stays diagnostic.
- [K9](docs/guides/K9.md) pins the official b13642 Windows x64 Vulkan archive. All 52 component hashes match K8. Server setup and updates require the reviewed package identity.
- [K8](docs/guides/K8.md) binds cache support to a versioned catalogue and the exact local binary inventory. Explicit zero and default values are independent. Unqualified packages cannot be activated.
- K7 distinguishes option columns from wrapped references in backend help. The new recording also covers the prompt cache switch pair and RAM defaults. [K7 report](docs/guides/K7.md).

- K3 blocks a pending target even if its journal disappears. Its cache parser missed some contradictory declarations. [K3 report](docs/guides/K3.md).

- K2 retires storage authorization before cleanup and rechecks evidence at checksum publication. Both valid Crush templates reached the simulated adapter. K2 checks wrapped backend help. [K2 report](docs/guides/K2.md).

- Hardened transaction and manifest checks, run evidence, failure reporting, device names, discovery failures, context limits and cache observations. See the [Correction report and requirement matrix](docs/guides/CORRECTION.md).

- Added metadata-only rename and unregister with recovery, plus verified Hot-to-Warm copy.
- Added trusted fixture enrollment, independent coding gates, schema 2 evidence and local capabilities.
- Added bounded RAM prompt cache settings and five synthetic cache probes. Fixed ancestor checks for Windows separators. See [migration and limits](docs/guides/CANDIDATE.md).

## 1.0.1 — 22 December 2026

- Documentation fix: consistent English and German editions of maintained
  documents and complete user manuals (Markdown/PDF); clearly separated
  bilingual installed quickstart.
- Language conventions, documentation index and cross-links aligned.
- Only three launcher version identifiers changed. No runtime, schema,
  CLI behavior, tests, storage policy or agent changes. German console
  messages retained.
- See [release notes](RELEASENOTES.md) and [test status](docs/TESTSTATUS.md).

## 1.0.0 — 22 December 2026

- RC4 functionality frozen; only version identifiers and documentation
  set to 1.0.0.
- Native RC4 acceptance: selftest exit 0 (81 A/B, 110 C in 17 scenarios,
  36 Recovery, 25 CLI lists), Doctor and inference smoke test successful.
  Production Qwen4 and Whisper archive checks confirmed.
- Full offline development checks successful, logs identical except banner.
- German manual text edition in Markdown/PDF, compact quickstart and
  cleaned release package. Screenshots later.
- No schema, runtime or feature changes. See [test status](docs/TESTSTATUS.md).

The following historical entries describe their contemporary development
state. Older referenced reports and raw logs remain in the private archive.

## 1.0.0-rc4 — 22 December 2026

- Selftest: numbered storage scenarios, manifest overview and bundle sizes;
  expected negative tests without repeated transfer messages. All test
  conditions and production storage logic unchanged.
- Linux selftests and independent output checks PASS; native RC4 pending.

## 1.0.0-rc3 — 22 December 2026

- Interactive hash/copy progress updates one line per file; flush and
  completion use same line. Logs: progress every ten seconds.
  No storage logic change.
- Complete Linux selftests and pseudo terminal check successful; native pending.

## 1.0.0-rc2 — 22 December 2026

- File-level progress for storage copies and SHA-256, including existing
  Cold copies, package and EXE hashes. No policy, lock, recovery or format changes.
- Phase messages for staging, publication, ZIP extraction, API/release requests.
- New progress regressions and full Linux suite; native pending.
  Historical V1-RC2-REPORT.md.

## 1.0.0-rc1 — 22 December 2026

- Native RC5 storage lifecycle accepted. Production Qwen4/Whisper adoption
  and Warm hashes successful.
- Colon as alternative list separator for aliases, tier and GPU lists;
  valid comma lists still supported.
- 25 extra CLI list tests; full Linux selftest PASS, native release pending.
- No storage algorithm, schema or runtime changes. Historical V1-RC1-REPORT.md.

## 0.6.0-rc5 — CLI bugfix (22 December 2026)

- Fixed missing --recover default in sync/reclaim. Parser initializes all
  new storage flags with correct types.
- Native RC4: 92 C tests successful; first real transfer failed at Boolean
  binding before writing; Warm file intact.
- 18 additional CLI checks, 110 C checks total, full Linux selftest exit 0;
  native RC5 pending. Historical RC5-REPORT.md.

## 0.6.0-rc4 — Phase C/D candidate (22 December 2026)

- RC3 selftests on target Windows via PS 5.1/7 successful.
- Explicit Cold adoption, archive/pull/promotion, safe manifest-based
  staged transactions, Pending/recovery, sidecar publication, free space checks.
- Adaptive local promotion and explicit reclaim with observed residence,
  idle threshold, independent fresh backup verification and run locks.
  No startup auto-reclaim, Cold deletion or NAS access on plans.
- Linux PowerShell: 92 Phase C, 82 A/B and 36 Recovery plus existing tests
  PASS. Native RC4 pending. Historical PHASE-C-REPORT.md and NATIVE-RC4-ABNAHME.md.

## 0.6.0-rc3 — Phase A/B candidate (21–22 December 2026)

- PowerShell 7 -> CMD -> Windows PowerShell 5.1: process-local PSModulePath reset.
- In-place registration/adoption, strict manifest with length/SHA-256/roles,
  explicit local verification, atomic JSON publication and exclusive lock.
- Stable IDs/aliases including Qwen4/MTP, known legacy and local models;
  Whisper separate. No silent fallback for managed sources.
- Local Hot/Warm discovery via movable marker, degraded mode, explicit
  runtime tier; Cold never implicitly contacted.
- Usage evidence from process/API readiness, LFU/LRU and space planning.
  No actual migration, promotion, eviction or sync execution.
- PowerShell 7.4.19/Linux: 82 new A/B and 36 Recovery plus all earlier tests
  passed; Windows pending. Historical PHASE-B-REPORT.md and MIGRATION-ABNAHME.md.
  Not stable.

## 0.5.0-rc2 — 20 December 2026 (Windows test candidate)

- BUG-001: normalize Apogee SemVer with build metadata to base release tag.
  Real output `apogee version v0.41.0+6124.gb370a6e08f42` becomes `v0.41.0`.
  Invalid suffixes, prereleases and conflicting base versions rejected.
  Other version parsers unchanged.
- BUG-002: `update --check` continues remaining components after component
  version/metadata error; warning and aggregate exit 1. Actual updates
  remain fail-fast. Check alone does not download/replace.
- Full selftest with real Windows output fixture, negative parser cases,
  offline check error isolation and real Linux stub version process.
  Simulated fault in actual update path confirms abort. User verified
  native installations of new agents; native RC2 check and coding acceptance pending.
- Existing pins, inference, download, agent launch and rollback unchanged.

## 0.5.0 — 19 December 2026 (Windows test candidate)

- Agent registry: OpenCode, Apogee, Crush; tools folder ahead of PATH,
  external EXE only with consent, default OpenCode. Commands `agents`,
  `agent [name] --plan`, `init [name]`, `chat --plan`, `chat`.
- OpenCode --standalone retained; Apogee loopback endpoint and model alias
  Ask-Before; Crush CRUSH_CLIENT_SERVER=0 and generated local configuration.
  Temporary environment restored; observe new processes, no blanket taskkill.
- Optional setup/update packages: confirmed release metadata, exact asset
  names, SHA-256, existing rollback. Pins unchanged; no updates for PATH installs.
- C89 benchmark accepts --agent and records agent, EXE and local configuration;
  independent acceptance unchanged.
- Agent matrix compares documented functionality/licenses and proposes
  separate research capability. Embedded chat reachable, no search provider.
- User confirmed llama.cpp update and progress in 0.4. Development: parser
  and full selftest PASS; three native stub starts plus configuration,
  plan and environment restoration PASS; eight critical functions unchanged
  from 0.4.0-rc. Native new agent path acceptance pending.

## 0.4.0 — 18 December 2026 (Windows test candidate)

- Compact confirmed setup/update download progress: written/expected MiB,
  percentage, average rate. Wide interactive console updated about once a
  second, fallback text about every five seconds; separate start/end.
  No blue PowerShell overlay.
- Streaming HTTPS download, limited prevalidated GitHub/GitHubusercontent
  redirects, connection/read timeouts and size checks during transfer.
  No assumption of HTTP Content-Length. No premature success on oversized,
  incomplete or failed transfer. ZIP SHA-256, layout, consent, backup and
  replacement mandatory.
- PS7/Linux stream/redirect fixtures, simulated full update and nine
  unchanged native argv combinations passed. Native transport acceptance
  and llama.cpp update pending. Setup pins remain last accepted baseline.

## 0.3.5 — 18 December 2026 (Windows test candidate)

- RC2: native download progress only during confirmed setup/update archive
  downloads; restore prior preference after success/failure. Explicit
  download, SHA-256, extraction, replacement and version phases.
  Existing transport, validation and pins unchanged.
- RC1: native preview, GitHub query and OpenCode v2.5.1 -> v2.6.4 update
  passed; running processes correctly blocked update. Recheck v2.6.4,
  no newer matching release. llama.cpp update/progress acceptance pending.
- `update [llama|opencode] [--check|--plan]`: separate offline preview,
  confirmed release metadata and replacement per tool. Real CLI versions
  with timeout; numbered llama.cpp prereleases and stable OpenCode v2;
  no downgrades or automatic installation of missing programs.
- Setup pins/behavior unchanged. Adopt new release only after size,
  SHA-256, layout and version checks.
- Process checks, update mutex, existing EXE rehash, unique backup names,
  full Vulkan directory backup and rollback attempt on caught errors.
  No automatic termination of servers/agents; abrupt interruption may
  require manual recovery.
- Local begin/result logs with version, archive, EXE and backup data.
  No model, project, PATH or saved tools path changes.
- PS7/Linux: full selftest, simulated metadata/download/install/rollback,
  SHA-256 fault, abort, equal/older version and running process; nine
  native argv combinations unchanged. Native Windows pending.

## 0.3.4 — 18 December 2026 (maintenance, internally accepted)

- `start` and `doctor` accept --load-mode auto|none. Without flag native
  args and inherited environment unchanged. Explicit CLI value overrides
  corresponding environment only for native process. No automatic mode
  switch, installation, profile, model/KV/sampling, pin or project change.
- Start/Doctor separate desired, documented and native loading evidence.
  Bounded mmap/lazy/prefetch log parsing plus existing buffers. Old logs
  remain readable; no invented missing start mode.
- session.json and associated bench logs record mode/source; no claimed
  mode for unknown/foreign session. Unknown env values not printed.
- Windows v0.3.3 A/B/A with temporary native mode: 0.70/15.20/0.32 GiB
  free RAM after API test, unchanged GPU placement. Qwen4/MTP none:
  14.60 GiB free after successful C89 benchmark, TTCS 203.73 s. System-specific,
  not equivalent to native v0.3.4 acceptance.
- Offline selftest, argv comparison, simulated child process/env/benchmark
  checks and old log fixture passed PS7.4.19. Native Windows CMD/PS5.1
  accepted 18 December 2026: explicit none with MTP, selftest, associated
  listener, API tool test, load_mode metadata in result JSON. Independent
  C89 acceptance was previous v0.3.3 with same config.
- Formal release from accepted version: copyright corrected, program
  logic/ISC terms unchanged. Documentation/GitHub preparation updated.
  Early 0.x, no general security, hardware or production acceptance.

## 0.3.3 — 18 December 2026 (maintenance test candidate)

- Complete captured native server.log retained; compact console by default
  including --verbose. Warnings/errors, startup, CPU buffer fallbacks and
  native timing lines; long lines shortened only on screen.
- Structured startup diagnosis at listening signal, separating Fit/actual
  buffers, layer offloads, GPU/host memory and CPU fallback; machine-readable
  startup.json. Doctor uses associated startup.json; legacy sessions readable.
- `--raw-log` restores unfiltered console output. Native arguments and `--verbose` remain unchanged. Session metadata records the console mode.
- Real earlier Windows log fixture and simulated native starts passed.
  Native Windows acceptance pending.

## 0.3.2 — 18 December 2026 (maintenance test candidate)

- Expected local GGUFs under models preferred. Incomplete/empty local
  files abort; no silent cache substitute.
- --hf-cache retains offline repository startup. Without local main file,
  existing known repository cache available offline. Missing/empty cache
  reported before inference; existing cache remains unverified.
- --local forces local files; --download requires confirmation for
  repository access. Setup needs no HF cache, preserves existing files/dirs.
- Unified source for start, preview, Doctor and session metadata. Local
  startup sets no HF cache environment variables. MTP draft also checked.
- GPU/sampling/context/tool pins unchanged. Existing/new selftests, native
  argv comparisons and simulated startup passed PS7.4.19. Windows pending.

## 0.3.1 — 16 December 2026 (maintenance release candidate)

- `start ... --verbose` adds only confirmed native `-lv 5`.
  Normal args unchanged; Doctor accepts preview.
- Parse complete loaded status_change snapshots from llama.cpp logs
  (per-device model/context/compute bytes and Host); bounded wrapped JSON.
  Incomplete data not accepted as placement evidence.
- Fit estimates separate from actual buffers; RS/KV/CPU buffers, CPU
  fallback and multiple layer-offload reports listed individually,
  no double aggregation.
- Native loading/listening time, internal warm-up, CORS/API-key warnings
  recognized. Old listening log format compatible.
- Skip HTTP check when known no listener; API check possible if unknown.
- Distinguish PE metadata from CLI version via Doctor --agent-version.
- API benchmark adds prompt and generation token counts from existing
  native timing fields; numeric (null if absent, 0 stays 0), readable rates.
- Reject cold benchmark if earlier client inference observed in session log;
  still no proof of cold OS cache.
- Reference/acceptance logic, CLI and pins unchanged. No automatic
  installation, repair, exposure or authentication changes.

Real Windows v0.3 mobile logs confirm 33/33 layers on Vulkan1 and tool
calling. v0.3.1 parser tested against logs; development used existing PS7
environment, not new native Windows/TTCS acceptance.

## 0.3 — 16 December 2026 (release candidate)

### Added

- `models`: built-in keys, local GGUF inventory.
- Per-start model override, local Inkling-2-Mini, simple GGUF filenames
  and classic split checking; profile and model independent.
- Explicit context, KV cache, sampling, reasoning; profile defaults unchanged.
- Doctor: Vulkan enumeration, passive tool version/hash or optional agent CLI
  version, desired arguments, local API/CORS/listener, buffers/errors,
  RAM snapshot and project check.
- Per-start server log with flags, EXE hash, model info, UTC output,
  listening/ready and exit when observable.
- API bench: two-round tool calling, explicit cache class, separate warm-up,
  token/timing fields and JSON.
- Coding bench: interactive OpenCode and independent C89 acceptance in four
  comparison folders, strict GCC flags, byte comparison and hashes;
  TTCS only on evidenced success; corrections/interventions self-reported.
- Expanded offline selftests, release criteria and limits.

### Changed

- OpenCode --standalone, no global config changes. Check local config and
  loopback before launch; no silent adoption of foreign/ambiguous config.
- Refuse occupied port 8080; no automatic restart or GPU fallback.
- LAIS API uses direct local HTTP without proxy/redirect, explicit response
  and error validation.
- Smaller chosen context reduces template output limit; 32K/64K unchanged.
- CMD wrapper argument limit increased 20 -> 40.
- No required API key or CORS enforcement; local API remains compatible,
  security boundaries explicitly documented.

### Preserved

- Single CMD, embedded Windows PS5.1, ISC, Vulkan, existing tools pins,
  confirmation for downloads and default offline model acquisition.
- Commands/profiles dual, solo, dense, mobil, model/MTP/cache defaults,
  installation with backup before replacement.
- No overwrite of OpenCode config, no PATH, registry or global policy changes.
- All v0.2 tests preserved; eight example invocations have identical native argv.

### Known limitations / release gates

- New Windows/Vulkan/eGPU/OpenCode 2 paths not yet approved on Blade.
- No reliable conclusion on Intel iGPU utilization or Inkling performance.
- No guaranteed cold OS cache, complete GPU telemetry or peak VRAM
  measurement; tool calling and TTCS differ.
- No OS sandbox or automatic API credentials; diagnose but do not
  universally enforce CORS/authentication.
- No unattended agent run or automated TUI transcript extraction; no
  new model/tool downloads in that development round.
- See historical TESTSTATUS.md.

## 0.2 — 16 December 2026

Accepted baseline: central Vulkan server with hardware profiles and local
model cache, optional OpenCode CLI, pinned release archives, confirmed
SHA-256 downloads, project template and two-round tool test.
Project provided practical Windows inference and C89 results; no
remeasurement in v0.3 development.
