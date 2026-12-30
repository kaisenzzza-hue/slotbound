# Bellwood Watch 0.15.0-endless

This local macOS playtest build uses the installed Godot 4.8. Close other copies of the game. Open [Play Bellwood Watch.command](builds/Bellwood-Watch-0.15.0-endless/Play%20Bellwood%20Watch.command) beside its pack, or extract the [complete ZIP](builds/Bellwood-Watch-0.15.0-endless.zip). Choose **New Game → Endless**. Read the [mode guide](ENDLESS.md) for the party, boss schedule and personal bests.

The source and pack share the same player profile. Back up the entire profile before moving between versions. The new `bellwood-endless-v1.bin` and its `.prev` contain the active attempt and all three records. The Classic and Long Watch filenames are unchanged.

The [build manifest](builds/Bellwood-Watch-0.15.0-endless/CONTENTS.txt) lists 118 runtime dependencies. The [pack checksum](builds/Bellwood-Watch-0.15.0-endless/SHA256.txt) and ZIP integrity checks passed. An [isolated window test](tests/acceptance.md#endless-watch) launched the extracted pack and resumed on wave 2. The [packaging tool](tools/package_release.py) now includes the Endless scene. Use a fresh output directory for a rebuild.

The following release notes describe the archived Phase 12 version.

# Bellwood Watch 0.12.0-rc1

**Local playtest build for macOS with Godot 4.8 installed.** The [ZIP](builds/Bellwood-Watch-0.12.0-rc1.zip) contains the game pack, a launcher, a quick start, a resource manifest and the pack checksum. It runs offline and uses the existing Bellwood Watch profile.

## Play

1. Close any other running copy of Bellwood Watch. Two instances can write to the same save files.
2. Extract the ZIP and open **Play Bellwood Watch.command** in the extracted folder. The [local launcher](builds/Bellwood-Watch-0.12.0-rc1/Play%20Bellwood%20Watch.command) is also available beside the built pack. Keep it beside **Bellwood Watch.pck**.
3. Check for **V0.12.0-RC1** at the lower left of the [title screen](verification/phase12/packed_title.png). Choose **Continue** for an existing campaign. **Play Tutorial** keeps practice separate. **New Game** asks for confirmation before replacing a readable slot.
4. Use **Home → Save and Title** or **Pause → Save and Title**, then click **Quit**. See the [player guide](README.md#start-here) for controls.

The launcher checks `GODOT_BIN`, then the Godot app under your home Applications folder and the system Applications folder. You can also run the pack from its directory with an installed Godot 4.8 executable.

```sh
"$HOME/Applications/Godot.app/Contents/MacOS/Godot" --main-pack "Bellwood Watch.pck"
```

## Saves and recovery

The project name and v1 file formats are unchanged. On this Mac, Godot uses `~/Library/Application Support/Godot/app_userdata/Bellwood Watch/`. For an independent save backup, close the game and copy that entire directory before moving between versions. The [project archive](backups/before-phase12.tar.gz) intentionally excludes the player profile.

- Repeated saves of the same state preserve an existing valid recovery point. The game continues to validate a temporary write before replacing a checkpoint.
- Both modes reject duplicate shop offers, negative marks and invalid deployment coordinates. Classic also validates supplies and checks stored winning lines against the actual grid before drawing. A valid prior generation can recover a damaged primary.
- If a primary checkpoint uses a newer format or newer combat rules, its [slot is protected](verification/phase12/protected.png). Use the version that created it. Direct campaign entry returns to the title. If both generations are unreadable, retain both files for recovery.
- No recruitment, reward, combat, upgrade or progression formulas changed. The pixel font now uses a small in-memory texture for each screen. [Test results](tests/acceptance.md) cover saved progress and draw timing.

## Build from source

From the BellwoodGame directory, use the existing Python 3 and Godot 4.8 installations. Choose an empty output location for a new build. The script refuses to replace an existing versioned package.

```sh
python3 tools/package_release.py --output /private/tmp/Bellwood-local-build
```

The [builder](tools/package_release.py) follows local references from the four scenes and project settings, copies reachable files with their import metadata to a temporary project, imports there and runs the [macOS preset](export_presets.cfg) in pack-only mode. It checks the export log, starts the pack for 60 frames under a disposable home, verifies the ZIP and prints its SHA-256. The manifest describes source dependencies. Godot converts resources inside the pack.

Verify a copy of this ZIP from its parent directory with `shasum -a 256 Bellwood-Watch-0.12.0-rc1.zip`. Compare with `2a4f621e683b045744f33b859a4f2bbee7b11dbbdc3927f676bbf3201a8e8096`. Within the extracted folder run `shasum -a 256 -c SHA256.txt` to verify the PCK.

## Distribution status

This candidate requires an existing Godot installation. The local export template directory was empty. No standalone app, signing, notarization, store upload or publication was performed. The identifier in the macOS preset is provisional. For a public native build, confirm the publisher identifier and asset notices, use matching native templates, sign and notarize the app, then test on a clean machine. No credentials belong in the project.

[Verification report](tests/acceptance.md) · [Run log](verification/phase12/results.txt) · [Interface guide](UI.md)
