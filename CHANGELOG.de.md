# LAIS — Änderungshistorie

[English](CHANGELOG.md)

## 1.1.0 · 30.12.2026

**Begrenzte Betriebsfreigabe.** Recovery nach realem Hostneustart oder physischem Stromausfall unter Last bleibt ungeprüft (N2). [74 PASS, 0 FAIL, 5 BLOCKED](RELEASENOTES.de.md)

- [K10](docs/guides/K10.de.md) prüft OpenCode 2.x über die autorisierte CLI und bindet das Ergebnis an die Programmdatei. Bun-PE-Metadaten dienen der Diagnose.
- [K9](docs/guides/K9.de.md) legt das offizielle Windows-x64-Vulkan-Archiv b13642 fest. Alle 52 Komponentenhashes stimmen mit K8 überein. Server-Setup und Updates erfordern die geprüfte Paketidentität.
- [K8](docs/guides/K8.de.md) bindet Cache-Unterstützung an einen versionierten Katalog und den exakten lokalen Binärbestand. Explizite Null und Standardwerte sind unabhängig. Unqualifizierte Pakete bleiben gesperrt.
- K7 unterscheidet in der Backend-Hilfe zwischen Optionsspalten und umgebrochenen Verweisen. Die neue Testaufnahme erfasst auch das Schalterpaar für den Prompt-Cache und die RAM-Vorgaben. [K7-Bericht](docs/guides/K7.de.md).

- K3 sperrt offene Zielkopien auch bei Journalverlust. Die Cache-Prüfung übersah einige widersprüchliche Deklarationen. [K3-Bericht](docs/guides/K3.de.md).

- K2 entwertet Speicheraufträge vor der Bereinigung und prüft Belege bei der Veröffentlichung von Prüfsummen erneut. Beide gültigen Crush-Vorlagen erreichten den simulierten Adapter. Die Prüfung umfasst umgebrochene Backend-Hilfe. [K2-Bericht](docs/guides/K2.de.md).

- Journal- und Manifestprüfung, Laufbelege, Fehlerdiagnose, Gerätepfade, Suchfehler, Kontextgrenzen und Cache-Belege korrigiert. [Korrekturbericht und Anforderungsmatrix](docs/guides/CORRECTION.de.md).

- Umbenennen und Austragen mit Wiederherstellung nur für Metadaten sowie geprüfte Hot-zu-Warm-Kopie ergänzt.
- Geprüfte Fixture-Registrierung, unabhängige Coding-Abnahme, Nachweise in Schema 2 und lokales Werkzeuginventar ergänzt.
- Begrenzten RAM-Prompt-Cache und fünf synthetische Cache-Proben ergänzt. Prüfung der übergeordneten Pfade für Windows-Trennzeichen korrigiert. Siehe [Umstieg und Grenzen](docs/guides/CANDIDATE.de.md).

## 1.0.1 — 22.12.2026

- Dokumentationskorrektur: einheitliche englische und deutsche Fassungen
  der gepflegten Dokumente und vollständigen Handbücher (Markdown/PDF),
  klar getrennte zweisprachige installierte Kurzreferenz.
- Sprachkonventionen, Dokumentationsindex und Querverweise vereinheitlicht.
- Nur drei Versionskennungen im Starter geändert. Keine Änderungen an
  Laufzeit, Schema, CLI-Verhalten, Tests, Storage-Policy oder Agenten.
  Deutsche Konsolenausgabe erhalten.
- Siehe [Release-Hinweise](RELEASENOTES.de.md) und [Teststatus](docs/TESTSTATUS.de.md).

## 1.0.0 — 22.12.2026

- RC4 funktional eingefroren; nur Versionskennungen und Dokumentation
  auf 1.0.0 gesetzt.
- Native RC4-Abnahme: Selftest Exit 0 (81 A/B, 110 C in 17 Szenarien,
  36 Recovery, 25 CLI-Listen), Doctor und Inferenz-Smoke-Test erfolgreich.
  Produktive Archivprüfungen Qwen4 und Whisper bestätigt.
- Vollständige Offline-Entwicklungsprüfung 1.0.0 erfolgreich, Baseline-
  Vergleich bis auf Versionsbanner identisch.
