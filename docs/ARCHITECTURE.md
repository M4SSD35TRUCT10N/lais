# LAIS — Architecture

[Deutsch](ARCHITECTURE.de.md)

**Scope:** implemented version 1.0.x, Windows 11 x64.

LAIS is deterministic orchestration, not the inference engine or the
coding agent. The root file `lais.cmd` contains a CMD bootstrap and an
embedded Windows PowerShell 5.1 implementation. No service is required
by LAIS itself.

```text
User / CMD / PowerShell
        |
     lais.cmd -- commands / menu
        |-- profile, device and model selection
        |-- tool setup, updates and diagnostics
        |-- catalogue, storage policy and transactions
        |-- external agent launch adapters
        |
        +-- llama-server (Vulkan) -- local HTTP API / browser chat
                    |
                GPU / RAM (runtime placement)
```

## Boundaries

| Component | Responsibility |
|---|---|
| CMD bootstrap | Windows-compatible invocation of embedded PowerShell |
| CLI and menu | Parse input, present plans and confirmations, route actions |
| Backend adapter | Construct explicit flags and launch the selected llama.cpp executable |
| Agent adapters | Start optional, separately installed clients using the local endpoint |
| Catalogue | Typed metadata, stable model IDs, aliases, bundle roles, length and hashes |
| Storage | Resolve local roots, archive on request, verify and recover transfers |
| Diagnostics | Distinguish intended parameters from evidence observed in native logs / local API |

The tool root holds installed binaries, models, catalogue, storage
configuration and logs. These are mutable runtime data, not repository
contents. The repository consists of source and documentation; setup copies
only the launcher and quickstart. The user manages the tools path.

## Storage and lifecycle

Runtime placement in GPU/host memory is distinct from Hot, Warm and Cold
file storage. Hot is local, Warm is a marker-identified separate local
volume, and Cold is an explicitly adopted NAS archive, never a direct
inference source. The [storage specification](specs/ARCHITECTURE-STORAGE.md)
defines policies, verification, locks, recovery and migration semantics.

No background storage daemon or automatic destructive eviction during
startup. Maintenance is explicit. No GPU fallback or automatic restart
by LAIS. See [security](SECURITY.md) for boundaries not enforced by the
launcher and [test status](TESTSTATUS.md) for observed behavior.
