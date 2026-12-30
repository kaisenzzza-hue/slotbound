# Bellwood Watch

**GAME DESIGN  /  0.2  /  SYSTEMS PROPOSAL**

Three roads lead to one gate. You can see who is coming down each road before you deploy. You have time to change your formation, enough supplies for a handful of units and one bell that can call a column to the aid of its neighbors.

### 01 / The decision at the heart of the game

A fast pack is coming south. A heavily armored group is entering the middle. Do you leave two bows apart to cover both roads, or combine them into a specialist and rely on the bell to cover the gap? The wave preview shows the consequences before you commit.

| Choice | What it changes | Proposed catalogue |
| --- | --- | --- |
| Units | Where damage and control come from | 6 classes, 30 rank and branch entries |
| Items | What a single unit or the gate can do | 15 items in three shop collections |
| Cores | How the whole formation works | 9 team rules in three families |
| Fate Stones | Which optional objective you pursue | 6 challenges with fixed rewards |

**One run** covers 12 waves, with a boss at waves 4, 8 and 12. The gate starts at 10 hearts. Target length is 10 to 15 minutes, including planning. The design supports mouse or touch in landscape.

### What changed

The named cast, paired character bonuses and appearance specifications have been retired. Unit entries describe tactical jobs and upgrades. Any future character art can be designed separately. The location, three roads, bell and gate remain.

**Status.** Both Godot copies are screen studies with sample data. This document proposes future mechanics. None of the balance values have been playtested.

## 02 / From forecast to defense

### Plan with complete information

1. Inspect each road's queue, arrival times, armor, special effects and boss route. Conditional reinforcements have a separate line.
2. Pick any base class for two supplies. Move, merge, equip, retire or promote units. The bench holds three. A full board can combine a new recruit directly with a matching rank 1 unit.
3. Inspect the active core and any available Fate Stone objective. Confirm the formation. An exposed road displays a warning but does not block confirmation.
4. Watch automatic attacks. Ring the bell once, or let the charge expire. Pause and double speed do not affect the rules.
5. Resolve all remaining enemies and reinforcements. Pay out the fixed reward, record objective progress, then open the next forecast.

### Map and timing

All three roads run from tile 0 to tile 12. The west, middle and east posts sit at tiles 3, 6 and 9 on each road. A unit's reach extends both ways, clipped to the road. With reach 4, for example, the middle post covers tiles 2 through 10.

**Bell.** Select a nonempty column and confirm. For five seconds its occupants can attack any road inside their horizontal reach. Each still chooses one primary target. The bell never moves a unit or grants an extra attack.

**Targeting.** Attack as soon as a valid target enters reach. Unless a skill says otherwise, choose the enemy closest to the gate, then the earliest spawn. Switching targets keeps the existing cooldown. Benched units contribute no effects.

**Loss.** Each ordinary escape costs one heart unless specified. Zero hearts or any escaped boss ends the run immediately. Win after wave 12 when no enemies or pending spawns remain.

## 03 / Units and promotion paths

One class has five entries. There is one base, a choice of two rank 2 branches and a rank 3 mastery for each branch. Six classes therefore give 30 entries. These are mechanical states of six classes.

| Class | Base hit / interval / reach | Rank 2 choice A → rank 3 | Rank 2 choice B → rank 3 |
| --- | --- | --- | --- |
| Bow | 8 / 0.8 s / 4. Targets the leader. | Volley hits one trailing target for 50%. Briarshot hits two for 60% each. | Focus adds 1 reach. Farshot adds another 1 and 25% boss damage. |
| Pike | 10 / 0.9 s / 3. Targets the fastest. | Intercept slows runners by 25% for 1 s. Snare roots them for 1 s every third hit instead. | Pursuit deals 25% more to runners. Sprint deals 50% more instead. |
| Ward | 14 / 1.4 s / 3. Breaks 10 armor points for 3 s. | Fracture breaks 25 points instead. Shatter removes all armor for 4 s. | Tremor hits neighbors within 1 tile for 40%. Quake also applies the base break to them. |
| Spark | 10 / 1.5 s / 4. Splash deals 50% within 1 tile. | Burst expands splash to 1.5 tiles. Bloom expands it to 2. | Cinder burns the primary for 2 per second for 3 s. Wildfire also burns splash targets. |
| Tide | 6 / 1 s / 4. Slows by 30% for 2 s. | Frost slows by 40%. Winter slows by 50% for 3 s. | Ripple spreads the slow within 1 tile. Flood extends that to 2 tiles. |
| Bell | 5 / 0.7 s / 4. Other units in its column attack 10% faster. | Cadence increases the aura to 15%. March raises it to 25%. | Signal marks the target for 10% extra damage for 2 s. Beacon raises this to 20%. |

