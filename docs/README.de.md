# LAIS — Dokumentation

[English](README.md)

## Bedienung

- [K10-Versionsnachweis für OpenCode](guides/K10.de.md)
- [K9-Paketnachweis und Setup-Pin](guides/K9.de.md)
- [K8-Fähigkeitsvertrag und Grenzen](guides/K8.de.md)
- [K7 vor dem NO-GO](guides/K7.de.md)
- [K6-Korrektur vor dem NO-GO](guides/K6.de.md)
- [K5-Korrektur vor dem NO-GO](guides/K5.de.md)
- [K4-Korrektur vor dem NO-GO](guides/K4.de.md)
- [K3-Korrektur](guides/K3.de.md)
- [K2-Korrektur](guides/K2.de.md)

- [Korrekturbericht und Anforderungsmatrix](guides/CORRECTION.de.md)

- [Anwenderhandbuch (Markdown)](guides/LAIS-1.1.0-Anwenderhandbuch-DE.md)
- [Anwenderhandbuch (PDF)](guides/LAIS-1.1.0-Anwenderhandbuch-DE.pdf)
- [Kurzreferenz](../lais_quickstart.md) — wird bei Setup kopiert
- [Häufige Fragen](FAQ.de.md)
- [Agentenmatrix](guides/AGENT-MATRIX.de.md) — datierter Vergleich, keine Funktionsgarantie

## Verbindlicher Projektstand

- [Architektur](ARCHITECTURE.de.md) — Komponenten und Grenzen
- [Programmierung](CODING.de.md) — Implementierungs- und Testvorgaben
- [Sicherheit](SECURITY.de.md) — Vertrauensgrenzen
- [ADR 0001](adr/0001-single-launcher-and-explicit-actions.de.md)
- [ADR 0002](adr/0002-storage-markers-and-recovery.de.md)
- [Storage-Spezifikation](specs/ARCHITECTURE-STORAGE.de.md) — aktueller Entwurf und historische A/B-/C-Abgrenzung
- [Meilenstein 0001](milestones/0001-v1.0.0.de.md) — Umfang und Freigabe
- [Teststatus](TESTSTATUS.de.md) — native und Entwicklungsnachweise
- [Release-Hinweise](../RELEASENOTES.de.md) · [Änderungshistorie](../CHANGELOG.de.md)

## Entwicklung

- [Build und Test](guides/BUILDING.de.md)
- [Release-Checkliste](guides/RELEASE-CHECKLIST.de.md)
- [Agentenablauf](agents/README.de.md)
- [Übergabestatus](agents/STATE.de.md)
- [Auftrag 1.1: Storage-Lebenszyklus](agents/LAIS-1.1-STORAGE-LIFECYCLE-TASK.de.md)
- [Aufgabenvorlage](agents/TASK-TEMPLATE.de.md)
- [Auftrag 1.1.0: Coding-Benchmark-Fixtures](agents/LAIS-1.1-BENCHMARK-FIXTURES-TASK.de.md)
- [Auftrag 1.1.0: Coding-Benchmark-Nachweise](agents/LAIS-1.1-BENCHMARK-EVIDENCE-TASK.de.md)
- [Ausführungsfähigkeiten](agents/LAIS-1.1-EXECUTION-CAPABILITIES-TASK.de.md)
- [Kontext und Cache](agents/LAIS-1.1-CONTEXT-CACHE-TASK.de.md)
- [Betriebsanleitung 1.1.0](guides/CANDIDATE.de.md)
- [Repository-Regeln](../AGENTS.de.md)

## Private lokale Historie

`docs/history/` ist ein optionaler, ausschließlich lokaler Bereich für
Arbeitsberichte, Aufgaben, Logs und Snapshots. Ein öffentlicher Checkout
erstellt ihn nicht. Er DARF NICHT versioniert, hochgeladen oder in Releases
gebündelt werden. Backups getrennt vom versionierten Quellcode unter
Kontrolle des Eigentümers aufbewahren. Gepflegte und geprüfte Spezifikationen
und Abnahmebelege liegen außerhalb dieses Verzeichnisses.

Git-Ignore, Fossil-Ignore-Glob und Git-Exportattribute beugen versehentlichen
Uploads vor. Sie entfernen keine bereits versionierten Daten. Index und
exakten Archivinhalt vor Veröffentlichung prüfen; kein rekursives ZIP
des Arbeitsverzeichnisses.

## Sprachregel

Englisch ist Standard (`.md`), Deutsch wird parallel als `.de.md` gepflegt.
Beide Handbücher erhalten eigene Sprachkennungen und PDFs. Die installierte
Kurzreferenz enthält klar getrennte Sprachabschnitte. Maschinenlesbare
Agenten-Skills, Lizenz und originale Konsolenauszüge bleiben unverändert.
