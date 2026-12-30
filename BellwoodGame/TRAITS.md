# Bellwood Watch · Unit traits

[Player guide](README.md) · [Trait picker](verification/trait_picker.png) · [Rank 3 promotion](verification/trait_promotion.png) · [Combat inspection](verification/trait_combat.png) · [Test results](tests/acceptance.md)

## Learn a trait

In [Long Watch](LONG_WATCH.md), the training camp also offers promotion. Crown Hunter follows its 18 scheduled boss waves. Chapter counters reset after each of those bosses.

1. Click a unit while planning, then press **B** or choose **Traits** under the equipment slots. Pressing **B** with no selection opens the first defender.
2. Choose a slot and a shield. A star means the unit owns the trait. Dim shields are unavailable in the current slot. You can still inspect their values and see the restriction.
3. Pick one of the displayed values. **Learn for this run** fills an empty slot. A shield can appear only once on a unit. **Back** cancels. **Z** undoes the last planning action before combat.
4. When promoting, choose the branch and use **Choose Trait**. Confirm **Promote + Learn** to spend the donor and give the new rank its shield together. Backing out keeps both units. A promotion keeps the receiver's badges, counters, items and imprints.
5. During combat, click a defender in the left party list to freeze time and inspect shields. The top slots show actual equipped values. Looking at a different value below only previews it. Close the panel to return to battle.

The first shield can be chosen at no cost on a deployed unit. Each promotion adds one distinct shield. A returning player can fill any previously unassigned slot up to the unit's current rank. A unit without traits keeps its earlier combat behavior. There is no automatic assignment to an older save.

**Example.** A rank 3 Briarshot has a 24-point primary hit. Edgewise +7% and Crown Hunter +38% on a boss wave give 24 × 1.45 = **34.8** before armor. Trailing arrows keep their original scaling. Gale Sprint +22% cuts its 0.80 s interval to about 0.66 s for four seconds after a qualifying kill.

## Reading the numbers

- The [unit card](verification/trait_unit.png) shows **OPEN** for the first basic hit, including available opening trait bonuses. Reach and attack interval reflect deployment traits. This estimate excludes enemy defenses, target-dependent abilities, later attacks, dynamic gear bonuses and nearby buffs. Timed skill cooldowns round to the nearest 1/30 second.
- Primary basic bonuses add together before the Twin Needles penalty and armor. Haste adds to other attack speed effects. Direct kills include primary and direct form hits, with a primary-only rule for Notch Keeper. Damage over time, equipment reactions and imprint echoes give no personal trait credit.
- [Absorption](verification/trait_absorb.png) keeps the receiver's rank and grants the usual imprint. In absorption and promotion, the donor's badges leave. Only T07–T09 have consumption benefits. The shield screen tracks banked rewards, ration shots and the shared rescue. Retirement has no consumption bonus. Undo restores pending rewards. Earned marks are added on advancing a cleared wave. The final report ends the run.
- Each chapter lasts four waves. Traits and chapter counters are saved with the run. Mid-battle saves reconstruct the same starting party and replay elapsed combat, including bell timing.
- **Recruit** means the first slot. **Promotion** means rank 2 or 3. **Either** works in any open slot. T07–T09 and T12 require Normal, Advanced or Rare unit grades. Other badges work across the 215 forms subject to their conditions. Badge rarity is separate from unit grade.

## Arena rules

The [Preview table](tests/fixtures/preview_traits.csv), [catalog](game/trait_catalog.gd) and [shield art](art/watch-traits.png) provide the names, rarity, stage, values and artwork. The 31 shields have 119 value choices. Nine are fixed. Preview presents alternatives without a live acquisition economy. Bellwood allows a direct choice, with no price or probability attached to rarity. Most higher percentages are stronger. Smaller kill thresholds trigger sooner.

These are Bellwood arena adaptations. Team health means combined current HP divided by the entire starting party's max HP. There is no gate. Oak Heart and Stay of Leaf protect allies after existing shields. Moss Stitch heals an injured ally. Clear Chime measures allied deaths during the ring. Gate Watch uses the western field boundary at x = 330. Starting rows and groups use deployment thirds for targeting and vacancy checks. Units remain free to move. A reach step is 24 pixels. Seed Purse banks shop marks in place of Preview's supply reward. Many Crafts grants access to the wearer effects of the books, including the Chime Scroll aura. Tide Atlas enhances a form's existing slows and does not give a new slow to a class without one.

## Complete catalog

### Common

