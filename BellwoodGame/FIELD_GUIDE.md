# Bellwood Watch Field Guide

Open **Field Guide** on the [title screen](verification/guide_title.png), at Home, on Pause or in a wave report. **J** also opens it from the field. The game clock stops behind the guide. Back or Esc returns to the same view. A battle that was paused stays paused.

## Finding a record

- Choose a category. **F** or the search box starts a name search within it. Type part of the name, use Backspace to edit, and press Enter or Esc to leave the search box. Search accepts English letters, digits, spaces and hyphens. Use **Clear** to remove all filters.
- Click a filter repeatedly to cycle it. Try **Bestiary → Boss**, **Forms → Ward**, or **Found** to see [entries you have discovered](verification/guide_found.png). **Missing** shows the rest. The counter at the bottom counts discoveries in the whole category, and **Results** counts the filtered matches.
- Use the arrows below the gallery or the left and right keys for pages of twelve. Use Tab, Shift+Tab and Enter to navigate controls. On the battlefield outside this guide, **F** opens the wave scout.
- Select any card to read the details. Missing entries show a silhouette, a question mark and a discovery hint. Reading, searching and comparing entries never grants an item, changes your formation or unlocks a discovery.

## What earns a discovery

| Category | Count | How it enters the guide |
| --- | ---: | --- |
| [Forms](verification/guide_forms.png) | 215 | Field a form in either campaign. Each of the five forms in a family has its own entry. |
| [Bestiary](verification/guide_seen.png) | 77 | An enemy enters a battle, including reinforcements. This includes [18 bosses](verification/guide_boss.png). A forecast alone does not count. |
| [Items](verification/guide_items.png) | 63 | Own an item in the pouch or on a unit. This includes equipped heirlooms. The guide remembers the highest level seen. |
| [Cores](verification/guide_tab3.png) | 48 | Place the core in a socket. |
| [Fate](verification/guide_tab4.png) | 15 | Complete the objective in Classic. Tracking alone does not count. |
| [Imprints](verification/guide_tab5.png) | 31 | Inherit an imprint or learn it in Long Watch. The highest level seen is retained. |
| [Traits](verification/guide_tab6.png) | 31 | Learn the trait on a unit. Inspect its possible values on the card. |

The two meters at the top show the 480 discoveries and [50 honors](verification/guide_tab7.png) separately. Honors cover the seven categories, encounters with different bosses, enemy regions, campaign milestones, rank 3 forms and your largest deployed party at the start of combat. Replaying a wave cannot multiply those records. Honors grant no combat bonuses. They are separate from the [Lodge](LODGE.md) and its command upgrades.

## Reading the cards

- **Forms** shows the base profile before gear or other bonuses. The tree below it links the base, both branches and both masteries. Follow a branch even if the current filter hides its siblings. In Classic, two allies of the same family and rank can promote. At rank 2 the survivor determines the mastery path. Long Watch uses one lesson at each promotion, available from waves 3 and 9.
- **Bestiary** shows base stats, an ability and a counter. The wave scout accounts for difficulty, elites, region scaling and the current fight.
- **Items** shows the mark cost per level and compares the selected level with the next, or the preceding level at maximum. A single-level item has no upgrade. **Imprints** has five levels per card. **Traits** includes fixed values and selectable alternatives.
- **Fate** shows when to start tracking and when each quest expires. Direct recruit gifts may exceed the [Classic command limit](README.md#classic-command-and-hearts) by two. The [party report](verification/guide_stats.png) includes everyone.

## Saves

Both campaigns share `user://bellwood-journal-v1.bin`. Discoveries persist after undo, restart, changing campaigns, losing an ally or selling an item. Campaign best clears come from the Lodge. Practice and title browsing leave the journal untouched.

Loading an older campaign records its current party, equipped or held items, active cores, traits, imprints and earned Fate objectives. A reconstructed battle also records enemies that entered by the saved step. Past encounters or former equipment absent from the save cannot be reconstructed.

The game validates new data before rotating the current journal to `.prev`. If the main copy is invalid, the previous valid copy can recover older progress. An unreadable pair or newer journal format is protected against overwriting. The guide warns about recovery or unsaved discoveries. Keep both journal files, the Lodge files and both campaign slots together when backing up player data.
