# Enemy Scout and the six regions

[Player guide](README.md) · [Enemy Scout](verification/region_scout.png) · [Battlefields](REGIONS.md) · [Arrival times](verification/arrival_log.png) · [Boss warning](verification/region_fen.png) · [Verification](tests/acceptance.md)

## Choose a fight

The region choices below apply to the original 12-wave game. In [Long Watch](LONG_WATCH.md) the six regions run in sequence. Scout tabs show the equivalent wave in each region. HP, damage and schedules include the campaign adjustments. The base stat tables below remain unscaled.

1. Press **F** or click the region button above the battlefield. The wave ribbon and the planning **Scout** button open the same view.
2. Browse a tab. The label **Active** stays on the current region. Gold portraits are bosses, mint borders mark ordinary scheduled enemies and **×N** is the count. Select a portrait for its power and a counter. **Waves** shows which waves can feature that enemy in the design. **Arrival Times** shows the actual schedule for the selected region and wave, five entries per page.
3. To switch, press **Use [region] Waves**. For example, [Use Veil Waves](verification/owl_catalog.png) brings in Aurora Veil opponents. Your wave number, party and equipment stay with you. Use **Z** before the fight to undo the change. **Back** leaves a preview unapplied.
4. During a fight, click a visible foe. The **Now** line shows its current HP, armor after breaks and time active. The main stats show the starting values. Situational hit protection and shields are separate. Time stops while inspecting. Other tabs are read-only until the fight is over.

A run lasts 12 waves with three bosses. Changing regions changes the enemy lineup on that same wave. All six regions are available at the start. The starting Ward can clear the first wave from its default position in each. Watch generally sends more small foes. Veil favors fewer, tougher foes with disruptive powers.

| Region | Wave 4 | Wave 8 | Wave 12 | Preparation tip |
| --- | --- | --- | --- | --- |
| Bellwood Watch | Baron Cairn | Weir Witch | Hollow Hart | Protect both flanks from the Hart's reinforcements. |
| Chime Grotto | Lens Mole | Sour Duchess | The Still Choir | Split damage dealers across starting groups so the Choir cannot silence all of them. |
| Saffron Dunes | Sickle Jack | Reed Sultan | Queen Barbel | Keep damage up when the Queen heals from occupied groups. |
| Mirror Fen | Boil Bishop | Needle Queen | Mirror Gar | Bring close attackers. During Mirror Gar's two-second reflections, basic attacks with reach of at least 120 px heal it. |
| Copper Kiln | Stove King | Soot Roc | Furnace Whale | Save area damage for Coal Pops at 65% and 30% boss health. |
| Aurora Veil | Dawn and Dusk | Sky Auditor | Eclipse Owl | The Owl freezes everyone except the easternmost ally in each occupied row. Spread attackers before fighting. |

## Read the field

The [six landscapes](verification/region_atlas.png) show the current region. Open terrain has the same placement bounds in each one. Scenery such as the [Kiln grates](verification/region_kiln.png) adds no damage or movement restrictions. The enemy powers below still apply.

- On Classic Watch wave 1 the two trios arrive at 0 and 7 seconds. If the field empties, **Next** counts down to the next scheduled opponent.
- In Classic the first arrival on waves **6, 10 and 11** is an elite. A gold star marks it. Its 35% HP and 20% damage bonuses replace the ordinary chapter increases. In Long Watch the regional multiplier applies first, followed by the elite bonus on local waves 6 and 9. Elite status leaves powers, attack intervals and armor unchanged.
- **F → Arrival Times** shows each arrival separately. Selecting a foe on the field shows its [individual profile](verification/balance_inspect.png), current health and armor. The percentage compares hit damage with the catalog before defenses. See the [campaign tables](BALANCE.md) for pack and boss adjustments.
- A boss bar shows remaining HP, phase and a countdown, threshold or current resistance. Recurring powers cycle phase indicators. A warning for an area strike takes priority.
- The boss's first attack and every third attack thereafter mark a fixed point. The circle hits allies still within 45 pixels after **0.8 battle seconds** for 75% of the boss's hit before defenses. Defeating the boss cancels a pending strike. Allies move automatically, so spread out during planning.
- Arrival counts exclude conditional summons. For example, a defeated Podmother releases two Piplets. The Hart calls two Fleetfins at each of 70% and 35% HP. Clear the remaining foes after the boss falls.
- A blue ring indicates a shared shield. An exclamation mark warns of a weakened ally. Burrowed Spadeclaws temporarily disappear unless revealed. Existing burns can still hurt them. Wickwings resist roots until landing at tile 6. Flying opponents stay targetable by ordinary attackers in reach.
- Skyglass, Moonstone, Slate and Dusk Shard have Watch-specific targets. Switch back to Watch before their deadlines. Sun Crown works against every region's final boss. See [Fate objectives](CORES.md).

