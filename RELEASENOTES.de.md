# LAIS 1.0.1 — Dokumentationskorrektur

[English](RELEASENOTES.md)

22. Dezember 2026 · Windows 11 x64 · ISC-Lizenz

Dieses Wartungsrelease vereinheitlicht die Dokumentation in getrennten
englischen und deutschen Fassungen, einschließlich des vollständigen
Anwenderhandbuchs als Markdown und PDF. Englisch ist die Standardsprache
im Repository. Deutsche Pendants tragen `.de.md`; die mitinstallierte
Kurzreferenz hat klar getrennte englische und deutsche Abschnitte.

Der Starter unterscheidet sich von 1.0.0 ausschließlich durch drei
Versionskennungen. CLI-Befehle, tatsächliche deutsche Konsolenausgabe,
Tests, Konfigurationsschemata, Storage-Sicherheitsregeln sowie Modell- und
Agentenverhalten bleiben unverändert. Keine neue Laufzeit oder Abhängigkeit.
Das Release enthält keine Drittprogramme, Modelldateien, privaten
Konfigurationen, Rohlogs oder private Entwicklungshistorie.

## Aus 1.0.0 übernommene Höhepunkte

- Zentraler Tools-Ordner mit bestätigten, SHA-256-geprüften Downloads und
  Updates, kompaktem Fortschritt, GPU-Profilen, expliziter Modell- und
  Kontextwahl, kompatibler MTP-Unterstützung, lokaler API und Browser-Chat.
- Optionale Adapter für OpenCode, Apogee und Crush.
- Stabile Modell-IDs, frei belegbare Aliases und vollständige Bundle-Hashes.
- Hot/Warm/Cold-Speicher, Marker-basierte Warm-Auflösung, adaptive und
  explizite Kopier-/Schutzregeln, kontrollierte Recovery und opt-in Reclaim.
- Diagnose und vollständig offline ausgeführte Regressionstests mit
  nummerierten synthetischen Szenarien.

## Aktualisierung von 1.0.0 (oder RC4)

Laufende Server, Agenten und Wartung geordnet beenden. ZIP-SHA-256 prüfen,
in separaten Ordner entpacken, `lais.cmd selftest` und anschließend
`lais.cmd setup "<bisheriger Tools-Ordner>"` ausführen. Austausch bestätigen,
Sicherung von Starter/Kurzreferenz behalten. Mit `lais doctor` Version 1.0.1
und mit `lais selftest` Exit 0 prüfen. Keine Neuinstallation der Tools
oder Migration von Modellen. Rollback: Vorgänge beenden und bisherigen Starter
samt Kurzreferenz wiederherstellen. Storage-Marker oder Transaktionsdateien
nicht manuell ändern.

## Nachweise und Umfang

Native RC4-Abnahme und produktive Archivprüfungen stehen im
[Teststatus](docs/TESTSTATUS.de.md). Die unabhängige Entwicklungsprüfung 1.0.1
ist dort separat dokumentiert, nicht als native Windows-Abnahme. Der
Funktionsumfang bleibt eingefroren. Original-Screenshots folgen separat.
Siehe [Dokumentation](docs/README.de.md) und [Änderungshistorie](CHANGELOG.de.md).
