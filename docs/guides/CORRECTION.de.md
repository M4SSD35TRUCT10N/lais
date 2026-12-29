# LAIS 1.1.0 Korrekturkandidat · 24. Dezember 2026

[English](CORRECTION.md) · [Leseregeln und Betrieb](CANDIDATE.de.md) · [Ausgangsstand](../TESTSTATUS.de.md)

**Historische F097-Bewertung.** Die unabhängige Abnahme vom 25. Dezember ergab 14 fehlgeschlagene Prüfungen und fünf gescheiterte Anforderungen. Korrektur und Neubewertung siehe [K2](K2.de.md).

**Interne Neubewertung.** Das unabhängige NO-GO für B66F52D30A64 bleibt bestehen. Alle 20 Fehler am aufbewahrten Kandidaten reproduziert. Dieselben 113 Prüfungen bestanden am korrigierten Starter. Die 17 zuvor gescheiterten Anforderungen bestehen die unten genannte lokale Prüfung oder Inspektion. Neun bleiben BLOCKED. Erneute unabhängige Abnahme, Versionswechsel und Freigabe bleiben beim Eigentümer.

docs/lais-1.1-execution-capabilities · 180dde1c732e890922932df5024ac8c3c105572f9486bf0eba8be898fa7d0714 mit lokalen Änderungen · LAIS 1.0.1 · Windows 11 x64 26300 · Windows PowerShell 5.1.26100.10248 · GCC 10.3.0 (tdm64-1), x86_64-w64-mingw32.

- Original-ZIP SHA-256 `0595167a9022eeef69ef0bb75facbbae86edb7a038a01a1b9897d7c57acac795`
- lais.cmd SHA-256 `F097FED22F5287B12BFA63E012C87EEB0503E568BED14989E71E774EE87AB78F`
- Neuer Archivhash in der zugehörigen .zip.sha256-Datei. Lokale Integritätskontrolle ohne signierten Herkunftsnachweis.

## Gemessene Regression

Die beiden Testspalten zeigen bestanden / fehlgeschlagen / Prozess-Exit. In beiden Läufen null blockierte Testfälle. Lokale Wiederholung der unabhängigen Skripte in fünf frischen Prozessen. Gruppenskripte, Erwartungen und Fixture-Hashes blieben unverändert. Die temporäre common.ps1 für das neue Ziel prüft den obigen SHA-256 und den Beginn des Hauptprogramms bei Index 6923 ab null und lädt Zeilen 29..6922. Die ursprüngliche Ladehilfe bleibt an das alte Ziel gebunden. Die fünf Skripte und Rohbelege bleiben außerhalb des Pakets.

| Gruppe | B66F52D30A64 | F097FED22F52 |
|---|---:|---:|
| storage | 19 / 4 / 1 | 23 / 0 / 0 |
| bench | 26 / 3 / 1 | 29 / 0 / 0 |
| profiles | 19 / 10 / 1 | 29 / 0 / 0 |
| extra | 18 / 1 / 1 | 19 / 0 / 0 |
| boundary | 11 / 2 / 1 | 13 / 0 / 0 |

T049 reproduzierte eine falsche TTCS von 0,7714571 s bei abweichenden IDs. Nach Korrektur besteht der unabhängige Nachtest weiter, aber das Ergebnis ist ungültig mit integrity/run_identity, accepted=false und TTCS null. Acht simulierte Adapteraufrufe, acht echte GCC-Vorabtests und sieben Nachtests. Eine Auftragsänderung stoppte einen Lauf vor dem Neubau. Keine Modellzeitmessung. Beide 4096-Pläne enden jetzt mit Exit 0 bei 2048 Ausgabe und 2048 Eingabe einschließlich Werkzeugen.

Selftests der Basis 1.0.1, des ursprünglichen Entwicklungsstands und des korrigierten Checkouts jeweils Exit 0. Bestand einschließlich D1–D7, 36 Recovery-, 81 A/B-, 110 C-Prüfungen in 17 Szenarien, 25 CLI-Listenfällen und unnummerierten Prüfungen. Zusätzlich bestanden L/01–04, F/E/K/P jeweils 01–02 und R/01–11. Alle 34 vorherigen Test-Lais-Funktionen anhand des geparsten Quelltexts verglichen. Nur Test-LaisStarter erhielt fünf zusätzliche Aufrufe. Null Parserfehler, 6968 CRLF und keine anderen Zeilenenden. Hilfe und nachfolgende Git-Prüfungen mit Exit 0. Separater GCC-Lauf in frischer Fixture mit Build-Exit 0 und erwarteten 5/15, Exit 1.

