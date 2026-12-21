# Half-Life Alyx NoVR community builds

[Deutsch](community.de.md)

This independent fork is in development. No community release has been approved. Keep existing installations and saves separate from test installations.

| Installation | Start path |
| --- | --- |
| Steam on Windows or Linux | [Community launcher](https://github.com/benjarogit/HLA-NoVR-Launcher/tree/main) with a matching [helper](https://github.com/benjarogit/HLA-NoVR-Launcher-Helper/tree/main) |
| Steam Deck | Use the default menu. The launcher maps the steam_deck selection to main with the default menu enabled. |
| AnkerGames Linux | Use the dedicated adapter below and the existing AnkerGames starter. |

## Branches and downloads

| What you need | Where to find it |
| --- | --- |
| Verified mod changes | The community launcher downloads the mod from `main`. |
| Launcher and matching helper | [Launcher releases](https://github.com/benjarogit/HLA-NoVR-Launcher/releases). Until a package is available, use the build instructions below. |
| AnkerGames on Linux | [Separate v20 package](https://github.com/benjarogit/ankergames-linux-wrapperfix.ofme/releases/tag/alyx-linux-v20) |
| Changes under test | `codex/develop` |
| Original upstream snapshot | `codex/upstream` |

Other branches support individual pull requests. Players can ignore them.

## Steam development setup

1. Build the helper with CMake and the launcher with Godot 4.4.1. Put HLA-NoVR-Launcher-Helper-Linux or HLA-NoVR-Launcher-Helper.exe alongside the launcher. Without it the default menu is used.
2. Select the launcher language. Choose the Steam game directory if detection fails. Choose `main` for the community build, or `codex/develop` to test pending changes.
3. Choose Play. Keep a separate copy of the game configuration for tests. The installer skips existing bindings and ignores files outside the mod paths.

The launcher checks the latest release for its own executable and SHA-256 digest. It checks the selected branch separately for mod updates. A change to `version.lua` triggers a mod download even when there is no new launcher release. Existing `bindings.lua` settings stay in place.

### What to look for in the game

Use the main menu to start a new game or continue a save. On the balcony in City 17, look for the crosshair in the middle of the screen. These screenshots show the German interface.

![NoVR main menu with Continue and New Game in German](screenshots/novr-menu-de.webp)
![View over City 17 from the balcony with the crosshair in the center](screenshots/city-17-balcony.webp)

Watch the prompts in the middle of the screen. At the winch, a message confirms that the bar has been released. At the window, the prompt shows how to jump and crouch in midair. Your key bindings may differ.

![The message at the winch confirms that the bar has been released](screenshots/winch-hint.webp)
![Window prompt showing Space to jump and Ctrl to crouch in midair](screenshots/crouch-jump.webp)

## AnkerGames Linux development setup

1. Use a full Git checkout of codex/develop, Lua 5.1 and a trusted [wrapper](https://github.com/benjarogit/ankergames-linux-wrapperfix.ofme) checkout at tag `alyx-linux-v20`. The build runs the local wrapper helper. For a regular installation, follow the [Linux v20 guide](https://github.com/benjarogit/ankergames-linux-wrapperfix.ofme/blob/alyx-linux-v20/docs/en/games/half-life-alyx.md).
2. Run `python3 integrations/ankergames/build.py /path/to/wrapper /tmp/novr-adapter.zip` from the mod checkout. Use a new output filename.
3. In an isolated test installation, run `HLA_STARTER_MODE=install HLA_STARTER_ZIP=/tmp/novr-adapter.zip sh /path/to/wrapper/scripts/half-life-alyx-starter.sh /bin/false "/path/to/test/game/bin/win64/hlvr.exe"`. The runner placeholder is only for installation.
4. Choose **Start without VR** in the configured AnkerGames starter. The regular online install option still fetches the original Steam Deck branch.

The adapter rebuilds three overlapping Lua files from the pinned upstream baseline using the wrapper's implementations. It checks the reviewed fork revisions, the resulting interaction functions, repeat installation and Lua syntax. Other mod files come from the fork. The core mod has no AnkerGames runtime dependency.

## Use only the engine console shortcut

If you already open the console with the engine shortcut, set `CONSOLE = ""` in `game/hlvr/scripts/vscripts/bindings.lua` before starting NoVR. The default is `"C"`. An empty value stops NoVR from assigning an extra console key.

Existing saved bindings stay in place. If `bind C` in the console still reports `+toggleconsole` and you want to remove it, run `unbind C` and then `writekeybindings`. Check the current assignment first to avoid removing another action.

## Hold Alt to cover your mouth

With the Steam launcher's custom game menu you can choose the [proposed Alt shortcut](https://github.com/HLANoVR/HLA-NoVR/pull/297) yourself. The default remains **H**.

1. In **Options → Input Mapping**, check that Alt is free.
2. Select **Cover Mouth** and press left Alt.
3. Restart the game and hold Alt when Alyx needs to cough near Jeff.

With the default menu on Windows or Linux, close the game and edit the existing line in `game/hlvr/scripts/vscripts/bindings.lua` in your installation folder. Set it to `COVER_MOUTH = "ALT"` or restore the default with `COVER_MOUTH = "H"`.

## Hotel street tripmines

On `a3_hotel_street`, equip the multitool, move close and aim directly at the mine. Press primary fire (left mouse button by default). Wait for the beam to disappear before opening the door. Loading a save removes mines you already disarmed with the tool. Other mines remain in place.

The crouch-jump prompt now shows your assigned jump and crouch keys. Custom hints use English. The Quarantine Zone window has its own hint.

## Gates and latches

Use the interact key (default **E**) on the chain-link gate above the mines in the processing plant. At the first sliding door in the distillery, aim at the door or its handle to release the small latch. Wait for the door to open.

## Workshop

[Which add-ons work?](https://www.moddb.com/mods/half-life-alyx-novr#9305193) These starting maps appear in both the [upstream list](https://github.com/HLANoVR/HLA-NoVR/tree/mods) and the [reviewed script](https://github.com/HLANoVR/HLA-NoVR/blob/648f17ed775feadc4ac3bbc6d593ae200d2d2213/game/hlvr/scripts/vscripts/modsupport.lua). The [community launcher](https://github.com/HLANoVR/HLA-NoVR-Launcher/pull/81) sends activation and map selection together. A menu test verified the command sequence for all eight entries. The eight campaigns still need in-game testing in the fork. [Incursion](https://www.moddb.com/mods/half-life-alyx-novr#9186420) is unlisted and its compatibility is unknown.

| Steam Workshop | Starting map |
| --- | --- |
| [Levitation](https://steamcommunity.com/sharedfiles/filedetails/?id=2881604879) | `01_intro` |
| [Extra-Ordinary Value](https://steamcommunity.com/sharedfiles/filedetails/?id=2938438773) | `youreawake` |
| [Belomorskaya Station](https://steamcommunity.com/sharedfiles/filedetails/?id=2110621864) | `belomorskaya` |
| [Overcharge](https://steamcommunity.com/sharedfiles/filedetails/?id=2113083464) | `mc1_higgue` |
| [Post-Human](https://steamcommunity.com/sharedfiles/filedetails/?id=2951332188) | `post-human_intro` |
| [Buckshot Bugs](https://steamcommunity.com/sharedfiles/filedetails/?id=3086502947) | `buckshot_bugs` |
| [Re-Education](https://steamcommunity.com/sharedfiles/filedetails/?id=2944449326) | `re-education` |
| [Loco-motive](https://steamcommunity.com/sharedfiles/filedetails/?id=2212946578) | `locomotive` |

1. Use the **original launcher** in a separate Steam test installation. The community fork currently has no `mods` branch.
2. Subscribe to the campaign in the Workshop, select `mods` in the original launcher and press Play.
3. Use a separate save slot and check activation with `addon_list` in the console. For Levitation, run `addon_play 01_intro`. Switch back to `main` for the original campaign.

**Other campaigns.** The [upstream compatibility notes](https://github.com/HLANoVR/HLA-NoVR/blob/648f17ed775feadc4ac3bbc6d593ae200d2d2213/README.md) list Resident Alyx: biohazard, GoldenEye Alyx 007 – Dam and Red Dust as unsupported or in development. Their map names appear in the script, but none has a launch button in this fork. The upstream Workshop branch also omits power-routing puzzles.

<details>
<summary>Levitation starts but the ladder or valve does not respond</summary>

1. Subscribe to all five parts in the [Steam collection](https://steamcommunity.com/sharedfiles/filedetails/?id=2881604879). The collection ID is not a playable map.
2. Check that `addon_list` shows all five parts enabled. Their IDs are `2880785403`, `2883987737`, `2883990019`, `2883993586` and `2884416378`.
3. Check that you are using the original project's `mods` branch. In `01_intro`, stand right at the foot of the ladder and press **Use**. The clock tower valve has its own interaction on the next map, `02_notimelikenow`.

If you are still stuck, include the map and object in [issue #288](https://github.com/HLANoVR/HLA-NoVR/issues/288). We checked the [script callbacks](https://github.com/HLANoVR/HLA-NoVR/blob/648f17ed775feadc4ac3bbc6d593ae200d2d2213/game/hlvr/scripts/vscripts/modsupport.lua) in isolation. An in-game test is pending.

</details>

## Open ModDB reports

| Report | Status and next check |
| --- | --- |
| [Jeff – compactor stays open](https://www.moddb.com/mods/half-life-alyx-novr#9298676) | In a [focused test](https://github.com/HLANoVR/HLA-NoVR/pull/357), pressing E once closed the door fully, including after loading. The full Jeff encounter and the elevator issues in [#268](https://github.com/HLANoVR/HLA-NoVR/issues/268) remain unverified. |
| [Item disappears during the tutorial](https://www.moddb.com/mods/half-life-alyx-novr#9304486) | With gravity gloves enabled in a staged lab test, E picked up the pistol and then the magazine, leaving 10 rounds loaded. The full tutorial and the extra Russian voice pack from [#286](https://github.com/HLANoVR/HLA-NoVR/issues/286) remain unverified. |
| [Launcher error 5](https://www.moddb.com/mods/half-life-alyx-novr#9170653) | The cause of [#48](https://github.com/HLANoVR/HLA-NoVR-Launcher/issues/48) is still unknown. With the [launcher fix](https://github.com/HLANoVR/HLA-NoVR-Launcher/pull/80), Play became available again after simulated download failures. Please report whether the version check or download failed. |

## Wrist pockets and loading after death

Aim at the battery post or health charger and press the drop key (default **X**). If neither pocket holds the required item, both stay unchanged. Aim at clear space to drop an item normally.

On death, NoVR releases both attack inputs before assigning the load commands. In the Linux test with the SMG, the ammo count stayed unchanged after F9 until the next click.

## Combine Suppressor

The Suppressor can fire again in the processing plant. The weapon manifest now includes the heavy machine gun and retains the fork’s HUD icons. In an isolated Linux test on the original map, the player took repeated hits at close range. The test staged the encounter after the lift ride. It did not cover the full route or Windows.

## Maintenance

Maintain fixes in this fork. Review upstream issues and incoming changes, then selectively apply relevant commits after testing. Do not open new upstream pull requests. Keep wrapper-specific changes separate. Verify a fresh install, an upgrade, a map load and a copied save before a packaged release.

After staging changes under `game/`, run `python3 tests/mod_version.py --write` and stage `game/hlvr/scripts/vscripts/version.lua`. CI checks the package identifier against the Git index. Documentation-only changes do not trigger downloads.
