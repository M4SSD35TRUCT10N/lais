# LAIS – Speicherhierarchie (1.1.0)

[English](ARCHITECTURE-STORAGE.md)

## Lebenszyklus in 1.1.0

Siehe [Befehle und Wiederherstellung](../guides/CANDIDATE.de.md). Unter exklusiver lokaler Sperre bindet die größenbegrenzte .lais-lifecycle.json in Schema 1 Selektor, IDs, Aktion, Konfiguration und Kataloghashes vor und nach der Änderung. Bis zur passenden Wiederherstellung sperrt der Starter verwaltete Zugriffe. Dem Journal folgen atomare Veröffentlichungen der .lais-epoch-ID.json für beide betroffenen IDs und des Katalogs. Zum Abschluss werden Zielzustand und Epochen geprüft. Epoch-Dateien auch nach Austragen aufbewahren. Ohne Epoche gelten alte Belege weiter. Mit Epoche zählen nur passende Belege. Der Hash erkennt widersprüchliche Zustände und setzt vertrauenswürdigen lokalen Besitz voraus. Demote verwendet copy-1-2. Transfer- und Reclaim-Journale in Schema 2 erfordern exakte skalare Typen, ID, Aktion, Manifest-Fingerprint, Epochenbindung und Token. Manifestmitglieder erfordern exakte Namen, Rollentexte, positive ganzzahlige Längen und SHA-256. Eine separate .lais-intent-TOKEN.json im vertrauenswürdigen lokalen Katalogverzeichnis bindet jede Transaktion einschließlich Lifecycle in Schema 1 an SHA-256 der exakten UTF-8-Journalbytes. LAIS prüft den Beleg vor Staging, Veröffentlichung, destruktiven Schritten und Abschluss. Bei Unterbrechung vor Journalanlage oder nach Entfernung kann ein verwaister Beleg verbleiben. Ein Beleg allein berechtigt nie zur Wiederaufnahme.

### K3-Quellwahl

Status, Plan, Verifikation, Adoption, Quellwahl und Öffnen einer Sicherung prüfen Zieljournal und aktive lokale Freigabe. Jeder der beiden Belege sperrt die betroffene Kopie, auch bei ungültigem Inhalt. Ohne Journal bleibt ein Ziel mit aktiver Freigabe Pending. Bei entwerteter Freigabe mit Journal ist nur passende Bereinigung möglich. Nach Journalentfernung verleiht die entwertete Freigabe allein keine Rechte. Automatisches Ausweichen ist nur auf eine eigens geprüfte Kopie in einem laut Policy erlaubten Tier möglich. Explizite Auswahl weicht nie aus.

### K2-Freigabe und Bereinigung

Im lokalen Katalog liegt außerdem ein aktiver Beleg in Schema 1 je ID und Zieltier (.lais-active-ID-TIER.json) oder ein Katalogbeleg (.lais-active-catalog.json). Zuordnung, Token und Journalhash müssen exakt passen. Die exklusive Sperre umfasst Reservierung, Journalveröffentlichung und Ausführung. Ein bestätigter Fehler vor Veröffentlichung löst nur eine passende Reservierung. Ein Prozessabbruch in diesem Zeitraum kann eine Reservierung ohne Journal hinterlassen. Zur Eigentümerprüfung erhalten. Fehlende Belege niemals nachbilden.

Vor der Journalentfernung benennt LAIS die aktive Datei im selben Verzeichnis atomar in .lais-retired-TOKEN.json um. Damit erlischt die Berechtigung zur Datenänderung. Bei noch vorhandenem Journal darf eine passende Wiederaufnahme nur den Endzustand prüfen und die Metadatenbereinigung abschließen. Ein entwerteter Reclaim lehnt neue Bündelmitglieder oder Residenz ab. Erst nach dem Journal werden entwerteter Beleg und Hashbeleg entfernt. Ein verwaister Hashbeleg nach einer Dateisperre erteilt auch zusammen mit einer exakten Kopie des alten Journals keine Berechtigung. Fehlen aktiver und entwerteter Beleg, bleibt eine Wiederholung gesperrt. Staging, Veröffentlichung und Bereinigung der Prüfsummendatei erfordern jeweils erneute Validierung. Die Prüfungen isolieren keine konkurrierenden nativen Schreiber.

