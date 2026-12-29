# LAIS
## Local Artificial Intelligence Starter

**Anwenderhandbuch | Version 1.1.0**

Textausgabe · Version 1.1.0 · 30. Dezember 2026
Enrico Lefass · Windows 11 x64

**Deine KI. Dein Rechner. Deine Entscheidung.**

Dieses Handbuch erklärt die tägliche Arbeit mit einer bereits eingerichteten lokalen KI und die Einrichtung und Wartung durch erfahrene Anwender. Diese erste Textausgabe nutzt gekennzeichnete Konsolenbeispiele. Original-Screenshots von Windows und Browser werden in einer späteren Dokumentationsrevision ergänzt.

**Wegweiser**

- Kapitel 01–03: Alltag und erste Hilfe
- Kapitel 04–06: Einrichtung und Modellstart
- Kapitel 07–11: Modelle, Speicher und Wartung
- Kapitel 12–16: Agenten, Diagnose und Referenz

## 1.1.0 | Vor dem Wechsel

**Begrenzte Betriebsfreigabe.** Recovery nach realem Hostneustart oder Stromausfall unter Last ist ungeprüft. Vor dem Wechsel offene Aufträge mit der zugehörigen vertrauenswürdigen Version abschließen. Launcher, Konfiguration, Katalog und Belege zusammen sichern. Bei unklarer Zuordnung stoppen. Keine Journale oder Freigabebelege entfernen. Eine offene Zielkopie bleibt auch ohne Journal gesperrt.

Für Start und Doctor ist das qualifizierte Windows-x64-Vulkan-Paket llama.cpp b13642 mit 52 geprüften Komponenten erforderlich. Bei UNKNOWN den bisherigen funktionsfähigen Bestand behalten. Der RAM-Prompt-Cache (--cache-ram, 0 bis 16384 MiB, Standard 1024) ist getrennt von KV-Cache und Dateicache. 0 deaktiviert den RAM-Prompt-Cache im geprüften Profil. Effektiven Kontext und Speicherreserven vor Agentennutzung prüfen.

OpenCode 2.x wird über die eindeutige Ausgabe von --version geprüft. Bun 1.4.4 bezeichnet die Laufzeit. Nur vertrauenswürdige Programme mit lais doctor --agent-version prüfen. Pfad und SHA-256 vor Freigabe prüfen. Eine unklare Programmversion sperrt den Start. Werkzeug- und Skill-Erkennung belegt keine automatische Übergabe.

Für Coding-Vergleiche das unveränderte fixtures\probe-c89 als Referenz und je Versuch ein neues lokales Arbeitsverzeichnis verwenden. Nur vertrauenswürdige, isolierte Projekte zulassen. Die Anleitung in [Betrieb und Recovery](CANDIDATE.de.md) beschreibt Registrierung, unabhängige Prüfung und Grenzen.


# 01 | Dein erster Chat
*Für alle Anwender · Keine Programmierkenntnisse erforderlich*

LAIS ist ein Starter für eine KI auf deinem PC. Du kannst im Browser Fragen stellen, Texte entwerfen und Ideen sammeln. Die Antworten werden von einem lokalen KI-Modell erzeugt.

**Voraussetzung:** Der Rechner wurde bereits eingerichtet, das gewünschte Modell ist vollständig vorhanden, und die passende Grafikkarte ist angeschlossen. Falls du nicht weißt, ob das zutrifft, bitte denjenigen um Hilfe, der LAIS eingerichtet hat.

## Drei Schritte zum Chat

1. **Starten:** Öffne den Ordner, in dem LAIS eingerichtet wurde. Doppelklicke auf `lais.cmd`. Wähle im Menü **5**, wenn das vorbereitete Dual-Profil mit lokalen Dateien genutzt werden soll. Falls für deinen PC ein anderer Startbefehl vereinbart wurde, benutze diesen stattdessen (siehe Kapitel 05).
2. **Warten:** Ein schwarzes Konsolenfenster zeigt den Ladevorgang. Lasse es geöffnet. Erst wenn der Server auf Antworten wartet, ist der Chat verfügbar. Je nach Modell und Rechner dauert das einige Sekunden bis mehrere Minuten.
3. **Chat öffnen:** Starte `lais.cmd` ein zweites Mal und wähle **12**. Dein Standardbrowser öffnet sich. Alternativ gib in der Adresszeile `http://127.0.0.1:8080/` ein.

> Wichtig: Das erste Fenster ist der laufende KI-Server. Schließe es nicht, solange du chatten möchtest. Das zweite Fenster darf nach dem Öffnen beendet werden.

## So sieht das Menü aus

Konsolenauszug aus der Menüdefinition (gekürzt):

```text
LAIS / Local Artificial Intelligence Starter
  2   Status und Verzeichnisse
  5   Dual aus models starten, offline
  7   Werkzeugtest am laufenden Server
  8   Offline-Selbsttest
 12   Lokalen Browser-Chat oeffnen
  0   Beenden
Auswahl:
```

Wähle die Nummer durch Eingabe und drücke Enter. Das Menü startet jeweils eine Aktion; es läuft nicht als dauerhaftes Dashboard.

# 02 | Chatten und beenden
*Für alle Anwender*

## Eine Frage stellen

