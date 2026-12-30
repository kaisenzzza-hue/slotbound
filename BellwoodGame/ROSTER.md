# Bellwood Watch · Units and imprints

[Player guide](README.md) · [All 215 stat and skill records](tests/fixtures/preview_roster.csv) · [All 31 source imprints](tests/fixtures/preview_imprints.csv) · [Verification](tests/acceptance.md)

Open **Rank** with **G** on the field. Select a rarity, family and form to inspect its art, health, hit, interval, base DPS, reach, skill, cooldown and imprint capacity. **View Imprint** shows the family's gift at levels I through V. Click a deployed unit and open **Imprints** to see what it actually carries. **Source** identifies what the unit gives when absorbed. Only **Held** imprints grant combat effects.

## Experience and awakening

During preparation, select a defender and click **Growth** or press **I**. The [record](verification/phase14/growth.png) shows earned milestones, the next form on each available branch and the class awakening. **K** or **Lock Unit** protects the selected defender from retirement and from being spent as a donor. Locked units can move, train, use equipment and receive imprints or promotions. Undo with **Z** before battle. Long Watch's **Regroup** restores the entire opening plan, including its locks.

**Each victory grants 1 XP per deployed unit**, even if it fell. Level equals XP plus one, capped at level 10. Allies waiting off the field, joining after victory, or returning as new Long Watch replacements start with zero XP. Defeat and retry grant none. Check [Details](verification/phase14/xp_details.png) for individual results. The next plan receives earned XP once. A final victory shows the result and ends the run. Restarting resets unit growth.

In a 12-wave Classic run, an ally must fight by wave 3 to earn nine victories before the final battle. Later arrivals can still level up, but some awakenings need a longer run than Classic permits. Long Watch runs for 60 waves with its own fixed cast. The list below describes what each form can do at the relevant level, regardless of when it joins.

**Keep the experienced unit as the receiver.** It retains its XP and lock through either promotion branch, absorption and training. The donor leaves with its XP. An imprint's level I–V, an item's upgrade level, a unit's rank 1–3, and battle XP are independent. [Promotion comparisons](verification/phase14/evolution.png) use the same level on both forms and exclude gear, traits and temporary modifiers. The field card includes gear and opening trait effects.

These are Bellwood balance choices. Bonuses accumulate against the form's base stats before equipment and traits.

| Level | Benefit |
| --- | --- |
| 1 | Base form stats |
| 2 and 6 | +5% maximum HP each, +10% total, rounded to the nearest HP |
| 3 and 7 | +5% hit each, +10% total |
| 4 and 8 | +5% attack speed each, +10% total. Divide the base interval by 1.05 or 1.10. |
| 5 | Timed skills recharge 10% sooner. Forms with passive skills ignore 5 armor on direct hits. This follows the current form after a promotion. |
| 9 | Gain the class bonus listed below |
| 10 | [Awaken automatically](verification/phase14/mastery.png) once rank 3 is reached on either branch |

Each awakened defender gets one use of its ability per battle. The latest trigger appears under the party list. The four attacking abilities fire on the first eligible strike, even when there are no extra targets. Their extra hits use the defender's hit stat and go through normal damage mitigation. Stun, silence and skill lock delay a trigger. Reduced motion keeps the static halo and text while hiding bursts and level-up particles.

