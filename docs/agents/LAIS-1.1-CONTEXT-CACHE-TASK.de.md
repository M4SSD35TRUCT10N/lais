# LAIS 1.1.0 — Kontext- und Cache-Profile

[English](LAIS-1.1-CONTEXT-CACHE-TASK.md)

Status: Vorschlag, Implementierungsfreigabe ausstehend. 1.0.1 bleibt eingefroren.

## Ausgangslage

Der Launcher unterstützt bereits `--ctx` (1024–262144) und `--kv f16|q8_0|q4_0`; der Serveraufruf verwendet einen parallelen Slot, `--cache-ram 1024 --cache-prompt`. Agentenverdichtung kann einen bislang wiederverwendbaren Präfix ändern und erneutes Prefill sowie Dateilesen auslösen. Mehr Kontext kann Verdichtung hinauszögern, löst aber nicht das Cache-Problem. Angeforderter Kontext ist kein Nachweis effektiver Kapazität. LAIS verantwortet Bereitstellung und Messung, nicht den Verdichtungsalgorithmus externer Agenten.

## Implementierungsumfang

- Vorgeschlagene Option `--cache-ram MIB` in zutreffenden start/plan/doctor-Abläufen, Standard unverändert 1024, kanonische nichtnegative Ganzzahl, explizite endliche Obergrenze (Vorschlag 16384 MiB; finale Grenze begründen). Null deaktiviert den RAM-Prompt-Cache nur, falls das installierte Backend diese Bedeutung dokumentiert. Verfügbarkeit und Semantik anhand wirklicher Backendversion/-hilfe prüfen; unbekannte/inkompatible Fähigkeit mit verständlichem Fehler, kein stiller Fallback. Ein Slot und sonstige Standards unverändert, kein unbegrenzter Modus.
- Angeforderten/effektiven Kontext, KV-Formate, RAM-Cache-Größe, Modellidentität/-hash soweit verfügbar, Backendversion, Gerätezuordnung, Allokation/Reserve pro Gerät und beobachteten CPU-Fallback ausgeben. Planungsschätzung von Messung, allokierten KV von RAM-Prompt- und OS-Dateicache trennen. Ungültige Konfiguration ablehnen; unzureichende/unverifizierte Kapazität melden. Keine pauschale Kapazitätsgarantie, automatische Reduktion von Kontext/KV-Präzision/Offload/Cache oder unkontrollierte Agentenkonfigurationsänderung.
- Agenten-Modellgrenze an tatsächlich verfügbaren Gesamtkontext anpassen, Reserve für Ausgabe/Tools vorsehen. Tatsächliche Agentenversion/-konfiguration und Fähigkeit prüfen; Planung überschreibt keine Konfiguration. Nur explizit freigegebene Änderungen. Bekannte Inkompatibilität melden. Schutzverdichtung nicht für Benchmarkwerte deaktivieren.
- Kaltstart, identischer Prompt, gleicher Präfix plus Anhang, geänderter Präfix und Verdichtung/Wiederaufnahme mit begrenzten synthetischen Fixtures messen. Jeweils verfügbare Backend-Reuse-/evaluierte Tokens, Prefill-Zeit, TTFT, Wall-clock, Speicher pro Gerät, Evictions, Summary-Dauer/Tokens und erneut gelesene Quelldateien/Bytes (soweit instrumentiert) erfassen. UI-Quote von Backendmessung trennen; fehlende Werte unbekannt (nicht null), keine Rohprompts, Credentials oder privaten Verläufe in Reports. Schema/Version/Messgrenzen erfassen.
- Optionale, separat freizugebende Performancequalifizierung: 64k Q8_0 Referenz, 96k Q8_0, 128k Q8_0 und 128k Q4_0 vergleichen (65536/98304/131072 tatsächliche Tokens); Modell, Geräte, Load-Mode, Ausgabereserve, Slot/Batch und Aufgabe konstant halten. RAM-Cache zuerst 1024 MiB; danach isolierte 1024→2048→4096-MiB-Tests nur bei gemessener Reserve; eine Variable je Vergleich, wiederholte Cold/Warm-Läufe, bei OOM/starkem Paging abbrechen, Coding-Korrektheit unabhängig prüfen. Keine Qualitätsneutralität von Q4_0 behaupten. Laufende Versuche unverändert; Qualifizierung separat vom Coding-Vergleich.
- Kein standardmäßig persistierter KV-/Slot-/Rohprompt-Cache auf Disk. Persistenz erst nach eigener Opt-in-Spezifikation für Autorisierung, Isolation, Identität, Integrität, lokale Dateirechte, Secrets, Retention, Invalidierung und Löschung. Keine gemeinsamen Caches/Logs unabhängiger Kandidaten. Agenten-Checkpoint/Kontextselektion gehören zu NUNTIUS und Skills.

### Präzisierung des Umfangs (2026-12-24)

Der abgeschlossene lokale Coding-Vergleich umfasste einen größeren angeforderten 96k-Kontext und überarbeitete Skills; dennoch entstand kein abnahmefähiger Kandidat. Effektive 96k-Kapazität oder kausaler Nutzen/Verlust lassen sich daraus nicht ableiten. Robuste Bereitstellung und gemessene Cache-Wiederverwendung für das vom Eigentümer gewählte allgemeine Modellportfolio priorisieren; kein dediziertes Coding-Modell, keine 128k-Kapazität, kein Modellkauf/-download und kein neuer komplexer Coding-Versuch als Voraussetzung für 1.1.0. Künftige Hardware-/Profilqualifizierung optional, separat freigeben, je eine Variable ändern. Bestehende Defaults und Grenzen erhalten. Beobachtete Cache-Metriken, aktive Prefill-/Decode-Zeit, Verdichtung, erneutes Lesen, Unterbrechungen/Fortsetzungen und Operatorwartedauer trennen; bei nicht unterscheidbaren Phasen unbekannt statt geratener Zeitzuordnung. Bestehende synthetische Abnahme-Fixtures bleiben verpflichtend.

## Abnahme

- Plan/Help/Doctor-Validierung ohne Option, gültig/null/ungültig/zu groß, fehlende Backendfähigkeit/Option, unbekannte effektive Grenze, Speicherdruck/Fallback, Ausgabereserve und Agenten-Mismatch. Fake-Backend-Fixtures: exakte Argumente, ein Slot, unveränderte 1.0.1-Standardsemantik, keine Prozessstarts/Netzwerk/Konfigurationswrites im Plan.
- Telemetrieparser deterministisch testen: fehlende/ungültige/doppelte Felder, Redaktion, cold/warm/geänderter Präfix, Verdichtungsklassifikation, keine erfundenen Cache-Hits, kein Prompt-Leak. Befehle/Exitcodes, Speicherpeaks und Profil-/Konfigurationsfingerprints erfassen.
- Native Windows-PowerShell-Profile und Selftest; zuerst Offline-Synthetik, explizite Owner-Freigabe für echte Modellläufe; gemessene Evidenz mit Backendversion und separaten NOT-RUN-Gates. CMD/PowerShell-Architektur beibehalten, keine Python-/Node-/npm-Abhängigkeit, keine automatische Toolinstallation, DE/EN-Dokumentation und versionierte Regressionstests. Kein Release ohne freigegebene Gates.

Referenzen: [llama.cpp-Server-Dokumentation](https://github.com/ggml-org/llama.cpp/tree/master/tools/server), [OpenCode-Konfiguration](https://opencode.ai/docs/config/). Installierte Versionen und `--help` haben Vorrang gegenüber aktueller Upstream-Dokumentation.
