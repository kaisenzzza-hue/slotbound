# Bellwood Watch · Bestiary

[All 77 portraits](source-art/bestiary-guide.png) · [18 bosses](source-art/boss-guide.png) · [Stats and coordinates](source-art/enemies.csv) · [Editable sprites](source-art/watch-bestiary.ase) · [Preview records](ui/enemy_catalog.gd)

**59 ordinary enemies and 18 bosses** appear in six regional collections. Each enemy has a named skill, trigger or passive effect, counter, HP, starting armor, speed, escape cost and possible waves. These are screen studies. The project does not simulate enemy movement, skill effects or combat.

| Region | Ordinary | Wave 4 boss | Wave 8 boss | Wave 12 boss | All |
| --- | ---: | --- | --- | --- | ---: |
| [Bellwood Watch](#bellwood-watch) | 11 | Baron Cairn | Weir Witch | Hollow Hart | 14 |
| [Chime Grotto](#chime-grotto) | 10 | Lens Mole | Sour Duchess | The Still Choir | 13 |
| [Saffron Dunes](#saffron-dunes) | 8 | Sickle Jack | Reed Sultan | Queen Barbel | 11 |
| [Mirror Fen](#mirror-fen) | 10 | Boil Bishop | Needle Queen | Mirror Gar | 13 |
| [Copper Kiln](#copper-kiln) | 10 | Stove King | Soot Roc | Furnace Whale | 13 |
| [Aurora Veil](#aurora-veil) | 10 | Dawn and Dusk | Sky Auditor | Eclipse Owl | 13 |
| **Total** | **59** | **6** | **6** | **6** | **77** |

## Finding an enemy

- **8 → Bestiary** opens the field guide. Pick a region and a portrait. Gold borders mark the three bosses on the bottom row. The white border marks the selected enemy. The **Bosses** tab gathers all 18 bosses and keeps the current boss selected.
- **2 → Road** shows three wave 6 examples. Inspect Ironcap in the north, Podmother in the middle or Spadeclaw in the south. Back returns to the road.
- **9 → Inspect Boss** opens the selected Watch chapter’s boss. The shortcut follows the campaign even if the previous Bestiary view showed a different region.
- **Settings → Unit Display → IDs** replaces sprites with numbered markers. E numbers identify the same characters in the preview, art sheet and CSV.

## Reading a card

**Campaign** covers E1–E11. **Reserve** covers E12–E14, which can be considered for future Watch encounters. **Study** covers E15–E77 across five proposed regions. Each region uses local wave numbers 1–12. Highlights include possible summons. The existing campaign, chapter choices, gate health and sample recap stay unchanged.

Speed is measured in tiles per second. A listed boost of 0.5 increases speed by half a tile per second. Armor reduces damage by its percentage and armor changes use percentage points. The Hearts column shows the cost of one escape. A boss reaching the gate ends the run. HP thresholds activate once each as health falls, and tile triggers fire once per crossing unless the entry gives another interval.

For the proposed regions, followers are enemies behind the caster on the same road. The strongest post has the largest basic hit. The busiest road or column has the most occupied posts. Break ties north to south, then west to east. A delay adds time to the next attack. A pause suspends attacks for its duration. Attack reductions expire after the stated time or hit count. All new numbers are starting values for playtesting.

## Bellwood Watch

The first eleven characters retain the [twelve-wave encounter sheet](../Bellwood-Watch.md). The three reserve designs illustrate alternative packs. Only a defeated Podmother creates Piplets. Hollow Hart calls extra Fleetfins on wave 12.

Baron Cairn loses its full 40% armor when it pauses. Weir Witch begins on the middle road, crosses north, then finishes south. Hollow Hart calls Fleetfin at 630 and 315 HP. Each threshold fires once, and the player must account for surviving runners after the boss falls.

| Enemy | Role | HP | Speed | Armor | Hearts | Waves |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| E1 · **Pipguard** | Marcher | 24 | 1.0 | 0% | 1 | 1, 2, 3, 4, 5, 6, 7, 8, 10, 12 |
| E2 · **Fleetfin** | Runner | 18 | 1.8 | 0% | 1 | 2, 3, 4, 5, 7, 8, 10, 11, 12 |
| E3 · **Ironcap** | Armor | 72 | 0.7 | 40% | 2 | 3, 5, 6, 9, 11, 12 |
| E4 · **Podmother** | Splitter | 36 | 0.9 | 0% | 1 | 5, 6, 7, 9, 10, 11, 12 |
| E5 · **Piplet** | Fragment | 9 | 1.5 | 0% | 1 | 5, 6, 7, 9, 10, 11, 12 |
| E6 · **Glowcap** | Support | 40 | 0.8 | 0% | 1 | 6, 9, 10, 11 |
| E7 · **Spadeclaw** | Burrow | 44 | 1.1 | 0% | 1 | 6, 9, 10 |
| E8 · **Briarback** | Charge | 120 | 0.6 | 0% | 3 | 7, 10, 11 |
| E12 · **Nutpinch** | Scout · Reserve | 30 | 1.35 | 0% | 1 | 3, 6 |
| E13 · **Burrsling** | Harrier · Reserve | 64 | 0.95 | 10% | 1 | 5, 7 |
| E14 · **Redstandard** | Captain · Reserve | 142 | 0.75 | 15% | 2 | 9, 11 |
| E9 · **Baron Cairn** | Breakpoint · Boss | 200 | 0.65 | 40% | Fatal | 4 |
| E10 · **Weir Witch** | Crossing · Boss | 420 | 0.7 | 0% | Fatal | 8 |
| E11 · **Hollow Hart** | Siege · Boss | 900 | 0.55 | 0% | Fatal | 12 |

### Watch skills and counters

| Enemy | Skill | Trigger and effect | Counter |
| --- | --- | --- | --- |
| E1 · Pipguard | **Steady Tread** | A nut husk marches under a bright red leaf. It keeps a steady pace. | Cover the middle of its road for sustained fire. |
| E2 · Fleetfin | **Tailwind** | A stream lizard with a flame tail. It outruns slow attacks. | Set Pike or Tide on its road to slow it early. |
| E3 · Ironcap | **Rivet Shell** | An ore beetle with a riveted shell. Its plates absorb 40% of damage. | Break the shell with Ward near the entrance. |
| E4 · Podmother | **Seed Split** | Two seeds ride in a split pod. Defeat releases both at that point. An escape releases none. | Use Spark where the pod will open. |
| E5 · Piplet | **Loose Seed** | A loose seed springs out of a fallen Splitter. Each seed can escape separately. | Leave splash coverage close to the gate. |
| E6 · Glowcap | **Lumen Sap** | Every 3s this lantern fungus heals the most injured ordinary ally within 2 tiles for 12 HP. It cannot heal itself. | Focus it or use Dust Veil on its patient. |
| E7 · Spadeclaw | **Deep Tunnel** | A spiny mole dives at tile 3 and surfaces at tile 7. It cannot be targeted underground. Burns continue. | Burn it early and cover the east post. |
| E8 · Briarback | **Briar Rush** | This thorn boar doubles speed to 1.2 tiles per second at half health. | Save the bell for the sprint at 60 HP. |
| E12 · Nutpinch | **Cache Dash** | At tile 6 it drops its bag and gains 0.5 speed for 2s. | Slow it before the middle post. |
| E13 · Burrsling | **Sticky Burr** | At tile 4 the nearest post loses 1 reach for 3s. | Keep a second defender near the turn. |
| E14 · Redstandard | **Leaf Rally** | At half HP it gives the next two followers on its road 20 armor for 3s. | Break armor or defeat the followers first. |
| E9 · Baron Cairn | **Shale Molt** | The north road crab sheds its armor at tile 5 and pauses there for 2s. | Stack fire around tile 5. Ring when the shell falls. |
| E10 · Weir Witch | **Ford Dance** | This heron starts in the middle. It pauses 1s at tile 4 to turn north and at tile 8 to turn south. Effects persist. | Cover both turns. Keep a slow on the south road. |
| E11 · Hollow Hart | **Antler Call** | This antlered oak stops for 2s at 70% and 35% HP. Each time it calls one Runner at each outer entrance. | Guard both outer roads even after the boss falls. |

## Chime Grotto

Wing shapes distinguish fliers from ground targets. The color of the light identifies the threat. Lens Mole flashes its road, Sour Duchess marks a single post, and the three masks of the Still Choir silence a whole column. Wickwing markers include the waves where Nestbell can release one. Waxgrazer and Wickwing overlap on waves 9–11.

| Enemy | Role | HP | Speed | Armor | Hearts | Waves |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| E15 · **Wickwing** | Flier | 22 | 1.65 | 0% | 1 | 1, 2, 5, 6, 8, 9, 10, 11, 12 |
| E16 · **Dripdart** | Harrier | 29 | 1.4 | 0% | 1 | 2, 3, 6, 9 |
| E17 · **Chertmite** | Swarm | 35 | 1.05 | 10% | 1 | 1, 3, 4, 7, 11 |
| E18 · **Lodesniff** | Scout | 46 | 1.15 | 0% | 1 | 3, 5, 7, 9 |
| E19 · **Veilmoth** | Decoy | 53 | 1.25 | 0% | 1 | 4, 5, 8, 10 |
| E20 · **Hushwick** | Hexer | 75 | 0.9 | 5% | 1 | 5, 6, 9, 11 |
| E21 · **Nestbell** | Caller | 94 | 0.8 | 0% | 2 | 6, 8, 12 |
| E22 · **Geode Wisp** | Caster | 106 | 0.85 | 15% | 1 | 7, 9, 11 |
| E23 · **Flintjaw** | Breaker | 154 | 0.65 | 35% | 2 | 7, 10, 12 |
| E24 · **Waxgrazer** | Drainer | 178 | 0.6 | 10% | 2 | 9, 10, 11 |
| E25 · **Lens Mole** | Lens · Boss | 260 | 0.65 | 15% | Fatal | 4 |
| E26 · **Sour Duchess** | Pool · Boss | 540 | 0.6 | 10% | Fatal | 8 |
| E27 · **The Still Choir** | Seal · Boss | 1060 | 0.5 | 25% | Fatal | 12 |

### Grotto skills and counters

| Enemy | Skill | Trigger and effect | Counter |
| --- | --- | --- | --- |
| E15 · Wickwing | **High Glide** | Ignores roots until tile 6. A slow still works in flight. | Place Tide early and Pike late. |
| E16 · Dripdart | **Sour Dew** | At tile 3 the west post attacks 25% slower for 2s. | Cover tile 3 from the middle. |
| E17 · Chertmite | **Cling** | Within 1 tile of another Chertmite it gains 15 armor. No stacking. | Separate the pair with a root. |
| E18 · Lodesniff | **Magnet Nose** | At tile 5 it reduces the longest reach on this road by 2 for 2s. | Put a decoy Bow beside a short reach Ward. |
| E19 · Veilmoth | **Dust Double** | A false wing absorbs its first direct hit. Splash bypasses the wing. | Lead with a quick Bell hit. |
| E20 · Hushwick | **Wick Snuff** | Every 5s the strongest post on this road deals 30% less damage for 2s. | Use two damage dealers. |
| E21 · Nestbell | **Hatch Chime** | On tiles 4 and 8 it releases a Wickwing at its position. | Stop it short of the second nest. |
| E22 · Geode Wisp | **Echo Stone** | At tile 6 it delays the middle post and its column partners by 0.6s. | Split the formation across columns. |
| E23 · Flintjaw | **Crystal Jaw** | At tile 5 it spends 25 armor to become immune to slows for 3s. | Use break before tile 5 and root after it. |
| E24 · Waxgrazer | **Candle Feast** | Below 40% HP it consumes a Wickwing within 2 tiles to regain 54 HP once. | Clear fliers before focusing the grazer. |
| E25 · Lens Mole | **Flare Tunnel** | At tiles 3 and 7 it flashes its road. All three posts lose 1 reach for 3s. | Ring a column with allies on other roads. |
| E26 · Sour Duchess | **Violet Drip** | Every 4s it stains the next post for 3s. That post attacks 40% slower. | Let other columns cover the stained post. |
| E27 · The Still Choir | **Quiet Measure** | At 75% and 30% HP the busiest column stops firing for 1.5s. Ties favor west. | Spread units and ring after the silence. |

## Saffron Dunes

Travelers wear ochre, teal and sun gold. A curved blade identifies Sickle Jack. Reed Sultan carries a flute, and Queen Barbel has a hooked tail. Separate pack leaders from their escorts before a buff or a fast dash.

| Enemy | Role | HP | Speed | Armor | Hearts | Waves |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| E28 · **Sandkip** | Runner | 26 | 1.9 | 0% | 1 | 1, 2, 4, 8, 12 |
| E29 · **Quilltail** | Sniper | 38 | 1.25 | 5% | 1 | 2, 3, 5, 8 |
| E30 · **Sunplate** | Guard | 88 | 0.8 | 10% | 2 | 3, 5, 6, 10 |
| E31 · **Scarfjack** | Raider | 63 | 1.45 | 0% | 1 | 4, 6, 7, 9 |
| E32 · **Rattlehorn** | Charger | 114 | 0.9 | 10% | 2 | 5, 7, 10, 11 |
| E33 · **Siltmaw** | Brawler | 153 | 0.72 | 20% | 2 | 6, 9, 12 |
| E34 · **Spool Seer** | Hexer | 107 | 0.85 | 5% | 1 | 7, 9, 11 |
| E35 · **Dune Herald** | Leader | 210 | 0.7 | 15% | 2 | 9, 10, 11 |
| E36 · **Sickle Jack** | Slash · Boss | 325 | 0.72 | 10% | Fatal | 4 |
| E37 · **Reed Sultan** | Charmer · Boss | 680 | 0.54 | 15% | Fatal | 8 |
| E38 · **Queen Barbel** | Leech · Boss | 1260 | 0.5 | 20% | Fatal | 12 |

### Dunes skills and counters

| Enemy | Skill | Trigger and effect | Counter |
| --- | --- | --- | --- |
| E28 · Sandkip | **Skipstep** | It hops ahead 0.6 tiles at tile 5 unless slowed. | Apply Tide before tile 5. |
| E29 · Quilltail | **Bristle Rain** | After three hits it delays the last attacker by 0.7s once. | Open with a fast unit and follow with burst. |
| E30 · Sunplate | **Woven Shield** | The first three basic hits face 45 extra armor. Burns bypass the weave. | Use burn or remove layers with a fast Bell. |
| E31 · Scarfjack | **Loose End** | At tile 4 it steals 1 reach from the rearmost post for 4s. | Keep the middle post staffed. |
| E32 · Rattlehorn | **Drum Charge** | Every 4s it surges 1 tile unless rooted at that instant. | Time a root for the fourth second. |
| E33 · Siltmaw | **Last Rattle** | At 30% HP it sheds all armor and delays nearby posts within 2 tiles by 1s. | Finish it with distant attacks. |
| E34 · Spool Seer | **Thread Snare** | At tile 5 it binds the strongest post on its road. Its next three hits deal 35% less. | Burst before tile 5. |
| E35 · Dune Herald | **Caravan Song** | Every 5s up to three followers within 3 tiles gain 0.4 speed for 2s. | Splash the followers when they gather. |
| E36 · Sickle Jack | **Scythe Wind** | At tiles 4 and 8 a blade crosses its road. Each occupied post loses 0.5s of attack time. | Use a ring from the outer roads. |
| E37 · Reed Sultan | **Borrowed Tune** | Every 6s the highest hit post pauses for 1s. Its next hit heals the Sultan for 18 instead. | Break the rhythm with sustained burn. |
| E38 · Queen Barbel | **Amber Siphon** | At tiles 3 / 6 / 9 it heals 35 HP per occupied post in that column. | Use Dust Veil just before each column. |

## Mirror Fen

The water zone normally extends from tile 4 through tile 7. A leaf shield or skating feet indicate a water bonus. Fen Keeper can extend that zone. The Mirror Gar checks the attacker’s current reach when the shot lands.

| Enemy | Role | HP | Speed | Armor | Hearts | Waves |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| E39 · **Skimfoot** | Skater | 33 | 1.7 | 0% | 1 | 1, 2, 5, 8, 9, 10, 11 |
| E40 · **Adze Bill** | Cutter | 57 | 1.05 | 5% | 1 | 1, 3, 4, 7 |
| E41 · **Pond Pike** | Hunter | 76 | 1.15 | 0% | 1 | 2, 3, 6, 9 |
| E42 · **Kettletoad** | Sprayer | 91 | 0.95 | 10% | 1 | 3, 5, 8, 10 |
| E43 · **Scarlet Skiff** | Runner | 62 | 1.95 | 0% | 1 | 5, 7, 9, 12 |
| E44 · **Padshield** | Guard | 145 | 0.75 | 10% | 2 | 5, 6, 8, 9, 10, 11 |
| E45 · **Bogknuckle** | Bruiser | 205 | 0.67 | 20% | 2 | 6, 7, 10, 12 |
| E46 · **Rainspinner** | Weaver | 119 | 0.9 | 5% | 1 | 6, 9, 10, 11 |
| E47 · **Spring Eel** | Leaper | 132 | 1.15 | 0% | 2 | 7, 9, 11 |
| E48 · **Fen Keeper** | Caller | 248 | 0.63 | 25% | 2 | 9, 10, 11 |
| E49 · **Boil Bishop** | Steam · Boss | 370 | 0.65 | 10% | Fatal | 4 |
| E50 · **Needle Queen** | Barrage · Boss | 790 | 0.55 | 20% | Fatal | 8 |
| E51 · **Mirror Gar** | Reflector · Boss | 1490 | 0.48 | 20% | Fatal | 12 |

### Fen skills and counters

| Enemy | Skill | Trigger and effect | Counter |
| --- | --- | --- | --- |
| E39 · Skimfoot | **Ripple Step** | Between tiles 4 and 7 it halves the strength of slows. | Root the skater as it enters the water. |
| E40 · Adze Bill | **Reed Cut** | At tile 3 it clears one active slow from each foe within 1 tile. | Apply fresh slows from the middle. |
| E41 · Pond Pike | **Long Barb** | At tile 6 the closest post pauses for 0.4s and the farthest loses 1 reach for 2s. | Cover from the neighboring road with the bell. |
| E42 · Kettletoad | **Steam Cone** | At tile 5 it fogs the next 3 tiles for 2s. Foes there take 25% less basic damage. | Burn through the fog. |
| E43 · Scarlet Skiff | **Wake Ride** | When passing a slower foe it gains 0.6 speed for 1s once. | Keep the east post ready for a dash. |
| E44 · Padshield | **Lotus Cover** | While on tiles 4 through 7 the leaf adds 35 armor. | Break the leaf near tile 4. |
| E45 · Bogknuckle | **Mud Fist** | Every third hit it takes makes the nearest post attack 20% slower for 2s. | Use heavy hits and burn. |
| E46 · Rainspinner | **Dew Net** | At tile 3 it webs the busiest column. Its posts lose 2 reach for 3s. | Avoid filling a single column. |
| E47 · Spring Eel | **Coil Vault** | On reaching tile 5 it pauses 1s then leaps to tile 7. A root cancels the leap. | Hold a root for the pause. |
| E48 · Fen Keeper | **Blue Flood** | At half HP it extends the water zone to tiles 3 through 9 for 5s on all roads. | Clear Skimfoot and Padshield first. |
| E49 · Boil Bishop | **Scald Line** | At tiles 4 and 7 each middle post gains 0.3s attack delay per shot for 2s. | Ring the east column during the steam. |
| E50 · Needle Queen | **Spine Fan** | Every 5s it picks the busiest road. The next hit from each post there loses 50% damage. | Keep your strongest hitter on a quiet road. |
| E51 · Mirror Gar | **Silver Scales** | At 70% and 35% HP it mirrors for 2s. Each basic hit from reach 5 or more heals it for 6 HP instead. | Use short reach and persistent burns. |

## Copper Kiln

Watch for sparks and followers. Both Ash Potter and Furnace Whale can add Coal Pops. Count the new arrivals even when the caller falls. Stove King pulses on a timer, Soot Roc targets the strongest post, and Furnace Whale calls one spark on each road.

| Enemy | Role | HP | Speed | Armor | Hearts | Waves |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| E52 · **Coal Pop** | Spark | 37 | 1.3 | 0% | 1 | 1, 2, 4, 6, 7, 9, 12 |
| E53 · **Cinder Pod** | Burst | 58 | 1.2 | 5% | 1 | 2, 3, 5, 7 |
| E54 · **Tongbeak** | Cutter | 80 | 1.0 | 10% | 1 | 3, 4, 6, 9 |
| E55 · **Smoke Veil** | Lure | 103 | 0.95 | 0% | 1 | 3, 5, 8, 10 |
| E56 · **Hookclaw** | Leaper | 142 | 1.05 | 10% | 2 | 5, 7, 10, 12 |
| E57 · **Bellows Ox** | Driver | 195 | 0.7 | 15% | 2 | 6, 8, 9, 11 |
| E58 · **Latchkin** | Jailer | 164 | 0.78 | 30% | 2 | 6, 9, 10 |
| E59 · **Ash Potter** | Crafter | 151 | 0.83 | 5% | 1 | 7, 9, 12 |
| E60 · **Forge Hook** | Binder | 270 | 0.68 | 25% | 2 | 8, 10, 11 |
| E61 · **Flue Lord** | Feeder | 319 | 0.56 | 15% | 3 | 9, 11, 12 |
| E62 · **Stove King** | Pulse · Boss | 440 | 0.6 | 25% | Fatal | 4 |
| E63 · **Soot Roc** | Swoop · Boss | 940 | 0.57 | 15% | Fatal | 8 |
| E64 · **Furnace Whale** | Eruption · Boss | 1820 | 0.46 | 30% | Fatal | 12 |

### Kiln skills and counters

| Enemy | Skill | Trigger and effect | Counter |
| --- | --- | --- | --- |
| E52 · Coal Pop | **Last Cough** | On defeat it delays the nearest post within 1 tile by 0.5s. | Aim for a defeat between posts. |
| E53 · Cinder Pod | **Flash Husk** | On defeat it adds 0.5 speed to two nearby foes for 2s. | Kill it alone before a pack forms. |
| E54 · Tongbeak | **Hot Tongs** | At tile 4 the middle and east posts lose 1 reach for 3s. | Crossfire from another road during the pinch. |
| E55 · Smoke Veil | **False Flame** | For 2s after tile 5 the strongest post targets this foe instead of the leader if in reach. | Keep a second post watching the leader. |
| E56 · Hookclaw | **Grapple** | At 60% HP it pulls itself 1.5 tiles toward the gate once. | Cross the threshold well before the exit. |
| E57 · Bellows Ox | **Backdraft** | At tile 6 it pushes the two nearest followers 1 tile forward. | Stagger the herd with early roots. |
| E58 · Latchkin | **Iron Lock** | At tiles 4 and 8 the closest post cannot trigger skills for 2s. Basics continue. | Choose strong basic attacks for its road. |
| E59 · Ash Potter | **Clay Mould** | At half HP it spawns one Coal Pop at tile 2 on the same road. | Keep the west post active until the split. |
| E60 · Forge Hook | **Chain Haul** | At tile 3 the farthest post attacks at half speed for 4s. | Put a high damage pair near the entrance. |
| E61 · Flue Lord | **Stoke** | Each nearby defeat within 2 tiles grants 10 armor up to 3 times this wave. | Break armor after the pack falls. |
| E62 · Stove King | **Iron Peal** | Every 5s all posts lose 20% attack speed for 1.5s. Ringing posts resist this pulse. | Ring just before the fifth second. |
| E63 · Soot Roc | **Molten Pinion** | At tiles 3 / 6 / 9 it scorches the highest hit post and its road neighbors for 2s. Hits deal 30% less. | Spread damage across all three roads. |
| E64 · Furnace Whale | **Kiln Breach** | At 65% and 30% HP it spawns one Coal Pop on each road at tile 3 and gains 20 armor for 3s. | Clear the sparks with splash then break armor. |

## Aurora Veil

North and south are opposite roads. A middle-road foe treats the less occupied outer road as opposite, with north winning ties. Choose an eligible foe before swapping roads. If there is none, the swap fails. Dawn and Dusk is one creature with one health pool. Count its two masks as one boss.

| Enemy | Role | HP | Speed | Armor | Hearts | Waves |
| --- | --- | ---: | ---: | ---: | ---: | --- |
| E65 · **Glasswing** | Flier | 45 | 1.75 | 0% | 1 | 1, 2, 4, 8 |
| E66 · **Far Lantern** | Sniper | 88 | 1.1 | 5% | 1 | 2, 3, 5, 9 |
| E67 · **Arc Shell** | Guard | 110 | 0.93 | 15% | 1 | 3, 5, 7, 10 |
| E68 · **Fold Knight** | Shifter | 162 | 0.86 | 20% | 2 | 4, 6, 8, 9 |
| E69 · **Moonstride** | Rider | 146 | 1.35 | 10% | 2 | 5, 7, 10, 11 |
| E70 · **Orbit Scribe** | Weaver | 186 | 0.82 | 0% | 2 | 6, 8, 9, 12 |
| E71 · **Halfmoon** | Dancer | 228 | 0.8 | 20% | 2 | 6, 7, 10, 11 |
| E72 · **Quartz Ram** | Bulwark | 294 | 0.65 | 35% | 2 | 7, 9, 11 |
| E73 · **Halo Smith** | Striker | 231 | 0.75 | 10% | 2 | 8, 10, 12 |
| E74 · **Polar Marshal** | Captain | 352 | 0.62 | 25% | 3 | 9, 11, 12 |
| E75 · **Dawn and Dusk** | Twins · Boss | 520 | 0.68 | 15% | Fatal | 4 |
| E76 · **Sky Auditor** | Judge · Boss | 1150 | 0.52 | 25% | Fatal | 8 |
| E77 · **Eclipse Owl** | Eclipse · Boss | 2160 | 0.45 | 30% | Fatal | 12 |

### Veil skills and counters

| Enemy | Skill | Trigger and effect | Counter |
| --- | --- | --- | --- |
| E65 · Glasswing | **Cross Shard** | At tile 3 it delays the west post on the opposite road by 0.8s. | Add cover at the middle post. |
| E66 · Far Lantern | **Dim Horizon** | At tile 4 the longest reach on the opposite road drops by 2 for 3s. | Leave that road a second defender. |
| E67 · Arc Shell | **Side Screen** | For 3s after tile 4 it ignores shots fired from another road. | Keep a local attacker. |
| E68 · Fold Knight | **Turnabout** | At tile 5 the east post on its road targets the last foe for 2s. | Place a leader hunter in the middle. |
| E69 · Moonstride | **Vacant Path** | At tile 6 it moves to the opposite road if that road has fewer occupied posts. | Match the number of occupied posts. |
| E70 · Orbit Scribe | **Sky Swap** | At tile 4 it swaps roads with the leader opposite it once. Both keep their tile. | Cover the two exits equally. |
| E71 · Halfmoon | **Crescent Step** | Every 4s it ignores basic hits for 1s. A burn keeps ticking. | Apply burn before the first step. |
| E72 · Quartz Ram | **Shard Wall** | At tile 3 it grants a shared 60 HP shield to itself and two followers for 4s. | Focus the shield with rapid fire. |
| E73 · Halo Smith | **Star Hammer** | Every 4s one post per road loses 1s of attack time. Targets rotate west to east. | Ring a column the hammer just left. |
| E74 · Polar Marshal | **Orbit Guard** | After taking 5 direct hits it moves the nearest follower 1 tile ahead. Resets after each push. | Use burst before followers arrive. |
| E75 · Dawn and Dusk | **Shared Orbit** | Two masks share one body. Every 3s protection flips between basic and skill damage. It cuts that damage by 45%. | Mix basic hits with skill damage. |
| E76 · Sky Auditor | **Weight of Light** | At 75% / 50% / 25% HP the busiest road loses 2 reach for 2s and the boss changes to the quietest road. | Match road sizes and reserve a ring. |
| E77 · Eclipse Owl | **Long Midnight** | At tiles 4 and 8 it freezes every post for 2s except the easternmost on each road. Burns persist. | Put reliable attackers at all three exits. |

## Original Watch artwork

Pipguard carries a scarlet leaf. Fleetfin leans forward with a streaming tail. Ironcap's plates and Baron Cairn's fractured shell share a steel highlight to suggest breakable armor. Podmother visibly carries a pair of pink seeds the same color as Piplet. Glowcap holds a green cross lantern. Spadeclaw has pale digging claws. Briarback leads with a tusk. The three boss silhouettes use a raised pincer, a heron's bill and antlers so each reads differently at 32 pixels.

The [asset guide](ASSETS.md#enemy-characters) explains how to replace one pose and export the complete sheet. Original E1–E11 sprites occupy the first row of the expanded atlas. The previous [four-column master](source-art/watch-enemies.ase) remains available.

## Reference coverage

The [Slotbound community enemy directory](https://slotbound.net/enemies) lists 77 enemies grouped into six stages, each with three bosses. This study follows the regional counts and looks at how packs, healing, shields, summons and position changes affect a defense. Bellwood uses its own artwork, characters, stats and effects. It measures pressure on stationary defenders and a gate, with three boss encounters per twelve-wave schedule.

The CSV field `reference_position` counts entries in the directory from 1 through 77 for coverage only. E1–E11 retain their earlier IDs. Watch therefore uses a different order to keep its three campaign bosses together. The other regions follow the directory's group boundaries. The CSV field `scope` distinguishes the existing schedule from the proposed additions.
