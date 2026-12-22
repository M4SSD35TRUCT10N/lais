# LAIS — Häufige Fragen

[English](FAQ.md)

**Muss ich für den Chat programmieren können?**
Nein. Nach Einrichtung LAIS öffnen, ein passendes Profil starten, warten
und den Browser-Chat in einem zweiten LAIS-Fenster öffnen. Die
[Anleitung](guides/LAIS-1.0.1-Anwenderhandbuch-DE.pdf) erklärt beide Fenster.

**Warum bleibt ein Fenster offen?**
Darin läuft der KI-Server. Nach Ende der Antwort den Chat schließen und
im Serverfenster Strg+C drücken. Der Browser allein beendet den Server nicht.

**Benötige ich Internet oder ein Konto?**
Für die erstmalige Beschaffung von Tools und Modellen ggf. ja.
Lokale Inferenz mit vorhandenen kompatiblen Modellen braucht keine Cloud.
Optionale Agenten und externe Programme können eigene Netzwerkdienste nutzen.

**Warum startet das Modell nicht?**
Mit `lais status`, `lais devices` und `lais doctor` prüfen. Das Profil muss
zur Hardware und dem Modell passen. Ein Plan startet nichts und ist kein
Nachweis, dass das Modell in den Speicher passt.

**Was bedeutet Cold: NICHT ABGEFRAGT?**
Das ist normal: Status und Plan kontaktieren das NAS nicht. Es wird nur
für ausdrücklich autorisierte Archivwartung benutzt.

**Was bedeutet SizeOnly?**
Die Länge passt; kein aktueller Hash-Nachweis. `lais model verify ID --tier 1`
prüft ein lokales Bundle vollständig (Tier 2 entsprechend).

**Warum dauert eine Aktion bei 100 % noch an?**
Nach der Lese- oder Kopierphase können Hashvergleich, Flush und
Publikation folgen. Erst die abschließende Erfolgsmeldung mit Exitcode 0
bestätigt den Vorgang.

**Kann ich einfach eine Modelldatei oder Sperre löschen?**
Nicht bei laufender oder unterbrochener Pflege. Nutze die expliziten
Wartungs- und Recovery-Befehle im Handbuch; geschützte Modellkopien dürfen
nicht durch adaptive Verdrängung verloren gehen.

**Kann LAIS bereits selbständig im Netz recherchieren oder nachts Code ändern?**
Der Chat hat durch LAIS keine automatische Internetsuche. Optional
installierte Agenten haben eigene Funktionen; unbeaufsichtigte Arbeit
ist kein abgenommener LAIS-1.0-Workflow. Siehe [Security](SECURITY.de.md).
