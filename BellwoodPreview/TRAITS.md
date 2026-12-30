# Bellwood Watch · Unit traits

[Illustrated guide](source-art/trait-guide.png) · [Values and coordinates](source-art/traits.csv) · [LibreSprite sheet](source-art/watch-traits.ase) · [Preview records](ui/trait_catalog.gd)

A trait belongs to one defender. Each of the 31 shield badges has a rarity, a rule for when it can appear and a specific effect. A unit can carry one trait from recruitment, one from rank 2 and one from rank 3. Its [imprints](IMPRINTS.md), three [equipment slots](ITEMS.md) and the party’s [formation cores](CORES.md) are separate.

## Try a loadout

1. Open **8 → Traits** or **Unit Collection → Traits**. Choose a rarity and a shield. The white border marks your selection. A star means U1 already carries the trait. The detail card shows eligible unit grades, the trigger and the effect.
2. Select one of the displayed values. A fixed trait has just one. The values are alternatives. Selecting a different value updates the description. Lower defeat counts on Copper Trail and Moss Stitch mean a faster payout.
3. Select a destination under the grid. **Recruit** is the first slot. The two promotion slots are **Rank 2** and **Rank 3**. A new choice starts at a compatible slot. A starred badge opens at its existing slot and value. An invalid destination shows the reason and disables the preview action.
4. Choose **Preview on U1** and **Close**. Press **4** and select any of the three shields to reopen its record. **Reset U1** in Traits restores only the three initial traits. The imprint and equipment are unaffected.
5. Press **5** from a base screen to compare promotion cards. The footer follows the highlighted branch with a sample trait. The rank 2 choices show Gale Sprint and Gate Watch. Rank 3 shows Crown Hunter and Solstice. These examples are independent of U1’s loadout.

The screen study keeps choices in memory. It displays base stats and sample effects. It does not roll, acquire, save or apply traits in combat. All tuning is provisional.

## What the three shields mean

The initial defender is U1, a Normal rank 3 Bow named Briarshot. Its [base profile](UNIT_STATS.md) deals 24 damage every 0.80 seconds. Edgewise adds 7% to the primary hit for 25.68 damage before armor. During a boss wave Crown Hunter adds another 38 percentage points, bringing it to 34.8. After a qualifying defeat Gale Sprint shortens the interval to about 0.66 seconds for four seconds. The trailing shots use the base profile.

| Slot | Sample | Rarity | Why it fits |
| --- | --- | --- | --- |
| Recruit | Edgewise +7% | Common | Available at recruitment only |
| Rank 2 | Gale Sprint +22% | Rare | Available at either stage |
| Rank 3 | Crown Hunter +38% | Legend | Available at either stage |

## Design rules

- **Eligibility** depends on the acquisition stage. Eight traits are available only at recruitment, nine only at promotion and 14 at either stage. Trait rarity is independent of unit grade. T07–T09 and T12 are limited to Normal, Advanced and Rare units. The other 27 apply across all [215 forms](ROSTER.md), subject to their trigger.
- **Promotion** keeps the destination’s traits and adds one distinct trait for the new rank. A unit cannot carry two copies of the same trait. The consumed unit’s traits leave with it. T07–T09 resolve once on consumption. Reversing a planning action also reverses any pending reward. Retiring a unit never triggers a merge benefit.
- **Damage** uses the primary basic hit unless a rule says otherwise. Add distinct trait damage percentages before multiplying by any penalty, then apply armor. Add attack speed bonuses before dividing the base interval. Repeated applications of a timed effect refresh it. Stacks require an explicit cap.
- **Defeats** belong to the unit dealing the final direct hit. Damage over time and item effects give no personal credit. Gate Watch filters targets before Keen Scent. Class targeting resolves remaining ties, then road progress and spawn order.
- **Gate effects** check the shared ten hearts. Apply shields before a rescue. A prevented loss still counts as an escape. Stay of Leaf grants one rescue across the entire party. A boss escape always ends the run. A benched unit provides no combat benefits.
- **Values** use **X** for the chosen entry in each five-value row. The nine fixed rows state their value directly. The [CSV](source-art/traits.csv) stores all 119 choices with units and uses `{value}` where a number goes into the effect text. Each T number follows the atlas from left to right, then top to bottom.

## Common