**Merge.** Combine two matching rank 1 units to pick a branch. Combine two rank 2 units of the same class, even on different branches, to keep the destination branch and gain its mastery. Rank multipliers are 1, 1.75 and 3. Four base copies make a rank 3 unit. The preview shows any branch being lost.

**Example.** Two separate bows deal 16 per volley to primary targets. A merged Volley bow deals 14 to the first and 7 to a second if available. Separate bows cover more ground. The merged bow excels against a line.

## 04 / Items and the supply post

The shop uses marks, a separate currency from recruitment supplies. Open any of three collections between waves. Five cards fit the shelf. Select a card to read its effect and price. Confirm a purchase separately. Inventory is fixed and visible.

| Collection | Item | Marks | Effect |
| --- | --- | --- | --- |
| Field | Jay Feather | 3 | Equipped Bow gains 1 reach. |
| Field | Brass Bell | 7 | Ringing the wearer's column adds 2 seconds. |
| Field | Leaf Guard | 2 | While deployed, prevent the next heart of damage, then consume. |
| Field | Rose Tonic | 4 | Consume in planning to restore 1 missing heart. |
| Field | Field Notes | 2 | Wearer's first hit per wave marks for 10% for 3 s. |
| Workshop | Split Shaft | 4 | Secondary hits gain 10 percentage points of damage. |
| Workshop | Stone File | 3 | Wearer's hits ignore 15 armor points. |
| Workshop | River Glass | 4 | Slows applied by this unit last 1 second longer. |
| Workshop | Short Fuse | 5 | Every fourth primary hit adds 6 damage before armor. |
| Workshop | Signal Flag | 3 | Wearer gains 25% attack speed during its column's ring. |
| Archive | Brass Compass | 4 | Prioritize the fastest enemy in reach. |
| Archive | Gate Key | 4 | Wearer deals 30% more damage beyond tile 9. |
| Archive | Ash Seal | 5 | Wearer's burn ticks deal 2 additional damage. |
| Archive | Stillwater Ink | 4 | Wearer's attacks deal 20% more to slowed targets. |
| Archive | Dawn Lens | 6 | First attack per wave hits twice if the target survives. |

### Inventory rules

Eight spaces hold unequipped items. Each unit has three equipment slots. Own at most one copy of each item. Sold or consumed items return to stock. Equipment moves freely in planning. A full pouch blocks actions that would overflow it. Preview the resulting loadout before merging or retiring. Sell for half price rounded down. Undo planning actions until the wave starts.

## 05 / Cores and formation rules

A core changes the way the formation fights. Take one free core from any family after wave 2. After wave 6, take a second from another family. After wave 10, optionally replace either core with a legal choice. No core needs an equipment slot.

| Family | Core | Formation rule |
| --- | --- | --- |
| Road | Long Bridge | Occupied west posts gain 1 reach toward the gate. |
| Road | Last Crossing | East posts deal 25% more damage against enemies past tile 9. |
| Road | Open Channel | A road with exactly two occupied posts gives both units 15% attack speed. |
| Bell | Second Echo | For the final 2 seconds of a ring, the chosen column deals 30% more damage. |
| Bell | Relay | When the ring ends, the column immediately east gains cross-road reach for 2 seconds. East wraps to west. |
| Bell | Quiet Hour | Before the bell rings, all units deal 10% more damage. Lost for the rest of the wave on use. |
| Team | Mixed Line | A column with three distinct classes grants its occupants 15% damage. |
| Team | Apprentices | Each rank 1 unit sharing a column with a rank 3 unit gains 25% attack speed. |
| Team | Cold Front | Slowed targets take 15% more damage from all non-Tide units. |

### Two formations worth comparing

**Spread defense.** Open Channel and Quiet Hour favor six units, two on each road. You gain speed and opening damage. A third defender on one road removes the speed bonus there.

**Concentrated defense.** Mixed Line and Relay reward a central column of three classes. Ring the middle so it covers the crossing, then let the east column catch escapes. Leave the east empty and the relay is wasted.

**UI.** Show the two core sockets beside the formation summary. Highlight benefiting posts when hovering a core. Show a dimmed icon and a written reason when no units qualify.

## 06 / Fate Stones and objectives

