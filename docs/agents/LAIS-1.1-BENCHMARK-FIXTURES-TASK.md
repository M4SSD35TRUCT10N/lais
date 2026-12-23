# LAIS 1.1.0 — Configurable coding benchmark fixtures

[Deutsch](LAIS-1.1-BENCHMARK-FIXTURES-TASK.de.md)

## Identity and authorization

- Task ID: LAIS-1.1-BENCHMARK-FIXTURES.
- Repository: `M4SSD35TRUCT10N/lais`; baseline: feature-frozen LAIS 1.0.1. Confirm the exact approved checkout before implementation.
- Target: 1.1.0, alongside the independently queued storage lifecycle task. This document queues a requirement; it does not authorize implementation, installation, a version bump or release.
- Read [repository rules](../../AGENTS.md), [handoff state](STATE.md), [coding rules](../CODING.md), [security](../SECURITY.md) and relevant repository skills. Run the existing checkout selftest before changes.
- Scope upon assignment: coding benchmark selection/validation, its metadata and tests in `lais.cmd`, versioned fixture assets, release packaging, and corresponding paired documentation. No unrelated refactoring.

## Observed problem

During native Windows use on 23 December 2026, an otherwise intended fresh C89 benchmark copy named `probe-c89-qwen-coder` was rejected by `lais bench coding --cache warm --agent crush` before the agent ran. Inspection of `Invoke-LaisCodingBenchmark` confirms that both the reference directory and four permitted comparison directory names are hard-coded, with a fixed parent path. Adding a new model or agent combination requires editing the launcher. The reference itself is not a permitted work directory.

The rejection is a valid existing safety guard, not evidence that Crush or the model failed. Do not solve this by extending a hard-coded list, removing the guard, or running in the reference directory.

## Required behavior

1. Allow the owner to explicitly configure a local reference fixture and additional disposable benchmark work directories independently of their names, model, agent and drive. Use validated, typed, versioned local configuration managed by LAIS (not arbitrary shell strings). The implementation must document an explicit configuration/enrollment workflow and a read-only way to inspect effective settings; no implicit enrollment on directory change, wildcard, or agent-provided input. Document the exact CLI contract before implementation.
2. Keep `lais bench coding --cache cold|warm|unknown --agent opencode|apogee|crush` compatible. Resolve the current directory against the explicitly approved configuration; support new model/agent-specific work copies without launcher edits. Preserve the existing four comparison directories and reference as a compatibility default when no new configuration exists; an invalid configuration must fail closed, not silently fall back.
3. Validate canonical, absolute local paths, identities, directory/file types and all existing relevant path ancestors against reparse points, junctions and unsafe or ambiguous paths. Reject missing or inaccessible fixtures, remote/network locations, overlapping reference/work directories (including equality, nesting or aliasing), volume roots, and unapproved directories. Never create, overwrite or delete arbitrary paths or touch live projects, tools, model storage or NAS. Owner enrollment is not an OS sandbox; continue warning that agent/generated code runs with the owner's rights.
4. Preserve and strengthen reference integrity: retain the known failing C89 fixture (`range.c`, byte-identical `check.c`, task inputs) and an explicitly validated trusted baseline. Check reference and fresh work copy before agent launch, require the independent strict C89 precheck to reproduce the intended failure, preserve reference, tests and agent configuration/task inputs, and independently validate the final result against the unchanged reference. Do not loosen existing test assertions, accepted outcomes, cache classification, loopback/API checks, explicit confirmation or TTCS timing. Check identity and hashes again at relevant boundaries; reject drift instead of silently adopting new reference bytes. Do not automatically reset a used work copy.
5. Result metadata must identify the benchmark fixture/baseline and canonical reference/work directory, actual agent and version/hash, canonical model ID or verified effective model identity, quantization where evidenced, effective context and KV configuration, cache class and measured outcomes. Reuse existing reliable evidence, distinguish requested settings from observed runtime data, and label unavailable metadata unknown; never infer a verified value from a directory name. Do not store secrets or raw prompts by default.
6. Keep existing API benchmarks, agent adapters, runtime, configuration compatibility and safety contracts. Do not introduce a new runtime, dependency, network service or arbitrary-repository agent execution. No new or changed release tag/version without authorization.

7. Deliver the [owner-provided probe-c89 baseline](../../fixtures/probe-c89/README.md) with the 1.1.0 source and distributable artifacts. Preserve its three source/task files byte-for-byte, including original CRLF, and ship the reference SHA-256 manifest. Provide a documented, explicit offline preparation workflow to obtain a fresh disposable working copy from the bundled immutable reference. Verify hashes before copying or enrolling; do not overwrite existing work, auto-reset a used copy, silently regenerate the baseline, or give the reference directory to an agent. The working copy contains the original task and sources; agent-specific settings are generated locally by `lais init` with the selected context. Exclude solutions, binaries, logs, credentials and machine-specific settings. Existing users may continue using a manually prepared, explicitly approved equivalent fixture.

The separate [benchmark evidence task](LAIS-1.1-BENCHMARK-EVIDENCE-TASK.md) extends result semantics, independent change-scope checks and failure classification without weakening fixture safeguards. Coordinate the contracts before implementing either task.

## Acceptance

Use disposable small synthetic fixtures only. No live project, production storage, real model, network or GPU is needed for development.

- Reproduce the original rejection; configure a new disposable comparison directory with a name not in the old four-entry list and demonstrate the same precheck/agent/postcheck path. The current directory alone cannot authorize a run.
- Verify the source and final release archive contain the exact three fixture inputs and SHA-256 manifest. Verify byte identity after checkout/extraction, explicit preparation into a fresh location, rejection of a modified fixture and an existing destination, and independent strict C89 compilation with the intended failing baseline. No solved variant or local runtime artifacts may be packaged.
- Verify the original default directories still resolve as before and the reference itself is always rejected as a working directory.
- Test malformed/missing/conflicting configuration, unregistered directory, missing fixture, changed baseline/test/config/task input, already-passing work copy, reference/work overlap, case/path aliases, reparse points/ancestor junctions, remote roots and a declined confirmation. No agent or compiler invocation for invalid preflight inputs; no protected bytes change. Use controlled simulated agent invocation for offline regression tests.
- Test a successful independent 15/15-style acceptance and failure or interrupted agent, changed test/reference, nonzero agent exit and post-validation drift; acceptance and TTCS must never be reported for invalid results. Preserve cold/warm/unknown semantics and show metadata for both verified and unknown values.
- Run all existing and new selftests from the checkout; report exact commands, counts and exit codes. Verify PowerShell 5.1/Windows behavior separately and report any untested native cases as release blockers, not passes. Update EN/DE help and guides, review the final diff, and keep source/runtime/release changes separate from this documentation-only backlog commit.
