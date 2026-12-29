# LAIS — Freigabe- und Teststatus

[English](TESTSTATUS.md)

## 1.1.0 · Entscheidung vom 30. Dezember 2026

Enrico Lefass genehmigt den [begrenzten Betriebsumfang](../RELEASENOTES.de.md). Unabhängige Abschlussmatrix für K10-15F2E2800206 mit **74 PASS, 0 FAIL, 5 BLOCKED**. Die Versionsanhebung ändert keine Funktionen. Der Offline-Selftest des Launchers 1.1.0 bestand alle 67 nummerierten Szenarien unter Windows PowerShell 5.1 mit Exitcode 0.

| Bereich | Befund |
|---|---|
| N1 | Isolierte Neuinstallation und Rückbau mit prozesslokalem PATH, ohne Migration der Produktion. |
| N2 | Prozessneustart, SMB, Laufwerkszuordnung und Rechteverweigerung geprüft. Hostneustart und physischer Stromausfall unter Last weiterhin BLOCKED. Keine uneingeschränkte Betriebsfreigabe. |
| N3 | Technisch anerkannt. OpenCode 2.6.7 mit b13642 und lokalem 4B-Modell, Kontext 16384, KV f16 und 0 MiB RAM-Prompt-Cache. Vier Bearbeitungen, 5/15 auf 15/15, zusätzlicher Grenztest 16.777.216/16.777.216. Interaktive TTCS 821,2671863 s einschließlich manueller Freigaben. Der frühere abgebrochene Lauf bleibt abgelehnt. |
| N4 | Funktionale Inferenz mit 4B-Modell und Vergleich 0/1024 MiB. Kein Nachweis maximaler Kapazität. |

N3 wich vom Verfahren ab. Fünf Projektregeln blieben trotz geforderter Einzelbestätigung gespeichert. Sieben Bestätigungen wurden angegeben, die genaue Anzahl ist ungeprüft. Drei Syntaxfehler bei Shell-Aufrufen widersprechen der Angabe von null Fehlversuchen. Die gespeicherte Anweisung hatte ein abschließendes Leerzeichen. Das Zeitmaß gilt ausschließlich für diesen interaktiven Lauf. Keine erkennbare menschliche Codekorrektur. Das Labor wird nicht wiederverwendet. Private Originale und temporäre Berechtigungsdaten erst nach bestätigter externer Sicherung zurückbauen.

F1a (zeitliche Reihenfolge), E12 (zusätzlicher Coverage-Vertrag), K8 (automatische Übergabe) und N5 (optionale Profilierung) bleiben neben N2 BLOCKED. Die folgenden Berichte beschreiben frühere Prüfstände.

## K10 · 29. Dezember 2026

Die [OpenCode-Prüfungen](guides/K10.de.md) erkannten 2.6.6 und 2.6.7 auf isolierten Kopien mit Bun 1.4.4 übereinstimmend. Geprüft wurden lokale Update-Abfrage, aktiver Doctor und Startvorprüfung. Native Agentensitzungen waren zu diesem Zeitpunkt noch offen.

## Entwicklungskandidat 1.1 · 25. Dezember 2026

Die [K9-Paketqualifikation](guides/K9.de.md) umfasst lokale Prüfungen des Archivs, der Bereitstellung und der Wiederherstellung. Die unabhängige K8-Abnahme galt nur für den vorhandenen Bestand. [K8-Ergebnisse und Testgrenzen](guides/K8.de.md). Die unabhängige K7-Abnahme ergab 18 C2-Fehler in 905 Prüfungen und ein NO-GO. Die unabhängige [K6](guides/K6.de.md)-Prüfung ergab 16 C2-Fehler in 673 Prüfungen und ein NO-GO. Die unabhängige [K5](guides/K5.de.md)-Prüfung ergab 24 C2-Fehler in 569 Prüfungen und ein NO-GO. Die unabhängige [K4](guides/K4.de.md)-Prüfung ergab 40 C2-Fehler in 457 Prüfungen und ein NO-GO. Die unabhängige [K3](guides/K3.de.md)-Prüfung ergab 22 C2-Fehler in 329 Prüfungen und ein NO-GO. Die unabhängige [K2](guides/K2.de.md)-Prüfung ergab sechs Fehler in 235 Prüfungen und ein NO-GO. Die [erste Korrektur](guides/CORRECTION.de.md) erhielt am 25. Dezember ein unabhängiges NO-GO. Die folgenden Messungen gehören zum abgelehnten ersten Kandidaten.

