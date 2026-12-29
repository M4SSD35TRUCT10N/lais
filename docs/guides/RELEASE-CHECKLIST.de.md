# Release-Checkliste

[English](RELEASE-CHECKLIST.md)

**Begrenzte Betriebsfreigabe.** Recovery nach realem Hostneustart oder physischem Stromausfall unter Last bleibt ungeprüft (N2). [1.1.0](../../RELEASENOTES.de.md)

## Zusätzliche Prüfungen für 1.1

- [ ] [K9](K9.de.md) gegen Originalarchiv und [K8](K8.de.md) prüfen, alle 905 historischen und 698 eingebetteten Erwartungen mit getrennter Textdiagnose wiederholen und produktive Identitätsbindung, Update-Ablehnung, Rollback und Setup-Pin unabhängig prüfen. Änderungen seit bestandener D6-Prüfung von K2 redaktionell nachprüfen. Für uneingeschränkten Betrieb N2, N3 und N4 abschließen. Installation erfordert N1 und eine gesonderte Freigabe.

- [ ] [Korrekturbericht und Anforderungsmatrix](CORRECTION.de.md) prüfen. Die neun offenen Nachweise getrennt beurteilen. Offene Vorgänge älterer Starter vor dem Wechsel klären.

- [ ] [Anleitung](CANDIDATE.de.md) befolgen. Entpackte `fixtures/probe-c89` mit allen drei Original-SHA-256-Werten und dem Manifest abgleichen. Binärdateien, lokale Konfiguration, Arbeitskopien und Lösungen ausschließen.
- [ ] Berichte in Schema 2, Storage-Wiederherstellung, Windows-Werkzeug-Shells, native Backend-Hilfe, tatsächlichen Kontext und Speicher prüfen. Nach Versionswechsel Offline-Tests wiederholen. Gesonderte Freigabe des Eigentümers einholen.

## Quelle und Artefakte

- [ ] Freigegebene Version und Umfang prüfen; keine fremden Änderungen.
- [ ] Starter und Testerwartungen mit zulässigem Ausgangsstand vergleichen.
- [ ] CRLF, ISC-Lizenz und dokumentierte Drittanbietergrenzen bestätigen.
- [ ] Vollständigen Offline-Selftest auf nativem Windows-Zielhost ausführen.
- [ ] Help, Doctor-Version, native lokale Inferenz und Browser-Chat gemäß
      Release-Umfang prüfen; Belege ohne vertrauliche Daten festhalten.
- [ ] [Teststatus](../TESTSTATUS.de.md) prüfen; native Belege/Simulation trennen.
- [ ] Archiv-Allowlist kontrollieren; produktive Dateien, Modelle, Binär-
      Abhängigkeiten, private Konfiguration, Zugangsdaten und Rohlogs ausschließen.
- [ ] Vorherige akzeptierte Artefakte und private Entwicklungshistorie erhalten.
- [ ] Gesamtes `docs/history/` separat privat sichern; keine versionierten
      Pfade, gestageten Änderungen, Uploads oder Release-Archiveinträge.
- [ ] ZIP sauber entpacken; Inhalt und SHA-256 prüfen, Archiv/Prüfsumme zusammenhalten.
- [ ] Öffentliche Doku, Links, Lizenz und Metadaten prüfen; DE/EN vollständig
      und inhaltlich konsistent, PDFs kontrollieren.

## Native Abschlussinstallation

Server, Agenten und Wartung beenden. Nach ZIP-/Quellprüfung:

```powershell
.\lais.cmd selftest
$LASTEXITCODE
.\lais.cmd setup "C:\KI-Tools" --plan
.\lais.cmd setup "C:\KI-Tools"
```

Tatsächlichen Tools-Pfad wählen; beabsichtigten Starter-Austausch bestätigen
und vorherige Sicherung behalten. Vor dem Wechsel b13642 prüfen und offene Vorgänge klären. In neuer Konsole:

```powershell
where.exe lais
lais selftest
$LASTEXITCODE
lais doctor
```

Version 1.1.0 und richtigen Pfad prüfen. Bei fehlgeschlagener nativer
Validierung nicht veröffentlichen; laufende Arbeit stoppen, vorherigen
Starter und Kurzreferenz aus Sicherung wiederherstellen.
Siehe [Release-Hinweise](../../RELEASENOTES.de.md).

## Öffentlichen Baum prüfen

Im Repository-Root vor Release-Erstellung:

```powershell
git check-ignore -v docs/history/reports/example.md
git ls-files -- docs/history
git diff --cached --name-only -- docs/history
```

Erster Befehl muss Ignore-Regel zeigen, letzte zwei dürfen nichts ausgeben.
Ignore-Regeln entfernen keine bereits versionierten Dateien und verhindern
kein Force-Add. Bei Ausgaben abbrechen; Index und frühere Historie vor
Veröffentlichung klären.

Geprüften Commit mit `git archive` (beachtet export-ignore) exportieren
oder freigegebene öffentliche Allowlist verwenden. ZIP unabhängig prüfen:
kein Eintrag unter `docs/history/` oder dieses Verzeichnis selbst.
Kein ZIP des gesamten Arbeitsbaums. Fossil-Regel in
`.fossil-settings/ignore-glob`; bei Fossil tatsächliche Dateiliste und
Archivinhalt prüfen.

## Veröffentlichung

Ausdrückliche Freigabe des Eigentümers, dann versionierter Quellstand und
passende Prüfsumme; nur geprüften öffentlichen Baum veröffentlichen.
Privates Entwicklungsarchiv nie hochladen. Diese Checkliste ist keine
Veröffentlichungs- oder Deployment-Freigabe.
