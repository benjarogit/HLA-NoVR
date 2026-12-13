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
    "novr.lua": "0c8242e9d50db394f7957030bff6ad21fd508d44",
    "useextra.lua": "05ebf60a50d0eb0c886f014b8b630ca459a2211c",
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
            "wristpockets.lua": "d86a4a8f612eb92eb80069472ba588924b361326",
            "novr.lua": "0812ac4e7a6f14fc4c814cb306fb015c9b6ef2cd",
        }.items():
            target = scripts / name
            before = Path(work) / ("before-" + name)
            before.write_bytes(git("cat-file", "blob", old_blob))
            combined = git("merge-file", "-p", str(target), str(before), str(ROOT / LUA / name))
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
