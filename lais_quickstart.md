# LAIS 1.0.0 — Kurzstart (Windows 11 x64)

Für die vollständige Bedienungsanleitung siehe
`docs\guides\LAIS-1.0.0-Anwenderhandbuch-DE.pdf` bzw. die gleichnamige Markdown-Datei im
Release-Paket. Bewahre das entpackte Paket auf: Setup kopiert nur Starter
und diese Kurzreferenz in den Tools-Ordner.

## Einrichten (Administrator)

ZIP-SHA-256 vor Entpacken mit der veröffentlichten Prüfsumme vergleichen.
In PowerShell im entpackten Verzeichnis:

```powershell
.\lais.cmd selftest
.\lais.cmd setup "C:\KI-Tools" --plan
.\lais.cmd setup "C:\KI-Tools"
```

Tools-Ordner bewusst wählen. Setup ändert PATH nicht, lädt nur bestätigte
Pakete herunter und startet keinen Server. Vor dem Austausch eines alten
Starters laufende Server/Agenten und Storage-Wartung beenden. Bestehende
Sicherung und Katalog/Modelle beibehalten; kein Formatwechsel gegenüber RC4.
In einer neuen Konsole ggf. `where.exe lais` zur Pfadkontrolle ausführen.

## Chat für Anwender

Bei bereits vorbereitetem Dual-Profil `lais.cmd` doppelklicken, **5**
wählen, warten bis der Server bereit ist. Das Serverfenster geöffnet lassen.
LAIS erneut öffnen und **12** wählen. Im Browser chatten; alternativ
`http://127.0.0.1:8080/` aufrufen. Nach Gebrauch Chat beenden und Server in
seinem Fenster mit Strg+C stoppen. Bei Fehlermeldungen nichts löschen.

## Kommandozeile

```powershell
lais status
lais devices
lais start dual --plan
lais start dual
```

Im zweiten Terminal:

```powershell
lais test
lais chat
```

Beispiel für das zuvor getestete Dual-GPU/Qwen4-Profil mit registriertem
Alias qwen4 und kompatiblem MTP-Draft:

```powershell
lais start dual --model qwen4 --mtp --64k --q8 --reasoning default --load-mode none --plan
```

Nach Kontrolle `--plan` entfernen. Geräte, Kontext, VRAM und Modell müssen
zur eigenen Hardware passen. `lais help` zeigt alle Optionen.

## Agenten und Werkzeuge

```powershell
lais agents
lais init opencode --64k --plan
lais agent apogee --plan
lais update --plan
lais update --check
```

Init nur mit passender Server-Kontextgröße; Apogee benötigt keine von LAIS
erzeugte Projektdatei. Prüfe Provider- und Agentenregeln selbst. Unbeaufsichtigte
Nachtarbeit ist nicht Teil der Freigabe. Updates erst bei gestoppten Prozessen.

## Modell- und Storage-Verwaltung

```powershell
lais model list
lais storage status
lais storage maintain --plan
```

Verwaltete Modelle werden mit ID und vollständigem Bundle registriert.
`--aliases name:alias` und `--tiers 1:2:3` sind PowerShell/CMD-freundliche
Listen. Tier 1 = lokal, Tier 2 = separates lokales Volume, Tier 3 = Archiv
(NAS, keine Inferenzquelle). Storage-Wartung erst bei gestopptem Server und
keiner anderen Wartung. Transfers brauchen explizite Zustimmung; Quelle
bleibt erhalten. Reclaim ist separat aktivierbar, nie automatisch beim Start.
Persistent/fixed/manual bleiben vor adaptiver Verdrängung geschützt.

## Diagnose und Grenzen

`lais selftest` prüft synthetische Fixtures offline, nicht produktive
GGUF-Dateien. `lais test` braucht den laufenden lokalen Server. `lais doctor`
zeigt Konfiguration und nachweisbare Laufzeitdaten; `SizeOnly` ist kein
frischer SHA-256-Nachweis. NAS wird durch normale Status-/Plan-Aufrufe nicht
kontaktiert.

Keine OS-Sandbox, kein garantierter GPU-Fallback oder automatische Neustarts.
Loopback ist keine Authentifizierung: im getesteten Zustand keine API-Key-
Prüfung und CORS für alle Origins. Nicht im Netz freigeben, nach Benutzung
stoppen. Logs vor Weitergabe auf vertrauliche Inhalte prüfen.

Lizenz: ISC; zusätzliche Tools und Modelle haben eigene Lizenzen.
