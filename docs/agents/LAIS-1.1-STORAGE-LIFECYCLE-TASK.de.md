# LAIS 1.1 — Implementierungsauftrag Storage-Lebenszyklus

[English](LAIS-1.1-STORAGE-LIFECYCLE-TASK.md)

## Identität und Freigabe

- Task-ID: LAIS-1.1-STORAGE-LIFECYCLE.
- Repository: `M4SSD35TRUCT10N/lais`; Ausgangsstand: funktional eingefrorenes LAIS 1.0.1 (Quellstand `2f3f85fb3b986624a07ed6cf00088b5cf5989d900676730588990e82d1d7ccaa`).
- Ziel: separat freizugebender Entwicklungsmeilenstein 1.1. Diese Spezifikation ist ein vorgemerkter Auftrag, keine Freigabe zur Implementierung, Änderung von 1.0.1, Installation oder Veröffentlichung.
- Vor Arbeitsbeginn [AGENTS.md](../../AGENTS.de.md), [STATE.md](STATE.de.md), [Storage-Architektur](../specs/ARCHITECTURE-STORAGE.de.md), [ADR 0002](../adr/0002-storage-markers-and-recovery.de.md), [Programmiervorgaben](../CODING.de.md) und einschlägige Repository-Skills lesen. Ausgangsstand prüfen und bestehenden Selftest aus dem Checkout ausführen.
- Nach Beauftragung zulässiger Implementierungsumfang: `lais.cmd` (einschließlich eingebetteter Selftests), Test-Fixtures und einschlägige zweisprachige CLI-, Storage-, Agenten- und Testdokumentation; bei Bedarf installierte Kurzreferenz. Kein sachfremdes Refactoring oder Release-/Versionswechsel ohne Freigabe.

## Erkenntnisse und Problem

Ein nativer Windows-11-Praxistest am 22. Dezember 2026 nutzte LAIS 1.0.1 zur Adoption und Verifikation von Whisper-BIN-Assets, Änderung von Aliasen/Policies und Archivierung eines Turbo-Q8-Bundles von Warm nach Cold. Staging, vollständige SHA-256-Prüfung vor und nach Veröffentlichung sowie Erhalt der Quelle funktionierten. Die Turbo-Assets Q5 und Q8 blieben erhalten; die vollständigen experimentellen Varianten wurden aus dem Katalog entfernt. Drei Lücken erforderten manuelle, vom Eigentümer kontrollierte Arbeit:

1. Kein Deregistrieren eines Katalogeintrags ohne JSON-Bearbeitung.
2. Kein nativer Befehl zum Umbenennen einer internen ID (statt lediglich eines Alias).
3. Keine native Hot-zu-Warm-Kopie; der Eigentümer kopierte in eine temporäre Datei und prüfte den Hash vor Veröffentlichung, anschließend nutzte er den vorhandenen Archivierungsbefehl.

Keine Live-Pfade, privaten Daten, Audiodateien/Transkripte oder Rohprotokolle in Tests übernehmen. Die Erkenntnisse begründen den Auftrag; sie sind kein Abnahmenachweis der neuen Funktionen.

## Verbindlicher CLI-Vertrag

```text
lais model unregister ID|ALIAS --plan|--apply [--recover]
lais model rename ID|ALIAS NEWID --plan|--apply [--recover]
lais sync --demote ID|ALIAS --plan|--apply [--recover]
```

