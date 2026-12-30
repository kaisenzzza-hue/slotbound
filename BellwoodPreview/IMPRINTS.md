# Bellwood Watch · Imprints

[Illustrated catalogue](source-art/imprint-guide.png) · [Level data](source-art/imprints.csv) · [LibreSprite sheet](source-art/watch-imprints.ase) · [Preview records](ui/imprint_catalog.gd)

An imprint is a passive bonus a defender can carry. A seal's **row** shows its rarity and its **column** identifies the family that offers it. The Special row has one Moth seal. All 31 can be previewed on the same Bow so the effects are easy to compare.

## Inspect a seal

1. Open **8 → Imprints**. Pick a seal, then select I through V. The highlighted value replaces the corresponding number in the description. The star marks U1's current sample.
2. Select **Preview on U1**, then **Close**. Press **4** to inspect the imprint between Merge Preview and the three equipment slots. Click it to return. **Clear U1** leaves an empty imprint slot. Double Nock I is the initial example.
3. In **Unit Collection**, choose a grade, class and form. The Imprint link shows that family's capacity and opens its source seal at level I. A level choice stays selected when comparing seals in the grid.

The study keeps one example in memory. No attacks, donations, merges, stat changes, spending or saves occur. The stat panel shows the base unit. The numbers below are design targets for future balance testing.

## Capacity and upgrades

| Source rarity | Original seals | Slots on a recipient | Family rule |
| --- | ---: | ---: | --- |
| Normal | 6 | 1 | Bow, Pike, Ward, Spark, Tide, Bell |
| Advanced | 6 | 2 | Same six classes |
| Rare | 6 | 3 | Same six classes |
| Legendary | 6 | 4 | Same six classes |
| Rainbow | 6 | 5 | Same six classes |
| Mythic and Secret | 0 additional | 5 | Use the Rainbow seal for the same class |
| Special | 1 | 3 | Moth supplies Pollen Pin |

Each of the 43 families keeps one source seal through all five forms. Any class can carry a seal. A repeat raises its level by one, up to V. It occupies one slot at every level. With no room left, the proposed choice is to replace a seal or decline. Promotion retains the destination's seals. Equipment, pouch, core and Fate Stone spaces remain separate.

**Example.** A Pike carrying Double Nock III follows every third basic hit with 55% of a hit on the same foe. At 20 base damage this adds 11 damage before armor. It takes one slot. Its own source seal at Normal grade is still Thorn Line.

## Reading the numbers

- **Power** uses the carrier's basic hit before armor. A percentage of damage dealt uses the resolved hit instead. Apply armor to new hits once. An echo of damage already resolved does not pay armor twice. Secondary effects never trigger another imprint.
- Count primary hits or personal defeats per wave unless a row gives a different window. A missed target does not advance the count. A lead foe is the target closest to the gate. Nearby targets stay on the same road unless the effect names other roads.
- The carrier must be deployed. A ring condition applies to a carrier in the ringing column. The strongest simultaneous slow, burn, healing penalty or armor break applies. Bosses halve slows and ignore roots, displacement and instant finishes. A shield or heal cannot save a fatal escape.
- Values in bold show the part that changes. Sap Tithe needs fewer defeats at higher levels. Its chapter counter resets on a chapter change. Gate healing stops at ten hearts.

### Normal

| Imprint | Source | Trigger | Stat at I / II / III / IV / V | Effect at level I |
| --- | --- | --- | --- | --- |
| **Double Nock** | Bow | Every third hit | Echo damage · 30% / 40% / 55% / 70% / 90% | Fire a second arrow at the same foe for **30%** of a basic hit. |
| **Thorn Line** | Pike | Every basic hit | Piercing hit · 25% / 32% / 40% / 50% / 65% | Strike one foe directly behind the target for **25%** of a basic hit. |
| **Knot Mallet** | Ward | Every other hit | Heavy hit · 20% / 28% / 36% / 44% / 55% | Add **20%** damage to the second hit in each pair against one foe. |
| **Coal Skip** | Spark | Every basic hit | Ember spread · 18% / 24% / 30% / 36% / 45% | Scatter **18%** of damage dealt to the nearest other foe within 2 tiles. |
| **Rising Brook** | Tide | After a defeat | Next hit · 50% / 70% / 90% / 120% / 150% | Add **50%** damage to the next basic hit this wave. Holds one charge. |
| **Drumroll** | Bell | Repeated hits | Speed per stack · 3% / 4% / 5% / 6% / 7% | Gain **3%** attack speed per hit on one foe. Four stacks. Reset on switch. |

### Advanced

| Imprint | Source | Trigger | Stat at I / II / III / IV / V | Effect at level I |
| --- | --- | --- | --- | --- |
| **Dust Veil** | Bow | Every third hit | Healing blocked · 30% / 45% / 60% / 75% / 100% | Cut healing received by **30%** for 3s. Reapplying refreshes the timer. |
| **Bramble Hook** | Pike | Every fourth hit | Push distance · 0.4 tiles / 0.6 tiles / 0.8 tiles / 1.0 tiles / 1.2 tiles | Push an ordinary foe back **0.4 tiles**. Stop at the road entrance. |
| **Stump Lock** | Ward | Every fifth hit | Root time · 0.4s / 0.55s / 0.7s / 0.85s / 1.0s | Root the target for **0.4s**. Bosses keep moving. |
| **Nettle Ink** | Spark | Every third hit | Burn per tick · 2 HP / 3 HP / 4 HP / 5 HP / 7 HP | Burn the target for **2 HP** each second for 3s. Ignores armor. |
| **Shell Pool** | Tide | First bell ring | Shield duration · 2s / 3s / 4s / 5s / 6s | Shield the gate for **2s**. Block 1 heart of ordinary escape damage once. |
| **Sap Tithe** | Bell | Personal defeats | Defeats needed · 12 / 10 / 9 / 8 / 6 | After **12** defeats in a chapter restore 1 gate heart. Once per chapter. |

