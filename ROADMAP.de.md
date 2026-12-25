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

## 1.1.0 — vorgemerkte Ergänzungen aus dem Praxisbetrieb

- Deregistrieren und kanonische ID umbenennen (nur Metadaten); explizite verifizierte Hot-zu-Warm-Kopie.
- [Implementierungsauftrag für Agenten](docs/agents/LAIS-1.1-STORAGE-LIFECYCLE-TASK.de.md) — CLI-Vertrag, Sicherheit, Recovery und Abnahmekriterien.
- [Konfigurierbare Coding-Benchmark-Fixtures](docs/agents/LAIS-1.1-BENCHMARK-FIXTURES-TASK.de.md) — vom Eigentümer konfigurierbare Referenz- und Arbeitsverzeichnisse bei unveränderten Integritäts- und Abnahmeschutzmaßnahmen; [probe-c89-Quell-Fixture](fixtures/probe-c89/README.de.md) mit 1.1.0 ausliefern.
- [Coding-Benchmark-Nachweise und Kompatibilitätsdiagnose](docs/agents/LAIS-1.1-BENCHMARK-EVIDENCE-TASK.de.md) — autonome Iterationen, menschliche Eingriffe und Freigaben trennen; erlaubten Änderungsumfang unabhängig prüfen und Backend-/Agentenfehler klassifizieren.
- [Ausführungsfähigkeiten und Shell-Vorabprüfung](docs/agents/LAIS-1.1-EXECUTION-CAPABILITIES-TASK.de.md) — tatsächliche Launcher-/Toolumgebung ermitteln, begrenzte Capability-Nachweise an Agenten übergeben; fehlende Tools und Shell-Konflikte klassifizieren, geladene Skills von installierten unterscheiden. Keine Rechteerweiterung oder automatische Toolinstallation.
- [Kontext- und Cache-Profile](docs/agents/LAIS-1.1-CONTEXT-CACHE-TASK.de.md) — effektive Grenzen, begrenzter RAM-Prompt-Cache, getrennte Messung von Prefill/Verdichtung/Neulesen, 128k-Evaluierung, kein automatischer Disk-Cache oder stiller Fallback.
- **Abgeschlossener lokaler Coding-Vergleich (2026-12-24):** verlässliche Unterstützung allgemeiner Modelle und reproduzierbare Inferenz im untersuchten Labor gegenüber zusätzlichen spezialisierten Coding-Modellen priorisieren. Kein vierter Wiederholungslauf derselben komplexen Aufgabe; keine Änderung des Default-Modells oder pauschale Modellqualitätsaussage. Begrenzte Fortsetzungsdiagnose und unabhängige Kaltabnahme übernehmen, nicht die fehlgeschlagenen Implementierungen. Weitere Kontext-/Profilqualifizierung optional, gesondert freizugeben; siehe verlinkte Nachweis-, Capability- und Kontext-Aufträge.
- Explizite Implementierungsfreigabe abwarten. Funktionsstopp für 1.0.1 und bestehendes Release bleiben unverändert.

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

## Nach 1.1.0 — zurückgestellte Architektur: maschinenlesbare Capability-Verträge (2026-12-25)

**Status:** OPEN / bis zur vollständigen Abnahme und Freigabe von 1.1.0
zurückgestellt. Keine Änderung des aktuellen Kandidaten, der C2-Abnahmekriterien,
der Gates N1–N4 oder der Launcher-Laufzeit. Dieser Eintrag autorisiert weder
Implementierung noch C89-Rewrite; zuerst eine gesonderte Architekturentscheidung
und einen Meilenstein freigeben.

Die Abnahme von 1.1.0 zeigte eine wiederkehrende Mehrdeutigkeitsklasse,
wenn Maschinenentscheidungen auf menschenlesbarer Backend-Hilfe beruhen:
Aliase, Zeilenumbrüche, Optionsverweise in Klammern, widersprüchliche
Deklarationen und Reichweite von Negationen. Eine wachsende Liste von
Textmusterkorrekturen ersetzt keinen verlässlichen normativen Vertrag.
Dies sind synthetische Abnahmebefunde, kein Nachweis eines Fehlers eines
tatsächlich installierten Backends.

