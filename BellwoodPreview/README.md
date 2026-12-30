# Bellwood Watch · UI preview

This screen study uses the [215-form roster](ROSTER.md) and the [Bellwood Watch 0.2 proposal](../Bellwood-Watch.md). The roster updates the unit counts and combat values for this preview. All data is illustrative. This preview does not play waves, sell or equip items, process upgrades or save progress.

## Unit art

See [Mythic and Secret](source-art/mythic-secret.png), browse the [first 155 forms](source-art/roster-155.png) or edit [the atlas](source-art/watch-215.ase) in LibreSprite. Read each column from the base to the first branch and its mastery, then the second branch and its mastery. See [ASSETS.md](ASSETS.md) for cell coordinates and export instructions.

Press **8 → Unit Collection**. Choose a grade, a class and one of the five form cards. The details below show hit, interval, reach, basic DPS, skill and timing. Special shows the lantern moth family. Upgrade Tree and Compare Branches follow the chosen path. A mastery card opens its rank 3 comparison. Press **5** from a base view to open a separate comparison and use the Grade arrows. The road and practice formation keep their own party, including U1 as Briarshot and U7 as the base Bow.

**Settings → Unit Display** switches between the new artwork and the original numbered markers. The artwork is on by default. The choice lasts for this preview session.

The [stats and skills guide](UNIT_STATS.md) covers all 215 forms. The [CSV](source-art/roster.csv) includes the same profiles and sprite rectangles. Each column is one family. Mythic and Secret add 30 forms each. Grade stays fixed on promotion.

## Items

[Browse 63 icons](source-art/item-guide.png) · [Stats and effects](ITEMS.md) · [Level data](source-art/items.csv) · [Editable artwork](source-art/watch-items.ase)

Open **8 → Item Collection**. Select Field, Workshop, Archive, a rarity or Training. Choose an icon and a sample level to compare values. **View in Shop** opens the matching offer and level. The guide and counter share [one item catalogue](ui/item_catalog.gd). The three equipment spaces, eight pouch spaces and 215 unit forms are unchanged.

## Formation cores

[Browse 48 icons](source-art/core-guide.png) · [Rules and stats](CORES.md) · [Core data](source-art/cores.csv) · [Editable artwork](source-art/watch-cores.ase)

Open **8 → Formation Cores**. Choose a socket and filter by family or rarity. Select a core to compare its rule with the nine-post map. **Preview in Slot** changes the practice pairing. **Prepare Formation** shows which posts qualify. Mint highlights indicate placement only. Enemy, damage and timing conditions are sample descriptions.

## Fate Stones

[Browse 15 icons](source-art/fate-guide.png) · [Objectives and effects](FATE_STONES.md) · [Stats and coordinates](source-art/fate-stones.csv) · [Editable artwork](source-art/fate-stones.ase)

Open **8 → Fate Stones** or **9 → Fate Stones**. Pick a chapter, then select an icon to compare it with the starred stone. **Choose** replaces the tracked stone for that chapter. **Skip** clears it. Battle Preparation links back to this screen. The wave 6 recap always uses River Bend, even when you are planning a different chapter. Progress is sample data from [the stone catalogue](ui/fate_stones.gd).

## Imprints

[Browse all 31 seals](source-art/imprint-guide.png) · [Stats and effects](IMPRINTS.md) · [Level data](source-art/imprints.csv) · [Editable artwork](source-art/watch-imprints.ase)

Open **8 → Imprints**. Pick a seal and a level from I through V. **Preview on U1** sets the Bow's sample slot. Close the guide and press **4** to see the selection. The imprint above Item Slots opens the same comparison. **Clear U1** removes the sample. In Unit Collection, the Imprint link opens the current family's seal.

## Traits

[Browse 31 badges](source-art/trait-guide.png) · [Rules and effects](TRAITS.md) · [Values and coordinates](source-art/traits.csv) · [Editable artwork](source-art/watch-traits.ase)

Open **8 → Traits** or **Unit Collection → Traits**. Filter by Common, Rare or Legend. Choose a badge, compare its values and select a compatible slot. **Preview on U1** updates one of three shields. Close the guide and press **4** to inspect any shield. **Reset U1** on the Traits page restores the three examples. The imprint and item slots stay separate. **Compare Branches** shows an independent sample trait for the highlighted promotion.

## Bestiary

[Browse 77 enemies](source-art/bestiary-guide.png) · [Compare 18 bosses](source-art/boss-guide.png) · [Skills and counters](BESTIARY.md) · [Encounter data](source-art/enemies.csv) · [Editable artwork](source-art/watch-bestiary.ase)

Open **8 → Bestiary**. Choose a region or **Bosses**, then select a portrait. Gold borders indicate bosses. Each entry shows the skill, effect, counter, HP, speed, armor, escape cost and wave markers. E1–E11 keep the original campaign schedule. E12–E14 are reserves. The other five regions are design studies with sample waves.