Schreibe in das Eingabefeld des Browser-Chats und sende deinen Text ab. Die konkrete Oberfläche stammt von llama.cpp und kann sich mit dessen Version ändern.

Beispiele für den Alltag:

- „Formuliere daraus eine freundliche E-Mail an unseren Vermieter.“
- „Erkläre mir, was dieser Begriff bedeutet, ohne Fachwörter.“
- „Schlage mir fünf Ideen für einen Ausflug vor. Nutze nur die Informationen, die ich dir genannt habe.“
- „Fasse diesen Text in drei kurzen Sätzen zusammen.“

Du kannst auf eine Antwort eingehen und jederzeit nachfragen. Wenn die KI etwas falsch versteht, korrigiere sie. Eine Antwort ist kein Beweis, dass eine Information stimmt.

## Was bedeutet lokal?

Der vorbereitete Modellbetrieb nutzt standardmäßig keinen Modelldownload. Der Chat spricht mit dem KI-Server auf deinem eigenen Rechner; die Adresse beginnt mit 127.0.0.1. Die KI hat dadurch weder automatisch Zugriff auf deine Dateien noch eine eingebaute Internetsuche.

> **Privatsphäre:** Lokaler Betrieb bedeutet nicht, dass die gesamte Umgebung eine Sicherheits-Sandbox ist. Der Server hat standardmäßig keine API-Authentifizierung; auch Browser-Anfragen können die lokale Schnittstelle erreichen. Nicht für andere Rechner freigeben, bei Nichtbenutzung beenden. Vertrauliche Inhalte, Kundendaten und Passwörter gehören nicht in einen ungeprüften Chat. Chatverlauf und native Protokolle können lokal gespeichert werden. Prüfe bei sensiblen Inhalten auch die Browser- und Agenteneinstellungen.

## Richtig beenden

1. Warte, bis die Antwort fertig ist, oder brich sie in der Oberfläche ab, sofern angeboten.
2. Schließe den Chat-Tab.
3. Wechsle in das ursprüngliche Serverfenster und drücke **Strg+C**. Bestätige eine eventuelle Abfrage zur Beendigung mit J.
4. Erst danach darf ein angeschlossener Modellspeicher sicher ausgeworfen oder der Rechner ausgeschaltet werden. Vergewissere dich, dass keine Storage-Operation mehr läuft.

Nur das Schließen des Browsers beendet den Server nicht. Wenn jemand anderes den lokalen Server benutzt, stimme dich vorher ab.

# 03 | Wenn etwas nicht funktioniert
*Für alle Anwender*

| Beobachtung | Was du tun kannst |
|---|---|
| Die Seite öffnet sich nicht. | Ist das erste LAIS-Fenster noch offen? Warte das Laden ab. Starte den Chat erneut mit Menü 12. |
| Die KI antwortet langsam. | Warte ab. Große Modelle und lange Gespräche benötigen Zeit und Speicher. |
| Eine rote Warnung erscheint. | Fotografiere oder kopiere die Meldung. Schließe nicht blind laufende Wartungsvorgänge und lösche nichts. |
| Das Fenster meldet „Port 8080“. | Vielleicht läuft bereits ein Server. Keine zweite Instanz starten; bei Bedarf den Administrator fragen. |
| „Modelldatei fehlt“ oder „Keine nutzbare lokale Quelle“. | Prüfe, ob die vorbereitete externe SSD angeschlossen ist. Nicht ungefragt herunterladen oder Dateien verschieben. |
| Abfrage „[j/N]“. | J = Zustimmung, N oder Enter = ablehnen. Bei unbekannten Änderungen Enter drücken. |
| Die Antwort erscheint falsch. | Frage anders, bitte um Begründung und überprüfe wichtige Aussagen unabhängig. |

## Sichere Auskünfte zur Diagnose

Im LAIS-Menü kannst du **2** (Status), **8** (Offline-Selbsttest) oder **9** (Hilfe) auswählen. Diese Befehle installieren keine Programme und starten kein KI-Modell. Der Selftest benutzt kleine, künstliche Testdaten, nicht deinen Modellbestand.

Wenn der Server läuft, prüft **7** den lokalen KI-Werkzeugaufruf. Dabei werden zwei kleine Anfragen an das lokale Modell gesendet. Es werden keine vom Modell vorgeschlagenen Befehle ausgeführt.

## Für den Administrator

Übermittle die genaue Fehlermeldung und den Zeitpunkt. Arbeite nicht auf Verdacht mit Task-Kill, Löschen von Sperrdateien, Kopieren nach Systemverzeichnissen oder Änderungen an der Windows-Ausführungsrichtlinie.

# 04 | Einrichtung und Aktualisierung
*Administration · Einmalige Vorbereitung*

## System und Installation

LAIS 1.0 ist eine einzelne CMD-Datei, die Windows PowerShell 5.1 und .NET verwendet. Keine separate Python-, Node.js- oder PowerShell-7-Installation ist erforderlich. Das eigentliche Sprachmodell läuft in llama.cpp mit Vulkan; die Agenten sind optionale Programme. Voraussetzung sind ausreichend Datenträgerplatz, RAM/VRAM, passende Vulkan-Treiber und ein beschreibbarer lokaler Tools-Ordner.

