# Long Watch · 60 waves

[Start](verification/region_start.png) · [Map](verification/region_map.png) · [Training](verification/long_train.png) · [Next region](verification/region_crossing.png) · [Final fight](verification/region_owl.png) · [Victory](verification/region_victory.png)

## Enter and resume

Open [BellwoodGame](project.godot) and select **New Game → Long Watch** or **Continue → Long Watch**. See [difficulty](README.md#difficulty) for enemy scaling. From the Classic field, choose **Home → Long Watch** or press **L**. In the editor you can also open [long_watch.tscn](long_watch.tscn) and press F6. Long Watch resumes its own run. **Home → Save and return** in this mode brings you back to the original 12-wave game. Use **Home → Restart** only to replace the Long Watch checkpoint. Restarting requires confirmation and keeps the current difficulty. **Save and Title** returns to the [main menu](verification/entry_first_title.png).

Select a defender and press **I** to see [unit growth](ROSTER.md#experience-and-awakening) or **K** to protect it from donation. Every deployed ally gains one XP per win up to level 10. Training keeps XP. A replacement starts fresh. A Ward that fights from wave 1 and trains to rank 3 by wave 9 can awaken before wave 10.

The first wave starts with one Ward. Press **B** to learn its first trait, then **R** or **Fight**. From wave 2, defenders join at the milestones below. Keep your Ward close enough to protect your Bow. Spread damage dealers across the field before bosses that target a crowded group.

| Wave | Change |
| --- | --- |
| 1 | One Ward starts on the lower flank. |
| 2 | Bow joins. The Ward keeps its position, even on the starting flank. If the Bow's usual spot is occupied, it takes open ground. |
| 3 | Bell joins. Rank 2 training and the first core socket open. |
| 4 | Spark joins before Baron Cairn. |
| 5 | Tide joins. |
| 7 | Pike joins. The second core socket opens. |
| 9 | A second Ward joins. Mastery training opens. |
| 11, 21, 31, 41, 51 | Enter another region with one fresh core swap. Unused swaps do not accumulate. |

## The route

**M** opens the map. White outlines the current wave. Gold marks a boss. Green marks a clear. Click a landscape row or use **Tab** and **Enter** to scout that region. **Back** and **Esc** return to the map. **F** opens Enemy Scout directly from the field. Its tabs preview the same local wave in each region, with adjusted base HP and hits. The party travels in order. The first foe on each region's sixth and ninth waves is an elite.

The last two columns show **HP / hit damage** as percentages of catalog values before elite status and difficulty. Use the pack column for escorts and summoned foes. Each region's three bosses use the boss column.

| Region | Waves | First boss | Second boss | Final boss | Pack | Boss |
| --- | --- | --- | --- | --- | ---: | ---: |
| Bellwood Watch | 1–10 | 4 Baron Cairn | 8 Weir Witch | 10 Hollow Hart | 100 / 100 | 120 / 110 |
| Chime Grotto | 11–20 | 14 Lens Mole | 18 Sour Duchess | 20 The Still Choir | 175 / 135 | 155 / 125 |
| Saffron Dunes | 21–30 | 24 Sickle Jack | 28 Reed Sultan | 30 Queen Barbel | 205 / 140 | 165 / 120 |
| Mirror Fen | 31–40 | 34 Boil Bishop | 38 Needle Queen | 40 Mirror Gar | 215 / 145 | 170 / 115 |
| Copper Kiln | 41–50 | 44 Stove King | 48 Soot Roc | 50 Furnace Whale | 215 / 145 | 180 / 125 |
| Aurora Veil | 51–60 | 54 Dawn and Dusk | 58 Sky Auditor | 60 Eclipse Owl | 215 / 145 | 190 / 130 |

The [schedule](arena/long_route.gd) uses 60 distinct groups. The first wave sends two groups of three seven seconds apart. An empty field with opponents still due shows a countdown. Later waves send up to two opponents every two seconds. Summons follow their own triggers. HP multipliers combine with the elite bonus before rounding up. [Combat balance](BALANCE.md) explains how these rates interact with difficulty. [Enemy powers and counters](ENEMIES.md) remain active. Eliminate all scheduled opponents and reinforcements before the 90-second limit.

## Combat effects

Press **A** on the field or choose **Home → Audio** to [adjust the mix](AUDIO.md). Each region has its own ambience. A low bell warns of a boss strike. The formation bell plays a higher note. The visual cues remain available while muted.

Press **V** on the field or use **Home → V / Motion**. Long Watch shares this preference with Classic. [Reduced motion](verification/fx_quiet.png) keeps the boss radius and countdown visible. See the [field guide](MOTION.md), [final fight](verification/motion_owl.png) and [victory](verification/motion_win60.png).

## Training and equipment

Press **H** or use **Home → Watch Lodge** to view your permanent progress. Your highest cleared Long Watch wave contributes up to 60 Renown. The [Lodge](LODGE.md) can equip a free heirloom on a new Ward. Your current party stays intact, and regrouping restores the gear you had at the beginning of that wave.

- Each victory before wave 60 grants **one lesson** and **two shop marks**, or **five marks** on a boss clear. Trait marks are added on top. Unused lessons carry forward. The final victory stays on record until a confirmed restart.
- Press **G** or **Train**. Pick a defender. Spend one lesson to promote, choosing a branch at rank 2 and following that branch at rank 3. Confirm the new trait to finish. Alternatively, spend one lesson on one of six basic imprints. Studying the same imprint raises it to a maximum of V. Studying another replaces the existing imprint at level I.
- Drag freely during planning. Combining allies remains available. **Absorb** grants the donor's imprint. Matching defenders can promote together without a lesson. A consumed companion returns at the next wave as a fresh rank 1 unit. Their old gear returns to the pouch on consumption. The recipient keeps their own development. **Z** undoes planning actions before combat.
- **B** opens traits. **C** opens cores. The two sockets require distinct families. The bell can ring once each battle with **1**, **2** or **3**. **Shop** offers the existing [equipment and upgrades](EQUIPMENT.md). Five offers refresh every two waves. Use **P** to pause and **X** for battle speed.
- Crown Hunter applies to each scheduled boss wave. Chapter-limited traits reset after those fights. Notch Keeper, Clear Chime and the shared Stay of Leaf rescue keep their run-level state.

## Defeat and recovery

**Retry wave** keeps the formation and gear you committed. **Regroup** restores the beginning of that wave, undoing its training, combinations and purchases. Neither option grants a victory reward. The campaign stores the wave-start plan separately for this purpose. A resumed fight opens paused and reconstructs the elapsed battle and bell timing. If you saved during a Phase 9 fight, that battle retains the previous combat rules. Your next fight uses the table above.

The campaign uses `user://bellwood-long-watch-v1.bin` and its previous generation. The original game keeps its own save. A [verified source backup](backups/before-long-watch.tar.gz) is available for project recovery. It excludes generated cache files, older backups and player saves.

## Scope

This is an original Bellwood campaign. The route, escorts, scaling, rewards and lessons are Bellwood design choices. Long Watch uses a fixed company of Normal-grade defenders. It focuses on promotions, traits, imprints, cores, gear and positioning. The original roster and Fate Stone objectives remain in the 12-wave mode. The [six landscapes](REGIONS.md) share one open-field layout. See [verification details](tests/acceptance.md) for the tested build and limitations.
