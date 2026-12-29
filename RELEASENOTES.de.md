# LAIS 1.1.0 · Begrenzte Betriebsfreigabe

[English](RELEASENOTES.md) · 30. Dezember 2026 · Windows 11 x64 · ISC

Enrico Lefass gibt diese Version auf Grundlage von K10-15F2E2800206 für den dokumentierten Umfang frei. **N2 bleibt für uneingeschränkten Betrieb BLOCKED.** Recovery nach tatsächlichem Hostneustart oder physischem Stromausfall unter Last ist unqualifiziert. Quelle, Freigabebelege, Journale und Sicherung erhalten. Ein Prozessneustart belegt keine Recovery auf Hostebene.

## Änderungen seit 1.0.1

- Kanonische ID umbenennen oder Metadaten austragen, ohne Modelldateien zu verschieben. Demote kopiert ein geprüftes Bündel von Hot nach Warm und erhält Hot. Eine offene Transaktion sperrt das Ziel auch bei fehlendem Journal.
- Für Coding-Benchmarks getrennte Arbeitsverzeichnisse mit unveränderten Referenzeingaben registrieren. Schema 2 erfasst unabhängige Prüfungen, Ergebnisse und menschliche Eingriffe. Werkzeugerkennung und Skill-Übergabe haben getrennte Nachweise.
- Effektiven Kontext, Ausgabereserven und Cache-Einstellungen prüfen. Der RAM-Prompt-Cache hat standardmäßig 1024 MiB. Explizite Null deaktiviert ihn im qualifizierten Profil. KV- und Betriebssystemcache bleiben getrennt.
- OpenCode 2.x über die zeitlich begrenzte Versionsausgabe der autorisierten Programmdatei prüfen. Bun-Metadaten allein erlauben keinen Start.

## Vor dem Wechsel

`LAIS-v1.1.0.zip` gegen `LAIS-v1.1.0.zip.sha256` prüfen. In ein neues lokales Verzeichnis entpacken und `.\lais.cmd selftest` ausführen. Offene Transaktionen vor dem Wechsel mit dem ursprünglichen vertrauenswürdigen Launcher abschließen. Launcher, Kurzstart, Einstellungen, Katalog und Transaktionsbelege konsistent sichern. Zuerst `--plan` nutzen. Für die Rückkehr alle Vorgänge stoppen, offene Arbeiten klären und den zusammengehörigen Bestand wiederherstellen. Keine Belege unterschiedlicher Sicherungsstände mischen.

Start und Doctor benötigen das qualifizierte Windows-x64-Vulkan-Paket llama.cpp b13642, Katalogrevision 2 und die 52 Komponenten. Bei fehlgeschlagener Verifikation das letzte funktionierende Paar behalten. Das Archiv hat 31.158.122 Bytes und SHA-256 `BC28E0F0D391E16449A807CEA6FF3AB49B036AAAB85C621F5E629D81A30DB3B8`. Eine unabhängig verifizierte Herausgebersignatur fehlt. Sechs Metadatenbeobachtungen betreffen Größen als Text, Bruch oder Exponentialangabe sowie einelementige Listen für tag_name, name und state. Hash- und Komponentenprüfung bleiben verbindlich.

## Abnahme

Die unabhängige Matrix enthält **74 PASS, 0 FAIL, 5 BLOCKED**. N1 umfasst isolierte Neuinstallation und Rückbau mit prozesslokalem PATH. N4 umfasst begrenzte lokale Inferenz und Cache-Vergleich mit einem 4B-Modell. Produktionsmigration und allgemeine Kapazität bleiben ungeprüft.

Der Eigentümer erkennt N3 unter Beibehaltung der Verfahrensabweichungen technisch an. Der interaktive OpenCode-Lauf bestand 15/15 unveränderte Prüfungen. Trotz geforderter Einzelfreigaben blieben fünf Projektberechtigungen gespeichert. Die genaue Anzahl der Bestätigungen ist ungeprüft. Drei Shell-Syntaxfehler widersprechen den gemeldeten null Fehlversuchen. Der Lauf belegt weder ausschließliche Einzelfreigaben noch unbeaufsichtigte Leistung. Das stillgelegte Labor bleibt bis zur bestätigten geschützten Sicherung isoliert.

Neben N2 bleiben F1a (Vertragschronologie), E12 (zusätzlicher Coverage-Vertrag), K8 (automatische Skill- und Shell-Übergabe) und N5 (optionale Profilierung) offen. Siehe [Betriebsanleitung](docs/guides/CANDIDATE.de.md), [Teststatus](docs/TESTSTATUS.de.md) und [Änderungshistorie](CHANGELOG.de.md). Die produktive Installation erfolgt separat.
