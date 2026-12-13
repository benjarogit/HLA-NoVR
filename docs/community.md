# Half-Life Alyx NoVR community builds

[Deutsch](community.de.md)

This independent fork is in development. No community release has been approved. Keep existing installations and saves separate from test installations.

| Installation | Start path |
| --- | --- |
| Steam on Windows or Linux | [Community launcher](https://github.com/benjarogit/HLA-NoVR-Launcher/tree/codex/develop) with a matching [helper](https://github.com/benjarogit/HLA-NoVR-Launcher-Helper/tree/codex/develop) |
| Steam Deck | Use the default menu. The launcher maps the steam_deck selection to main with the default menu enabled. |
| AnkerGames Linux | Use the dedicated adapter below and the existing AnkerGames starter. |

## Steam development setup

1. Build the helper with CMake and the launcher with Godot 4.4.1. Put HLA-NoVR-Launcher-Helper-Linux or HLA-NoVR-Launcher-Helper.exe alongside the launcher. Without it the default menu is used.
2. Select the launcher language. Choose the Steam game directory if detection fails. Use codex/develop for testing. The main branch still contains the original build.
3. Choose Play. Keep a separate copy of the game configuration for tests. The installer skips existing bindings and ignores files outside the mod paths.

The launcher looks for a matching launcher binary and SHA-256 digest in the fork's latest release. Mod downloads use the selected branch. A change to version.lua triggers reinstallation. End-to-end updates require a published release.

## AnkerGames Linux development setup

1. Use a full Git checkout of codex/develop, Lua 5.1 and a trusted [wrapper](https://github.com/benjarogit/ankergames-linux-wrapperfix.ofme) checkout containing the v19 Hotel changes. The build runs the local wrapper helper. The released v18 helper lacks those changes.
2. Run `python3 integrations/ankergames/build.py /path/to/wrapper /tmp/novr-adapter.zip` from the mod checkout. Use a new output filename.
3. In an isolated test installation, run `HLA_STARTER_MODE=install HLA_STARTER_ZIP=/tmp/novr-adapter.zip sh /path/to/wrapper/scripts/half-life-alyx-starter.sh /bin/false "/path/to/test/game/bin/win64/hlvr.exe"`. The runner placeholder is only for installation.
4. Choose **Start without VR** in the configured AnkerGames starter. The regular online install option still fetches the original Steam Deck branch.

The adapter rebuilds three overlapping Lua files from the pinned upstream baseline using the wrapper's implementations. It checks the reviewed fork revisions, the resulting interaction functions, repeat installation and Lua syntax. Other mod files come from the fork. The core mod has no AnkerGames runtime dependency.

## Use only the engine console shortcut

If you already open the console with the engine shortcut, set `CONSOLE = ""` in `game/hlvr/scripts/vscripts/bindings.lua` before starting NoVR. The default is `"C"`. An empty value stops NoVR from assigning an extra console key.

Existing saved bindings stay in place. If `bind C` in the console still reports `+toggleconsole` and you want to remove it, run `unbind C` and then `writekeybindings`. Check the current assignment first to avoid removing another action.

## Maintenance

Keep main stable. Fast-forward codex/upstream from HLANoVR/main and merge into codex/develop for testing. Start individual upstream fixes from the clean baseline. Keep wrapper configuration, distribution settings and packaging out of upstream PRs. Verify fresh install, upgrade, map load and a copied save before promotion.