Belege, Journale und Staging erhalten. Vor einem Wechsel ältere offene Vorgänge nach Eigentümerprüfung mit dem zugehörigen vertrauenswürdigen Starter klären. Transferjournalen aus Schema 1 fehlt dieser Beleg. Der neue Starter kann sie nicht fortsetzen. Katalog- und Speicherschema bleiben unverändert. Der lokale Nachweis erkennt Journaländerungen bei vertrauenswürdigem lokalem Besitz. Er schützt nicht gegen Schreibzugriff auf beide Ablagen, sämtliche konkurrierenden Dateisystemänderungen oder Ausfälle über Volumegrenzen hinweg.

**Stand:** 22.12.2026 · Implementierungsstand 1.0.0 (basierend auf RC4), unverändert in 1.0.1.
**Autoritative Anforderungen:** genehmigter adaptiver Entwurf; historisch LAIS-0.6.0-TASK.md.
Die alte RC1-Grenze von 50 dezimalen GB und drei Modell-Slots ist aufgehoben.

## Laufzeit und Tiers

Tier 0 ist die Modellplatzierung zur Laufzeit (llama.cpp/Vulkan, explizite GPU-Profile).
Tier 1 ist das vorhandene lokale Verzeichnis <Tools>/models, Tier 2 das vorhandene lokale
Wechsellaufwerk, Tier 3 das explizit konfigurierte NAS-Archiv. Es gibt keine automatische
Verzeichnisumstellung, Kopie, Löschung oder Netzwerkoperation in A/B. Legacy-Anwendungen
ohne Katalog funktionieren weiterhin.

Tier 2 wird über einen zufälligen 32-stelligen Hex-Marker `.lais-tier2-marker` im
Modellverzeichnis und dessen volumenrelativen Pfad identifiziert. Laufwerksbuchstaben
sind nicht Teil der Identität. Nur lokale Fixed/Removable-Volumes werden betrachtet.
Fehlt der Marker, ist Warm offline; mehrere Treffer sind ein Fehler. Hot und Warm
müssen unterschiedliche Volume-Pfade haben. Reparse-Points werden auf dem Pfad von
oben nach unten abgelehnt, bevor Nachfahren geöffnet werden. ColdRoot bleibt in
Phase A/B ein lexikalisch validierter UNC-String. Kein Zugriff, keine Existenzabfrage,
keine Enumeration. Lokale Windows-Netzlaufwerke sind kein Hot/Warm-Tier.

## Metadaten und Adoption

`catalog.json`, Schema 1, enthält stabile IDs, Aliases, die vollständige Dateiliste,
Backend, Typ, Policy, Registrierungszeit und bei adoptierten Einträgen ein optionales
Manifest (Name, Role, Bytes, Sha256 pro Datei). Legacy-Metadaten ohne Manifest bleiben
lesbar, gelten aber nicht als adoptiert. Unbekannte Felder/Schemas, doppelte
JSON-Member (auch bei ASCII-Unicode-Escapes), unsichere Dateinamen, Kollisionen und
fehlerhafte Manifest-Einträge werden abgelehnt. Kein Überschreiben bereits erwarteter
Hashes durch erneute Adoption.

`model register` nimmt existierende Dateien in-place nach ausdrücklicher Bestätigung
auf. `model adopt` ergänzt das Manifest eines bestehenden Metadateneintrags. Die
kanonische Quelle MUSS in Tier 1 oder Tier 2 vollständig vorhanden sein. Das
Hauptmodell wird exakt als eine GGUF-Datei oder vollständige Split-GGUF-Gruppe
validiert. Ein kompatibler MTP-Draft (für Qwen4) und ein projektorspezifischer
Dateiname werden als separate Rollen erfasst. Whisper ist ein BIN-Asset, kein
llama-server-Modell. Der Projektor wird in diesem Release nicht durch llama.cpp
geladen; `--no-mmproj` bleibt erhalten. Hash berechnet aus lokalen Dateibytes,
keine Aussage über Ursprung/Authentizität des ursprünglichen Modells.