Befehle nach Arbeitsverzeichnis. Frische temporäre Extraktion und getrennte TEMP, TMP und LOCALAPPDATA verwenden. Die letzte Zeile pro Gruppe in einem eigenen Windows-PowerShell-5.1-Prozess im temporären Prüfverzeichnis mit $group entsprechend der Tabelle ausführen.

~~~powershell
.\lais.cmd selftest
.\lais.cmd help
git -c safe.directory=C:/Projects/lais diff --check
git -c safe.directory=C:/Projects/lais diff --exit-code HEAD -- fixtures/probe-c89

# probe-c89
gcc.exe -std=c89 -pedantic-errors -Wall -Wextra -Werror range.c check.c -o check.exe
.\check.exe

# storage, bench, profiles, extra, boundary
$a=$PWD.ProviderPath
& ([scriptblock]::Create([IO.File]::ReadAllText((Join-Path $a ($group+".ps1")))))
~~~

## Anforderungen · 70 PASS · 0 FAIL · 9 BLOCKED

Die ursprünglichen Urteile stammen aus der unabhängigen Abnahme. Aktuelle Urteile sind lokal. Test-IDs bezeichnen die ursprünglichen Abweichungen. Weitere Verweise nennen die Prüfung oder Inspektionsgrundlage.

| ID | Original | Lokal | Befund oder Voraussetzung | Beleg |
|---|---|---|---|---|
| A1 | PASS | PASS | Branch, HEAD und Basis geprüft | Git |
| A2 | PASS | PASS | Öffentliche Dateiliste, SHA-256 und entpackte Bytes | ZIP |
| A3 | PASS | PASS | Keine private Historie, Einstellungen, Builds oder Logs | Git, ZIP |
| A4 | PASS | PASS | CMD, PowerShell 5.1, Parser und CRLF | AST |
| A5 | PASS | PASS | Bestehende Tests erhalten und ergänzt | selftest |
| A6 | PASS | PASS | Laufzeit und Offline-Vorgaben erhalten | CLI |
| D1 | PASS | PASS | Sprachpaare und lokale Linkziele | ZIP |
| D2 | PASS | PASS | Hilfe und zweisprachige Betriebsanleitung | help, CANDIDATE |
| D3 | FAIL | PASS | Obergrenzen, kleine Fenster und Altvorlagen dokumentiert | R/11, T063, T064, T068, T069 |
| D4 | FAIL | PASS | Feldtypen, Migration, Fehlercodes und Herkunft dokumentiert | CANDIDATE |
| D5 | PASS | PASS | Beide Handbücher weiter für 1.0.1 | ZIP |
| D6 | BLOCKED | BLOCKED | Redaktion. Endgültige 1.1-Unterlagen, Sichtprüfung beider PDFs und Eigentümerfreigabe erforderlich | RELEASE-CHECKLIST |
| S1 | PASS | PASS | Lifecycle-Syntax und Ablehnungen | L/01, storage |
| S2 | PASS | PASS | Schreibfreie Pläne und Ablehnung | L/01 |
| S3 | PASS | PASS | Exklusive Sperre, Leerlauf, Marker und Drift | L/01–02, X2 |
| SA1 | PASS | PASS | Austragen erhält Bytes und Legacy-Zugriff | L/04, X6 |
| SB1 | PASS | PASS | ID- und Aliaskollisionen abgewiesen | L/03 |
| SB2 | PASS | PASS | Umbenennen erhält Metadaten und Bündelreihenfolge | X4 |
| SAB1 | PASS | PASS | Epochen trennen Verlauf bei Wiederverwendung | L/04 |
| SAB2 | PASS | PASS | Konfigurierte Tiers für beide IDs geprüft | L/03, X3 |
| SAB3 | PASS | PASS | Lifecycle-Auftrag und atomare Metadatenveröffentlichung | L/03 |
| SAB4 | PASS | PASS | Fortsetzung nur bei passendem Katalog und Beleg | S12–17 |
| SC1 | PASS | PASS | Explizites Demote erhält Hot und Policy | L/02, X5 |
| SC2 | PASS | PASS | Warm-Identität und Platz geprüft | L/02, B2 |
| SC3 | PASS | PASS | Geschützte Lesezugriffe, Staging und geprüfte Veröffentlichung | L/02, X5 |
| SC4 | FAIL | PASS | Array-Rollen vor Transfer abgewiesen. Name, Rolle, Größe und Hash ohne Typumwandlung geprüft | R/01, X1, B1, T082, T101 |
| SC5 | PASS | PASS | Unterbrochene Transfers und Fremdinhalte | C/01–17, L/02 |
| SC6 | FAIL | PASS | Strikte skalare Journaltypen und separater lokaler Beleg sperren Veröffentlichung und Löschung bei Manipulation | R/02, R/05, T018, T019, T020, T021 |
| S7 | FAIL | PASS | Demote-Fehler mit Journal nennt Pending und ursprünglichen Recovery-Selektor | R/05 |
| S8 | FAIL | PASS | Alle fünf unabhängigen Testgruppen bei Wiederholung bestanden | T001–T113 |
| F1 | PASS | PASS | Explizite Registrierung und Anzeige | F/01 |
| F1a | BLOCKED | BLOCKED | Historischer Nachweis. Datierte Spezifikation oder geprüfter Stand vor Implementierung erforderlich. Heutige Dokumentation beweist die Reihenfolge nicht | Git |
| F2 | PASS | PASS | Alte Vorgaben erhalten, kein Rückfall bei ungültiger Registrierung | F1–2, B3 |
| F3a | PASS | PASS | Pfade mit Alias, Links oder Überschneidung abgewiesen | F3–8 |
| F3b | FAIL | PASS | Hochgestellte Geräteziffern und Leerzeichen vor Gerätesuffixen abgewiesen | R/08, T035, T036 |
| F3c | PASS | PASS | Getrennte Wurzeln und explizite frische Kopie | F/01, F9 |
| F4a | PASS | PASS | Festgelegte Eingaben und frischer negativer Vorabtest | F10, X7–9 |
| F4b | PASS | PASS | Auftrag, Referenz, Konfiguration und Tests geschützt | E/01, E-task |
| F4c | FAIL | PASS | Veröffentlichung prüft Startbytes und Lauf-ID unter Lesesperre | R/06, T049 |
| F5 | PASS | PASS | Fixture-, Adapter- und verfügbare Laufzeitbelege | bench, R/10 |
| F6 | PASS | PASS | Loopback und Cache-Deklaration erhalten | P/02 |
| F7 | PASS | PASS | Drei Originaldateien und Hashes erhalten | SHA256SUMS |
| E1a | PASS | PASS | Zähler, Korrekturen und Herkunft | E/02, X10 |
| E1b | PASS | PASS | Getrennte Zeitgrenzen | E/01, bench |
| E2 | PASS | PASS | Atomare Belege und nicht finale Unterbrechungen | B7, E-limit |
| E3 | FAIL | PASS | Lesende Migration trennt historische Zähler, Versionen und Sitzungsdetails | CANDIDATE |
| E4 | FAIL | PASS | Fehlender oder veränderter Start sperrt Ergebnis und TTCS. Bestehende Ergebnisse bleiben erhalten | R/03, R/06, T049 |
| E5 | PASS | PASS | Beschränkung auf Funktionsrumpf unabhängig geprüft | E-pass, E-header |
| E6 | PASS | PASS | Test, Integrität, Umfang und Dokumentation getrennt | E-task, E-unchanged |
| E7 | PASS | PASS | Hauptausgang und Zusatzbefunde | E/01–02, bench |
| E8 | FAIL | PASS | Strukturierte frühe Abbrüche mit Phase und sicherem Verhalten bei fehlender Ablage | R/07, B3 |
| E9 | PASS | PASS | Zeitlich begrenzte Rollendiagnose | E-role, E-old, B8 |
| E10 | PASS | PASS | Verfügbare Endpunkt- und Identitätsbelege, kein gespeicherter Coding-Prompt | bench |
| E11 | PASS | PASS | Kaltbuild-Identität und unabhängige Konfliktprüfungen | E/02, E-conflict |
| E12 | BLOCKED | BLOCKED | Zukunftsumfang. Benötigt freigegebene neue Fixture, Positiv- und Negativproben sowie gegebenenfalls explizite Abdeckungsschwelle mit Grenzfällen | E/02 |
| K1 | PASS | PASS | Begrenztes Inventar und JSON-Fehler | K/01, B6 |
| K2 | PASS | PASS | Programmidentität, Reihenfolge und optionale Werkzeuge | K1–3, B4–5 |
| K3 | FAIL | PASS | Unlesbare Suchordner ergeben bei erfolgloser Suche unknown | R/08, K5–6, T080 |
| K4 | PASS | PASS | Gemeinsame Startprüfung und manuelle Übergabe | K4 |
| K5 | PASS | PASS | Skill-Hashes ohne Ausführung | X11 |
| K6 | PASS | PASS | Gemeldete Werkzeugfehler getrennt | X10 |
| K7 | PASS | PASS | Redaktion und Wiederherstellung der Kindumgebung | K/01–02 |
| K8 | BLOCKED | BLOCKED | Adapternachweis. Freigegebener echter Adapter, dokumentierter Übergabekanal und beobachtete Bestätigung in der tatsächlichen Werkzeug-Shell nötig | N3 |
| C1 | PASS | PASS | Cache-Grenzen, Standard, Profile und ein Slot | P/01, P8–10 |
| C2 | FAIL | PASS | Erkennbare Version und eindeutige aktive Optionen erforderlich. Mehrdeutige Null-Semantik abgewiesen | R/09, B10, T054, T055, T056, T057, T113 |
| C3a | PASS | PASS | Angeforderte und beobachtete Kapazität getrennt | P/01, R/04 |
| C3b | FAIL | PASS | Kompakte KV-, Cache- und Druckbelege erhalten. Ältere Zusammenfassungen ergänzen und Konflikte markieren | R/04, R/10, T059 |
| C4 | FAIL | PASS | Gemeinsames begrenztes Budget für neue Vorlagen. Beim Start tatsächliche Reserve lesen | R/11, T063, T064 |
| C5 | FAIL | PASS | Kleine Pläne für beide Adapter wieder möglich | R/11, P7, T068, T069 |
| C6 | PASS | PASS | Effektive Überschreitung sperrt. Unbekannte Grenzen bleiben ungeprüft | P/01 |
| C7 | FAIL | PASS | PE-Produktversion gegen dokumentierte Vorlagen und Budget auch ohne zugeordnete Sitzung prüfen | R/11, Get-LaisAgentPreflight |
| C8 | PASS | PASS | Fünf begrenzte synthetische Cache-Anfragen | P/02 |
| C9 | PASS | PASS | Mehrdeutige Zeit- und Tokenbelege abgewiesen | P/02, B9 |
| C10 | PASS | PASS | Unbeobachtete Phasen und Spitzen bleiben unbekannt | P/02 |
| N1 | BLOCKED | BLOCKED | Betrieb. Separate Installationsfreigabe, Sicherung, PATH, echter Doctor und Rückkehrtest | RELEASE-CHECKLIST |
| N2 | BLOCKED | BLOCKED | Speicherlabor. Freigegebene unabhängige Volumes, Wechselmedien, gemappte Laufwerke, SMB, Zugriffssperren, Konkurrenz und Stromausfalltests | ADR 0002 |
| N3 | BLOCKED | BLOCKED | Native Integration. Freigegebene echte Agenten, beobachtete Shells, Skills, Übergabe, Dialoge und API-Zuordnung | K8 |
| N4 | BLOCKED | BLOCKED | Hardware. Freigegebene Backend-Hilfe und Version sowie Inferenz mit Messung von GPU, Kontext, RAM, VRAM, Speicherdruck und Wiederverwendung | P/01–02 |
| N5 | BLOCKED | BLOCKED | Nur optionale Qualifizierung. Separate Freigabe, festes Modell und Kontrollen, 64/96/128k-KV-Vergleiche und isolierte 1024/2048/4096-MiB-Reihe mit Speicherreserve | CONTEXT-CACHE |

## Übergang und Restrisiken

Freigegebene Installation unverändert lassen. Vor einem genehmigten Wechsel Betrieb anhalten und Starter, Kurzreferenz, Einstellungen, Katalog, Speicher, Epochen, Belege und Logs konsistent sichern. Offene Alttransfers benötigen den passenden vertrauenswürdigen Starter und Eigentümerprüfung. Kein Journal löschen oder Downgrade erzwingen. Nur zusammengehörigen Stand zurückspielen. Lokale Belege setzen vertrauenswürdigen Katalogbesitz voraus. Gleichzeitige Manipulation beider Belege, Rennen zwischen Dateiprüfungen, Stromausfall und physische Unabhängigkeit der Volumes erfordern eigene Kontrollen. PE-Metadaten und synthetische Logs belegen kein effektives natives Verhalten. Siehe [Speicherspezifikation](../specs/ARCHITECTURE-STORAGE.de.md).
