# LAIS — Programmierung und Qualitätsregeln

[English](CODING.md)

Normative Repository-Regeln stehen in [AGENTS.md](../AGENTS.md), deutsch
in [AGENTS.de.md](../AGENTS.de.md). Die Implementierung ist eine einzelne
Windows-CMD-Datei mit eingebettetem Windows PowerShell 5.1 und .NET.

- CRLF in `lais.cmd`, Quoting und Argumentdispatch beibehalten; echte
  CLI-Pfade testen, nicht nur Hilfsfunktionen.
- Modellidentität, Dateirollen, Laufzeitprofil und Storage-Policy getrennt
  halten. Fremde Modell-/Nutzereingaben sind Daten, nie Shell-Ausdrücke.
- Pläne nicht mutierend, offline und ohne NAS-Zugriff halten.
- Zustimmung, Validierung, Transaktionen, Lock- und Recovery-Invarianten
  erhalten. Unsichere Pfade, unbekannte Zustände und Konflikte ablehnen.
- Fortschritt darf Erfolgswerte oder Integritätsnachweis nicht verändern.
  Phase, messbaren Fortschritt und expliziten Erfolg/Fehler melden.
- Keine neue Laufzeit, Abhängigkeitsinstallation, produktive Datenänderung
  oder Testabschwächung. Kleine temporäre Fixtures und Negativtests nutzen.
- Vollständigen Offline-Selftest aus dem Checkout ausführen. Native
  Belege von Simulationen und Entwicklungshost-Tests trennen. Hilfe,
  gepflegte Dokumente und Abnahmeberichte mit Implementierung abgleichen.

[Build und Test](guides/BUILDING.de.md) · [Sicherheit](SECURITY.de.md).