- Deutsche Anwenderhandbuch-Textausgabe in Markdown und PDF, kompakte
  Kurzreferenz und bereinigtes Release-Paket. Bildausgabe später.
- Kein Schemawechsel, kein neuer Laufzeitbestandteil, keine Feature-Erweiterung.
  Siehe [Teststatus](docs/TESTSTATUS.de.md) und [Release-Hinweise](RELEASENOTES.de.md).

Die nachfolgenden historischen Einträge dokumentieren den jeweiligen
damaligen Entwicklungsstand. Ältere Berichte und Rohlogs, auf die sie
verweisen, verbleiben im privaten Entwicklungsarchiv.

## 1.0.0-rc4 — 22.12.2026

- Selftest: nummerierte Storage-Szenarien, Manifestuebersicht und Bundle-Groessen; erwartete Negativtests ohne wiederholte Transfermeldungen. Alle Testbedingungen und produktive Storage-Logik unveraendert.
- Linux-Selftests und unabhaengige Ausgabekontrolle PASS; native RC4-Abnahme offen.

## 1.0.0-rc3 — 22.12.2026

- Interaktive Hash-/Kopierfortschritte aktualisieren eine einzige Zeile je Datei; Flush und Abschluss nutzen dieselbe Zeile. Logs: Zwischenstand alle zehn Sekunden. Keine Storage-Logikaenderung.
- Vollstaendige Linux-Selftests und Pseudoterminal-Test erfolgreich, native RC3-Abnahme offen.

## 1.0.0-rc2 — 22.12.2026

- Dateiweise Fortschrittsanzeige fuer Storage-Kopien und SHA-256-Pruefungen, einschliesslich vorhandener Cold-Kopien, Paket- und EXE-Hashes. Keine Aenderung an Policy, Lock, Recovery oder Datenformat.
- Phasenmeldungen fuer Staging, Publikation, ZIP-Entpacken, API- und Release-Abrufe.
- Neue Progress-Regressionen und vollstaendige Linux-Suite; native Abnahme offen. Siehe V1-RC2-REPORT.md.

## 1.0.0-rc1 — 22.12.2026

- Nativer RC5-Storage-Lifecycle abgenommen. Produktive Qwen4/Whisper-Adoption und Warm-Hashes erfolgreich.

- Doppelpunkt als alternativer Listentrenner für Aliases, Tierlisten und GPU-Auswahl; gültige Kommalisten weiterhin unterstützt.

- 25 zusätzliche CLI-Listen-Tests, vollständiger Linux-Selftest PASS; native Release-Abnahme offen.

- Keine Änderung an Storage-Algorithmen, Konfigurationsschema oder Modellruntime. Siehe V1-RC1-REPORT.md.

## 0.6.0-rc5 — CLI-Bugfix (22.12.2026)

- Fehlender Standardwert für --recover bei Sync und Reclaim behoben. Parser initialisiert alle neuen Storage-Schalter typisiert.

- Native RC4: 92 C-Tests erfolgreich, erster echter Transfer scheiterte am Boolean-Binding vor Schreibbeginn. Warm-Datei intakt.

- 18 zusätzliche CLI-Checks: 110 Phase-C-Prüfungen insgesamt, vollständiger Selftest Exit 0 unter Linux. Native RC5-Abnahme offen.

- Siehe RC5-REPORT.md.

## 0.6.0-rc4 — Phase C/D Candidate (22.12.2026)

- RC3-Selftests auf dem Windows-Zielsystem aus PS 5.1/7 erfolgreich.
- Explizite Cold-Adoption, Archive/Pull/Promotion, sichere manifestbasierte
  Staging-Transaktionen, Pending/Recovery, Sidecar-Publikation, Freiplatz.
- Adaptive lokale Promotion und expliziter Reclaim mit beobachteter Residenz,
  Idle-Schwelle, unabhängigem frisch verifiziertem Backup und Run-Locks.
  Kein Auto-Reclaim beim Start, keine Cold-Löschung, kein NAS beim Plan.
- Linux-PowerShell: 92 Phase-C-Regressionsprüfungen, 82 A/B- und 36
  Recovery-Fälle plus bestehende Tests PASS. Native RC4-Abnahme steht aus.