Prüfe zuerst die beigefügte SHA-256-Datei mit dem berechneten Archivhash (PowerShell):

```powershell
Get-FileHash .\LAIS-v1.1.0.zip -Algorithm SHA256
```

Vergleiche den Hash mit der zu genau diesem Archiv gehörenden .sha256-Datei. Ein Hash bestätigt Inhaltsgleichheit, nicht automatisch die Vertrauenswürdigkeit einer Quelle.

Entpacke erst nach dem Vergleich das LAIS-Paket in einen separaten Ordner. Öffne PowerShell dort und führe aus:

```powershell
.\lais.cmd selftest
.\lais.cmd setup "C:\KI-Tools" --plan
.\lais.cmd setup "C:\KI-Tools"
```

Prüfe den Zielpfad und jede Download-Abfrage. LAIS speichert den Tools-Pfad pro Benutzer; vorhandene Werkzeuge bleiben erhalten. Bei abweichenden LAIS-Dateien fragt Setup nach Sicherung und Austausch. Updates sind ein eigener Befehl.

## Aus jeder Konsole aufrufen

LAIS verändert PATH nicht automatisch. Ein Administrator kann den Tools-Ordner bewusst zum Benutzer-PATH hinzufügen. Prüfe danach in einer neuen PowerShell mit `where.exe lais`, welche Datei verwendet wird. Ohne PATH: `& 'C:\KI-Tools\lais.cmd' status`.

## Aktualisieren

Beende Server, Agenten und Wartung geordnet. Prüfe aus dem bisherigen Tools-Ordner:

```powershell
lais update --plan
lais update --check
lais update llama
lais update opencode
```

Einzelne Pakete: llama, opencode, apogee, crush. `--plan` ist offline; `--check` fragt nach Zustimmung Versionsinformationen und Release-Metadaten ab. Ein tatsächliches Update erfordert Bestätigung, prüft das Archiv und verwaltet den Austausch. Versionspins für Setup sind nicht mit der jeweils aktuellen installierten Version gleichzusetzen. LAIS selbst wird mit einem neuen LAIS-Paket über Setup aktualisiert; anschließend Selftest und Status prüfen.

# 05 | Hardwareprofile und Start
*Administration · Das passende Profil auswählen*

Die eingebauten Profile stammen aus einem Testsystem mit externer AMD Radeon RX 6900 XT (16 GiB) und NVIDIA GeForce RTX 4080 Laptop GPU (12 GiB). Die Namen sind keine Garantie, dass andere Hardware ausreicht. Speicherbedarf und Modellqualität hängen von Modell, Quantisierung und Kontext ab.

| Profil | Vorgabemodell | Gerätewahl |
|---|---|---|
| dual | q4: Qwen4 35B A3B | AMD + NVIDIA |
| solo | q4: Qwen4 35B A3B | AMD |
| dense | q38: Qwen3.8 27B | AMD + NVIDIA |
| mobil | q35: Qwen3.5 9B | NVIDIA |

`lais devices` zeigt die tatsächlich gefundenen Vulkan-Geräte. Kennungen können sich ändern. Eine explizite Liste ersetzt die Profilgerätewahl, etwa `--devices Vulkan1:Vulkan2`, aber nur, wenn diese Nummern tatsächlich die gewünschten Karten sind.

```powershell
lais status
lais devices
lais start dual --plan
lais start mobil --model q35 --local --plan
```

Der Startplan startet keinen Prozess, lädt kein Modell herunter und prüft keine frischen Hashes. Automatische GPU-Zuordnung ist dabei nicht live bestätigt; überprüfe sie mit devices.

## Bewährtes Beispiel für das Dual-Testsystem

Mit registriertem Alias qwen4 und vorhandener MTP-Datei:

```powershell
lais start dual --model qwen4 --mtp --64k --q8 `
  --reasoning default --load-mode none --plan
