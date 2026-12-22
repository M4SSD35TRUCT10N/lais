# LAIS – Agenten- und Funktionsmatrix

[English](AGENT-MATRIX.md)

**Stand:** 19.12.2026 · **Bezug:** OpenCode 2.x, Apogee v0.41.0, Crush v1.1.0. Dokumentationsvergleich, keine identischen Praxismessungen. Neue Funktionen können von der tatsächlich installierten Version abweichen. „Nicht belegt“ bedeutet nicht, dass die Funktion unmöglich ist.

## Architektur, Distribution und Lifecycle

| Merkmal | OpenCode 2.x | Apogee | Crush |
|---|---|---|---|
| Hauptsprache | TypeScript, Bun | Go | Go |
| Lizenz | MIT | MIT | FSL-1.1-MIT, Einschränkung bis zum späteren MIT-Grant |
| Windows x64 | ZIP / EXE | ZIP / EXE | ZIP / EXE |
| Separate Python-/Node-/npm-Runtime | Nein für CLI | Nein für CLI | Nein für CLI |
| TUI im Terminal | Ja; auch mini | Ja | Ja |
| Standardprozess | Gemeinsamer Hintergrundserver | Interaktiv im Vordergrund; daemon optional | Lokaler Prozess |
| Prozessmodus in LAIS | `--standalone` | direkter lokaler Endpoint | `CRUSH_CLIENT_SERVER=0` |
| Zentraler Hintergrundserver | Ja, standardmäßig | Optionaler Scheduler/Daemon | Optionaler Client/Server-Modus |
| Unbeaufsichtigter Start | `run` | `headless` | `run` |
| Service-Steuerung | `service stop`, disable, standalone | Daemon bewusst gesondert starten | Lokalmodus, optionaler Server mit Idle-Timeout |
| Native Windows-Abnahme der Alternativen | Bestehende OpenCode-Erfahrung, 0.5 offen | Offen | Offen |

## Coding, Werkzeuge und Konfiguration

| Merkmal | OpenCode 2.x | Apogee | Crush |
|---|---|---|---|
| Lokale OpenAI-kompatible API | Ja | Ja, CLI-Endpoint | Ja, Provider-Konfiguration |
| llama.cpp | Ja | Primäre Zielgruppe | Ja, auch native Provider-Erkennung |
| Modellumschaltung | Ja | Ja | Ja |
| Hilfsmodell | Modell-/Agentkonfig | Eigener Subagent-Server möglich | large/small Slots |
| Tool Calling | Ja | Ja; auch Text-Tool-Profile | Ja |
| Lesen/Schreiben/Bearbeiten | Ja | Ja | Ja |
| Dateisuche/Grep | Ja | Ja | Ja |
| Shell, Build und Tests | Ja | Ja | Ja |
| Git | Shell/Tools und Agentenworkflow | Integrierte Git-Werkzeuge und UI | Shell/Agentenworkflow |
| LSP-Integration | In V2 ausdrücklich nicht nativ | Diagnose/Test-Werkzeuge; generische LSP-Integration nicht belegt | Ja; LSP-Setup und Kontext |
| Planmodus | Ja | Ja | Ja |
| Feingranulare Freigaben | Regelbasierte Aktionen/Ressourcen | Einzelaktionen, mehrere Autonomiestufen | Tool-Freigaben, Plan/Coding-Modus |
| OS-Sandbox | Keine Zusicherung durch LAIS | Windows Restricted Token in Auto, dokumentierte Grenzen | Keine OS-Sandbox-Garantie belegt |
| Subagenten | Ja; konfigurierbar | Ja; parallele Requests mit Budgets | Explorer/Subagents berichtet; frei konfigurierbare Parität nicht belegt |
| Kontextkompaktierung | Ja | Ja | Sitzungs-/Kontextverwaltung; Details separat prüfen |
| Tool-Fehler-Recovery für lokale Modelle | Allgemeine Agentenlogik | Explizit entwickeltes Recovery-/Guard-System | Allgemeine Agentenlogik |
| Undo/Redo | Sitzungs-/Revert-Funktionen; Versionsdetails prüfen | Workspace-Snapshots inkl. dokumentierter Grenzen | Gleichwertiger Snapshot-Undo nicht belegt |
| Sessions/Verlauf | Ja | Ja | Ja |
| MCP | Ja | stdio, SSE, Streamable HTTP | stdio, SSE, HTTP |
| Hooks/Plugins | Ja, versionsabhängig | Reactions und Workflows | Hooks und Plugins, eingebettete Bash-Konfiguration |

