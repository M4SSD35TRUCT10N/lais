# Release checklist

[Deutsch](RELEASE-CHECKLIST.de.md)

**Limited operational release.** Recovery after an actual host restart or physical power loss under load remains unqualified (N2). [1.1.0](../../RELEASENOTES.md)

## Additional 1.1 checks

- [ ] Review [K9](K9.md) against the original archive and [K8](K8.md), replay all 905 historical and 698 embedded expectations with text checks isolated, and independently test production identity, update refusal, rollback and the setup pin. Recheck editorial changes since D6 passed for K2. For unrestricted operation require N2, N3 and N4. Deployment requires N1 and a separate authorization.

- [ ] Review the [Correction report and requirement matrix](CORRECTION.md). Assess the nine open items separately. Resolve pending work from earlier launchers before switching.

- [ ] Follow the [candidate guide](CANDIDATE.md). Verify extracted `fixtures/probe-c89` against all three original SHA-256 values and the manifest. Exclude binaries, local settings, work copies and solutions.
- [ ] Review schema 2 reports, storage recovery, Windows tool shells, native backend help, actual context and memory. Repeat offline tests after any version change. Require separate owner sign-off.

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
intended launcher replacement; keep the prior backup. Check b13642 and resolve pending work before switching. From a new terminal:

```powershell
where.exe lais
lais selftest
$LASTEXITCODE
lais doctor
```

Check version 1.1.0 and intended path. If native validation fails, do not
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
