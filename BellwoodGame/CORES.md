# Bellwood Watch · Cores and chapter objectives

[Player guide](README.md) · [Core selection](verification/cores.png) · [Bell in combat](verification/ring.png) · [Fate Stones](verification/fate.png)

## Build a formation

1. In preparation click **Cores** or press **C**. All 48 profiles are visible from wave 1. Pick a socket, filter by family or rarity and click an icon. A star means equipped. The white frame is your selection. Read the effect, then use **Equip**. Back and the ring preview buttons do not commit anything.
2. After clearing waves **2** and **6**, fill a free socket. Choose different families. At wave **11**, you can replace either core once. You may defer any of these decisions. **Z** undoes the latest planning change. Starting combat commits it.
3. The map shows your deployed allies. Mint dots qualify for the position or class requirement. An idle core can still be equipped. Check the text for the required attack, status or time. A dim icon means nobody currently qualifies in this preview. Try another ring group or move an ally.
4. On the field, hover either socket to highlight eligible units. Drag a reserve or a unit over legal ground to preview the resulting counts. For Bell bonuses the strip assumes the most populated starting group, favoring middle on a tie. The panel lets you inspect any of the three. Only your combat input chooses the actual ring.

**Rarity** is fixed. The catalog has 16 Common, 16 Uncommon, 11 Rare and 5 Legendary cores, with 16 each in Road, Bell and Team. White, green, blue and gold rims indicate those grades. Each has one authored effect. There is no extra rarity multiplier, random unlock cost, item-slot use or level ladder.

## How positions work

The deployable rectangle runs from (237, 143) to (514, 269). You still drag freely and leave 30 pixels between centers. The game evaluates starting positions once when you press **Fight**. Allies keep their membership as they move, and a partner falling does not recalculate formation bonuses. An actual joint attack such as Forge Pact needs a living partner.

| Preview term | Arena rule |
| --- | --- |
| Post | A deployed unit. Reserve units never count. |
| Road or row | Upper, middle or lower third of the grass, split at y = 185 and 227. A foe uses its current y when an effect checks its row. |
| Column or group | West, middle or east third of starting positions. For integer positions the boundaries are x = 330 and 422. |
| Full | At least three units. A pair specified as exactly two stops qualifying at three. |
| Ends, corner, center | West and east in a row, an outer group in an outer row, or the intersection of both middle thirds. |
| Tile | 30 pixels for core distance and splash. Long Bridge grants radial reach. Last Crossing checks x > 460 on the enemy side. |
| Cross-road coverage | Ignore vertical distance inside the attacker's horizontal reach. Normal range is circular. The ring grants neither a teleport nor a free attack. |

These are measurement regions for bonuses. Units never snap to posts or follow fixed paths. The army must eliminate the wave before it falls or time runs out.

## Recruitment and ringing

**On a miss**, click a **Down** button or press **1–3**. Once per wave, one column can rotate down one place, with the last symbol wrapping to the top. A nudge uses no supplies and draws no new symbols. It only acts on the latest missed pull in this preparation. The game checks all eight lines again and grants one reserve per line. A paying result cannot be shifted again.

**Core credit.** The first paid miss of the wave with a qualifying socket grants the [next pull free](verification/discount.png), even at zero supplies. One eligible deployed unit suffices, considering any possible occupied ringing group. Enemy and timing conditions are checked later in combat. A nudge preserves the earned credit. The credit expires on advancing and cannot grant another credit. A normal pull costs one fictional supply total. Core choice and nudge do not change the random stream.

**In combat**, click West, Mid or East under the roster, or press **1–3**. The W/M/E letters show starting membership. Hover a button to see the group. Ring once per wave, even without a core or Bell unit. Choose a group with a living member while the fight is running. A gold circle shows extended coverage. A ring lasts five simulated seconds. Roundelay and Opal add to its duration. **Fired** means the condition has been met at least once, including passive stat changes. It is not a damage counter.

- Core percentage bonuses to a basic hit add together, then multiply the primary after class and equipment modifiers. Speed bonuses add to haste. Pierce adds to armor bypass. Armor break, slow and damage marks use the strongest active magnitude of each kind. Bosses ignore roots and halve slows.
- Extra strikes, pierces and splashes use the form's hit before equipment. Reactions do not generate further repeats, Seed Burst or Sporesong cascades. Counters belong to the attacker unless the effect names the whole formation. A group-wide effect uses the starting group count.
- Torch Song has its own three one-second ticks, independent of Spark burn. Sporesong converts the remaining burn into immediate burn damage. Forge Pact checks the other class's current target. Bramble March takes the first qualifying row and up to four visible enemies in spawn order once per wave.
- Progress, choices, undo, pending rewards, nudge and credit are saved in the existing run file. The bell group and exact activation step are replayed when loading mid-battle. Combat resumes paused.

## All 48 live effects

IDs are the one-based numbers on the core panel. [Preview source records](tests/fixtures/preview_cores.csv) include the original text. [Arena rules](arena/core_effects.gd) apply the following adaptations.

