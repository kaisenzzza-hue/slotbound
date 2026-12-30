"""Build an offline game-only PCK with an installed Godot 4.8 and no native templates."""

import argparse
import hashlib
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
from zipfile import ZipFile, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parents[1]
PRESET = "Bellwood macOS"
LAUNCHER = "Play Bellwood Watch.command"
GAME = "Bellwood Watch.pck"


def runtime():
    """Resolve only local scene, script and asset paths reachable from the game."""
    scenes = {"title.tscn", "tutorial.tscn", "main.tscn", "long_watch.tscn", "endless.tscn"}
    todo = ["project.godot", *sorted(scenes)]
    files = set()
    while todo:
        entry = todo.pop()
        if entry in files:
            continue
        path = ROOT / entry
        if (not path.is_file() or not path.resolve().is_relative_to(ROOT)
                or path.relative_to(ROOT).parts[0] not in
                {"arena", "art", "audio", "ui", "game", "project.godot", *scenes}):
            raise ValueError("Unexpected dependency " + entry)
        files.add(entry)
        if path.suffix in {".gd", ".godot", ".tscn"}:
            todo.extend(re.findall(r'res://([a-zA-Z0-9_./-]+)', path.read_text()))
    return sorted(files)


def invoke(engine, work, *args):
    result = subprocess.run([engine, "--headless", "--path", str(work), *args],
                            cwd=work, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                            text=True, timeout=180)
    log = re.sub(r"\x1b\[[0-9;]*m", "", result.stdout)
    errors = [line for line in log.splitlines() if "ERROR:" in line or "WARNING:" in line]
    if result.returncode or errors:
        raise RuntimeError("\n".join(errors[:10]) + "\n" + log[-1400:])
    return log


def assemble(engine, folder, temp):
    project = temp / "source"
    files = runtime()
    for entry in files + ["export_presets.cfg"]:
        dst = project / entry
        dst.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(ROOT / entry, dst)
        for sidecar in [".uid", ".import"]:
            if (ROOT / (entry + sidecar)).is_file():
                shutil.copyfile(ROOT / (entry + sidecar), project / (entry + sidecar))
    invoke(engine, project, "--editor", "--quit")
    log = invoke(engine, project, "--export-pack", PRESET, str(folder / GAME))
    for name in files:
        if name != "project.godot" and "res://" + name not in log:
            raise RuntimeError("Export did not report " + name)
    if re.search(r"Storing File: res://(tests|tools|backups|builds|verification)/", log):
        raise RuntimeError("Unexpected development files")
    if "res://project.binary" not in log:
        raise RuntimeError("Missing project settings")
    # Start the exported pack from its own directory with no project sources.
    invoke(engine, folder, "--main-pack", str(folder / GAME), "--quit-after", "60")
    (folder / "CONTENTS.txt").write_text("\n".join(files) + "\n")
    shutil.copyfile(ROOT / "tools" / LAUNCHER, folder / LAUNCHER)
    (folder / LAUNCHER).chmod(0o755)
    (folder / "SHA256.txt").write_text(
        hashlib.sha256((folder / GAME).read_bytes()).hexdigest() + "  " + GAME + "\n")
    print(f"Checked {len(files)} source dependencies and 60-frame pack startup")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=ROOT / "builds")
    args = parser.parse_args()
    engine = os.environ.get("GODOT_BIN") or shutil.which("godot")
    if not engine:
        for base in [Path.home(), Path("/")]:
            app = base / "Applications/Godot.app/Contents/MacOS/Godot"
            if app.is_file():
                engine = str(app)
                break
    if not engine:
        parser.error("Set GODOT_BIN to the installed Godot 4.8 executable")
    engine = str(Path(engine).resolve())
    version = subprocess.check_output([engine, "--version"], text=True).strip()
    if not version.startswith("4.8."):
        parser.error("Expected Godot 4.8, found " + version)
    tag = re.search(r'config/version="([0-9a-z.-]+)"', (ROOT / "project.godot").read_text())[1]
    name = f"Bellwood-Watch-{tag}"
    dest = args.output.resolve()
    dest.mkdir(exist_ok=True, parents=True)
    archive = dest / (name + ".zip")
    if (dest / name).exists() or archive.exists():
        parser.error("Build already exists. Choose a fresh --output directory.")
    with tempfile.TemporaryDirectory(prefix="bellwood-build-") as temp:
        work = Path(temp)
        folder = work / name
        folder.mkdir()
        # Only child processes see the disposable home, including during pack startup.
        for k in ["HOME", "CFFIXED_USER_HOME", "XDG_DATA_HOME", "XDG_CACHE_HOME", "XDG_CONFIG_HOME"]:
            os.environ[k] = str(work / "home")
        (work / "home").mkdir()
        assemble(engine, folder, work)
        (folder / "START HERE.txt").write_text(
            f"Bellwood Watch   {tag}   /   Local playtest build\n\n"
            "Extract the whole folder. On macOS double-click Play Bellwood Watch.command.\n"
            "Keep the launcher beside Bellwood Watch.pck. Requires Godot 4.8.\n"
            "From a terminal with Godot on PATH, run godot --main-pack \"Bellwood Watch.pck\".\n"
            "This pack uses the same local saves as the Bellwood Watch project.\n"
            "Close any running copy first. Continue resumes a saved campaign.\n"
            "Play Tutorial is separate practice. Choosing Replace starts a new campaign.\n\n"
            "New Game > Endless starts a one-attempt watch with a boss every five waves.\n"
            "M opens the Endless map. G trains the party. S pulls in Classic only.\n"
            "Drag allies to reposition or combine. R fights and P pauses.\n"
            "Use Home or Pause to save and return to the title. Quit there.\n"
            "This is a game pack for the installed engine. No native app or engine included.\n"
            f"Built with Godot {version}.\n")
        with ZipFile(work / archive.name, "x", compression=ZIP_DEFLATED) as bundle:
            for file in sorted(folder.iterdir()):
                bundle.write(file, name + "/" + file.name)
        with ZipFile(work / archive.name) as bundle:
            if bundle.testzip() is not None:
                raise RuntimeError("Archive validation failed")
        shutil.copytree(folder, dest / name)
        shutil.copyfile(work / archive.name, archive)
    print(archive, hashlib.sha256(archive.read_bytes()).hexdigest())


if __name__ == "__main__":
    main()
