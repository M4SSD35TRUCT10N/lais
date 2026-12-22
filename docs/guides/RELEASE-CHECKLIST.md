# Release checklist

[Deutsch](RELEASE-CHECKLIST.de.md)

## Source and artifacts

- [ ] Verify approved version and scope; no unrelated changes.
- [ ] Compare launcher and test expectations with the accepted baseline.
- [ ] Confirm CRLF, ISC license and documented third-party boundaries.
- [ ] Run full offline selftest on the intended native Windows host.
- [ ] Check help, doctor version, native local inference and browser chat
      when required by the release scope. Record evidence without secrets.
- [ ] Review docs/TESTSTATUS.md and distinguish native evidence from simulation.
- [ ] Inspect archive allowlist; exclude production files, models, binary
      dependencies, private configuration, credentials and raw logs.
- [ ] Preserve prior accepted artifacts and private development history.
- [ ] Keep all of `docs/history/` in a separate private backup; no tracked
      paths, staged changes, uploaded data or release archive entries.
- [ ] Extract ZIP in a clean directory, verify contents and SHA-256;
      keep the archive and external checksum together.
- [ ] Review public documentation, links, license and metadata; ensure EN/DE
      completeness and parity, and inspect both PDFs.

## Native final installation check

With running server, agent and storage operations stopped, after validating
the ZIP and the extracted source:

```powershell
.\lais.cmd selftest
$LASTEXITCODE
.\lais.cmd setup "C:\KI-Tools" --plan
.\lais.cmd setup "C:\KI-Tools"
```

Use the actual existing tools root instead of the example. Confirm the
intended launcher replacement; keep the prior backup. No tool reinstall
or model migration is required for 1.0.0 -> 1.0.1. From a new terminal:

```powershell
where.exe lais
lais selftest
$LASTEXITCODE
lais doctor
```

Check version 1.0.1 and intended path. If native validation fails, do not
publish; stop activity and restore the previous starter and quickstart
from backup. See [release notes](../../RELEASENOTES.md).

## Public tree verification

From the repository root, before creating a release:

```powershell
git check-ignore -v docs/history/reports/example.md
git ls-files -- docs/history
git diff --cached --name-only -- docs/history
```

The first command must identify the ignore rule; the last two must print
nothing. Ignore rules alone cannot remove files already tracked, or
prevent force-add. If either list is nonempty, stop and resolve the index
and any earlier history before publication.

Export a reviewed commit with `git archive` (which also honors the
`export-ignore` attributes), or use an explicit reviewed public-file
allowlist. Independently inspect the resulting ZIP: no entry may begin
with `docs/history/` or name that directory. Never zip the complete
working tree as a public release. The equivalent Fossil exclusion is in
`.fossil-settings/ignore-glob`; verify the actual tracked file list and
archive contents when using Fossil.

## Publication

Explicit owner approval, then versioned source and matching checksum;
publish only the reviewed public tree. Never upload the private development
archive. This checklist does not authorize publication or deployment.
