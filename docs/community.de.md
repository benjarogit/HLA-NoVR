# Half-Life Alyx NoVR Community-Versionen

[English](community.md)

Dieser unabhängige Fork ist in Entwicklung. Es gibt noch keine freigegebene Community-Version. Für Tests bitte getrennte Installationen und Kopien der Spielstände verwenden.

| Installation | Startweg |
| --- | --- |
| Steam unter Windows oder Linux | [Community-Launcher](https://github.com/benjarogit/HLA-NoVR-Launcher/tree/main) mit passendem [Helper](https://github.com/benjarogit/HLA-NoVR-Launcher-Helper/tree/main) |
| Steam Deck | Standardmenü verwenden. Die Auswahl steam_deck lädt main mit aktiviertem Standardmenü. |
| AnkerGames unter Linux | Separater Adapter und vorhandener AnkerGames-Starter |

## Branches und Downloads

| Was du suchst | Wo du es findest |
| --- | --- |
| Geprüfte Änderungen an der Mod | Der Community-Launcher lädt die Mod aus `main`. |
| Launcher und passender Helper | [Launcher-Releases](https://github.com/benjarogit/HLA-NoVR-Launcher/releases). Solange dort kein Paket steht, gilt die Bauanleitung unten. |
| AnkerGames unter Linux | [Eigenständiges v20-Paket](https://github.com/benjarogit/ankergames-linux-wrapperfix.ofme/releases/tag/alyx-linux-v20) |
| Neue Änderungen im Test | `codex/develop` |
| Unverändertes Original | `codex/upstream` |

Weitere Branches dienen einzelnen Pull Requests. Du musst sie weder auswählen noch selbst zusammenführen.

## Steam-Testversion

1. Helper mit CMake und Launcher mit Godot 4.4.1 bauen. HLA-NoVR-Launcher-Helper-Linux oder HLA-NoVR-Launcher-Helper.exe neben den Launcher legen. Ohne Helper wird das Standardmenü verwendet.
2. Launchersprache auswählen. Falls die Erkennung fehlschlägt, den Steam-Spielordner wählen. Für die Community-Version `main` auswählen. Auf `codex/develop` liegen zusätzliche Änderungen zur Prüfung.
3. Play wählen. Für Tests eine separate Kopie der Konfiguration behalten. Das Installationsprogramm überspringt vorhandene Tastenbelegungen und ignoriert Dateien außerhalb der Mod-Pfade.

Der Launcher prüft das neueste Release auf eine neue Programmdatei und deren SHA-256-Prüfsumme. Mod-Updates prüft er separat im gewählten Branch. Ändert sich `version.lua`, lädt er die Mod auch ohne neues Launcher-Release herunter. Eigene Belegungen in `bindings.lua` bleiben erhalten.

### Was du im Spiel siehst

Im Hauptmenü kannst du ein neues Spiel starten oder deinen Spielstand fortsetzen. Auf dem Balkon in City 17 siehst du das Fadenkreuz in der Bildschirmmitte.

![Deutsches NoVR-Hauptmenü mit „Weiter“ und „Neues Spiel starten“](screenshots/novr-menu-de.webp)
![Blick vom Balkon über City 17 mit dem Fadenkreuz in der Mitte](screenshots/city-17-balcony.webp)

Achte beim Spielen auf die Hinweise in der Bildschirmmitte. An der Winde bestätigt der Text, dass du die Stange gelöst hast. Am Fenster siehst du, wie du springst und dich in der Luft duckst. Die angezeigten Tasten können bei dir anders belegt sein.

![An der Winde erscheint die Bestätigung „Stange der Winde gelöst.“](screenshots/winch-hint.webp)
![Sprung durchs Fenster mit der Leertaste und gedrückter Strg-Taste in der Luft](screenshots/crouch-jump.webp)

## AnkerGames-Testversion unter Linux

1. Vollständigen Git-Checkout von codex/develop, Lua 5.1 und einen vertrauenswürdigen [Wrapper](https://github.com/benjarogit/ankergames-linux-wrapperfix.ofme) am Tag `alyx-linux-v20` verwenden. Der Paketbau führt den lokalen Wrapper-Helper aus. Für die normale Installation genügt die [Anleitung für Linux v20](https://github.com/benjarogit/ankergames-linux-wrapperfix.ofme/blob/alyx-linux-v20/docs/de/games/half-life-alyx.md).
2. Im Mod-Verzeichnis `python3 integrations/ankergames/build.py /pfad/zum/wrapper /tmp/novr-adapter.zip` ausführen. Einen neuen Dateinamen wählen.
3. In einer isolierten Testinstallation `HLA_STARTER_MODE=install HLA_STARTER_ZIP=/tmp/novr-adapter.zip sh /pfad/zum/wrapper/scripts/half-life-alyx-starter.sh /bin/false "/pfad/zum/test/game/bin/win64/hlvr.exe"` ausführen. Der Platzhalter für den Runner gilt nur für die Installation.
4. Im eingerichteten AnkerGames-Starter **Start without VR** wählen. Die normale Online-Installation lädt weiter den ursprünglichen Steam-Deck-Branch.

Der Adapter erzeugt drei überlappende Lua-Dateien aus der festgelegten Originalversion mit den Implementierungen des Wrappers. Er prüft die freigegebenen Dateistände, die Interaktionsfunktionen, die Wiederholbarkeit und die Lua-Syntax. Die übrigen Mod-Dateien stammen aus dem Fork. Die Kern-Mod läuft unabhängig von AnkerGames.

## Nur die Konsolentaste des Spiels verwenden

Wenn du die Konsole schon über das Spiel öffnen kannst, setze vor dem Start in `game/hlvr/scripts/vscripts/bindings.lua` den Eintrag `CONSOLE = ""`. Standardmäßig ist `"C"` eingestellt. Bei einem leeren Wert legt NoVR keine zusätzliche Konsolentaste fest.

Gespeicherte Belegungen bleiben erhalten. Prüfe in der Konsole mit `bind C`, welche Funktion auf C liegt. Wenn dort noch `+toggleconsole` steht und du diese Belegung entfernen möchtest, führe `unbind C` und danach `writekeybindings` aus.

## Mund mit Alt zuhalten

Im Steam-Launcher mit eigenem Spielmenü kannst du die [vorgeschlagene Alt-Taste](https://github.com/HLANoVR/HLA-NoVR/pull/297) selbst wählen. Die Standardtaste bleibt **H**.

1. Prüfe unter **Optionen → Tastenbelegung**, ob Alt frei ist.
2. Wähle **Mund Verdecken** und drücke die linke Alt-Taste.
3. Starte das Spiel neu und halte Alt gedrückt, wenn Alyx in der Nähe von Jeff husten muss.

Mit dem Standardmenü kannst du bei geschlossenem Spiel im Installationsordner unter Windows oder Linux in `game/hlvr/scripts/vscripts/bindings.lua` die vorhandene Zeile auf `COVER_MOUTH = "ALT"` ändern. Mit `COVER_MOUTH = "H"` stellst du die Standardtaste wieder her.

## Laserminen auf der Hotelstraße

Rüste auf `a3_hotel_street` das Multitool aus, geh nah heran und ziele direkt auf die Mine. Drücke die primäre Feuertaste (standardmäßig die linke Maustaste). Warte, bis der Strahl verschwindet, bevor du die Tür öffnest. Beim Laden entfernt das Spiel Minen, die du mit dem Multitool entschärft hast. Die übrigen Minen bleiben an ihrem Platz.

Der Hinweis zum Ducken im Sprung zeigt jetzt deine Tasten für Springen und Ducken an. Bei eigener Belegung ist der Hinweis auf Englisch. Für das Fenster in der Quarantänezone gibt es einen eigenen Hinweis.

## Tore und Riegel

Drücke am Gittertor über den Minen im Verarbeitungswerk die Benutzen-Taste (standardmäßig **E**). Ziele an der ersten Schiebetür in der Brennerei auf die Tür oder den Griff und drücke die Taste, um den kleinen Riegel zu lösen. Warte, bis sich die Tür öffnet.

## Workshop

[Welche Zusatzkampagnen laufen?](https://www.moddb.com/mods/half-life-alyx-novr#9305193) Die folgenden Startkarten stehen sowohl in der [Upstream-Liste](https://github.com/HLANoVR/HLA-NoVR/tree/mods) als auch im [geprüften Skript](https://github.com/HLANoVR/HLA-NoVR/blob/648f17ed775feadc4ac3bbc6d593ae200d2d2213/game/hlvr/scripts/vscripts/modsupport.lua). Der [Community-Launcher](https://github.com/HLANoVR/HLA-NoVR-Launcher/pull/81) sendet Aktivierung und Kartenstart zusammen. Der Menütest hat die Befehlsfolge für alle acht Einträge geprüft. Ein Spieltest der acht Kampagnen im Fork steht aus. [Incursion](https://www.moddb.com/mods/half-life-alyx-novr#9186420) ist dort nicht aufgeführt. Die Kompatibilität bleibt offen.

| Steam Workshop | Startkarte |
| --- | --- |
| [Levitation](https://steamcommunity.com/sharedfiles/filedetails/?id=2881604879) | `01_intro` |
| [Extra-Ordinary Value](https://steamcommunity.com/sharedfiles/filedetails/?id=2938438773) | `youreawake` |
| [Belomorskaya Station](https://steamcommunity.com/sharedfiles/filedetails/?id=2110621864) | `belomorskaya` |
| [Overcharge](https://steamcommunity.com/sharedfiles/filedetails/?id=2113083464) | `mc1_higgue` |
| [Post-Human](https://steamcommunity.com/sharedfiles/filedetails/?id=2951332188) | `post-human_intro` |
| [Buckshot Bugs](https://steamcommunity.com/sharedfiles/filedetails/?id=3086502947) | `buckshot_bugs` |
| [Re-Education](https://steamcommunity.com/sharedfiles/filedetails/?id=2944449326) | `re-education` |
| [Loco-motive](https://steamcommunity.com/sharedfiles/filedetails/?id=2212946578) | `locomotive` |

1. Für diese Karten den **Original-Launcher** in einer separaten Steam-Testinstallation verwenden. Der Community-Fork hat derzeit keinen eigenen `mods`-Zweig.
2. Die gewünschte Kampagne im Workshop abonnieren, im Original-Launcher `mods` als Branch wählen und Play drücken.
3. In einem separaten Spielstand über die Konsole mit `addon_list` die Aktivierung prüfen. Für Levitation zum Beispiel `addon_play 01_intro` ausführen. Für die Originalkampagne anschließend wieder `main` wählen.

**Weitere Kampagnen.** Laut [Kompatibilitätsliste des Originalprojekts](https://github.com/HLANoVR/HLA-NoVR/blob/648f17ed775feadc4ac3bbc6d593ae200d2d2213/README.md) sind Resident Alyx: biohazard, GoldenEye Alyx 007 – Dam und Red Dust noch in Entwicklung oder ohne Unterstützung. Ihre Kartennamen stehen im Skript. Im Launcher dieses Forks gibt es dafür keine Startknöpfe. Im Workshop-Zweig des Originalprojekts entfallen außerdem die Stromrätsel.

<details>
<summary>Levitation startet, aber die Leiter oder das Ventil reagiert nicht</summary>

1. Abonniere alle fünf Teile der [Steam-Sammlung](https://steamcommunity.com/sharedfiles/filedetails/?id=2881604879). Die Nummer der Sammlung ist keine spielbare Karte.
2. Prüfe mit `addon_list`, ob alle fünf Teile aktiv sind. Ihre IDs sind `2880785403`, `2883987737`, `2883990019`, `2883993586` und `2884416378`.
3. Prüfe, ob du den Zweig `mods` des Originalprojekts verwendest. In `01_intro` musst du direkt am Fuß der Leiter **Benutzen** drücken. Das Uhrturmventil hat eine eigene Interaktion auf der nächsten Karte `02_notimelikenow`.

Wenn du weiterhin festhängst, gib bei [Issue #288](https://github.com/HLANoVR/HLA-NoVR/issues/288) die Karte und den betroffenen Gegenstand an. Wir haben die [Skriptaufrufe](https://github.com/HLANoVR/HLA-NoVR/blob/648f17ed775feadc4ac3bbc6d593ae200d2d2213/game/hlvr/scripts/vscripts/modsupport.lua) isoliert geprüft. Der Spieltest steht noch aus.

</details>

## Offene Rückmeldungen von ModDB

| Meldung | Stand und nächste Prüfung |
| --- | --- |
| [Jeff – Müllpresse bleibt offen](https://www.moddb.com/mods/half-life-alyx-novr#9298676) | Im [Test der Korrektur](https://github.com/HLANoVR/HLA-NoVR/pull/357) schloss ein Druck auf E die Tür vollständig, auch nach dem Laden. Der gesamte Abschnitt mit Jeff und die Aufzugprobleme aus [#268](https://github.com/HLANoVR/HLA-NoVR/issues/268) bleiben ungeprüft. |
| [Gegenstand verschwindet im Tutorial](https://www.moddb.com/mods/half-life-alyx-novr#9304486) | Mit aktiven Schwerkrafthandschuhen nahm E im vorbereiteten Labor erst die Pistole und dann das Magazin auf. Die Pistole hatte danach 10 Schuss. Der vollständige Tutorialablauf und das zusätzliche russische Sprachpaket aus [#286](https://github.com/HLANoVR/HLA-NoVR/issues/286) bleiben ungeprüft. |
| [Launcher – Fehler 5](https://www.moddb.com/mods/half-life-alyx-novr#9170653) | Bei [#48](https://github.com/HLANoVR/HLA-NoVR-Launcher/issues/48) bleibt die Ursache offen. Mit [der Launcher-Korrektur](https://github.com/HLANoVR/HLA-NoVR-Launcher/pull/80) war „Spielen“ nach simulierten Downloadfehlern wieder verfügbar. Bitte melde, ob der Fehler beim Versionscheck oder beim Download auftritt. |

## Taschen und Laden nach dem Tod

Ziele auf den Batteriesockel oder die Heilstation und drücke die Taste zum Ablegen (standardmäßig **X**). Fehlt der passende Gegenstand, bleiben beide Taschen unverändert. Ziele zum normalen Ablegen auf eine freie Stelle.

Beim Tod gibt NoVR beide Angriffstasten frei, bevor es die Tasten zum Laden umbelegt. Im Linux-Test mit der Schnellfeuerwaffe blieb das Magazin nach F9 unverändert, bis erneut geschossen wurde.

## Combine-Suppressor

Der Suppressor kann in der Verarbeitungsanlage wieder schießen. Die Waffenliste enthält jetzt das schwere Maschinengewehr. Die HUD-Symbole des Forks bleiben erhalten. Im isolierten Linux-Test auf der Originalkarte erlitt die Spielfigur aus kurzer Distanz mehrere Treffer. Der Test stellte die Begegnung nach der Liftfahrt nach. Der vollständige Weg und Windows wurden dabei nicht geprüft.

## Pflege

Korrekturen in diesem Fork pflegen. Offene Fehlerberichte und neue Änderungen im Originalprojekt prüfen und passende Commits nach Tests gezielt übernehmen. Keine neuen Pull Requests beim Originalprojekt einreichen. Wrapper-spezifische Anpassungen getrennt halten. Vor einer Paketfreigabe Neuinstallation, Upgrade, Kartenstart und eine Spielstandkopie prüfen.

Nimm Änderungen unter `game/` zuerst mit `git add` auf. Führe dann `python3 tests/mod_version.py --write` aus und nimm `game/hlvr/scripts/vscripts/version.lua` ebenfalls mit `git add` auf. Die CI prüft die Paketkennung gegen den Git-Index. Reine Dokumentationsänderungen lösen keinen Download aus.