- Siehe PHASE-C-REPORT.md und NATIVE-RC4-ABNAHME.md.

## 0.6.0-rc3 — Phase A/B Candidate (21./22.12.2026)

- PowerShell 7 → CMD → Windows PowerShell 5.1: prozesslokaler PSModulePath-Reset.
- In-place Registrierung/Adoption, striktes Manifest mit Länge, SHA-256 und Rollen,
  explizite lokale Bundle-Verifikation, atomare JSON-Publikation und exklusiver Lock.
- Stabile IDs/Aliases inklusive Qwen4/MTP; bekannte Legacy- und lokale Modelle,
  Whisper separat. Keine stillen Fallbacks bei verwalteten Quellen.
- Lokale Hot-/Warm-Auflösung mit beweglichem Marker, Degraded Mode,
  explizites Runtime-Tier; Cold nie implizit kontaktiert.
- Nutzungsbelege mit Prozess-/API-Readiness, LFU/LRU- und Platzplanung.
  Keine echte Migration, Promotion, Eviction oder Sync-Ausführung.
- PowerShell-7.4.19/Linux: 82 neue A/B-Fälle plus 36 Recovery-Fälle und
  sämtliche bisherigen Tests bestanden; native Windows-Abnahme ausstehend.
- Siehe PHASE-B-REPORT.md und MIGRATION-ABNAHME.md. Nicht Stable.

<!-- Historical changelog continued. -->

## 0.5.0-rc2 — 2026-12-20 (Windows-Testkandidat)

- BUG-001: Apogee-SemVer mit Build-Metadaten wird für den Release-Vergleich auf den Basis-Tag normalisiert. Reale Ausgabe `apogee version v0.41.0+6124.gb370a6e08f42` ergibt `v0.41.0`. Ungültige Suffixe, Pre-Release-Versionen oder widersprüchliche Basisversionen bleiben abgewiesen. Versionsparser der anderen Werkzeuge unverändert.
- BUG-002: `update --check` prüft die übrigen Komponenten auch nach einem komponentenspezifischen Versions- oder Metadatenfehler. Warnung und aggregierter Exitcode 1; echte Updates bleiben bei Fehlern fail-fast. Kein automatischer Download oder Austausch durch die reine Prüfung.
- Entwicklungsprüfung: vollständiger Selftest inkl. realer Windows-Ausgabe als Fixture, negativer Parser-Fälle, Offline-Check-Fehlerisolation sowie realer Linux-Stub-Versionsprozess. Test mit simuliertem Fehler im echten Update-Pfad bestätigt unveränderten Abbruch. Native Installation beider neuen Agenten durch den Anwender nachgewiesen; RC2-Windows-Nachprüfung und Coding-Abnahmen offen.
- Bestehende Tool-Pins, Inferenz-, Download-, Agentenstart- und Rollback-Funktionen unverändert.

## 0.5.0 — 2026-12-19 (Windows-Testkandidat)

- Agentenregister: OpenCode, Apogee und Crush, Tools-Ordner vor PATH, externe EXE nur mit Zustimmung starten, unveränderte Standardwahl OpenCode. `agents`, `agent [name] --plan`, `init [name]`, `chat --plan` und `chat`.
- OpenCode behält --standalone; Apogee erhält expliziten Loopback-Endpunkt und Modellalias im Ask-Before-Modus; Crush läuft mit CRUSH_CLIENT_SERVER=0 und lokal erzeugter Konfiguration. Temporäre Umgebungswerte zurücksetzen. Nur Beobachtung neu sichtbarer Prozesse, kein pauschales taskkill.
- Optionale Agentensetup-/Updatepakete: bestätigte Release-Metadaten, exakte Assetnamen, SHA-256 und bisherige Update-Rollback-Logik. Bestehende Pins bleiben unverändert. PATH-Installationen werden nicht aktualisiert.
- C89-Benchmark akzeptiert --agent und protokolliert Agentenauswahl, EXE und relevante lokale Konfigurationsdateien; bestehender unabhängiger C89-Abnahmepfad unverändert.
- AGENT-MATRIX.md vergleicht dokumentierte Funktionen und Lizenzen und skizziert eine getrennte Recherchefähigkeit. Eingebettete Browser-Chat-Oberfläche ist ansprechbar, aber kein Suchanbieter eingerichtet.
- Anwender meldet llama.cpp-Update und Fortschrittsanzeige für 0.4 als abgeschlossen/verifiziert. Entwicklungsprüfung 0.5: PowerShell-Parser und vollständiger Selbsttest PASS, drei native Stub-Starts und Konfiguration/Plan/Umgebungsrestauration PASS, acht kritische Funktionen gegenüber 0.4.0-rc unverändert. Windows-Abnahme der neuen Agentenpfade offen.

