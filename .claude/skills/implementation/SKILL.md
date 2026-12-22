---
name: implementation
description: "Implement an approved, scoped change in an existing project with baseline evidence, minimal diffs and independent regression checks."
---

# Implementation workflow

- Read AGENTS.md and the assigned task completely. Inspect git status if Git is available; preserve unrelated and uncommitted changes. Work only in the authorized checkout.
- Identify the actual accepted baseline, reproduce the relevant behavior and identify affected contracts. Outline a small plan, then implement the requested scope without unnecessary interaction.
- Make the smallest cohesive code change that meets the acceptance criteria. Reuse reviewed utilities. Keep public behavior backwards compatible unless a migration is expressly approved.
- Treat tests and golden inputs as independent evidence. Do not weaken, rewrite or remove them to make an implementation pass. Add focused regression cases for new requirements in the approved test scope.
- Validate error paths, negative inputs and interrupted operations. Use synthetic data, temporary directories and test doubles for destructive effects. Do not alter live data, installed executables or user configuration.
- Run targeted tests followed by the full documented suite. Inspect the final diff and remove accidental generated files from the change set (do not delete pre-existing files).
- Report changes, choices, commands and exit codes, test counts, unresolved failures and next steps. Never publish, push, install or deploy without explicit instruction.