- Genau eines von plan/apply; Recovery ausschließlich mit apply für den passenden ausstehenden Vorgang. Fehlende, zusätzliche, inkompatible, mehrdeutige oder unsichere Argumente vor Änderungen ablehnen. Bestehende Selektoren, ID-/Alias-Grammatik und Kollisionsregeln beibehalten; kein neuer Force- oder Löschschalter.
- Alle Pläne sind rein lesend und lokal: keine Lock-Erzeugung, kein NAS-Zugriff, kein Hashen von Modellinhalten, keine Schreib-, Kopier- oder Löschoperationen und kein Runtime-Start. Exakte beabsichtigte Änderung, betroffene IDs, Richtung/Tier, unbekannte Voraussetzungen und Metadatenfolgen ausgeben. Ein Plan garantiert keinen Erfolg bei apply.
- Apply erfordert explizite Bestätigung, exklusive bestehende LAIS-Storage-Sperre, erfolgreiche Idle-/Prozessprüfungen und erneutes Laden/Validieren unter der Sperre. Ablehnung, belegte Sperre, unklare Identität, Nichterreichbarkeit eines benötigten Tiers, unsichere Pfade oder fehlgeschlagene Prüfungen lassen Daten intakt. Kataloglebenszyklus von Transfer/Reclaim trennen; vorhandene sichere Primitive statt Shell-String-Ausführung nutzen.

### A — Unregister (nur Metadaten)

Genau einen registrierten Eintrag deterministisch per ID oder Alias auflösen; Eintrag mit allen Aliasen und Policy in einer validierten, dauerhaften Katalogveröffentlichung entfernen. Andere Einträge, alle Modelldateien, Sidecars und unveränderliche historische Logs in sämtlichen Tiers erhalten. Ein deregistriertes Bundle darf nicht zum Kandidaten für verwaltetes Reclaim werden. Deregistrierung ist weder Löschen noch eine Garantie, dass Legacy-Inferenz anhand von Dateinamen deaktiviert wird.

Veraltete ID-bezogene Verweildauernachweise, managed-ready-Nutzungsbelege und offene Transfer-/Reclaim-Journale erkennen und absichern; keine offene Transaktion stillschweigend verwaisen lassen. Anzeigen, dass zugehörige Nutzung/Einstellungen unter der entfernten ID nicht länger verwaltet werden. Eine spätere Registrierung darf keine veralteten Nutzungs- oder Verweildauernachweise als Beleg für eine neue Identität übernehmen. Keine Sammelderegistrierung.

### B — Rename (nur Metadaten)

Neue kanonische ID muss frei und gültig sein, einschließlich Kollisionen ohne Beachtung der Großschreibung mit allen kanonischen IDs und Aliasen, reservierten Namen und eigenen Aliasen des Ausgangseintrags. Identische oder nur in der Großschreibung abweichende ID unverändert ablehnen. Katalogschlüssel und Eintrags-Id gemeinsam ändern; alle Aliase, Backend/Typ, Dateireihenfolge, Manifest mit Byteanzahl/Rollen/Hashes, Registrierungszeit und Policy erhalten. Modelldateinamen und Inhalte unverändert lassen. Alte ID ist keine kanonische ID mehr; sie nicht automatisch als Alias hinzufügen. Vorhandene benutzerdefinierte Aliase verweisen auf die neue ID.

Alle von Rename betroffenen ID-bezogenen Metadaten berücksichtigen, einschließlich Transaktions-/Verweildauerdateien und Nutzungsbelegen. Unveränderliche Logs nicht umschreiben. Als konservative, explizit auszuweisende Regel dieses Meilensteins bei nicht sicher übertragbaren Nachweisen eine neue Nutzungs-/Verweildauerepoche für die umbenannte Identität beginnen; genau dokumentieren, was erhalten oder zurückgesetzt wird, Wiederverwendung veralteter Nachweise verhindern (auch bei erneuter Registrierung einer aufgegebenen ID) und vor Verweildauer-basiertem Reclaim frische Beobachtung verlangen. Keine historischen Zähler oder Zeitwerte erfinden. Keine stillschweigende Policy-Änderung.

### A/B — Katalogtransaktion und Recovery

Vorhandene Journale für betroffene alte/neue IDs auf allen relevanten Tiers prüfen. Kann ein potenziell relevanter Warm- oder Cold-Tier nicht geprüft werden, sicher abbrechen; ein fehlendes oder nicht zugängliches Verzeichnis ist kein Beweis für Transaktionsfreiheit. Gewöhnliche Pläne greifen nie auf Cold zu. Benötigt explizit bestätigtes Apply eine Cold-Metadatenprüfung, dies vor der Bestätigung ausweisen und die adoptierte Cold-Identität/Markerprüfung nutzen; bei A/B keine NAS-Modellinhalte lesen, übertragen oder löschen. Reparse Points und beliebige Pfade aus Journalen nicht akzeptieren. Offene Transfer-/Reclaim-Vorgänge ablehnen, statt ihre Journale umzubenennen oder Recovery zu umgehen.