Katalogmutationen und verwaltete Startvorgänge verwenden einen exklusiven
Dateihandle auf `.lais-storage.lock`; ein verbliebener leerer Lock-Dateiname
bedeutet nicht, dass die Sperre gehalten wird. JSON-Publikation über eine eindeutige
temporäre Datei im selben Verzeichnis, Flush und Replace/Move. Das setzt ein
geeignetes lokales Dateisystem und unveränderte Eigentümerschaft voraus. Externe
Programme werden nicht durch diese Sperre eingeschränkt. Keine Löschberechtigung.

## Quellwahl

1. Katalog-ID/Alias (case-insensitive), bekannter Legacy-Key, ggf. eindeutige
   katalogisierte Hauptdatei. Ein bekannter Katalogeintrag darf nicht still auf
   einen anderen Cache/Download umgeleitet werden. Unregistrierte Legacy-Namen
   behalten ihr Verhalten. Qwen4-MTP ist nur mit kompatiblem Draft und dual erlaubt.
2. Explizites `--tier 1|2` vor Policy. Ein expliziter Einmal-Override ändert
   keine dauerhafte Policy und keine Schutzregeln. Tier 3 niemals Inferenzquelle.
3. Fixed: genau zugewiesenes Tier ohne automatischen Fallback; Manual: explizites
   Tier erforderlich. Persistent: konfigurierte Pflicht-Tiers, lokale Quelle
   darf bei abwesendem Warm weiterhin starten; fehlende Pflichtkopien werden
   in storage status angezeigt (Cold bleibt unbekannt). Adaptive: bevorzugte
   lokale Tiers, danach Hot/Warm; direkter Warm-Start statt Transfer in A/B.
4. Bei echtem verwaltetem Start werden alle aktuell benötigten Haupt-/Draft-Dateien
   anhand Länge und vollständigem SHA-256 frisch geprüft. Fehlende oder beschädigte
   Quellen werden nicht verwendet. Zustand SizeOnly in Plan/Doctor bedeutet
   ausdrücklich **keine Hashprüfung**. `model verify` prüft auf Anforderung das
   gesamte Bundle eines lokalen Tiers, auch optionale Dateien; kein gespeicherter
   dauerhafter Backup-Nachweis. Hashprüfung kostet zusätzlich vollständige
   Lesezeit; der Zielwert <25 s ist keine Garantie. Ein externer Austausch
   nach der Prüfung und vor dem nativen Open ist nicht ausgeschlossen.

## Policy und Nutzung

`storage.json`, Schema 1, Konfiguration per `storage configure` und anschließend
bei gestoppten LAIS-Aktivitäten explizit editierbar, enthält:

| Feld | Vorläufiger Standard | Einheit |
|---|---:|---|
| HotReserveGiB | 50 | GiB tatsächlicher Mindestfreiplatz |
| HotGoalGiB | 80 | GiB angestrebter Freiplatz |
| HotBudgetGiB | 0 | optionales Budget verwalteter Hot-Dateien; 0=aus |
| MinResidenceHours | 24 | h |
| PromoteCount | 3 | erfolgreiche Sitzungen |
| UsageWindowDays | 7 | Tage |
| HotIdleDays | 3 | Tage |
| WarmIdleDays | 30 | Tage |

Pro beobachtetem verwalteten Serverstart wird höchstens ein lokaler
`managed-ready.json`-Beleg im Sitzungsordner geschrieben, wenn der native
Ready/Listening-Loghinweis, LAIS-eigener Prozess und Loopback-Listener sowie
`/health` und `/v1/models` den Erfolg belegen. Kein Zählen einer Anfrage,
eines Plans oder fremder Server. Bei fehlendem Nachweis kein Beleg. Die letzten
4096 Sitzungsordner werden für die Nutzungsplanung ausgewertet. Das ist konservativ
und kann alte Nutzung unterzählen; keine nachträgliche erfundene Nutzungsstatistik.

`storage maintain --plan` zeigt beobachtete Dateigrößen, tatsächlichen physischen
Freiplatz, Reserve-/Ziel-Reclaim in Bytes, optionales verwaltetes Bytebudget,
LFU/LRU-Reihenfolge (dann ID), Nutzungsfenster und Kandidatengründe. Voraussetzungen
wie aktuelle unabhängige Backup-Verifikation, Live-Lock und echte Verweildauer
bleiben offen. Die Registrierungszeit ist nur vorläufige Untergrenze der
Historie, kein Beweis der Residenz einer späteren Kopie. Unverwaltete Dateien
werden nie als Reclaim-Kandidaten behandelt. Keine Transfers, keine Eviction.