## What changed for open-field combat

The [source catalog](tests/fixtures/preview_enemies.csv) supplies BellwoodPreview names, powers, roles, HP, armor, movement, wave eligibility and art coordinates. The [Bellwood atlas](art/watch-bestiary.png) has 77 original 32 × 32 cells. The [arena tables](arena/encounters.gd) define the actual packs, hit damage, attack interval, reach and presentation overrides. These are Bellwood rules. Preview's sample schedules and gate damage do not set the win condition.

- **Movement** uses 36 px/s per point of speed. Distance effects use 30 px per tile. Each reach step removes 24 px, with a 27 px floor. A tile timer advances every 0.6 simulated seconds at normal pace, including melee. Slows and haste change its pace. Root, stun and retreat suspend it. Abilities measured directly in seconds use elapsed battle time.
- **Rows and groups** select targets without restricting placement. Allies use their starting north, middle or south third and west, middle or east group. Enemies use their current row. Followers are nearby foes behind the leader to the east in the same row. An opposite-row effect from the middle looks for the less populated outer row. Ties favor north or west. Strength comparisons use the hit stat.
- **Terrain** is local to each enemy's movement timer. Fen water covers tiles 4–7. A flood widens it to 3–9 for five seconds. Skaters halve slows and Padshields gain armor on water.
- **Boss adaptations** include Baron Cairn shedding armor at half HP and resting for two seconds. Weir Witch shifts north at 70% and south at 35%, resting for one second each time. Dawn and Dusk switch 45% resistance between primary basics and skill or secondary damage every three seconds. Burns bypass that resistance.
- **Pacing** keeps the original Watch timings after wave 1, with Nutpinch on wave 3, Burrsling on 5 and Redstandard on 9 replacing one scheduled foe each. The other regions send up to two scheduled enemies every two seconds. A checkpoint from before regions retains its previous schedule and boss attack pattern for the saved wave. Advancing defaults to Watch unless you have chosen another region.

## Base stats

Hit is raw damage against one target. Period is the interval between attacks in seconds. Reach is in pixels. Speed is the value shown by Enemy Scout. These are base values before elite bonuses, triggers, buffs and debuffs. Bold entries are bosses.

### Watch

| ID | Enemy | Role | HP | Armor | Speed | Hit | Period | Reach | Skill |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| E01 | Pipguard | Marcher | 24 | 0% | 1.00 | 6 | 1.15 | 28 | Steady Tread |
| E02 | Fleetfin | Runner | 18 | 0% | 1.80 | 5 | 0.84 | 27 | Tailwind |
| E03 | Ironcap | Armor | 72 | 40% | 0.70 | 10 | 1.40 | 30 | Rivet Shell |
| E04 | Podmother | Splitter | 36 | 0% | 0.90 | 6 | 1.10 | 28 | Seed Split |
| E05 | Piplet | Fragment | 9 | 0% | 1.50 | 3 | 0.90 | 27 | Loose Seed |
| E06 | Glowcap | Support | 40 | 0% | 0.80 | 5 | 1.60 | 85 | Lumen Sap |
| E07 | Spadeclaw | Burrow | 44 | 0% | 1.10 | 9 | 1.10 | 29 | Deep Tunnel |
| E08 | Briarback | Charge | 120 | 0% | 0.60 | 14 | 1.50 | 30 | Briar Rush |
| E09 | **Baron Cairn** | Breakpoint | 200 | 40% | 0.65 | 17 | 1.40 | 33 | Shale Molt |
| E10 | **Weir Witch** | Crossing | 420 | 0% | 0.70 | 15 | 1.20 | 94 | Ford Dance |
| E11 | **Hollow Hart** | Siege | 900 | 0% | 0.55 | 22 | 1.25 | 38 | Antler Call |
| E12 | Nutpinch | Scout | 30 | 0% | 1.35 | 6 | 0.90 | 28 | Cache Dash |
| E13 | Burrsling | Harrier | 64 | 10% | 0.95 | 8 | 1.30 | 72 | Sticky Burr |
| E14 | Redstandard | Captain | 142 | 15% | 0.75 | 11 | 1.40 | 36 | Leaf Rally |

### Grotto

