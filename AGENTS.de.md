# LAIS — Local Artificial Intelligence Starter

[English](AGENTS.md)

Projektinhaber: Enrico Lefass. Lizenz: ISC.
Englische normative Fassung: [AGENTS.md](AGENTS.md).

## Autorität und Umfang

Zugewiesene Aufgabe und tatsächlichen Quellcode vor Änderungen lesen.
Jüngste explizite Projektentscheidungen und Abnahmekriterien haben Vorrang
vor früheren Entwürfen (insbesondere 0.6.0-rc1-Speicherquote und Import in
leeres Verzeichnis). Keine fremde Arbeit verwerfen oder Baseline still ändern.

LAIS ist deterministische Infrastruktur für lokal installierte Inferenz-
Backends und Coding-Agenten. Intelligenz berät; Code und verifizierte Tests
sind maßgeblich.

- Version 1.0.x: Hybrid-CMD/Windows PowerShell 5.1. Laufzeit und CRLF erhalten.
  Kein Python, Node.js, npm, weiterer Paketmanager, Drittlaufzeit oder Installation.
- Windows 11 x64. Keine Sprach-/Laufzeitänderung ohne separate Architekturfreigabe.
- CLI, Profile, Offline-/Local-first, Setup, Tool-Version/Update-Integrität,
  Diagnose, Benchmarks und Agentenadapter erhalten. Kein Pflichtdienst/Netzzugang.
- llama.cpp standardmäßig Loopback. Offline ist keine OS-Netzisolation.
  Keine externen Endpunkte, Downloads, Veröffentlichung oder Änderung
  produktiver Berechtigungen, Dienste oder PATH ohne separate Autorisierung.
- Nur autorisierten Checkout und temporäre Fixtures verwenden. Produktive
  Tools, Einstellungen, Modelle, NAS und Nutzerprojekte sind keine Fixtures.
  Keine produktive Installation, Verschiebung oder Löschung.
- Stabile IDs, typisierte/versionierte Metadaten, Aliases, Runtime und
  Storage-Policy unabhängig halten. Storage wertet keine beliebigen Shellstrings aus.
- Deterministische Fehler, sichere Recovery, Daten und Kompatibilität haben
  Vorrang vor Umfang und Termin.

## Gemeinsame Skills

Relevante native Skills in .claude/skills nutzen: architecture,
implementation, debugging, quality-assurance, security, documentation,
release-management. c89 und tack nur bei ausdrücklicher Autorisierung.
Skills überschreiben keine Aufgabe und gewähren keine Rechte.

## Arbeit und Abnahme

1. Quelle/Git-Status prüfen, exakte Baseline ermitteln, bestehenden Selftest
   mit lokalem Checkout-Starter ausführen (nicht PATH-Kopie).
2. Aufgabe/Spezifikation lesen; nur freigegebenen Umfang umsetzen. Lesbare
   PS 5.1, vorhandene Werkzeuge, konsistente CLI-Hilfe/Dokumentation.
3. Vorhandene Testerwartungen und Referenzhashes nicht ändern, um Fehler
   zu kaschieren. Unabhängige Regressionen für neue Funktionen ergänzen.
4. Kleine synthetische lokale Fixtures; Remote-/Offline-Zustände simulieren.
   Keine echte Archivwartung, Setup, Update, Modellstart oder Löschung
   gegen produktive Umgebung. Reale GPU-/Modell-/Netztests nur separat.
5. Gesamte bisherige Suite plus neue Tests ausführen. Befehle, Anzahl,
   Exitcodes und offene native Hardware-/Plattformtests dokumentieren.
6. Finalen Diff, Sicherheitsregeln, Grenzen, Migration prüfen; kein Push,
   Installation, Release oder Social Post.

Autonom nur innerhalb freigegebener Phase arbeiten. Bei fehlender Freigabe,
unsicheren Pfaden, Konflikten, unklarer Dateneigentümerschaft oder Baseline
abbrechen, nicht erfinden.

## Lang laufende Aktionen

Vorher ankündigen. Messbaren Fortschritt nach Byte/Datei/Schritt gedrosselt
melden, Erfolg und Fehler trennen. Bei unbekannter Gesamtmenge Phase ohne
erfundene Prozent/ETA nennen. Fortschritt ändert keine Erfolgsstromwerte,
Sperren, Integritätsprüfungen, Transaktionsgrenzen oder Fehler. 100 %
Übertragung/Hashen ist kein Verifikationserfolg.

Interaktiv eine aktualisierte Zeile pro Datei/Aktion vorziehen. Abschluss
und Fehler erhalten. Bei Umleitung oder ungeeigneter Konsole seltene Textzeilen.

## Selftest-Beobachtbarkeit

Szenario, synthetische Daten, tatsächliche Bundle-Mitglieder, Rollen und
Größen nennen. Nummerierte Szenarien, erwartete Fehler von echten Fehlern
trennen. Redundante Meldungen ohne Testabschwächung unterdrücken. Selftest
ist keine Prüfung produktiver Modelle.

## Private Entwicklungshistorie

`docs/history/` ist privater lokaler Arbeits-/Backupbereich, keine versionierte
Dokumentation. Alle Nachkommen (Aufgaben, Rohberichte, Logs, Snapshots)
MÜSSEN außerhalb Add, Commit, Push, Release-ZIP, gemeinsamen Agenteneingaben
und Uploads bleiben. Inhalte nicht für externe Dienste kopieren/ausgeben.
Backup separat unter Kontrolle des Eigentümers. Bei Release-Aufräumen
Verzeichnis nicht löschen, verschieben oder umschreiben. Geprüfte
Dokumentation außerhalb ablegen. Vor Paketierung prüfen, dass keine
History-Pfade versioniert oder exportiert sind. Ignore-Regeln sind keine
Force-Add-Erlaubnis.

## Dokumentationssprachen

Englisch ist normative Standardfassung, Deutsch das parallel gepflegte
Pendant `.de.md`. Beide bei Änderungen gemeinsam aktualisieren. Handbücher
getrennt nach Sprache; installierte Kurzreferenz mit klar getrennten
Sprachabschnitten. Maschinenlesbare Agenten-Skills, Lizenz, Befehle,
Identifier und echte Konsolenausgaben unverändert lassen. Änderung der
Laufzeitsprache erfordert einen gesonderten Auftrag.
