# LAIS 1.0.0 — Freigabe- und Teststatus

[English](TESTSTATUS.md)

**Datum:** 22.12.2026 · Zielplattform: Windows 11 x64.

## Release-Identität

Unveränderter funktionaler Stand des nativ geprüften RC4; ausschließlich
drei Versionsangaben im Starter auf 1.0.0 gesetzt (WebAgent, LaisVersion,
Help). Keine Änderung an Tests, Erwartungen, Profilen, Modell- oder Storage-
Logik. CRLF unverändert. Kein neuer Laufzeitbestandteil.

- RC4-Archiv SHA-256: `e81d07c0e21d7adca16abae90d959d171649cdaacf85a5daf531ee77b063d27e`
- RC4-Starter SHA-256: `c60d14ea2d1533f6552b22e6e72c92cba16b8bb7135b819007f5b4a0d86a27f0`
- 1.0.0-Starter SHA-256: `e50200f8b61b5fbf564054d1abad0a929f3bb433eebc83a934ce702a59ab568e`

## Native Abnahme (Anwenderbelege)

| Prüfung | Stand | Ergebnis |
|---|---|---|
| Installation, Versionsanzeige, Pfad, GPU, Diagnose | RC4, Windows 11 x64 | PASS; Doctor zeigt zentral installierten RC4, Vulkan AMD + NVIDIA, kein Server beim Aufruf |
| Vollständiger Offline-Selftest | RC4, PowerShell-Frontkonsole unter Windows | PASS; Exit 0, D1–D7, 36 Recovery-, 81 A/B-, 110 C- und 25 CLI-Listen-Fälle, 17 C-Szenarien; alle früheren Tests |
| Physischer Storage-Lifecycle | 0.6.0-rc5, Windows NTFS / USB-NVMe / SMB | PASS; Promote, Reclaim, Cold-Archive mit Sidecar, Warm-Reclaim, Pull und identische Hashwerte am separaten Fixture |
| Persistente Modell-Bundles | Modelladoption, lokale Warm-Verifikation | PASS, Qwen4 + MTP (4 Dateien) und Whisper (1 Datei), persistent 1:2:3 |
| Produktives Whisper-Archiv | 1.0.0-rc2 | PASS, expliziter Archive-Aufruf, frische SHA-256-Prüfung von USB- und NAS-Kopie |
| Produktives Qwen4-Archiv | Release-Abnahmelauf bis RC4 | PASS laut ausdrücklicher Anwenderbestätigung: Bundle SHA-256 OK, Exit 0 |
| Kompakte Fortschrittsanzeige | RC3/RC4 | PASS laut Anwender; Doctor zeigt per-Datei-Hash mit Datenrate und Dauer |
| Lokaler Inferenz-Smoke-Test | RC4, llama.cpp build 13584 | PASS; `lais test`, Exit 0, Werkzeugname, Argumente und Kennung korrekt; kein Modelltext ausgeführt |
| Browser-Chat | RC4 | PASS Öffnen/Anzeige: Screenshot der lokalen llama.cpp-Weboberfläche mit Modellalias blade-coder; keine eigenständige Chat-Antwortbewertung aus dem Screenshot ableitbar |
| Agenten | frühere native Kandidaten | Installation und Startpläne bestätigt; Apogee praktisch genutzt; autonome Langzeit-Codequalität nicht freigegeben |

### RC4-Inferenzbeleg

```text
Runde 1 / 5,06 s
Prompt neu (timings.prompt_n): 204 Tokens / 55,83 Tok/s | Ausgabe: 28 Tokens / 19,94 Tok/s
Runde 2 / 0,58 s
Prompt neu (timings.prompt_n): 27 Tokens / 72,52 Tok/s | Ausgabe: 13 Tokens / 59,34 Tok/s
OK. Werkzeugname, Argumente und Kennung stimmen. Kein Modelltext ausgefuehrt.
LASTEXITCODE = 0
```

Ein einzelner Zwei-Runden-Smoke-Test, kein repräsentativer
Durchsatz-Benchmark. Der Screenshot bestätigt die sichtbare Oberfläche
am Loopback-Endpunkt, nicht ausgeführte Such-, Agenten- oder Chat-Funktionen.

## Unabhängige Entwicklungsprüfung 1.0.0

PowerShell 7 auf Linux (eingebetteten PowerShell-Teil extrahiert, Parser
und vollständigen vorhandenen Selftest ausgeführt; isolierte Testwurzeln).
Zuerst RC4-Baseline, dann 1.0.0. Beide Exit 0, Parser 0 Fehler. Vollständige
Ausgaben ausschließlich in Versionszeile unterschiedlich. Linux: 82 A/B
(Windows 81), 36 Recovery, D1–D7, 110 C-Prüfungen in 17 Szenarien,
25 CLI-Listen-Prüfungen und alle älteren Prüfungen. Tatsächliche synthetische
Fixture-Dateien je 14 Byte, zusammen 28 Byte. Kein Produktiv- oder NAS-Zugriff.

Der Quellvergleich zeigt exakt die drei erwarteten Versionsänderungen.
Native RC4-Akzeptanz wird nicht als erneut ausgeführter Test des
finalen ZIPs ausgegeben. Nach Installation des finalen ZIPs:
`lais selftest`, `lais doctor` (Versionsanzeige 1.0.0), ggf. Inferenz
und Chat erneut prüfen. Kein Funktionsumbau zwischen RC4 und 1.0.0.

