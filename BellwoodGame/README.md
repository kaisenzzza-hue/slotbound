# Bellwood Watch · Reels, cores and open-field battles

**Play [Endless Watch](ENDLESS.md)** with the [local macOS launcher](builds/Bellwood-Watch-0.15.0-endless/Play%20Bellwood%20Watch.command) or the [0.15.0-endless ZIP](builds/Bellwood-Watch-0.15.0-endless.zip). Close any running copy first. Open **New Game → Endless**, choose a difficulty and select **Start Endless**. Each fifth wave brings a boss. Defeat ends the attempt.

The launcher uses your installed Godot 4.8 and the same saves as the source project. Keep the launcher beside its game pack. The [older 0.12 build](RELEASE.md#bellwood-watch-0120-rc1) predates Endless, [unit growth and awakenings](ROSTER.md#experience-and-awakening), the [Moonrise title screen](UI.md#choosing-a-watch) and [automatic Fate arrivals](#classic-command-and-hearts). It may show newer slots as protected.

Open [project.godot](project.godot) in Godot 4.8, let the editor import the art and audio, then press F5. The 640 × 360 canvas scales to a 1280 × 720 window with nearest-neighbor sampling. Restored battles open paused.

[Interface guide](UI.md) · [Reading the battlefield](UI.md#preparing-the-field) · [Test results](tests/acceptance.md)

## Start here

F5 opens the [animated title](verification/moonrise/Moonrise.gif). Choose **Tutorial** for a short practice battle or **New Game** to [choose a campaign and difficulty](verification/endless/campaigns.png). When a readable save exists, **Continue** opens [save previews](verification/endless/continue.png) with your wave and difficulty. The Endless card also shows your personal best. Use the mouse or Tab and Enter. Esc goes back. Starting over in an occupied slot asks for confirmation. If neither generation can be read or a newer version owns the slot, the title protects it. **Quit** is the last option on the left.

The [practice company](verification/phase11/lesson.png) starts with a Ward. Follow the gold outlines to call fixed companions, [move a Bell](verification/phase11/lesson_move.png) into support range and [transfer an imprint](verification/phase11/lesson_absorb.png) to your Ward. Merge matching Bells, [choose either branch](verification/phase11/lesson_choice.png) and confirm a trait. [Buy and equip the Bark Glove](verification/phase11/lesson_shop.png), return to the field and start combat. You can drag or press Enter to follow the movement prompt. **Exit** leaves practice. A [practice victory](verification/phase11/lesson_end.png) changes neither campaign nor Renown.

### Endless Watch

Start with a Ward, Bow and Bell. Reach wave 5 with all seven classes. Use **G** for training and **M** for the [lap map](verification/endless/map.png). The party keeps its progress every time the six regions repeat. Enemies grow stronger after every boss. Defeat ends the run. **Home** shows your best clears for each difficulty. See the [Endless guide](ENDLESS.md) for the route, rewards and save rules.

### Unit growth

Select an ally during preparation. **I** opens [Growth](verification/phase14/growth.png) and **K** locks or unlocks that ally. A lock blocks retirement and donation. You can reposition a favorite, equip it and promote it as the receiver. The [promotion comparison](verification/phase14/comparison.png) shows the change in base stats at the current level before you commit.

Each victory grants one XP to every deployed ally below level 10, including anyone who fell. [Report → Details](verification/phase14/xp_details.png) shows the resulting levels. Reaching **level 10 and rank 3** in either order automatically awakens the unit. Each class has a [once-per-battle ability](ROSTER.md#experience-and-awakening). The growth rules cover all 215 forms. Each campaign keeps its existing roster. Progress belongs to the current run.

### Field Guide and permanent discoveries

Press **J** or choose **Field Guide** on the title screen, at Home, on Pause or in the report. The [Field Guide](FIELD_GUIDE.md) shares **480 discoveries and 50 honors** across all three modes. Search by name with **F** inside the guide, filter the gallery and select any card. Inspect both branches of a [promotion tree](verification/guide_forms.png), compare item levels or look up a boss counter. Browsing never awards discoveries.

### Difficulty

| Setting | Enemy health and base hit damage |
| --- | --- |
| Story | 80% |
| Standard | 100%, including older saves |
| Veteran | 105% on wave 1, 110% on wave 2, 115% on wave 3 and 120% from wave 4 |

Difficulty applies to bosses and reinforcements too. The game rounds health up after regional and elite adjustments and again after difficulty. Press **F → Arrival Times** to compare the actual HP and damage for each arrival, including [regular](verification/balance_regular.png) and [elite](verification/balance_elite.png) enemies of the same type. See [Phase 10 combat balance](BALANCE.md) for the campaign tables and measured results.

In Bellwood Watch's first wave, three enemies arrive immediately and three arrive at seven seconds. If you clear a group early, [Next](verification/balance_gap.png) counts down to the next arrival. This opening applies to Classic's Watch region, Long Watch and Endless. The first few fights depend on the chosen traits and positioning. Rewards are the same at each difficulty. **Restart** keeps the current difficulty. Choose **New Game** on the title screen to change it.

### Pause, settings and results

- During combat press **P**, **Esc** or **Pause** to open the [pause menu](verification/phase11/ui_pause.png). **Resume** or **P** restarts the clock. **View Paused Field** or **Esc** closes the panel with the battle frozen. Focus loss pauses combat. Use **Resume** after returning.
- **Settings** opens from the title, Home or Pause. [Dim scenery, reduce motion or show ally numbers](verification/phase11/settings.png). Audio has its own controls and defaults. All modes share these preferences.
- **Home → Save and Title** returns to the menu. During battle, you can also save from Pause. **Restart** asks before replacing a run. The Lodge and other runs stay intact.
- A [wave report](verification/phase11/story_report.png) shows rewards and the next step. Choose [Details](verification/phase11/details.png) for damage, healing, kills, casts, remaining HP, active core effects, consumed items and Lodge progress. **Back** returns to the report.

**For the [60-wave Long Watch](LONG_WATCH.md), choose it on the title screen or press L on the Classic field.** You can also open [long_watch.tscn](long_watch.tscn) directly with F6. This mode has its own checkpoint, a fixed route through six regions, 18 bosses, guaranteed allies and a training camp. Open **M** for the map or **G** for training. The [original game](main.tscn) keeps its separate 12-wave rules and save. The instructions below describe that original mode unless otherwise indicated.

[Two equipped cores](verification/phase11/ui_sockets.png) · [Expanded party in battle](verification/phase11/guide_party.png) · [Placing a supporter](verification/phase11/positioned.png) · [Long Watch final boss](verification/region_owl.png)

[All 31 traits](TRAITS.md) · [All 77 enemies and 18 bosses](ENEMIES.md) · [All 215 forms and 31 imprints](ROSTER.md) · [All 48 cores and 15 Fate Stones](CORES.md) · [All 63 items and 131 levels](EQUIPMENT.md) · [Test results](tests/acceptance.md)

## Sound and music

Press **A** on the field or choose **Home → Settings → Audio** to adjust Master, Music, Effects and Ambience. All modes share your [audio settings](AUDIO.md). Try **Test Bell** to hear the formation signal. A lower bell warns of an incoming boss strike. You can mute everything and keep playing with the visual cues.

[Audio panel](verification/audio_menu.png) · [Listen to a short gameplay recording](verification/arena-mix.mp3)

## Regional battlefields

Each region has its own [landscape and ambient motion](REGIONS.md). In Classic, press **F**, choose a landscape and confirm **Use [region] waves** to switch fields and opponents. Press **Z** to undo before combat. In Long Watch, press **M** and select a [map row](verification/region_map.png) to scout that region. The campaign changes scenery every ten waves. **V** turns ambient motion on or off with the character effects.

## Character animation and combat effects

Press **V** on the field or choose **Home → V / Motion** to switch between Full and Reduced across all modes. Reduced keeps unit movement, health, damage, status marks and boss warnings visible while removing flashes, bobbing and trails. [Watch the combat demo](verification/combat-motion.mp4) or see the [visual guide](MOTION.md) for attack cues, movement and controls.

## Watch Lodge

**Press H**, choose **Home → Watch Lodge**, or open the Lodge below a wave report. Your best Classic and Long Watch clears earn permanent Renown. Inspect [15 heirlooms](LODGE.md), select one to equip on the starting Ward in future runs or choose **Clear choice** to keep the original start. Existing companies retain their gear. The first unlock comes from clearing wave 1.

## Classic command and hearts

Start with **five field positions and five hearts**. The [Lodge](LODGE.md) permanently raises the Classic command limit to **6, 7 and 8** at **4, 8 and 12 Renown**. You can place waiting allies in the extra positions. Long Watch keeps its own seven story arrivals, retry and regroup rules.

**Fate allies can use two guest positions above command.** When you complete [Twinseed or Moonstone](CORES.md#fate-stones), the two Bows or Special Moth join on open ground as you advance. Mint corners mark newcomers. You can drag them immediately. Existing allies keep their positions. For example, [four allies plus two Bows](verification/phase13/twins.png) gives **6/5** and **1 guest**. [All six fight](verification/phase13/guests_fighting.png).

The next wave's command limit and any new Lodge position apply first. Each automatic ally who cannot fit waits in reserve. Amber, Ironwood and Night Atlas stay in **Gift** until you choose an ally and have room. **Undo** can reverse that choice, movement or absorption during planning. Wave advancement sets a new checkpoint. Loading a save keeps the formation and any waiting allies without granting the same quest twice.

A fallen ally returns at full health at its planned position for the next battle. It keeps its XP, lock, promotion, traits, imprints and unspent gear. Combining allies or retiring one removes that unit from your army. A fallen ally and a consumed donor have different outcomes.

- On an ordinary defeat or timeout, choose **[Regroup](verification/guide_retry.png)** to spend one heart and retry that same wave. The first attempt gives no rewards and consumes no equipment. You can change your plan. Viewing the field or reloading the report costs nothing.
- A loss on **4, 8 or 12** or with **one heart left** ends Classic. Choose **New Run** to start again with one Ward. Completing Pearl restores up to two hearts, or gives two marks at full health.
- These thresholds, the two extra places, retry cost and boss rules are Bellwood balance choices. There is no trait that exempts a regular ally from command. The extra positions apply to deployment and leave the existing recruitment limits in place.

## Play the first wave

1. A new run starts with **one rank 1 Ward** on the lower flank, four supplies, three marks and at least four open slots. The Ward can clear wave 1 alone from its starting position. Drag it to reposition or press **Fight** immediately. Resuming a saved game keeps your existing team.
2. Press **Pull** or **S** at the left cabinet. A normal pull costs **one supply total**, including a [miss](verification/phase11/miss.png) or [multiple matches](verification/phase11/match.png). Every row, column or diagonal of three identical portraits summons one unit of that class into reserve. Gold lines show the matches. Cells can count toward several lines.
3. Drag an earned portrait from the reserve below the cabinet onto the field. Alternatively, click it and then click an open spot. Use the arrows to browse multiple summons. If you earn a Bell, try placing it behind the Ward. The dotted circle shows its support radius.
4. Reposition any unit during preparation. The highlighted field accepts arbitrary positions with at least 30 pixels between centers. The outer right edge is reserved for arrivals. A red indicator means the spot is blocked. Dropping onto an ally opens a choice before anything is spent.
5. Use **Scout** or **F** to preview the wave. **Fight** starts automatic combat. Both sides move, choose opponents and take damage. Watch the party health bars on the left and the remaining enemy count above the field. **Recap** now shows damage, healing and kills. Pause, resume and toggle 1× or 2× while fighting. Switching away from the window pauses combat.
6. Defeat every enemy, including queued arrivals and reinforcements, to clear the wave. Losing the entire army or reaching 90 seconds triggers the [heart rules](#classic-command-and-hearts). Use **View Field** to inspect the result and **Report** to reopen it. **Prepare Wave** restores the deployed team at its planned positions with full health. A terminal defeat and the final victory offer **New Run**.

## How recruitment works

These are Bellwood's own balance choices. Supplies and marks are local to the run. There are no real-money payments, wagers, transferable prizes or cash-out.

- [The reel](arena/recruitment.gd) chooses three distinct classes at random from Bow, Pike, Ward, Spark, Tide and Bell per pull. Each of nine cells independently draws one of those three with equal probability. The smaller pool per pull keeps matches frequent. All six classes are available across pulls. The opening display is decorative.
- [The party](arena/company.gd) resolves the three rows, three columns and both diagonals once. Nine identical symbols give eight units. Placement is free. A miss gives no unit immediately. You can still fight with your current army when supplies run out.
- On a [miss](verification/phase11/miss.png), click **Down** or press **1–3** to rotate one column down by one symbol. This [free nudge](verification/nudged.png) is available once per wave on the most recent missed pull only. All eight lines are checked again. You can also leave the miss and pull again.
- Once per wave, a paid miss with a qualifying core makes your [next pull free](verification/discount.png). You can use that credit and the nudge together. The credit expires at wave end.
- **[Overflow](verification/overflow.png)** stays in reserve through battle and subsequent waves of this run. A blocked drop or cancellation keeps the unit. A full field or any unplaced summon blocks further pulls without charging. Combine or retire units, or fight with your current army. The Lodge controls permanent field positions.
- **Undo** restores the previous board, supplies, reserve, army and random sequence. Repeating an undone pull yields the same symbols. Undoing a placement returns the summon to reserve. Starting combat commits the plan. Starting a new run clears the reserve.
- The last deployed unit cannot retire. If the field is ever empty, Fight asks you to place a reserve first. If both are empty, Fight restores a basic Ward and returns to preparation.

## Cores, the bell and chapter goals

- **Fate** or **T** opens [optional objectives](verification/fate.png) before waves **1, 5 and 9**. Choose one of five for the chapter or simply fight to skip. Click **Gift** in preparation to claim earned [equipment](verification/gift.png) or a recruit.
- **Cores** or **C** opens the [core catalog](verification/cores.png). Choose a free core before wave **3**, a different family before wave **7** and an optional replacement before wave **11**. You can defer a pick. Rarity sets the rim color. Click an icon to inspect its exact effect, then click **Equip**. Hover a socket on the field to highlight allies who qualify.
- During battle, click **West**, **Mid** or **East**, or press **1–3**. The [formation bell](verification/ring.png) lets one starting group attack across the full height of the field within its horizontal range for five seconds. Ring once per wave from wave 1, with or without a Bell unit. Passive cores work automatically.
- The deployment area is measured in thirds for bonuses. A row runs across and a group runs vertically. Movement stays free. [The field guide](CORES.md) describes every effect, its timing, how to read the highlights, and which rules are Bellwood adaptations.

## Unit traits

Select a defender and press **B** or click **Traits** beneath the equipment slots. With no selection, **B** opens the first unit. Choose an eligible shield and one of its displayed values, then **Learn for this run**. The first slot is optional. **Z** undoes the last planning action before combat. Click a party member on the left during battle to inspect their traits while time is frozen.

The [trait guide](TRAITS.md) covers all 31 shields, all 119 values, and the arena equivalents of older gate and road rules. The [unit card](verification/trait_unit.png) shows opening damage before conditional effects, defenses and enemy selection. Three shields sit above the separate imprint panel.

## Combining units

Open **Rank** with **G** to browse the 43 families. Select a grade, a family and one of its five forms to see the stats and skill. **View Imprint** shows all five levels. The [roster guide](ROSTER.md) lists every evolution path, including Moth, Mythic and Secret.

Drag the **donor onto the unit you want to keep**. Click a card and confirm. The receiver keeps its identity and position. Back cancels, and Undo reverses planning changes until you start combat.

- [Absorb](verification/multi_imprint.png) gives the receiver the donor's source imprint. The receiver keeps its class and rank. Repeats raise a seal to V. A new seal starts at I. Rarity determines capacity from one to five imprints. When multiple slots are full, [choose one to replace](verification/replace.png). A donor's inherited seals leave with it.
- [Promote](verification/trait_promotion.png) requires the same class, rarity and rank below rank 3. Pick either branch at rank 2. Combine two rank 2 allies of that family to master the **receiver's** branch, even if the donor took the other path. Use **Choose Trait** and **Promote + Learn** to confirm. The receiver keeps gear, imprints and existing traits.
- Both actions consume the donor. Only Trail Ration, Amber Cache and Seed Purse grant a benefit on consumption. Retirement never triggers them. [Absorption preview](verification/trait_absorb.png)
- **Retire** frees a slot without refunding supplies. This prevents multi-line pulls from creating extra currency. **Rank** shows both paths and **Unit** cycles deployed units during preparation.

| Normal class | Position and role | Rank 2 → rank 3 branches | Imprint at level I |
| --- | --- | --- | --- |
| Bow | Shoot from behind a guard | Volley → Briarshot or Focus → Farshot | Double Nock adds a 30% echo every third shot |
| Pike | Start beside the Ward to intercept fast foes. Base HP 96, speed 58 px/s | Intercept → Snare or Pursuit → Sprint | Thorn Line hits a trailing foe for 25% |
| Ward | Draw nearby enemies and soak hits with 25 armor | Fracture → Shatter or Tremor → Quake | Knot Mallet adds 20% every second consecutive hit on the same target |
| Spark | Strike groups from behind the frontline | Burst → Bloom or Cinder → Wildfire | Coal Skip chains 18% to a nearby foe |
| Tide | Slow approaching enemies | Frost → Winter or Ripple → Flood | Rising Brook adds 50% to the next hit after a kill |
| Bell | Heal the most injured other ally within 86 pixels every two seconds | Cadence → March or Signal → Beacon | Drumroll adds 3% attack speed per consecutive hit, up to four |

The base Bell heals 8 HP and grants 10% attack speed to other nearby allies. Cadence and March strengthen haste. Signal and Beacon mark targets instead of granting haste. All Bell forms hold one ready heal until a wounded teammate is in range. The two-second wait starts when the Bell heals. A distant Ward cannot draw a foe off an exposed Bow. Keep your defenders close enough to help each other, and spread out when a boss threatens splash damage.

## Original 12-wave campaign and controls

Press **F**, click **F / WATCH** or the wave ribbon, or use **Scout** during planning to open [Enemy Scout](verification/watch_catalog.png). Choose a region to preview the current wave. **Arrival Times** lists its scheduled enemies. Select a portrait for stats, a skill and a counter. **Use [region] Waves** changes the current and following waves. **Z** undoes the change before combat. Your party and wave number carry over.

Runs last 12 waves. Watch is the default. Grotto, Dunes, Fen, Kiln and Veil each have their own opponents and bosses. On waves **6, 10 and 11**, a gold star marks an elite. Click a visible enemy in combat to freeze time and check its current HP and armor. Close the panel to return. Regions stay locked during battle.

The boss bar shows HP, phase and the next threat. The [red circle and countdown](verification/fx_warning.png) mark the area of a strike 0.8 battle seconds away. Spread fragile units before battle. Defeat the entire group, including summons, to win.

A normal clear grants two supplies and two marks before any objective rewards. Bosses on waves 4 and 8 grant four supplies and five marks. Command upgrades depend on shared Renown. No additional reward is paid after wave 12.

| Bellwood Watch wave | Threat |
| --- | --- |
| [4 · Baron Cairn](verification/boss.png) | Sheds armor and enrages at half health. |
| [8 · Weir Witch](verification/witch.png) | Blinks at 70% and 35% health. |
| [12 · Hollow Hart](verification/hart.png) | Calls two Fleetfins at each of those thresholds. Clear the remaining enemies too. |

Use **S** to pull, **D** to select a reserve, **Q/E** to cycle reserves, **U** to cycle allies, **arrows** to aim and **Shift + arrows** for one-pixel adjustments. **Enter** or **Space** confirms the current target. **1–3** select combination cards, nudge a missed pull or choose a ring group, depending on the current view. **Z** undoes a planning change. **F** scouts. **R** starts or pauses, **P** pauses or resumes and **X** changes speed. **Tab** cycles controls. **Esc** or right-click cancels or pauses. **Home** asks before resetting the run.

## Shop and upgrades

[Five offers](verification/phase11/ui_shop.png) · [Upgrading a Bark Glove](verification/phase11/upgraded.png) · [All 63 items and 131 levels](EQUIPMENT.md)

1. During preparation, open **Shop** or select a unit and click a gear slot. Each visit shows the same five cards until a restock. The five shortcuts below the field show pouch items first and then available cards. Point at one or use **Tab** to see its [name, rarity and price or owner](verification/phase11/ui_hint.png).
2. Inspect a card and click **Buy**. Marks pay for equipment. Supplies still pay for recruiting. Choose a unit with the arrows above its slots and select **Equip**. The pouch holds eight items. A unit has three slots.
3. Select a purchased item in the pouch or on a unit. The shop shows its current level and effect, the next level, and the mark cost. Use **Upgrade** under the shelf. You can upgrade an owned item after it leaves the shelf. **Need** gives the shortfall, and **Max Level** means there are no further levels.
4. To transfer an item, select it, switch units, then choose **Move**. Use **To Pouch** to remove it or confirm **Sell** twice. Selling returns half the original purchase price rounded down. It clears upgrades. **Undo** or **Z** reverses planning changes until combat starts. **Back**, **Field** or **Esc** closes the shop.
5. **Free restocks** happen before waves 3, 5, 7, 9 and 11. **Refresh** costs one mark and leaves that schedule unchanged. The offer deck is separate from the reel. A purchased card stays marked as owned until rotation. Future draws skip owned items. A sold or spent item may be bought again at level 1 when offered.

The shop uses Bellwood balance rules. Each level costs the listed purchase price. A Bark Glove costs two marks at purchase and two per upgrade. Its hit bonus rises from 7% to 10% to 13%. Common items reach level 3, Uncommon items reach level 2, and Rare and Legendary items start at their maximum.

Transferred gear keeps its level. Combining or retiring a unit returns its equipment to the pouch. The receiver retains its own gear. The game blocks actions that would overflow the pouch. During combat, the shop is read-only. The victory report lists consumed items.

## Saving and recovery

Discoveries go to **user://bellwood-journal-v1.bin**. See [what carries over](FIELD_GUIDE.md#saves). Existing Classic saves without a heart count start with five. Classic and Long Watch share a separate offline profile in `user://bellwood-lodge-v1.bin` with a previous generation ending in `.prev`. Starting over preserves it. Open each older checkpoint to credit its cleared waves. See [inventory and recovery](LODGE.md#inventory-and-recovery) for how the Lodge handles resets, replay and recovery.

[Endless](ENDLESS.md) stores one active attempt and three personal bests in `user://bellwood-endless-v1.bin`. Long Watch uses `user://bellwood-long-watch-v1.bin`. Each has its own previous generation. Endless earns no Lodge Renown.

Classic automatically saves the active run under **user://bellwood-arena-v1.bin** in the Godot user directory, with a previous generation ending in **.prev**. It saves the formation, item levels, resources, waiting summons, stock, random streams, planning undo, sockets, nudge and credit state, objectives and pending gifts. Closing the game no longer ends a run. **Home → Restart** or accepting **New Run** starts over.

During combat the game checkpoints roughly once per simulated second, on a pause, and on exit. Loading reconstructs the battle to the recorded step, including the exact bell activation, and pauses it or reopens the result. If interrupted abruptly, the last fraction of a battle may replay. If both generations cannot be read, the game warns you and avoids overwriting them. Back up those files before attempting manual recovery. Existing v1 checkpoints without these additions load with empty sockets and no pending objective or credit. An older run can still take unlocked cores.

Older v1 units without a grade load as Normal and keep their previous imprint level. Checkpoints store all held seals and Sap Tithe chapter progress. An interrupted Phase 9 battle resumes paused with its original timing and combat rules. Enemy Scout shows **Prior Rules** until you leave that fight. The next fight uses the new balance, including a retry.

The open field uses distance, starting groups and current enemy positions. See [arena adaptations](ROSTER.md#how-to-read-combat-stats) for how the 215 forms and 31 imprints work here and [regional enemies](ENEMIES.md) for their opponents. Older checkpoints without a region keep their prior lineup for the saved wave, then advance into Watch unless you select a region first. Older units can fill empty trait slots up to their current rank.

## Verification and recovery

See [Endless verification](tests/acceptance.md#endless-watch). The [pre-Endless archive](backups/before-endless.tar.gz) was extracted and compared with all 659 included files. Restore it into an empty directory outside the game. It excludes older backups, the Godot cache and player saves.

The [Phase 14 report](tests/acceptance.md#phase-14-unit-growth-and-awakening) covers the source changes and isolated tests. The [pre-Phase 14 archive](backups/before-phase14.tar.gz) restores the earlier source into a separate empty folder. It excludes external player saves, older backups and generated Godot data.

The [Phase 12 verification report](tests/acceptance.md) covers both the editor project and the extracted pack. The [pre-Phase 12 backup](backups/before-phase12.tar.gz) was extracted and compared with all 557 included files. Restore into a separate empty directory. Player saves, older archives and generated caches are separate.

See the [Phase 11 checks](tests/acceptance.md) and [interface comparisons](UI.md#visual-comparison). The [pre-Phase 11 backup](backups/before-phase11.tar.gz) was extracted and compared with all 513 included files before editing. Restore into an empty folder outside this project. Player saves, older archives and generated caches are separate.

See the [Phase 10 results](tests/acceptance.md) and [before and after comparison](BALANCE.md#measured-results). The [verified pre-Phase 10 backup](backups/before-phase10.tar.gz) contains the game immediately before combat tuning. Extract it into an empty directory outside this project. It excludes player profiles, older archives and generated caches.

The [verified pre-Phase 9 backup](backups/before-phase9.tar.gz) contains the game before command, hearts and the Field Guide. Extract it in an empty directory outside the project. Player files, other backups and the Godot cache are separate. Read the [Phase 9 checks](tests/acceptance.md) before restoring an older build.

The [verified pre-Phase 8 backup](backups/before-phase8.tar.gz) contains the game before the title, tutorial and difficulty changes. Extract it in an empty directory. External saves, caches and older backups are separate. See the [current verification report](tests/acceptance.md).

The [verified Phase 7 backup](backups/before-phase7.tar.gz) contains BellwoodGame before audio was added. Extract it into an empty folder outside this project. Player saves, generated caches and earlier backups are separate. See the [test report](tests/acceptance.md).

The [verified Phase 6 backup](backups/before-phase6.tar.gz) contains the project immediately before the regional artwork and map changes. Extract in an empty folder outside the current project. Player profiles, older backups and generated cache files are separate. See [current results](tests/acceptance.md).

The [pre-animation backup](backups/before-motion.tar.gz) was extracted and checked before Phase 5. Extract into an empty directory outside this project. It excludes the Godot cache, earlier archives and player saves. See [Phase 5 results](tests/acceptance.md) and the [Long Watch victory](verification/motion_win60.png).

The [pre-Lodge backup](backups/before-legacy.tar.gz) was extracted and verified before the Phase 4 update. It excludes player saves, caches and previous backups. See [current results](tests/acceptance.md).

The [pre-campaign backup](backups/before-long-watch.tar.gz) contains the project before Long Watch. It excludes the generated Godot cache, earlier backup archives and external player saves. Extract in a fresh directory.

The [verified pre-trait archive](backups/before-traits.tar.gz) contains the full project before the 31 traits update. Extract it in a separate directory and keep player saves separate. See [current test coverage](tests/acceptance.md).

The [verified pre-enemy backup](backups/before-enemies.tar.gz) contains the project immediately before the regional update. Extract it into a fresh folder outside the current project. Keep saves separate. See the [Eclipse Owl battle](verification/owl_strike.png), [wave 12 report](verification/owl_win.png) and [test coverage](tests/acceptance.md).

See [test results and reproducible checks](tests/acceptance.md). The [verified pre-core backup](backups/before-cores.tar.gz) contains the arena, reels, upgraded shop and previous project backups as they existed before the core and objective changes. Extract it into an empty directory outside this project and open the extracted BellwoodGame/project.godot. This is a project backup. The user profile is separate.
