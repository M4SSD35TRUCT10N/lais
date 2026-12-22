# ADR 0001 — Einzelner Starter und explizite Aktionen

[English](0001-single-launcher-and-explicit-actions.md)

Status: akzeptiert / rückblickende Dokumentation der Implementierung 1.0.0.

## Entscheidung

Ein CMD-Einstieg mit eingebettetem Windows PowerShell 5.1 und .NET.
Separat bezogene native Werkzeuge verwenden, zusätzliche Pflichtlaufzeiten
vermeiden. Pläne und Bestätigungen gemäß Befehlsvertrag. Inferenz standardmäßig lokal.

## Konsequenzen

Starter und Kurzreferenz bleiben im Repository-Root und werden bei Setup
gemeinsam kopiert. Ein Windows-Terminal führt Inferenz in einer eigenen
Vordergrundsitzung aus; Browser bleibt separater Client. Agentenfunktionen
liegen bei Drittprogrammen. Zusätzliche UI, Laufzeit oder Hintergrunddienste
erfordern gesonderte Architekturfreigabe.

Nachweise: [Architektur](../ARCHITECTURE.de.md), [Teststatus](../TESTSTATUS.de.md).