Select a foe on the road or choose **9 → Inspect Boss** to jump to its Watch entry. These shortcuts and the wave 6 scene still use the original campaign. Road Class Labels adds threat labels as well as ally classes. Unit Display switches allies and enemies together.

## Navigation

For a quick tour, choose **Plan a Run** → **Fate Stones** → **Choose Cores** → **Prepare Formation**. Select a unit, choose a destination, then open **Review Formation**. **Open Road Preview** takes you to the fixed wave 6 study. You can also use **Field Guide** to browse individual studies in any order.

| Key | View | Preview interactions |
| --- | --- | --- |
| 1 | Title | Select Battlefield, Shop, Unit, Settings, Tutorial, Plan a Run or Field Guide. Each bottom icon opens a sample item. |
| 2 | Road | Inspect the highlighted fox or first roster row. Select any enemy to open its bestiary page. |
| 3 | Shop | Browse five offers at a time with Prev and Next. All 63 Items opens the collection at the selected offer. |
| 4 | Unit | Inspect the rank 3 Bow, one imprint, three traits and three item slots. Try Merge Preview or Compare Branches. |
| 5 | Rank | Change grades with the two header arrows. Pick a class and either promotion card, then compare masteries. |
| 6 | Recap | Inspect a sample wave 6 clear and wave 7 forecast. Open Stats or Core Slot 2, or go to Shop or Road Preview. |
| 7 or P | Pause | Resume the previous view, open Settings, or return to the title. Press 7 or P again to resume. |
| 8 | Field Guide | Browse preparation, collections and reports. The Guide button also appears beside the item strip. |
| 9 | Plan a Run | Go directly to the chapter and difficulty choices. |

The right rail on Road, Shop and Unit includes Rank and Recap. Pause is above the rail. Occupied item slots, pouch icons and bottom-row icons open the relevant shop description.

**Keyboard** — Tab or arrows move focus. Shift+Tab goes backward. Enter or Space activates the focused link. Esc closes the current panel, returns from Settings to its caller, or goes home from a base view. Background links and page shortcuts are unavailable while a panel is open.

**Inside the guide**, Back or Esc retraces the current route. Guide returns to its index. Close returns to the screen that opened the guide. When a guide page opens a promotion or recap, Back returns to that page.

## Field Guide

The guide has an index and 18 studies. Planning choices live in memory for the current session. The road, shop, merge, recap and end reports are independent examples.

| Study | What to inspect |
| --- | --- |
| Stage and Difficulty | First Watch covers waves 1–4, River Bend 5–8 and Last Light 9–12. These are sample chapter names on the same forest road. Guided adds a tip in preparation. The difficulty labels do not change combat. |
| Fate Stones | Compare five objectives per chapter by rarity, deadline, progress and reward. Track one or skip. |
| Formation Cores | Inspect 48 rules across Road, Bell and Team, then preview a selection in either socket. Each slot must use a different family. This example always shows two slots as they appear after wave 6. |
| Battle Preparation | Move or swap units between nine posts and three bench spaces. Hover or select a core label to mark eligible posts with mint stars. Bell examples assume a middle-column ring. U1 is rank 3 and the others are rank 1. |
| Review Formation | Review the filled post count and any unstaffed roads. The warning allows you to continue. The practice formation stays in the guide. |
| Merge Units | Pick a grade and class for a matching pair, swap which post survives, then compare both branches. The grade and destination carry into promotion. |
| Unit Collection and Upgrade Tree | Explore the six main classes across seven grades, plus Special. Trace either branch to its mastery and preview the selected path in promotion. |
| Item Collection | Browse 21 items per shelf or filter by rarity or training. Compare levels and return to the highlighted shop card. |
| Imprints | Compare 31 passive effects across five levels and preview one on U1. |
| Traits | Compare 22 traits with five values and nine fixed effects. Try one recruitment trait and two promotion traits on U1. |
| Bestiary | Browse 59 ordinary threats and 18 bosses across six regions. Highlighted waves include possible reinforcements. |
| Achievements and Leaderboard | Inspect six sample badges and five fictional records. Switch between fastest clear and most hearts left. Everything is offline. |
| Battle Statistics | Compare damage and defeats across five units in the wave 6 sample. |
| Victory and Defeat | Compare a full twelve-wave clear with a breach at the wave 8 boss. Either report links to planning and the leaderboard. |
| How to Play | Browse five short lessons or jump to the practice formation. |

## What the examples show

- **Promotion.** U1 and U2 represent a separate matching pair. Choosing a card shows the rank 2 result on the destination unit and which post opens. The next comparison pairs that unit with a second rank 2 unit on the other branch. Choosing the destination previews its mastery and names the lost branch. Base hits exclude items. Closing it leaves the road roster unchanged.
- **Recap.** Two northern enemies, two central Splitters and their four Fragments, and three southern enemies give 11 defeats. The sample shows two supplies, two marks, the second core slot and the River Bend choice. Pearl starts at 4/6. The report never credits inventory or advances a wave.
- **Settings.** Change the unit display, overlay shade and optional road class labels. The 1x/2x setting changes the pause readout only. Reset Defaults restores artwork, 1x, labels off and a soft backdrop.

