# LAIS — Local Artificial Intelligence Starter

[Deutsch](README.de.md)

**Limited operational release.** Recovery after an actual host restart or physical power loss under load remains unqualified (N2). [Release scope](RELEASENOTES.md) · [Operating guide](docs/guides/CANDIDATE.md) · [Test status](docs/TESTSTATUS.md)

**Windows 11 x64 · Version 1.1.0**

An independent open-source project by Enrico Lefass.
*Small tools. Predictable behavior. Local intelligence.*

LAIS is a single CMD launcher using Windows PowerShell 5.1 and .NET, with
optional separately installed llama.cpp (Vulkan), OpenCode, Apogee and Crush.
It manages model bundles, local inference and explicit storage maintenance.
No Python, Node.js, npm, extra shell installation or package manager is required.
No third-party executable or model is bundled.

## Start here

The English [user manual](docs/guides/LAIS-1.1.0-User-Manual-EN.md) and its
[PDF edition](docs/guides/LAIS-1.1.0-User-Manual-EN.pdf) explain the everyday chat
workflow, installation, model management, storage, agents and troubleshooting.
The [quickstart](lais_quickstart.md) is a compact operational reference.

After checking the release ZIP against its accompanying SHA-256 file,
extract into a temporary local directory. From PowerShell in that directory:

```powershell
.\lais.cmd selftest
.\lais.cmd setup "C:\KI-Tools" --plan
.\lais.cmd setup "C:\KI-Tools"
```

Choose a writable local tools directory. Confirm each requested change and
download. Add the directory to your user PATH yourself if desired, then open
a fresh terminal. Without PATH, use the installed launcher's full path.
Stop ongoing server, agent and storage operations before upgrading LAIS.
Existing model storage is not automatically migrated.

```powershell
lais status
lais devices
lais start dual --plan
lais start dual
```

The example dual profile targets an AMD RX 6900 XT plus NVIDIA RTX 4080 Laptop
GPU; other Vulkan devices can be selected explicitly. Models must fit the
actual device/host memory and use compatible settings. Local GGUF files take
priority; the optional Hugging Face cache is offline by default. Explicit
model downloads require confirmation. When the server is ready, use another
terminal:

```powershell
lais test
lais chat
```

To stop, close the chat and press Ctrl+C in the server terminal. Closing the
browser alone does not stop inference.

## What 1.1.0 provides

- Metadata-only rename and unregister, verified Hot to Warm copy, coding fixtures, schema 2 benchmark evidence and context checks with the qualified llama.cpp b13642 package.

- Device/profile selection, explicit model and context options, local-first
  inference, tool-call test, diagnostics, session logs and benchmarks.
- Optional agent setup, version checks and verified updates. Native CLI
  versions are authoritative, not PE metadata. The OpenCode standalone,
  Apogee foreground and Crush local-process adapters are distinct.
- Stable model IDs, user-defined aliases, complete bundle manifests with
  SHA-256 and per-file byte counts. Whisper assets can be managed as files;
  LAIS does not launch a Whisper inference server.
- Hot (local), Warm (separate local volume, identified by marker) and Cold
  (explicit NAS archive) storage. Persistent, fixed, manual and adaptive
  policies; explicit transfers and verified, opt-in reclaim with recovery.
- Compact file-level hash and transfer progress; independent offline
  regression scenarios with tiny synthetic fixtures.

Use `lais help` for current CLI syntax. See
[storage architecture](docs/specs/ARCHITECTURE-STORAGE.md) for precise policy and safety
semantics, [agent matrix](docs/guides/AGENT-MATRIX.md) for the dated comparison of optional
agents, [test status](docs/TESTSTATUS.md) for evidence and limitations, and
[changelog](CHANGELOG.md) for development history.

## Safety and scope

The inference endpoint is bound to 127.0.0.1:8080 by default. In the tested
configuration there is no API key and cross-origin requests are permitted.
Do not expose the endpoint to other hosts. Loopback is not authentication;
local and offline do not mean OS-level network isolation. Stop the server
when unused. Independently verify effective agent permissions and providers,
MCP/web settings, firewall, and generated commands. Use isolated project
copies. Unattended agent operation is not an accepted LAIS 1.0 feature.

Storage plans do not contact the NAS, transfer data or delete models.
Maintenance requires an idle server/inference environment. Archive/pull/
promote never delete the source; reclaim requires explicit confirmation,
a protected-policy check, an independent freshly verified backup and the
applicable residence/idle thresholds. Never delete locks, transaction records
or pending staging files manually to bypass recovery. No Cold inference
or Cold reclaim. No automatic eviction during server start.

The offline selftest uses small synthetic data, not the actual model library.
Real model integrity requires a separate verification. Native logs may
contain paths or prompts; review them before sharing. The optional binaries
and models have their own licensing and usage terms; check them separately.

LAIS is licensed under the [ISC License](LICENSE).

## Project documentation

[Documentation index](docs/README.md) · [Release notes](RELEASENOTES.md) ·
[Roadmap](ROADMAP.md) · [Contribution and agent rules](AGENTS.md).

The root launcher and its quickstart are intentionally kept together:
setup copies these two files. No build system is needed for version 1.1.

English is the default language for maintained repository documentation.
German companions use `.de.md`; both must stay in sync. The quickstart
contains separate English and German sections. License, original console
excerpts and machine-facing agent skills retain their original language.
Launcher messages remain German.