## Einschränkungen

- Hardware- und Modellkompatibilität außerhalb der geprüften Kombinationen
  nicht garantiert; keine Aussage über universelle Modellqualität.
- Lokal/Loopback und Ask-Before sind keine OS-Sandbox; im getesteten Zustand
  keine API-Authentifizierung und freizügiges CORS. Kein Netzwerk-Exposure.
- Kein automatisch unbeaufsichtigt arbeitender Agent, kein automatisches
  Cold-Loading oder Reclaim beim Serverstart; kein GPU-Fallback oder Neustart.
- Selftest prüft synthetische Daten, keine tatsächliche Modellintegrität.
  Produktive Archivprüfung gilt für die zum Prüfzeitpunkt geprüften Bytes,
  nicht als dauerhafter Backup-Nachweis.
- Die erste Handbuchausgabe ist eine vollständige Textausgabe mit echten
  Konsolenauszügen; Original-Screenshots werden separat nachgereicht.

Historische Entwicklungsprotokolle verbleiben außerhalb des öffentlichen
Release-Pakets; relevante Ergebnisse sind hier zusammengeführt.

## Prüfung der bereinigten Repository-Struktur (22.12.2026)

Die ZIP-Neustrukturierung übernimmt `lais.cmd` byteidentisch aus dem
bereitgestellten lokalen Snapshot (SHA-256 siehe Release-Identität).
Keine Änderungen an ausführbarem Code oder Testbedingungen. Alle 5.272
Zeilenenden des Starters bleiben CRLF.

- ZIP-Test, Abgleich der entpackten Dateien und lokale Linkprüfung: PASS.
  39 öffentliche Dateien, 64 lokale Markdown-Verweise, 0 defekte Links.
- Aus dem entpackten Paket: eingebetteten PowerShell-Teil extrahiert,
  Parser 0 Fehler; vollständiger Offline-Selftest auf PowerShell 7/Linux,
  Exit 0 (82 A/B, 36 Recovery, 110 C in 17 Szenarien, 25 CLI-Listen,
  D1–D7 und bestehende Tests). Nur temporäre Testdaten.
- Git-Ignore und CRLF-Attribut für den Starter anhand eines temporären
  Test-Repositories geprüft. Keine Veröffentlichung vorgenommen.

Die native Abschlussprüfung bleibt der Freigabe durch den Projektinhaber
vorbehalten. Das geprüfte Archiv enthält keine produktiven Modelle,
Konfigurationen oder Rohlogs.

## Lokaler History-Ausschluss (22.12.2026)

Die nachträgliche Trennung von `docs/history/` verändert keine
ausführbaren Dateien. Git-Ignore, Indexprüfung und Git-Archive-Export
wurden in einem temporären Repository mit synthetischen Dateien geprüft.
Auch ein absichtlich erzwungenes Tracking einer Testdatei wurde beim
Git-Archive-Export durch `export-ignore` ausgeschlossen. Fossil-Regel
ergänzt, mangels Fossil-Installation hier nicht nativ geprüft. Alle 39
öffentlichen Dateien entsprechen dem überprüften Datei-Allowlist; keine
privaten Historieneinträge im Release.

Erneute Entwicklungsprüfung: Parser 0 Fehler und vollständiger Selftest
Exit 0 unter PowerShell 7/Linux (D1–D7, 36 Recovery, 82 A/B, 110 C in 17
Szenarien, 25 CLI-Listen und bestehende Tests). Der Launcher-SHA-256 ist
unverändert. Kein neuer nativer Windows-Test.

## 1.0.1 — Dokumentationswartung (22.12.2026)

- Veröffentlichtes Tag v1.0.0 gegen das vorherige öffentliche Paket geprüft:
  alle 39 Git-SHA-256-Blobs nach CRLF-Normalisierung des Starters durch Git identisch.
- Starter SHA-256: `a2b29aad10e0ea32d4f209f4bfd08afedd40741a7a7e22b87e0f56336480e7be`.
  Exakter Byte-Diff: drei Ersetzungen 1.0.0 -> 1.0.1; alle 5.272 CRLF-Zeilenenden
  erhalten. Tests, Implementierung und Lizenz unverändert.
- Vollständige eingebettete PowerShell-Parser- und Selftest-Prüfung mit
  PowerShell 7/Linux: 0 Parserfehler, Exit 0. Ausgabe gegenüber 1.0.0 nur
  im Versionsbanner abweichend: D1–D7, 36 Recovery, 82 A/B, 110 C in 17
  Szenarien, 25 CLI-Listen und alle älteren Tests. Keine Produktiv-/NAS-Abfragen.
- Englische und deutsche Doku, Sprachwechsel, alle 188 lokalen
  Markdown-Verweise auflösbar. Beide Handbücher: 16 Kapitel, 17 PDF-Seiten,
  16 Lesezeichen, 16 identische PowerShell-Beispielblöcke; gerenderte Seiten
  geprüft. Original-Konsolenauszüge unverändert deutsch.
- Öffentliches Paket mit 63 Dateien, ohne private Historie.
  Keine neuen Original-Screenshots; keine Lokalisierung der Laufzeit.
- Native Windows-1.0.1-Abnahme steht aus. Vor Veröffentlichung richtigen
  Installationspfad, Version und Offline-Selftest prüfen.
