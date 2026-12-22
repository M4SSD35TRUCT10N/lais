# Release-Checkliste

[English](RELEASE-CHECKLIST.md)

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
und vorherige Sicherung behalten. Keine Tool-Neuinstallation oder
Modellmigration für 1.0.0 -> 1.0.1. In neuer Konsole:

```powershell
where.exe lais
lais selftest
$LASTEXITCODE
lais doctor
```

Version 1.0.1 und richtigen Pfad prüfen. Bei fehlgeschlagener nativer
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