### Rare

| Imprint | Source | Trigger | Stat at I / II / III / IV / V | Effect at level I |
| --- | --- | --- | --- | --- |
| **Reed Arc** | Bow | Every fourth hit | Chain damage · 20% / 27% / 34% / 42% / 50% | Jump to two more foes within 2 tiles per jump for **20%** of a basic hit each. |
| **Wolf Whistle** | Pike | First hit per foe | Retreat time · 0.4s / 0.55s / 0.7s / 0.85s / 1.0s | Turn an ordinary foe toward the entrance for **0.4s** at its current speed. |
| **Burst Husk** | Ward | After a defeat | Blast damage · 60% / 80% / 100% / 125% / 150% | Hit other foes within 1.5 tiles for **60%** of a basic hit at the defeat point. |
| **Cold Cinder** | Spark | Every third hit | Slow · 20% / 25% / 30% / 35% / 40% | Slow the target and foes within 1 tile by **20%** for 2s. |
| **High Water** | Tide | First foe past tile 6 | Damage bonus · 15% / 22% / 29% / 36% / 45% | Gain 2 reach and **15%** damage for 4s. Once per wave. |
| **Last Toll** | Bell | After a basic hit | Health cutoff · 6% / 8% / 10% / 12% / 15% | Finish an ordinary foe at or below **6%** of its maximum HP. |

### Legendary

| Imprint | Source | Trigger | Stat at I / II / III / IV / V | Effect at level I |
| --- | --- | --- | --- | --- |
| **Kite Fall** | Bow | Every sixth hit | Landing damage · 90% / 110% / 130% / 155% / 180% | Root an ordinary foe for 1s. On release hit its area within 1 tile for **90%** power. |
| **Glass Twin** | Pike | First hit per foe | Echo share · 10% / 14% / 18% / 22% / 26% | For 3s repeat **10%** of each basic hit dealt to that foe by another post. |
| **Fault Ring** | Ward | When the bell rings | Pulse damage · 50% / 65% / 80% / 95% / 115% | Hit each road leader for **50%** power. Root ordinary targets for 0.5s. |
| **Star Shower** | Spark | Every fifth hit | Impact damage · 80% / 100% / 120% / 140% / 165% | Strike up to three foes near the target within 2 tiles for **80%** of a basic hit. |
| **Spring Back** | Tide | First gate damage | Return boost · 20% / 30% / 40% / 50% / 60% | Restore 1 lost heart and gain **20%** attack speed for 4s. Once per wave. |
| **Mirror Chime** | Bell | During the ring | Double strength · 20% / 30% / 40% / 50% / 65% | An echo repeats each basic hit at **20%** power on the same target. |

### Rainbow

| Imprint | Source | Trigger | Stat at I / II / III / IV / V | Effect at level I |
| --- | --- | --- | --- | --- |
| **Held Noon** | Bow | Every eighth hit | Pause time · 0.6s / 0.8s / 1.0s / 1.2s / 1.5s | Root every ordinary foe in reach across all roads for **0.6s**. |
| **Lantern Wake** | Pike | When the ring ends | Afterimage hit · 30% / 40% / 50% / 60% / 75% | For 4s an echo hits the leader on this road each second at **30%** power. |
| **Oak Decree** | Ward | At wave start | Armor reduction · 8 pts / 11 pts / 14 pts / 17 pts / 20 pts | Reduce armor on all roads by **8 pts** for 6s. Use the strongest break. |
| **Kiln Giant** | Spark | When the bell rings | Giant strike · 55% / 70% / 85% / 100% / 120% | A clay giant hits this road at tiles 3 / 6 / 9 for **55%** power within 1 tile. |
| **Salt Rain** | Tide | Once each second | Rain damage · 8% / 10% / 12% / 14% / 17% | Hit all visible foes on this road for **8%** of a basic hit while deployed. |
| **Ghost Choir** | Bell | First two defeats | Singer damage · 15% / 20% / 25% / 30% / 40% | Each defeat adds a singer for 5s. It hits the leader at **15%** power every second. |

### Special

| Imprint | Source | Trigger | Stat at I / II / III / IV / V | Effect at level I |
| --- | --- | --- | --- | --- |
| **Pollen Pin** | Moth | Every third hit | Slow · 18% / 24% / 30% / 36% / 42% | Shrink the target for 3s. Slow it by **18%** and suppress its healing for 1s. |

## Reference scope

The [Slotbound imprint catalogue](https://slotbound.net/imprints) has five six-entry rarities and one collectible Special. It lists two additional effects without a source unit. This collection follows the 31 obtainable entries and their five-level structure. The fifth tier is Rainbow here. The CSV’s one-based `reference_position` records which catalogue entry informed each design. Within each six-entry group the positions correspond to Ward, Bow, Pike, Spark, Tide and Bell. The art sheet follows Bellwood’s class order instead. The `{value}` placeholder takes the chosen numeric level with its unit.

Bellwood's stationary defenders protect one gate. Effects that depend on a defender losing health take other forms here. Shell Pool protects the gate during a ring. Burst Husk triggers when its carrier defeats a foe. Dust Veil limits healing received, so it is useful against [Glowcap](BESTIARY.md). All triggers, tuning and artwork are Bellwood designs.
