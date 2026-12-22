# ADR 0001 — Single launcher and explicit actions

[Deutsch](0001-single-launcher-and-explicit-actions.de.md)

Status: accepted / retrospective record of the 1.0.0 implementation.

## Decision

Keep a single CMD entry point with embedded Windows PowerShell 5.1 and
.NET. Use separately obtained native tools; avoid mandatory additional
runtime installation. Present plans and require confirmation where
defined by the command contract. Keep inference local by default.

## Consequences

The launcher and quickstart remain at the repository root and can be
copied together during setup. A Windows terminal runs inference in its own
foreground session; the browser is a distinct client. Agent functions
remain externally owned. Additional UI, runtime or background services
require separate architectural approval.

Evidence: [architecture](../ARCHITECTURE.md), [test status](../TESTSTATUS.md).