| ID | Enemy | Role | HP | Armor | Speed | Hit | Period | Reach | Skill |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| E15 | Wickwing | Flier | 22 | 0% | 1.65 | 4 | 1.05 | 32 | High Glide |
| E16 | Dripdart | Harrier | 29 | 0% | 1.40 | 6 | 1.30 | 72 | Sour Dew |
| E17 | Chertmite | Swarm | 35 | 10% | 1.05 | 5 | 1.20 | 29 | Cling |
| E18 | Lodesniff | Scout | 46 | 0% | 1.15 | 7 | 1.15 | 30 | Magnet Nose |
| E19 | Veilmoth | Decoy | 53 | 0% | 1.25 | 6 | 1.10 | 47 | Dust Double |
| E20 | Hushwick | Hexer | 75 | 5% | 0.90 | 8 | 1.35 | 82 | Wick Snuff |
| E21 | Nestbell | Caller | 94 | 0% | 0.80 | 7 | 1.50 | 60 | Hatch Chime |
| E22 | Geode Wisp | Caster | 106 | 15% | 0.85 | 10 | 1.50 | 86 | Echo Stone |
| E23 | Flintjaw | Breaker | 154 | 35% | 0.65 | 13 | 1.35 | 32 | Crystal Jaw |
| E24 | Waxgrazer | Drainer | 178 | 10% | 0.60 | 12 | 1.25 | 32 | Candle Feast |
| E25 | **Lens Mole** | Lens | 260 | 15% | 0.65 | 15 | 1.35 | 37 | Flare Tunnel |
| E26 | **Sour Duchess** | Pool | 540 | 10% | 0.60 | 16 | 1.35 | 85 | Violet Drip |
| E27 | **The Still Choir** | Seal | 1060 | 25% | 0.50 | 22 | 1.40 | 90 | Quiet Measure |

### Dunes

| ID | Enemy | Role | HP | Armor | Speed | Hit | Period | Reach | Skill |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| E28 | Sandkip | Runner | 26 | 0% | 1.90 | 5 | 0.88 | 28 | Skipstep |
| E29 | Quilltail | Sniper | 38 | 5% | 1.25 | 7 | 1.40 | 100 | Bristle Rain |
| E30 | Sunplate | Guard | 88 | 10% | 0.80 | 9 | 1.30 | 32 | Woven Shield |
| E31 | Scarfjack | Raider | 63 | 0% | 1.45 | 8 | 1.10 | 30 | Loose End |
| E32 | Rattlehorn | Charger | 114 | 10% | 0.90 | 11 | 1.30 | 31 | Drum Charge |
| E33 | Siltmaw | Brawler | 153 | 20% | 0.72 | 13 | 1.40 | 33 | Last Rattle |
| E34 | Spool Seer | Hexer | 107 | 5% | 0.85 | 10 | 1.20 | 83 | Thread Snare |
| E35 | Dune Herald | Leader | 210 | 15% | 0.70 | 13 | 1.40 | 50 | Caravan Song |
| E36 | **Sickle Jack** | Slash | 325 | 10% | 0.72 | 17 | 1.30 | 44 | Scythe Wind |
| E37 | **Reed Sultan** | Charmer | 680 | 15% | 0.54 | 18 | 1.45 | 85 | Borrowed Tune |
| E38 | **Queen Barbel** | Leech | 1260 | 20% | 0.50 | 25 | 1.50 | 44 | Amber Siphon |

### Fen

| ID | Enemy | Role | HP | Armor | Speed | Hit | Period | Reach | Skill |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| E39 | Skimfoot | Skater | 33 | 0% | 1.70 | 5 | 1.00 | 30 | Ripple Step |
| E40 | Adze Bill | Cutter | 57 | 5% | 1.05 | 7 | 1.30 | 30 | Reed Cut |
| E41 | Pond Pike | Hunter | 76 | 0% | 1.15 | 9 | 1.20 | 52 | Long Barb |
| E42 | Kettletoad | Sprayer | 91 | 10% | 0.95 | 9 | 1.30 | 60 | Steam Cone |
| E43 | Scarlet Skiff | Runner | 62 | 0% | 1.95 | 7 | 0.86 | 29 | Wake Ride |
| E44 | Padshield | Guard | 145 | 10% | 0.75 | 11 | 1.40 | 31 | Lotus Cover |
| E45 | Bogknuckle | Bruiser | 205 | 20% | 0.67 | 14 | 1.35 | 33 | Mud Fist |
| E46 | Rainspinner | Weaver | 119 | 5% | 0.90 | 9 | 1.35 | 78 | Dew Net |
| E47 | Spring Eel | Leaper | 132 | 0% | 1.15 | 12 | 1.10 | 32 | Coil Vault |
| E48 | Fen Keeper | Caller | 248 | 25% | 0.63 | 15 | 1.45 | 64 | Blue Flood |
| E49 | **Boil Bishop** | Steam | 370 | 10% | 0.65 | 17 | 1.40 | 64 | Scald Line |
| E50 | **Needle Queen** | Barrage | 790 | 20% | 0.55 | 16 | 1.15 | 87 | Spine Fan |
| E51 | **Mirror Gar** | Reflector | 1490 | 20% | 0.48 | 26 | 1.35 | 45 | Silver Scales |

