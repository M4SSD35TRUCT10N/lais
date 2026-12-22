---
name: architecture
description: "Translate requirements into stable interfaces, invariants, state machines, decision records and explicit compatibility constraints."
---

# Architecture discipline

1. Read the current project rules, relevant implementation and tests. Identify authoritative requirements versus old proposals, examples and assumptions.
2. Define scope, invariants, ownership, failure states, input/output contracts and backwards compatibility. Separate policy from mechanism and UI from business logic; keep deterministic code authoritative.
3. Prefer incremental changes and explicit, typed, versioned data contracts. Do not merge unrelated redesigns into one task. Maintain a migration path and reject unknown or malformed configuration instead of silently reinterpreting it.
4. For filesystem/process operations, consider identity, concurrency, interruption, offline/degraded mode, space and permission failures. Make irreversible actions explicit and independently verifiable.
5. Present unresolved choices with a recommendation and consequences. Do not silently change approved architecture or constraints.
6. Establish acceptance criteria before implementation. If specs contradict each other, surface the conflict and use the newer explicit project decision only when its precedence is clear.
7. Document the minimal stable interface, why the decision was made, and limitations that remain. Do not claim features that are only planned.
