# LAIS 1.1.0 · Betrieb und Recovery

[English](CANDIDATE.md)

**Begrenzte Betriebsfreigabe.** Recovery nach realem Hostneustart oder physischem Stromausfall unter Last bleibt ungeprüft (N2).

## Offline-Registrierung für Benchmarks

Als Referenz dient der absolute Pfad des mitgelieferten Verzeichnisses fixtures\probe-c89. Die Beispiele verwenden Platzhalter. Ohne Optionen wird die Konfiguration angezeigt. Jeweils ein Arbeitsverzeichnis planen oder ausdrücklich bestätigen. Mit --prepare muss der Elternordner existieren und das Ziel fehlen. Ohne diese Option eine vorhandene frische identische Kopie angeben. Nur die drei geprüften Eingaben werden kopiert. Die erste Registrierung ersetzt die bisherige Verzeichnisliste. Weitere Registrierungen ergänzen dieselbe Referenz in benchmark.json im lokalen Tools-Verzeichnis. Ein Verzeichniswechsel registriert nichts.

~~~powershell
.\lais.cmd bench fixtures
.\lais.cmd bench fixtures --reference C:\Lab\reference --work C:\Lab\trial01 --prepare --plan
.\lais.cmd bench fixtures --reference C:\Lab\reference --work C:\Lab\trial01 --prepare --apply
.\lais.cmd bench fixtures --reference C:\Lab\reference --work C:\Lab\trial02 --apply
~~~

Erst nach Prüfung des tatsächlichen Serverlimits im neuen Arbeitsverzeichnis lais init crush --ctx 65536 ausführen. Lokale und geerbte Einstellungen prüfen. Dort lais bench coding --cache warm --agent crush starten. Agent und kompiliertes Programm laufen mit deinen Rechten. Geänderte Kopien niemals erneut verwenden oder in der Referenz arbeiten.

Lokalen Tools-Ordner von Referenz und Arbeitsverzeichnissen trennen. Schema 1 speichert absolute Pfade und Erstellungszeiten. Unterstützt werden bis zu 48 Arbeitsverzeichnisse und 16 KiB Konfiguration. Referenz verfügbar halten. Ohne Konfiguration bleiben die vier bisherigen Verzeichnisse unter C:\Projects zugelassen. Die Referenz selbst ist immer ausgeschlossen. Fehlende Dateien, Namenskonflikte, Verknüpfungen, verschachtelte Pfade und geänderte Hashes sperren den Lauf. Nach einem Abbruch den Elternordner auf einen unvollständigen Ordner .lais-probe-* oder eine unregistrierte Kopie prüfen. Benutzte Kopien nie ersetzen. Konfiguration vor manueller Stilllegung bei gestopptem LAIS sichern.

## Speicher und Wiederherstellung

Vor dem Wechsel die [Vorgaben für lokale Transaktionsbelege](../specs/ARCHITECTURE-STORAGE.de.md) lesen. Offene Vorgänge älterer Starter lassen sich ohne passenden Beleg nicht übernehmen.

Die Beispiele sind unabhängig. Jeweils eine vorhandene ID oder einen Alias einsetzen. Für die Umbenennung eine freie kanonische ID in Kleinbuchstaben wählen.

~~~powershell
.\lais.cmd model rename voice voice-q8 --plan
.\lais.cmd model unregister voice-q8 --plan
.\lais.cmd sync --demote voice --plan
~~~

Pläne lassen Sperren und Modelle unberührt. Erst nach Prüfung --plan durch --apply ersetzen. Nach der Bestätigung folgen exklusive Sperre, Leerlaufprüfung und erneute Validierung. Bei konfiguriertem Cold benötigen Umbenennen und Austragen auch für lokale Modelle Zugriff auf den adoptierten Marker und die Transaktionsmetadaten. Fehlendes Warm, ungeklärte Zuordnung oder ein offener Transfer blockieren die Änderung.