| Class | Level 9 | Awakening |
| --- | --- | --- |
| Bow | +12 px reach | **Starflight** pierces up to three additional visible foes behind the primary target for 75% hit each. |
| Pike | +10 px/s movement | **Briar Rush** closes to 26 px and sweeps the forward half-circle within 55 px for 75% hit, including a surviving primary target. Root prevents the dash. |
| Ward | +5 armor | **Oak Sanctum** grants a [20 HP barrier](verification/phase14/gift_2.png) to the Ward and allies within 86 px at deployment. Overlapping Wards set the same 20 HP limit. Equipment shields absorb damage first. |
| Spark | Ignore 10 more armor | **Storm Thread** [chains](verification/phase14/gift_3.png) to up to three distinct nearby foes for 60% hit each, with at most 75 px per jump. |
| Tide | +12 px reach | **Ice Bloom** freezes visible non-boss foes within 55 px of the target for 1.5 seconds. |
| Bell | +3 HP per regular heal | **Daybreak** revives the first fallen teammate in party order with 35% maximum HP while the Bell is alive. A complete wipe still loses. |
| Moth | +12 px reach | **Moon Sight** triggers on contact within reach, including a hidden foe. It reveals all present enemies and breaks 25 armor for four seconds. Later arrivals are unaffected. |

## Combining allies

Drag the donor onto the receiver during preparation. Confirming spends the donor. Its equipment returns to the pouch at its current level. If the pouch lacks space, make room first. The receiver keeps its position and gear. **Z** undoes the last planning change until combat starts.

- **Promote** two allies of the same family and rank. A family requires the same class and rarity. Two rank 1 allies give a choice of two rank 2 forms. Combine two rank 2 allies to master the receiver's branch, even if the donor chose the other one. The new form takes over the base profile and skill. Existing imprints stay with the receiver.
- **Absorb** across any classes or rarities. The receiver gets the donor's source imprint at I or raises its existing copy by one level. At V that imprint cannot be raised again. The donor's inherited seals leave with it.
- With one full slot, the confirmation identifies which seal will leave. With multiple full slots, [pick the one to replace](verification/replace.png) before confirming. A repeated seal never needs an extra slot.

For example, two Advanced Hazels can become [Thicket or Lookout](verification/family_promotion.png). Dropping a Lookout onto Thicket and confirming promotion makes Barb Rain. Dropping Thicket onto Lookout makes Hilltop. Absorbing either gives Dust Veil.

| Rarity | Families | Forms | Imprint slots per unit |
| --- | ---: | ---: | ---: |
| Normal | 6 | 30 | 1 |
| Advanced | 6 | 30 | 2 |
| Rare | 6 | 30 | 3 |
| Legendary | 6 | 30 | 4 |
| Rainbow | 6 | 30 | 5 |
| Mythic | 6 | 30 | 5 |
| Secret | 6 | 30 | 5 |
| Special | 1 | 5 | 3 |

Mythic and Secret share their class's Rainbow imprint, as specified in the Preview catalog. Special Moth gives Pollen Pin. [Moonstone](CORES.md#fate-stones) grants scouting and a rank 1 Moth that joins the field automatically if space allows. Wild Concord and Night Atlas require Bow, Pike, Ward, Spark, Tide and Bell. Moth can accompany them.

## Promotion paths