```

Nach Prüfung `--plan` entfernen. Dieses Profil wurde auf der beschriebenen Dual-GPU-Konfiguration mit lokalem Tool-Calling getestet, nicht auf jeder Hardware. Ohne registrierten Alias qwen4 kann die eingebaute Modellkennung q4 verwendet werden. Nicht den Profilwechsel mit dem Wechsel des physischen Speichers verwechseln.

Im zweiten Terminal:

```powershell
lais test
lais chat
```

Der Windows-Abbruch Strg+C beendet den in der Vordergrund-Konsole gestarteten Server. Kein automatischer Neustart und kein automatischer GPU-Fallback durch LAIS.

# 06 | Modelle und Startparameter
*Administration · Lokale Quellen, Kontext und Qualität*

## Woher kommt das Modell?

| Quelle | Bedeutung |
|---|---|
| Standard | Lokale Dateien bevorzugen; andernfalls vorhandenen Repository-Cache offline versuchen. |
| --local | Nur lokal bereitgestellte Dateien. Registrierte Modelle folgen ihrem Katalog/Tier. |
| --hf-cache | Vorhandenen HF-Cache offline nutzen (nur nicht registrierte Repository-Modelle). |
| --download | Explizit erlaubter Repository-Bezug nach Zustimmung (nur nicht registrierte Repository-Modelle). |

`lais models` zeigt integrierte Kennungen und gefundene GGUF-Dateien. `lais model list` zeigt den verwalteten Katalog. Ein vollständiger Split muss alle erwarteten Teile enthalten. HF-Cache-Dateien und Dateigröße allein beweisen keine Integrität. Registrierte Modelle werden bei einem echten Start frisch verifiziert; keine stille Ausweichwahl zum Download.

## Startoptionen (auch in der Diagnose-Vorschau)

| Option | Wirkung |
|---|---|
| --model ID | Integrierte Kennung q4/q38/q35/inkling, registrierte ID/Alias oder lokaler GGUF-Dateiname. |
| --64k / --ctx N | Kontext: 65.536 bzw. 1.024 bis 262.144 Tokens; Standard 32.768. Nicht kombinieren. |
| --q8 / --kv f16, q8_0, q4_0 | Cache-Quantisierung, alternative Angaben; Standard f16. Speicherbedarf und Qualität können variieren. |
| --mtp | Nur dual + kompatibles q4 mit zusätzlichem Draft-Modell. |
| --reasoning default, medium, high, xhigh | Denkaufwand; default übergibt keinen Effort-Schalter. --xhigh ist alternative Kurzform, nicht bei mobil. |
| --load-mode auto, none | Nativen Lademodus ausdrücklich setzen; sonst Backend-Vorgabe. |
| --temp / --top-k / --top-p / --min-p | Sampling; Temperatur 0..2, top-k 0..200, Wahrscheinlichkeiten 0..1. Dezimalpunkt verwenden. |
| --tier 1 oder 2 | Bei registriertem Modell lokale Quelle ausdrücklich wählen. Tier 3 ist nie Inferenzquelle. |
| --verbose / --raw-log | Diagnose mit nativen Details; raw-log nur start. Logs können Inhalte enthalten. |

Ändere bei Leistungstests jeweils nur eine Einstellung. Nicht jede Kontextgröße oder jeder Denkmodus wird von jedem Backend/Modell unterstützt. Ein Test des Modelltexts ersetzt keinen Tool-Calling-Test.

# 07 | Katalog: Modelle verwalten
*Administration · IDs, Namen und Prüfsummen*

Der Katalog ist das Verzeichnis der verwalteten Modelle. Ein Bundle besteht aus allen Teilen, die zu einer definierten Modellversion gehören, und ggf. zusätzlichen Draft- oder Projektor-Dateien. Im Manifest stehen Dateiname, Rolle, exakte Bytes und SHA-256. Die erwarteten Werte werden bei Adoption festgelegt und nicht still neu geschrieben.

## Ein Modell mit einem Namen versehen

Beispiel mit einer bereits vollständig bereitgestellten Datei in Tier 2. Der Name ist ein Platzhalter und muss gegen den echten Dateinamen ausgetauscht werden:

```powershell
lais model register mein-modell Mein-Modell.gguf `
  --tier 2 --aliases chat:daily --plan
```

Entferne --plan erst nach Kontrolle. Die bestätigte Registrierung hasht die vorhandenen Dateien und speichert den Katalog; keine Kopie oder Löschung. Bei Split-Modellen alle Teile in einem Aufruf nennen. Eine bereits registrierte Datei darf nicht einem anderen Bundle zugeordnet werden.

```powershell
lais model list
lais model verify mein-modell --tier 2
lais model alias add mein-modell schreibassistent
lais model alias remove schreibassistent
```

Alias add/remove und policy ändern den Katalog direkt; dort ist --plan nicht implementiert. Bei Alt-Katalogeinträgen ohne Manifest: `lais model adopt mein-modell --tier 2 --plan`, danach gegebenenfalls ohne --plan. Bereits adoptierte Hashes werden nicht durch adopt ersetzt.

## Whisper als Sprachmodell-Asset

Eine Whisper-Datei kann ebenfalls registriert, verifiziert und archiviert werden:

```powershell
lais model register whisper-large-v3-turbo `
  ggml-large-v3-turbo-q5_0.bin --backend whisper `
  --aliases whisper:stt --tier 1 --plan
```

Das verwaltet das Asset, installiert aber keinen Whisper-Server und führt keine Transkription aus. Whisper kann nicht über `lais start` gestartet werden.

# 08 | Speicher: Hot, Warm und Cold
*Administration · Ein Überblick*

Bei einer lokalen KI sind die Modelldateien groß. LAIS verwaltet die Orte, an denen Kopien liegen. Diese Speicherorte sind nicht dasselbe wie GPU-Speicher (VRAM), in dem die Inferenz läuft.

| Tier | Bedeutung | Beispiel |
|---|---|---|
| 1 Hot | Lokaler schneller Speicher für häufig verwendete Modelle. | C:\KI-Tools\models |
| 2 Warm | Separater lokaler Datenträger für die aktive Bibliothek. | E:\KI-Tools\models |
| 3 Cold | Netzwerkarchiv; nur explizite Wartungszugriffe. | \\NAS\KI\models |

Die Pfade sind Beispiele. Hot und Warm müssen unterschiedliche Volumes sein. Warm wird anhand einer Marker-Datei und relativem Pfad gefunden, nicht dauerhaft anhand eines Laufwerksbuchstabens.

## Einmalig konfigurieren

Ordner zuerst anlegen, vorhandene Dateien und Backups prüfen, Server/Agenten beenden.

