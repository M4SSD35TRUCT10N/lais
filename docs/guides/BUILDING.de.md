# Build und Test

[English](BUILDING.md)

LAIS 1.0.x erfordert keine Kompilierung. Der veröffentlichte Quellcode ist
`lais.cmd` mit eingebettetem Windows PowerShell 5.1 und .NET.
Starter und `lais_quickstart.md` im Root zusammenhalten.

## Native Validierung

In entbehrlichem lokalem Checkout, PowerShell unter Windows 11 x64:

```powershell
.\lais.cmd selftest
$LASTEXITCODE
.\lais.cmd help
.\lais.cmd setup "C:\KI-Tools" --plan
```

Abschließendes Selftest-OK und Exit 0 erwarten. Die synthetische Suite
benötigt keine Modelle oder NAS. Setup-Plan darf nichts installieren.
Exakten Starter aus Checkout nutzen, nicht alten PATH-Eintrag.
PowerShell 7 kann Aufrufkonsole sein, ist keine LAIS-Voraussetzung.

Der reine PowerShell-Entwicklungstest unter Linux ist für Parser und
Regressionen nützlich, ersetzt aber keine Windows-CMD-Bootstrap-, NTFS-/SMB-,
Hardware- oder Inferenzintegrationstests.

Echte Installation, Modell-/Agentenstarts und Storage-Aktionen sind
separat genehmigte Abnahmeschritte. Siehe [Teststatus](../TESTSTATUS.de.md)
und [Release-Checkliste](RELEASE-CHECKLIST.de.md).
