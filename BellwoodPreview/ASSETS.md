# Bellwood Watch · UI-only art

The preview uses the eleven PNGs listed below. Export at 100% without trimming, spacing, smoothing or a background layer on sprite and icon sheets. The preview uses nearest-neighbor sampling. Godot ignores [source-art](source-art/), which holds the SVG drawings, editable LibreSprite sheets and labeled art guides.

| File | Source size | Format | Placement |
| --- | --- | --- | --- |
| camp.png | 320 × 180 | opaque RGB | Title background under the wordmark and links |
| crossing.png | 190 × 130 | opaque RGB | Central road scene, with the lower meadow clear for markers |
| stall.png | 190 × 130 | opaque RGB | Shop backdrop, with the counter starting at source row 72 |
| watch-imprints.png | 144 × 144 | RGBA transparency | 31 seals in a six by six grid of 24 × 24 cells |
| watch-traits.png | 192 × 96 | RGBA transparency | 31 shields in eight columns and four rows of 24 × 24 cells |
| watch-bestiary.png | 352 × 224 | RGBA transparency | 77 enemies in eleven columns and seven rows of 32 × 32 cells |
| fate-stones.png | 160 × 96 | RGBA transparency | 15 Fate Stones in five columns and three chapter rows of 32 × 32 cells |
| watch-cores.png | 192 × 144 | RGBA transparency | 48 formation cores in eight columns and six rows of 24 × 24 cells |
| watch-items.png | 144 × 112 | RGBA transparency | 63 supply icons in nine columns and seven rows of 16 × 16 cells |
| guide.png | 256 × 16 | RGBA transparency | Sixteen 16 × 16 cells for guide and report icons, including ten earlier designs |
| watch-215.png | 1376 × 160 | RGBA transparency | 215 outlined 32 × 32 cells in 43 columns and five rows |

## Woodland units

View the [first 155 forms](source-art/roster-155.png) and the [60 Mythic and Secret forms](source-art/mythic-secret.png), or edit [watch-215.ase](source-art/watch-215.ase) in LibreSprite. Set a 32 × 32 grid with origin (0, 0). The [sprite index](source-art/roster.csv) lists every name, branch, parent, successor, pixel rectangle, hit, interval, reach, basic DPS, skill, cooldown and effect. Keep the feet on row 29 of each cell and the ground anchor at (16, 30). The road draws its own shadows.

The [plain sheet](source-art/watch-215-plain.ase) keeps the unoutlined drawings. Both ASE files are single flattened frames. The outlined file is the export master. Save the master and export the entire 1376 × 160 canvas to [art/watch-215.png](art/watch-215.png). The plain sheet, SVG sources and illustrated guides are independent snapshots.

### Grade outlines

The two new sets use the same animal bases, stance and branch equipment. Mythic adds swept horns, jade armor and fire. Secret uses eye masks, pale spectral weapons and violet mantles. The Special column stays between Rainbow and Mythic in the file to preserve existing source rectangles. Its tab appears last.

Each main grade contains the classes Bow, Pike, Ward, Spark, Tide and Bell from left to right. Add 0, 32, 64, 96, 128 or 160 to the first X for that grade. Special has one column. The same grade applies to every rank within a column.

| Grade | First X | Columns, starting at 0 | Outline | Original artwork |
| --- | --- | --- | --- | --- |
| Normal | 0 | 0–5 | Silver #E3E1DF | [Woodland Watch](source-art/watch-units.svg) |
| Advanced | 192 | 6–11 | Green #66F49B | [Briar Patrol](source-art/grades/advanced.svg) |
| Rare | 384 | 12–17 | Blue #58BCFF | [Moonwatch](source-art/grades/rare.svg) |
| Legendary | 576 | 18–23 | Gold #FFB437 | [Brass Court](source-art/grades/legendary.svg) |
| Rainbow | 768 | 24–29 | Eight bands | [Aurora Company](source-art/grades/rainbow.svg) |
| Special | 960 | 30 | Pink #FF85CE | [Lantern moth](source-art/lantern-moth.svg) |
| Mythic | 992 | 31–36 | Crimson #FF5366 | [Crimson Guard](source-art/grades/mythic.svg) |
| Secret | 1184 | 37–42 | Violet #B885FF | [Veiled Watch](source-art/grades/secret.svg) |

