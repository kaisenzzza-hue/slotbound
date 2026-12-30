# The six battlefields

![Six original Bellwood landscapes and their Long Watch wave ranges](verification/region_atlas.png)

## Choose a battlefield

In **Classic**, press **F** in preparation and click a [landscape tab](verification/region_scout.png). Browse the enemies or arrival times. Choose **Use [region] waves** to bring that landscape and its enemies into the current wave. **Back** cancels a preview. **Z** undoes a committed change before fighting. All six regions are available from the start.

In **Long Watch**, press **M** and choose a [map row](verification/region_map.png) by mouse or with **Tab** and **Enter**. Scout shows that region's enemies for the equivalent local wave. **Back** or **Esc** returns to the map. Opening Scout directly with **F** returns you to the field instead. The campaign follows a fixed route. A [region clear](verification/region_crossing.png) shows where you travel next.

| Long Watch waves | Classic field | Landmarks | Animated detail |
| --- | --- | --- | --- |
| 1–10 | [Bellwood Watch](verification/region_0.png) | Orchard, sun and bell tower | Pollen |
| 11–20 | [Chime Grotto](verification/region_1.png) | Hanging chimes and crystal clusters | Water drops |
| 21–30 | [Saffron Dunes](verification/region_2.png) | Palms, ochre towers and windblown sand | Sand streaks |
| 31–40 | [Mirror Fen](verification/region_3.png) | Willows, moonlit water and reeds | Fireflies |
| 41–50 | [Copper Kiln](verification/region_4.png) | Furnaces, chimneys and hot grates | Rising embers |
| 51–60 | [Aurora Veil](verification/region_5.png) | Snowy pines and an eclipse | Snowfall |

The artwork adds no obstacles or terrain penalties. Place units anywhere in the same deployment area. [Enemy powers](ENEMIES.md) still follow their own rules. A reflected moon or a patch of water does not mark a movement boundary.

**V** switches off ambient motion together with the [character effects](MOTION.md). Time freezes when combat pauses or a panel opens. The artwork follows the saved region automatically. Earlier saves without a region show the Watch forest and retain their original encounter behavior.

## Replacing artwork

Open the PNG of your choice in LibreSprite. Each [landscape](arena/landscape.gd) is **190 × 130 pixels**, opaque RGB, with nearest-neighbor display at **380 × 260**. Use the filenames below. Keep the middle quiet for combat. The map preview uses the full width and rows 4–59 inclusive. The top of the screen also carries the wave ribbon and core controls.

[watch.png](art/regions/watch.png) · [grotto.png](art/regions/grotto.png) · [dunes.png](art/regions/dunes.png) · [fen.png](art/regions/fen.png) · [kiln.png](art/regions/kiln.png) · [veil.png](art/regions/veil.png)

The game loads finished textures. The [painting source](tools/paint_regions.gd) uses a local random generator with fixed seeds for small details. To regenerate the supplied files, run Godot with `--headless --path . --script res://tools/bake_regions.gd` in a disposable project copy configured with a custom user directory starting with `Bellwood-QA-`. It writes six PNGs to that QA profile and prints its path. Copy only the replacements you want. The [source comparison](tests/regions_test.gd) intentionally reports differences if you hand-edit a PNG without updating its matching source.
