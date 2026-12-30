# Bellwood Watch · Equipment and upgrades

[Five-card shop](verification/counter.png) · [Upgrade screen](verification/upgraded.png) · [Player guide](README.md) · [Test results](tests/acceptance.md)

## Find and upgrade an item

The [Watch Lodge](LODGE.md) lets you select a single heirloom for future runs. It starts equipped on your Ward and uses the normal item and slot limits. Its starting level depends on your permanent Renown. It can be moved, upgraded or sold like purchased gear. The starter item is excluded from the five opening offers.

1. Open **Shop** in preparation. Select one of five cards. The panel shows the class restriction, price, rarity and level effects. **Buy** spends marks and puts one copy in your pouch.
2. Select the item in the pouch. Change units using the arrows above the equipped slots, then choose **Equip**. You can also open the shop by clicking a unit's gear slot on the field.
3. Select any owned item, even one that has rotated off the shelf. Compare **LV** and **Next LV**, then click **Upgrade** below the shelf. You can upgrade an equipped item without removing it. The button shows the [mark shortfall](verification/short.png) or [maximum level](verification/gear52.png) when the upgrade is unavailable.
4. **To Pouch** removes an equipped item. To move it directly, select it, change wearers and choose **Move**. Confirm **Sell** twice to sell it. Sales refund half the base price rounded down. A future purchase starts again at level 1.
5. **Undo** or **Z** reverses planning changes, including spending marks and refreshing stock. Starting a fight commits the plan. During battle you can read cards, but all transactions are locked.

Three slots per unit, eight pouch spaces and one copy per item are enforced. Training gear follows the wearer's class through promotion. [Many Crafts](TRAITS.md) allows any class to equip basic books 48–53 at their owned levels. Stone Codex and Volley Folio retain their class limits. Moving or returning an item keeps its level. On promotion, absorption or retirement, the departing unit's gear returns to the pouch. The receiver keeps its own gear. Make space before confirming if the pouch would overflow.

## Pricing and five-offer rotation

Preview supplies one mark price per item and level-specific values and effects. Its price stays constant while inspecting different levels. Preview does not define a separate upgrade fee, a random draw algorithm or a live restock schedule. The following are Bellwood gameplay decisions.

- **Each step costs the listed price.** Buying Bark Glove costs two marks. Each of its two upgrades costs another two. For six marks total its primary hit bonus rises from 7% to 10% to 13%. There are 24 Common items with three levels, 20 Uncommon items with two, and 19 Rare or Legendary items with one. That gives 63 items and 131 playable levels.
- **Five distinct random offers** are drawn from a shuffled deck. Buying marks the card as owned. Reopening the shop, redrawing the screen and loading a checkpoint keep the offers stable. Upgrading and transferring owned gear do not require a matching offer.
- **Automatic restocks** occur when preparing waves 3, 5, 7, 9 and 11. **Refresh** spends one mark during preparation and keeps that schedule. The new shelf skips owned items and the previous five cards. The shop and recruitment have independent random streams. Undo restores the previous deck and repeating that refresh gives the same result.
- With no purchases, the opening shelf and 12 refreshes cover all 63 IDs. A run has six automatic shelves including the opener. You can use seven paid refreshes to see the whole deck in that run. A purchase removes that item from future draws while owned. Selling or consuming it makes it eligible again. You start with three marks and can earn 28 more before wave 12. Plan around that budget.
- These timing and currency rules describe this game. The fan-guide claim about a two-wave rotation and Essence was supplied as context and was not independently verified. Bellwood uses marks.

## Charges and saves

