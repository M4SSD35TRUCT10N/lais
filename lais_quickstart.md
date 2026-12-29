# LAIS 1.1.0 — Quickstart / Kurzstart

[English](#english) · [Deutsch](#deutsch)

## English

### 1.1.0 · Limited operational release

Use the qualified llama.cpp b13642 build. Finish pending transfers before upgrading. Recovery after host restart or power loss is unqualified.

For trusted tools use `lais doctor --agent-version` to check the OpenCode 2.x program version. Bun 1.4.4 identifies the runtime. Unclear version evidence blocks launch.

Inspect `lais capabilities --json` and `lais bench fixtures`. Use `lais model rename ID NEWID --plan`, `lais model unregister ID --plan` or `lais sync --demote ID --plan` before any change. Demote keeps Hot. Rename and unregister reset usage and residence. Confirmed changes can require Cold metadata access. Recover with the same --apply command plus --recover. Never delete journals. An active ticket blocks the target even if the journal is missing. In that case preserve all records for owner review. Start and doctor accept --cache-ram 0..16384 MiB. Default 1024. UNKNOWN blocks start. Keep the last working pair and request a qualified LAIS catalogue for the exact backend. Help text cannot enable it. K9 pins the reviewed b13642 Windows x64 Vulkan ZIP. Other releases stay blocked until qualified. Setup needs separate authorization. See docs/guides/CANDIDATE.md in the source distribution.

Keep the extracted release package: setup copies only the launcher and
this quick reference. The full English manual is in
`docs\guides\LAIS-1.1.0-User-Manual-EN.pdf` and the matching Markdown file.
Console messages remain German.

### Setup (administrator)

Compare the release ZIP's SHA-256 with the published checksum before extracting.
Run in PowerShell in the extracted folder:

```powershell
.\lais.cmd selftest
.\lais.cmd setup "C:\KI-Tools" --plan
.\lais.cmd setup "C:\KI-Tools"
```

Choose the tools directory deliberately. Setup does not change PATH, only
downloads confirmed packages and starts no server. Stop server/agents and
storage maintenance before replacing the launcher. Keep the prior backup,
catalogue and models; no format change from 1.0.0. Check `where.exe lais`
in a new console if needed.

### Browser chat

With the dual profile already prepared, double-click `lais.cmd`, select
**5**, wait until ready and leave the server window open. Open LAIS again
and select **12**, or visit `http://127.0.0.1:8080/`. To stop, finish chat
and press Ctrl+C in the server window. Do not delete anything on errors.

### Command line

```powershell
lais status
lais devices
lais start dual --plan
lais start dual
```

In a second terminal:

```powershell
lais test
lais chat
```

Example for the tested dual-GPU/Qwen4 profile with registered alias qwen4
and matching MTP draft:

```powershell
lais start dual --model qwen4 --mtp --64k --q8 --reasoning default --load-mode none --plan
```

Review and remove --plan. Devices, context, VRAM and models must match
your hardware. See `lais help`.

### Agents and tools

```powershell
lais agents
lais init opencode --64k --plan
lais agent apogee --plan
lais update --plan
lais update --check
```

Init with matching server context; Apogee needs no LAIS-generated project
file. Check providers and agent rules independently. Unattended overnight
work is not accepted. Update only after stopping relevant processes.

### Model and storage management

```powershell
lais model list
lais storage status
lais storage maintain --plan
```

Register managed models with IDs and complete bundles. Use colon lists
`--aliases name:alias` and `--tiers 1:2:3` in PowerShell/CMD. Tier 1 is local,
Tier 2 a separate local volume, Tier 3 NAS archive (never an inference
source). Stop the server and other maintenance first. Transfers require
explicit approval and leave the source intact. Reclaim is separately
enabled, never automatic at startup. Persistent/fixed/manual policies
are protected from adaptive eviction.

### Diagnosis and limits

`lais selftest` tests synthetic fixtures offline, not production GGUFs.
`lais test` requires the running local server. `lais doctor` reports
configuration and evidenced runtime information; SizeOnly is not a fresh
SHA-256 verification. Ordinary status/plans do not access the NAS.

No OS sandbox, guaranteed GPU fallback or automatic restart. Loopback
is not authentication: the tested setup has no API key check and allows
all CORS origins. Do not expose it to the network; stop when unused.
Check logs for sensitive content before sharing.

License: ISC; additional tools and models have separate licenses.

---

## Deutsch

### 1.1.0 · Begrenzte Betriebsfreigabe

Qualifiziertes llama.cpp b13642 nutzen. Offene Übertragungen vor dem Wechsel abschließen. Recovery nach Hostneustart oder Stromausfall ist unqualifiziert.

Bei vertrauenswürdigen Werkzeugen mit `lais doctor --agent-version` die OpenCode-2.x-Programmversion prüfen. Bun 1.4.4 ist die Laufzeit. Unklare Versionsangaben sperren den Start.

`lais capabilities --json` und `lais bench fixtures` zur Anzeige nutzen. Vor Änderungen `lais model rename ID NEWID --plan`, `lais model unregister ID --plan` oder `lais sync --demote ID --plan` verwenden. Demote erhält Hot. Umbenennen und Austragen setzen Nutzung und Verweildauer zurück. Bestätigte Änderungen können Zugriff auf Cold-Metadaten erfordern. Zur Wiederherstellung denselben --apply-Befehl um --recover ergänzen. Journale niemals löschen. Eine aktive Freigabe sperrt das Ziel auch bei fehlendem Journal. Dann alle Belege zur Eigentümerprüfung erhalten. Start und Doctor akzeptieren --cache-ram 0..16384 MiB. Standard 1024. UNKNOWN sperrt den Start. Das letzte funktionsfähige Paar erhalten und einen qualifizierten LAIS-Katalog für das genaue Backend anfordern. Hilfetext bewirkt keine Freigabe. K9 legt das geprüfte Windows-x64-Vulkan-ZIP b13642 fest. Andere Releases bleiben bis zur Qualifikation gesperrt. Setup gesondert freigeben. Siehe docs/guides/CANDIDATE.de.md im Quellpaket.


Für die vollständige Bedienungsanleitung siehe
`docs\guides\LAIS-1.1.0-Anwenderhandbuch-DE.pdf` bzw. die gleichnamige Markdown-Datei im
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
Sicherung und Katalog/Modelle beibehalten; kein Formatwechsel gegenüber 1.0.0.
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