Umbenennen erhält Aliases, Registrierungszeit, Dateireihenfolge, Manifest und Policy. Die alte ID entfällt. Austragen entfernt den Katalogeintrag mit allen Aliasnamen und der Policy. Modelle, Sidecars und historische Belege bleiben erhalten. Die bisherige Dateiauswahl kann weiter funktionieren. Beide Aktionen setzen Nutzung und Verweildauer für die betroffenen IDs auch bei späterer Wiederverwendung zurück. Vor Reclaim neu beobachten. Demote kopiert sämtliche adoptierten Dateien einschließlich Whisper unter der bisherigen Policy von Hot nach Warm. Hot bleibt erhalten, beide Kopien werden geprüft und Konflikte abgelehnt. Kein Cold-Zugriff und keine automatische Herabstufung.

Ein Ziel bleibt Pending, solange sein Journal oder die lokale Freigabe für ID und Tier vorliegt. Das gilt auch bei vollständigen Dateien mit passenden Hashes. Explizite Wahl des Ziels scheitert. Ein automatischer Start darf eine laut Policy zulässige Ersatzkopie nach eigener Prüfung nutzen. Fehlt das Journal, alle Belege erhalten und zur Eigentümerprüfung anhalten.

Seit K2 benötigt LAIS neben Journal und Hashbeleg den passenden lokalen Freigabebeleg. Geprüfte offene Vorgänge vor dem Wechsel mit dem zugehörigen vertrauenswürdigen Starter abschließen. Kandidaten vor K2 besitzen diesen Beleg nicht. Bei unklarer Identität oder unklarem Transaktionsstand zur Eigentümerprüfung anhalten. Einzelne Belege niemals entfernen, nachbilden oder zurückspielen. Eine Bereinigung kann nach abgeschlossener Datenänderung scheitern. Bei entwertetem Beleg ist nur noch Metadatenbereinigung möglich. Ohne Journal keinen Auftrag zur Fehlerbereinigung wiederholen.

Nach Abbruch denselben Befehl und Selektor mit --apply --recover wiederholen. Offene Transfers zuerst abschließen. Nach Abschluss gibt es kein wiederherstellbares Journal mehr. Bei Abweichungen stoppen. Niemals Sperren, Epoch-Dateien, Journale oder Staging-Dateien zur Umgehung entfernen. Vor dem Umstieg Starter, Kurzreferenz, Katalog, Speicherkonfiguration und Nachweise konsistent sichern. Keine automatische Migration oder Versionsanhebung. Während einer Transaktion nicht zurückwechseln. Der alte Starter ignoriert Epochen. Nach Lifecycle-Änderungen nur einen konsistenten vorherigen Stand mit passenden Dateien und Nachweisen unter Aufsicht des Eigentümers wiederherstellen.

## Unabhängige Benchmark-Nachweise

Die drei Eingaben müssen den ausgelieferten SHA-256-Werten entsprechen. Ein frischer strikter GCC-Build muss 5/15 mit Exit 1 reproduzieren. Agent beenden, um die unabhängige Prüfung zu starten. Nur der Rumpf von range_valid darf sich ändern. Signatur, öffnende Klammer, Schlussklammer und CRLF, Tests, Auftrag, Referenz und Konfiguration sind geschützt. Die konservative ASCII-Teilmenge lehnt Literale in Anführungszeichen, Direktiven, Zeilenfortsetzungen, mehrdeutige Zeichenfolgen, unausgeglichene Blöcke und unbekannte Artefakte ab. Eine erzeugte check.exe wird bei der Nachprüfung ignoriert. Die Prüfung baut separat. Globale Werkzeugeinstellungen selbst prüfen.

Im Coding-Schema 2 begin.json und result.json über run_id zuordnen. Status completed, final=true, accepted=true und alle Abnahmekriterien verlangen. Unterbrochene und ungültige Läufe zählen nicht. Schema-1-Zähler unverändert erhalten. Ihre vermischte Bedeutung verhindert automatische Umrechnung. In Schema 2 je eigenständiger Korrektur eine autonome Revision zählen. Reproduktion, Lesen, Tests, Endabnahme und bloße Fortsetzung ausschließen. Korrigierende Hinweise und manuelle Freigaben separat zählen. Kombinierte Aktionen zählen je zutreffender Kategorie einmal. Automatische und manuelle Fortsetzungen getrennt angeben. Leere oder ungültige Zähler bleiben unbekannt. Berichtigungen werden vor Abschluss angehängt. Zur Auswertung die letzte Korrektur verwenden. Dokumentation bleibt ungeprüft.