The shop, levels, ownership, combat state and both random streams are part of the [automatic run checkpoint](README.md#saving-and-recovery). Used items appear on the [wave report](verification/shop_win.png). Unused consumables carry forward. The first activation spends one physical item. Confirming a clear removes spent items and their levels. A new run resets the inventory.

| Item | Live rule |
| --- | --- |
| Leaf Guard | The first incoming hit activates the guard. It blocks up to 1, 2 or 3 hits that wave, including that hit. Leftover blocks expire at wave end. A mid-wave reload restores the remaining blocks. |
| Rose Tonic | At or below half health after surviving damage, heal 35 or 70 HP, capped by missing health. |
| Honey Drop | Heal 26 HP once after surviving a hit at or below 20%, 30% or 40% HP. |
| Forager Pack | Copy the first two compatible Common pouch items at level 1 each wave. Temporary copies of consumables do not spend the original items. |

## Open-field adaptations

The Preview catalog includes gate hearts, numbered posts, road escapes, columns and timed casts. The playable arena uses the following interpretations.

- One reach unit means 24 canvas pixels. Nearby allies are within 86 pixels. Gate Key and Owl Totem use the eastern part of the field beyond X 460. Post-specific bonuses follow the wearer. Swift Scarf uses 40% wearer health. Shell Brooch responds to a hit that actually deals damage. Nest Helm and Elk Saddle check the first allied knockout.
- Brass Bell adds its two seconds to a four-second opening haste aura. Signal Flag, Twin Flare, Lone Acorn and Chime Scroll check nearby allies. Waystar rewards firing from a distance. Dusk Cowl grants extra reach on a kill. Moss Hood and Pearl Pear reveal burrowing enemies across the clearing.
- Orchard Cup stores excess healing as shield HP, up to two banks of 12. Granite Cub converts an allied heal into an immediate attack on a four-second cooldown. Foxfire Heart's range penalty stops at 29 pixels to preserve melee contact.
- Clock Rune, Night Pact and Sand Dial change the basic attack cycle. Echo Stamp uses the last primary attack's damage when an enemy heals. Bog Scepter triggers on a hit. Magnet Clogs extends a root applied by the wearer and requires a source of roots. Bosses resist roots. Brass Compass level 2 adds a 40% hit to the second-fastest visible foe in reach.
- The unit card shows fixed hit, interval and reach changes. Combat evaluates conditional, timed and proximity modifiers when their triggers occur. Percentage-point bonuses to secondary attacks add to the existing hit fraction.

## Complete level table

The **Marks** column applies both to the purchase and to each available upgrade. A dash means the item has reached its level cap. IDs follow the Bellwood icon sheet. The full table is a reference. The live merchant presents five offers at once.

| ID | Item | Rarity | Marks | Class | Level 1 | Level 2 | Level 3 |
| --- | --- | --- | ---: | --- | --- | --- | --- |
| 01 | Jay Feather | Common | 3 | Bow | Bow gains 1 reach (24 px). | Bow gains 2 reach (48 px). | Bow gains 3 reach (72 px). |
| 02 | Brass Bell | Rare | 7 | Any | Nearby allies gain 15% speed for 4s plus 2s. | — | — |
| 03 | Leaf Guard | Common | 2 | Any | Block 1 hit this wave. Spent on first block. | Block 2 hits this wave. Spent on first block. | Block 3 hits this wave. Spent on first block. |
| 04 | Rose Tonic | Uncommon | 4 | Any | Heal 35 HP at half health or less. Single use. | Heal 70 HP at half health or less. Single use. | — |
| 05 | Field Notes | Common | 2 | Any | First hit each wave marks for +10% damage for 3s. | First hit each wave marks for +14% damage for 3s. | First hit each wave marks for +18% damage for 3s. |
| 06 | Split Shaft | Uncommon | 4 | Any | Add 10 points to secondary hit percentages. | Add 16 points to secondary hit percentages. | — |
| 07 | Stone File | Common | 3 | Any | Ignore 15 armor points on each hit. | Ignore 18 armor points on each hit. | Ignore 21 armor points on each hit. |
| 08 | River Glass | Uncommon | 4 | Any | Slows from this wearer last 1s longer. | Slows from this wearer last 1.5s longer. | — |
| 09 | Short Fuse | Uncommon | 5 | Any | Every fourth basic hit adds 6 before armor. | Every fourth basic hit adds 10 before armor. | — |
| 10 | Signal Flag | Common | 3 | Any | Gain 25% speed near an ally within 86 px. | Gain 32% speed near an ally within 86 px. | Gain 40% speed near an ally within 86 px. |
| 11 | Brass Compass | Uncommon | 4 | Any | Aim at the fastest foe in reach. | Aim at the two fastest foes. Second takes 40%. | — |
| 12 | Gate Key | Uncommon | 4 | Any | Deal 30% more to enemies past X 460. | Deal 42% more to enemies past X 460. | — |
| 13 | Ash Seal | Uncommon | 5 | Any | Each burn tick deals 2 extra damage. | Each burn tick deals 4 extra damage. | — |
| 14 | Stillwater Ink | Uncommon | 4 | Any | Deal +20% damage to slowed enemies. | Deal +28% damage to slowed enemies. | — |
| 15 | Dawn Lens | Rare | 6 | Any | Repeat the first hit once if the foe lives. | — | — |
| 16 | Bark Glove | Common | 2 | Any | Basic hits deal +7% damage before armor. | Basic hits deal +10% damage before armor. | Basic hits deal +13% damage before armor. |
| 17 | Honey Drop | Common | 2 | Any | Heal 26 HP at 20% HP or less. Single use. | Heal 26 HP at 30% HP or less. Single use. | Heal 26 HP at 40% HP or less. Single use. |
| 18 | Shell Brooch | Common | 2 | Any | Taking damage gives 12% attack speed for 5s. | Taking damage gives 18% attack speed for 5s. | Taking damage gives 24% attack speed for 5s. |
| 19 | Fern Vest | Common | 2 | Any | Hits break 6 armor for 2s. | Hits break 9 armor for 2s. | Hits break 12 armor for 2s. |
| 20 | Moss Hood | Common | 2 | Any | First burrow reveals all Moles for 2s. | First burrow reveals all Moles for 3s. | First burrow reveals all Moles for 4s. |
| 21 | Cinder Cap | Common | 2 | Any | On kill pass 40% of leftover burn to the next foe. | On kill pass 60% of leftover burn to the next foe. | On kill pass 80% of leftover burn to the next foe. |
| 22 | Root Loop | Common | 2 | Any | Root each runner for 0.5s on first contact. | Root each runner for 0.8s on first contact. | Root each runner for 1s on first contact. |
| 23 | Acorn Cairn | Common | 2 | Any | At 4+ foes slow the last by 18% for 3s. Once a wave. | At 4+ foes slow the last by 24% for 3s. Once a wave. | At 4+ foes slow the last by 30% for 3s. Once a wave. |
| 24 | Swift Scarf | Common | 2 | Any | Gain 1 reach (24 px) at 40% HP or less. | Gain 2 reach (48 px) at 40% HP or less. | Gain 3 reach (72 px) at 40% HP or less. |
| 25 | Briar Bud | Common | 3 | Any | After a foe heals the next hit gains 25% damage. | After a foe heals the next hit gains 35% damage. | After a foe heals the next hit gains 45% damage. |
| 26 | Nest Helm | Uncommon | 4 | Any | First ally down gives the team 24% speed for 6s. | First ally down gives the team 36% speed for 6s. | — |
| 27 | Lone Acorn | Uncommon | 4 | Any | Deal 18% more with no ally within 86 px. | Deal 26% more with no ally within 86 px. | — |
| 28 | Orchard Cup | Rare | 7 | Any | Bank overheal as a shield up to 2 banks of 12 HP. | — | — |
| 29 | Owl Totem | Rare | 7 | Any | Every 3s hit all foes past X 460 for 75% of base hit. | — | — |
| 30 | Foxfire Heart | Legendary | 9 | Any | Basic hits gain 45% damage but lose 1 reach. | — | — |
| 31 | Forager Pack | Legendary | 10 | Any | Copy first 2 usable Common pouch items at LV 1. | — | — |
| 32 | Lime Pouch | Common | 2 | Any | Break 8 armor for 3s on slowed foes. | Break 11 armor for 3s on slowed foes. | Break 14 armor for 3s on slowed foes. |
| 33 | Clay Plate | Common | 2 | Any | Deal 9% more to armored foes. | Deal 13% more to armored foes. | Deal 17% more to armored foes. |
| 34 | Magnet Clogs | Common | 3 | Any | Your roots last 0.2s longer. | Your roots last 0.3s longer. | Your roots last 0.4s longer. |
| 35 | Skipping Flint | Uncommon | 4 | Any | Send 45% of excess killing damage to the next foe. | Send 65% of excess killing damage to the next foe. | — |
| 36 | Yew String | Uncommon | 5 | Bow | Bow hits gain 38% damage but lose 20% speed. | Bow hits gain 52% damage but lose 20% speed. | — |
| 37 | Crest Pennant | Uncommon | 4 | Any | Every 6s mark toughest foe for 14% more damage for 3s. | Every 6s mark toughest foe for 21% more damage for 3s. | — |
| 38 | Clock Rune | Uncommon | 5 | Any | Cut attack interval by 18%. Lose 10% hit damage. | Cut attack interval by 26%. Lose 10% hit damage. | — |
| 39 | Twin Flare | Uncommon | 5 | Any | On kill a nearby ally fires a 65% hit. 4s cooldown. | On kill a nearby ally fires a 90% hit. 4s cooldown. | — |
| 40 | Thorn Targe | Uncommon | 4 | Any | Reduce enemy healing by 35% for 3s on hit. | Reduce enemy healing by 55% for 3s on hit. | — |
| 41 | Wind Blade | Uncommon | 5 | Any | If idle for 3s hit a distant foe for 85% base damage. | If idle for 3s hit a distant foe for 120% base damage. | — |
| 42 | Mole Spade | Rare | 7 | Any | First hit on a revealed burrow deals +90% damage. | — | — |
| 43 | Stag Visor | Rare | 7 | Any | Favor the highest max HP foe. Deal +28% to it. | — | — |
| 44 | Piper Reed | Rare | 6 | Any | First hit on each healer stops its heals for 4s. | — | — |
| 45 | Kin Chain | Legendary | 9 | Any | Each class hitting a foe adds 7% damage up to 28%. | — | — |
| 46 | Granite Cub | Legendary | 10 | Any | Allied healing triggers a 110% hit. 4s cooldown. | — | — |
| 47 | Elk Saddle | Legendary | 9 | Any | Gain 35% speed and 24 px reach until an ally falls. | — | — |
| 48 | Ward Primer | Common | 3 | Ward | Ward hits break 4 extra armor for 3s. | Ward hits break 7 extra armor for 3s. | Ward hits break 10 extra armor for 3s. |
| 49 | Flight Charts | Common | 3 | Bow | Bow attacks gain 6% speed. | Bow attacks gain 10% speed. | Bow attacks gain 14% speed. |
| 50 | Pike Ledger | Common | 3 | Pike | Pike deals +8% damage against runners. | Pike deals +12% damage against runners. | Pike deals +16% damage against runners. |
| 51 | Ember Pages | Common | 3 | Spark | Spark gains 6% hit damage and +1 per burn tick. | Spark gains 9% hit damage and +1 per burn tick. | Spark gains 12% hit damage and +1 per burn tick. |
| 52 | Tide Atlas | Common | 3 | Tide | Tide slows last 0.4s longer and gain 3 points. | Tide slows last 0.6s longer and gain 3 points. | Tide slows last 0.8s longer and gain 3 points. |
| 53 | Chime Scroll | Common | 3 | Bell | Bell grants 5% extra attack speed to nearby allies. | Bell grants 8% extra attack speed to nearby allies. | Bell grants 11% extra attack speed to nearby allies. |
| 54 | Stone Codex | Uncommon | 4 | Ward | Ward ignores 20 armor for 6s after first contact. | Ward ignores 30 armor for 6s after first contact. | — |
| 55 | Volley Folio | Uncommon | 4 | Bow | Bow gains 60% speed for 3s then rests 1s. Repeat. | Bow gains 85% speed for 3s then rests 1s. Repeat. | — |
| 56 | Night Pact | Uncommon | 5 | Any | First attack refunds 35% cooldown. Next hit halved. | First attack refunds 50% cooldown. Next hit halved. | — |
| 57 | Sand Dial | Rare | 7 | Any | Kills refund 32% attack cooldown. Once per 8s. | — | — |
| 58 | Pearl Pear | Rare | 6 | Any | Reveal all Moles for 5s when one hides. 8s cooldown. | — | — |
| 59 | Dusk Cowl | Rare | 7 | Any | On kill gain 48 px reach for 5s. | — | — |
| 60 | Echo Stamp | Legendary | 10 | Any | Enemy healing echoes your last attack. 9s cooldown. | — | — |
| 61 | Bog Scepter | Legendary | 9 | Any | On hit root 3 non-boss foes for 1.5s. 7s cooldown. | — | — |
| 62 | Pod Aegis | Legendary | 8 | Any | On a split hit both fragments for 130% of base hit. | — | — |
| 63 | Waystar | Legendary | 10 | Any | Gain 24 px reach. Hits from 86 px or more gain 32%. | — | — |

[Original Preview CSV snapshot](tests/fixtures/preview_items.csv) · [Catalog values](ui/item_catalog.gd) · [Arena descriptions](arena/equipment.gd) · [Combat logic](arena/gear_effects.gd) · [Shop rotation](arena/market.gd)
