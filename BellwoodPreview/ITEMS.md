# Bellwood Watch · Supply post

[Illustrated catalogue](source-art/item-guide.png) · [All levels and pixel coordinates](source-art/items.csv) · [LibreSprite master](source-art/watch-items.ase) · [Preview data](ui/item_catalog.gd)

**63 items** fill the Field, Workshop and Archive shelves. Each holds 21 items. The original 15 keep their IDs, opening effects and prices. The additional 48 extend the three shelves. There are 55 battle items and eight training items across four rarities. Equipment rarity is independent of unit grade.

## Finding an item

- **8 → Item Collection** opens the guide. Choose a shelf, rarity or Training. Pick a tile to inspect the artwork, price, target, stat and effect. Select **LV 1**, **LV 2** or **LV 3** where available. **View in Shop** carries the item and selected level to the counter.
- **3 → Shop** opens the counter. Prev and Next cycle through 13 pages. The last two pages overlap by two offers to keep five cards visible. **All 63 Items** opens the collection on the highlighted item. Picking a new card starts at level 1.
- The [base design](../Bellwood-Watch.md) retains three slots per unit and eight unequipped spaces. The preview shows sample data. Selecting a level changes the description only. Prices are in marks and do not change with the level preview. Buying, equipping, consuming and combat remain outside this study.

| Rarity | Items | Battle | Training | Levels | Sample marks | Frame accent |
| --- | ---: | ---: | ---: | ---: | ---: | --- |
| Common | 24 | 18 | 6 | 1–3 | 2–3 | Silver |
| Uncommon | 20 | 18 | 2 | 1–2 | 4–5 | Green |
| Rare | 10 | 10 | 0 | 1 | 6–7 | Blue |
| Legendary | 9 | 9 | 0 | 1 | 8–10 | Amber |

## Reading the catalogue

The stat column lists one value per available level in ascending order. The effect column shows level 1. Each of the **131 level descriptions** is included in the [CSV](source-art/items.csv) and preview. The ID matches the illustrated sheet. Training effects apply to the named class at any grade, including Mythic and Secret. Other equipment also works on the Special family when it meets the stated condition.

## Field

| ID | Item | Rarity | Marks | Use | Stat by level | Level 1 effect |
| ---: | --- | --- | ---: | --- | --- | --- |
| 01 | **Jay Feather** | Common | 3 | Bow | Reach 1 / 2 / 3 | Bow reach +1 in each direction. |
| 02 | **Brass Bell** | Rare | 7 | Column | Ring time 2s | Extend the ring on this column by 2s. |
| 03 | **Leaf Guard** | Common | 2 | Gate | Blocked 1 / 2 / 3 | Absorb 1 gate damage once. Single use. |
| 04 | **Rose Tonic** | Uncommon | 4 | Planning | Hearts 1 / 2 | Heal the gate by 1 in planning. Single use. |
| 05 | **Field Notes** | Common | 2 | Mark | Damage 10% / 14% / 18% | First hit each wave marks for +10% damage for 3s. |
| 16 | **Bark Glove** | Common | 2 | Attack | Damage 7% / 10% / 13% | Basic hits deal +7% damage before armor. |
| 17 | **Honey Drop** | Common | 2 | Gate | Threshold 2 / 3 / 4 | Heal 1 after a clear at 2 hearts or less. Spent. |
| 18 | **Shell Brooch** | Common | 2 | Gate | Speed 12% / 18% / 24% | Gain 12% speed for 5s after a heart is lost. |
| 19 | **Fern Vest** | Common | 2 | West post | Break 6 / 9 / 12 | West post hits break 6 armor for 2s. |
| 20 | **Moss Hood** | Common | 2 | Burrows | Reveal 2s / 3s / 4s | First burrow on this road stays visible for 2s. |
| 21 | **Cinder Cap** | Common | 2 | Burn | Transfer 40% / 60% / 80% | On kill pass 40% of leftover burn to the next foe. |
| 22 | **Root Loop** | Common | 2 | Control | Root 0.5s / 0.8s / 1s | Root each runner for 0.5s on first contact. |
| 23 | **Acorn Cairn** | Common | 2 | Crowds | Slow 18% / 24% / 30% | At 4+ foes slow the last by 18% for 3s. Once a wave. |
| 24 | **Swift Scarf** | Common | 2 | Gate | Reach 1 / 2 / 3 | At 4 gate hearts or less gain 1 reach. |
| 25 | **Briar Bud** | Common | 3 | Counter | Damage 25% / 35% / 45% | After a foe heals the next hit gains 25% damage. |
| 26 | **Nest Helm** | Uncommon | 4 | Rescue | Speed 24% / 36% | First escape boosts road attack speed by 24% for 6s. |
| 27 | **Lone Acorn** | Uncommon | 4 | Solo post | Damage 18% / 26% | Deal +18% damage when alone on this road. |
| 28 | **Orchard Cup** | Rare | 7 | Gate | Banked 2 | Store up to 2 excess healing as gate shields. |
| 29 | **Owl Totem** | Rare | 7 | East post | Pulse 75% | Every 3s hit foes past tile 9 for 75% of base hit. |
| 30 | **Foxfire Heart** | Legendary | 9 | Attack | Damage 45% | Basic hits gain 45% damage but lose 1 reach. |
| 31 | **Forager Pack** | Legendary | 10 | Planning | Echoes 2 | Copy the first 2 Common pouch items at level 1. |