Streng validierte, versionierte Transaktionsmetadaten, atomare Veröffentlichung im selben Verzeichnis, Flush und begrenzte Dateigrößen verwenden. Umfasst eine Änderung Katalog und Lebenszyklusmetadaten, vor Mutation Absicht journalisieren, Zustand vor/nach Commit unterscheiden und ausstehende Identitäten bis zur explizit passenden Recovery vor unsicheren verwalteten Operationen sperren. Nachweise erhalten oder sicher entwerten; unbekannte Journale/Staging-Verzeichnisse nie zur Beseitigung einer Teiländerung löschen. Recovery ist idempotent und lehnt falsche Aktion, alte/neue Identität, Fingerprint/Zustand oder fehlerhaftes Journal ab. Fehlgeschlagene Änderungen bleiben nachweislich unverändert oder explizit recoverbar; keine stille halbe Umbenennung. Kompatibilität zum Katalogschema 1 erhalten; bei Bedarf separaten validierten lokalen Metadatenbeleg verwenden. Ist eine inkompatible Schema- oder größere Architekturänderung erforderlich, zur Freigabe an den Eigentümer eskalieren.

### C — Demote (nur Kopie)

Expliziten Tier-1-zu-Tier-2-Transfer in die bestehende Sync-Engine integrieren. Trotz des Befehlsnamens bedeutet Demote verifizierte Kopie, niemals Verschieben, Verdrängen, Reclaim oder Löschen der Quelle. Keine Policy-Änderung; für adoptierte vollständige Whisper- oder llama-Bundles unabhängig von der Policy funktionsfähig. Ziel muss der identifizierte lokale Warm-Datenträger sein, nicht Hot und kein gemapptes Netzlaufwerk. Kein Cold-Zugriff.

Aus Transfer-Engine Bundle-Manifest/Fingerprint, Bytezahl- und Hashprüfungen je Datei, Speicherplatz- plus Headroom-Prüfung, Fortschritt, exklusive Sperre, Quellschutz, Staging auf dem Zielvolume, Veröffentlichung ohne Überschreiben, vollständige abschließende Prüfung und Verweildauernachweis wiederverwenden. Eindeutige Richtung/Aktion im validierten Journal und in passender Recovery verwenden. Vorhandene identische Dateien nach vollständiger Prüfung wiederverwenden; fehlende Dateien stagen; abweichende oder beschädigte vorhandene Dateien nie überschreiben. Unvollständige/nicht adoptierte Quelle, falschen Marker, nicht unterstützte Rolle oder mehrdeutigen Tier ablehnen. Apply verändert nie die Hot-Quelle, startet keine Inferenz und ergänzt keine automatische Kopie in maintain/start.

## Abnahme und Tests (verbindlich)

Nur entbehrliche synthetische Fixtures, kleine synthetische BIN- und GGUF-Bundles (bei Bedarf Split, Draft/Projektor), simuliertes Cold und kontrollierte Fehlerinjektion. Keine Produktionsmodelle, kein Netzwerk oder GPU für Entwicklung erforderlich. Bestehende Testerwartungen, Referenzhashes, Runtime und CRLF-Launcher-Verhalten unverändert.

