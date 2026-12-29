# LAIS — Release and test status

[Deutsch](TESTSTATUS.de.md)

## 1.1.0 · Decision of 30 December 2026

Enrico Lefass approves the [limited operational scope](../RELEASENOTES.md). Independent closing matrix for K10-15F2E2800206 with **74 PASS, 0 FAIL, 5 BLOCKED**. The version bump changes no behavior. The 1.1.0 launcher passed all 67 numbered offline selftest scenarios under Windows PowerShell 5.1 with exit 0.

| Area | Finding |
|---|---|
| N1 | Isolated fresh setup and rollback with process-local PATH. No production migration. |
| N2 | Process restart, SMB, mapped drives and ACL denial tested. Host restart and physical power loss under load remain BLOCKED. No unrestricted operational approval. |
| N3 | Technically accepted. OpenCode 2.6.7 with b13642 and local 4B model, context 16384, KV f16 and 0 MiB RAM prompt cache. Four edits, 5/15 to 15/15, additional boundary grid 16,777,216/16,777,216. Interactive TTCS 821.2671863 s including manual approvals. The earlier interrupted run remains rejected. |
| N4 | Functional inference with a 4B model and 0/1024 MiB comparison. No maximum capacity claim. |

N3 deviated from procedure. Five project rules persisted despite the one-time approval requirement. Seven approvals were reported, exact count unverified. Three shell syntax errors contradict the reported zero failures. The stored instruction had a trailing space. Timing applies only to this interactive run. No apparent human code correction. Retire the lab from use. Remove private originals and temporary permissions only after confirmation of external backup.

F1a (chronology), E12 (additional coverage contract), K8 (automatic handoff) and N5 (optional profiling) remain BLOCKED alongside N2. The reports below describe earlier states.

## K10 · 29 December 2026

[OpenCode checks](guides/K10.md) agreed on 2.6.6 and 2.6.7 in isolated copies with Bun 1.4.4. Update probe, active Doctor and launch preflight only. Native agent sessions were outstanding at this stage.

## 1.1 development candidate · 25 December 2026

[K9 package qualification](guides/K9.md) includes local archive, staging and rollback checks. The independent K8 acceptance covered the existing installation only. [K8 results and test boundaries](guides/K8.md). Independent K7 acceptance found 18 C2 failures in 905 checks and issued a NO-GO. The independent [K6](guides/K6.md) review found 16 C2 failures in 673 checks and issued a NO-GO. The independent [K5](guides/K5.md) review found 24 C2 failures in 569 checks and issued a NO-GO. The independent [K4](guides/K4.md) review found 40 C2 failures in 457 checks and issued a NO-GO. The independent [K3](guides/K3.md) review found 22 C2 failures in 329 checks and issued a NO-GO. The independent [K2](guides/K2.md) review found six failures in 235 checks and issued a NO-GO. The [first correction](guides/CORRECTION.md) received an independent NO-GO on 25 December. The following measurements describe the rejected first candidate.

### Comparison baseline B66F52D30A64 · NO-GO

Branch docs/lais-1.1-execution-capabilities at `180dde1c732e890922932df5024ac8c3c105572f9486bf0eba8be898fa7d0714` plus local changes. Launcher version still 1.0.1. Windows x64 build 26300, CMD bootstrap and Windows PowerShell 5.1.26100.10248. See [candidate procedures](guides/CANDIDATE.md).

- Baseline launcher SHA-256 `a2b29aad10e0ea32d4f209f4bfd08afedd40741a7a7e22b87e0f56336480e7be`.
- Candidate launcher SHA-256 `b66f52d30a646d8fd95d5ac6fa3c6d8453ddd2f7c4a48b47e8a4e9258f77b9d5`. Parser errors 0. All 6431 line endings CRLF. Compared 17 original test helpers by parsed source. No changes.

~~~powershell
.\lais.cmd selftest
.\lais.cmd help
git diff --check
git diff --exit-code HEAD -- fixtures/probe-c89
gcc.exe -std=c89 -pedantic-errors -Wall -Wextra -Werror range.c check.c -o check.exe
.\check.exe
~~~

The first four commands ran in the checkout with exit 0. The final two ran in a fresh temporary copy only. GCC 10.3.0 (tdm64-1), x86_64-w64-mingw32, compile exit 0 and expected baseline exit 1 with 5/15. All three original inputs matched SHA256SUMS. The integrated precheck reproduced this failure and rejected a stale build folder. Junction and ancestor junction checks rejected temporary Windows fixtures.

