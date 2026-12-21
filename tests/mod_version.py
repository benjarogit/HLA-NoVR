"""Check the launcher's update marker against tracked game content.

Stage game changes before running with --write. The launcher compares version.lua
as text, so a change to the package comment also triggers an update.
"""
import argparse
import hashlib
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[1]
MARKER = "game/hlvr/scripts/vscripts/version.lua"
PREFIX = "-- Package content: "


def package_id():
    # Use index blob IDs so checkout line endings do not affect the result.
    entries = subprocess.check_output(
        ["git", "ls-files", "--stage", "-z", "--", "game", ":(exclude)" + MARKER],
        cwd=ROOT,
    )
    if not entries or any(b" 0\t" not in entry for entry in entries.split(b"\0") if entry):
        raise SystemExit("Missing or unresolved game files")
    return hashlib.sha256(entries).hexdigest()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true")
    args = parser.parse_args()
    subprocess.run(
        ["git", "diff", "--exit-code", "--stat", "--", "game", ":(exclude)" + MARKER],
        cwd=ROOT, check=True,
    )
    path = ROOT / MARKER
    source = path.read_text(encoding="utf-8")
    if "NoVR Community:" not in source:
        raise SystemExit("Launcher does not recognize this community version")
    body = "".join(line for line in source.splitlines(True) if not line.startswith(PREFIX))
    expected = PREFIX + package_id() + "\n" + body
    if source != expected:
        if not args.write:
            raise SystemExit("Stale mod marker. Stage game changes and run python3 tests/mod_version.py --write")
        path.write_text(expected, encoding="utf-8")
    print("Mod package marker matches staged content")


if __name__ == "__main__":
    main()
