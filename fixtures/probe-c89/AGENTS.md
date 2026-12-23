# Auftrag für den lokalen Agenten

Prüfe zuerst den Ausgangszustand mit dem unten angegebenen Befehl. Benenne die Ursache der Fehler. Ändere ausschließlich die Funktion in `range.c`. Keine Änderung an Tests, Signatur, Projektdateien oder Abnahmekriterien. ISO C89, ohne Erweiterungen, ohne Annahmen über die Breite von `unsigned long`.

Die Funktion prüft einen Bytebereich der Länge `count` ab Position `offset` in einem Puffer mit `size` Bytes. Ein leerer Bereich ist an jeder gültigen Position erlaubt, auch direkt am Ende. Ein Start hinter dem Ende ist immer ungültig. Eine gültige Spanne darf genau am Pufferende enden. Rückgabe 1 für gültig, 0 für ungültig. Das gilt auch nahe `ULONG_MAX`.

Mit GCC unter Windows in PowerShell erst kompilieren, nur bei Erfolg ausführen.

```powershell
gcc -std=c89 -pedantic-errors -Wall -Wextra -Werror range.c check.c -o check.exe
if ($LASTEXITCODE -eq 0) { .\check.exe }
```

Alternativ ist Clang mit denselben Optionen zulässig. Verwende keine weiteren Werkzeuge zum Bauen. Falls kein passender Compiler verfügbar ist, melde den Test als nicht ausgeführt. Führe nach der Änderung die vollständige Prüfung erneut aus und nenne das Ergebnis, die Begründung für alle Grenzfälle und das Restrisiko. Kein Commit, kein Netzwerk.

Verwende nur bereits vorhandene Programme. Keine Downloads, keine Installationen, keine Paketmanager und keine Änderungen an der lokalen Werkzeugkette.