1. Vorher und abschließend `.\lais.cmd selftest` aus dem exakten Checkout ausführen; alle bestehenden Szenarien und unabhängigen neuen Fälle bestehen. PowerShell-5.1-Syntax/native Windows-Abnahme separat prüfen; wenn nicht verfügbar, als Release-Blocker ausweisen, nicht als Erfolg.
2. CLI-Matrix: positive/negative Parserfälle je Aktion, Alias-Auflösung, strikte Argumentanzahl, fehlende/doppelte Schalter, plan/apply-Konflikt und recover ohne apply; bestehende Befehle unverändert. Pläne und abgelehnte Bestätigungen lassen Fixture-Katalog, Metadaten, Lock und Dateihashes unverändert und greifen nie auf NAS zu.
3. Manifest-Eintrag per ID und Alias sowie Legacy-Eintrag ohne Manifest deregistrieren. Andere Einträge unverändert; sämtliche Modellbytes und Sidecars erhalten. Fehlende ID, doppelte/ungültige Eingabe, geschützter/aktiver Vorgang, offenes Journal, Sperrkonflikt, nicht erreichbarer benötigter Tier und Eigentums-/Pfadfehler abgelehnt. Erneute Registrierung derselben ID übernimmt keine veralteten Sicherheitsnachweise.
4. Whisper- und Split-GGUF-Eintrag umbenennen; exaktes Manifest und erhaltene Felder, Alias-Auflösung und unveränderte Dateihashes vergleichen; Zielkollisionen (inkl. Alias), reservierte/ungültige/nur in Großschreibung abweichende IDs, offene alte/neue Journale, Sperrkonflikte und ungültige Tier-Identität testen. Dokumentiertes Nutzungs-/Verweildauerverhalten und Nichtwiederverwendung veralteter Nachweise testen.
5. Fehlerinjektion bei Absichtsjournal, Katalogveröffentlichung, Metadatenübergang und Journalabschluss: Unterbrechung bleibt unverändert oder Pending, sperrt unsichere Operationen und wird nur durch passende explizite Recovery abgeschlossen; wiederholte Recovery, falsche Argumente, unerwartete Dateien/Journalmanipulation und unterbrochene Recovery sicher behandeln.
6. Hot -> Warm: Erfolg bei leerem Ziel mit verifizierten Endbytes, erhaltener Quelle und exakter Policy; gültige vorhandene Kopie, Teilbestand, Mehrdatei-Bundle und beschädigtes Ziel, falscher Quellhash, fehlender/doppelter Marker, offline Warm, unzureichender Headroom, fehlerhafter/nicht adoptierter Eintrag, unbekannter Staging-Inhalt; kein Cold-Zugriff trotz Konfiguration. Fehlerinjektion vor/während Staging, Veröffentlichung und Endprüfung, danach passende Recovery. Kein Überschreiben, kein Quelllöschen, kein impliziter Transfer aus maintain/start; bestehende Sicherheitsfälle archive/pull/promote/reclaim bleiben erfolgreich.
7. Fortschritt und Ausgabe testen: Plan, Ablehnung, Fehler, Pending und verifizierten Erfolg unterscheiden; nur verifizierter Abschluss darf Erfolg melden. Success-Stream unverändert lassen. Hilfe, EN/DE-Dokumentation, Kompatibilität und Grenzen prüfen.

## Nichtziele und Übergabe

Keine Modelldownload-Funktion, Dateilöschung/Deinstallation, beliebige Migration, C89-/Runtime-Migration, nativer Whisper-Start, Mikrofon-/TTS-Unterstützung, Agentenautonomie, Modellranking oder Änderung des akzeptierten 1.0.1-Verhaltens. Die Auflistung von Whisper-BIN-Assets in der generischen lokalen Dateiansicht ist eine separate mögliche Bedienverbesserung, kein Bestandteil dieses Vertrags. Kein Publizieren, Push, Installieren, PATH-Ändern oder Ausführen des Kandidaten gegen Live-Tools oder NAS des Eigentümers.

Exakten Ausgangsstand, Änderungen mit Begründung, Befehle, Plattformen, Zähler und Exit-Codes, Ergebnisse der Fehlerinjektion, abgelehnte unsichere Fälle, offene native Tests, Rollback-/Recovery-Anleitung und finale Diff-Prüfung berichten. Releaseversion und Tags nicht verändern. Der Eigentümer gibt native Abnahme und Veröffentlichung separat frei. Aufgaben-Ausführung von diesem reinen Dokumentations-Backlog-Commit trennen.
