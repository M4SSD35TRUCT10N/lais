# LAIS — Roadmap

[English](ROADMAP.md)

## 1.0.0 — Ausgangsstand

Lokale Inferenz und Browser-Chat, optionale Coding-Agenten, Modellkatalog
und explizite dreistufige Speicherwartung. Funktionsumfang eingefroren.
Siehe [Release-Hinweise](RELEASENOTES.de.md), [Teststatus](docs/TESTSTATUS.de.md).

## 1.0-Wartung

- Reproduzierbare Fehler korrigieren, bestehende Konfigurationsformate erhalten.
- Dokumentation auf Deutsch und Englisch gemeinsam pflegen, einschließlich
  späterer Original-Windows-Screenshots. 1.0.1 korrigiert die Sprachtrennung.
- Validierung auf unterstützter Hardware und Backend-/Agentenversionen
  bei verfügbaren Nachweisen erweitern.

Künftige Funktionen und Architekturänderungen erfordern eine freigegebene
Spezifikation und einen eigenen Meilenstein. Keine verbindlichen Termine
oder Kompatibilitätszusagen über das dokumentierte Release hinaus.

## 1.1.0 — begrenzte Freigabe

- Deregistrieren und kanonische ID umbenennen (nur Metadaten); explizite verifizierte Hot-zu-Warm-Kopie.
- [Implementierungsauftrag für Agenten](docs/agents/LAIS-1.1-STORAGE-LIFECYCLE-TASK.de.md) — CLI-Vertrag, Sicherheit, Recovery und Abnahmekriterien.
- [Konfigurierbare Coding-Benchmark-Fixtures](docs/agents/LAIS-1.1-BENCHMARK-FIXTURES-TASK.de.md) — vom Eigentümer konfigurierbare Referenz- und Arbeitsverzeichnisse bei unveränderten Integritäts- und Abnahmeschutzmaßnahmen; [probe-c89-Quell-Fixture](fixtures/probe-c89/README.de.md) mit 1.1.0 ausliefern.
- [Coding-Benchmark-Nachweise und Kompatibilitätsdiagnose](docs/agents/LAIS-1.1-BENCHMARK-EVIDENCE-TASK.de.md) — autonome Iterationen, menschliche Eingriffe und Freigaben trennen; erlaubten Änderungsumfang unabhängig prüfen und Backend-/Agentenfehler klassifizieren.
- [Ausführungsfähigkeiten und Shell-Vorabprüfung](docs/agents/LAIS-1.1-EXECUTION-CAPABILITIES-TASK.de.md) — tatsächliche Launcher-/Toolumgebung ermitteln, begrenzte Capability-Nachweise an Agenten übergeben; fehlende Tools und Shell-Konflikte klassifizieren, geladene Skills von installierten unterscheiden. Keine Rechteerweiterung oder automatische Toolinstallation.
- [Kontext- und Cache-Profile](docs/agents/LAIS-1.1-CONTEXT-CACHE-TASK.de.md) — effektive Grenzen, begrenzter RAM-Prompt-Cache, getrennte Messung von Prefill/Verdichtung/Neulesen, 128k-Evaluierung, kein automatischer Disk-Cache oder stiller Fallback.
- **Abgeschlossener lokaler Coding-Vergleich (2026-12-24):** verlässliche Unterstützung allgemeiner Modelle und reproduzierbare Inferenz im untersuchten Labor gegenüber zusätzlichen spezialisierten Coding-Modellen priorisieren. Kein vierter Wiederholungslauf derselben komplexen Aufgabe; keine Änderung des Default-Modells oder pauschale Modellqualitätsaussage. Begrenzte Fortsetzungsdiagnose und unabhängige Kaltabnahme übernehmen, nicht die fehlgeschlagenen Implementierungen. Weitere Kontext-/Profilqualifizierung optional, gesondert freizugeben; siehe verlinkte Nachweis-, Capability- und Kontext-Aufträge.
- **Begrenzte Betriebsfreigabe.** Recovery nach realem Hostneustart oder physischem Stromausfall unter Last bleibt ungeprüft (N2). [F1a, E12, K8, N2, N5](RELEASENOTES.de.md).

## Nach 1.1.0 — zurückgestellte Forschung: Colibrì (2026-12-25)

**Status:** zurückgestellt; kein Implementierungsauftrag, Release-Kriterium
oder Kompatibilitätsversprechen. Zuerst die unabhängige Abnahme und den
Abschluss von 1.1.0 durchführen. Keine Änderung seines Funktionsumfangs,
Kandidaten, seiner Fixtures oder Abnahmekriterien. Forschung erst nach
ausdrücklicher Freigabe beginnen.

