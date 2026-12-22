# LAIS — Release and test status

[Deutsch](TESTSTATUS.de.md)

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
