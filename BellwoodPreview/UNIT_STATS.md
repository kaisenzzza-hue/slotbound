# Bellwood Watch · Stats and skills

[Family tree](ROSTER.md) · [Sprite and stat index](source-art/roster.csv) · [Preview data](ui/unit_roster.gd)

All 215 forms have a sample loadout. Press **8 → Unit Collection**, choose a grade and class, then select a form. The five cards run from the base to A2, A3, B2 and B3. In **Compare Branches**, each card pairs the promoted form with its mastery. These figures describe a design study. The preview displays them without simulating combat.

## Reading the numbers

**Basic DPS** is hit divided by attack interval in seconds, rounded to one decimal. It excludes skills, armor, buffs and equipment. Listed hits include promotion, so the proposal's fixed rank multipliers no longer apply. Reach counts road tiles to either side of a post, clipped to tiles 0–12.

For example, an unequipped **Briarshot** deals 24 every 0.80 s, or 30.0 basic DPS. Its two trailing hits can add 14.4 each per shot. Against three unarmored enemies in line that totals 66.0 DPS. **Farshot** trades the extra hits for six tiles of reach and a boss bonus. Against one unarmored boss it deals about 38.0 DPS.

**Skill timing.** A passive applies whenever its condition holds. A timed skill is ready on the first eligible attack and again after the listed cooldown. A skill with no eligible target waits. Basic attacks continue between casts. Counts reset each wave. Zero in the CSV cooldown column means passive. There are 95 passive and 120 timed entries.

**Promotion.** Class targeting persists. Each form uses its own skill in place of the previous one. Matching two copies raises single-target basic DPS by less than twofold. You give up a second post in exchange for space, coverage, a new effect or better use of an item. A higher grade improves the same form's basic DPS. Special has its own curve.

| Grade | Forms | Passive | Timed | Base DPS | Rank 2 DPS | Rank 3 DPS |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Normal | 30 | 30 | 0 | 6.0–11.1 | 10.3–20.0 | 17.8–33.8 |
| Advanced | 30 | 13 | 17 | 7.1–13.0 | 12.4–23.0 | 20.7–39.7 |
| Rare | 30 | 11 | 19 | 8.3–15.4 | 14.4–26.3 | 23.9–45.9 |
| Legendary | 30 | 8 | 22 | 9.6–17.8 | 16.3–29.9 | 27.7–52.0 |
| Rainbow | 30 | 10 | 20 | 10.8–20.2 | 18.2–34.5 | 30.9–58.7 |
| Mythic | 30 | 9 | 21 | 12.0–22.7 | 20.6–38.7 | 34.3–67.1 |
| Secret | 30 | 9 | 21 | 13.2–25.3 | 22.4–43.2 | 38.5–74.3 |
| Special | 5 | 5 | 0 | 4.0 | 7.0–7.1 | 12.0–12.1 |

## Effect rules for future testing

- Target the leader unless specified. Pike prioritizes the fastest. Break ties by progress, then spawn order. A runner has base speed of at least 1.4 tiles/s. Favor groups by counting enemies in the listed radius. Choose targets within reach on one eligible road unless the skill covers a whole road.
- Damage percentages use the listed hit. A direct strike with a stated percentage replaces the normal hit on that attack. Repeats, splash and pierce are additional. Piercing follows the target down the line. Splash hits neighbors and burst includes the center. Repeated bursts are one second apart. An on-kill burst covers one tile. Secondary hits never start another chain.
- Damage bonuses and marks increase damage taken. A mark benefits all attackers. Armor break removes percentage points for everyone, while pierce or ignore bypasses armor for the attacker. Clamp remaining armor to 0–90%. Resolve damage before new effects. Burns ignore armor and tick once per second.
- Column buffs affect other deployed allies in the column. Speed shortens attack interval by dividing it by one plus the bonus. It leaves skill cooldowns unchanged. A buff without its own duration uses the duration in the same clause. Use the strongest overlapping effect of each kind and refresh durations on reapplication.
- Roots stop movement. Stun also pauses ordinary actions. Bosses ignore roots and stuns and halve slows. Reveal makes burrowed foes targetable and precedes target selection in its stated area. Single-target reveal can find a hidden foe. A radius with no duration stays active around the post.
- The strongest grades can affect an entire road. Check wave length, repeated crowd control and boss damage before tuning availability. No costs, acquisition rules, wave changes or runtime combat are included.

## Form directory

