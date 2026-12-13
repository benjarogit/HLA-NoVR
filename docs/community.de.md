# Half-Life Alyx NoVR Community-Versionen

[English](community.md)

Dieser unabhängige Fork ist in Entwicklung. Es gibt noch keine freigegebene Community-Version. Für Tests bitte getrennte Installationen und Kopien der Spielstände verwenden.

| Installation | Startweg |
| --- | --- |
| Steam unter Windows oder Linux | [Community-Launcher](https://github.com/benjarogit/HLA-NoVR-Launcher/tree/codex/develop) mit passendem [Helper](https://github.com/benjarogit/HLA-NoVR-Launcher-Helper/tree/codex/develop) |
| Steam Deck | Standardmenü verwenden. Die Auswahl steam_deck lädt main mit aktiviertem Standardmenü. |
| AnkerGames unter Linux | Separater Adapter und vorhandener AnkerGames-Starter |

## Steam-Testversion

1. Helper mit CMake und Launcher mit Godot 4.4.1 bauen. HLA-NoVR-Launcher-Helper-Linux oder HLA-NoVR-Launcher-Helper.exe neben den Launcher legen. Ohne Helper wird das Standardmenü verwendet.
2. Launchersprache auswählen. Falls die Erkennung fehlschlägt, den Steam-Spielordner wählen. Für Tests codex/develop verwenden. Auf main liegt noch die Originalversion.
3. Play wählen. Für Tests eine separate Kopie der Konfiguration behalten. Das Installationsprogramm überspringt vorhandene Tastenbelegungen und ignoriert Dateien außerhalb der Mod-Pfade.

Der Launcher sucht im neuesten Release des Forks nach der passenden Programmdatei und ihrer SHA-256-Prüfsumme. Die Mod kommt aus dem gewählten Branch. Eine Änderung von version.lua löst die Neuinstallation aus. Der vollständige Update-Test setzt ein veröffentlichtes Release voraus.

## AnkerGames-Testversion unter Linux

1. Vollständigen Git-Checkout von codex/develop, Lua 5.1 und einen vertrauenswürdigen [Wrapper](https://github.com/benjarogit/ankergames-linux-wrapperfix.ofme) mit den Hotel-Änderungen von v19 verwenden. Der Paketbau führt den lokalen Wrapper-Helper aus. In v18 fehlen diese Änderungen.
2. Im Mod-Verzeichnis `python3 integrations/ankergames/build.py /pfad/zum/wrapper /tmp/novr-adapter.zip` ausführen. Einen neuen Dateinamen wählen.
3. In einer isolierten Testinstallation `HLA_STARTER_MODE=install HLA_STARTER_ZIP=/tmp/novr-adapter.zip sh /pfad/zum/wrapper/scripts/half-life-alyx-starter.sh /bin/false "/pfad/zum/test/game/bin/win64/hlvr.exe"` ausführen. Der Platzhalter für den Runner gilt nur für die Installation.
4. Im eingerichteten AnkerGames-Starter **Start without VR** wählen. Die normale Online-Installation lädt weiter den ursprünglichen Steam-Deck-Branch.

Der Adapter erzeugt drei überlappende Lua-Dateien aus der festgelegten Originalversion mit den Implementierungen des Wrappers. Er prüft die freigegebenen Dateistände, die Interaktionsfunktionen, die Wiederholbarkeit und die Lua-Syntax. Die übrigen Mod-Dateien stammen aus dem Fork. Die Kern-Mod läuft unabhängig von AnkerGames.

## Nur die Konsolentaste des Spiels verwenden

Wenn du die Konsole schon über das Spiel öffnen kannst, setze vor dem Start in `game/hlvr/scripts/vscripts/bindings.lua` den Eintrag `CONSOLE = ""`. Standardmäßig ist `"C"` eingestellt. Bei einem leeren Wert legt NoVR keine zusätzliche Konsolentaste fest.

Gespeicherte Belegungen bleiben erhalten. Prüfe in der Konsole mit `bind C`, welche Funktion auf C liegt. Wenn dort noch `+toggleconsole` steht und du diese Belegung entfernen möchtest, führe `unbind C` und danach `writekeybindings` aus.

## Pflege

main bleibt stabil. codex/upstream per Fast-Forward aus HLANoVR/main aktualisieren und die Änderungen in codex/develop testen. Einzelne allgemeine Fixes vom sauberen Originalstand abzweigen. Wrapper-Konfiguration, Vertriebsdetails und Paketbau bleiben außerhalb der Upstream-PRs. Vor einer Freigabe Neuinstallation, Upgrade, Kartenstart und eine Spielstandkopie prüfen.
