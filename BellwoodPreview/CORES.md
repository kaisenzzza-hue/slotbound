# Bellwood Watch · Formation cores

[Illustrated catalogue](source-art/core-guide.png) · [Stats and coordinates](source-art/cores.csv) · [Editable artwork](source-art/watch-cores.ase) · [Preview records](ui/core_catalog.gd)

BellwoodPreview has **48 formation cores**. The first nine keep the names, families and rules from [section 05 of the proposal](../Bellwood-Watch.md). The other 39 extend those families. A core changes a formation rule without occupying an equipment slot. Each core has a single profile. Its rarity stays fixed and is independent of a unit's grade.

| Family | Common | Uncommon | Rare | Legendary | Total |
| --- | ---: | ---: | ---: | ---: | ---: |
| Road | 6 | 5 | 3 | 2 | 16 |
| Bell | 5 | 5 | 4 | 2 | 16 |
| Team | 5 | 6 | 4 | 1 | 16 |
| **All** | **16** | **16** | **11** | **5** | **48** |

## Preview a pairing

1. Open **8 → Formation Cores**. The wave 6 example begins with Open Channel and Quiet Hour. **6 → Core Slot 2 Open** selects the second socket directly.
2. Choose a socket, then a family or rarity. Select an icon to see the stat, trigger and complete effect. A gold star identifies a socketed core. The two slots must use different families. Changing filters does not replace a core.
3. Read the map from north to south and west to east. Mint marks eligible occupied posts, grey marks other units, and dark squares are empty. If the selected core has no qualifying posts its large icon dims and a placement hint appears. This still allows planning a different formation.
4. Choose **Preview in Slot** and **Prepare Formation**. Hover a core to inspect its posts or select it to keep the highlights. Select a unit and then its destination to move or swap. The bench never qualifies.

**Example.** Open Channel gives both defenders on a two-unit road 15% attack speed. The initial north and south roads qualify. Move U6 from the bench into the empty north post. The north road now has three defenders and loses the bonus. Ridge Fire would apply there instead. Quiet Hour stays compatible with either Road core.

The design offers a first choice after wave 2, a second after wave 6 and an optional replacement after wave 10. The study always shows both sockets. It evaluates positions only. It does not advance waves, unlock rewards, run combat, roll choices or save progress.

## Interpreting the stats

