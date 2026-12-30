# Moonrise · LibreSprite art

Open the layered files below in LibreSprite. Keep the originals in this folder. Godot imports the **PNG** files one folder above. The hidden `.gdignore` keeps editor sources out of the game.

| Source | Native pixels | Export |
| --- | --- | --- |
| [moonrise.ase](moonrise.ase) | 640 × 360 | Opaque landscape. The first layer fills the canvas. |
| [bellwood.ase](bellwood.ase) | 332 × 144 | Transparent lettering and bell. Drawn at (0, 5). |
| [menu.ase](menu.ase) | 168 × 144 | Transparent label strip. Six 168 × 24 rows in order from New Game through Continue, Tutorial, Field Guide, Settings and Quit. |
| [fenn.ase](fenn.ase) | 106 × 84 per frame | Transparent 424 × 336 sheet. Godot draws the fox at twice the size, starting at (418, 136). |
| [ribbon.ase](ribbon.ase) | 216 × 32 per frame | Transparent 864 × 128 selection sheet. |

For the landscape, lettering and menu strip, export the visible layers as one RGBA PNG. For Fenn and the ribbon, export **all 16 frames** in four rows of four, left to right with zero padding. Disable trimming and packing. Each frame lasts 125 ms. Keep each pivot fixed and leave room around the scarf and tail.

Use the same base filenames. Reopen the project to reimport the PNGs. An equivalent command-line export from this folder on this Mac is shown below. It replaces the runtime PNGs with your edits.

```sh
libre=/Applications/libresprite.app/Contents/MacOS/libresprite
for name in moonrise bellwood menu; do
    "$libre" -b "$name.ase" --save-as "../$name.png"
done
"$libre" -b fenn.ase --sheet-type rows --sheet-width 424 --sheet-height 336 --sheet ../fenn.png
"$libre" -b ribbon.ase --sheet-type rows --sheet-width 864 --sheet-height 128 --sheet ../ribbon.png
```

[Moonrise](../../../arena/moonrise.gd) adds water reflections, window lights, a meteor, leaves, glints and fireflies. Its 24 Hz clock advances the fox and ribbon every third tick. The 12-second loop never modifies a save or uses campaign randomness. [Title](../../../arena/title.gd) owns navigation and hit areas. Check both [fresh](../../../verification/moonrise/moonrise.png) and [returning](../../../verification/moonrise/moonrise_return.png) layouts after changing labels.