## Phase C: Transaktionen und Pflege

Die älteren A/B-Einschränkungen oben beschreiben die historische Baseline.
Seit Phase C gelten folgende Erweiterungen:

- `storage.json` Schema 1 zusätzlich mit optionalem ColdMarker (leerer
  Standard, separat explizit adoptiert) und TransferHeadroomGiB (1 GiB).
- Vor jeder tatsächlichen Pflege: globale lokale exklusive LAIS-Sperre,
  erfolgreich abgefragtes natives Prozessinventar, kein Port 8080-Listener,
  keine bekannten Inferenzprozesse. Wenn Nachweis nicht gelingt: Abbruch.
- `storage cold-adopt --apply`: explizite NAS-Bestätigung und Root-Marker.
  Cold ist niemals Teil der gewöhnlichen lokalen Tierauflösung.
- `sync --archive|--pull|--promote ID --apply`: frische Hashprüfung aller
  Teile, Quelle aus identifizierten Tiers, tatsächlicher Freiplatz inkl.
  Headroom und Hot-Reserve/Budget. Vorhandene gleiche Dateien dürfen wiederverwendet
  werden; abweichende Dateien werden niemals überschrieben.
- `.lais-txn-ID.json` veröffentlicht vor Staging. Journal enthält Aktion,
  ID, Manifestfingerprint und UUID-Token. `.lais-stage-TOKEN` auf dem
  Zielvolume; exakte bekannte Part-Namen, Flush, verifiziertes Move ohne
  Overwrite. Cold-Sidecars werden ebenfalls lokal gestaged und atomar
  veröffentlicht. Cold Pull verlangt Sidecar UND tatsächlichen Datei-Hash.
  Transaktion erst nach vollständiger Prüfung/Publikation abgeschlossen.
  Solange Pending, darf LAIS die Kopie nicht als Inferenzquelle nutzen.
- Gleiches Kommando + `--recover` nach Abbruch. Keine freie Wahl von
  Journalpfaden, kein Überschreiben, keine Löschung unbekannter Inhalte.
- Residenzbelege pro Bundle/Tier, initial entweder verifizierter Transfer
  oder explizites `storage observe ID --tier 1|2 --apply` bzw. Maintenance.
  Neuere Dateizeit invalidiert alten Beleg. Beobachtung ist kein dauerhafter
  Backup-Nachweis. Ohne Beleg keine automatische Verdrängung.
- Nutzungsgesteuerte lokale Promotion (adaptive; echte Ready-Sitzungen,
  Schwelle und Freiplatz); kein Reclaim beim interaktiven Start. Falls
  eine sichere Promotion nicht gelingt, lokale Warm-Quelle frisch prüfen.
- `storage maintain --apply` beobachtet/verifiziert/adaptiert, ohne Reclaim.
  `--reclaim` explizit aktiviert Hot-Reclaim; `--include-cold` erlaubt
  zusätzlich Warm-Reclaim. LFU, dann LRU, dann ID, Mindestverweildauer
  und Idle-Schwellen. Kein implizites NAS, kein Cold-Reclaim. Geschützte
  persistent, fixed und manual Policies bleiben ausgeschlossen.
- Gezielter Reclaim `storage reclaim ID --tier 1|2 --apply` plus ausdrückliche
  Bestätigung; vollständiger frischer unabhängiger Backup-Hash und ggf.
  Sidecar, offene Backup-Reads, Quarantäne, genaue Löschung. Unterbrechung
  bleibt Pending und braucht explizite Recovery. Keine echte Multi-Datei-
  ACID-Transaktion über mehrere Dateisysteme; Recovery ist Roll-forward.
  Keine Zwangs-Eviction, wenn das Reserveziel nicht sicher erreichbar ist.
  HotGoalGiB bleibt Planungshinweis; Idle-Kandidaten dürfen bei explizitem
  Reclaim auch ohne Speicherdruck entfernt werden.

Alle Pläne bleiben read-only und ohne NAS-IO. Keine Hintergrundprozesse.
Native Abnahme und verbleibende Grenzen: [Teststatus](../TESTSTATUS.de.md).