LAIS beobachtet Prozessstatus, Build- und Testergebnisse, Hashes, Änderungsumfang und Zeiten in Sekunden. Agentenzeit endet mit dem Prozess. TTCS reicht nur bei Erfolg vom Start bis zur unabhängigen Abnahme. Gesamtzeit umfasst auch Vorbereitung und Bedienerangaben. Angaben des Bedieners und zeitlich eingegrenzte Sitzungsdiagnosen bleiben getrennt. Ein Rollenfehler im Template einer geteilten Serversitzung belegt keinen Verursacher. Fehlende Telemetrie bleibt null. Keine automatische Wiederholung. Lokale Berichte enthalten private Pfade. Nicht veröffentlichen.

## Coding-Ergebnisse beider Versionen lesen

Originaldateien erhalten und nach ganzzahligem `schema` und `kind` nur lesend auswerten. Historische Berichte unverändert lassen. Diese Regeln gelten für Coding. Für API und Cache gelten eigene Formate. Fehlende Werte und null bedeuten unbekannt. Doppelte Schlüssel, Typumwandlungen, negative Zähler und ungültige Zeiten ablehnen. Unbekannte optionale Schlüssel ignorieren. Unbekannte Schemata und widersprüchliche Paare gesondert aufbewahren.

1. Bei Schema 1 Ergebnis, Zeiten und Zähler in der Altansicht erhalten. Laufidentität nach Schema 2 und Nachweis des Änderungsumfangs fehlen. Gemischte Zähler lassen sich nicht unabhängig auftrennen. Einen historischen Erfolg niemals als Erfolg nach Schema 2 werten.
2. In Schema 2 bedeutet ein einzelner Startbeleg laufend oder abgebrochen. Ein einzelnes ungültiges Vorabergebnis dokumentiert einen Abbruch. Nur Paare aus demselben Laufverzeichnis auswerten. Beide Schemata und Arten, identische `run_id` mit 32 kleinen Hexzeichen und SHA-256 der exakten Bytes von begin.json gegen `result.begin_sha256` prüfen. Frühere Entwicklungspaare ohne diesen Hash bleiben ungeprüft. Ein Hash setzt vertrauenswürdige lokale Ablage voraus und ist keine Signatur.
3. Start mit `status=in_progress`, `final` und `accepted` jeweils false sowie `ttcs_s` null verlangen. Erfolg erfordert `status=completed`, `final` und `accepted` jeweils true, `outcome=pass`, leere `findings`, passende Belege gemäß Tabelle sowie endliche nichtnegative TTCS gleich `elapsed_to_validation_s`. Ein abgeschlossenes negatives Ergebnis kann final sein. Ungültige oder unterbrochene Läufe sind nie final. Teilläufe niemals kombinieren. Dateinamen, Prozessende oder Bedienerangaben allein belegen keinen Erfolg.

