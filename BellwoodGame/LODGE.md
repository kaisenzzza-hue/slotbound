# Watch Lodge

[First unlock](verification/lodge_first.png) · [Choice](verification/lodge_chosen.png) · [Full Lodge](verification/lodge_complete.png) · [Equipped Ward](verification/lodge_equipped.png) · [Verification](tests/acceptance.md)

The Lodge tracks the best wave you cleared in each mode. It lets you choose one piece of gear to carry into every new run. Open it with **H**, from **Home**, or from the button below a wave report. Combat waits while the Lodge is open.

## Try it

1. Clear wave 1 with your starting Ward. Select **Heirloom unlocked** below the report. You can inspect every item, including [locked ones](verification/lodge_locked.png).
2. Pick **Bark Glove**, then **Use on next run**. The star and the bottom bar show your saved choice. Use **Back** to return to the report. You can finish this run normally.
3. The next time you start a new run in either mode, select the Ward to see the glove in its first slot. An existing campaign resumes exactly as saved. Entering a mode for the first time counts as a new run.
4. Change the selection whenever you want. **Clear choice** restores the unassisted start for future runs. Neither action spends marks or changes your current inventory.

Use the arrow keys to browse the grid and **Enter** to select the highlighted unlocked item. **Tab** and **Shift+Tab** move focus between controls. **Esc** or **H** takes you back.

## Earning Renown

**Renown = highest Classic wave cleared + highest Long Watch wave cleared.** Clearing Classic wave 4 and Long Watch wave 10 gives 14 Renown. Repeating wave 4 gives no more. Progress is recorded on victory, including the final boss, before leaving the report. Losses, retries, regrouping, undo, changing region and starting over do not reduce your best. Region changes in Classic share its 12-wave record.

**Classic command** starts at five. The Lodge automatically grants one extra field position at 4, 8 and 12 Renown. The additional positions apply to fresh and resumed Classic armies. A legacy campaign retains its prior wave allowance even if its Lodge file is unavailable. Long Watch still uses its story arrivals. See [command and hearts](README.md#classic-command-and-hearts) and the [shared Field Guide](FIELD_GUIDE.md).

The Lodge has ten titles. Recruit starts at zero. Scout, Ranger, Warden, Sentinel, Captain, Marshal, Champion, Lightkeeper and Evergreen start at 1, 4, 12, 20, 30, 40, 50, 60 and 72 Renown respectively. Titles show progress. Equipment provides the combat effects.

| Renown | Heirloom | Use |
| ---: | --- | --- |
| 1 | Bark Glove | Increases basic hit damage. |
| 2 | Field Notes | Marks the target of the first hit. |
| 4 | Stone File | Bypasses part of the target's armor. |
| 6 | Signal Flag | Speeds up the wearer near an ally. |
| 8 | Lone Acorn | Increases damage away from allies. |
| 10 | Skipping Flint | Carries excess damage to another foe. |
| 12 | Short Fuse | Adds damage to every fourth basic hit. |
| 16 | Crest Pennant | Marks the toughest foe periodically. |
| 20 | Dawn Lens | Repeats the first hit against a surviving target. |
| 24 | Stag Visor | Prioritizes high-HP targets and adds damage. |
| 30 | Owl Totem | Strikes distant foes on the eastern side. |
| 40 | Kin Chain | Rewards different classes attacking the same foe. |
| 50 | Bog Scepter | Roots non-boss enemies. |
| 60 | Waystar | Extends reach and increases damage at a distance. |
| 72 | Elk Saddle | Grants speed and reach until an ally falls. |

At **12 Renown** a chosen item starts at up to level 2. At **30** it starts at up to level 3. Normal caps apply. For example, Bark Glove grows from 7% to 10% to 13% bonus damage. Elk Saddle has a single level. The Lodge shows the item effect at your current starting tier. See the [full level table](EQUIPMENT.md#complete-level-table).

## Inventory and recovery

- A new run still starts with one Ward, three marks and five shop offers. If the heirloom would occupy a shop slot, the next item in the opening deck takes that slot. The other four stay put. The Lodge leaves all 63 items available through the normal shop rules.
- Your chosen item occupies one real gear slot. Move it, upgrade it, undo a trade or sell it under the [usual equipment rules](EQUIPMENT.md). After a sale, buying it again in that run starts at level 1. Reloading cannot create a duplicate. A Long Watch regroup restores the wave-start inventory.
- The Lodge is an offline profile in `user://bellwood-lodge-v1.bin`. The game validates a temporary file before rotating the prior copy to `.prev`. If the main file fails validation the previous copy can recover an earlier selection or record. An unreadable pair or newer profile format is protected against overwriting. If a write fails, check disk space and choose **Retry save**. A failed choice keeps the previous selection.
- The two run checkpoints remain separate. On opening an older run, the Lodge credits completed waves visible in that checkpoint. For example, a paused wave 9 credits eight clears and a won wave 9 credits nine. Open each saved mode once to credit both. No history can be reconstructed from runs already replaced before this update.

The Lodge, thresholds and gear choices are Bellwood design decisions. The items use the existing Bellwood art and combat definitions. The [verified pre-Lodge archive](backups/before-legacy.tar.gz) contains project files only. Keep your Godot user data separate when restoring project files.
