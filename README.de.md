# LAIS — Local Artificial Intelligence Starter

[English](README.md)

**Begrenzte Betriebsfreigabe.** Recovery nach realem Hostneustart oder physischem Stromausfall unter Last bleibt ungeprüft (N2). [Freigabeumfang](RELEASENOTES.de.md) · [Betriebsanleitung](docs/guides/CANDIDATE.de.md) · [Teststatus](docs/TESTSTATUS.de.md)

**Windows 11 x64 · Version 1.1.0**

Ein unabhängiges Open-Source-Projekt von Enrico Lefass.
*Kleine Werkzeuge. Vorhersehbares Verhalten. Lokale Intelligenz.*

LAIS ist ein einzelner CMD-Starter mit Windows PowerShell 5.1 und .NET
für optional separat installiertes llama.cpp (Vulkan), OpenCode, Apogee
und Crush. Er verwaltet Modellbundles, lokale Inferenz und explizite
Speicherwartung. Keine Python-, Node.js-, npm-, zusätzliche Shell- oder
Paketmanager-Installation erforderlich. Drittprogramme und Modelle sind
nicht enthalten.

## Einstieg

Das [Anwenderhandbuch](docs/guides/LAIS-1.1.0-Anwenderhandbuch-DE.md) und
seine [PDF-Ausgabe](docs/guides/LAIS-1.1.0-Anwenderhandbuch-DE.pdf) erklären
Chat, Installation, Modellverwaltung, Speicher, Agenten und Fehlerhilfe.
Die [Kurzreferenz](lais_quickstart.md) ist die kompakte Bedienungsübersicht.

Nach Vergleich des Release-ZIP mit seiner SHA-256-Datei in einen
temporären lokalen Ordner entpacken. In PowerShell dort:

```powershell
.\lais.cmd selftest
.\lais.cmd setup "C:\KI-Tools" --plan
.\lais.cmd setup "C:\KI-Tools"
```

Beschreibbaren lokalen Tools-Ordner wählen. Jede gewünschte Änderung und
jeden Download bestätigen. Den Ordner bei Bedarf selbst zum Benutzer-PATH
hinzufügen und eine neue Konsole öffnen; andernfalls den vollständigen
Pfad benutzen. Vor Aktualisierung von LAIS Server, Agenten und Wartung
beenden. Vorhandener Modellspeicher wird nicht automatisch migriert.

```powershell
lais status
lais devices
lais start dual --plan
lais start dual
```

Das beispielhafte Dual-Profil nutzt AMD RX 6900 XT plus NVIDIA RTX 4080
Laptop GPU; andere Vulkan-Geräte können explizit gewählt werden. Modelle
müssen zur tatsächlichen GPU-/RAM-Kapazität und Konfiguration passen.
Lokale GGUF-Dateien haben Vorrang; der optionale Hugging-Face-Cache wird
standardmäßig offline genutzt. Explizite Modelldownloads benötigen
Zustimmung. Bei bereitem Server in einer zweiten Konsole:

```powershell
lais test
lais chat
```

Zum Beenden den Chat schließen und Strg+C im Serverfenster drücken.
Allein das Schließen des Browsers beendet die Inferenz nicht.

## Funktionsumfang von 1.1.0

- Umbenennen und Austragen im Katalog, geprüfte Hot-Warm-Kopie, Coding-Fixtures, Benchmark-Nachweise nach Schema 2 und Kontextprüfung mit dem qualifizierten llama.cpp-Paket b13642.

- Geräte-/Profilwahl, explizite Modell- und Kontextoptionen, lokale Inferenz,
  Werkzeugaufruf-Test, Diagnose, Sitzungsprotokolle und Benchmarks.
- Optionale Agenteninstallation, Versionsprüfung und verifizierte Updates.
  Native CLI-Versionen sind maßgeblich, nicht PE-Metadaten. OpenCode
  Standalone, Apogee Vordergrund und Crush Lokalprozess bleiben getrennt.
- Stabile Modell-IDs, eigene Aliases, vollständige Bundle-Manifeste mit
  SHA-256 und Dateigrößen. Whisper-Dateien sind verwaltbare Assets; LAIS
  startet keinen Whisper-Inferenzserver.
- Hot (lokal), Warm (separates lokales Volume mit Marker), Cold (explizites
  NAS-Archiv). Persistent, fixed, manual und adaptive Policies; explizite
  Transfers und verifizierte, ausdrücklich aktivierte Löschung (Reclaim)
  mit Recovery.
- Kompakte Hash-/Transferfortschritte pro Datei und unabhängige Offline-
  Regressionstests mit winzigen synthetischen Testdateien.

`lais help` zeigt die aktuelle CLI-Syntax. Siehe
[Storage-Architektur](docs/specs/ARCHITECTURE-STORAGE.de.md),
[Agentenmatrix](docs/guides/AGENT-MATRIX.de.md) (datierter Vergleich),
[Teststatus](docs/TESTSTATUS.de.md) und [Änderungshistorie](CHANGELOG.de.md).
Die Programmausgabe bleibt deutsch.

## Sicherheit und Grenzen

Die Inferenzschnittstelle ist standardmäßig an 127.0.0.1:8080 gebunden.
Im getesteten Zustand gibt es keinen API-Key und CORS erlaubt alle Origins.
Nicht gegenüber anderen Hosts freigeben. Loopback ist keine Authentifizierung;
lokal und offline sind keine Betriebssystem-Netzwerktrennung. Server bei
Nichtbenutzung beenden. Effektive Agentenrechte, Provider, MCP/Web,
Firewall und erzeugte Befehle unabhängig prüfen. Isolierte Projektkopien
nutzen. Unbeaufsichtigte Agentenarbeit ist kein freigegebener LAIS-1.0-Ablauf.

Storage-Pläne kontaktieren kein NAS, übertragen und löschen keine Modelle.
Wartung erfordert eine ruhende Inferenzumgebung. Archive/Pull/Promote
löschen nie die Quelle; Reclaim braucht ausdrückliche Bestätigung,
Policy-Prüfung, frisch verifiziertes unabhängiges Backup und passende
Verweil-/Idle-Schwellen. Sperren, Transaktionsdateien oder Staging-Dateien
nicht manuell löschen, um Recovery zu umgehen. Keine Cold-Inferenz,
kein Cold-Reclaim, keine automatische Eviction beim Start.

Der Offline-Selftest benutzt kleine synthetische Testdateien, nicht die
echte Modellbibliothek. Modellintegrität separat verifizieren. Native
Protokolle können Pfade und Prompts enthalten; vor Weitergabe prüfen.
Drittprogramme und Modelle haben eigene Lizenzen und Nutzungsbedingungen.

LAIS steht unter der [ISC-Lizenz](LICENSE).

## Projektdokumentation

[Dokumentationsindex](docs/README.de.md) · [Release-Hinweise](RELEASENOTES.de.md) ·
[Roadmap](ROADMAP.de.md) · [Projekt- und Agentenregeln](AGENTS.de.md).

Starter und Kurzreferenz bleiben gemeinsam im Root: Setup kopiert diese
beiden Dateien. Für Version 1.0 ist kein Build-System nötig.

Englisch ist die Standardsprache der gepflegten Repository-Dokumente.
Deutsche Fassungen verwenden `.de.md`. Beide sind gemeinsam zu pflegen.
Die Kurzreferenz ist zweisprachig; Lizenz, originale Konsolenausgaben
und Agenten-Skills behalten ihre Originalsprache.
