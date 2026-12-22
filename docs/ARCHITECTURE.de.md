# LAIS — Architektur

[English](ARCHITECTURE.md)

**Umfang:** Implementierungsstand 1.0.x, Windows 11 x64.

LAIS ist deterministische Orchestrierung, nicht die Inferenzengine oder der
Coding-Agent. Die Root-Datei `lais.cmd` enthält einen CMD-Bootstrap und
eingebettetes Windows PowerShell 5.1. LAIS selbst benötigt keinen Dienst.

```text
Anwender / CMD / PowerShell
        |
     lais.cmd -- Befehle / Menü
        |-- Profil-, Geräte- und Modellwahl
        |-- Tool-Setup, Updates und Diagnose
        |-- Katalog, Storage-Policy und Transaktionen
        |-- Adapter für externe Agenten
        |
        +-- llama-server (Vulkan) -- lokale HTTP-API / Browser-Chat
                    |
                GPU / RAM (Laufzeitplatzierung)
```

## Komponenten und Grenzen

| Komponente | Verantwortung |
|---|---|
| CMD-Bootstrap | Windows-kompatibler Aufruf eingebetteter PowerShell |
| CLI und Menü | Argumente verarbeiten, Pläne/Bestätigungen zeigen, Aktionen auslösen |
| Backend-Adapter | Explizite CLI-Flags erzeugen und gewählte llama.cpp-EXE starten |
| Agentenadapter | Optionale getrennt installierte Clients mit lokalem Endpoint starten |
| Katalog | Typisierte Metadaten, stabile Modell-IDs, Aliases, Bundle-Rollen, Länge und Hashes |
| Storage | Lokale Pfade auflösen, auf Wunsch archivieren, Transfers verifizieren und fortsetzen |
| Diagnose | Gewünschte Parameter von tatsächlich beobachteten Log-/API-Belegen trennen |

Das Tools-Verzeichnis enthält installierte Programme, Modelle, Katalog,
Storage-Konfiguration und Logs. Dies sind veränderliche Laufzeitdaten,
keine Repository-Inhalte. Setup kopiert nur Starter und Kurzreferenz.
Der Anwender verwaltet den Tools-Pfad.

## Speicher und Lifecycle

Laufzeitplatzierung in GPU-/Hostspeicher ist unabhängig von Hot-, Warm- und
Cold-Dateispeicher. Hot ist lokal, Warm ein getrenntes lokales Volume mit
Marker, Cold ein ausdrücklich adoptiertes NAS-Archiv, nie direkte
Inferenzquelle. Die [Storage-Spezifikation](specs/ARCHITECTURE-STORAGE.de.md)
definiert Policies, Verifikation, Locks, Recovery und Migration.

Kein Storage-Hintergrunddienst, keine automatische destruktive Eviction
beim Start; Wartung ist explizit. Kein GPU-Fallback oder automatischer
Neustart durch LAIS. Siehe [Sicherheit](SECURITY.de.md) und
[Teststatus](TESTSTATUS.de.md).