## Layout

- [project.godot](project.godot) selects [preview.tscn](preview.tscn). The root Control uses [preview.gd](ui/preview.gd) for four base views and four overlays. The full-screen FieldGuide child uses [watch_book.gd](ui/watch_book.gd) and [guide_data.gd](ui/guide_data.gd).
- Both layers share [study_surface.gd](ui/study_surface.gd) for input and drawing, [pixel_canvas.gd](ui/pixel_canvas.gd) for lettering, [unit_roster.gd](ui/unit_roster.gd) for combat profiles, names and atlas mapping, and [promotion_samples.gd](ui/promotion_samples.gd) for class labels and emblems.
- Canvas 640 × 360. Initial window 1280 × 720. The central scene starts at (218, 32) and occupies 380 × 260. See [ASSETS.md](ASSETS.md).
- [Collection views](ui/guide_collections.gd) share [trait data](ui/trait_catalog.gd), [imprint data](ui/imprint_catalog.gd) and [enemy data](ui/enemy_catalog.gd) with the road and unit panels. Allies and enemies use woodland sprites by default. ID mode uses blue U markers and red E markers.

## Reference check

The supplied frames informed the title, framed road, supply post and unit panel. The promotion study uses the reviewed two-card layout. The additional layouts are original Bellwood proposals. They do not establish a complete inventory of the reference game. The separate Godot 4.3 copy remains unchanged.

Sections 02 and 04 specify direct class selection, three equipment spaces per unit, an eight-space pouch and five visible shop offers. The three roads each have three deployment posts. No equipment reel is specified or present.

## Later review checklist

Static review only. Godot import, engine type checking, rendering and interactive navigation still need runtime verification.

1. Confirm that opening Rank from the Unit view, changing both cards, then pressing Esc restores the same Unit view and items.
2. Compare all six classes. Check that Focus leads to Farshot and that changing the destination to Volley shows Briarshot and the loss of Focus.
3. Open Recap from an inspected shop card. Verify that Back preserves the card, and that Road Preview and Shop navigate without changing any totals.
4. Open Pause, change settings and press Esc twice. Check that labels appear on the road and that controls behind each panel cannot be selected.
5. In preparation, empty a road and inspect the review warning. Return to edit, move a unit onto that road and check the warning again.
6. Select a core label, swap two units and inspect the highlights. Compare two different families and check the same-family warning.
7. In Merge Units, switch the destination to U1 and open the branch comparison. Check that U1 remains the destination and Esc returns to the merge study.
8. Compare both branches of each class to the labeled guide. Verify the rank 3 Bow on the road matches Briarshot. Switch Unit Display to IDs, check blue markers in both the guide and road, then reset defaults.
9. Open Rainbow → Bow and follow Aurora → Arc → Sky Ribbon. Switch to Special and check Moth → Lantern → Daystar. Return to the collection and verify the road still shows Briarshot.
10. Choose Mythic → Ward → Rift. Compare the hit, cooldown and effect across the collection, tree and rank 3 preview. Return and check Secret → Bell → Revelation, then change to Special and back.
11. Open the item collection. Inspect Jay Feather at level 3, then choose View in Shop. Check the level and price. Use Next to reach Waystar on the last page and check that Next wraps to the first five items.
12. Select slot 1 and inspect Ridge Fire. Move U6 to the north middle post and check the three highlights. Filter by Legendary and compare the five effects. Verify that the recap shortcut selects slot 2.
13. In River Bend compare Pearl with Slate, then choose Slate. Switch chapters and return to check that Slate stays starred. Close the guide and press 6 to check the completed 2/2 example. Skip River Bend and check the recap again.
14. Preview Pollen Pin V on U1. Check the star, the 42% slow and the Unit view. Clear the slot and verify that the three item spaces remain intact. Inspect Secret Pike and check that it links to Lantern Wake.
15. On the road, inspect Ironcap and return. Switch to IDs and check that E3 still opens Ironcap. Select Last Light and inspect Hollow Hart's two calls on wave 12.
16. Select Veil, then Bosses. Check that Dawn and Dusk is selected. Inspect E77, return to Veil and verify Eclipse Owl stays selected. Check that the three Watch chapter links still open E9, E10 and E11.
17. From the boss list, close the guide and inspect item 1 in the shop. Confirm that it opens the item details. Inspect each of the three enemies on the road and check their highlighted regions and IDs.
18. In Traits, check the All, Common, Rare and Legend counts of 31, 12, 15 and 4. Set Gate Watch to +31% in Rank 2. Check that Recruit is unavailable and Rank 3 would duplicate the trait. Inspect the middle shield in Unit and confirm the value.
19. Compare a fixed trait with a five-value trait. Check that resetting U1 keeps the imprint and equipment intact. Compare both rank 2 and both rank 3 branch samples and verify the road loadout stays unchanged.
