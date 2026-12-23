# LAIS 1.1.0 — Konfigurierbare Coding-Benchmark-Fixtures

[English](LAIS-1.1-BENCHMARK-FIXTURES-TASK.md)

## Identität und Freigabe

- Task-ID: LAIS-1.1-BENCHMARK-FIXTURES.
- Repository: `M4SSD35TRUCT10N/lais`; Ausgangsstand: funktional eingefrorenes LAIS 1.0.1. Vor Implementierung den exakt freigegebenen Checkout bestätigen.
- Ziel: 1.1.0, neben dem separat vorgemerkten Auftrag Storage-Lebenszyklus. Dieses Dokument merkt eine Anforderung vor; es gibt keine Implementierung, Installation, Versionsänderung oder Veröffentlichung frei.
- [Repository-Regeln](../../AGENTS.de.md), [Übergabestatus](STATE.de.md), [Programmiervorgaben](../CODING.de.md), [Sicherheit](../SECURITY.de.md) und einschlägige Repository-Skills lesen. Bestehenden Selftest aus dem Checkout vor Änderungen ausführen.
- Umfang nach Beauftragung: Auswahl/Validierung der Coding-Benchmarks, zugehörige Metadaten und Tests in `lais.cmd` sowie entsprechende zweisprachige Dokumentation. Kein sachfremdes Refactoring.

## Beobachtetes Problem

Im nativen Windows-Praxisbetrieb am 23. Dezember 2026 wurde eine als frische C89-Benchmark-Kopie vorgesehene Umgebung namens `probe-c89-qwen-coder` durch `lais bench coding --cache warm --agent crush` vor dem Agentenstart abgewiesen. Die Prüfung von `Invoke-LaisCodingBenchmark` bestätigt, dass sowohl das Referenzverzeichnis als auch vier zugelassene Vergleichsverzeichnisnamen mit festem Elternpfad hartcodiert sind. Neue Modell-/Agentenkombinationen erfordern Launcher-Änderungen. Die Referenz selbst ist kein zulässiges Arbeitsverzeichnis.

Die Ablehnung ist eine wirksame bestehende Sicherheitsmaßnahme und kein Beleg für einen Fehler von Crush oder des Modells. Nicht durch Erweiterung einer hartcodierten Liste, Entfernen der Schutzprüfung oder Ausführung in der Referenz beheben.

## Gefordertes Verhalten

1. Der Eigentümer kann eine lokale Referenz-Fixture und zusätzliche entbehrliche Benchmark-Arbeitsverzeichnisse unabhängig von Namen, Modell, Agent und Laufwerk explizit konfigurieren. Validierte, typisierte, versionierte lokale LAIS-Konfiguration verwenden (keine beliebigen Shell-Strings). Expliziten Konfigurations-/Registrierungsablauf und rein lesende Anzeige der effektiven Einstellungen dokumentieren; keine implizite Registrierung durch Verzeichniswechsel, Wildcards oder Agenteneingaben. Exakten CLI-Vertrag vor Implementierung dokumentieren.
2. `lais bench coding --cache cold|warm|unknown --agent opencode|apogee|crush` bleibt kompatibel. Aktuelles Verzeichnis gegen die explizit zugelassene Konfiguration auflösen; neue modell-/agentenspezifische Arbeitskopien ohne Launcher-Änderung unterstützen. Bestehende vier Vergleichsverzeichnisse und Referenz als Kompatibilitätsstandard bei fehlender neuer Konfiguration erhalten; ungültige Konfiguration sicher ablehnen, nicht stillschweigend auf Standards zurückfallen.
3. Kanonische absolute lokale Pfade, Identitäten, Verzeichnis-/Dateitypen und alle relevanten vorhandenen Pfadvorfahren auf Reparse Points, Junctions und unsichere/mehrdeutige Pfade prüfen. Fehlende/nicht zugängliche Fixtures, Netzwerkpfade, überlappende Referenz-/Arbeitsverzeichnisse (auch Identität, Verschachtelung, Aliasing), Laufwerkswurzeln und nicht freigegebene Verzeichnisse ablehnen. Keine beliebigen Pfade anlegen, überschreiben oder löschen; keine produktiven Projekte, Tools, Modellbestände oder NAS berühren. Eigentümerfreigabe ersetzt keine OS-Sandbox; Warnung über Agenten-/Codeausführung mit Eigentümerrechten beibehalten.
4. Referenzintegrität erhalten und stärken: bekannte fehlerhafte C89-Fixture (`range.c`, byteidentisches `check.c`, Aufgabeneingaben) und explizit validierten vertrauenswürdigen Ausgangsstand beibehalten. Referenz und frische Arbeitskopie vor Agentenstart prüfen; unabhängiger strikter C89-Vorabtest muss den beabsichtigten Fehler reproduzieren. Referenz, Tests, Agentenkonfiguration und Aufgabeneingaben erhalten; Endergebnis unabhängig gegen unveränderte Referenz abnehmen. Bestehende Testassertionen, Abnahmekriterien, Cacheklassifikation, Loopback-/API-Prüfungen, explizite Bestätigung und TTCS-Messung nicht abschwächen. Identitäten und Hashes an den relevanten Grenzen erneut prüfen; Abweichungen ablehnen statt neue Referenzbytes ungefragt zu übernehmen. Benutzte Arbeitskopie nicht automatisch zurücksetzen.
5. Ergebnis-Metadaten müssen Benchmark-Fixture/Ausgangsstand und kanonisches Referenz-/Arbeitsverzeichnis, tatsächlichen Agenten und Version/Hash, kanonische Modell-ID oder nachgewiesene effektive Modellidentität, belegte Quantisierung, wirksamen Kontext und KV-Konfiguration, Cacheklasse und gemessene Ergebnisse ausweisen. Vorhandene belastbare Nachweise wiederverwenden, angeforderte Einstellungen von beobachteten Laufzeitdaten unterscheiden, fehlende Metadaten als unbekannt kennzeichnen; keinen geprüften Wert aus einem Verzeichnisnamen ableiten. Secrets oder rohe Prompts standardmäßig nicht speichern.
6. Bestehende API-Benchmarks, Agentenadapter, Runtime, Konfigurationskompatibilität und Sicherheitsverträge erhalten. Keine neue Runtime, Abhängigkeit, Netzwerkdienste oder Agentenausführung in beliebigen Repositorys einführen. Kein neuer/geänderter Release-Tag oder Versionswechsel ohne Freigabe.