## Skills, Automatisierung und Recherche

| Merkmal | OpenCode 2.x | Apogee | Crush |
|---|---|---|---|
| SKILL.md (name/description + Markdown) | Ja | Ja | Ja |
| AGENTS.md | Ja | Ja | Ja |
| Projektspezifische Skills | .opencode/skills, Kompatibilität | .apogee/skills, skills/ und Kompatibilität | .crush/skills, Kompatibilität |
| Gemeinsamer projektbezogener Suchpfad | .claude/skills | .claude/skills | .claude/skills |
| Globales Skill-Verzeichnis | ~/.config/opencode/skills | ~/.apogee/skills | ~/.config/crush/skills, Windows u.a. LOCALAPPDATA |
| Automatische Auswahl | Bedarfsabhängiges Skill-Tool | Skills im Menü, Vorschläge; automatische Aktivierung separat prüfen | Bedarfsabhängig, konfigurierbar |
| Explizite Wahl | Skill-Auftrag/Tool | /name | Command Palette bei user-invocable |
| Headless | opencode run | apogee headless (JSON, Exitcodes, Zeit-/Turnbudgets) | crush run |
| API für Agenten-Orchestrierung | Shared Server API | Go Engine, headless | Optionaler HTTP-Server, Named Pipe |
| Websuche | Suchprovider, ggf. Konto/API-Key | Eingebaut, standardmäßig DuckDuckGo laut Dokumentation | Über MCP/Tools; eigenständige Suchengine nicht belegt |
| URL-Inhalte lesen | Webfetch | Webfetch/HTTP | Über Tools/MCP; konkrete Version prüfen |
| Allgemeine Recherche | Möglich, LAIS-Coding-Vorlage blockiert Web | Besonders interessant im Planmodus mit geprüften Web-Regeln | Möglich mit gezielten Tools |
| Standardmäßige Netzaktivität | Update/Provider/Tools konfigurierbar | Updatecheck und Git-fetch abschaltbar | Providerkatalog/Metriken abschaltbar |
| Sichere Offline-Garantie | Nur durch Betriebssystem-Netzsperre | Nur durch Betriebssystem-Netzsperre | Nur durch Betriebssystem-Netzsperre |
| LAIS-Benchmark | Bewährter C89-Probeablauf | Gleicher Prüfpfad, Windows offen | Gleicher Prüfpfad, Windows offen |

Bewertung ohne erfundene Leistungswerte: Apogee zuerst auf kleinen lokalen Modellen testen, OpenCode als Vergleichsbasis behalten, Crush besonders wegen LSP/Go prüfen. FSL ist keine reine MIT-Lizenz für aktuelle Crush-Releases; Lizenzdetails vor kommerzieller Integration/Re-Distribution prüfen. LAIS bündelt keine Drittanbieter-Binaries und bleibt ISC-lizenziert.

## Allgemeiner Assistent und Recherche

| Kandidat | Nutzen | Grenzen |
|---|---|---|
| Llama Chat (eingebettete llama.cpp Web-UI) | Bereits vorhanden; Browser; kein separater Modellserver, keine zusätzliche Runtime; dokumentierte MCP-Erweiterung | In dieser Version kein eingerichteter Websuchdienst und kein bewiesener Quellenworkflow; Browserdaten/Netzgrenzen gesondert prüfen |
| Apogee | Terminal-Recherche, Such- und URL-Werkzeuge, Planmodus | Kein eigenständiges allgemeines Browser-Frontend; Git-/MCP-/Web-Konfiguration vorher prüfen |
| Jan Desktop | Eigenständige desktoptaugliche Chat-Anwendung, externer llama.cpp-Provider und MCP | Zusätzliche Installation; einige MCP-Beispiele benötigen Python/Node. Keine zweite Inferenzengine für LAIS aktivieren. |
| OpenCode/Crush | Recherche durch spezialisierte Tools möglich | Coding-Kontext, mehr Tool-Overhead; keine gleichwertige allgemeine Chat-Oberfläche |