```powershell
lais storage configure --warm-root "E:\KI-Tools\models" `
  --cold-root "\\NAS\KI\models" --plan
```

Danach ohne --plan und nach Bestätigung speichern. Der Cold-Pfad wird hierbei nur eingetragen, nicht abgefragt. Für die explizite Bindung an das richtige Archiv:

```powershell
lais storage cold-adopt --plan
lais storage cold-adopt --apply
lais storage status
```

Die Adoption schreibt bzw. verifiziert den Marker, nicht die Modelldateien. Verwende keine manuell kopierten oder gelöschten Marker, keine Junctions und keine umgebogenen Modellverzeichnisse.

> Der Storage-Status greift nicht auf das NAS zu. „Cold: NICHT ABGEFRAGT“ ist erwartetes Verhalten, kein Fehler.

# 09 | Regeln für Modellkopien
*Administration · Policy und Status*

| Policy | Verhalten |
|---|---|
| adaptive | Nutzungsbasierte Auswahl/Promotion; expliziter Reclaim nur nach den Sicherheitsbedingungen. |
| persistent | Pflichtkopien auf festgelegten Tiers; gegen automatischen Reclaim geschützt. Fehlende Kopien werden nicht automatisch repariert. |
| fixed | Ein festgelegtes Tier; keine automatische Verdrängung, nur lokale Tiers startbar. |
| manual | Keine automatische Tier-Auswahl; Start mit explizitem --tier 1 oder 2. |

Beispiel einer bereits registrierten KI, die in allen drei Tiers erhalten bleiben soll:

```powershell
lais model policy qwen4 --mode persistent --tiers 1:2:3
lais model policy whisper --mode persistent --tiers 1:2:3
lais storage status
```

Die Policy allein kopiert keine Modelldatei. Eine explizite lokale Tier-Wahl beim Start hat Vorrang vor der automatischen Quellenauswahl. Prüfe die lokalen Tiers mit model verify und archiviere bewusst über sync. Verwende Doppelpunktlisten (1:2:3) für PowerShell und CMD.

## Status richtig lesen

| Anzeige | Bedeutung |
|---|---|
| SizeOnly | Erwartete Dateien und Größen passen; kein aktuell frisch berechneter Hash. |
| Verified | In der gerade ausgeführten Prüfung verifiziert. Nicht dauerhaft garantiert. |
| Incomplete | Dateien fehlen. |
| Corrupt | Ungültige Größe oder bei Hashprüfung falscher Hash. |
| Unadopted | Bundle noch ohne Manifest. |
| Pending | Offene Transfer-/Reclaim-Transaktion; nicht starten oder manuell löschen. |
| Offline | Quelle nicht erreichbar/konfiguriert. |

Bei einer laufenden Prüfung bedeutet 100 % Lese- oder Kopierfortschritt noch nicht zwangsläufig SHA-256 OK. Warte auf die abschließende Erfolgsmeldung.

# 10 | Kopieren, archivieren, zurückholen
*Administration · Explizite Transfers*

Vor Storage-Wartung: Server und bekannte Inferenzprogramme beenden, andere Wartungsprozesse abwarten. LAIS 1.0 sperrt parallel kollidierende Abläufe. Einen Storage-Lock nicht durch das Entfernen der Lock-Datei umgehen.

| Befehl | Richtung |
|---|---|
| sync --promote ID | Warm (2) nach Hot (1) |
| sync --archive ID | Warm (2) nach Cold (3) |
| sync --pull ID | Cold (3) nach Warm (2) |

Bei jedem Transfer zuerst planen, anschließend bewusst ausführen. ID durch den registrierten Namen oder Alias ersetzen:

```powershell
lais sync --archive qwen4 --plan
lais sync --archive qwen4 --apply
lais sync --pull mein-modell --plan
lais sync --pull mein-modell --apply
lais sync --promote mein-modell --plan
lais sync --promote mein-modell --apply
```

Jede ausgeführte Aktion prüft vollständige Quell- und Zielintegrität. Bereits identische Zieldateien werden nicht erneut kopiert, sondern geprüft. Kopien entstehen in einer Transaktion mit temporären Dateien; nach erfolgreicher Prüfung werden sie veröffentlicht. Cold erhält SHA-256-Sidecars. Der Quellbestand bleibt erhalten.

Konsolenauszug aus der nativen Whisper-Prüfung mit RC2 (gekürzt; Version 1.0.1 zeigt Zwischenstände in derselben Zeile):

```text
SHA-256 lesen: 547,45 / 547,45 MiB | 100%
Bundle SHA-256 OK: whisper-large-v3-turbo / Tier 2 -> 3
```

Bei einer Netzwerkverbindung mit rund 31 MiB/s dauert allein ein 32-GiB-Hashlauf ungefähr 17 bis 18 Minuten. Das ist nur ein Rechenbeispiel, keine garantierte Geschwindigkeit. Mehrere Prüfphasen können weitere Zeit benötigen.

## Unterbrechung

Bei Pending die genaue Fehlermeldung, Tier und Modell notieren. Keine .part-Dateien, Journale oder Prüfsummen händisch entfernen. Nach Prüfung von Quelle/Ziel und bei gestopptem Server dieselbe Transferaktion mit --apply --recover ausführen. Recovery ist kein allgemeiner Reparatur- oder Löschbefehl. Unklare Zustände bleiben gesperrt.

# 11 | Speicherwartung und Freigabe
*Administration · Nur bewusst ausführen*

```powershell
lais storage maintain --plan
lais storage maintain --apply
```

Der Plan ist lokal, ohne NAS-Zugriff und ohne Löschung. --apply kann bei adaptiven Modellen fällige Promotions durchführen und Verweildauer nach frischer Verifikation beobachten. Ohne --reclaim findet keine Löschung statt. Kein Hintergrunddienst, keine automatische Cold-Promotion beim Start, keine automatische Eviction beim Start.

## Standardwerte in storage.json

| Einstellung | Vorgabe / Bedeutung |
|---|---|
| HotReserveGiB / HotGoalGiB | 50 / 80 GiB freier Zielplattenplatz: Untergrenze und Planungsziel, nicht Modellbudget. |
| HotBudgetGiB | 0 = kein zusätzliches festes Hot-Budget. |
| TransferHeadroomGiB | 1 GiB zusätzliche Transferreserve. |
| PromoteCount / UsageWindowDays | 3 bestätigte Nutzungsbelege innerhalb 7 Tagen. |
| MinResidenceHours | 24 h beobachtete Mindestverweildauer. |
| HotIdleDays / WarmIdleDays | 3 / 30 Tage ohne maßgebliche Nutzung. |

Nur der Administrator darf nach Sicherung der Konfiguration und bei gestoppten Prozessen diese numerischen Werte ändern; `storage configure` setzt Pfade/Marker, nicht diese Einzelwerte. Keine Änderungen an Marker, Schema oder unbekannten Feldern. Ein ungültiges Schema wird abgelehnt.

## Reclaim: eine Kopie gezielt entfernen

Nur ein adaptives Modell mit ausreichender Verweildauer und frisch verifiziertem unabhängigen Backup ist zulässig. Hot braucht eine intakte Warm-Kopie, Warm eine intakte Cold-Kopie samt Sidecars. Es gibt keinen Cold-Reclaim.

```powershell
lais storage observe mein-modell --tier 1 --plan
lais storage observe mein-modell --tier 1 --apply
lais storage reclaim mein-modell --tier 1 --plan
```

**Achtung: Erst wenn alle Bedingungen erfüllt und das Backup geprüft sind**, darf der Administrator reclaim mit --apply bestätigen. Für Wartung mehrerer Kandidaten ist `storage maintain --apply --reclaim` vorgesehen; zusätzlich --include-cold erlaubt dabei Warm-Reclaim mit expliziter Cold-Prüfung. Bei --recover nur die unterbrochene, konkret identifizierte Reclaim-Transaktion fortsetzen.

# 12 | Coding-Agenten und Projekte
*Fortgeschrittene Anwender · Für Programmierung, nicht nötig für den Chat*

Ein Agent ist mehr als ein Chat: Er kann Werkzeuge benutzen, Dateien lesen und je nach Freigabe ändern und Befehle ausführen. LAIS vermittelt den Start, stellt aber keine allgemeine Sicherheits-Sandbox bereit.

| Agent | Rolle in LAIS |
|---|---|
| OpenCode | Optional; Start mit --standalone, projektlokale Konfiguration. |
| Apogee | Optional; lokaler Endpoint/Modellalias per CLI, Ask-Before. |
| Crush | Optional; lokale crushrc, Start als lokaler Prozess. |
| Browser-Chat | Separater Chat im llama.cpp-Browser; kein Coding-Agent. |

Vor dem Agentenstart Server in erster Konsole starten, in zweiter Konsole in eine vertrauenswürdige Projektkopie wechseln:

```powershell
Set-Location C:\Projects\MeinProjekt
lais agents
lais init opencode --64k --plan
lais init opencode --64k
lais agent opencode --plan
lais agent opencode
```

Kontextangabe an den laufenden Server anpassen (64k nur bei entsprechender Serverkonfiguration). Eine vorhandene Konfiguration wird nicht überschrieben; bei Abweichungen prüfen, nicht einfach löschen. Apogee benötigt keine von LAIS erzeugte Projektdatei; `lais init apogee --plan` zeigt dies. `lais init crush --ctx 32768 --plan` zeigt die geplante lokale crushrc. Danach bewusst initialisieren und `lais agent crush` starten. Agentnamen sind alternativ opencode, apogee, crush; Standard bei init/agent ist opencode.

## Regeln für kontrollierte Arbeit

- Nur innerhalb einer isolierten Projektkopie arbeiten. AGENTS.md und vertrauenswürdige Skills (z. B. .claude/skills) als Vorgaben bereitstellen, nicht als technisch garantierte Sicherheitsgrenze betrachten.
- Globale Agenten-, Provider-, MCP- und Web-Einstellungen selbst prüfen. Lokales Modell bedeutet nicht zwingend Netzwerkisolation des Agenten.
- Tool-Ausführung und Änderungen prüfen. Unbeaufsichtigte Nachtarbeit ist kein garantierter LAIS-1.0-Workflow.
- Nach Agentenende Prozesse prüfen. Ein bekannter verbliebener gemeinsamer OpenCode-Dienst kann bewusst mit `opencode service stop` beendet werden, wenn keine anderen Sitzungen ihn nutzen.

# 13 | Diagnose und Qualität
*Administration · Was ein erfolgreicher Test beweist*

| Befehl | Zweck |
|---|---|
| lais selftest | Offline-Regressionen mit synthetischen Testdateien; keine produktive KI-Inferenz. |
| lais test | Zwei lokale API-Runden, definierter Werkzeugname/Argumente/Rückgabe; kein Modellbefehl ausgeführt. |
| lais doctor | Pfade, Geräte, Konfiguration, Logs, API- und Modellbelege; keine Modell- oder Agentenstarts. |
| lais doctor dual --agent-version | Zusätzlich installierte Agentenversionen per CLI prüfen. |
| lais bench api --cache unknown | API-Test samt lokaler Ergebnisdatei. |
| lais bench coding --cache unknown --agent apogee | Isolierter C89-Vergleich mit unabhängigen Tests; nur im vorbereiteten Probe-Projekt. |

Für Benchmarks: cold = Neustart ohne vorherigen Chat-Auftrag, warm = vorgewärmt, unknown = nicht klassifizierbar. Cold und warm sind keine garantierten internen Cachezustände; Modell-Warm-up ist möglich. Vergleichbarkeit verlangt identische Aufgabe, Hardware, Modell, Parameter und nachvollziehbare Bedingungen.

## Den Selftest lesen

Tatsächlicher RC4-Windows-Selftest (gekürzt; historisches Beispiel):

```text
Synthetisches Testbundle: fixture-model
  test.Q4_K_M-00001-of-00002.gguf | 14 B | Rolle: main
  test.Q4_K_M-00002-of-00002.gguf | 14 B | Rolle: main
