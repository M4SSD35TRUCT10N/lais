# LAIS — Coding and quality rules

[Deutsch](CODING.de.md)

The normative repository rules are [AGENTS.md](../AGENTS.md).
The current implementation is a single Windows CMD file with embedded
PowerShell compatible with Windows PowerShell 5.1 and .NET.

- Preserve CRLF in `lais.cmd`; maintain existing quoting and argument
  dispatch. Use documented CLI syntax and test real dispatch, not just
  helper functions.
- Keep stable model identity, file roles, runtime profile and storage
  policy independent. Treat external/model input as untrusted data,
  never as shell expressions.
- Keep plan paths non-mutating and offline with no NAS access.
- Preserve confirmation, validation, transaction, lock and recovery
  invariants. Reject unsafe paths, unknown state and conflicting inputs.
- Progress must not alter success-stream values or proof of integrity.
  Report phase, measurable progress, and explicit success/failure.
- No new runtime or dependency installation, production data changes,
  or test weakening. Use disposable synthetic fixtures and negative tests.
- Run the full offline selftest from the checkout. Separate actual native
  evidence from simulated or development-host tests. Keep help, maintained
  docs and acceptance reports aligned with the implementation.

[Build and test](guides/BUILDING.md) · [Security](SECURITY.md).