## Workshop

| ID | Item | Rarity | Marks | Use | Stat by level | Level 1 effect |
| ---: | --- | --- | ---: | --- | --- | --- |
| 06 | **Split Shaft** | Uncommon | 4 | Pierce | Points 10 / 16 | Add 10 points to secondary hit percentages. |
| 07 | **Stone File** | Common | 3 | Armor | Pierce 15 / 18 / 21 | Ignore 15 armor points on each hit. |
| 08 | **River Glass** | Uncommon | 4 | Slow | Duration 1s / 1.5s | Slows from this post last 1s longer. |
| 09 | **Short Fuse** | Uncommon | 5 | Attack | Bonus hit 6 / 10 | Every fourth basic hit adds 6 before armor. |
| 10 | **Signal Flag** | Common | 3 | Column | Speed 25% / 32% / 40% | Gain 25% attack speed while the column rings. |
| 32 | **Lime Pouch** | Common | 2 | Control | Break 8 / 11 / 14 | Break 8 armor for 3s on slowed foes. |
| 33 | **Clay Plate** | Common | 2 | Middle post | Damage 9% / 13% / 17% | Middle posts deal +9% to armored foes. |
| 34 | **Magnet Clogs** | Common | 3 | Control | Duration 0.2s / 0.3s / 0.4s | Roots from this post last 0.2s longer. |
| 35 | **Skipping Flint** | Uncommon | 4 | Overkill | Transfer 45% / 65% | Send 45% of excess killing damage to the next foe. |
| 36 | **Yew String** | Uncommon | 5 | Bow | Damage 38% / 52% | Bow hits gain 38% damage but lose 20% speed. |
| 37 | **Crest Pennant** | Uncommon | 4 | Focus | Mark 14% / 21% | Every 6s mark the leader for +14% damage for 3s. |
| 38 | **Clock Rune** | Uncommon | 5 | Timed skill | Cooldown 18% / 26% | Cut cooldown by 18% but lose 10% hit damage. |
| 39 | **Twin Flare** | Uncommon | 5 | Assist | Ally hit 65% / 90% | On kill a column ally fires for 65% hit. 4s cooldown. |
| 40 | **Thorn Targe** | Uncommon | 4 | Healing | Reduction 35% / 55% | Reduce enemy healing by 35% for 3s on hit. |
| 41 | **Wind Blade** | Uncommon | 5 | Reach | Damage 85% / 120% | If idle for 3s hit a distant foe for 85% base damage. |
| 42 | **Mole Spade** | Rare | 7 | Ambush | Damage 90% | First hit on a revealed burrow deals +90% damage. |
| 43 | **Stag Visor** | Rare | 7 | Hunt | Damage 28% | Favor the highest max HP foe. Deal +28% to it. |
| 44 | **Piper Reed** | Rare | 6 | Silence | Duration 4s | First hit on each healer stops its heals for 4s. |
| 45 | **Kin Chain** | Legendary | 9 | Team | Per class 7% | Each class hitting a foe adds 7% damage up to 28%. |
| 46 | **Granite Cub** | Legendary | 10 | Gate | Power 110% | Gate heals charge a 110% pulse for the next wave. |
| 47 | **Elk Saddle** | Legendary | 9 | Momentum | Speed 35% | Gain 35% speed and 1 reach until the first escape. |

## Archive