- Einen versionierten, größenbegrenzten, explizit spezifizierten
  INI-Capability-Vertrag (oder eine verifizierte strukturierte
  Upstream-Capability-Schnittstelle) für Maschinenentscheidungen bevorzugen.
  Hilfetext dient der Information und darf Diagnosen belegen; er darf für
  sich allein weder Berechtigungen noch verifizierte Unterstützung begründen.
  Wo eine autoritative Schnittstelle fehlt, explizite Backend-/Versionsadapter
  mit tatsächlich beobachteter Evidenz qualifizieren, statt einen universellen
  Hilfeparser zu versprechen.
- Strikte Grammatik, Kodierung, Längen- und Zahlengrenzen, Pflichtfelder,
  eindeutige Schlüssel/Abschnitte, kanonische Serialisierung, enumerierte
  Zustände (SUPPORTED, UNSUPPORTED, UNKNOWN), typisierte Wertebereiche und
  explizite Bedeutung von Null-/Deaktivierungswerten spezifizieren.
  Ungültige, fehlende, veraltete, widersprüchliche oder mehrdeutige
  Pflichtevidenz ablehnen; keine stillen Defaults, Trunkierungen, Fallbacks
  oder teilweise Hochstufung von Fähigkeiten.
- Capability-Evidenz an die tatsächliche Executable-Identität (aufgelöster
  Pfad, Version/Build und gegebenenfalls Integritätshash), Backend/Gerät,
  Adapter-/Schema-Revision, Qualifikationsherkunft und effektive Einstellungen
  binden. Eine benutzereditierte INI ist Sollkonfiguration, kein Nachweis
  der Unterstützung. Bei Identitäts-/Konfigurationsdrift invalidieren;
  Neuentdeckung nur lesend und soweit erforderlich separat autorisiert.
  Fähigkeit, Berechtigung und tatsächlichen Laufzeiterfolg getrennt behandeln.
- Kleine begrenzte Funktionen mit expliziten Eingaben/Ausgaben, Fehlercodes,
  Besitzregeln und Seiteneffekten spezifizieren: Parsing -> Validierung ->
  Fähigkeitsermittlung -> Planen -> Ausführen. Validierung/Entscheidung
  bleiben ohne Prozess- oder Speicheroperationen. Start und Doctor verwenden
  dieselbe autoritative Entscheidung; nur unabhängig autorisierte und
  validierte Pläne ausführen.
- Nach 1.1.0 eine ISO-C89-Single-Binary-Implementierung oder kleine gemeinsam
  nutzbare C89-Komponente evaluieren, ohne den laufenden Launcher zu ändern
  oder Python-/Node-/Paketmanager-Abhängigkeiten einzuführen. C89 allein
  garantiert keine Sicherheit; entscheidend sind formaler Vertrag und
  getestete Invarianten. CLI-/Konfigurationskompatibilität und
  Storage-/Recovery-Invarianten erhalten.
- Vorgeschlagene Abnahme: reale lesende Identitäts- und Capability-Evidenz,
  positive/negative/Grenzfall-Fixtures, Schema-Roundtrips, Duplikate/Unbekannt/
  Überlauf/Trunkierung, veraltetes oder ausgetauschtes Executable,
  widersprüchliche Evidenz sowie Formatäquivalenztests (metamorphische Tests)
  für verbleibende menschenlesbare Adapter. Fehlende Pflichtfähigkeit
  blockiert die Ausführung. Übereinstimmung von Start/Doctor und
  Seiteneffektfreiheit bei Ablehnung prüfen. Alle bisherigen Regressionen
  erhalten; synthetische Evidenz von separat autorisierter nativer
  Qualifikation trennen. Keine produktiven Modell-, NAS-, Installations-
  oder Downloadoperationen im Rahmen dieses Entwurfs.

Leitsatz: Menschenlesbare Ausgaben dienen der Information, maschinenlesbare
Verträge der Steuerung. Versionierte Capability- und Abnahmeschnittstellen
nach dem Release mit NUNTIUS abstimmen, ohne neue Abhängigkeit oder
Vertrauensbeziehung.
