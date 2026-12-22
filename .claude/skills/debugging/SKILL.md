---
name: debugging
description: "Reproduce and isolate failures, distinguish evidence from hypotheses, and fix root causes without changing existing tests."
---

# Evidence-driven debugging

- Capture the original command, environment, exact error, exit code and reproducibility. Use the smallest safe fixture; do not expose credentials or private content.
- Establish a known-good comparison when available. Change one variable at a time; differentiate configuration, dependency, data, timing, concurrency and code faults.
- Form a falsifiable hypothesis, inspect the relevant code/log path, and prove the cause with a controlled reproduction. Do not treat correlation, resource usage alone or an inferred model response as proof.
- Fix the root cause at the responsible layer rather than suppressing diagnostic output or adding broad retries. Preserve public behavior and authoritative test fixtures.
- Re-run the exact original failing case, nearby negative cases and the full regression suite. Record before/after command, observation and exit status; distinguish measured values from estimates.
- If reproduction requires real external systems, privileged actions or sensitive data, stop and request a controlled fixture instead. Do not invent evidence.
