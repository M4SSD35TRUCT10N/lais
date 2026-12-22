# LAIS — Agent and feature matrix

[Deutsch](AGENT-MATRIX.de.md)

**Date:** 19 December 2026 · **Scope:** OpenCode 2.x, Apogee v0.41.0,
Crush v1.1.0. Documentation comparison, not identical practical measurements.
New features may differ from installed versions. “Not established” does not
mean impossible. Historical evaluation retained; see current test status.

## Architecture, distribution and lifecycle

| Feature | OpenCode 2.x | Apogee | Crush |
|---|---|---|---|
| Main language | TypeScript, Bun | Go | Go |
| License | MIT | MIT | FSL-1.1-MIT, restrictions until later MIT grant |
| Windows x64 | ZIP / EXE | ZIP / EXE | ZIP / EXE |
| Separate Python/Node/npm runtime | No for CLI | No for CLI | No for CLI |
| Terminal UI | Yes, also mini | Yes | Yes |
| Default process | Shared background server | Foreground interactive; daemon optional | Local process |
| LAIS mode | `--standalone` | Direct local endpoint | `CRUSH_CLIENT_SERVER=0` |
| Central background server | Yes by default | Optional scheduler/daemon | Optional client/server mode |
| Unattended launch | `run` | `headless` | `run` |
| Service control | `service stop`, disable, standalone | Start daemon separately | Local mode, optional server with idle timeout |
| Native Windows acceptance of alternatives | Existing OpenCode experience, 0.5 pending | Pending | Pending |

## Coding, tools and configuration

| Feature | OpenCode 2.x | Apogee | Crush |
|---|---|---|---|
| Local OpenAI-compatible API | Yes | Yes, CLI endpoint | Yes, provider config |
| llama.cpp | Yes | Primary target | Yes, native provider detection too |
| Model switching | Yes | Yes | Yes |
| Auxiliary model | Model/agent config | Separate subagent server possible | Large/small slots |
| Tool calling | Yes | Yes, text-tool profiles too | Yes |
| Read/write/edit | Yes | Yes | Yes |
| File search/grep | Yes | Yes | Yes |
| Shell, build, tests | Yes | Yes | Yes |
| Git | Shell/tools, agent workflow | Integrated Git tools and UI | Shell/agent workflow |
| LSP integration | Explicitly not native in V2 | Diagnostic/test tools, generic LSP not established | Yes, LSP setup/context |
| Plan mode | Yes | Yes | Yes |
| Granular approvals | Rule-based actions/resources | Individual actions, autonomy levels | Tool approvals, plan/coding |
| OS sandbox | Not guaranteed by LAIS | Windows restricted token in auto with documented limits | OS sandbox guarantee not established |
| Subagents | Yes, configurable | Yes, parallel requests with budgets | Explorer/subagents reported; configurable parity not established |
| Context compaction | Yes | Yes | Session/context management; check details |
| Tool error recovery for local models | General agent logic | Explicit recovery/guard system | General agent logic |
| Undo/redo | Session/revert functions; check version | Workspace snapshots with documented limits | Equivalent snapshot undo not established |
| Sessions/history | Yes | Yes | Yes |
| MCP | Yes | stdio, SSE, Streamable HTTP | stdio, SSE, HTTP |
| Hooks/plugins | Yes, version-dependent | Reactions and workflows | Hooks/plugins, embedded Bash config |

## Skills, automation and research

| Feature | OpenCode 2.x | Apogee | Crush |
|---|---|---|---|
| SKILL.md (name/description + Markdown) | Yes | Yes | Yes |
| AGENTS.md | Yes | Yes | Yes |
| Project skills | .opencode/skills, compatibility | .apogee/skills, skills/ and compatibility | .crush/skills, compatibility |
| Shared project search path | .claude/skills | .claude/skills | .claude/skills |
| Global skill folder | ~/.config/opencode/skills | ~/.apogee/skills | ~/.config/crush/skills, Windows incl. LOCALAPPDATA |
| Automatic selection | On-demand skill tool | Menu skills, suggestions; check automatic activation | On demand, configurable |
| Explicit choice | Skill request/tool | /name | Command palette for user-invocable |
| Headless | opencode run | apogee headless (JSON, exit codes, wall-time/turn budgets) | crush run |
| Agent orchestration API | Shared server API | Go engine, headless | Optional HTTP server, named pipe |
| Web search | Search provider; account/key possible | Built-in, default DuckDuckGo per docs | MCP/tools; independent search engine not established |
| Read URLs | Webfetch | Webfetch/HTTP | Tools/MCP; check actual version |
| General research | Possible; LAIS coding template blocks web | Interesting in plan mode, verified web rules | Possible with targeted tools |
| Default network activity | Update/provider/tools configurable | Disable update check and Git fetch | Disable provider catalogue/metrics |
| Reliable offline guarantee | Only OS-level network restriction | Only OS-level network restriction | Only OS-level network restriction |
| LAIS benchmark | Established C89 probe workflow | Same check path; native Windows pending | Same check path; native Windows pending |

