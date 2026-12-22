# LAIS 1.0.0

22. Dezember 2026 · Windows 11 x64 · ISC-Lizenz

Erstes 1.0-Release des Local Artificial Intelligence Starter: lokale
Inferenz, optionale Coding-Agenten und kontrollierter Modell-Lifecycle
in einer einzelnen CMD-Datei, ohne separate Python-/Node-/npm-Runtime.

## Höhepunkte

- Zentraler Tools-Ordner mit bestätigten, SHA-256-geprüften Downloads
  und Updates, inklusive kompaktem Transferfortschritt.
- llama.cpp/Vulkan: GPU-Profile, explizite Modellwahl, MTP (kompatibles
  Qwen4/Dual-Profil), Kontext/KV-Einstellungen, lokale API und Browser-Chat.
- OpenCode, Apogee und Crush als optional installierbare Agenten.
- Modellkatalog mit frei belegbaren Aliases und vollständigen Bundle-Hashes.
- Hot/Warm/Cold-Speicher, Marker-basierte Warm-Auflösung, adaptive und
  explizite Kopier-/Schutzregeln, kontrollierte Recovery und opt-in Reclaim.
- Aussagekräftige Diagnose, kompakte Fortschrittsanzeige und vollständig
  offline ausgeführter Selftest mit nummerierten synthetischen Testfällen.
- Deutsche Anwenderdokumentation als Markdown und DIN-A4-PDF.

## Migration von RC4

Keine Änderung an Modellkatalog, Storage-Schema oder Inferenzlogik.
Vor dem Austausch alle laufenden Server-, Agenten- und Wartungsvorgänge
geordnet beenden. ZIP-SHA-256 prüfen, in separaten Ordner entpacken,
`lais.cmd selftest` ausführen und `lais.cmd setup "<bisheriger Tools-Ordner>"`
aufrufen. Austausch bewusst bestätigen; vorherige Starter-Sicherung aufbewahren.
Danach mit `lais doctor` die installierte Version 1.0.0 und mit `lais selftest`
Exit 0 prüfen. Keine Neuinstallation der Tools oder Modelle erforderlich.

Rollback: laufende Vorgänge beenden und den vorherigen Starter samt seiner
Kurzreferenz aus der Sicherung wiederherstellen. Keine manuellen Änderungen
an produktiven Storage-Markern oder Transaktionsdateien. RC4 ist schema-
und funktionskompatibel mit diesem Release.

## Abnahme und Lieferumfang

RC4 hat die native Windows-Suite und den Inferenztest bestanden; die beiden
produktiven Archivprüfungen sind bestätigt. Die vollständige Entwicklungs-
suite der finalen Version liefert dieselbe Ausgabe wie RC4 außer dem
Versionsbanner. Details und Grenzen im [Teststatus](docs/TESTSTATUS.md).

Keine Dritt-Binaries, Modelldateien, privaten Konfigurationen oder Rohlogs
im Release-ZIP. Die Handbuch-Textausgabe ist enthalten; Original-Screenshots
folgen in einer späteren Dokumentationsrevision. Veröffentlichung erst nach
Freigabe durch den Projektinhaber.

## Wartung

Version 1.0 ist funktional eingefroren. Fehler- und Dokumentationskorrekturen
werden separat veröffentlicht.