## Abnahme

Nur entbehrliche kleine synthetische Fixtures verwenden. Kein produktives Projekt, Modellbestand, echtes Modell, Netzwerk oder GPU für Entwicklungsarbeiten erforderlich.

- Ursprüngliche Ablehnung reproduzieren; neues entbehrliches Vergleichsverzeichnis außerhalb der bisherigen Vierer-Namensliste konfigurieren und unveränderten Vorabtest-/Agenten-/Abnahmeablauf nachweisen. Aktuelles Verzeichnis allein berechtigt nicht zur Ausführung.
- Ursprüngliche Standardverzeichnisse lösen sich weiterhin wie bisher auf; Referenz selbst wird immer als Arbeitsverzeichnis abgelehnt.
- Fehlerhafte/fehlende/widersprüchliche Konfiguration, nicht registriertes Verzeichnis, fehlende Fixture, geänderten Ausgangsstand/Test/Konfiguration/Aufgabeneingaben, bereits fehlerfreie Arbeitskopie, Überlappung von Referenz/Arbeitskopie, Groß-/Kleinschreibungs- und Pfadaliase, Reparse Points/Junctions in Vorfahren, Netzwerkpfade und abgelehnte Bestätigung prüfen. Keine Agenten- oder Compiler-Ausführung bei ungültigem Preflight; geschützte Bytes unverändert. Kontrollierte simulierte Agentenausführung für Offline-Regressionstests.
- Eigenständige erfolgreiche Abnahme nach Muster 15/15 sowie fehlgeschlagenen/unterbrochenen Agentenlauf, geänderte Tests/Referenz, von null abweichenden Agenten-Exit und nachträgliche Abweichungen prüfen; bei ungültigen Ergebnissen niemals Abnahme/TTCS melden. Cold-/Warm-/Unknown-Semantik erhalten und Metadaten für nachgewiesene und unbekannte Werte ausweisen.
- Alle bestehenden und neuen Selftests aus dem Checkout ausführen; exakte Befehle, Anzahlen und Exitcodes berichten. PowerShell-5.1-/Windows-Verhalten separat prüfen, nicht geprüfte native Fälle als Release-Blocker statt als Erfolg ausweisen. EN/DE-Hilfe und Leitfäden aktualisieren, finalen Diff prüfen, Quellcode-/Runtime-/Release-Änderungen von diesem reinen Dokumentations-Backlog-Commit trennen.