C/04 [copy-journal] Promotion: Abbruch bei journal,
  anschliessend Recovery
OK. Phase C: 17 Szenarien, 110 Regressionsfaelle.
```

Das ist ein absichtlich kleiner Testbestand, keine Inventarisierung deiner realen Modelle. Ein simulierter Abbruch ist kein Produktionsfehler. Erst die abschließende OK-Meldung und Exitcode 0 zeigen Erfolg. In PowerShell nach dem Befehl `$LASTEXITCODE` prüfen.

## Protokolle und Datenschutz

Server- und Benchmarkprotokolle liegen unter Tools\logs, je Sitzung getrennt. doctor ordnet historische Belege nur bei nachweisbarer Zuordnung zum laufenden Listener zu. Task-Manager-Auslastung allein beweist weder Modellplatzierung noch GPU-Compute. Native Debuglogs können Eingaben, Pfade oder Kontext enthalten; vertrauliche Daten vor Weitergabe entfernen.

# 14 | Befehlsübersicht
*Administration · Teil 1: Betrieb und Agenten*

| Befehl | Funktion |
|---|---|
| lais | Interaktives Menü (auch Doppelklick auf lais.cmd). |
| lais help | Alle implementierten Befehle und Optionen. |
| lais setup [PFAD] [--plan] | Tools-Ordner und optionale Werkzeuge einrichten. |
| lais update [PAKET] [--plan oder --check] | Update planen, prüfen oder ohne diese Optionen bestätigt installieren. |
| lais status | Pfade und Werkzeuge anzeigen. |
| lais devices | Vulkan-Geräte anzeigen. |
| lais models | Eingebaute Modellkennungen und lokale Dateien. |
| lais start [PROFIL] [OPTIONEN] | Server im Vordergrund starten. |
| lais doctor [PROFIL] [OPTIONEN] | Diagnose und Startvorschau, ohne Modellstart. |
| lais test | Lokale API und Werkzeugaufruf prüfen. |
| lais selftest | Offline-Selbsttest. |
| lais chat [--plan] | Lokalen Browser-Chat öffnen. |
| lais agents | Verfügbare Agenten und erkannte Prozesse. |
| lais agent [AGENT] [--plan] | Agent im aktuellen Projekt starten. |
| lais init [AGENT] [--ctx N oder --64k] [--plan] | Projektkonfiguration für OpenCode/Crush; Apogee ohne Kontextoptionen. |
| lais bench api --cache ZUSTAND | API-Benchmark. |
| lais bench coding --cache ZUSTAND [--agent AGENT] | Coding-Benchmark im vorbereiteten Probe-Projekt. |
| lais capabilities --json | Werkzeuge und Skills passiv erfassen. |
| lais bench fixtures | Registrierte Testverzeichnisse anzeigen. |
| lais bench cache --cache cold | Fünf Anfragen an eine frische lokale Sitzung. |

PROFIL: dual, solo, dense, mobil. AGENT: opencode, apogee, crush. PAKET: llama, opencode, apogee, crush. ZUSTAND: cold, warm, unknown.

`--tools "D:\KI Tools"` wählt einen Tools-Ordner für den jeweiligen Aufruf aus; nur beim bestätigten setup wird dieser gespeichert. Danach gelten LAIS_TOOLS, gespeicherte Auswahl und die Starter-Vorgabe in dieser Reihenfolge. Pfade mit Leerzeichen in Anführungszeichen setzen. Die vollständigen Startoptionen stehen in Kapitel 06.

# 15 | Befehlsübersicht
*Administration · Teil 2: Modelle und Storage*

| Befehl | Funktion |
|---|---|
| lais model [list] | Verwaltete Modelle anzeigen. |
| lais model register ID DATEI... [--tier 1 oder 2] [--backend llama oder whisper] [--aliases A:B] [--plan] | Bundle aus vorhandenen Dateien registrieren. |
| lais model adopt ID --tier 1 oder 2 [--plan] | Alt-Eintrag ohne Hashes adoptieren. |
| lais model verify ID --tier 1 oder 2 | Aktuell vollständigen Hash prüfen. |
| lais model alias add ID NAME | Alias ergänzen. |
| lais model alias remove NAME | Alias entfernen. |
| lais model policy ID [--mode MODUS] [--tiers 1:2:3 oder --tier N] | Policy speichern. |
| lais storage [status] | Lokaler Tier- und Katalogstatus. |
| lais storage configure --warm-root PFAD --cold-root UNC [--plan] | Pfade und Warm-Marker konfigurieren. |
| lais storage cold-adopt --plan oder --apply | Cold-Marker explizit binden. |
| lais storage observe ID --tier 1 oder 2 --plan oder --apply | Bundle verifizieren und Verweildauer beobachten. |
| lais storage reclaim ID --tier 1 oder 2 --plan oder --apply [--recover] | Nur bei erfüllten Bedingungen Kopie entfernen. |
| lais storage maintain --plan oder --apply [--reclaim [--include-cold]] | Wartung; Löschung nur ausdrücklich mit reclaim. |
| lais sync --pull/--archive/--promote ID --plan oder --apply [--recover] | Bündel vollständig übertragen/verifizieren; Quelle bleibt. |
| lais model rename ID NEWID --plan | Neue Kennung prüfen. |
| lais model unregister ID --plan | Austragen samt Aliasen und Richtlinie prüfen. Dateien bleiben erhalten. |
| lais sync --demote ID --plan | Geprüfte Kopie von Hot nach Warm planen. Hot bleibt erhalten. |

Nach Prüfung --plan durch --apply ersetzen. Umbenennen und Austragen setzen Nutzung und Verweildauer zurück. Vor Reclaim neu beobachten.

MODUS: adaptive, persistent, fixed, manual. DATEI... bedeutet mindestens ein Dateiname; Split-Modelle vollständig angeben. Anstelle von ID kann ein eindeutiger registrierter Alias stehen. Alternativen in dieser Tabelle sind keine wörtlich einzugebenden Befehle. --recover nur zusammen mit --apply für eine passende offene Transaktion; --reclaim nur zusammen mit --apply, --include-cold nur zusammen mit --reclaim. Tier 3 ist kein direkter Inferenzpfad.

# 16 | Begriffe und weitere Hinweise
*Für alle Anwender*

| Begriff | Erklärung |
|---|---|
| Modell | Die gespeicherten Werte, mit denen die KI Antworten erzeugt. |
| Inferenz | Das Berechnen einer Antwort mit einem bereits geladenen Modell. |
| Server | Programm, das das Modell lädt und Anfragen beantwortet. |
| Token / Kontext | Textbaustein / Menge an Informationen, die das Modell in einer Anfrage verarbeiten kann. |
| GGUF | Dateiformat für Modellgewichte. |
| MTP | Zusatzmodell für Vorschlagstokens; nur kompatible Konfigurationen. |
| Bundle / Manifest | Zusammengehörige Dateien / ihre Namen, Rollen, Größen und Prüfsummen. |
| Hash (SHA-256) | Digitaler Fingerabdruck einer Datei. Änderung auch nur eines Bytes verändert praktisch immer den Hash. |
| Tier / Policy | Speicherebene / Regel, wo und wie Kopien verwaltet werden. |
| Reclaim / Recovery | Freigabe einer geprüften zusätzlichen Kopie / Fortsetzen einer unterbrochenen Transaktion. |
| Agent | KI-gestützter Werkzeugnutzer, der im Rahmen seiner tatsächlichen Berechtigungen handeln kann. |
| Fixture | Kleine synthetische Testdatei, kein echtes Sprachmodell. |

LAIS ist freie Software unter ISC-Lizenz. Optionale Drittprogramme und Modelle werden nicht mitgeliefert und haben eigene Lizenzen und Bedingungen. Prüfe diese bei kommerzieller Verwendung. Technische Referenzen: `lais help`, README, ARCHITECTURE-STORAGE und der aktuelle Release-Testbericht im LAIS-Quellpaket.

## Bildplan für eine spätere Bildausgabe

Für die spätere Bildausgabe sind folgende Original-Screenshots auf dem Windows-Zielsystem vorgesehen: Startmenü (01), laufender Server kurz vor/bei Bereitschaft (01), Browser-Chat mit harmloser Beispielanfrage (02), Setup-Bestätigung (04), Status und Storage-Plan (08–09), kompakte SHA-256-Anzeige (10) und Selftest-Szenarien (13). Persönliche Pfade oder Inhalte vor Veröffentlichung anonymisieren. Die Konsolenauszüge dieser Textausgabe sind reale Quell-/Testbelege in Textform, keine Bildschirmfotos.

[English (Markdown)](LAIS-1.1.0-User-Manual-EN.md) · [English (PDF)](LAIS-1.1.0-User-Manual-EN.pdf)