| Felder | Abbildung von Schema 1 auf 2 und Typen |
|---|---|
| compiler_version, compiler, compiler_sha256, compiler_profile, inventory | Altes Zeilenarray separat erhalten. Zum Vergleich erstes major.minor.patch aus der ersten Zeile entnehmen, sonst null. Version jetzt einzelne Zeichenkette oder null. Compilerpfad bleibt Text. Hash, Profil und Testinventar sind Text. |
| server_session, startup_observation, listening_signal, buffer_evidence | Aus alten Metadaten nur started_utc (UTC-Text) ins Sitzungsobjekt übernehmen. memory und actual_devices auf memory und devices im Startobjekt abbilden. Signal jetzt null und Belegliste leer. Originale in der Altansicht erhalten. |
| profile, model_id, backend_version, backend_sha256, requested_context, effective_context, requested_kv, effective_kv, cache_ram_mib, effective_cache_mib | Profilobjekt trennt Soll/Ist, Gerätelisten, Speicher, Kapazität und Konflikte. Alte model.catalog_id/context/kv und executable_sha256 übernehmen, soweit vorhanden. IDs, Version, Hashes und angefordertes KV sind Text, effektives KV ein k/v-Objekt, Grenzen ganzzahlig. Keine Istwerte aus Anforderungen ableiten. Unbekannte template oder quantization bleiben null. |
| agent_id, agent_path, agent_source, agent_exe_sha256, agent_version, agent_version_source, endpoint, capabilities | Bisherige Identitätstexte plus optionale Produktversion und Quelle, Endpunkt als Text und Inventarobjekt. operator_confirmation enthält source, tool_shell, delivery als Text und gemeldete loaded_skills als Textarray. agent_prompt_suggested wird null, agent_prompt_verified bleibt false. |
| project, reference, fixture, baseline, protected_inputs, input_hashes, config_sha256, candidate_sha256 | Pfade und Fixture-ID als Text. Hashes als SHA-256-Text. Zuordnungen von Dateinamen zu Hashes einschließlich before/after und after_validation erhalten. Fehlende neue Belege bleiben unbekannt. |
| precheck, postcheck, agent_exit, scope, reference_unchanged, test_identical, input_files_unchanged | Prüfobjekte mit ganzzahligen compile_exit/test_exit, booleschem passed, expected als Text, elapsed_s als Zahl sowie booleschen fresh/reproduced und source_sha256 als Text. Frische Builds, Basishash und 0/1 mit reproduzierten 5/15, geänderter Kandidatenhash passend zum Nachtest und 0/0 mit 15/15 erforderlich. Ganzzahliger Agentenexit 0 und alle vier booleschen Prüfungen true erforderlich. documentation bleibt unreviewed. |
| preparation_s, agent_elapsed_s, elapsed_to_validation_s, ttcs_s, total_elapsed_s | Sekunden als Zahlen, timing_source Stopwatch. Vorbereitung vor Agentenstart. Gesamtzeit ab Veröffentlichung des Startbelegs einschließlich Bedienerangaben bis zur Berichterfassung. UTC-Zeiten als Text. observation_source nennt LAIS. |
| correction_attempts_reported, human_interventions_reported, metrics | Beide alten Ganzzahlen oder null exakt erhalten. Neue Läufe lassen sie null. autonomous, guidance, approvals, automatic_continuations, operator_continuations, failed_tools und repeated_failures enthalten jeweils value (Ganzzahl 0–999999 oder null), source (observed, operator, derived oder unknown) und geordnete corrections (value, source, utc). Wiederholungen sind Teil der Fehler. Kategorien nicht zur Rekonstruktion von Personen oder Interaktionen addieren. |
| phase, status, outcome, failure, findings | Text außer findings (geordnetes Textarray ohne Duplikate). Alte Freitextfehler separat erhalten. outcome ist primär, failure kann null sein, findings enthält bei Ablehnung auch den Hauptbefund. Fehlende Prüfungen bei frühem Abbruch bleiben unbekannt. |

**Fehlercodes.** Vor dem Start enthält invalid_preflight oder api den Zusatz preflight_fixture, preflight_log, preflight_session, preflight_loopback oder preflight_api. Bei sicherem Ziel schreibt LAIS eine einzelne result.json. Der Fehler enthält außerdem kompaktes JSON, bei unsicherer oder nicht beschreibbarer Ablage mit log_unavailable. Keine Fixture-Reparatur oder Wiederholung. Nach dem Start unterscheidet LAIS invalid_precheck, agent_start, agent_process, timeout, interrupted, incomplete, output_limit, stream_error, template_role, backend, api, session_changed, stale_build, compile, test, scope, integrity (einschließlich run_identity), contract, conflict und unknown. phase bezeichnet preflight, agent, validation, report oder die beobachtete Unterbrechung. backend_failure getrennt von reported_failure und failure_source halten. termination (normal, output_limit, stream_error, unknown), native_outcome (passed/failed) und tool_failure (unavailable, dialect, denied, start, nonzero, timeout, unknown) haben eigene termination_source, native_source und tool_source. Eine Meldung ersetzt keine unabhängige Prüfung.

## Fähigkeiten und Kontext

Nur die ersten beiden Beispiele sind Offline-Vorschauen. Doctor prüft die installierten Werkzeuge. Der letzte Befehl benötigt einen gesondert freigegebenen, frisch gestarteten eigenen Server und sendet fünf begrenzte synthetische Anfragen an Loopback.

~~~powershell
.\lais.cmd capabilities --agent crush --json
.\lais.cmd start dual --ctx 65536 --kv q8_0 --cache-ram 1024 --plan
.\lais.cmd doctor dual --cache-ram 1024
.\lais.cmd bench cache --cache cold
~~~