Both baseline and candidate passed all original tests including D1–D7, 36 Recovery, 81 A/B, 110 C checks in 17 scenarios and 25 CLI-list checks. The final run also passed 12 new numbered scenarios.

| Group | Scenarios | Evidence |
|---|---:|---|
| Lifecycle | 4 | CLI, refusal, markers, locks, legacy assets, ID reuse, four catalogue and five demote interruption points, tampering and interrupted recovery |
| Fixtures | 2 | Offline enrollment, original rejection, paths, input hashes, configuration drift |
| Evidence | 2 | Simulated compiler and adapter, function scope versus header, process and template failure, drift, conflict and truncation |
| Capabilities | 2 | Synthetic EXEs, skill discovery, unavailable tools, unknown metadata, child environment restoration |
| Cache | 2 | Simulated version/help, limits, five fake responses, missing and duplicate telemetry, decimal milliseconds |

A development run exposed Decimal JSON timing values in PowerShell 5.1. The parser now preserves them. Recovery after publication correctly skipped the catalogue write. The repeated interruption test now injects before recovery advances.

**Release gates remain open.** No installation or installed PATH check, physical multi-volume and SMB recovery, live backend version/help, GPU, actual agent shell, adapter dialog or cache performance trial. The simulated passing run is no evidence for a model or a working solution. External programs can race file checks. Treat local configuration and logs as private. Preserve epochs and verify rollback consistency. The owner must approve native checks, version and release separately.

**Date:** 22 December 2026 · Target: Windows 11 x64.

## Release identity (1.0.0)

The native-tested RC4 behavior was frozen; only three launcher version
identifiers were set to 1.0.0 (WebAgent, LaisVersion, Help). Tests,
expectations, profiles, model/storage logic and CRLF remained unchanged.
No new runtime component.

- RC4 archive SHA-256: `e81d07c0e21d7adca16abae90d959d171649cdaacf85a5daf531ee77b063d27e`
- RC4 launcher SHA-256: `c60d14ea2d1533f6552b22e6e72c92cba16b8bb7135b819007f5b4a0d86a27f0`
- 1.0.0 launcher SHA-256: `e50200f8b61b5fbf564054d1abad0a929f3bb433eebc83a934ce702a59ab568e`

## Native acceptance (user evidence)

| Check | Version/environment | Result |
|---|---|---|
| Installation, version, path, GPU, diagnosis | RC4, Windows 11 x64 | PASS; Doctor shows central RC4, Vulkan AMD + NVIDIA, no server running |
| Full offline selftest | RC4, PowerShell front console on Windows | PASS; exit 0, D1–D7, 36 Recovery, 81 A/B, 110 C, 25 CLI-list cases, 17 C scenarios; all older tests |
| Physical storage lifecycle | 0.6.0-rc5, Windows NTFS / USB NVMe / SMB | PASS; promote, reclaim, Cold archive with sidecar, Warm reclaim, pull and identical hashes in separate fixture |
| Persistent model bundles | Adoption, local Warm verification | PASS, Qwen4 + MTP (4 files) and Whisper (1 file), persistent 1:2:3 |
| Production Whisper archive | 1.0.0-rc2 | PASS; explicit archive, fresh SHA-256 of USB and NAS copies |
| Production Qwen4 archive | Release acceptance through RC4 | PASS per explicit user confirmation: Bundle SHA-256 OK, exit 0 |
| Compact progress | RC3/RC4 | PASS per user; Doctor shows per-file hash, throughput and duration |
| Local inference smoke test | RC4, llama.cpp build 13584 | PASS; `lais test`, exit 0, correct tool name, arguments and identifier; no model text executed |
| Browser chat | RC4 | PASS opening/display: screenshot of local llama.cpp UI with blade-coder; no independent chat-response evaluation from screenshot |
| Agents | Earlier native candidates | Installation and launch plans confirmed; Apogee used; autonomous long-duration code quality not accepted |

### RC4 inference evidence