- [Colibrì](https://justvugg.github.io/colibri/)
  ([Quellcode](https://github.com/JustVugg/colibri), Apache-2.0) als optionales
  Inferenz-Backend neben llama.cpp untersuchen, nicht als Ersatz für LAIS.
  Seine Platzierung von Experten in VRAM/RAM/NVMe unterscheidet sich vom
  persistenten Hot/Warm/Cold-Modelllebenszyklus von LAIS und DARF dessen
  Speicherschutzmaßnahmen NICHT umgehen.
- In einem isolierten Labor Engine-Versionen und Modellprüfsummen fixieren.
  Dasselbe unterstützte Qwen4-GGUF mit gleicher Quantisierung gegen llama.cpp
  vergleichen; Prompts, Kontext, Sampling, Ausgabelimits, Cache-Zustand und
  MTP-Einstellungen angleichen. CPU, AMD Vulkan (einschließlich RX 6900 XT
  als eGPU), NVIDIA Vulkan und CUDA, hybride CPU/GPU-Inferenz und Multi-GPU
  nur bei entsprechender Unterstützung messen; tatsächliche Gerätewahl,
  Transferaufwand und CPU-Fallback prüfen. Ein größeres MoE-Modell mit
  kontrolliertem NVMe-Streaming und verteilte Experten-Worker sind getrennte,
  optionale Forschungsfälle, keine Voraussetzungen.
- Kalt-/Warmstart, Prefill/Decode, TTFT, TTCS mit unabhängig geprüfter
  Korrektheit, Spitzenbelegung von RAM/VRAM, Speicher-I/O und Cache-Trefferraten,
  Langkontext- und Neustartverhalten, Wiederholungen und Roh-Nachweise erfassen.
  Nicht unterstützte oder blockierte Kombinationen ausdrücklich kennzeichnen.
  Numerische Abweichungen unabhängig prüfen; Durchsatz allein belegt keinen
  Mehrwert.
- Hardwareabhängige Ressourcenplanung, messwertgestütztes Tuning,
  versionierte hardware-/modell-/backendbezogene Profile, Experten-Caching
  und Prefetch sowie überlappende CPU-/GPU-/SSD-Arbeit untersuchen.
  Mehrere unabhängige NVMe-Laufwerke und KV-Cache-Wiederverwendung evaluieren.
  Eine separate backendunabhängige Planungs-/Tuning-Spezifikation auch dann
  erwägen, wenn Colibrì nicht übernommen wird.
- Produktives LAIS bleibt lokal und abhängigkeitsfrei innerhalb seiner
  bestehenden Laufzeitvorgaben. Der C-Inferenzkern belegt keine ISO-C89-
  Kompatibilität; der Python-Launcher bzw. das Gateway erfüllen nicht die
  LAIS-Vorgaben. Kein Python, Node.js/npm, keine automatischen Installationen
  oder Downloads, keine neuen Standarddienste oder stillen Änderungen von
  Präzision bzw. Routing einführen. Vor Übernahme Quellcode- und Modelllizenzen
  prüfen.
- Reproduzierbaren Vergleichsbericht und ausdrückliche GO-/NO-GO-Empfehlung
  liefern. Nur nachgewiesener Mehrwert und eine gesondert freigegebene
  Architekturentscheidung dürfen einen optionalen nativen Adapter oder
  eine Implementierung autorisieren. Kein vollständiger Rewrite der
  Inferenz-Engine vorgesehen.

Forschungsreferenzen: [Tuning und Platzierung](https://github.com/JustVugg/colibri/blob/main/docs/tuning.md),
[Benchmark-Protokoll](https://github.com/JustVugg/colibri/blob/main/docs/benchmarking.md),
[Cluster-Modus](https://github.com/JustVugg/colibri/blob/main/docs/cluster.md).

## Nach 1.1.0 — maschinenlesbare Capability-Verträge (2026-12-30)

**Offener Backlog.** Diese Anforderungen präzisieren den Vorschlag vom
25.12.2026. Die Umsetzung erfordert eine gesonderte Architekturentscheidung
und einen freigegebenen Meilenstein. Launcher, C2-Abnahmekriterien,
Gates N1–N4 und die begrenzte Betriebsfreigabe für 1.1.0 bleiben unverändert.
N2 bleibt offen.

Synthetische Abnahmetests für 1.1.0 zeigten, wie Aliase, Zeilenumbrüche,
Optionsverweise in Klammern, widersprüchliche Deklarationen und Negationen
die Backend-Hilfe mehrdeutig machen können. Die Tests haben keinen Fehler
eines installierten Backends nachgewiesen.

- Entscheidungen MÜSSEN versionierte, größenbegrenzte INI-Capability-Profile
  verwenden. Qualifizierte Backend- und Versionsadapter dürfen verifizierte,
  strukturierte Nachweise liefern. Hilfetexte dürfen Diagnosen ergänzen.
  Ihre freie Interpretation DARF weder Berechtigungen erteilen noch
  Unterstützung nachweisen.
- Der LAIS-Updatepfad MUSS INI-Profile automatisch migrieren. Vor der
  Verwendung die Integrität des Updates und der Migrationsregeln prüfen.
  Quellschema validieren, Originalbytes und Benutzereinstellungen sichern
  und das vorbereitete Ergebnis vor der Aktivierung gegen das Zielschema
  prüfen. Bei Fehler oder Unterbrechung die letzte verifizierte Fassung
  erhalten oder wiederherstellen. Upgrade, Wiederholung, Manipulation,
  Unterbrechung und bytegenaues Rollback testen.
- Die deklarierten Typen aller externen Metadaten vor der Verwendung prüfen.
  Typabweichungen ohne automatische Konvertierung ablehnen, auch Zeichenketten
  als Zahlen oder Wahrheitswerte. Fehlende Werte, Nullwerte und unerwartete
  Arrays oder Objekte testen.
- Strikte Grammatik, Kodierung, Längen- und Zahlengrenzen, Pflichtfelder,
  eindeutige Schlüssel/Abschnitte, kanonische Serialisierung, enumerierte
  Zustände (SUPPORTED, UNSUPPORTED, UNKNOWN), typisierte Wertebereiche und
  explizite Bedeutung von Null-/Deaktivierungswerten spezifizieren.
  Ungültige, fehlende, veraltete, widersprüchliche oder mehrdeutige
  Pflichtevidenz ablehnen. Stille Defaults, Trunkierungen, Fallbacks und
  teilweise Hochstufung von Fähigkeiten ausschließen.
- Capability-Evidenz an die tatsächliche Executable-Identität (aufgelöster
  Pfad, Version/Build und gegebenenfalls Integritätshash), Backend/Gerät,
  Adapter-/Schema-Revision, Qualifikationsherkunft und effektive Einstellungen
  binden. Benutzereingaben beschreiben die Sollkonfiguration und können
  keine Unterstützung nachweisen. Bei Identitäts- oder Konfigurationsänderungen
  die Nachweise verwerfen.
  Neuentdeckung nur lesend und soweit erforderlich separat autorisiert.
  Fähigkeit, Berechtigung und tatsächlichen Laufzeiterfolg getrennt behandeln.
- ISO C89 als Grundlage deterministischer Funktionsverträge verwenden.
  Parsing, Validierung, Fähigkeitsermittlung, Planung und Ausführung trennen.
  Für jede Funktion Eingaben, Ausgaben, Grenzen, Fehlercodes, Besitzregeln und
  Seiteneffekte festlegen. Validierung und Entscheidung DÜRFEN KEINE Prozess-
  oder Speicheränderungen auslösen. Bei gleichen Nachweisen MÜSSEN `start`,
  `doctor` und `devices` denselben Capability-Status mit derselben Begründung
  liefern. Die Ausführung erfordert einen validierten Plan und eine
  unabhängige Freigabe.
- Nach 1.1.0 eine ISO-C89-Single-Binary-Implementierung oder kleine gemeinsam
  nutzbare C89-Komponente evaluieren, ohne den laufenden Launcher zu ändern
  oder Python-/Node-/Paketmanager-Abhängigkeiten einzuführen. Sicherheit
  anhand des formalen Vertrags und durch Tests seiner Invarianten prüfen.
  CLI-/Konfigurationskompatibilität und
  Storage-/Recovery-Invarianten erhalten.
- Die vorgeschlagenen Abnahmetests erfordern reale lesende Identitäts- und Capability-Evidenz,
  positive/negative/Grenzfall-Fixtures, Schema-Roundtrips, Duplikate/Unbekannt/
  Überlauf/Trunkierung, veraltetes oder ausgetauschtes Executable,
  widersprüchliche Evidenz sowie Formatäquivalenztests (metamorphische Tests)
  für verbleibende menschenlesbare Adapter. Fehlende Pflichtfähigkeit
  blockiert die Ausführung. Übereinstimmung aller drei Befehle und
  Seiteneffektfreiheit bei Ablehnung prüfen. Alle bisherigen Regressionen
  erhalten. Synthetische Evidenz von separat autorisierter nativer
  Qualifikation trennen. Keine produktiven Modell-, NAS-, Installations-
  oder Downloadoperationen im Rahmen dieses Entwurfs.

Versionierte Capability- und Abnahmeschnittstellen
nach dem Release mit NUNTIUS abstimmen, ohne neue Abhängigkeit oder
Vertrauensbeziehung.

## Künftige Test- und Nachweisverzeichnisse

Alle künftigen Testläufe und Nachweise MÜSSEN unter `C:\Temp\LAIS\<Version>\`
liegen. Kandidaten gehören nach `Candidates\`, unabhängige Prüfungen nach
`Reviews\`, native Abnahmen nach `Native\` und Abschlussunterlagen nach
`Closure\`. Das Projektverzeichnis `dist\` bleibt ausschließlich
Distributionsartefakten vorbehalten. Die Regel lässt bestehende Nachweise
an ihrem bisherigen Ort.

## Nach 1.1.0 — Benchmark-Nachweise nachschärfen (2026-12-30)

**Offener Backlog; ausschließlich Dokumentation.** Beim erfolgreichen
Muse-Glimmer-1.5-Lauf von probe-c89/v1 wurden zwei verbleibende
Nachweismängel festgestellt. Den abgenommenen Lauf nicht umdeuten und die
Freigabe von 1.1.0 nicht ändern. N2 bleibt offen. Umsetzung nur in einem
gesondert freigegebenen Meilenstein.

- **Agenten-Programmidentität.** Das Benchmarkfeld `agent_version`
  enthielt Bun PE ProductVersion 1.4.4, obwohl die verifizierte
  OpenCode-Programmversion 2.6.7 war. Dieselbe autoritative,
  identitätsgebundene Programmevidenz wie bei Doctor, Update und
  Agentenvorprüfung auch für Benchmark-Belege verwenden; Laufzeit-/
  Produktversion und Quelle separat erfassen. Unbekannte oder
  widersprüchliche Programmevidenz darf nicht als verifizierte
  Programmversion ausgewiesen werden. Abweichende Programm-/Laufzeitversion,
  fehlende/veraltete Evidenz, ausgetauschte EXE, Wiederholung und
  Kompatibilität historischer Schema-2-Belege testen; Originale erhalten.
- **Effektives Laufzeitprofil.** Angeforderter Kontext 16384 und Q8_0-KV
  wurden erfasst, effektiver Kontext/KV und tatsächliche Platzierung waren
  unbekannt. Native Laufzeitevidenz erfassen und an die konkrete
  Serversitzung, EXE, Modell-/Bundle-Identität und das Profil binden.
  Soll- und Istwerte für Kontext, K/V-Typen, Cache-Einstellungen,
  tatsächlich genutzte Geräte/Layer-Verteilung, CPU-Fallback und beobachteten
  RAM/VRAM trennen; Momentaufnahmen sind keine Spitzenmessungen.
  Fehlende, veraltete, mehrdeutige oder widersprüchliche Evidenz bleibt
  UNKNOWN/null mit Herkunft und Begründung. Keine Fähigkeit aus Sollwerten
  oder erfolgreicher Textantwort ableiten. Synthetische und gesondert
  autorisierte reale Starts, fehlende Logs, Prozessaustausch, Konflikte
  und Fallback testen; bestehende Benchmarkintegrität, Zeitmessung und
  Abnahmeregeln unverändert erhalten.

## 1.2.0 — Cold-Katalogregistrierung und DSpark (2027-01-01)

**Offener Backlog; ausschließlich Dokumentation.** Zielrelease 1.2.0. Umsetzung
erst nach gesondert freigegebener Spezifikation und Abnahmemeilenstein. Die
Storage-/Sicherheitsarchitektur, alle bestehenden Abnahme-Gates und die
begrenzte Betriebsfreigabe von 1.1.0 bleiben unverändert; N2 bleibt offen.
Download und Verifizierung von DeepSeek V4.1 Flash 1214 IQ2_XXS und MXFP4
stehen noch aus; keine Modell- oder Backend-Qualifikation vor Eigentümernachweis.

- **LAIS-1.2-COLD-REGISTER — explizite Erstregistrierung aus Tier 3.**
  Kontrollierte Alternative zur Erstadoption aus Tier 1/2 für vollständige,
  bereits archivierte Bundles spezifizieren, ohne Modellkopie in den lokalen
  Speicher. Pläne bleiben lokal und offline; Ausführung verlangt explizite
  Bestätigung, das konfigurierte und adoptierte Cold-Root samt Marker, eine
  ruhende Inferenzumgebung, den bestehenden exklusiven Katalog-Lock,
  vollständige Split-Dateien, strikte Manifest-/Rollen-/Namen-/Größenprüfung,
  passende Cold-SHA-256-Begleitdateien und einen frischen vollständigen
  SHA-256-Lesedurchlauf jeder erforderlichen Datei. Bei bereitgestelltem
  Herausgebermanifest erwartete Hashes und fixierte Revision unabhängig
  validieren und binden; Begleitdateien allein belegen keine Herkunft.
  Fehlende, beschädigte, mehrdeutige, ausgetauschte oder kollidierende Dateien,
  unsichere Pfade/Reparse Points, falsche Marker und offene Transaktionen
  ablehnen. Bestehende Journal-/Intent-/Epoch-Mechanismen, atomare
  Katalogpublikation, Recovery, Besitz-, Policy- und unabhängig verifizierte
  Backup-Schutzregeln erhalten. Kein Scan-Import, keine stille Adoption,
  Speicherübertragung, Quelländerung, Löschung, Reclaim oder
  Berechtigungserweiterung. Ein reiner Cold-Katalogeintrag ist keine
  Inferenzquelle: Start ausschließlich aus einer vollständig verifizierten
  lokalen Tier-1/2-Kopie nach explizitem unterstütztem Pull/Promote;
  kein NAS- oder Netzwerkdownload-Fallback.
- **LAIS-1.2-DSPARK — unabhängig qualifizierte spekulative Draft-Unterstützung.**
  DSpark als eigenständige typisierte Draft-Rolle und explizite
  Laufzeitfähigkeit spezifizieren, nicht als Dateinamenheuristik oder
  Synonym für bestehendes MTP. Hauptmodell-/Draft-Paarung, unveränderliche
  Modellidentitäten/Revisionen, vollständige Manifeste, Architektur,
  Tokenizer-Kompatibilität sowie tatsächliche Backend-EXE/Build/Gerät und
  verifizierte strukturierte Capability-Evidenz prüfen. Nicht unterstützte,
  unbekannte, mehrdeutige oder unpassende Kombinationen sicher ablehnen;
  keine automatische Aktivierung, Downloads, Backend-Ersetzung, stille
  MTP-Substitution oder aus freiem Hilfetext abgeleitete Laufzeitflags.
  Eindeutigen Bundle-Dateibesitz bewahren: gemeinsamer Drafter für mehrere
  Quantisierungen darf Kollisions-, Verifikations- und Lifecycle-Schutz
  nicht umgehen; separate Kopien nutzen oder vor Shared-File-Unterstützung
  ein gesondert geprüftes explizites Besitzkonzept spezifizieren.
  Optionale Vision-Dateien begründen keine Vision-Unterstützung.
  DeepSeek V4.1 Flash 1214 IQ2_XXS und MXFP4 getrennt qualifizieren;
  bestehendes MTP- und Nicht-Draft-Verhalten erhalten.

Abnahme: unabhängige Positiv-, Negativ-, Grenzfall- und Unterbrechungs-/
Recovery-Fixtures in wegwerfbaren Testverzeichnissen, einschließlich
unvollständiger Shards, Hash-/Sidecar-Abweichung, fremder Marker,
Alias-/Namenskollisionen, falscher Draft-Paarung, fehlender Fähigkeiten,
unterbrochener Publikation und unverändertem Katalog bei Ablehnung.
Bestehende Regressionen, Local-first-/Offline-Verhalten und sämtliche
Sicherheitsinvarianten erhalten. Native Abnahme auf realer Hardware erst nach
Bestätigung der verifizierten Downloads durch den Eigentümer separat
autorisieren; DSpark aus/an bei identischem Modell, Prompts, Sampling,
Kontext, Backend und Gerät vergleichen. Effektive Platzierung, TTFT,
Prefill/Decode, Akzeptanzrate, RAM/VRAM, SSD-I/O und Ausgabekorrektheit
erfassen. Kein Leistungs- oder Unterstützungsversprechen ohne Evidenz.