Inventarschema 1 prüft lokale EXE-Dateien und PE-Metadaten der Starterumgebung sowie bis zu 32 Projekt-Skills in .claude/skills. Dateiversionen können von Produktversionen abweichen. Zum Start ist der gewählte Adapter erforderlich, zum Coding zusätzlich GCC. Optionale Werkzeuge und WSL gewähren keine Rechte. Angezeigten Prüfhinweis manuell kopieren. Tatsächliche Werkzeug-Shell und geladene Skills im Agenten prüfen. Übergabe, Shell und Nutzung bleiben ohne Rückmeldung unbekannt. Erkennung und Bestätigung bieten keine Isolation.

Der RAM-Prompt-Cache akzeptiert kanonische Dezimalzahlen von 0 bis 16384 MiB. Die Obergrenze von 16 GiB begrenzt explizite Anforderungen ohne Verfügbarkeitszusage. Standard bleiben 1024 MiB und ein Slot. Start und Doctor benötigen ein passendes lokales Backend-Profil. Null erfordert eine dokumentierte Abschaltfunktion. Pläne überspringen diese Abfragen. KV-Belegung, RAM-Prompt-Cache und Betriebssystemcache sind getrennt. Effektiven n_ctx und freien Gerätespeicher prüfen. Unbekannte Kapazität manuell klären. Neue Vorlagen reservieren die kleinere Zahl aus dem halben Kontext (abgerundet) und 8192 Ausgabetokens bei OpenCode bzw. 4096 bei Crush. Bei 4096 reservieren beide 2048. Alle Kontextwerte von 1024 bis 262144 bleiben wählbar. Bestehende 1.0.1-Vorlagen mit min(8192, floor(Kontext/4)) behalten ihre tatsächlichen Grenzen. Für Eingabe und Werkzeuge bleibt der Kontext abzüglich der konfigurierten Ausgabe. Auch ohne zugeordneten Server wird dieses Budget geprüft. Die effektive Servergrenze bleibt dann ungeprüft. [OpenCode 2.x](K10.de.md) erfordert einen geprüften CLI-Nachweis. Unbekannte oder inkompatible OpenCode-Versionen sperren den Start. Die Prüfung von Crush 1.1.0 nutzt PE-Metadaten. Unbekannte Crush-Versionen erfordern manuelle Bestätigung. Für Apogee verwaltet LAIS keine Vorlage. Die Prüfung betrifft nur die Konfiguration. Widersprüchliche Startbelege lassen den jeweiligen Wert unbekannt. Mehrdeutige Abschaltangaben oder inaktive Optionen sperren die Cache-Konfiguration. Keine automatischen Änderungen oder Ausweichprofile.

[K9](K9.de.md) qualifiziert das Paket b13642. Start und Doctor behalten die [K8](K8.de.md)-Prüfung aller 52 lokalen EXE- und DLL-Dateien bei. Den separaten Befehl devices nur auf verifizierten Installationen nutzen. UNKNOWN sperrt die Ausführung. Das letzte funktionsfähige Paar aus Backend und Launcher zusammen erhalten und ein geprüftes Profil für den geänderten Build anfordern. INI-Änderungen und Hilfetext bewirken keine Freigabe. Die [K7-Aufnahme](K7.de.md) bleibt Diagnosenachweis. Die Offline-Textprüfungen behalten die Grenzen von 32 Zeilen und 8192 Zeichen pro Optionsblock. Seit K2 prüft LAIS den ganzzahligen Kontext beider Crush-Vorlagen vor regulärem Start und Coding.

Die fünf Fälle umfassen erste Anfrage, identischen Prompt, Ergänzung, geänderten Anfang und synthetische Zusammenfassung mit Fortsetzung. Eine Cold-Angabe belegt keinen kalten Betriebssystemcache. Stopwatch misst Sekunden, Backend-Timings liefern soweit vorhanden ausgewertete und wiederverwendete Tokens sowie Prefill und Decode in Millisekunden. Momentaufnahmen beim Laden belegen keine Spitzen. TTFT ohne Streaming, Verdrängungen, Agentenverdichtung, UI-Quoten und erneute Dateizugriffe bleiben ohne Instrumentierung unbekannt. Kein persistenter KV-Cache. Hardwarequalifizierung mit 64k, 96k oder 128k benötigt eine separate Freigabe. Siehe [Teststatus](../TESTSTATUS.de.md).