The number is the one-based family column in [Bellwood's 32 × 32 sprite sheet](art/watch-215.png). Each route starts at the base form. The two entries under each branch are ranks 2 and 3.

| No. | Rarity | Class | Base | Branch A | Branch B | Source imprint |
| ---: | --- | --- | --- | --- | --- | --- |
| 1 | Normal | Bow | Bow | Volley → Briarshot | Focus → Farshot | Double Nock |
| 2 | Normal | Pike | Pike | Intercept → Snare | Pursuit → Sprint | Thorn Line |
| 3 | Normal | Ward | Ward | Fracture → Shatter | Tremor → Quake | Knot Mallet |
| 4 | Normal | Spark | Spark | Burst → Bloom | Cinder → Wildfire | Coal Skip |
| 5 | Normal | Tide | Tide | Frost → Winter | Ripple → Flood | Rising Brook |
| 6 | Normal | Bell | Bell | Cadence → March | Signal → Beacon | Drumroll |
| 7 | Advanced | Bow | Hazel | Thicket → Barb Rain | Lookout → Hilltop | Dust Veil |
| 8 | Advanced | Pike | Reed | Hook → Bramble | Trail → Foxglove | Bramble Hook |
| 9 | Advanced | Ward | Oak | Cleaver → Heartwood | Timber → Landslide | Stump Lock |
| 10 | Advanced | Spark | Morel | Spore → Fairy Ring | Charcoal → Kiln | Nettle Ink |
| 11 | Advanced | Tide | Pond | Rime → Ice Fern | Reef → Estuary | Shell Pool |
| 12 | Advanced | Bell | Carillon | Minuet → Chorus | Firefly → Lamplight | Sap Tithe |
| 13 | Rare | Bow | Luna | Starfall → Meteor | Eclipse → Polestar | Reed Arc |
| 14 | Rare | Pike | Kestrel | Fetter → Chainfrost | Glide → Comet | Wolf Whistle |
| 15 | Rare | Ward | Basalt | Chisel → Geode | Echo → Aftershock | Burst Husk |
| 16 | Rare | Spark | Dusk | Nova → Nebula | Blue Flame → Nightfire | Cold Cinder |
| 17 | Rare | Tide | Lagoon | Hail → Glacier | Cascade → Maelstrom | High Water |
| 18 | Rare | Bell | Vesper | Nocturne → Serenade | Glimpse → Moonrise | Last Toll |
| 19 | Legendary | Bow | Sol | Embers → Sunflare | Gleam → Daybreak | Kite Fall |
| 20 | Legendary | Pike | Lionheart | Halt → Citadel | Joust → Sunstride | Glass Twin |
| 21 | Legendary | Ward | Forge | Anvil → Crucible | Thunder → Caldera | Fault Ring |
| 22 | Legendary | Spark | Phoenix | Halo → Corona | Brand → Inferno | Star Shower |
| 23 | Legendary | Tide | Oasis | Snowcap → Blizzard | Monsoon → Deluge | Spring Back |
| 24 | Legendary | Bell | Regent | Fanfare → Anthem | Herald → High Noon | Mirror Chime |
| 25 | Rainbow | Bow | Aurora | Arc → Sky Ribbon | Mirage → Zenith | Held Noon |
| 26 | Rainbow | Pike | Zephyr | Tangle → Silk Knot | Gale → Jetstream | Lantern Wake |
| 27 | Rainbow | Ward | Agate | Facet → Stardust | Pulse → Supernova | Oak Decree |
| 28 | Rainbow | Spark | Iris | Flourish → Rosette | Magenta → Sunburst | Kiln Giant |
| 29 | Rainbow | Tide | Coral | Crystal → Diamond | Shimmer → Sea Glass | Salt Rain |
| 30 | Rainbow | Bell | Lyra | Harmony → Symphony | Glisten → Radiance | Ghost Choir |
| 31 | Special | Moth | Moth | Wisp → Moonveil | Lantern → Daystar | Pollen Pin |
| 32 | Mythic | Bow | Drake | Fang Rain → Wyrmflight | Keenfire → Heartsear | Held Noon |
| 33 | Mythic | Pike | Vanguard | Barb → Redoubt | Lancer → Stampede | Lantern Wake |
| 34 | Mythic | Ward | Aegis | Sunder → Ruin | Fault → Rift | Oak Decree |
| 35 | Mythic | Spark | Salamander | Ashfall → Pyre | Scorch → Firestorm | Kiln Giant |
| 36 | Mythic | Tide | Leviathan | Ice Fang → Permafrost | Undertow → Tsunami | Salt Rain |
| 37 | Mythic | Bell | Clarion | War Hymn → Overture | Torch → Sun Choir | Ghost Choir |
| 38 | Secret | Bow | Whisper | Veil → Blackthorn | Tracer → Nightfall | Held Noon |
| 39 | Secret | Pike | Phantom | Tether → Lockstep | Shade → Slipstream | Lantern Wake |
| 40 | Secret | Ward | Obsidian | Pick → Splinter | Hollow → Collapse | Oak Decree |
| 41 | Secret | Spark | Hex | Wick → Ghostfire | Curse → Ebon Ash | Kiln Giant |
| 42 | Secret | Tide | Mist | Dew → Whiteout | Eddy → Whirlpool | Salt Rain |
| 43 | Secret | Bell | Hush | Lullaby → Silence | Cipher → Revelation | Ghost Choir |

## How to read combat stats

Each form uses its Preview hit, attack interval, skill and cooldown. Base DPS divides hit by interval, before armor, items, skills and buffs. The 95 passives include conditional attacks and auras. The 120 timed skills start ready, activate on eligible attacks and count down in simulated time. A skill can wait for a valid target or ally. Gold charge bars show timed skill progress.

Bellwood supplies the following arena rules where Preview describes a different field or leaves the behavior open.

- Health at rank 1 is 52 for Bow, 96 for Pike, 140 for Ward, 54 for Spark, 61 for Tide, 62 for Bell and 52 for Moth. Ranks 2 and 3 use 1.55× and 2.4×, rounded to whole HP. Pikes reach 149 and 230 HP after promotion. They move at 58 pixels per second before bonuses. Wards have 25 armor. Rarity changes the profile and slot count. It adds no second damage multiplier.
- Ranged reach uses 24 pixels per tile. Pike and Ward use 43 and 29 pixels at three tiles, plus 24 per extra tile. Area effects and pushes use 30 pixels per tile. A piercing hit follows the attack direction behind its target, within 22 pixels on either side of the line. A burst repeats around the original impact point at one-second intervals.
- The field allows free movement. A post means a deployed ally. Columns mean the west, middle and east starting groups. Roads mean the upper, middle and lower thirds of the grass. An enemy's row follows its current position. A row-wide attack uses the target's row. Recurring effects tied to a bearer use its starting row. A leader is the westernmost eligible foe. The Normal Bow uses the closest visible foe. Tile 6 means the midpoint at x = 408.
- Every Bell heals the other living ally missing the most HP within 86 pixels for 8, 10 or 12 HP by rank. When nobody qualifies, it holds one ready heal. After healing, it waits two seconds. See [combat balance](BALANCE.md). Normal Bell haste uses this radius. Higher-grade group buffs use the starting group. Same-type slows, breaks, damage marks and group bonuses use the strongest active value. Equal values retain the longer time. A weaker effect can resume when the stronger one expires.
- Bosses resist half of a slow and ignore root, stun, retreat, knockback and execution. Root stops movement. Stun also interrupts attacks. Ordinary burns use the strongest remaining tick each second. Torch Song ticks separately. A burn that bursts or spreads on defeat also triggers if the initial strike kills. Overlapping targets can take damage from more than one effect.

## Imprint effects in the clearing

[Held seals and source](verification/multi_imprint.png) · [Imprint atlas](art/watch-imprints.png) · [Original trigger and effect text](tests/fixtures/preview_imprints.csv)

- Shell Pool protects the party from one ordinary hit during its listed duration after the bearer's group rings. Spring Back heals the first wounded ally for up to 10 HP if still alive and boosts the bearer's attack speed for four seconds.
- Sap Tithe tracks each bearer's own kills through a four-wave chapter. Reaching the threshold restores 10 HP to each living ally once per chapter. High Water grants 48 extra pixels of reach and bonus damage for four seconds when a foe first crosses west of midfield.
- Bramble Hook and Wolf Whistle move ordinary foes east, stopping at the field edge. Ring triggers use the bearer's starting group. Fault Ring strikes the leader of each occupied row. Kiln Giant strikes within 30 pixels of x = 283, 376 and 468 on the centerline of the bearer's starting row.
- Salt Rain hits visible foes in the starting row. Lantern Wake and Ghost Choir target that row's visible leader. Pollen Pin shrinks and slows for three seconds and suppresses healing for one second. Imprint echoes do not recursively trigger further hit chains.

| Imprint | Stat | I · II · III · IV · V |
| --- | --- | --- |
| Double Nock | Echo damage (%) | 30 · 40 · 55 · 70 · 90 |
| Thorn Line | Piercing hit (%) | 25 · 32 · 40 · 50 · 65 |
| Knot Mallet | Heavy hit (%) | 20 · 28 · 36 · 44 · 55 |
| Coal Skip | Ember spread (%) | 18 · 24 · 30 · 36 · 45 |
| Rising Brook | Next hit (%) | 50 · 70 · 90 · 120 · 150 |
| Drumroll | Speed per stack (%) | 3 · 4 · 5 · 6 · 7 |
| Dust Veil | Healing blocked (%) | 30 · 45 · 60 · 75 · 100 |
| Bramble Hook | Push distance (tiles) | 0.4 · 0.6 · 0.8 · 1.0 · 1.2 |
| Stump Lock | Root time (s) | 0.4 · 0.55 · 0.7 · 0.85 · 1.0 |
| Nettle Ink | Burn per tick (HP) | 2 · 3 · 4 · 5 · 7 |
| Shell Pool | Shield duration (s) | 2 · 3 · 4 · 5 · 6 |
| Sap Tithe | Defeats needed | 12 · 10 · 9 · 8 · 6 |
| Reed Arc | Chain damage (%) | 20 · 27 · 34 · 42 · 50 |
| Wolf Whistle | Retreat time (s) | 0.4 · 0.55 · 0.7 · 0.85 · 1.0 |
| Burst Husk | Blast damage (%) | 60 · 80 · 100 · 125 · 150 |
| Cold Cinder | Slow (%) | 20 · 25 · 30 · 35 · 40 |
| High Water | Damage bonus (%) | 15 · 22 · 29 · 36 · 45 |
| Last Toll | Health cutoff (%) | 6 · 8 · 10 · 12 · 15 |
| Kite Fall | Landing damage (%) | 90 · 110 · 130 · 155 · 180 |
| Glass Twin | Echo share (%) | 10 · 14 · 18 · 22 · 26 |
| Fault Ring | Pulse damage (%) | 50 · 65 · 80 · 95 · 115 |
| Star Shower | Impact damage (%) | 80 · 100 · 120 · 140 · 165 |
| Spring Back | Return boost (%) | 20 · 30 · 40 · 50 · 60 |
| Mirror Chime | Double strength (%) | 20 · 30 · 40 · 50 · 65 |
| Held Noon | Pause time (s) | 0.6 · 0.8 · 1.0 · 1.2 · 1.5 |
| Lantern Wake | Afterimage hit (%) | 30 · 40 · 50 · 60 · 75 |
| Oak Decree | Armor reduction (pts) | 8 · 11 · 14 · 17 · 20 |
| Kiln Giant | Giant strike (%) | 55 · 70 · 85 · 100 · 120 |
| Salt Rain | Rain damage (%) | 8 · 10 · 12 · 14 · 17 |
| Ghost Choir | Singer damage (%) | 15 · 20 · 25 · 30 · 40 |
| Pollen Pin | Slow (%) | 18 · 24 · 30 · 36 · 42 |

## Saves and scope

The arena keeps its v1 checkpoint format. An old unit without a grade loads as Normal, and a previous single imprint keeps its level. The checkpoint includes forms, XP, protection, held imprints, equipment and chapter progress. Older units start at level 1 and unlocked. No past waves are credited retroactively. The source reads combat revisions 1–3. New fights and plans with growth data use revision 3 to protect them against earlier builds. Combat reloads by replaying the saved formation to its recorded step. A battle first saved under older combat rules can resolve differently after an update.

The game uses the original Bellwood art and data. The six [regional enemy sets](ENEMIES.md) include 77 opponents, 18 of them bosses. A unit has a separate [trait slot](TRAITS.md) at each rank. Promotion confirms a new shield for the receiver. Absorption preserves its existing shields. Neither action transfers the donor's badges.