Assessment without invented performance figures: test Apogee on small
local models first; retain OpenCode as reference; evaluate Crush for
LSP/Go. FSL is not pure MIT for current releases at time of comparison;
check license details before commercial integration/redistribution.
LAIS does not bundle third-party binaries and remains ISC licensed.

## General assistant and research

| Candidate | Benefits | Limits |
|---|---|---|
| Llama Chat (embedded llama.cpp web UI) | Already available, browser, no separate model server/runtime; documented MCP extension | No configured search service or proven citation workflow; check browser data/network boundaries |
| Apogee | Terminal research, search and URL tools, planning mode | No separate general browser frontend; review Git/MCP/web config first |
| Jan Desktop | Desktop chat, external llama.cpp provider and MCP | Additional install; some MCP examples require Python/Node. Do not start a second inference engine for LAIS. |
| OpenCode/Crush | Research via specialized tools possible | Coding context and more tool overhead; not equivalent general chat UI |

At v0.5.0-RC, `lais chat` only opens the bundled backend UI at
http://127.0.0.1:8080/. No extra installation, second model or activated
web search. Proposed future step: separate research policy, optional
explicitly approved search/fetch MCP service with source URLs,
timestamps and traceable citations. No shell or write tools in research-only
mode. Third-party content is untrusted data; do not execute derived commands.
No promise of a current offline web: local inference and controlled Internet
retrieval are separate functions.

## Benchmark decision matrix (measurement pending)

Identical model build, sampling, cache class, context, GPU profile, test
data and fixed prompt. Fresh project copy and multiple repetitions per
combination. TTCS from agent start to independent 15/15 acceptance, agent
exit, unchanged tests/references, plus start time, RAM before/after,
prompt/output tokens, tool errors, skill invocation, residual processes,
manual interventions and network activity. Do not report failed runs as
successful TTCS. Explicitly test skill use; SKILL.md existence alone is not
evidence. The logs then available describe the prompt but do not extract
or verify it; do not claim full comparability.

## Primary sources

- OpenCode: https://opencode.ai/docs/cli/ ; https://opencode.ai/docs/skills/ ; https://opencode.ai/docs/agents/ ; https://opencode.ai/docs/permissions/ ; https://opencode.ai/docs/websearch/ ; https://opencode.ai/docs/migrate-v1/ ; https://opencode.ai/docs/compaction/ ; https://github.com/anomalyco/opencode/blob/dev/LICENSE
- Apogee: https://github.com/airiclenz/apogee ; https://github.com/airiclenz/apogee/blob/main/docs/manual/configuration.md ; https://github.com/airiclenz/apogee/blob/main/docs/manual/probe.md ; https://github.com/airiclenz/apogee/releases/tag/v0.41.0
- Crush: https://crush.charm.land/ ; https://crush.charm.land/integrations/skills/ ; https://crush.charm.land/integrations/lsps/ ; https://crush.charm.land/providers/local/ ; https://crush.charm.land/providers/reference/ ; https://crush.charm.land/server/index/ ; https://crush.charm.land/configuration/permissions/ ; https://crush.charm.land/reference/environment-variables/ ; https://crush.charm.land/advanced/global-context/ ; https://github.com/charmbracelet/crush/issues/3272 ; https://github.com/charmbracelet/crush/blob/main/LICENSE.md
- Llama Chat: https://github.com/ggml-org/llama.cpp/blob/master/ui/apps/chat/README.md
- Jan: https://github.com/janhq/jan ; https://github.com/janhq/jan/blob/main/docs/src/pages/docs/desktop/install/windows.mdx ; https://github.com/janhq/jan/blob/main/docs/src/pages/docs/desktop/mcp.mdx