Choose one of two visible objectives before each four-wave chapter. Skipping is allowed. Rewards are fixed and previewed before commitment. An unfinished objective expires at chapter end. Failure costs no hearts or resources.

| Waves | Stone | Objective | Reward on completion |
| --- | --- | --- | --- |
| 1 to 4 | Flint | Finish two waves with all three roads staffed at the start. | Gain 2 shop marks. |
| 1 to 4 | Amber | Enter a wave with two different rank 2 classes. | Add one rank 1 unit of your choice. |
| 5 to 8 | Slate | Defeat two armored enemies after reducing their armor. | Gain 4 shop marks. |
| 5 to 8 | Pearl | Defeat six enemies while they are slowed. | Restore 2 hearts up to the cap. At full health take 2 marks instead. |
| 9 to 12 | Garnet | Clear wave 9 or 10 without an escape. | Prevent the next 2 hearts of ordinary escape damage. |
| 9 to 12 | Opal | Start wave 9 or 10 with three different classes in one column. | Add 2 seconds to the next bell activation. |

### Resolution rules

Check start conditions only at confirmation. Count defeats after resolving the hit, using the target's status immediately before damage. Record a no-escape clear even if the player never used the bell. A shield that absorbs damage does not erase an escape.

Award each objective once at the end of the qualifying wave. New units wait in a claim panel if the bench is full. They grant no benefit until placed. The player may decline. Rewards earned while defeating a chapter boss carry into the next chapter.

**UI example.** Pearl shows progress as “4 of 6 slowed enemies defeated”. The objective panel lists the remaining waves and exact reward. A completed card switches to a check mark and a text label.

## 07 / Economy and combat order

### Two separate budgets

| Milestone | Supplies | Shop marks |
| --- | --- | --- |
| Opening | 6 | 3 |
| After waves 1 to 11 | 2 per clear | 2 per clear |
| Extra after waves 4 and 8 | 2 per boss | 3 per boss |
| Before wave 12, excluding objectives | 32 total | 31 total |

Recruitment always costs 2 supplies. A full run funds 16 base copies before challenge rewards. Retire for 2, 4 or 8 supplies at ranks 1, 2 or 3. This recovers existing value. Free recruits have no resale value. Merging preserves the sum of paid costs. No reward depends on the number of enemies spawned.

### Worked opening

- **Wave 1.** Spend six supplies on Bow, Ward and Pike. Put one at each middle post. Pick Flint. Buy Jay Feather for the Bow with the three starting marks.
- **Wave 2.** Add a Bow. Leave the two bows apart to cover the runners. Holding three roads for both waves earns two bonus marks. You now have six marks and may choose your first core.
- **Wave 3.** Select Quiet Hour. Add a second Ward. Combine the Wards into Fracture on the armored road. Equip Stone File for three marks. Its first hit ignores 15 of 40 armor points, then Fracture reduces armor by 25 for later hits.
- **Wave 4.** Add a third Bow. Merge two bows into Focus and retain the third for another road. Six copies now occupy four posts. Decide whether to keep the opening damage bonus or ring when the boss sheds its armor.

### Combat rules

Base interval divides by one plus the total attack-speed bonus. Only the strongest aura, slow, burn or mark applies. Add other speed bonuses. Multiply damage by rank, skill, distinct bonuses and mark, then apply armor remaining after break and personal penetration. Clamp armor to 0 to 90%. Keep fractional damage. Apply new effects after hits.

Splash and piercing stay on the target road and never trigger another splash or pierce. Burns tick once per second and ignore armor. A runner has a base speed of at least 1.4 tiles per second. Bosses halve slows and ignore roots.

## 08 / Enemies and encounters

Opposition uses functional threat labels. HP and speed remain fixed throughout the proposed run. A standard escape costs one heart.

| Threat | HP / speed | Rule and counter |
| --- | --- | --- |
| Marcher | 24 / 1.0 | Advances steadily. Use the middle post for sustained fire. |
| Runner | 18 / 1.8 | Outpaces slow attacks. Intercept with Pike or Tide. |
| Armor | 72 / 0.7 | 40% armor. Costs 2 hearts. Break its armor early. |
| Splitter | 36 / 0.9 | Defeat creates two Fragments at the same point. Use splash. An escape creates none. |
| Fragment | 9 / 1.5 | Each can escape separately. Cover the exit. |
| Support | 40 / 0.8 | Every 3 s heals the most injured ordinary ally within 2 tiles by 12. Cannot heal itself or bosses. |
| Burrow | 44 / 1.1 | Untargetable from tile 3 up to tile 7. Existing burns continue. Attack near the exit. |
| Charge | 120 / 0.6 | Doubles speed at half health. Costs 3 hearts. Reserve the bell. |