Use a one-pixel outline around all opaque pixels, including corners and detached details. Keep one empty pixel on every edge of the plain drawing so the contour fits. Rainbow uses four-pixel bands from the top of every cell in this order — #FF6282, #FFAF43, #FFEC78, #72FA94, #4FEDEF, #739EFF, #BF88FF and #FF87DE. The [outline color map](source-art/grades/outline-215.svg) uses exactly the same dimensions as the atlas.

### Row order shown with Normal forms

| Row | Y | Bow · fox | Pike · hare | Ward · badger | Spark · cat | Tide · frog | Bell · owl |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Base | 0 | Bow | Pike | Ward | Spark | Tide | Bell |
| Rank 2 A | 32 | Volley | Intercept | Fracture | Burst | Frost | Cadence |
| Rank 3 A | 64 | Briarshot | Snare | Shatter | Bloom | Winter | March |
| Rank 2 B | 96 | Focus | Pursuit | Tremor | Cinder | Ripple | Signal |
| Rank 3 B | 128 | Farshot | Sprint | Quake | Wildfire | Flood | Beacon |

The earlier [30-form sheet](source-art/watch-units.ase) and [its PNG](art/watch-units.png) remain available for reference. The [155-form master](source-art/watch-roster.ase) and [its export](art/watch-roster.png) also remain intact. The preview reads the 43-column atlas.

The reference frames informed head size, the short stance and the use of equipment to distinguish units. The fox keeps the orange coat, pale muzzle and green clothing of the supplied archer. Each class has a distinct outline. Look for the brush tail, long ears, square hammer, bent hat, water staff and round face. The two promotion routes change equipment as well as color.

See the [updated roster](ROSTER.md) for branch names and the [stat book](UNIT_STATS.md) for skill details. To see the previous numbered markers, choose **Settings → Unit Display → IDs**.

## Trait badges

[Illustrated guide](source-art/trait-guide.png) · [LibreSprite master](source-art/watch-traits.ase) · [Coordinates](source-art/traits.csv) · [Effects](TRAITS.md)

Open the single-frame ASE on a **24 × 24** grid at (0, 0). Read left to right across eight columns. The silver Common shields start at (0, 0), blue Rare shields at (96, 24) and gold Legend shields at (72, 72). Many Crafts is the last drawing at (144, 72). Keep the cell at (168, 72) completely transparent.

The rarity rim and dark contour belong to the artwork. Leave at least one clear pixel on each edge. Export the full **192 × 96 RGBA** frame at 100% to [watch-traits.png](art/watch-traits.png). The preview draws the star and selection separately. The [original SVG](source-art/watch-traits-plain.svg) and illustrated guide are independent snapshots.

## Imprint seals

[Illustrated guide](source-art/imprint-guide.png) · [LibreSprite master](source-art/watch-imprints.ase) · [Coordinates](source-art/imprints.csv) · [Level guide](IMPRINTS.md)

Use a **24 × 24** grid at (0, 0). The first five rows run from Normal to Rainbow. Read Bow, Pike, Ward, Spark, Tide and Bell from left to right. Special Moth occupies (0, 120). Leave the last five cells transparent. The rarity rim is part of the art. Keep the outer margin clear for the outline. The preview adds the selection border, star and level text separately.

Export the full single-frame canvas as [watch-imprints.png](art/watch-imprints.png). The [original drawing](source-art/watch-imprints-plain.svg) and labeled guide are snapshots.

## Enemy characters

[Illustrated guide](source-art/bestiary-guide.png) · [Boss lineup](source-art/boss-guide.png) · [LibreSprite master](source-art/watch-bestiary.ase) · [Coordinates](source-art/enemies.csv) · [Bestiary](BESTIARY.md)

Use a **32 × 32** grid at (0, 0). Read eleven cells per row, left to right. E1–E11 occupy the first row. E12 starts at (0, 32) and E77 starts at (320, 192). All cells are in use. The CSV lists each top-left corner. The UI groups bosses separately, so use the E number to find a cell. Keep at least one pixel of transparent padding inside each edge and draw ground shadows separately in the preview.

Edit the outlined pixels in the single-frame LibreSprite file. Export the entire **352 × 224 RGBA** canvas at 100% as [watch-bestiary.png](art/watch-bestiary.png). Each character has one pose. The [unoutlined drawing](source-art/watch-bestiary-plain.svg) and guides are independent snapshots.

