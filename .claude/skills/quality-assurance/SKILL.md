---
name: quality-assurance
description: "Perform independent, deterministic acceptance and regression testing, negative testing and review without silently relaxing requirements."
---

# Independent quality assurance

- Use the task's explicit acceptance criteria and checked-in tests. Record baseline and candidate identity, environment, exact command, exit status, test count, failures and skipped tests.
- Existing tests, fixtures, hashes and expected results are authoritative; never weaken or update them to accommodate a defect. Add focused tests for new requirements without changing existing expectations unless separately approved.
- Exercise success, invalid input, boundary values, offline/missing dependencies, permission errors, partial failure and concurrency/recovery where applicable. Use disposable fixtures rather than production data.
- Prefer externally observable assertions and independent validation, not a model's self-assessment. Review source diffs, actual outputs, and cleanup. Verify that plan/check modes do not make unexpected writes, launch processes or access the network.
- Distinguish unit, integration, performance, native platform and manual acceptance. Never call an unrun test passed. A Linux PowerShell test is not Windows PowerShell 5.1 acceptance.
- Report blocking findings with reproduction and expected vs. actual result. Declare a release ready only after its documented gates pass; otherwise identify it as a candidate.
