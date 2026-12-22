# LAIS — Security

[Deutsch](SECURITY.de.md)

## Trust boundaries

- LAIS binds the inference endpoint to loopback by default. In the tested
  setup no API key is configured and CORS permits all origins. Loopback is
  not authentication. Do not expose the port; stop the server when unused.
- Local inference is not OS-level network isolation. LAIS is not an OS
  sandbox. Optional agents can read/change files, run commands, and use
  external providers or tools subject to their own configuration.
- Review effective agent settings and permissions. Use disposable project
  copies; unattended agent operation is outside the accepted 1.0 workflow.
- Treat generated output as untrusted. Do not execute it merely because
  it came from a local model. Verify important claims independently.
- Local chat history and logs can contain sensitive data. Review before
  sharing. Never commit credentials, runtime settings or raw logs.
- The entire `docs/history/` subtree is private local data, including
  historical Markdown files. Do not upload it, force-add it, or include it
  in any public archive. Back it up separately under the owner's control.

## Tool and model integrity

Downloads require explicit confirmation; available release SHA-256 data
is used for verification. A matching hash proves equality to the expected
bytes, not the trustworthiness of a release or model source. Third-party
licenses and provenance remain separate from LAIS's ISC license.

Bundle manifest checks, identified storage roots and exclusive transaction
locks constrain managed operations, but cannot control unrelated programs.
Reclaim requires explicit authorization and verified independent copies;
Cold is not an inference source or a reclaim target. If recovery is
needed, use the documented command, not manual lock/journal deletion.

Read the [storage specification](specs/ARCHITECTURE-STORAGE.md) before
performing maintenance. If an issue risks data loss or unexpected network
access, stop the operation and report reproducible details privately to
the project maintainer, without sensitive model prompts or credentials.