| ID | Trait and source | Stat and choices | Trigger and effect |
| --- | --- | --- | --- |
| T01 | **Edgewise** · Recruit | Basic hit · +5% / +6% / +7% / +8% / +9% | **While deployed** · Basic hits deal **X** damage before armor. Applies to the primary hit only. |
| T02 | **Oak Heart** · Recruit | Shield time · 3s / 4s / 5s / 6s / 7s | **At wave start** · Guard the gate for **X**. Block 1 heart of ordinary escape damage once in that window. A shield does not undo an escape for Fate objectives. Boss escapes remain fatal. |
| T03 | **Quick Quill** · Recruit | Attack speed · +3% / +5% / +6% / +7% / +9% | **While deployed** · Gain **X** attack speed on every road this unit can cover. Add to other attack speed bonuses before dividing the base interval. |
| T04 | **Dawn Arrow** · Either | First hit · +45% / +60% / +75% / +90% / +110% | **First basic hit** · The first basic hit each wave deals **X** damage. A shot without a valid target does not spend the bonus. |
| T05 | **Last Ember** · Either | Final target · +10% / +14% / +17% / +20% / +25% | **One enemy left** · Deal **X** basic damage to the last enemy after all scheduled spawns have arrived. A pending timed spawn prevents this bonus. Check again if a foe creates reinforcements. |
| T06 | **Stay of Leaf** · Either | Gate rescue · 1s fixed | **Lethal escape** · Keep 1 heart for 1s. Defeat a foe in that time to save it. Once per run. Bosses bypass it. Only the first fatal ordinary escape is delayed. A further escape during the grace period ends the run. |
| T07 | **Trail Ration** · Recruit · Normal to Rare | Bonus shots · 1 / 2 / 3 / 4 / 5 | **Consumed in a merge** · Give the survivor +25% basic damage next wave. Hit limit **X**. Spend one charge per primary hit starting next wave. Unspent charges expire at wave end. |
| T08 | **Amber Cache** · Recruit · Normal to Rare | Shop marks · 1 / 2 / 3 / 4 / 5 | **Consumed in a merge** · Gain **X** in shop marks on the next clear. Once per chapter. Bank only the first qualifying merge in the chapter. Retirement pays no bonus. |
| T09 | **Seed Purse** · Recruit · Normal to Rare | Supply rebate · 20% / 40% / 60% / 80% / 100% | **Consumed in a merge** · Bank **X** of 1 supply. Pay at 100% after a wave clear. Limit 1 per wave. Cap progress at 100%. Carry fractions between waves and reset on payment. Retirement gives no progress. |
| T10 | **Notch Keeper** · Recruit | Hit per stack · +2% fixed | **Every 6 defeats** · Gain +2% basic damage for every 6 foes this unit defeats. Limit 5 stacks. Count direct primary defeats. The destination keeps its own count on promotion. |
| T11 | **Briar Sense** · Either | Afflicted hit · +12% / +16% / +20% / +24% / +28% | **Target impaired** · Deal **X** basic damage to a slowed / rooted / burning / marked foe. Check status before damage. Several simultaneous conditions still grant this bonus once. |
| T12 | **Copper Trail** · Either · Normal to Rare | Defeats per mark · 9 / 8 / 7 / 6 / 5 | **After a defeat** · Earn 1 shop mark for every **X** foes this unit defeats. Limit 2 marks per chapter. Reset progress and the cap on entering a new chapter. |

## Rare

