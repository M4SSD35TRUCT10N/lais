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