| ID | Shield | Slot | Preview values | Live effect |
| --- | --- | --- | --- | --- |
| T01 | Edgewise | Recruit | +5% / +6% / +7% / +8% / +9% | Add to primary basic damage before armor. |
| T02 | Oak Heart | Recruit | 3s / 4s / 5s / 6s / 7s | Block one ordinary hit against a teammate during the opening window. Each carrier can block once while alive. Bosses bypass this. |
| T03 | Quick Quill | Recruit | +3% / +5% / +6% / +7% / +9% | Add attack speed. |
| T04 | Dawn Arrow | Either | +45% / +60% / +75% / +90% / +110% | Increase the first basic hit each wave. |
| T05 | Last Ember | Either | +10% / +14% / +17% / +20% / +25% | Increase basic damage against a sole remaining foe when no arrivals are pending. Summons can turn this off again. |
| T06 | Stay of Leaf | Either | 1s | Once per run across the team, an ordinary fatal hit leaves an ally at 1 HP. Defeat a foe within one second to save them. Another lethal hit still kills. Bosses bypass this. |
| T07 | Trail Ration | Recruit | 1 / 2 / 3 / 4 / 5 | On consumption, give the survivor this many primary shots at +25% in the next fight. Multiple donations add shots. Unused shots expire on clear. |
| T08 | Amber Cache | Recruit | 1 / 2 / 3 / 4 / 5 | Bank these shop marks for the next clear. Only the first qualifying consumption per chapter counts for the whole party. |
| T09 | Seed Purse | Recruit | 20% / 40% / 60% / 80% / 100% | On consumption, bank this fraction of a **shop mark**. Carry fractions forward. Cap at 100%, grant one mark on clear and reset when paid. |
| T10 | Notch Keeper | Recruit | +2% | Add 2% basic damage per six direct primary kills. Cap at 30 kills for +10%. Survives promotion. |
| T11 | Briar Sense | Either | +12% / +16% / +20% / +24% / +28% | Increase basic damage if the target already has slow, root, burn or a damage mark. Count once even with multiple conditions. |
| T12 | Copper Trail | Either | 9 / 8 / 7 / 6 / 5 | Earn one shop mark per listed number of direct kills. Each carrier can earn two per chapter. Reset count and cap on the next chapter. |

### Rare

| ID | Shield | Slot | Preview values | Live effect |
| --- | --- | --- | --- | --- |
| T13 | Gale Sprint | Either | +14% / +18% / +22% / +26% / +30% | Gain attack speed for four seconds after a direct kill. Repeated kills refresh the timer. |
| T14 | Hot Draw | Either | +18% / +21% / +24% / +27% / +30% | Increase basic damage and subtract 24 px of reach after gear, with a 27 px floor. |
| T15 | Last Rampart | Either | +20% / +25% / +30% / +35% / +40% | Increase basic damage at or below 30% party HP. Healing above 30% suspends the bonus. |
| T16 | Patient Flame | Either | +2% / +3% / +4% / +5% / +6% | Increase basic damage every three seconds. Up to five stacks per battle. |
| T17 | Empty Chairs | Either | +4% / +5% / +6% / +7% / +8% | Increase basic damage for each missing ally in the starting row. Count three places per row, up to two missing. |
| T18 | Moss Stitch | Either | 8 / 7 / 6 / 5 / 4 | On reaching the listed direct kills this wave, heal the living ally with the lowest HP percentage for 10% of their max HP. Once per wave. |
| T19 | One of a Kind | Promotion | +9% / +11% / +13% / +15% / +17% | Increase basic damage and add 24 px reach if no other deployed ally shares the base class. Different grades and branches still count. |
| T20 | Gate Watch | Promotion | +15% / +19% / +23% / +27% / +31% | Prioritize visible foes west of x = 330 within reach. Increase basic damage against them. Prefer the westernmost unless Keen Scent applies. |
| T21 | Clockvine | Promotion | 6% / 9% / 12% / 15% / 18% | Shorten timed form cooldowns. With a passive form, shorten the interval after every fifth shot. |
| T22 | Clear Chime | Recruit | +3% | Gain 3% basic damage for completing a full bell ring in your starting group without an allied death during the ring. Max four stacks per run. |
| T23 | Keen Scent | Either | 1 foe | Choose the lowest current HP among visible targets in reach. Break ties westward. Gate Watch narrows the set first when possible. |
| T24 | Twin Needles | Promotion | +35% | Add 35% attack speed. Multiply primary damage by 0.8 after adding damage bonuses. |
| T25 | Rootbound | Promotion | +2 | Add 48 px reach and 12% basic damage. Use normal radial reach instead of the bell's cross-row coverage. |
| T26 | Echo Harvest | Promotion | 12% / 16% / 20% / 24% / 28% | Refund the listed share of the remaining form cooldown on a killing cast. On passive forms shorten the next shot delay on a direct kill. One refund per attack, including multi-target hits. |
| T27 | Wide Stance | Promotion | +32% | Reserve one vacancy in the starting row for +32% basic damage and 15 primary armor pierce. No bonus in a full row. Earlier deployments claim first, favoring the nearest group and then west. |

### Legend

| ID | Shield | Slot | Preview values | Live effect |
| --- | --- | --- | --- | --- |
| T28 | Solstice | Promotion | 5 hearts | Above 50% team HP gain 20% basic damage. At or below 50% gain 48 px reach and 25% attack speed. Healing can switch the state back. |
| T29 | Flood Drill | Either | +26% / +31% / +36% / +41% / +46% | Gain basic damage with four or more live enemies in the target's current row. This includes summons. |
| T30 | Crown Hunter | Either | +28% / +33% / +38% / +43% / +48% | Increase basic damage against all enemies on waves 4, 8 and 12 in every region, including reinforcements. |
| T31 | Many Crafts | Promotion | 6 books | Equip any of the six basic training books, items 48–53. Their levels and conditions still apply. Stone Codex and Volley Folio keep their class restrictions. |
