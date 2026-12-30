# Bellwood Watch · UI preview

This is a screen study. All data is illustrative. The current design proposal is in the workspace's Bellwood-Watch.md. This preview does not play waves, sell or equip items, process upgrades or save progress.

| Key | View | Preview interactions |
| --- | --- | --- |
| 1 or Esc | Title | Select Battlefield, Shop or Unit. Each bottom icon opens a sample item. |
| 2 | Road | Select blue U1 on the field or the first roster row to inspect the Bow example. |
| 3 | Shop | Choose from five sample cards to change the description. |
| 4 | Unit | View a rank 3 Bow, two items and an empty slot. The header and back link return to Road. |

Right tabs switch screens. Occupied item slots, pouch icons and bottom-row icons open the relevant shop description. Tab or arrows move focus. Enter and Space activate a focused link.

## Layout

- project.godot selects preview.tscn. The scene is a single Control. ui/preview.gd draws the four views and handles navigation. ui/pixel_canvas.gd provides pixel lettering, frames and texture drawing.
- Canvas 640 × 360. Initial window 1280 × 720. The central scene starts at (218, 32) and occupies 380 × 260. See [ASSETS.md](ASSETS.md).
- Blue U tokens identify roster positions. Red E tokens indicate sample enemies. The title and supply post use scenery alone. The HUD and illustrated inventory are independent samples, not a saved run. Core and Fate Stone screens are design proposals only.

## Later review checklist

Confirm all four links reach the intended screen. Check that item cards update only the description. Verify the shop retains the party and frame. Inspect the selected unit and return to the road. The project has only been checked statically for this revision.
