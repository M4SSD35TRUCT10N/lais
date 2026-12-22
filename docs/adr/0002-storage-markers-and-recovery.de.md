# ADR 0002 — Modellidentität, Volume-Marker und wiederaufnehmbare Speicherwartung

[English](0002-storage-markers-and-recovery.md)

Status: akzeptiert / rückblickende Dokumentation der Implementierung 1.0.0.

## Entscheidung

Stabile Katalog-IDs/Aliases, vollständige Bundle-Manifeste und explizite
Storage-Policies. Warm mittels Marker auf getrenntem lokalem Volume,
Cold durch ausdrückliche Adoption binden. Cold bei interaktiven Plänen
und Starts offline halten. Persistent/fixed/manual gegen adaptiven
Reclaim schützen. Vor destruktivem Reclaim unabhängige frisch verifizierte
Backups verlangen.

## Konsequenzen

Laufwerksbuchstaben können sich ändern. Storage-Aussagen hängen von
aktuellen Belegen ab, nicht nur Dateinamen oder alten Hashes. Transfers
lassen Quellen unverändert, nutzen Staging/Journale und explizite Recovery.
Die anfängliche Grenze von 50 GB / drei Dateien ist nicht implementiert.
Kapazität, Reserve, beobachtete Nutzung und Verweildauer sind getrennte Parameter.

Details und Grenzen in der [Storage-Spezifikation](../specs/ARCHITECTURE-STORAGE.de.md).