## 0.4.0 — 2026-12-18 (Windows-Testkandidat)

- Eigene kompakte Fortschrittsanzeige für bestätigte Archivdownloads bei setup und update: tatsächlich geschriebene MiB, erwartete MiB, Prozent und durchschnittliche Transferrate. Aktualisierung in ausreichend breiter interaktiver Konsole etwa einmal pro Sekunde, sonst normale Zeilen etwa alle fünf Sekunden; Start/Ende separat. Kein blaues PowerShell-Overlay.
- Streamender HTTPS-Download mit begrenzten, vor dem Abruf geprüften GitHub/GitHubusercontent-Weiterleitungen, Verbindungs-/Lesezeitlimits und Größenkontrolle auch während der Übertragung. Keine Annahme eines vorhandenen HTTP Content-Length. Keine vorzeitige Erfolgsmeldung bei Überlänge, unvollständiger Übertragung oder Fehler. ZIP-SHA-256, Layoutprüfung, Zustimmungen, Sicherung und Austausch bleiben verbindlich.
- Entwicklungsprüfungen erfolgreich (PS7/Linux, reine Stream-/Redirect-Fixtures, vollständiger simulierter Update-Ablauf, neun unveränderte native argv-Kombinationen). Die native Windows-Abnahme des neuen Transports sowie der Abschluss des llama.cpp-Updates bleiben offen. Setup-Pins bleiben auf dem zuletzt vollständig abgenommenen Stand.

## 0.3.5 — 2026-12-18 (Windows-Testkandidat)

- RC2: Native Download-Fortschrittsanzeige gezielt während bestätigter Setup-/Update-Archivdownloads aktiviert; nach Erfolg oder Fehler bisherige Vorgabe wiederhergestellt. Explizite CLI-Phasen für Download, SHA-256, Entpacken, Austausch und Versionsprüfung. Bewährter Downloadtransport, Prüfungen und Setup-Pins bleiben unverändert.
- RC1: Native Windows-Abnahme der Offline-Vorschau, der GitHub-Abfrage und des OpenCode-Austauschs v2.5.1 → v2.6.4 erfolgreich; laufende OpenCode-Prozesse blockierten das Update korrekt. Die erneute Versionsabfrage ergab v2.6.4 und kein neueres passendes Release. llama.cpp-Update und native Anzeigeprüfung noch offen.
- `update [llama|opencode] [--check|--plan]`: getrennte Offline-Vorschau, bestätigter Release-Metadatenabruf und bestätigter Austausch pro Werkzeug. Echte CLI-Versionsprüfung mit Zeitlimit; nummerierte llama.cpp-Prereleases und stabile OpenCode-v2-Releases, keine Downgrades, keine automatische Installation fehlender Programme.
- Bisherige Setup-Pins und Setup-Verhalten bleiben unverändert. Neuere Werkzeuge werden erst nach erfolgreicher Archivgrößen-, SHA-256-, Layout- und Versionsprüfung übernommen.
- Prozessprüfung, Update-Mutex, erneuter Hashvergleich des bisherigen EXE, eindeutige Sicherungsnamen, vollständige Vulkan-Ordnersicherung und Rücktauschversuch bei abgefangenen Fehlern. Keine automatische Beendigung laufender Server/Agenten. Abrupter Abbruch kann manuelle Wiederherstellung erfordern.
- Lokale Begin-/Ergebnisprotokolle mit Versions-, Archiv-, EXE- und Sicherungsdaten. Kein Eingriff in Modelle, Projektkonfiguration, PATH oder gespeicherten Tools-Pfad.
- Entwicklungstests (PowerShell 7 auf Linux): vollständiger Selbsttest, simulierte GitHub-/Download-/Installationsabläufe inklusive Rücktausch, SHA-256-Fehler, Abbruch, gleicher/älterer Version und laufendem Prozess; neun bestehende Startparameterkombinationen exakt unverändert. Native Windows-Abnahme steht aus; siehe TESTSTATUS.md.

