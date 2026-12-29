# Current handoff state

[Deutsch](STATE.de.md)

LAIS 1.1.0 · Owner approval on 2026-12-30 for limited operation. The [release decision](../../RELEASENOTES.md) and [acceptance status](../TESTSTATUS.md) govern. N3 accepted with deviations. N2, F1a, E12, K8 and N5 remain BLOCKED. Deployment and lab teardown are separate operations.

## K10 · 2026-12-29

Both B66F52D30A64 and F097FED22F52 received independent NO-GO decisions. [K2](../guides/K2.md) also received a NO-GO for SC5, S8 and C2. [K3](../guides/K3.md) failed C2. [K6](../guides/K6.md) received a NO-GO for 16 false approvals under C2. [K7](../guides/K7.md) received a NO-GO for 18 C2 checks. [K8](../guides/K8.md) separates historical text checks from identity-based approval under the owner decision. Independent review accepted K8 for native checks on the existing installation. [K9](../guides/K9.md) adds the verified b13642 package and passed cold review for native testing. R2 reproduced the Bun version mismatch. [K10](../guides/K10.md) corrects the OpenCode check.

Baseline: LAIS 1.0.1, feature-frozen. Single Windows CMD/PowerShell 5.1
launcher. The root starter is the accepted source artifact.

- Native RC4 selftest, local inference and opening the browser chat:
  accepted evidence in [TESTSTATUS.md](../TESTSTATUS.md).
- 1.0.1 embedded PowerShell parser and offline selftest: passed
  in the development environment; native final installation check remains.
- Historical working notes and raw logs may exist in local-only
  `docs/history/`; never add, commit, upload or include them in a release.
- The owner authorized all five 1.1 tasks on `docs/lais-1.1-execution-capabilities` at `180dde1`. See the [candidate guide](../guides/CANDIDATE.md) and [test status](../TESTSTATUS.md).
- Maintain EN and DE documentation together. Screenshots may be added separately.

Read the [release checklist](../guides/RELEASE-CHECKLIST.md) before packaging.