### Vergleichsbasis B66F52D30A64 · NO-GO

Branch docs/lais-1.1-execution-capabilities auf `180dde1c732e890922932df5024ac8c3c105572f9486bf0eba8be898fa7d0714` mit lokalen Änderungen. Starterversion weiterhin 1.0.1. Windows x64 Build 26300, CMD-Einstieg und Windows PowerShell 5.1.26100.10248. Siehe [Anleitung](guides/CANDIDATE.de.md).

- SHA-256 des Ausgangsstarters `a2b29aad10e0ea32d4f209f4bfd08afedd40741a7a7e22b87e0f56336480e7be`.
- SHA-256 des Kandidaten `b66f52d30a646d8fd95d5ac6fa3c6d8453ddd2f7c4a48b47e8a4e9258f77b9d5`. 0 Parserfehler. Alle 6431 Zeilenenden CRLF. 17 bisherige Testfunktionen anhand des geparsten Quelltexts verglichen. Keine Änderungen.

~~~powershell
.\lais.cmd selftest
.\lais.cmd help
git diff --check
git diff --exit-code HEAD -- fixtures/probe-c89
gcc.exe -std=c89 -pedantic-errors -Wall -Wextra -Werror range.c check.c -o check.exe
.\check.exe
~~~

Die ersten vier Befehle liefen im Checkout mit Exit 0. Die letzten beiden ausschließlich in einer frischen temporären Kopie. GCC 10.3.0 (tdm64-1), x86_64-w64-mingw32, Kompilierung Exit 0 und erwarteter Ausgangsfehler mit 5/15 und Exit 1. Alle drei Originaleingaben stimmten mit SHA256SUMS überein. Die integrierte Vorprüfung reproduzierte den Fehler und lehnte ein vorhandenes Build-Verzeichnis ab. Temporäre Windows-Fixtures mit Junction am Ziel oder im übergeordneten Pfad wurden abgelehnt.

Ausgangsbasis und Kandidat bestanden alle bisherigen Tests einschließlich D1–D7, 36 Recovery-, 81 A/B-, 110 C-Prüfungen in 17 Szenarien und 25 CLI-Listenfällen. Der Abschlusslauf bestand zusätzlich zwölf neue nummerierte Szenarien.

| Gruppe | Szenarien | Nachweise |
|---|---:|---|
| Lifecycle | 4 | CLI, Ablehnung, Marker, Sperren, Legacy-Assets, ID-Wiederverwendung, vier Katalog- und fünf Demote-Abbruchpunkte, Manipulation und unterbrochene Wiederherstellung |
| Fixtures | 2 | Offline-Registrierung, ursprüngliche Ablehnung, Pfade, Eingabehashes, Konfigurationsabweichungen |
| Nachweise | 2 | Simulierter Compiler und Adapter, Funktionsgrenzen und Header, Prozess- und Templatefehler, Änderungen, Widerspruch und abgeschnittene Antwort |
| Fähigkeiten | 2 | Synthetische EXE-Dateien, Skills, fehlende Werkzeuge, unbekannte Metadaten, Wiederherstellung der Prozessumgebung |
| Cache | 2 | Simulierte Version und Hilfe, Grenzen, fünf Testantworten, fehlende und doppelte Telemetrie, dezimale Millisekunden |

Ein Entwicklungslauf zeigte JSON-Zeitwerte vom Typ Decimal in PowerShell 5.1. Der Parser erhält diese nun. Die Wiederherstellung nach Veröffentlichung übersprang korrekt den Katalogschreibvorgang. Der Test unterbricht die Wiederherstellung nun vor ihrem Fortschritt erneut.

**Freigabeprüfungen stehen aus.** Keine Installation oder Prüfung des installierten PATH, physische Wiederherstellung über mehrere Volumes und SMB, echte Backend-Version und Hilfe, GPU, Agenten-Shell, Adapterdialoge oder Cache-Leistungsmessung. Der simulierte Erfolg belegt weder Modellqualität noch eine funktionierende Lösung. Externe Programme können Dateien während der Prüfung austauschen. Lokale Einstellungen und Logs privat halten. Epochen erhalten und Konsistenz beim Zurücksetzen prüfen. Native Prüfungen, Version und Release benötigen jeweils die Freigabe des Eigentümers.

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
