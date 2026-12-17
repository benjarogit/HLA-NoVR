"""Build the separate Linux adapter ZIP from a reviewed fork and trusted local wrapper."""
import argparse
import hashlib
from pathlib import Path
import subprocess
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[2]
# Upstream main plus the Train Yard, respirator, vial, tutorial, ladder and death-load fixes, before overlapping changes.
BASE = "7f9b05ab4a40126012104ed9d656c3ab3589776a"
# The wrapper owns these overlapping Lua edits. Re-review on any fork change.
OWNED = {
    "novr.lua": "79ebd1f4b04ff482bff505abe99675ec8177a35b",
    "useextra.lua": "47c94689f51173b00a8303653ba33b14bb38f494",
    "wristpockets.lua": "8e87eb2dab38b66754cbd6ce125527a63b491c0d",
}
LUA = "game/hlvr/scripts/vscripts/"


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT)


def build(wrapper, output):
    helper = wrapper.resolve() / "scripts/half-life-alyx-novr-subtitles.py"
    if not helper.is_file():
        raise ValueError("Expected a trusted wrapper checkout")
    files = git("ls-tree", "-r", "--name-only", "HEAD", "game").decode().splitlines()
    if git("status", "--porcelain", "--", "game"):
        raise ValueError("Commit or set aside game changes before packaging")
    with tempfile.TemporaryDirectory() as work:
        scripts = Path(work) / LUA
        scripts.mkdir(parents=True)
        for name in files:
            if not name.startswith(LUA):
                continue
            key = name[len(LUA):]
            target = scripts / key
            target.parent.mkdir(parents=True, exist_ok=True)
            data = (ROOT / name).read_bytes()
            if key in OWNED:
                if git("rev-parse", "HEAD:" + name).decode().strip() != OWNED[key]:
                    raise ValueError("Review overlapping changes in " + name)
                data = git("show", BASE + ":" + name)
            if key == "novr_config.lua":
                if data.count(b"DEFAULT_MENU=false") != 2 or not data.startswith(b"STEAM_DECK=true\nDEFAULT_MENU=false"):
                    raise ValueError("Review the default menu configuration")
                data = data.replace(b"DEFAULT_MENU=false", b"DEFAULT_MENU=true", 1)
            target.write_bytes(data)
        # A first reinstall normalizes a blank line in the v19 wrapper.
        for attempt in range(3):
            subprocess.run(["python3", helper, Path(work) / "game"], check=True)
            state = {p.name: p.read_bytes() for p in scripts.glob("*.lua")}
            if attempt == 2 and state != previous:
                raise ValueError("Repeated wrapper installation changed Lua")
            previous = state
        for key in ("trackScout", "watchDrainageWheels", "findSupplyInReach",
                    "clearHotelElevatorPicture", "interactWithHotelControlRoom",
                    "stationCardReader", "tryHotelHeartSocket"):
            if b"\n".join(state.values()).count(b"function " + key.encode() + b"(") != 1:
                raise ValueError("Missing or repeated wrapper implementation: " + key)
        if state["novr.lua"].count(b'"NoVRMineRoomGate"') != 1:
            raise ValueError("Missing or repeated Processing Plant gate callback")
        if state["novr.lua"].count(b"5628_2901_door_frame_mesh_handle") != 1:
            raise ValueError("Missing or repeated Distillery latch routing")
        # Apply reviewed deltas only. A merge conflict aborts the build.
        for name, old_blob in {
            "useextra.lua": "bf49ee948192da24cc4bf6f651a62f3a0a16b5d6",
            "wristpockets.lua": "d86a4a8f612eb92eb80069472ba588924b361326",
            "novr.lua": "0812ac4e7a6f14fc4c814cb306fb015c9b6ef2cd",
        }.items():
            target = scripts / name
            before = Path(work) / ("before-" + name)
            base = git("cat-file", "blob", old_blob)
            if name == "novr.lua" and b"function retireCablePart(" in target.read_bytes():
                # Treat identical cleanup as shared context. Preserve the wrapper
                # marker so reinstalling the helper cannot add another callback.
                hook = b"    changelevel_ev = ListenToGameEvent('change_level_activated', function(info)\n"
                end = b'        SendToConsole("r_drawvgui 0")'
                fork = (ROOT / LUA / name).read_bytes()
                cleanup = fork.split(hook, 1)[1].split(end, 1)[0]
                if (base.count(hook + end) != 1 or not cleanup or
                        target.read_bytes().count(cleanup) != 1):
                    raise ValueError("Review divergent Water Tower cleanup")
                base = base.replace(hook + end, hook + cleanup + end)
            managed = b'        if ANKER_DISABLED_CONSOLE ~= "1" then'
            optional = b'        if type(CONSOLE) == "string" and CONSOLE:find("%S") then'
            transfer = name == "novr.lua" and managed in target.read_bytes()
            if transfer:
                # Both versions now wrap these two lines. Use the reviewed
                # fork guard as common context even when adjacent binds changed.
                data = target.read_bytes()
                if data.count(managed) != 2 or optional in data:
                    raise ValueError("Review managed console binding changes")
                for line in (b'        SendToConsole("bind " .. CONSOLE .. " +toggleconsole")',
                             b'        SendToConsole("bind ".. CONSOLE          .." ".. keyBind)'):
                    guarded = optional + b"\n    " + line + b"\n        end"
                    if base.count(line) != 1 or (ROOT / LUA / name).read_bytes().count(guarded) != 1:
                        raise ValueError("Review console rebind context")
                    base = base.replace(line, guarded)
                target.write_bytes(data.replace(managed, optional))
            before.write_bytes(base)
            other = ROOT / LUA / name
            if name == "novr.lua":
                # Both trees already contain these fixes at different call sites.
                # Verify them before merging the remaining independent fork edits.
                fork = other.read_bytes()
                start = fork.index(b"        -- Use the map's own credits transition")
                stop = fork.index(b"        local map = GetMapName()", start)
                credits = fork[start:stop]
                pause = b'SendToConsole(DEFAULT_MENU and "bind PAUSE pause" or "bind PAUSE main_menu_exec")'
                data = target.read_bytes()
                if data.count(credits) != 1 or data.count(pause) != 2 or fork.count(pause) != 2:
                    raise ValueError("Review credits and Pause integration")
                other = Path(work) / "independent-novr.lua"
                other.write_bytes(fork.replace(credits, b"").replace(pause, b'SendToConsole("bind PAUSE main_menu_exec")'))
            combined = git("merge-file", "-p", str(target), str(before), str(other))
            if name == "novr.lua" and combined.count(b"function retireCablePart(") != 1:
                raise ValueError("Missing or repeated Water Tower cleanup")
            if transfer:
                if combined.count(optional) != 2:
                    raise ValueError("Missing or repeated optional console check")
                combined = combined.replace(optional, managed.removesuffix(b"then") + b"and " + optional.removeprefix(b"        if "))
            target.write_bytes(combined)
        for path in scripts.rglob("*.lua"):
            subprocess.run(["luac5.1", "-p", path], check=True)
        with tempfile.TemporaryDirectory(dir=output.parent) as stage:
            archive = Path(stage) / "adapter.zip"
            with zipfile.ZipFile(archive, "w", zipfile.ZIP_DEFLATED) as z:
                for name in files:
                    path = (Path(work) if name.startswith(LUA) else ROOT) / name
                    z.write(path, "HLA-NoVR-ankergames/" + name)
            output.hardlink_to(archive)
    print("Wrapper SHA256", hashlib.sha256(helper.read_bytes()).hexdigest())


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("wrapper", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    build(args.wrapper, args.output)