The earlier [11-enemy master](source-art/watch-enemies.ase), [PNG](art/watch-enemies.png), [drawing](source-art/watch-enemies-plain.svg) and [guide](source-art/enemy-guide.png) remain intact. Their four-column layout applies only to those files.

## Fate Stones

[Illustrated guide](source-art/fate-guide.png) · [LibreSprite master](source-art/fate-stones.ase) · [Stone index](source-art/fate-stones.csv) · [Objectives and rewards](FATE_STONES.md)

Set a **32 × 32** grid at (0, 0) on the single-frame ASE. Each row holds five stones, one per choice. First Watch starts at y = 0, River Bend at 32 and Last Light at 64. The left edges are 0, 32, 64, 96 and 128. Use the CSV coordinates when editing. The first six records retain their original order, so their IDs differ from their positions on the sheet.

Edit the outlined pixels in LibreSprite. Keep the transparent margins and export the full canvas at 100% as [fate-stones.png](art/fate-stones.png). The preview draws grade letters, colored text and the selection star. The [plain SVG](source-art/fate-stones-plain.svg) holds the shapes before outlining. The SVG and illustrated guide are independent snapshots. The earlier generic stone remains in guide.png.

## Formation cores

[Illustrated guide](source-art/core-guide.png) · [Editable LibreSprite master](source-art/watch-cores.ase) · [Core index](source-art/cores.csv) · [Formation rules](CORES.md)

Open the single-frame ASE on a **24 × 24** grid at (0, 0). The first icon starts at (0, 0) and the last at (168, 120). Read eight cells per row. The [plain drawing](source-art/watch-cores-plain.svg) leaves a one-pixel margin on every side for the dark outline. Edit the finished pixels in the ASE and export the entire canvas as [watch-cores.png](art/watch-cores.png). Keep transparency, nearest-neighbor scaling and the original 192 × 144 dimensions. The SVG and illustrated guide are independent snapshots.

Road uses a green shield, Bell a brass medallion and Team a violet diamond. A silver, green, blue or amber jewel below the symbol indicates Common, Uncommon, Rare or Legendary. The browser adds a matching strip, a written rarity and a star for an occupied socket. The 24-pixel core cells have their own drawing routine, separate from the 16-pixel item grid.

## Item artwork

[View all 63 icons](source-art/item-guide.png) · [Open the LibreSprite master](source-art/watch-items.ase) · [Item index](source-art/items.csv) · [Effects](ITEMS.md)

Use a 16 × 16 grid at origin (0, 0). Number cells from 1 to 63, left to right, then top to bottom. ID 01 starts at (0, 0) and ID 63 at (128, 96). The CSV lists every top-left corner. Draw within the cell, leaving room for a one-pixel dark outline. The silver, green, blue and amber rarity strips are drawn by the UI. Keep the background transparent.

The [plain SVG](source-art/watch-items-plain.svg) contains the original shapes before outlining. The single-frame ASE contains the finished pixels. Edit it in LibreSprite and export the whole 144 × 112 canvas at 100% as [watch-items.png](art/watch-items.png), with no padding or trimming. The [illustrated guide](source-art/item-guide.png) and SVG are separate snapshots. The old [trinkets.png](art/trinkets.png) and guide artwork remain available for comparison.

## Replacing a guide icon in LibreSprite

Open [guide.ase](source-art/guide.ase). Use a 16 × 16 grid with origin (0, 0). Keep the whole 256 × 16 canvas as one frame. Edit a cell, save the editable file, then export the complete strip as [guide.png](art/guide.png). The [SVG](source-art/guide.svg) is the original illustration and does not follow edits made to the ASE file.

| Use | Cell numbers | Left edges in pixels | Icons from left to right |
| --- | --- | --- | --- |
| Earlier Workshop | 0–4 | 0, 16, 32, 48, 64 | Split Shaft, Stone File, River Glass, Short Fuse, Signal Flag |
| Earlier Archive | 5–9 | 80, 96, 112, 128, 144 | Brass Compass, Gate Key, Ash Seal, Stillwater Ink, Dawn Lens |
| Navigation and reports | 10–15 | 160, 176, 192, 208, 224, 240 | Map, core, Fate Stone, trophy, laurel, gate |

The UI draws the lettering, frames, promotion emblems and optional numbered markers. The shop uses a stock sign.
