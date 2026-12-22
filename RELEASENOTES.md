# LAIS 1.0.1 — Documentation fix

[Deutsch](RELEASENOTES.de.md)

22 December 2026 · Windows 11 x64 · ISC license

This maintenance release establishes separate, consistent English and German
documentation, including the complete user manual in Markdown and PDF.
English is the default repository documentation language. German companions
use `.de.md`; the installed quickstart contains clearly separated English
and German sections.

The launcher differs from 1.0.0 only in its three version identifiers.
CLI commands, actual German console output, tests, configuration schemas,
storage safety rules, model and agent behavior remain unchanged. No new
runtime or dependencies. The release includes no third-party binaries,
models, private configuration, raw logs or private development history.

## Highlights inherited from 1.0.0

- Central tools directory with confirmed, SHA-256-checked downloads and
  updates, compact progress, GPU profiles, explicit model and context
  options, applicable MTP support, local API and browser chat.
- Optional OpenCode, Apogee and Crush adapters.
- Stable model IDs, user-defined aliases and full bundle hashes.
- Hot/Warm/Cold storage, marker-based Warm resolution, adaptive and
  explicit copy/protection policies, controlled recovery and opt-in reclaim.
- Diagnostics and fully offline regression tests with numbered synthetic scenarios.

## Upgrade from 1.0.0 (or RC4)

Stop active servers, agents and maintenance. Verify the ZIP SHA-256,
extract into a separate folder, run `lais.cmd selftest`, then
`lais.cmd setup "<existing tools directory>"`. Confirm replacement and keep
the launcher/quickstart backup. Check `lais doctor` for 1.0.1 and
`lais selftest` for exit 0. No tool reinstallation or model migration.
Rollback: stop operations and restore the previous starter and quickstart.
Do not manually modify storage markers or transaction files.

## Evidence and scope

Native RC4 acceptance and production archive checks are documented in
[test status](docs/TESTSTATUS.md). The independent 1.0.1 development
check is recorded there separately; it is not native Windows acceptance.
The feature set remains frozen. Original screenshots will follow separately.
See [documentation](docs/README.md) and [changelog](CHANGELOG.md).
