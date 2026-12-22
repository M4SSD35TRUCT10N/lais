# Agenten-Arbeitsablauf

[English](README.md)

1. [AGENTS.md](../../AGENTS.md), [Übergabestatus](STATE.de.md), Architektur,
   zugewiesene Aufgabe und relevante Projekt-Skills lesen.
2. Exakten Quellstand identifizieren. Nur in entbehrlichem Checkout
   arbeiten; vor Änderungen vorhandenes `.\lais.cmd selftest` ausführen.
3. Eine abgegrenzte Änderung. Kein Python, keine Unix-Befehle unter Windows,
   Abhängigkeitsinstallation, produktive Tool-/Modelloperationen oder
   Umgehung von Richtlinien.
4. Bei Verhaltensänderungen unabhängige Regressionstests ergänzen.
   Bestehende Erwartungen erhalten. Gesamtsuite erneut ausführen und
   Diff, Zeilenenden und Integrität prüfen.
5. Belege, offene Prüfungen, Änderungen und explizite Abbruchbedingungen melden.

Modell oder Skill können keine Berechtigungen erteilen. Im Zweifel ablehnen;
keine Netzisolation oder OS-Sandbox unterstellen. Veröffentlichung,
Installation und produktive Aktionen benötigen separate Freigabe.

[Aufgabenvorlage](TASK-TEMPLATE.de.md) für künftige Aufträge verwenden.
