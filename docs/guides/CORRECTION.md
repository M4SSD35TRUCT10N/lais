# LAIS 1.1.0 correction candidate · 24 December 2026

[Deutsch](CORRECTION.de.md) · [Reader and operations](CANDIDATE.md) · [Baseline](../TESTSTATUS.md)

**Historical F097 assessment.** Independent review on 25 December found 14 failed checks and five failed requirements. See [K2](K2.md) for the correction and new assessment.

**Development reassessment only.** The independent NO-GO on B66F52D30A64 stands. All 20 failures reproduced on the preserved candidate. The same 113 checks passed on the corrected launcher. The 17 failed requirements now pass the local test or inspection described below. Nine remain BLOCKED. Independent reassessment, version change and release remain with the owner.

docs/lais-1.1-execution-capabilities · 180dde1c732e890922932df5024ac8c3c105572f9486bf0eba8be898fa7d0714 plus local changes · LAIS 1.0.1 · Windows 11 x64 26300 · Windows PowerShell 5.1.26100.10248 · GCC 10.3.0 (tdm64-1), x86_64-w64-mingw32.

- Original ZIP SHA-256 `0595167a9022eeef69ef0bb75facbbae86edb7a038a01a1b9897d7c57acac795`
- lais.cmd SHA-256 `F097FED22F5287B12BFA63E012C87EEB0503E568BED14989E71E774EE87AB78F`
- New archive hash in the adjacent .zip.sha256 file. This is a local integrity check, without signed provenance.

## Measured regression

The two test columns give pass / fail / process exit. Zero blocked test cases in either run. The independent scripts were replayed locally in five fresh processes. No change to group scripts, assertions or fixture hashes. The temporary common.ps1 for the new target pins the SHA-256 above and checks dispatch at zero-based index 6923, loading lines 29..6922. The original loader remains bound to the old target. The five scripts and raw evidence stay outside the package.

| Group | B66F52D30A64 | F097FED22F52 |
|---|---:|---:|
| storage | 19 / 4 / 1 | 23 / 0 / 0 |
| bench | 26 / 3 / 1 | 29 / 0 / 0 |
| profiles | 19 / 10 / 1 | 29 / 0 / 0 |
| extra | 18 / 1 / 1 | 19 / 0 / 0 |
| boundary | 11 / 2 / 1 | 13 / 0 / 0 |

T049 reproduced a false TTCS of 0.7714571 s with mismatched IDs. After correction the independent postcheck still passes but the result is invalid with integrity/run_identity, accepted=false and TTCS null. Eight simulated adapter invocations, eight real GCC prechecks and seven postchecks. Task drift stopped one before rebuilding. No model timing claim. Both 4096 plans now exit 0 with 2048 output and 2048 input including tools.

Baseline 1.0.1, original development checkout and corrected checkout selftests all exited 0. Existing groups include D1–D7, 36 recovery checks, 81 A/B, 110 C in 17 scenarios, 25 CLI-list cases and unnumbered checks. The corrected launcher also passed L/01–04, F/E/K/P each 01–02 and R/01–11. All 34 prior Test-Lais functions compared by parsed source. Only Test-LaisStarter gained five calls. Zero parse errors, 6968 CRLF and no other line endings. Help and Git checks below exited 0. Standalone GCC in a fresh fixture compiled with exit 0 and produced the expected 5/15, exit 1.

Commands by working directory. Use a disposable extraction and isolated TEMP, TMP and LOCALAPPDATA. The last line runs once per group in a separate Windows PowerShell 5.1 process from its temporary replay directory with $group set to the table name.

~~~powershell
.\lais.cmd selftest
.\lais.cmd help
git -c safe.directory=C:/Projects/lais diff --check
git -c safe.directory=C:/Projects/lais diff --exit-code HEAD -- fixtures/probe-c89

# probe-c89
gcc.exe -std=c89 -pedantic-errors -Wall -Wextra -Werror range.c check.c -o check.exe
.\check.exe

# storage, bench, profiles, extra, boundary
$a=$PWD.ProviderPath
& ([scriptblock]::Create([IO.File]::ReadAllText((Join-Path $a ($group+".ps1")))))
~~~

## Requirements · 70 PASS · 0 FAIL · 9 BLOCKED

Original verdicts belong to the independent review. Current verdicts are local. Test IDs identify the original discrepancies. Other references name the checks or inspection basis.