## 0.3.4 — 2026-12-18 (Wartungsrelease, intern abgenommen)

- `start` und `doctor` akzeptieren `--load-mode auto|none`; ohne Option bleiben native Argumente und geerbte Umgebung unverändert. Expliziter CLI-Wert verdrängt die entsprechende Umgebungsvariable ausschließlich für den nativen Prozess. Kein automatischer Moduswechsel, keine Installation, keine Änderung der bisherigen Profile, Modell-/KV-/Sampling-Parameter, Tool-Pins oder Projektkonfiguration.
- Start- und Doctor-Ausgabe trennen gewünschte, dokumentierte und native Ladebelege. Begrenzte mmap-/Lazy-/Prefetch-Logauswertung zusätzlich zu den bisherigen Pufferbelegen. Alter Logbestand bleibt lesbar; fehlender Startmodus wird nicht nachträglich erfunden.
- `session.json` und zugeordnete `bench`-Protokolle erfassen Modus und Quelle; bei unbekannter/fremder Sitzung kein behaupteter Modus. Unbekannte Umgebungswerte werden nicht ausgegeben.
- Windows-v0.3.3-A/B/A-Messung mit temporärem nativen Lademodus: 0,70/15,20/0,32 GiB verfügbarer System-RAM nach API-Test, unveränderte GPU-Platzierung. Qwen4 mit MTP, none: 14,60 GiB verfügbar nach erfolgreichem C89-Benchmark, TTCS 203,73 s. Messergebnisse sind systemspezifisch und nicht gleichbedeutend mit einer nativen v0.3.4-Abnahme.
- Offline-Selbsttest, Vergleich bestehender nativer argv, simulierte Kindprozess-/Umgebungs-/Benchmarkprüfungen sowie bisherige Logfikstur erfolgreich unter PowerShell 7.4.19. Native Windows-CMD-/PowerShell-5.1-Abnahme am 18.12.2026 bestanden: explizites none mit MTP, Selbsttest, zugeordneter Listener, API-Tooltest, load_mode-Metadaten im Ergebnis-JSON. Die unabhängige C89-Abnahme betrifft den vorherigen v0.3.3-Lauf mit derselben Konfiguration.
- Formales Release aus der abgenommenen Fassung: Copyright-Vermerke korrigiert; Programmlogik und ISC-Lizenzbedingungen unverändert. Dokumentation und GitHub-Vorbereitung aktualisiert. Frühe 0.x-Version, keine allgemeine Sicherheits-, Hardware- oder Produktionsfreigabe.

## 0.3.3 — 2026-12-18 (Wartungs-Testkandidat)

- Vollständige erfasste native Ausgaben weiterhin in server.log; kompakte Konsolenausgabe als Standard (auch bei --verbose). Angezeigte Warnungen/Fehler, Startmeldungen, CPU-Puffer-Fallbacks und native Timing-Zeilen; lange Zeilen nur am Bildschirm gekürzt.
- Beim Listening-Signal strukturierte Startdiagnose mit getrennten Fit-/Ist-Puffern, Layer-Offloads, GPU-/Host-Speicher und CPU-Fallbacks; startup.json als maschinenlesbarer Beleg. Kein Ready-/CPU-Compute-Nachweis allein aus Puffern. Teilbericht bei Startfehler.
- --raw-log stellt ungefilterte Konsolenausgabe wieder her, ohne native Startargumente oder --verbose zu ändern. Sitzungsmetadaten enthalten den Konsolenmodus. Doctor kann die kompakt erfassten Belege aus startup.json nutzen; alte Sitzungen weiterhin lesbar.
- Echte frühere Windows-Logfikstur und simulierte native Starts erfolgreich geprüft. Windows-Abnahme der neuen Version offen.

## 0.3.2 — 2026-12-18 (Wartungs-Testkandidat)

