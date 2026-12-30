# Phase 10 · Combat balance

[Player guide](README.md#difficulty) · [Scout](ENEMIES.md) · [Long Watch](LONG_WATCH.md) · [Verification](tests/acceptance.md)

These are Bellwood tuning choices. The first Ward has more breathing room, ordinary fights gain pressure as the party grows, and late bosses have separate adjustments from their escorts. Form attack values, attack intervals, abilities, rewards, promotions and equipment prices stay intact.

## What to do in battle

- **Watch the second group.** Classic's Bellwood Watch and Long Watch open with three Pipguards at 0 seconds and three at 7 seconds. The old gap was one second. A cleared field with enemies still due shows a [countdown](verification/balance_gap.png) in battle time. It freezes on pause. The other Classic regions keep their own opening formations.
- **Start Pike beside Ward.** Unmodified Pike HP goes from 84 to 96 at rank 1, then to 149 and 230 at ranks 2 and 3. Movement drops from 67 to 58 pixels per second. Pike remains the fastest class and is less likely to outrun support. The roster shows movement speed.
- **Keep Bell within 86 pixels.** After the initial wait, a Bell with no eligible patient holds one heal. It heals the other living ally missing the most HP for 8, 10 or 12 HP by rank, then waits two seconds. It cannot build up several heals or revive a fallen unit. Silence and ability locks still block healing.
- **Press F → Arrival Times.** Select a specific arrival when the same species appears twice. On Standard, Classic Watch wave 11 opens with an [elite Ironcap](verification/balance_elite.png) at 98 HP and 12 hit. The [regular Ironcap](verification/balance_regular.png) at one second has 90 HP and 11.6 hit. Select an enemy in combat to [inspect it](verification/balance_inspect.png) with the clock stopped. The top numbers are starting stats. The bottom line gives its current condition.

## Classic

Percentages below are of the [enemy catalog](ENEMIES.md). Waves 1–3 start at 100%. Waves 5–7 and 9–11 increase pressure most in regions with weaker base enemies. Boss escorts on waves 4, 8 and 12 use 100%. The first enemy on 6, 10 and 11 uses **135% HP and 120% hit** in place of the ordinary multiplier. An elite always beats a regular of its type at the same difficulty.

| Classic region | Waves 5–7 HP / hit | Waves 9–11 HP / hit |
| --- | ---: | ---: |
| Bellwood Watch | 112% / 108% | 124% / 116% |
| Chime Grotto | 112% / 108% | 124% / 116% |
| Saffron Dunes | 110% / 107% | 120% / 114% |
| Mirror Fen | 108% / 106% | 116% / 112% |
| Copper Kiln | 105% / 104% | 110% / 108% |
| Aurora Veil | 100% / 100% | 100% / 100% |

These seven adjustments give early leaders more time to use their powers and soften later fights that punish both promotion branches. Other Classic bosses stay at 100% HP and hit. Bosses never gain the elite bonus.

| Boss | HP | Hit |
| --- | ---: | ---: |
| E09 Baron Cairn | 120% | 105% |
| E10 Weir Witch | 115% | 105% |
| E25 Lens Mole | 115% | 105% |
| E50 Needle Queen | 94% | 95% |
| E63 Soot Roc | 85% | 90% |
| E75 Dawn and Dusk | 78% | 90% |
| E77 [Eclipse Owl](verification/balance_boss.png) | 86% | 90% |

## Long Watch and difficulty

[Long Watch's regional table](LONG_WATCH.md) replaces the Classic rates. Ordinary enemies, escorts and summoned creatures share a regional multiplier. Elite status on local waves 6 and 9 multiplies it by 1.35 for HP and 1.20 for hit. Bosses on local waves 4, 8 and 10 use a separate curve. This allows tougher late packs without giving every boss the same increase.

Both campaigns use [one calculation](arena/balance.gd) for combat and scouting. Round HP up after the regional and elite multipliers together, then apply [difficulty](README.md#difficulty) and round up once more. Hit damage keeps full precision until presentation. The Scout displays one decimal and a rounded percentage of the catalog hit before defenses. Armor, attack periods and skills keep their catalog rules.

An interrupted Phase 9 battle retains its old arrival times, enemy scaling, Pike stats and Bell timing. The Scout labels this **Prior Rules**. The next battle, including a retry, uses Phase 10. No fresh run is required.

## Measured results

The [combat sweep](tests/balance_sweep.gd) starts each battle from its own formation. The [before](verification/balance_before.csv) and [after](verification/balance_after.csv) files have 828 corresponding fights each. Repeated runs of the updated build produced identical CSV files. These measurements describe specific teams. They cannot estimate a player's chance of winning.

| Check | Before | Phase 10 |
| --- | ---: | ---: |
| Starting Ward HP left, Standard Watch | 16% | 26% |
| Standard Classic, unpromoted wins | 59/72 | 59/72 |
| Standard Classic, promoted wins | 137/144 | 141/144 |
| Standard Classic, promoted boss wins | 29/36 | 33/36 |
| Mean duration of Standard promoted fights on waves 5–7 and 9–11 | 9.60 s | 10.18 s |
| Pike deaths in the 79 comparable Standard promoted wins with Pike present | 11 | 6 |
| Long Watch Story wins | 59/60 | 60/60 |
| Long Watch Standard wins | 58/60 | 58/60 |
| Long Watch Veteran wins | 52/60 | 52/60 |

The promoted teams won all 72 of those later ordinary fights on both builds. Their average remaining HP fell from 84.8% to 83.5%. Without promotions the teams won 34 of 36 later ordinary fights, down from 35. That difference is a reason to train before tackling the later regions.

The Long Watch Story fixture now beats the final Owl with four allies still standing. Without extras, Standard Long Watch still loses waves 50 and 60. Veteran still loses 40, 48, 50 and 56–60. The separate [campaign tests](tests/long_watch_test.gd) use progression and purchases and cleared all 60 waves on all three difficulties.

### Reproduce the comparison

Use an imported copy and an isolated Godot user directory whose name includes `Bellwood-QA-`. Run `tests/balance_sweep.gd` with Godot's headless script option. It writes `user://balance.csv`. To reproduce the earlier side, extract the [pre-Phase 10 archive](backups/before-phase10.tar.gz) separately and add only the same sweep script to its tests folder. Keep the two profiles distinct.

Classic uses all six regions and three difficulties. The seven seats are Ward, Bow, Bell, Spark, Tide, Pike and a second Ward, joining on waves 1, 2, 3, 4, 5, 6 and 9. The base team stays rank 1. The two branch teams promote to rank 2 on waves 4, 6, 8, 9, 10, 11 and 12 respectively, choosing the same branch across the party. The comparison of Pike deaths includes only fights won on both builds with Pike present.

Long Watch follows story arrivals. In seat order the first promotions occur on waves 3, 3, 4, 5, 6, 7 and 8. The second promotions occur on waves 9 through 15. Both use branch A. The sweep excludes extra equipment, traits, cores and manual bell activations. Each row records the zero-based region, battle ticks at 30 per second, team HP left as a rounded percentage, survivor flags by seat, healing and blast events. An empty seat field means absent.