| ID | Core | Family | Rarity | Effect |
| --- | --- | --- | --- | --- |
| 1 | Long Bridge | Road | Common | West starters gain 30 px reach in all directions. |
| 2 | Last Crossing | Road | Uncommon | East starters deal 25% more damage beyond x 460 on the enemy side. |
| 3 | Open Channel | Road | Common | Exactly two in a row attack 15% faster. |
| 4 | Second Echo | Bell | Uncommon | Ringing group deals 30% more damage in the last 2s of the ring. |
| 5 | Relay | Bell | Rare | Next group east gains vertical coverage for 2s after the ring. East wraps west. |
| 6 | Quiet Hour | Bell | Common | All units deal 10% more damage before the ring. |
| 7 | Mixed Line | Team | Uncommon | Three different classes in a group give that group 15% more damage. |
| 8 | Apprentices | Team | Uncommon | Rank 1 units in a rank 3 ally's group attack 25% faster. |
| 9 | Cold Front | Team | Common | Non-Tide units deal 15% more damage to slowed foes. |
| 10 | Ridge Fire | Road | Common | Each fourth hit by a unit in a full row splashes 35% within 30 px. |
| 11 | Trail Lantern | Road | Common | Middle starters reveal burrowers in their row for 3s on first hide. |
| 12 | Briar Turn | Road | Common | East starters slow each runner by 30% for 2s on first contact. |
| 13 | Ford Stone | Road | Common | A lone unit in a row ignores 12 armor. |
| 14 | Twin Pines | Road | Uncommon | West and east starters in the same row attack 22% faster. |
| 15 | Arch Keeper | Road | Uncommon | A middle starter with both ends of its row occupied gains 30 px reach. |
| 16 | Timber Run | Road | Uncommon | After a kill the next west starter hit pierces two foes behind for 65%. |
| 17 | Rising Mist | Road | Uncommon | Top and bottom starters deal 18% more damage to foes below half HP. |
| 18 | Thorn Bend | Road | Rare | Corner starters root the first runner hit for 1.5s. Cooldown 5s. |
| 19 | Mill Wheel | Road | Rare | Every 9s central starters gain 60 px reach and vertical coverage for 4s. |
| 20 | Clover Ford | Road | Rare | West and east starters in one row deal 32% more damage if the middle is empty. |
| 21 | Sun Causeway | Road | Legendary | Each fifth hit by a unit in a full row deals 40% more and ignores all armor. |
| 22 | Bramble March | Road | Legendary | Once per wave when four foes share a row with west and middle starters each of those starters hits four for 120%. |
| 23 | Double Chime | Bell | Common | Each ringing unit repeats its first ring hit for 45%. |
| 24 | Still Brass | Bell | Common | Units outside the ringing group attack 12% faster during the ring. |
| 25 | Reed Spring | Bell | Common | Each ringing unit slows its first victim by 35% for 2s. |
| 26 | Twin Hammers | Bell | Common | Two or more units ringing together deal 16% more damage during the ring. |
| 27 | Aftertone | Bell | Uncommon | Ringing units attack 26% faster for 4s after the ring. |
| 28 | Torch Song | Bell | Uncommon | Each foe first hit by the ringing group burns for 5 damage per second for 3s. |
| 29 | Roundelay | Bell | Uncommon | Ring lasts 1.5s longer with three or more starters in the chosen group. |
| 30 | Gilt Note | Bell | Uncommon | Each ringing unit marks its first victim for 20% extra damage for 4s. |
| 31 | Beacon Wick | Bell | Rare | Reveal all burrowers for 5s from ring start. |
| 32 | Iron Peal | Bell | Rare | Ringing hits break 35 armor for 4s. Repeated hits refresh it. |
| 33 | Ash Chorus | Bell | Rare | During the ring hits by ringing units on burning foes splash 70% within 60 px. |
| 34 | Shell Choir | Bell | Legendary | Ringing group regains vertical coverage for 3s after a 2s pause. |
| 35 | Crown Toll | Bell | Legendary | First 4s of ring give ringing units 50% speed and 20 armor pierce. |
| 36 | Mirror Bud | Team | Common | Same-class partners in one row attack 14% faster. |
| 37 | Scout Pact | Team | Common | Rank 1 units deal 8% more basic damage. |
| 38 | Root School | Team | Common | Units with a Ward ally in their row ignore 10 armor. |
| 39 | Old Oak | Team | Common | Rank 3 starters gain 30 px reach. |
| 40 | Seed Circle | Team | Uncommon | Units with a Tide ally in their group attack 18% faster against slowed foes. |
| 41 | Sixth Verse | Team | Uncommon | Every sixth basic hit repeats for 85%. |
| 42 | Amber Reserve | Team | Uncommon | A lone starter in a group deals 24% more damage to armored foes. |
| 43 | Sporesong | Team | Uncommon | Spark kills transfer 60% of pending burn damage to the nearest foe in the victim's row. |
| 44 | First Light | Team | Rare | Each unit gains 45% damage and 15 pierce on its first hit of the wave. |
| 45 | Forge Pact | Team | Rare | Bow and Pike in one row deal 28% more when both focus the same foe. |
| 46 | Wick Keeper | Team | Rare | Units with a Bell ally in their group repeat basic hits for 20%. |
| 47 | Seed Burst | Team | Rare | Each third kill by a unit in a full group splashes 90% within 60 px. |
| 48 | Wild Concord | Team | Legendary | With Bow, Pike, Ward, Spark, Tide and Bell deployed, every ally gains 30% damage and 10 pierce. |