- Modellquelle: erwartete lokale GGUFs unter `models` haben Vorrang. Unvollständige oder leere lokale Dateisätze führen zum Abbruch; kein stiller Cache-Ersatz.
- `--hf-cache` erhält den bisherigen Repository-Start offline. Ohne lokale Hauptdatei bleibt bei bekannten Repositorys der Cache als Offline-Quelle verfügbar. Fehlender/leerer Cache wird vor dem Inferenzstart gemeldet; vorhandener Cache bleibt unvalidiert.
- `--local` erzwingt lokale Dateien, `--download` bleibt ausdrücklich bestätigungspflichtiger Repository-Bezug. Setup benötigt keinen HF-Cache; bestehende Dateien und Verzeichnisse bleiben erhalten.
- Einheitliche Auswahl für Start, Vorschau, Doctor und Sitzungsmetadaten. Lokaler Start setzt keine HF-Cache-Umgebungsvariablen. MTP-Draft wird bei lokaler Auswahl mitgeprüft.
- Unveränderte GPU-/Sampling-/Kontext-/Tool-Pins. Bestehende und neue Selbsttests sowie native argv-Vergleiche und simulierter Prozessstart bestanden unter PowerShell 7.4.19. Windows-Abnahme offen.

## 0.3.1 — 2026-12-16 (Wartungs-Release-Kandidat)

- `start ... --verbose` ergänzt ausschließlich die nachgewiesene native Logstufe `-lv 5`. Keine Änderung normaler Startargumente; doctor akzeptiert den Schalter als Vorschau.
- Auswertung des vollständigen geladenen `status_change`-Snapshots aus llama.cpp-Logs (gerätespezifische Modell-/Kontext-/Compute-Bytes und Host). Unterstützt begrenzt umgebrochene JSON-Zeilen; unvollständige Daten werden nicht als Speicherbeleg übernommen.
- Fit-Prognose strikt von tatsächlichen Startpuffern getrennt. RS-/KV-/CPU-Puffer, CPU-Puffer-Fallback und mehrere Layer-Offload-Berichte werden einzeln ausgewiesen; keine doppelte Aggregation.
- Native Modelllade- und Listening-Zeiten, internes Modell-Warm-up und native CORS/API-Schlüssel-Warnung erkannt. Alte Listening-Logvariante bleibt kompatibel.
- Bei bekannt fehlendem Listener keine unnötige HTTP-Abfrage mehr. Bei unbekanntem Zustand bleibt die API-Prüfung möglich.
- Klare Unterscheidung zwischen PE-Metadaten und via `doctor --agent-version` ermittelter Programmversion.
- API-Benchmark: neue Prompt-Tokenzahl und generierte Tokenzahl aus vorhandenen nativen Timing-Feldern, numerisch (null bei fehlenden Angaben, 0 bleibt 0); lesbare Tokenraten.
- Cold-Benchmark wird zusätzlich bei im Sitzungslog beobachteten früheren Client-Inferenzen verweigert; weiterhin kein Beweis eines kalten OS-Caches.
- Bestehende Referenz-/Testabnahmelogik und CLI/Tool-Pins bleiben unverändert. Keine automatische Installation, Reparatur, Netzwerkfreigabe oder Authentifizierungsänderung.

Prüfstatus: reale Windows-v0.3-Mobile-Logs bestätigen 33/33 Layer auf Vulkan1 und Tool Calling; v0.3.1-Parser erfolgreich gegen diese Logs geprüft. Die ausgeführte v0.3.1-Entwicklung verwendet die vorhandene PowerShell-7-Testumgebung, keine neue native Windows- oder TTCS-Abnahme. Siehe TESTSTATUS.md.

## 0.3 — 2026-12-16 (Release-Kandidat)

### Ergänzt