```text
Runde 1 / 5,06 s
Prompt neu (timings.prompt_n): 204 Tokens / 55,83 Tok/s | Ausgabe: 28 Tokens / 19,94 Tok/s
Runde 2 / 0,58 s
Prompt neu (timings.prompt_n): 27 Tokens / 72,52 Tok/s | Ausgabe: 13 Tokens / 59,34 Tok/s
OK. Werkzeugname, Argumente und Kennung stimmen. Kein Modelltext ausgefuehrt.
LASTEXITCODE = 0
```

A single two-round smoke test, not a representative throughput benchmark.
The screenshot confirms visible UI at loopback, not search, agent or
chat functionality.

## Independent development checks (1.0.0)

PowerShell 7 on Linux: extracted embedded PowerShell, parsed and ran
complete existing selftest in isolated roots. RC4 then 1.0.0, both exit 0,
zero parser errors. Complete logs differed only in version line. Linux:
82 A/B (Windows 81), 36 Recovery, D1–D7, 110 C checks in 17 scenarios,
25 CLI-list checks and all older checks. Actual synthetic fixture files
14 bytes each, total 28 bytes. No production/NAS access.

Source diff shows exactly three expected version changes. Native RC4
acceptance is not a rerun of the final ZIP. After installation, check
`lais selftest`, `lais doctor` (1.0.0), and, if appropriate, inference/chat.

## Limitations

- Hardware/model compatibility outside tested combinations not guaranteed;
  no claim of universal model quality.
- Local/loopback and Ask-Before are not an OS sandbox; tested setup has
  no API authentication and permissive CORS. Do not expose to network.
- No accepted unattended agent workflow, automatic Cold loading or reclaim
  at server start, automatic GPU fallback or restart.
- Selftest uses synthetic files, not actual model integrity. Production
  archive verification proves bytes at time of verification, not permanent
  backup status.
- Manual text edition uses actual console excerpts; original screenshots
  are planned separately.

Historical development records stay outside the public release.

## Repository cleanup verification (22 December 2026)

ZIP restructuring preserved snapshot `lais.cmd` byte for byte (hash above).
No changes to executable code or tests. All 5,272 launcher line endings CRLF.

- ZIP test, extracted-file comparison and local links: PASS, 39 public
  files, 64 Markdown links, zero broken links.
- Extracted package: PowerShell parser zero errors; full PowerShell 7/Linux
  selftest exit 0 (82 A/B, 36 Recovery, 110 C in 17 scenarios, 25 CLI lists,
  D1–D7 and older tests). Temporary fixtures only.
- Git ignore and CRLF attributes checked in temporary repository. Not published
  by the development check.

Native final check remained the release owner's responsibility. No production
models, configuration or raw logs in reviewed archive.

## Private history exclusion (22 December 2026)

Separation of `docs/history/` changed no executable file. Git-ignore,
index checks and Git archive export verified using synthetic files in a
temporary repository. Even a deliberately force-added test file was excluded
from Git archive by export-ignore. Fossil rule added but not natively tested
(Fossil unavailable). All 39 public files matched the reviewed allowlist;
no private history entries.

Repeated development check: zero parser errors, full PowerShell 7/Linux
selftest exit 0 with counts as above; unchanged launcher hash. No new
native Windows test.

## 1.0.1 — documentation maintenance (22 December 2026)

- Published v1.0.0 tag tree checked against the prior public package:
  all 39 SHA-256 Git blobs match after Git's CRLF normalization of the launcher.
- Launcher SHA-256: `a2b29aad10e0ea32d4f209f4bfd08afedd40741a7a7e22b87e0f56336480e7be`.
  Exact byte diff: three 1.0.0 -> 1.0.1 replacements; all 5,272 CRLF
  line endings intact. Tests, implementation and license unchanged.
- Complete embedded PowerShell parser and selftest on PowerShell 7/Linux:
  zero parser errors, exit 0. Output identical to 1.0.0 except the version
  banner: D1–D7, 36 Recovery, 82 A/B, 110 C in 17 scenarios, 25 CLI lists,
  and all previous tests. No production or NAS queries.
- English and German documentation, language navigation, all 188 local
  Markdown links resolved. Both manuals: 16 chapters, 17 PDF pages,
  16 bookmarks, identical 16 PowerShell example blocks; rendered pages
  reviewed. Console snippets retain their original German text.
- Public package contains 63 files, excluding the private history.
  No original screenshots added; no runtime localization.
- Native Windows 1.0.1 acceptance remains pending; review the final
  installed path/version and run the offline selftest before release.