| ID | Trait and source | Stat and choices | Trigger and effect |
| --- | --- | --- | --- |
| T13 | **Gale Sprint** · Either | Attack speed · +14% / +18% / +22% / +26% / +30% | **After a defeat** · Gain **X** attack speed for 4s. Further defeats refresh the timer. A single carrier can maintain one timer. Defeating multiple foes does not multiply the effect. |
| T14 | **Hot Draw** · Either | Basic hit · +18% / +21% / +24% / +27% / +30% | **While deployed** · Deal **X** basic damage but lose 1 tile of reach. Apply the reach change after equipment. Keep at least 1 tile. |
| T15 | **Last Rampart** · Either | Low gate hit · +20% / +25% / +30% / +35% / +40% | **Gate at 3 hearts or less** · Gain **X** basic damage while the gate is in danger. Check gate health before each attack. Healing above 3 hearts suspends the bonus. |
| T16 | **Patient Flame** · Either | Hit per stack · +2% / +3% / +4% / +5% / +6% | **Every 3 seconds** · Gain **X** basic damage every 3s this wave. Limit 5 stacks. The first stack arrives after 3s. Reset at wave end. |
| T17 | **Empty Chairs** · Either | Hit per vacancy · +4% / +5% / +6% / +7% / +8% | **Wave confirmation** · Gain **X** basic damage per empty post on this road. Limit 2 posts. Count the two other posts on this road once at confirmation. The bench is excluded. |
| T18 | **Moss Stitch** · Either | Defeats to heal · 8 / 7 / 6 / 5 / 4 | **After a defeat** · Restore 1 gate heart after defeating **X** foes in one wave. Once per wave. Reset each wave. Healing caps at 10 hearts and cannot be banked. |
| T19 | **One of a Kind** · Promotion | Solo class hit · +9% / +11% / +13% / +15% / +17% | **Only one of this class** · Gain **X** basic damage and 1 reach if no other deployed ally shares this class. Compare base classes across all nine posts. Grade and branch do not create a new class. |
| T20 | **Gate Watch** · Promotion | Exit damage · +15% / +19% / +23% / +27% / +31% | **Target past tile 9** · Prioritize foes past tile 9 in reach and deal **X** basic damage to them. Among qualifying targets choose the one nearest the gate. Without one, use normal targeting. |
| T21 | **Clockvine** · Promotion | Cooldown cut · 6% / 9% / 12% / 15% / 18% | **Skill or fifth hit** · Reduce active skill cooldowns by **X**. Passive forms shorten every fifth shot interval by that amount. The passive fallback affects the interval following basic hits 5, 10, 15 and so on. |
| T22 | **Clear Chime** · Recruit | Hit per stack · +3% fixed | **Clean bell ring** · Gain +3% basic damage per ring that ends with no escapes. Limit 4 stacks per run. The carrier must be in the ringing column for the full ring. Shielded escapes count. |
| T23 | **Keen Scent** · Either | Priority · 1 foe fixed | **Each basic attack** · Target the foe with the lowest current HP in reach. Break ties by gate distance. This changes target order without adding range. Gate Watch filters eligible targets first. |
| T24 | **Twin Needles** · Promotion | Attack speed · +35% fixed | **While deployed** · Gain +35% attack speed. Basic hits deal 20% less damage. Apply the speed bonus additively. Multiply basic damage by 0.80 before armor. |
| T25 | **Rootbound** · Promotion | Extra reach · +2 fixed | **Wave confirmation** · Gain +2 reach and 12% basic damage. The bell gives no cross-road reach. The carrier stays on its road during a ring. It can move normally between waves. |
| T26 | **Echo Harvest** · Promotion | Time refunded · 12% / 16% / 20% / 24% / 28% | **On a killing hit** · Refund **X** of remaining cooldown per killing cast. Passive forms refund that share of the next shot delay on a defeat. At most one refund per cast or basic hit. A multi-target attack cannot trigger multiple refunds. |
| T27 | **Wide Stance** · Promotion | Basic hit · +32% fixed | **At least one vacancy** · Reserve one empty post on this road for +32% basic damage and 15 armor pierce. Use the nearest empty post with west winning ties. If there is no vacancy the bonus is inactive. Reserved posts stay empty. |

## Legend

| ID | Trait and source | Stat and choices | Trigger and effect |
| --- | --- | --- | --- |
| T28 | **Solstice** · Promotion | Gate split · 5 hearts fixed | **Before every shot** · Above 5 hearts gain 20% basic damage. Otherwise gain 2 reach and 25% attack speed. Choose one state before targeting. Healing across the boundary switches the state back. |
| T29 | **Flood Drill** · Either | Rush damage · +26% / +31% / +36% / +41% / +46% | **Crowded road** · Deal **X** basic damage while at least four foes share the target road. Count active enemies on that road, including Fragments. Recheck on each attack. |
| T30 | **Crown Hunter** · Either | Boss wave hit · +28% / +33% / +38% / +43% / +48% | **Waves 4 / 8 / 12** · Gain **X** basic damage against all foes during a boss wave. Includes summoned foes until the entire boss wave is clear. |
| T31 | **Many Crafts** · Promotion | Training access · 6 books fixed | **Basic training** · Use the basic training items of all six classes. Specialist books keep their class limits. Only equipped items 48 to 53 qualify. Apply their normal levels and conditions. Stone Codex and Volley Folio keep their limits. |

## Reference and scope

I checked the 31 entries in the [Slotbound trait catalogue](https://slotbound.net/traits) for v1.0.5. The reference position in the CSV records the order of its cards within the full list. The count, rarity distribution, recruitment and promotion categories, and five-value or fixed format follow that reference. Bellwood uses original names, badge artwork and tuning.

Bellwood has three ranks, stationary defenders and a shared gate. Gate health and open posts stand in for personal health and fallen allies. Merging replaces feeding a unit to another. Clear Chime rewards a clean bell ring. Flood Drill checks for a crowded road. Many Crafts covers Bellwood’s six basic manuals. The catalogue is available for comparison without purchases, unlocks or random selection.
