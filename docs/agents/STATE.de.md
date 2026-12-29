# Aktueller Übergabestand

[English](STATE.md)

LAIS 1.1.0 · Eigentümerfreigabe am 30.12.2026 mit begrenztem Betriebsumfang. [Freigabeentscheidung](../../RELEASENOTES.de.md) und [Abnahmestand](../TESTSTATUS.de.md) sind maßgeblich. N3 mit Verfahrensabweichungen anerkannt. N2, F1a, E12, K8 und N5 bleiben BLOCKED. Installation und Rückbau des Testlabors sind gesonderte Vorgänge.

## K10 · 2026-12-29

B66F52D30A64 und F097FED22F52 erhielten jeweils ein unabhängiges NO-GO. Auch [K2](../guides/K2.de.md) erhielt wegen SC5, S8 und C2 ein NO-GO. [K3](../guides/K3.de.md) scheiterte an C2. [K6](../guides/K6.de.md) erhielt wegen 16 falsch bestätigter C2-Fälle ein NO-GO. [K7](../guides/K7.de.md) erhielt wegen 18 C2-Prüfungen ein NO-GO. [K8](../guides/K8.de.md) trennt gemäß Eigentümerentscheidung historische Textprüfungen und identitätsgebundene Freigabe. Die unabhängige Abnahme erlaubte native Prüfungen auf dem bestehenden K8-Bestand. [K9](../guides/K9.de.md) ergänzt das verifizierte b13642-Paket und bestand die Kaltprüfung für native Tests. R2 reproduzierte die Verwechslung mit der Bun-Version. [K10](../guides/K10.de.md) korrigiert die OpenCode-Prüfung.

Baseline: LAIS 1.0.1, Funktionsumfang eingefroren. Einzelner Windows-
CMD-/PowerShell-5.1-Starter. Root-Starter ist das freigegebene Quellartefakt.

- Nativer RC4-Selftest, lokale Inferenz und Öffnen des Browser-Chats:
  akzeptierte Belege im [Teststatus](../TESTSTATUS.de.md).
- Unabhängige Entwicklungsprüfung 1.0.1 (nur Dokumentation/Version);
  native Abschlussprüfung bleibt gesondert erforderlich.
- Historische Arbeitsnotizen und Rohlogs können lokal in `docs/history/`
  liegen. Nie hinzufügen, committen, hochladen oder in Releases bündeln.
- Der Eigentümer hat alle fünf 1.1-Aufgaben auf `docs/lais-1.1-execution-capabilities` ab `180dde1` freigegeben. Siehe [Anleitung](../guides/CANDIDATE.de.md) und [Teststatus](../TESTSTATUS.de.md).
- Dokumentation DE/EN gemeinsam pflegen; Screenshots später ergänzen.

Vor Paketierung die [Release-Checkliste](../guides/RELEASE-CHECKLIST.de.md) lesen.
