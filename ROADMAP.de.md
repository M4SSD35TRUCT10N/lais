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