[Normal](#normal) · [Advanced](#advanced) · [Rare](#rare) · [Legendary](#legendary) · [Rainbow](#rainbow) · [Mythic](#mythic) · [Secret](#secret) · [Special](#special)

## Normal

| Class | Form | Rank | Hit | Interval | Reach | DPS | Skill | Timing | Effect |
| --- | --- | --- | ---: | ---: | ---: | ---: | --- | --- | --- |
| Bow | **Bow** | 1 | 8 | 0.80 s | 4 | 10.0 | Lead Arrow | Passive | Aim at the enemy nearest the gate. |
| Bow | **Volley** | 2A | 14 | 0.80 s | 4 | 17.5 | Split Reed | Passive | Pierce one trailing foe for 50%. |
| Bow | **Briarshot** | 3A | 24 | 0.80 s | 4 | 30.0 | Briar Fan | Passive | Pierce two trailing foes for 60% each. |
| Bow | **Focus** | 2B | 16 | 0.90 s | 5 | 17.8 | Long Draw | Passive | Cover five tiles on either side of the post. |
| Bow | **Farshot** | 3B | 28 | 0.92 s | 6 | 30.4 | Crown Pin | Passive | Deal +25% damage to bosses. |
| Pike | **Pike** | 1 | 10 | 0.90 s | 3 | 11.1 | Quick Eye | Passive | Strike the fastest foe in reach. |
| Pike | **Intercept** | 2A | 17.5 | 0.90 s | 3 | 19.4 | Trip Wire | Passive | Slow runners by 25% for 1s. |
| Pike | **Snare** | 3A | 30 | 0.90 s | 3 | 33.3 | Leg Hold | Passive | Every third runner hit roots it for 1s. |
| Pike | **Pursuit** | 2B | 15 | 0.75 s | 3 | 20.0 | Hot Trail | Passive | Deal +25% damage to runners. |
| Pike | **Sprint** | 3B | 25 | 0.74 s | 3 | 33.8 | Fleet Fang | Passive | Deal +50% damage to runners. |
| Ward | **Ward** | 1 | 14 | 1.40 s | 3 | 10.0 | Dent | Passive | Break 10 armor for 3s. |
| Ward | **Fracture** | 2A | 24.5 | 1.40 s | 3 | 17.5 | Wedge | Passive | Break 25 armor for 3s. |
| Ward | **Shatter** | 3A | 42 | 1.40 s | 3 | 30.0 | Bare Iron | Passive | Strip all armor for 4s. |
| Ward | **Tremor** | 2B | 23 | 1.32 s | 3 | 17.4 | Rubble | Passive | Splash 40% within 1 tile. |
| Ward | **Quake** | 3B | 39 | 1.30 s | 3 | 30.0 | Stone Wake | Passive | Splash 40% in 1 tile. Break 10 armor for 3s. |
| Spark | **Spark** | 1 | 10 | 1.50 s | 4 | 6.7 | Coal Pop | Passive | Splash 50% within 1 tile. |
| Spark | **Burst** | 2A | 17.5 | 1.50 s | 4 | 11.7 | Fire Bowl | Passive | Splash 50% within 1.5 tiles. |
| Spark | **Bloom** | 3A | 30 | 1.50 s | 4 | 20.0 | Ash Ring | Passive | Splash 50% within 2 tiles. |
| Spark | **Cinder** | 2B | 16 | 1.36 s | 4 | 11.8 | Coal Bite | Passive | Burn the main target for 2/s for 3s. |
| Spark | **Wildfire** | 3B | 28 | 1.38 s | 4 | 20.3 | Brush Fire | Passive | Burn all foes within 1 tile for 2/s for 3s. |
| Tide | **Tide** | 1 | 6 | 1.00 s | 4 | 6.0 | Cool Spray | Passive | Slow the target by 30% for 2s. |
| Tide | **Frost** | 2A | 10.5 | 1.00 s | 4 | 10.5 | Frost Pin | Passive | Slow the target by 40% for 2s. |
| Tide | **Winter** | 3A | 18 | 1.00 s | 4 | 18.0 | Hard Ice | Passive | Slow the target by 50% for 3s. |
| Tide | **Ripple** | 2B | 12 | 1.16 s | 4 | 10.3 | Puddle | Passive | Slow foes within 1 tile by 30% for 2s. |
| Tide | **Flood** | 3B | 21 | 1.18 s | 4 | 17.8 | High Water | Passive | Slow foes within 2 tiles by 30% for 2s. |
| Bell | **Bell** | 1 | 5 | 0.70 s | 4 | 7.1 | Upbeat | Passive | Column allies attack 10% faster. |
| Bell | **Cadence** | 2A | 8.75 | 0.70 s | 4 | 12.5 | Drum Roll | Passive | Column allies attack 15% faster. |
| Bell | **March** | 3A | 15 | 0.70 s | 4 | 21.4 | Quickstep | Passive | Column allies attack 25% faster. |
| Bell | **Signal** | 2B | 10 | 0.78 s | 4 | 12.8 | Bell Mark | Passive | Mark one foe for +10% damage for 2s. |
| Bell | **Beacon** | 3B | 17 | 0.79 s | 4 | 21.5 | Clear Call | Passive | Mark one foe for +20% damage for 2s. |

## Advanced

| Class | Form | Rank | Hit | Interval | Reach | DPS | Skill | Timing | Effect |
| --- | --- | --- | ---: | ---: | ---: | ---: | --- | --- | --- |
| Bow | **Hazel** | 1 | 10 | 0.84 s | 4 | 11.9 | Burr Tip | Passive | Every third hit pierces one foe for 40%. |
| Bow | **Thicket** | 2A | 17 | 0.82 s | 4 | 20.7 | Hedge Row | 4 s | Pierce three foes for 65% and slow 20% for 1s. |
| Bow | **Barb Rain** | 3A | 28 | 0.81 s | 4 | 34.6 | Thorn Shower | 4 s | Pierce four foes for 80% and slow 25% for 2s. |
| Bow | **Lookout** | 2B | 20 | 0.94 s | 5 | 21.3 | High Perch | Passive | Deal +20% damage beyond 3 tiles. |
| Bow | **Hilltop** | 3B | 35 | 0.98 s | 6 | 35.7 | Hill Wind | Passive | Deal +35% beyond 3 tiles or against bosses. |
| Pike | **Reed** | 1 | 12 | 0.92 s | 3 | 13.0 | Reed Whip | Passive | Every fourth hit slows runners 30% for 2s. |
| Pike | **Hook** | 2A | 21 | 0.93 s | 3 | 22.6 | Barbed Tip | 4 s | Root the fastest foe for 1.2s. |
| Pike | **Bramble** | 3A | 34 | 0.88 s | 3 | 38.6 | Hedge Lock | 4 s | Root the two fastest foes for 1.4s. |
| Pike | **Trail** | 2B | 17 | 0.74 s | 3 | 23.0 | Paw Prints | Passive | Strike moving runners twice for 65% each. |
| Pike | **Foxglove** | 3B | 29 | 0.73 s | 3 | 39.7 | Hound Rush | Passive | Double hit runners for 75% each. Ignore 10 armor. |
| Ward | **Oak** | 1 | 17 | 1.42 s | 3 | 12.0 | Oak Split | Passive | Break 12 armor for 3s. Favor armored foes. |
| Ward | **Cleaver** | 2A | 29 | 1.41 s | 3 | 20.6 | Deep Grain | Passive | Break 28 armor for 4s on the most armored foe. |
| Ward | **Heartwood** | 3A | 50 | 1.45 s | 3 | 34.5 | Core Crush | 5 s | Strip armor for 5s and strike again for 70%. |
| Ward | **Timber** | 2B | 27 | 1.30 s | 3 | 20.8 | Log Roll | 4 s | Pierce two foes for 85% and break 15 armor for 3s. |
| Ward | **Landslide** | 3B | 46 | 1.32 s | 3 | 34.8 | Tree Fall | 4 s | Pierce three foes for 95% and root for 1s. |
| Spark | **Morel** | 1 | 12 | 1.52 s | 4 | 7.9 | Puff Cap | Passive | Splash 55% within 1 tile. |
| Spark | **Spore** | 2A | 19 | 1.38 s | 4 | 13.8 | Spore Cloud | 4 s | Splash 90% in 1.5 tiles. Slow 20% for 2s. |
| Spark | **Fairy Ring** | 3A | 33 | 1.42 s | 4 | 23.2 | Mushroom Ring | 5 s | Splash 110% in 2 tiles. Slow 25% for 3s. |
| Spark | **Charcoal** | 2B | 18 | 1.28 s | 4 | 14.1 | Ember Dust | Passive | Burn for 3/s for 3s. Favor unburned foes. |
| Spark | **Kiln** | 3B | 31 | 1.30 s | 4 | 23.8 | Clay Oven | 4 s | Burn foes in 1.5 tiles for 5/s for 4s. |
| Tide | **Pond** | 1 | 7 | 0.98 s | 4 | 7.1 | Brook Chill | Passive | Slow the leader by 32% for 2.5s. |
| Tide | **Rime** | 2A | 12 | 0.96 s | 4 | 12.5 | Thin Ice | Passive | Slow the fastest foe by 44% for 2s. |
| Tide | **Ice Fern** | 3A | 20 | 0.95 s | 4 | 21.1 | Fern Clamp | 4 s | Root for 1s then slow by 45% for 3s. |
| Tide | **Reef** | 2B | 14 | 1.13 s | 4 | 12.4 | Reef Spray | 4 s | Slow three foes by 35% for 3s. |
| Tide | **Estuary** | 3B | 24 | 1.16 s | 4 | 20.7 | River Mouth | 4 s | Slow five foes by 40% for 3s. |
| Bell | **Carillon** | 1 | 6 | 0.72 s | 4 | 8.3 | Little Bells | Passive | Column allies attack 11% faster. |
| Bell | **Minuet** | 2A | 11 | 0.75 s | 4 | 14.7 | Waltz | 4 s | Column allies attack 25% faster for 3s. |
| Bell | **Chorus** | 3A | 18 | 0.73 s | 4 | 24.7 | Round Song | 5 s | Column allies attack 35% faster for 4s. |
| Bell | **Firefly** | 2B | 12 | 0.81 s | 4 | 14.8 | Trail Light | 4 s | Mark two foes for +15% damage for 3s. |
| Bell | **Lamplight** | 3B | 20 | 0.80 s | 4 | 25.0 | Warm Glow | 4 s | Mark three foes for +20% damage for 3s. |

## Rare

| Class | Form | Rank | Hit | Interval | Reach | DPS | Skill | Timing | Effect |
| --- | --- | --- | ---: | ---: | ---: | ---: | --- | --- | --- |
| Bow | **Luna** | 1 | 12 | 0.86 s | 4 | 14.0 | Moon Notch | Passive | Every fourth hit marks for +15% damage for 3s. |
| Bow | **Starfall** | 2A | 20 | 0.83 s | 4 | 24.1 | Falling Stars | 5 s | Strike three foes for 100% and mark +12% for 3s. |
| Bow | **Meteor** | 3A | 34 | 0.84 s | 4 | 40.5 | Meteor Trail | 5 s | Hit four for 110% and mark +18% for 3s. |
| Bow | **Eclipse** | 2B | 23 | 0.95 s | 5 | 24.2 | Dark Moon | Passive | Deal +30% to marked foes. Ignore 12 armor. |
| Bow | **Polestar** | 3B | 40 | 0.96 s | 6 | 41.7 | North Star | 6 s | Hit the highest HP foe for 240% through armor. |
| Pike | **Kestrel** | 1 | 14 | 0.91 s | 3 | 15.4 | Wing Clip | Passive | Every third hit slows the fastest foe 35% for 2s. |
| Pike | **Fetter** | 2A | 23 | 0.89 s | 3 | 25.8 | Ankle Chain | 5 s | Root two runners for 1.5s. |
| Pike | **Chainfrost** | 3A | 39 | 0.86 s | 3 | 45.3 | Ice Chain | 5 s | Root three runners for 2s. Hit each for 80%. |
| Pike | **Glide** | 2B | 20 | 0.76 s | 4 | 26.3 | Low Glide | Passive | Deal +35% to runners past tile 6. |
| Pike | **Comet** | 3B | 34 | 0.74 s | 4 | 45.9 | Tailwind | 5 s | Strike the fastest foe three times for 90%. |
| Ward | **Basalt** | 1 | 20 | 1.44 s | 3 | 13.9 | Flint Edge | Passive | Break 15 armor for 3s. Ignore 5 more. |
| Ward | **Chisel** | 2A | 34 | 1.42 s | 3 | 23.9 | Cut Stone | 5 s | Break 35 armor for 5s. Hit again for 60%. |
| Ward | **Geode** | 3A | 57 | 1.39 s | 3 | 41.0 | Crystal Core | 5 s | Strip armor for 5s. Mark +15% for 3s. |
| Ward | **Echo** | 2B | 31 | 1.28 s | 3 | 24.2 | Rock Echo | 5 s | Splash 65% in 1 tile twice with a 1s delay. |
| Ward | **Aftershock** | 3B | 53 | 1.30 s | 3 | 40.8 | Second Shock | 6 s | Splash 90% twice in 1.5 tiles. Root for 1s. |
| Spark | **Dusk** | 1 | 14 | 1.54 s | 4 | 9.1 | Star Dust | Passive | Splash 60% in 1 tile around the leader. |
| Spark | **Nova** | 2A | 23 | 1.46 s | 4 | 15.8 | Star Pulse | 5 s | Burst twice for 70% in 1.5 tiles. |
| Spark | **Nebula** | 3A | 40 | 1.49 s | 4 | 26.8 | Violet Cloud | 6 s | Burst three times for 65% in 2 tiles. |
| Spark | **Blue Flame** | 2B | 21 | 1.31 s | 4 | 16.0 | Blue Wick | Passive | Burn for 4/s for 3s. Hit burning foes for +15%. |
| Spark | **Nightfire** | 3B | 36 | 1.32 s | 4 | 27.3 | Midnight Oil | 5 s | Burn three foes for 7/s for 4s. Ignore 15 armor. |
| Tide | **Lagoon** | 1 | 8 | 0.96 s | 4 | 8.3 | Salt Frost | Passive | Slow by 35% for 2s. Runners lose 45% instead. |
| Tide | **Hail** | 2A | 14 | 0.97 s | 4 | 14.4 | Hail Stones | 5 s | Root the leader for 2s. Slow bosses 50% for 3s. |
| Tide | **Glacier** | 3A | 24 | 0.98 s | 4 | 24.5 | Ice Shelf | 5 s | Root two for 2s. Slow bosses 60% for 4s. |
| Tide | **Cascade** | 2B | 16 | 1.11 s | 4 | 14.4 | Cold Fall | Passive | Slow foes in 1.5 tiles by 32% for 2s. |
| Tide | **Maelstrom** | 3B | 27 | 1.13 s | 4 | 23.9 | Deep Pool | 5 s | Slow foes in 2 tiles by 48% for 4s. |
| Bell | **Vesper** | 1 | 7 | 0.73 s | 4 | 9.6 | Evening Song | Passive | Column allies gain 12% speed and 5 armor pierce. |
| Bell | **Nocturne** | 2A | 12 | 0.72 s | 4 | 16.7 | Moon Waltz | 5 s | Grant column allies +30% speed for 4s. |
| Bell | **Serenade** | 3A | 20 | 0.71 s | 4 | 28.2 | Silver Song | 6 s | Grant +40% column speed and 10 pierce for 5s. |
| Bell | **Glimpse** | 2B | 14 | 0.83 s | 4 | 16.9 | True Sight | Passive | Mark armored foes for +22% damage for 3s. |
| Bell | **Moonrise** | 3B | 24 | 0.84 s | 4 | 28.6 | Silver Mark | 5 s | Mark three for +25% for 4s. Reveal them for 4s. |

## Legendary

| Class | Form | Rank | Hit | Interval | Reach | DPS | Skill | Timing | Effect |
| --- | --- | --- | ---: | ---: | ---: | ---: | --- | --- | --- |
| Bow | **Sol** | 1 | 14 | 0.88 s | 4 | 15.9 | Sun Tip | Passive | Every third arrow burns for 4/s for 2s. |
| Bow | **Embers** | 2A | 23 | 0.85 s | 4 | 27.1 | Coal Rain | 5 s | Pierce three for 90% and burn for 5/s for 4s. |
| Bow | **Sunflare** | 3A | 39 | 0.85 s | 4 | 45.9 | Solar Rain | 6 s | Pierce five for 100% and burn for 7/s for 4s. |
| Bow | **Gleam** | 2B | 27 | 0.98 s | 5 | 27.6 | Glare | Passive | Ignore 20 armor and deal +25% to burning foes. |
| Bow | **Daybreak** | 3B | 46 | 0.99 s | 6 | 46.5 | Dawn Lance | 6 s | Hit a boss for 300% or the leader for 225%. |
| Pike | **Lionheart** | 1 | 16 | 0.90 s | 3 | 17.8 | Brave Spear | Passive | Slow runners 25% for 2s and ignore 8 armor. |
| Pike | **Halt** | 2A | 27 | 0.92 s | 3 | 29.3 | Gate Lock | 5 s | Root the first three runners for 1.6s. |
| Pike | **Citadel** | 3A | 46 | 0.90 s | 3 | 51.1 | Red Wall | 6 s | Root four runners for 2s. Mark +18% for 3s. |
| Pike | **Joust** | 2B | 23 | 0.77 s | 4 | 29.9 | Sun Charge | 5 s | Pierce three runners for 130% each. |
| Pike | **Sunstride** | 3B | 39 | 0.75 s | 4 | 52.0 | Golden Hoof | 6 s | Pierce four for 130%. Double vs runners. |
| Ward | **Forge** | 1 | 23 | 1.45 s | 3 | 15.9 | Hot Steel | Passive | Break 18 armor for 4s. Burn for 2/s for 2s. |
| Ward | **Anvil** | 2A | 39 | 1.44 s | 3 | 27.1 | Hammer Drop | 5 s | Strip one foe for 4s. Stun it for 1s. |
| Ward | **Crucible** | 3A | 65 | 1.42 s | 3 | 45.8 | Melt Plate | 6 s | Strip two foes for 5s. Burn both for 8/s for 4s. |
| Ward | **Thunder** | 2B | 35 | 1.29 s | 3 | 27.1 | Iron Roll | 5 s | Splash 100% in 1.5 tiles and stun for 1s. |
| Ward | **Caldera** | 3B | 60 | 1.31 s | 3 | 45.8 | Crater Ring | 6 s | Splash 150% in 2 tiles and break 30 armor for 4s. |
| Spark | **Phoenix** | 1 | 16 | 1.55 s | 4 | 10.3 | Feather Fire | Passive | Splash 60% in 1.25 tiles. Target dense packs. |
| Spark | **Halo** | 2A | 27 | 1.52 s | 4 | 17.8 | Golden Ring | 5 s | Burst twice for 90% in 1.5 tiles. |
| Spark | **Corona** | 3A | 46 | 1.53 s | 4 | 30.1 | Solar Halo | 6 s | Burst three times for 85% in 2 tiles. |
| Spark | **Brand** | 2B | 24 | 1.33 s | 4 | 18.0 | Wing Brand | Passive | Burn for 6/s for 4s. Refresh on repeat hits. |
| Spark | **Inferno** | 3B | 41 | 1.35 s | 4 | 30.4 | Ash Wing | 6 s | Burn four for 10/s for 5s. Burst for 60% on kill. |
| Tide | **Oasis** | 1 | 9 | 0.94 s | 4 | 9.6 | Cold Spring | Passive | Slow by 38% for 3s. Favor runners. |
| Tide | **Snowcap** | 2A | 16 | 0.98 s | 4 | 16.3 | Peak Ice | 5 s | Stun for 1.5s then slow 55% for 3s. |
| Tide | **Blizzard** | 3A | 27 | 0.97 s | 4 | 27.8 | Ice Storm | 6 s | Stun two for 2s then slow 60% for 4s. |
| Tide | **Monsoon** | 2B | 18 | 1.09 s | 4 | 16.5 | Rain Sheet | 5 s | Slow foes in 2 tiles by 43% for 4s. |
| Tide | **Deluge** | 3B | 31 | 1.12 s | 4 | 27.7 | Cloud Break | 6 s | Slow foes in 3 tiles by 50% for 5s. |
| Bell | **Regent** | 1 | 8 | 0.74 s | 4 | 10.8 | Regal Bell | Passive | Column allies gain 14% speed and 6 pierce. |
| Bell | **Fanfare** | 2A | 14 | 0.75 s | 4 | 18.7 | Royal Call | 5 s | Grant +34% column speed and 8 pierce for 4s. |
| Bell | **Anthem** | 3A | 23 | 0.72 s | 4 | 31.9 | Crown Song | 6 s | Grant +44% column speed and 14 pierce for 5s. |
| Bell | **Herald** | 2B | 16 | 0.85 s | 4 | 18.8 | Sun Sign | 5 s | Mark the highest HP foe for +32% damage for 4s. |
| Bell | **High Noon** | 3B | 27 | 0.83 s | 4 | 32.5 | Royal Seal | 6 s | Mark two for +36% for 5s. Prioritize bosses. |

## Rainbow

| Class | Form | Rank | Hit | Interval | Reach | DPS | Skill | Timing | Effect |
| --- | --- | --- | ---: | ---: | ---: | ---: | --- | --- | --- |
| Bow | **Aurora** | 1 | 16 | 0.89 s | 5 | 18.0 | Color Shift | Passive | Alternate +20% damage and 20 armor pierce. |
| Bow | **Arc** | 2A | 26 | 0.86 s | 5 | 30.2 | Light Arc | 5 s | Pierce four for 100%. Mark +15% for 3s. |
| Bow | **Sky Ribbon** | 3A | 44 | 0.86 s | 5 | 51.2 | Ribbon Rain | 6 s | Pierce five for 120%. Mark +22% for 4s. |
| Bow | **Mirage** | 2B | 30 | 0.97 s | 6 | 30.9 | Double Image | Passive | Every fourth shot repeats for 125% on the leader. |
| Bow | **Zenith** | 3B | 52 | 1.00 s | 7 | 52.0 | Sky Mirror | 6 s | Hit twice for 160%. Ignore 25 armor on bosses. |
| Pike | **Zephyr** | 1 | 18 | 0.89 s | 3 | 20.2 | Wind Step | Passive | Strike runners twice for 60% each. |
| Pike | **Tangle** | 2A | 30 | 0.87 s | 3 | 34.5 | Silk Trap | 5 s | Root three for 1.8s. Slow runners 40% for 3s. |
| Pike | **Silk Knot** | 3A | 50 | 0.86 s | 3 | 58.1 | Silk Net | 6 s | Root five for 2s. Slow survivors 50% for 4s. |
| Pike | **Gale** | 2B | 26 | 0.76 s | 4 | 34.2 | Crosswind | Passive | Deal +55% to runners and +20% to slowed foes. |
| Pike | **Jetstream** | 3B | 44 | 0.75 s | 4 | 58.7 | Wind Tunnel | 6 s | Strike three for 150%. Repeat for 80% vs runners. |
| Ward | **Agate** | 1 | 26 | 1.46 s | 3 | 17.8 | Gem Edge | Passive | Break 20 armor for 4s. Hit bare foes for +20%. |
| Ward | **Facet** | 2A | 43 | 1.41 s | 3 | 30.5 | Cut Gem | 5 s | Strip two foes for 4s. Hit each for 95%. |
| Ward | **Stardust** | 3A | 72 | 1.40 s | 3 | 51.4 | Dust Cloud | 6 s | Strip three for 5s. Mark each +20% for 4s. |
| Ward | **Pulse** | 2B | 40 | 1.31 s | 3 | 30.5 | Gem Pulse | 5 s | Burst twice for 95% in 1.5 tiles. Ignore 15 armor. |
| Ward | **Supernova** | 3B | 68 | 1.33 s | 3 | 51.1 | Star Quake | 6 s | Burst twice for 120% in 2 tiles. Ignore 25 armor. |
| Spark | **Iris** | 1 | 18 | 1.53 s | 4 | 11.8 | Petal Fire | Passive | Splash 65% in 1.5 tiles on alternate shots. |
| Spark | **Flourish** | 2A | 30 | 1.49 s | 4 | 20.1 | Petal Wheel | 5 s | Burst twice for 100% within 2 tiles. |
| Spark | **Rosette** | 3A | 51 | 1.50 s | 4 | 34.0 | Petal Storm | 6 s | Burst three times for 95% within 2.5 tiles. |
| Spark | **Magenta** | 2B | 27 | 1.34 s | 4 | 20.1 | Rose Flame | Passive | Burn for 7/s for 4s. Ignore 15 armor on hits. |
| Spark | **Sunburst** | 3B | 46 | 1.36 s | 4 | 33.8 | Rose Flare | 6 s | Burn five for 12/s for 5s. Hit burning foes for 80%. |
| Tide | **Coral** | 1 | 10 | 0.93 s | 4 | 10.8 | Sea Ice | Passive | Slow 40% for 3s. Reveal burrows in 1 tile. |
| Tide | **Crystal** | 2A | 18 | 0.99 s | 4 | 18.2 | Cold Snap | 5 s | Root two for 2s. Mark +20% for 4s. |
| Tide | **Diamond** | 3A | 30 | 0.96 s | 4 | 31.3 | Diamond Ice | 6 s | Root three for 2.5s. Mark +25% for 4s. |
| Tide | **Shimmer** | 2B | 20 | 1.08 s | 4 | 18.5 | Pearl Wash | 5 s | Slow four by 48% for 4s. Reveal for 4s. |
| Tide | **Sea Glass** | 3B | 34 | 1.10 s | 4 | 30.9 | Glass Tide | 6 s | Slow six by 55% for 5s. Reveal for 5s. |
| Bell | **Lyra** | 1 | 9 | 0.75 s | 4 | 12.0 | Bright Chord | Passive | Column allies gain 15% speed and 8 pierce. |
| Bell | **Harmony** | 2A | 16 | 0.77 s | 4 | 20.8 | Two Voices | 5 s | Grant +36% column speed and 12 pierce for 4s. |
| Bell | **Symphony** | 3A | 27 | 0.76 s | 4 | 35.5 | Full Choir | 6 s | Grant +45% column speed and 18 pierce for 5s. |
| Bell | **Glisten** | 2B | 18 | 0.86 s | 4 | 20.9 | Color Note | Passive | Mark two foes for +20% damage for 3s. |
| Bell | **Radiance** | 3B | 31 | 0.88 s | 4 | 35.2 | Light Chorus | 6 s | Mark four for +32% for 5s. Break 15 armor for 3s. |

## Mythic

| Class | Form | Rank | Hit | Interval | Reach | DPS | Skill | Timing | Effect |
| --- | --- | --- | ---: | ---: | ---: | ---: | --- | --- | --- |
| Bow | **Drake** | 1 | 18 | 0.90 s | 5 | 20.0 | Drake Tooth | Passive | Every third shot pierces two for 70% each. |
| Bow | **Fang Rain** | 2A | 30 | 0.88 s | 5 | 34.1 | Fang Volley | 6 s | Pierce five for 115%. Burn each for 9/s for 4s. |
| Bow | **Wyrmflight** | 3A | 50 | 0.87 s | 5 | 57.5 | Wyrm Breath | 7 s | Pierce six for 125%. Repeat at 60% on burning foes. |
| Bow | **Keenfire** | 2B | 34 | 0.99 s | 6 | 34.3 | Heart Hunt | Passive | Deal +45% to foes below half health. |
| Bow | **Heartsear** | 3B | 59 | 1.01 s | 7 | 58.4 | Heart Flame | 7 s | Hit for 240% or 400% below half health. |
| Pike | **Vanguard** | 1 | 20 | 0.88 s | 3 | 22.7 | Red Pennant | Passive | Each runner hit grants +25% speed for 2s. |
| Pike | **Barb** | 2A | 34 | 0.88 s | 4 | 38.6 | Briar Wall | 6 s | Root four runners for 2s. Burn for 6/s for 4s. |
| Pike | **Redoubt** | 3A | 56 | 0.85 s | 4 | 65.9 | Fortress | 7 s | Root six for 2.5s. Burn runners for 10/s for 5s. |
| Pike | **Lancer** | 2B | 29 | 0.75 s | 4 | 38.7 | Horn Charge | Passive | Every third hit triples against runners. |
| Pike | **Stampede** | 3B | 49 | 0.73 s | 4 | 67.1 | Wild Charge | 7 s | Hit five for 140%. Strike runners again for 120%. |
| Ward | **Aegis** | 1 | 29 | 1.47 s | 3 | 19.7 | Shield Bite | Passive | Break 24 armor for 4s. Mark +12% for 2s. |
| Ward | **Sunder** | 2A | 49 | 1.45 s | 3 | 33.8 | Red Hammer | 6 s | Strip three for 5s. Stun armored foes for 1.5s. |
| Ward | **Ruin** | 3A | 82 | 1.43 s | 3 | 57.3 | Iron Fall | 7 s | Strip four for 6s. Hit each for 140% after 1s. |
| Ward | **Fault** | 2B | 45 | 1.32 s | 3 | 34.1 | Fault Line | 6 s | Splash 160% in 2 tiles. Repeat at 70% after 1s. |
| Ward | **Rift** | 3B | 77 | 1.34 s | 3 | 57.5 | Deep Rift | 7 s | Splash 190% in 2.5 tiles. Stun for 1.5s. |
| Spark | **Salamander** | 1 | 20 | 1.51 s | 4 | 13.2 | Fire Skin | Passive | Splash 70% in 1.5 tiles against burning foes. |
| Spark | **Ashfall** | 2A | 34 | 1.48 s | 4 | 23.0 | Ash Cloud | 6 s | Burst twice for 115% in 2 tiles. Slow 30% for 3s. |
| Spark | **Pyre** | 3A | 58 | 1.50 s | 4 | 38.7 | Pyre Crown | 7 s | Burst three times for 105% in 3 tiles. |
| Spark | **Scorch** | 2B | 31 | 1.36 s | 4 | 22.8 | Hot Foot | Passive | Burn for 9/s for 4s. Double ticks on runners. |
| Spark | **Firestorm** | 3B | 53 | 1.37 s | 4 | 38.7 | Fire Spiral | 7 s | Burn six for 15/s for 5s. Mark +18% for 4s. |
| Tide | **Leviathan** | 1 | 11 | 0.92 s | 5 | 12.0 | Fang Chill | Passive | Slow by 42% for 3s. Bite slowed foes for +30%. |
| Tide | **Ice Fang** | 2A | 20 | 0.97 s | 5 | 20.6 | Frozen Jaw | 6 s | Root three foes for 2s and break 25 armor for 4s. |
| Tide | **Permafrost** | 3A | 34 | 0.99 s | 5 | 34.3 | Deep Freeze | 7 s | Root four for 3s. Bosses lose 40 armor for 5s. |
| Tide | **Undertow** | 2B | 22 | 1.07 s | 5 | 20.6 | Red Current | 6 s | Slow five by 52% for 5s. Mark +14% for 3s. |
| Tide | **Tsunami** | 3B | 38 | 1.10 s | 5 | 34.5 | Tidal Wall | 7 s | Slow a road by 58% for 5s. Reveal for 5s. |
| Bell | **Clarion** | 1 | 10 | 0.76 s | 5 | 13.2 | Horn Call | Passive | Column allies gain 17% speed and 10 pierce. |
| Bell | **War Hymn** | 2A | 18 | 0.79 s | 5 | 22.8 | Crimson Song | 6 s | Grant +42% column speed and 16 pierce for 5s. |
| Bell | **Overture** | 3A | 30 | 0.78 s | 5 | 38.5 | Dawn Chorus | 7 s | Grant +50% column speed and 20 pierce for 6s. |
| Bell | **Torch** | 2B | 20 | 0.87 s | 5 | 23.0 | Torchlight | 6 s | Mark three for +36% for 5s. Burn for 5/s for 4s. |
| Bell | **Sun Choir** | 3B | 35 | 0.90 s | 5 | 38.9 | Sun Chant | 7 s | Mark five for +38% for 6s. Burn for 8/s for 5s. |

## Secret

| Class | Form | Rank | Hit | Interval | Reach | DPS | Skill | Timing | Effect |
| --- | --- | --- | ---: | ---: | ---: | ---: | --- | --- | --- |
| Bow | **Whisper** | 1 | 20 | 0.91 s | 5 | 22.0 | Ghost Arrow | Passive | Ignore 25 armor. Reveal the target for 3s. |
| Bow | **Veil** | 2A | 33 | 0.87 s | 5 | 37.9 | Veil Cut | 6 s | Pierce five for 120% through armor. Reveal for 5s. |
| Bow | **Blackthorn** | 3A | 55 | 0.86 s | 5 | 64.0 | Black Rain | 8 s | Pierce a road for 145%. Mark +20% for 5s. |
| Bow | **Tracer** | 2B | 38 | 1.00 s | 6 | 38.0 | Ghost Trail | Passive | Fourth shot deals 250% and ignores armor. |
| Bow | **Nightfall** | 3B | 65 | 1.02 s | 7 | 63.7 | Final Dusk | 8 s | Hit for 350% through armor. Repeat 120% vs bosses. |
| Pike | **Phantom** | 1 | 22 | 0.87 s | 4 | 25.3 | First Shadow | Passive | First hit on each runner roots it for 1s. |
| Pike | **Tether** | 2A | 37 | 0.86 s | 4 | 43.0 | Soul Thread | 6 s | Root five for 2s. Repeat 80% on rooted foes. |
| Pike | **Lockstep** | 3A | 63 | 0.86 s | 4 | 73.3 | Ghost Chain | 8 s | Root a road for 2.5s. Slow 60% for 5s. |
| Pike | **Shade** | 2B | 32 | 0.74 s | 5 | 43.2 | Shade Leap | Passive | Hit the two fastest foes for 85% each. |
| Pike | **Slipstream** | 3B | 55 | 0.74 s | 5 | 74.3 | Silent Rush | 8 s | Strike all runners for 200% and the leader for 150%. |
| Ward | **Obsidian** | 1 | 32 | 1.46 s | 3 | 21.9 | Black Glass | Passive | Break 28 armor for 4s. Reveal in 2 tiles. |
| Ward | **Pick** | 2A | 54 | 1.44 s | 3 | 37.5 | Void Pick | 6 s | Strip three for 5s. Mark +28% for 4s. |
| Ward | **Splinter** | 3A | 90 | 1.42 s | 3 | 63.4 | Shard Rain | 8 s | Strip a road for 6s. Hit armored foes for 150%. |
| Ward | **Hollow** | 2B | 49 | 1.30 s | 4 | 37.7 | Hollow Ring | 6 s | Burst twice for 130% in 2 tiles through armor. |
| Ward | **Collapse** | 3B | 84 | 1.32 s | 4 | 63.6 | Cave In | 8 s | Burst three times for 115% in 3 tiles. Stun 2s. |
| Spark | **Hex** | 1 | 22 | 1.49 s | 5 | 14.8 | Hex Spark | Passive | Splash 70% in 1.5 tiles. Favor marked foes. |
| Spark | **Wick** | 2A | 38 | 1.50 s | 5 | 25.3 | Pale Wick | 6 s | Burst twice for 130% in 2 tiles. Mark +20% for 4s. |
| Spark | **Ghostfire** | 3A | 64 | 1.48 s | 5 | 43.2 | Ghost Bloom | 8 s | Burst three times for 125% in 3 tiles. Reveal 6s. |
| Spark | **Curse** | 2B | 34 | 1.35 s | 5 | 25.2 | Night Curse | Passive | Burn for 11/s for 4s. Spread on kill in 1 tile. |
| Spark | **Ebon Ash** | 3B | 58 | 1.34 s | 5 | 43.3 | Ash Eclipse | 8 s | Burn a road for 17/s for 6s. Burst 90% on kill. |
| Tide | **Mist** | 1 | 12 | 0.91 s | 5 | 13.2 | Cold Veil | Passive | Slow 45% for 3s and reveal within 2 tiles. |
| Tide | **Dew** | 2A | 22 | 0.98 s | 5 | 22.4 | Dew Trap | 6 s | Root four for 2.5s. Mark +30% for 4s. |
| Tide | **Whiteout** | 3A | 37 | 0.96 s | 5 | 38.5 | Snow Veil | 8 s | Root a road for 3s. Bosses lose all armor for 6s. |
| Tide | **Eddy** | 2B | 24 | 1.06 s | 5 | 22.6 | Black Eddy | 6 s | Slow six by 55% for 5s. Reveal for 6s. |
| Tide | **Whirlpool** | 3B | 42 | 1.09 s | 5 | 38.5 | Void Pool | 8 s | Slow a road 60% for 6s. Mark +25% for 5s. |
| Bell | **Hush** | 1 | 11 | 0.77 s | 5 | 14.3 | Quiet Beat | Passive | Column allies gain 18% speed and 12 pierce. |
| Bell | **Lullaby** | 2A | 20 | 0.80 s | 5 | 25.0 | Sleep Song | 6 s | Grant +45% column speed for 5s. Stun two for 1s. |
| Bell | **Silence** | 3A | 33 | 0.77 s | 5 | 42.9 | Still Night | 8 s | Grant +55% column speed for 7s. Stun four for 2s. |
| Bell | **Cipher** | 2B | 22 | 0.88 s | 5 | 25.0 | Hidden Sign | 6 s | Mark four for +40% for 5s. Reveal the road for 5s. |
| Bell | **Revelation** | 3B | 38 | 0.89 s | 5 | 42.7 | Last Light | 8 s | Mark a road +42% for 6s. Reveal all roads for 6s. |

## Special

| Class | Form | Rank | Hit | Interval | Reach | DPS | Skill | Timing | Effect |
| --- | --- | --- | ---: | ---: | ---: | ---: | --- | --- | --- |
| Moth | **Moth** | 1 | 4 | 1.00 s | 4 | 4.0 | Dust Lamp | Passive | Reveal burrows within 1 tile of the post. |
| Moth | **Wisp** | 2A | 7 | 1.00 s | 4 | 7.0 | Soft Light | Passive | Reveal burrows within 2 tiles of the post. |
| Moth | **Moonveil** | 3A | 12 | 1.00 s | 4 | 12.0 | Full Moon | Passive | Reveal all burrows on this road. |
| Moth | **Lantern** | 2B | 6 | 0.84 s | 4 | 7.1 | Lamp Mark | Passive | Reveal and mark the target +10% for 2s. |
| Moth | **Daystar** | 3B | 11 | 0.91 s | 4 | 12.1 | Double Lamp | Passive | Reveal and mark two in 1 tile for +10% for 2s. |
