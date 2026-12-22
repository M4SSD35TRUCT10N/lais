---
name: documentation
description: "Write precise technical documentation, normative requirements, migration instructions, evidence and user-facing CLI examples."
---

# Technical documentation

- Base statements on current source, verified behavior and the newest accepted design. Distinguish implemented, planned, measured and unverified.
- Use MUST / MUST NOT (MUSS / DARF NICHT) for binding requirements, SHOULD for defaults with justified exceptions, MAY for optional behavior. Resolve contradictions explicitly.
- Keep examples runnable for the documented OS/shell and version. Mark placeholders; separate read-only plans from operations that write data. Describe side effects, prerequisites, failure behavior and recovery.
- Update the README, quickstart, CLI help and changelog when user-visible behavior changes. Preserve historical test evidence and version identity; do not backdate results.
- State units precisely (GB versus GiB, UTC timestamps, seconds). Do not promise performance, compatibility or security from estimates or one hardware setup.
- Summarize decisions and limitations concisely. Avoid private paths, secrets and machine-specific assumptions in public defaults; use separate example configurations.