| ID | Original | Local | Finding or prerequisite | Evidence |
|---|---|---|---|---|
| A1 | PASS | PASS | Branch, HEAD and baseline verified | Git |
| A2 | PASS | PASS | Public file list, SHA-256 and extracted bytes | ZIP |
| A3 | PASS | PASS | No private history, settings, builds or logs | Git, ZIP |
| A4 | PASS | PASS | CMD, PowerShell 5.1, parser and CRLF | AST |
| A5 | PASS | PASS | Existing tests retained and extended | selftest |
| A6 | PASS | PASS | Runtime and offline defaults preserved | CLI |
| D1 | PASS | PASS | Language pairs and local link targets | ZIP |
| D2 | PASS | PASS | Help and paired operational guidance | help, CANDIDATE |
| D3 | FAIL | PASS | Reserve caps, smaller windows and old templates documented | R/11, T063, T064, T068, T069 |
| D4 | FAIL | PASS | Field types, migration, error codes and provenance documented | CANDIDATE |
| D5 | PASS | PASS | Both manuals still refer to 1.0.1 | ZIP |
| D6 | BLOCKED | BLOCKED | Editorial gate. Final 1.1 documents, visual inspection of both PDFs and owner sign-off needed | RELEASE-CHECKLIST |
| S1 | PASS | PASS | Lifecycle command grammar and rejection | L/01, storage |
| S2 | PASS | PASS | Read-only plans and refusal | L/01 |
| S3 | PASS | PASS | Exclusive lock, idle checks, marker and drift | L/01–02, X2 |
| SA1 | PASS | PASS | Unregister retains bytes and legacy access | L/04, X6 |
| SB1 | PASS | PASS | Reject ID and alias collisions | L/03 |
| SB2 | PASS | PASS | Rename preserves metadata and bundle order | X4 |
| SAB1 | PASS | PASS | Epochs separate history on reuse | L/04 |
| SAB2 | PASS | PASS | Configured tier checks for both IDs | L/03, X3 |
| SAB3 | PASS | PASS | Lifecycle intent and atomic metadata publication | L/03 |
| SAB4 | PASS | PASS | Roll-forward only with matching catalogue and proof | S12–17 |
| SC1 | PASS | PASS | Explicit demote retains Hot and policy | L/02, X5 |
| SC2 | PASS | PASS | Warm identity and headroom checks | L/02, B2 |
| SC3 | PASS | PASS | Protected reads, staging and verified publication | L/02, X5 |
| SC4 | FAIL | PASS | Array roles rejected before transfer. Validate name, role, size and digest without coercion | R/01, X1, B1, T082, T101 |
| SC5 | PASS | PASS | Interrupted transfers and foreign content | C/01–17, L/02 |
| SC6 | FAIL | PASS | Strict scalar journal types and separate local proof prevent publication or deletion on tamper | R/02, R/05, T018, T019, T020, T021 |
| S7 | FAIL | PASS | Demote failure with journal reports Pending and exact recovery selector | R/05 |
| S8 | FAIL | PASS | All five independent test groups passed in replay | T001–T113 |
| F1 | PASS | PASS | Explicit enrollment and inspection | F/01 |
| F1a | BLOCKED | BLOCKED | Historical evidence. A dated specification or reviewed revision predating implementation is needed. Current documentation cannot prove sequence | Git |
| F2 | PASS | PASS | Legacy defaults preserved, no fallback on invalid enrollment | F1–2, B3 |
| F3a | PASS | PASS | Reject aliases, links and path overlap | F3–8 |
| F3b | FAIL | PASS | Reject superscript device digits and blanks before device suffixes | R/08, T035, T036 |
| F3c | PASS | PASS | Separate roots and explicit fresh copy | F/01, F9 |
| F4a | PASS | PASS | Pinned inputs and fresh failing precheck | F10, X7–9 |
| F4b | PASS | PASS | Protect task, reference, configuration and tests | E/01, E-task |
| F4c | FAIL | PASS | Publication checks start bytes and run ID under read lock | R/06, T049 |
| F5 | PASS | PASS | Fixture, adapter and available runtime evidence | bench, R/10 |
| F6 | PASS | PASS | Loopback and cache declaration contract retained | P/02 |
| F7 | PASS | PASS | Original three files and hashes preserved | SHA256SUMS |
| E1a | PASS | PASS | Counters, corrections and provenance | E/02, X10 |
| E1b | PASS | PASS | Separate stopwatch boundaries | E/01, bench |
| E2 | PASS | PASS | Atomic records and nonfinal interruptions | B7, E-limit |
| E3 | FAIL | PASS | Read-only migration separates historical counts, versions and session details | CANDIDATE |
| E4 | FAIL | PASS | Missing or changed start invalidates result and TTCS. Existing results never overwritten | R/03, R/06, T049 |
| E5 | PASS | PASS | Function body restriction independently checked | E-pass, E-header |
| E6 | PASS | PASS | Separate test, integrity, scope and documentation | E-task, E-unchanged |
| E7 | PASS | PASS | Primary outcome and additional findings | E/01–02, bench |
| E8 | FAIL | PASS | Structured early aborts with stage and safe storage fallback | R/07, B3 |
| E9 | PASS | PASS | Bounded session role diagnosis | E-role, E-old, B8 |
| E10 | PASS | PASS | Available endpoint and identity evidence, no saved coding prompt | bench |
| E11 | PASS | PASS | Cold build identity and independent conflict gates | E/02, E-conflict |
| E12 | BLOCKED | BLOCKED | Future scope. Needs an approved new fixture, positive and negative probes and any explicit coverage threshold with boundary cases | E/02 |
| K1 | PASS | PASS | Bounded inventory and JSON errors | K/01, B6 |
| K2 | PASS | PASS | Application identity, precedence and optional tools | K1–3, B4–5 |
| K3 | FAIL | PASS | Inaccessible search folders preserve uncertainty when unresolved | R/08, K5–6, T080 |
| K4 | PASS | PASS | Shared launch preflight and manual handoff | K4 |
| K5 | PASS | PASS | Skill hashes without execution | X11 |
| K6 | PASS | PASS | Separate reported tool failures | X10 |
| K7 | PASS | PASS | Redaction and child environment restoration | K/01–02 |
| K8 | BLOCKED | BLOCKED | Adapter evidence. Needs approved real adapter, documented delivery mechanism and observed acknowledgement in the actual tool shell | N3 |
| C1 | PASS | PASS | Cache limits, default, profiles and one slot | P/01, P8–10 |
| C2 | FAIL | PASS | Require recognizable version and unambiguous active flags. Reject ambiguous zero semantics | R/09, B10, T054, T055, T056, T057, T113 |
| C3a | PASS | PASS | Separate requested and observed capacity | P/01, R/04 |
| C3b | FAIL | PASS | Retain compact KV, cache and pressure evidence. Merge older summaries and mark conflicts | R/04, R/10, T059 |
| C4 | FAIL | PASS | Shared capped budget for new templates. Read actual reserve on launch | R/11, T063, T064 |
| C5 | FAIL | PASS | Small plans restored for both adapters | R/11, P7, T068, T069 |
| C6 | PASS | PASS | Effective mismatch blocks. Unknown limits stay unverified | P/01 |
| C7 | FAIL | PASS | Check PE product version against documented templates and validate budget even without session ownership | R/11, Get-LaisAgentPreflight |
| C8 | PASS | PASS | Five bounded synthetic cache requests | P/02 |
| C9 | PASS | PASS | Reject ambiguous timing and token evidence | P/02, B9 |
| C10 | PASS | PASS | Unobserved phases and peaks remain unknown | P/02 |
| N1 | BLOCKED | BLOCKED | Operations. Separate installation approval, backup, PATH, real doctor and rollback test | RELEASE-CHECKLIST |
| N2 | BLOCKED | BLOCKED | Storage lab. Approved independent volumes, removable and mapped drives, SMB, access denial, concurrency and power-loss trials | ADR 0002 |
| N3 | BLOCKED | BLOCKED | Native integration. Approved real agents, observed shells, skills, handoff, dialogues and API attribution | K8 |
| N4 | BLOCKED | BLOCKED | Hardware. Approved backend help/version and inference with measured GPU, context, RAM, VRAM, pressure and reuse | P/01–02 |
| N5 | BLOCKED | BLOCKED | Optional qualification only. Separate approval, fixed model and controls, 64/96/128k KV comparisons and isolated 1024/2048/4096 MiB sweep with headroom | CONTEXT-CACHE |

## Transition and residual risk

Keep the approved installation unchanged. Before an authorized change, stop activity and take a consistent snapshot of the launcher, quickstart, settings, catalogue, storage, epochs, proofs and logs. A pending legacy transfer needs the matching trusted launcher and owner verification. Never delete its journal or force a downgrade. Restore only a coherent snapshot. Local proofs assume trusted catalogue ownership. Simultaneous changes to proof and journal, races between file checks, power loss and physical volume independence need separate controls. PE metadata and synthetic logs cannot prove effective native behavior. See the [storage specification](../specs/ARCHITECTURE-STORAGE.md).
