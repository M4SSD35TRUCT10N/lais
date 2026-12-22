# ADR 0002 — Model identity, volume markers and recoverable storage

[Deutsch](0002-storage-markers-and-recovery.de.md)

Status: accepted / retrospective record of the 1.0.0 implementation.

## Decision

Use stable catalogue IDs and aliases, full bundle manifests and explicit
storage policies. Bind Warm through a marker on a distinct local volume;
bind Cold through explicit adoption. Keep Cold offline for interactive
plans and starts. Protect persistent/fixed/manual policies against
adaptive reclaim. Require independently verified backups before
destructive reclaim.

## Consequences

Drive letters may change. Storage claims depend on current evidence,
not just matching filenames or old hashes. Transfers leave sources intact,
use staged publication and journals, and recover explicitly. The initial
fixed 50 GB / three-file limit is not the implemented architecture.
Capacity, reserve, observed use and residence are distinct parameters.

The detailed contract and limitations are in the
[storage specification](../specs/ARCHITECTURE-STORAGE.md).