- **Road** checks a row or a position. West, middle and east are at tiles 3, 6 and 9. A full road contains three defenders. A corner is a west or east post on the north or south road.
- **Bell** previews a middle-column ring. During a ring the chosen column can cover all roads inside its horizontal reach. Relay therefore highlights the east column. A ringing post must be occupied. Quiet Hour benefits all deployed units before the first ring. The Bell class is a unit and is separate from ringing the formation bell.
- **Team** checks the actual classes, ranks and locations of the eight sample units. U1 is rank 3 and the others are rank 1. A partner rule requires a second occupied post. Wild Concord counts the six main classes, regardless of grade.
- **Timing** and enemy conditions remain descriptive. An eligible post can benefit if the stated condition occurs. A mint corner for Thorn Bend still needs a runner. Counters reset per wave and count primary attacks or defeats by the wearer unless the rule names the full road or column.
- **Damage** uses [the form's base hit](UNIT_STATS.md) before [equipment](ITEMS.md). Repeat and splash effects use the listed fraction and do not trigger another repeat. Speed means attack speed. Break reduces armor for all attackers, while pierce bypasses armor for the attacker. Roots stop ordinary enemies. Bosses ignore roots and halve slows.
- **Scope** is limited to the preview. The numbers are starting values for later playtests. Watch concentrated coverage from Mill Wheel, rapid follow-up hits from Wick Keeper and the six-class bonus from Wild Concord.

## Road cores

| ID | Core | Rarity | Stat | Trigger | Effect |
| ---: | --- | --- | --- | --- | --- |
| 01 | **Long Bridge** | Common | +1 reach | Toward the gate | West posts reach one tile farther toward the gate. |
| 02 | **Last Crossing** | Uncommon | +25% damage | Past tile 9 | East posts deal 25% more damage to enemies beyond tile 9. |
| 03 | **Open Channel** | Common | +15% speed | Exactly two posts | Both units on a road with exactly two defenders attack 15% faster. |
| 10 | **Ridge Fire** | Common | 35% splash | Every fourth hit | On a full road every fourth hit splashes 35% within one tile. |
| 11 | **Trail Lantern** | Common | 3s reveal | Burrow hides | Middle posts reveal burrowers for 3s when they first hide on that road. |
| 12 | **Briar Turn** | Common | 30% slow | First runner hit | East posts slow each runner by 30% for 2s on their first hit. |
| 13 | **Ford Stone** | Common | +12 pierce | Alone on road | A defender alone on its road ignores 12 armor points. |
| 14 | **Twin Pines** | Uncommon | +22% speed | Both ends staffed | West and east posts on the same road attack 22% faster when both are held. |
| 15 | **Arch Keeper** | Uncommon | +1 reach | Between allies | A middle post flanked by two allies gains one tile of reach both ways. |
| 16 | **Timber Run** | Uncommon | 65% pierce | After a defeat | After a kill the next west post hit pierces two trailing foes for 65%. |
| 17 | **Rising Mist** | Uncommon | +18% damage | North or south | North and south posts deal 18% more damage to targets below half health. |
| 18 | **Thorn Bend** | Rare | 1.5s root | Corner posts | Corner posts root the first runner they hit every 5s for 1.5s. |
| 19 | **Mill Wheel** | Rare | 4s sweep | Every 9s | Every 9s the center post gains 2 tiles of reach and covers all roads for 4s. |
| 20 | **Clover Ford** | Rare | +32% damage | Empty middle | West and east posts gain 32% damage if both are held and the middle is empty. |
| 21 | **Sun Causeway** | Legendary | +40% damage | Every fifth hit | Every fifth hit on a full road gains 40% damage and ignores all armor. |
| 22 | **Bramble March** | Legendary | 120% burst | Once per wave | When four foes share a road the west and middle units each hit four for 120%. |

## Bell cores

| ID | Core | Rarity | Stat | Trigger | Effect |
| ---: | --- | --- | --- | --- | --- |
| 04 | **Second Echo** | Uncommon | +30% damage | Last 2s of ring | The ringing column deals 30% more damage in the final 2s of the ring. |
| 05 | **Relay** | Rare | 2s coverage | After the ring | When a ring ends the next column east covers all roads for 2s. East wraps west. |
| 06 | **Quiet Hour** | Common | +10% damage | Before the ring | All units deal 10% more damage until the first ring of the wave. |
| 23 | **Double Chime** | Common | 45% repeat | First ring hit | Each ringing unit repeats its first hit for 45% of base damage. |
| 24 | **Still Brass** | Common | +12% speed | During the ring | Columns outside the ring gain 12% attack speed until it ends. |
| 25 | **Reed Spring** | Common | 35% slow | First ring hit | Each ringing unit slows its first target by 35% for 2s. |
| 26 | **Twin Hammers** | Common | +16% damage | Paired ring | If two or more posts ring together they gain 16% damage during the ring. |
| 27 | **Aftertone** | Uncommon | +26% speed | After the ring | When the ring ends its units attack 26% faster for 4s. |
| 28 | **Torch Song** | Uncommon | 5 burn/s | First hit per foe | Each foe first hit by the ringing column burns for 5 damage per second for 3s. |
| 29 | **Roundelay** | Uncommon | +1.5s ring | Full column | A ring on a column with three occupied posts lasts 1.5s longer. |
| 30 | **Gilt Note** | Uncommon | +20% mark | First hit | Each ringing unit marks its first victim for 20% extra damage for 4s. |
| 31 | **Beacon Wick** | Rare | 5s reveal | At ring start | When the bell rings reveal burrows on all three roads for 5s. |
| 32 | **Iron Peal** | Rare | 35 armor break | During the ring | Ringing hits break 35 armor for 4s. Repeated hits refresh the break. |
| 33 | **Ash Chorus** | Rare | 70% splash | Burning target | During a ring hits on burning foes splash 70% damage within two tiles. |
| 34 | **Shell Choir** | Legendary | 3s reprise | After the ring | The chosen column covers all roads again for 3s after a 2s pause. |
| 35 | **Crown Toll** | Legendary | +50% speed | First 4s | For the first 4s of a ring its units gain 50% speed and 20 armor pierce. |

## Team cores

| ID | Core | Rarity | Stat | Trigger | Effect |
| ---: | --- | --- | --- | --- | --- |
| 07 | **Mixed Line** | Uncommon | +15% damage | Three classes | Three different classes in one column give all three 15% more damage. |
| 08 | **Apprentices** | Uncommon | +25% speed | Mentor in column | Rank 1 units sharing a column with a rank 3 unit attack 25% faster. |
| 09 | **Cold Front** | Common | +15% damage | Slowed target | Non-Tide units deal 15% more damage to slowed targets. |
| 36 | **Mirror Bud** | Common | +14% speed | Same class pair | Two units of the same class on one road both attack 14% faster. |
| 37 | **Scout Pact** | Common | +8% damage | Rank 1 | All deployed rank 1 units deal 8% more basic damage. |
| 38 | **Root School** | Common | +10 pierce | With a Ward | Other units on a road with a Ward ignore 10 armor points. |
| 39 | **Old Oak** | Common | +1 reach | Rank 3 | Rank 3 defenders gain one tile of reach in both directions. |
| 40 | **Seed Circle** | Uncommon | +18% speed | With a Tide | Other units in a Tide column attack 18% faster against slowed foes. |
| 41 | **Sixth Verse** | Uncommon | 85% repeat | Every sixth hit | Each unit repeats every sixth basic hit for 85% of base damage. |
| 42 | **Amber Reserve** | Uncommon | +24% damage | Alone in column | A unit alone in its column deals 24% more damage to armored foes. |
| 43 | **Sporesong** | Uncommon | 60% transfer | Burning kill | Spark kills transfer 60% of remaining burn to the nearest foe on that road. |
| 44 | **First Light** | Rare | +45% damage | Wave opening | Each unit gains 45% damage and 15 pierce on its first hit of the wave. |
| 45 | **Forge Pact** | Rare | +28% damage | Bow and Pike | Bow and Pike on the same road deal 28% more damage against the same target. |
| 46 | **Wick Keeper** | Rare | 20% repeat | With a Bell | Other units in a Bell column repeat basic hits for 20% damage. |
| 47 | **Seed Burst** | Rare | 90% splash | Third defeat | Every third kill per unit in a full column splashes 90% within two tiles. |
| 48 | **Wild Concord** | Legendary | +30% damage | Six classes | With all six classes deployed every unit gains 30% damage and 10 pierce. |

## Reference scope

The [Slotbound core index](https://slotbound.net/cores) lists 48 entries across four rarities. The review covered every named entry and its effect in the community table. The CSV assigns each reference position once, counting from 1 in that table's order. The final rarity is labeled Legendary here to match Bellwood's item collection.

Reference positions track rarity coverage only. Bellwood uses original formation rules, values, names and illustrations. The reference's machine-specific effects do not apply to this design. The main proposal and separate Godot 4.3 study remain independent.