### Kiln

| ID | Enemy | Role | HP | Armor | Speed | Hit | Period | Reach | Skill |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| E52 | Coal Pop | Spark | 37 | 0% | 1.30 | 6 | 1.10 | 30 | Last Cough |
| E53 | Cinder Pod | Burst | 58 | 5% | 1.20 | 8 | 1.20 | 32 | Flash Husk |
| E54 | Tongbeak | Cutter | 80 | 10% | 1.00 | 8 | 1.15 | 42 | Hot Tongs |
| E55 | Smoke Veil | Lure | 103 | 0% | 0.95 | 10 | 1.40 | 62 | False Flame |
| E56 | Hookclaw | Leaper | 142 | 10% | 1.05 | 12 | 1.25 | 34 | Grapple |
| E57 | Bellows Ox | Driver | 195 | 15% | 0.70 | 14 | 1.50 | 44 | Backdraft |
| E58 | Latchkin | Jailer | 164 | 30% | 0.78 | 13 | 1.20 | 34 | Iron Lock |
| E59 | Ash Potter | Crafter | 151 | 5% | 0.83 | 10 | 1.40 | 74 | Clay Mould |
| E60 | Forge Hook | Binder | 270 | 25% | 0.68 | 13 | 1.55 | 86 | Chain Haul |
| E61 | Flue Lord | Feeder | 319 | 15% | 0.56 | 16 | 1.50 | 40 | Stoke |
| E62 | **Stove King** | Pulse | 440 | 25% | 0.60 | 19 | 1.40 | 39 | Iron Peal |
| E63 | **Soot Roc** | Swoop | 940 | 15% | 0.57 | 19 | 1.30 | 82 | Molten Pinion |
| E64 | **Furnace Whale** | Eruption | 1820 | 30% | 0.46 | 28 | 1.55 | 49 | Kiln Breach |

### Veil

| ID | Enemy | Role | HP | Armor | Speed | Hit | Period | Reach | Skill |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| E65 | Glasswing | Flier | 45 | 0% | 1.75 | 6 | 1.10 | 38 | Cross Shard |
| E66 | Far Lantern | Sniper | 88 | 5% | 1.10 | 9 | 1.35 | 98 | Dim Horizon |
| E67 | Arc Shell | Guard | 110 | 15% | 0.93 | 9 | 1.30 | 33 | Side Screen |
| E68 | Fold Knight | Shifter | 162 | 20% | 0.86 | 12 | 1.30 | 31 | Turnabout |
| E69 | Moonstride | Rider | 146 | 10% | 1.35 | 13 | 1.15 | 31 | Vacant Path |
| E70 | Orbit Scribe | Weaver | 186 | 0% | 0.82 | 11 | 1.30 | 75 | Sky Swap |
| E71 | Halfmoon | Dancer | 228 | 20% | 0.80 | 13 | 1.20 | 36 | Crescent Step |
| E72 | Quartz Ram | Bulwark | 294 | 35% | 0.65 | 16 | 1.40 | 34 | Shard Wall |
| E73 | Halo Smith | Striker | 231 | 10% | 0.75 | 12 | 1.35 | 80 | Star Hammer |
| E74 | Polar Marshal | Captain | 352 | 25% | 0.62 | 16 | 1.40 | 48 | Orbit Guard |
| E75 | **Dawn and Dusk** | Twins | 520 | 15% | 0.68 | 17 | 1.30 | 49 | Shared Orbit |
| E76 | **Sky Auditor** | Judge | 1150 | 25% | 0.52 | 20 | 1.40 | 92 | Weight of Light |
| E77 | **Eclipse Owl** | Eclipse | 2160 | 30% | 0.45 | 26 | 1.40 | 85 | Long Midnight |