V0.5.0-RC: `lais chat` öffnet nur die bereits eingebettete UI unter http://127.0.0.1:8080/. Keine zusätzliche Installation, kein zweites Modell, keine aktivierte Web-Recherche. Nächster Schritt: getrennte Research-Policy und ein optionaler, bewusst freigegebener Such-/Fetch-MCP-Dienst mit Quellen-URLs, Zeitstempeln und nachvollziehbaren Zitaten. Keine Shell- oder Schreibwerkzeuge in einem reinen Recherchemodus. Drittinhalte sind untrusted data; keine daraus abgeleiteten Befehle ausführen. Kein Versprechen eines offline aktuellen Webs: lokale Inferenz und kontrollierter Internetabruf sind getrennte Funktionen.

## Benchmark-Entscheidungsmatrix (noch zu messen)

Gleicher Modellbuild, Sampling, Cacheklasse, Kontext, GPU-Profil, Prüfdaten und fixer Prompt. Pro Kombination frische Projektkopie und mehrere Wiederholungen. TTCS vom Agentenstart bis zur unabhängigen 15/15-Abnahme, Agentenexit, unveränderte Tests und Referenzen; zusätzlich Startzeit, RAM vor/nach, Prompt-/Ausgabetokens, Toolfehler, Skills-Aufruf, Restprozesse, manuelle Eingriffe und Netzaktivität. Bei einem Fehler keine Zeit als erfolgreichen TTCS-Wert ausgeben. Nutzung der Skills muss durch einen expliziten Prüffall belegt werden; bloße Existenz von SKILL.md genügt nicht. Bei den aktuellen Logs ist der eingegebene Prompt nur angegeben, nicht ausgelesen/verifiziert; keine Behauptung vollständiger Vergleichbarkeit.

## Primärquellen

- OpenCode: https://opencode.ai/docs/cli/ ; https://opencode.ai/docs/skills/ ; https://opencode.ai/docs/agents/ ; https://opencode.ai/docs/permissions/ ; https://opencode.ai/docs/websearch/ ; https://opencode.ai/docs/migrate-v1/ ; https://opencode.ai/docs/compaction/ ; https://github.com/anomalyco/opencode/blob/dev/LICENSE
- Apogee: https://github.com/airiclenz/apogee ; https://github.com/airiclenz/apogee/blob/main/docs/manual/configuration.md ; https://github.com/airiclenz/apogee/blob/main/docs/manual/probe.md ; https://github.com/airiclenz/apogee/releases/tag/v0.41.0
- Crush: https://crush.charm.land/ ; https://crush.charm.land/integrations/skills/ ; https://crush.charm.land/integrations/lsps/ ; https://crush.charm.land/providers/local/ ; https://crush.charm.land/providers/reference/ ; https://crush.charm.land/server/index/ ; https://crush.charm.land/configuration/permissions/ ; https://crush.charm.land/reference/environment-variables/ ; https://crush.charm.land/advanced/global-context/ ; https://github.com/charmbracelet/crush/issues/3272 ; https://github.com/charmbracelet/crush/blob/main/LICENSE.md
- Llama Chat: https://github.com/ggml-org/llama.cpp/blob/master/ui/apps/chat/README.md
- Jan: https://github.com/janhq/jan ; https://github.com/janhq/jan/blob/main/docs/src/pages/docs/desktop/install/windows.mdx ; https://github.com/janhq/jan/blob/main/docs/src/pages/docs/desktop/mcp.mdx