- `models`: integrierte Modellkennungen und lokales GGUF-Inventar.
- Modelloverride pro Start, lokale Inkling-2-Mini-Unterstützung, beliebige einfache GGUF-Dateinamen und Prüfung klassischer GGUF-Splits. Hardwareprofil und Modellwahl bleiben getrennt.
- Explizite Kontext-, KV-Cache-, Sampling- und Reasoning-Parameter; bestehende Profilvoreinstellungen unverändert.
- `doctor`: Vulkan-Enumeration, passive Werkzeugversionen/Hash bzw. optionaler Agenten-Versionsaufruf, gewünschte Startparameter, lokale API-/CORS-/Listener-Prüfung, Puffer- und Fehlerbelege, RAM-Momentaufnahme und Projektprüfung.
- Eigenes Serverprotokoll pro Start mit Startparametern, EXE-Hash, Modellinformationen, UTC-Ausgaben, Listening-/Ready-Signal und Exitstatus, soweit erfassbar.
- `bench api`: zweirundiger Tool-Calling-Benchmark mit expliziter Cacheklasse, getrenntem Aufwärmlauf, Token-/Timing-Feldern und JSON-Protokoll.
- `bench coding`: interaktive OpenCode-Ausführung und unabhängige C89-Abnahme in den vier Vergleichsordnern, strikte GCC-Flags, Bytevergleich und Hashes, TTCS nur bei belegtem Erfolg. Korrekturversuche/Eingriffe als Selbstauskunft.
- Erweiterte Offline-Selbsttests, dokumentierte Freigabekriterien und Grenzen.

### Geändert

- OpenCode startet mit `--standalone`; keine Änderung globaler Konfigurationen. Lokale Konfiguration und Loopback werden vor dem Agentenstart geprüft. Fremde/mehrdeutige Konfigurationen werden nicht stillschweigend übernommen.
- Serverstart verweigert belegten Port 8080; keine automatischen Neustarts oder GPU-Fallbacks.
- LAIS-eigene API-Aufrufe verwenden direkten lokalen HTTP-Zugriff ohne Proxy/Redirect. API-Antworten und Fehler werden explizit geprüft.
- Bei frei gewähltem kleinen Kontext verkleinert die Projektvorlage die Ausgabegrenze; 32K/64K bleiben unverändert.
- Argumentlimit im CMD-Wrapper von 20 auf 40 erhöht.
- Keine API-Schlüssel-Pflicht oder CORS-Erzwingung eingeführt; bestehende lokale API bleibt kompatibel. Die Sicherheitsgrenzen sind ausdrücklich dokumentiert.

### Beibehalten

- Eine CMD-Datei, eingebettetes Windows PowerShell 5.1, ISC-Lizenz, Vulkan-Backend, vorliegende Tools-Pins, bestätigungspflichtige Downloads, Offline-Modellbezug als Standard.
- Bestehende Befehle und Profile `dual`, `solo`, `dense`, `mobil`, bestehende Modell-/MTP-/Cache-Voreinstellungen und Installation mit Sicherung vor Austausch.
- Vorhandene OpenCode-Konfigurationen werden nicht überschrieben; keine Änderung von PATH, Registry oder globalen Richtlinien.
- Alle v0.2-Selbsttestfälle beibehalten; acht beispielhafte alte Aufrufe liefern nachweislich identische native Argumentlisten.

### Bekannte Grenzen und Freigabekriterien

- Neue Windows-/Vulkan-/eGPU-/OpenCode-2-Laufpfade noch nicht auf dem Blade freigegeben.
- Keine belastbare Aussage zur Intel-iGPU-Auslastung oder zu Inkling-Performance.
- Kein garantierter kalter OS-Cache, keine lückenlose GPU-Telemetrie, keine VRAM-Peakmessung; Tool-Calling und TTCS sind unterschiedliche Benchmarks.
- Kein Betriebssystem-Sandboxing oder automatisches Erstellen von API-Credentials; CORS/Authentifizierung werden diagnostiziert, nicht universell erzwungen.
- Kein unbeaufsichtigter Agentenlauf oder automatisiertes Auslesen seines TUI-Transkripts. Keine neuen Modell-/Tool-Downloads in dieser Entwicklungsrunde.
- Siehe `TESTSTATUS.md` für genaue Belege und offene Tests.

## 0.2 — 2026-12-16

Verbindlicher Ausgangsstand: zentraler Vulkan-Server mit Hardwareprofilen und lokalem Modellcache, optionale OpenCode CLI, gepinnte Release-Archive, bestätigungspflichtige Downloads samt SHA-256-Prüfung, Projektvorlage und zweirundiger Tool-Test. Praktische Windows-Inferenz- und C89-Ergebnisse wurden vom Projekt bereitgestellt; keine erneute Messung in der v0.3-Entwicklung.
