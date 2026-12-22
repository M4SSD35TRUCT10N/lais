# LAIS — Sicherheit

[English](SECURITY.md)

## Vertrauensgrenzen

- Die Inferenzschnittstelle ist standardmäßig an Loopback gebunden. Im
  getesteten Zustand gibt es keinen API-Key und CORS erlaubt alle Origins.
  Loopback ist keine Authentifizierung. Port nicht freigeben; Server bei
  Nichtbenutzung beenden.
- Lokale Inferenz ist keine Betriebssystem-Netzwerktrennung; LAIS ist keine
  OS-Sandbox. Optionale Agenten können je nach eigener Konfiguration Dateien
  lesen/ändern, Befehle ausführen und externe Provider/Werkzeuge nutzen.
- Effektive Agentenregeln und Berechtigungen prüfen. Isolierte Projektkopien
  benutzen; unbeaufsichtigte Agentenarbeit ist kein freigegebener 1.0-Ablauf.
- Erzeugte Ausgaben sind nicht vertrauenswürdig. Nicht allein deswegen
  ausführen, weil sie vom lokalen Modell stammen. Wichtiges separat prüfen.
- Lokaler Chatverlauf und Logs können sensible Daten enthalten. Vor
  Weitergabe prüfen. Keine Zugangsdaten, Laufzeitkonfigurationen oder Rohlogs
  committen.
- Der gesamte Baum `docs/history/` ist privat und lokal, auch historische
  Markdown-Dateien. Nicht hochladen, erzwungen hinzufügen oder öffentlich
  archivieren. Separat unter Kontrolle des Eigentümers sichern.

## Tool- und Modellintegrität

Downloads brauchen ausdrückliche Zustimmung; verfügbare Release-SHA-256-
Daten werden verifiziert. Ein passender Hash belegt Inhaltsgleichheit, nicht
Vertrauenswürdigkeit einer Release- oder Modellquelle. Drittanbieterlizenzen
und Herkunft sind getrennt von LAIS' ISC-Lizenz.

Bundle-Prüfungen, identifizierte Speicherwurzeln und exklusive
Transaktionssperren beschränken verwaltete Abläufe, nicht fremde Programme.
Reclaim braucht ausdrückliche Zustimmung und unabhängig verifizierte Kopien;
Cold ist weder Inferenzquelle noch Reclaim-Ziel. Bei Recovery dokumentierten
Befehl benutzen, keine Sperren/Journale manuell löschen.

Vor Wartung die [Storage-Spezifikation](specs/ARCHITECTURE-STORAGE.de.md)
lesen. Bei drohendem Datenverlust oder unerwartetem Netzwerkzugriff
abbrechen und reproduzierbare Details vertraulich an den Projektverantwortlichen
melden, ohne sensible Prompts oder Zugangsdaten.
