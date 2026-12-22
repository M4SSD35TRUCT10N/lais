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

## 1.1 — vorgemerkter Meilenstein Storage-Lebenszyklus

- Deregistrieren und kanonische ID umbenennen (nur Metadaten); explizite verifizierte Hot-zu-Warm-Kopie.
- [Implementierungsauftrag für Agenten](docs/agents/LAIS-1.1-STORAGE-LIFECYCLE-TASK.de.md) — CLI-Vertrag, Sicherheit, Recovery und Abnahmekriterien.
- Explizite Implementierungsfreigabe abwarten. Funktionsstopp für 1.0.1 und bestehendes Release bleiben unverändert.