### Boss rules

**Wave 4 / Breakpoint.** North, 200 HP, speed 0.65. Starts with 40% armor and sheds it at tile 5. Stops there for 2 seconds. Mark the break point in the preview.

**Wave 8 / Crossing.** Middle, 420 HP, speed 0.7. Switch north at tile 4 and south at tile 8. Pause for 1 second before each switch. Show both destinations and preserve active effects.

**Wave 12 / Siege.** Middle, 900 HP, speed 0.55. At 70% and 35% HP, stop for 2 seconds and summon a Runner at each outer entrance. Each threshold fires once. Surviving reinforcements must be defeated or resolved even if the boss falls first.

## 09 / Twelve-wave encounter sheet

The first group enters each road at zero seconds. Members of a group enter one second apart. A slash starts the next group three seconds after the previous group's final entry. Conditional spawns are additional.

| Wave | North | Middle | South |
| --- | --- | --- | --- |
| 1 | 2 Marchers | 2 Marchers | 2 Marchers |
| 2 | 2 Runners | 3 Marchers | 2 Marchers |
| 3 | 1 Armor | 3 Marchers | 2 Runners |
| 4 | Breakpoint | 2 Marchers | 2 Runners |
| 5 | 2 Splitters | 1 Armor / 2 Marchers | 3 Runners |
| 6 | 1 Armor / 1 Support | 2 Splitters | 1 Burrow / 2 Marchers |
| 7 | 4 Runners / 1 Marcher | 1 Charge | 2 Splitters |
| 8 | 2 Marchers | Crossing | 2 Runners / 1 Marcher |
| 9 | 2 Burrows | 2 Armor / 1 Support | 3 Splitters |
| 10 | 1 Charge / 3 Runners | 2 Splitters / 1 Support | 2 Burrows / 2 Marchers |
| 11 | 2 Armor / 1 Support | 2 Charges | 4 Runners / 2 Splitters |
| 12 | 2 Splitters / 2 Marchers | Siege | 1 Armor / 2 Runners |

### Objectives to check in testing

- Verify Flint and Amber are each affordable by wave 4. Check that the player sees the trade between keeping roads covered and merging.
- Waves 5 and 6 supply the two armor targets for Slate. Pearl counts Fragments only if they independently receive a slow.
- Compare the two core combinations on the same waves. Record gate damage, bell timing and which posts actually benefit.
- The final forecast has nine scheduled enemies and up to eight additional threats. Confirm the count and defeat conditions remain clear.

## 10 / Screens and reference review

### Screen contract

**Title.** Keep the camp, Bellwood wordmark and preview links. Leave character positions open. Do not display an unimplemented Start Game action.

**Road.** Keep a compact HUD, left roster and bench, framed road, right navigation and bottom item strip. Numbered positions distinguish allies and threats without portraits. The proposed game adds previews for waves, core benefits and objective progress.

**Supply post.** Replace the road with shelves, stock sign, five cards, prices and an inspection panel. The screen study only inspects the Field collection. Collection tabs, purchase confirmation and selling belong to later gameplay work.

**Unit.** Show class, rank, branch, attack values and three equipment spaces. The sample Bow has two occupied slots and one empty slot. Future versions should show the merge result and lost coverage before confirmation.

### Reference audit

Reviewed the public fan wiki's four category indexes for version 1.0.5. Counts below describe the reference. Bellwood uses its own smaller catalogue and direct selection rules. No individual character or item art is specified.

- [Units](https://slotbound.net/units) lists 155 entries across six main classes with 25 each and a separate five-entry group. Bellwood uses class branches without a named cast.
- [Items](https://slotbound.net/items) reports 63 items, including 55 battle and 8 training items. The visible list yielded 62 named cards in groups of 24, 19, 10 and 9. The discrepancy is unresolved.
- [Cores](https://slotbound.net/cores) lists 48 entries grouped 16, 16, 11 and 5. Bellwood uses formation rules that can be inspected before deployment.
- [Fate Stones](https://slotbound.net/fate-stones) lists 15 stones grouped 4, 4, 4 and 3. Bellwood ties each objective to a fixed, visible reward.

**Review boundary.** These observations cover the community indexes. Individual entries have not been checked against the released game. New runs reset units, equipment, cores, objectives and resources. All quantities and timing remain provisional.