| ID | Item | Rarity | Marks | Use | Stat by level | Level 1 effect |
| ---: | --- | --- | ---: | --- | --- | --- |
| 11 | **Brass Compass** | Uncommon | 4 | Targeting | Target count 1 / 2 | Aim at the fastest foe in reach. |
| 12 | **Gate Key** | Uncommon | 4 | Defense | Damage 30% / 42% | Deal +30% damage beyond tile 9. |
| 13 | **Ash Seal** | Uncommon | 5 | Burn | Per tick 2 / 4 | Each burn tick deals 2 extra damage. |
| 14 | **Stillwater Ink** | Uncommon | 4 | Control | Damage 20% / 28% | Deal +20% damage to slowed enemies. |
| 15 | **Dawn Lens** | Rare | 6 | Opening | Repeats 1 | Repeat the first hit once if the foe lives. |
| 48 | **Ward Primer** | Common | 3 | Training · Ward | Break 4 / 7 / 10 | Ward hits break 4 extra armor for 3s. |
| 49 | **Flight Charts** | Common | 3 | Training · Bow | Speed 6% / 10% / 14% | Bow attacks gain 6% speed. |
| 50 | **Pike Ledger** | Common | 3 | Training · Pike | Damage 8% / 12% / 16% | Pike deals +8% damage against runners. |
| 51 | **Ember Pages** | Common | 3 | Training · Spark | Damage 6% / 9% / 12% | Spark gains 6% hit damage and +1 per burn tick. |
| 52 | **Tide Atlas** | Common | 3 | Training · Tide | Duration 0.4s / 0.6s / 0.8s | Tide slows last 0.4s longer and gain 3 points. |
| 53 | **Chime Scroll** | Common | 3 | Training · Bell | Speed 5% / 8% / 11% | Bell gives other column allies 5% attack speed. |
| 54 | **Stone Codex** | Uncommon | 4 | Training · Ward | Pierce 20 / 30 | Ward ignores 20 armor for 6s after first contact. |
| 55 | **Volley Folio** | Uncommon | 4 | Training · Bow | Speed 60% / 85% | Bow gains 60% speed for 3s then rests 1s. Repeat. |
| 56 | **Night Pact** | Uncommon | 5 | Timed skill | Refund 35% / 50% | First skill refunds 35% cooldown. Next hit is halved. |
| 57 | **Sand Dial** | Rare | 7 | Timed skill | Refund 32% | Skill kills refund 32% cooldown. Once per 8s. |
| 58 | **Pearl Pear** | Rare | 6 | Burrows | Reveal 5s | Reveal this road for 5s when a burrow hides. 8s gap. |
| 59 | **Dusk Cowl** | Rare | 7 | Roads | Duration 5s | On road clear cover adjacent roads for 5s. |
| 60 | **Echo Stamp** | Legendary | 10 | Timed skill | Cooldown 9s | Enemy healing repeats your last skill. 9s cooldown. |
| 61 | **Bog Scepter** | Legendary | 9 | Control | Root 1.5s | Timed casts root 3 foes for 1.5s. Once per 7s. |
| 62 | **Pod Aegis** | Legendary | 8 | Splitters | Damage 130% | On a split hit both fragments for 130% of base hit. |
| 63 | **Waystar** | Legendary | 10 | Roads | Damage 32% | Deal +32% across roads. Rings grant +1 reach. |

## How effects interact

- **Equipment and training.** Apply bonuses to the wearer unless a road, column, gate or other ally is named. A road means the wearer's road. The west, middle and east posts are on tiles 3, 6 and 9. Reach cannot extend beyond tiles 0–12. Switching to a new target keeps the current attack timer. One copy of each item may be owned.
- **Hit and skill damage.** Use the form's [listed hit and interval](UNIT_STATS.md). Speed modifies the attack interval. Clock Rune changes the timed skill cooldown. Refunds subtract a fraction of the base cooldown. Echo Stamp repeats the last eligible cast without starting another cooldown. Repeated hits and casts cannot trigger another repeat.
- **Damage and armor.** A percentage of base hit scales from the listed hit. Split Shaft adds percentage points, so Briarshot's 60% trailing hit becomes 70% at level 1. Armor break helps everyone, while penetration benefits the wearer. Separate bonuses multiply. Apply a mark after the triggering hit. Use the strongest overlapping mark, slow, burn or aura. Bosses ignore roots and halve slows.
- **Road triggers.** Unless specified, first-hit and first-escape triggers reset each wave. The next foe is the closest surviving enemy behind the target. A transferred burn keeps the remaining duration. Wind Blade checks for an out-of-range target every three idle seconds. Twin Flare chooses the highest-hit eligible ally in the column. Kin Chain counts each class once per target.
- **Gate.** Spend Leaf Guard on the next ordinary heart loss and discard unused protection. Honey Drop is consumed on its first qualifying clear. Rose Tonic needs a missing heart. Orchard Cup stores excess healing up to two ordinary hearts. Granite Cub stores one pulse after a heal and fires when the first enemy enters the road next wave. A boss escape still ends the run.
- **Planning.** Forager Pack reads the first two eligible Common items in pouch order at wave start. Skip consumables and incompatible gear. Copied effects last one wave and use no additional slots. The pouch stays unchanged.

## Reference notes

The [Slotbound item index](https://slotbound.net/items) gives the four rarity counts, battle and training totals, and ordinary level caps. The detailed list available during review contained 62 named entries. The [63-entry catalogue](https://slotbound.app/wiki/items/) includes Command Banner at position 32, with its rarity and effect also shown in the [individual entry](https://wikily.gg/slotbound/items/command-banner/). The two lists otherwise followed the same order.

The CSV gives each reference position once alongside its broad theme. Those positions use the 63-entry catalogue in reading order, separate from the Bellwood ID. These are design correspondences. Bellwood's stationary units use road positions, gate hearts, class branches and marks, so effects involving mobile fighters, individual health or stage hazards were adapted. For example, Crest Pennant marks the lead enemy and Granite Cub turns gate healing into a pulse. Prices, stats and effect wording are Bellwood proposals awaiting playtests.
