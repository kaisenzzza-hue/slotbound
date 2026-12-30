# Endless Watch

Open the [local launcher](builds/Bellwood-Watch-0.15.0-endless/Play%20Bellwood%20Watch.command) or press **F5** in [the Godot project](project.godot). Choose **New Game → Endless → Start Endless**. Pick Story, Standard or Veteran before starting. You have one attempt. Clear as many waves as you can. The score counts completed waves, so defeat on wave 59 scores 58.

![Endless selected on the campaign screen](verification/endless/campaigns.png)

## Build the party

Your [first formation](verification/endless/opening.png) has a Ward, Bow and Bell. Drag the Ward in front and keep the Bell near allies who need healing. Select a unit and press **B** to choose a trait. **R** starts combat, **X** changes speed and **P** pauses. Press **G** to spend lessons between battles.

| Wave | Unlock |
| --- | --- |
| 2 | Spark joins. |
| 3 | Tide joins. Rank 2 training and the first core socket open. |
| 4 | Pike joins. |
| 5 | [Moth](verification/endless/moth.png) completes the party before the first boss. |
| 7 | The second core socket opens. |
| 9 | Rank 3 training opens. |
| 11, 16, 21 and every five waves thereafter | One core swap per region. Unused swaps expire on leaving the region. |

Endless follows [Long Watch](LONG_WATCH.md) training. Allies arrive automatically. There are no recruitment pulls, Fate objectives or extra guest positions. Dragging one ally onto another lets you offer an imprint. An absorbed ally leaves the party for the upcoming fight. A fresh ally of that class arrives after the win. Select a favorite and press **K** to protect it from donation. Use **Z** before combat to undo a planning change.

On victory, choose **Prepare Wave**. Each win grants one lesson and two marks. A boss win grants one lesson and five marks. Trait rewards apply on top. Each deployed ally gains one XP up to level 10, even if it fell. Allies return for the next fight. [Growth and awakenings](ROSTER.md#experience-and-awakening), [cores](CORES.md), [equipment upgrades](EQUIPMENT.md) and the shop continue across laps. The five offers refresh every two clears. The roster, XP and equipment retain their usual limits.

## Read the map

![The second lap, with six regions and their bosses](verification/endless/map.png)

Press **M** to see the current lap. Each region lasts five waves and ends with a boss. Choose a row to [scout](verification/endless/scout.png) the same position in that region's five-wave sequence. Press **F** on the field for the current opponents. Scouting leaves the route unchanged.

After Aurora Veil, [wave 31](verification/endless/second_lap.png) returns to Bellwood Watch with your party intact. The three 30-wave laps use different groups from the regional bestiary and rotate through all 18 bosses. Wave 91 repeats wave 1's lineup with higher stats. There is no scheduled final wave.

Bellwood adds **6 percentage points of health and 3 of hit damage per defeated boss**. This bonus applies to each encounter's [regional, elite and difficulty-adjusted stats](BALANCE.md), including reinforcements. Health rounds up again. After six bosses, wave 31 has +36% HP and +18% hit damage. These bonuses add together across laps. Enemies have different base strengths, so the first region of a new lap can still feel easier than the last boss.

## Resume or start over

Use **Home → Save and Title** during preparation or **Pause → Save and Title** during combat. Choose **Continue → Endless** to resume. Interrupted battles open paused. A completed battle reopens its report. Losing the whole party or running out of combat time [ends the attempt](verification/endless/defeat.png). You can inspect the field and party stats, return to the title or confirm **New Run**. There is no retry or regroup.

**Home** shows [best scores by difficulty](verification/endless/records.png). Endless has one active run across all three difficulties. A confirmed restart keeps its difficulty. Choose **New Game → Endless** to change difficulty and confirm replacement. All three personal bests stay. Endless shares Field Guide discoveries and settings. It starts without a Lodge heirloom and awards no Renown.

The checkpoint and scores live in `user://bellwood-endless-v1.bin` with a previous generation ending in `.prev`. Keep both when backing up. Classic and Long Watch have their own checkpoints. The older 0.12 launcher and ZIP predate this mode.

[Verification and limits](tests/acceptance.md#endless-watch) · [Back to the player guide](README.md)