## Fate Stones

Click **Fate** or press **T** before the first fight of waves **1, 5 and 9**. Click one of the five rows to track it, or start the chapter without a selection. You can change it before the chapter's first fight. Progress is checked on victory, and earned rewards apply on advancing. Deadlines include the named wave. Incomplete objectives expire without penalty.

**Twinseed and Moonstone** place allies on clear ground when you advance. The game keeps your existing formation and checks the new wave's command limit, including up to two shared guest positions. Any remaining ally goes to the end of the reserve. Older reserves keep their order.

The **Gift** tab holds choices across chapters, oldest first. For Amber, Ironwood and Night Atlas, select a class or branch, then drag the new ally into position. These choices use the same two guest positions. When both are occupied, the choice waits. Moss Eye waits for space in your pouch. Its choices start with Jay Feather, Stone File and Field Notes, skipping owned items and filling gaps with other Common items in catalog order.

| Chapter | Stone | Rarity | By wave | Objective | Reward |
| --- | --- | --- | --- | --- | --- |
| First Watch | Amber | Uncommon | 4 | Start with two different rank 2 classes. | Choose a rank 1 recruit |
| First Watch | Flint | Common | 4 | Win twice starting with allies in all three rows. | 2 marks |
| First Watch | Moss Eye | Common | 4 | Start with three different classes. | Pick one of three Common items |
| First Watch | Skyglass | Common | 4 | Kill three Fleetfins east of the field midpoint. | 20% more attack speed next wave |
| First Watch | Twinseed | Common | 4 | Start with the same class in two different rows. | Two rank 1 Bows join automatically |
| River Bend | Ironwood | Uncommon | 8 | Start two waves with at least two rank 2 units. | Choose a rank 2 branch |
| River Bend | Moonstone | Uncommon | 8 | Kill four fragments east of x 330. | Special Moth joins automatically and grants scouting near allies |
| River Bend | Pearl | Rare | 8 | Kill six slowed enemies. | Restore up to 2 hearts, or 2 marks at full health |
| River Bend | Slate | Uncommon | 8 | Kill two Ironcaps while an armor break is active. | 4 marks |
| River Bend | Starfield | Rare | 8 | Kill a foe in each row during one bell ring. | 3 supplies and 3 marks |
| Last Light | Dusk Shard | Legendary | 10 | Kill three burrowers east of x 330. | 60 px more reach in wave 12 |
| Last Light | Garnet | Rare | 10 | Clear wave 9 or 10 with no allies down. | Block two ordinary hits next wave |
| Last Light | Night Atlas | Legendary | 11 | Start with Bow, Pike, Ward, Spark, Tide and Bell. | Choose a rank 3 mastery |
| Last Light | Opal | Rare | 10 | Start with three classes in one group. | Next ring lasts 2s longer |
| Last Light | Sun Crown | Legendary | 11 | Win two waves in a row with no allies down. | 30% extra damage to the wave 12 boss in any region |

Skyglass, Moonstone, Slate and Dusk Shard require enemies from **Watch**. Open [Enemy Scout](ENEMIES.md) with **F** before combat and confirm **Use Watch Waves** if you are elsewhere. Check the arrival list before each deadline. Piplets appear when Podmothers fall.

A clean clear means every ally survived. For Skyglass the midpoint is x = 408. Slate needs an active break on an Ironcap. Personal pierce alone does not count. Starfield needs distinct rows of death during one initial ring, excluding Relay and reprise. Garnet blocks the next wave's first two ordinary hits, with boss attacks bypassing it. Pearl heals Classic hearts up to five. Starting at four gives one heart and no marks. Starting at five gives two marks instead.

Moonstone awards a rank 1 [Special Moth](ROSTER.md#promotion-paths). For the rest of the run, its separate scouting benefit reveals hidden foes within 30 pixels of any living ally, even if the Moth has to wait in reserve. Moth has its own promotion paths and gives Pollen Pin. Wild Concord and Night Atlas still require the six main classes.

## Reference boundary

The supplied tutorial observations describe free dragging and cross-class absorption. The eight-line and once-per-wave nudge claims come from the supplied community guide account. The trailer suggested a change to the next spin's cost after a loss. Here a loss for credit purposes means a paid reel miss. The rotation direction, miss-only timing, credit rules, unrestricted catalog, positional thresholds and objective conversions are Bellwood choices. The milestone timing, family limits, core stats and objective catalog come from Bellwood's proposal and Preview. These rules have not been verified against a released Slotbound build.
