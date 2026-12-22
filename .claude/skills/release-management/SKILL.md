---
name: release-management
description: "Prepare versioned reproducible release candidates, check test gates, artifact integrity, licensing, rollback and publication controls."
---

# Release discipline

- Confirm approved scope and target version, and inspect current source/version identifiers. Never promote a prototype or candidate solely to meet a date.
- Verify required build, unit, integration and native acceptance gates; record exact commands, environments and evidence. Keep historical passes separate from candidate results.
- Align version in executable/launcher, help, README, changelog, test report and archive names. Review licenses and external dependency terms. Do not bundle third-party binaries, models, secrets, logs or personal settings without authorization.
- Package only the approved source and required docs/fixtures. Verify archive entries, extraction, expected file hashes and SHA-256 of the final archive. Retain the previous verified release and describe migration/rollback.
- Identify remaining native tests and risks. Publish a candidate when required gates are pending, not a stable version. No remote pushes, repository publication, social posts, install or deployment without separate explicit approval.
- Produce a compact handoff: version, artifact/hash, tests, compatibility, changes, known limitations and next validation command.
