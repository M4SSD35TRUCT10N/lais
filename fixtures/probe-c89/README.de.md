# probe-c89 — Coding-Benchmark-Fixture

[English](README.md)

Dies ist der vom Eigentümer bereitgestellte, absichtlich fehlerhafte C89-Ausgangsstand für den LAIS-Coding-Benchmark. Keine Bibliothek und kein produktives Projekt.

- `range.c`: absichtlich fehlerhafte Eingabedatei.
- `check.c`: unveränderter unabhängiger Abnahmetest mit 15 Fällen.
- `AGENTS.md`: originaler deutschsprachiger Agentenauftrag.
- `SHA256SUMS`: SHA-256 der drei exakten Eingabedateien; originale CRLF-Bytes bleiben bei Checkouts erhalten.

Dieses Verzeichnis als Referenz erhalten. Für jeden Lauf nur die drei Eingabedateien in ein neues entbehrliches Arbeitsverzeichnis kopieren. Niemals die Referenz als Arbeitsverzeichnis an einen Agenten übergeben. Lokale Agentenkonfiguration mit dem installierten LAIS-Befehl für den gewählten Agenten und tatsächlich verfügbaren Kontext erzeugen, beispielsweise `lais init crush --ctx 65536` in der Arbeitskopie.

Der Ausgangsstand wurde am 23. Dezember 2026 unter Linux mit GCC und strikten C89-Schaltern kompiliert und ausgeführt: Kompilierung erfolgreich, absichtlich fehlerhafte Implementierung 5/15 bestandene Fälle und Exitstatus 1. Das ist eine Vorabprüfung, keine erfolgreiche Lösung oder native Windows-Abnahme.

LAIS 1.0.1 behält seine bestehenden Benchmark-Verzeichnisprüfungen; diese Repository-Fixture ändert sie nicht. Konfigurierbare Vorbereitung und Aufnahme in die 1.1.0-Distribution sind im [vorgemerkten Auftrag](../../docs/agents/LAIS-1.1-BENCHMARK-FIXTURES-TASK.de.md) spezifiziert. Keine korrigierte Lösung, erzeugten Executables, lokalen Agenteneinstellungen, Zugangsdaten oder Logs ausliefern.
