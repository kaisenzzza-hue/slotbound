# Character motion and combat effects

[Watch two arena battles](verification/combat-motion.mp4) · [Compare poses](verification/long_poses.png) · [Wave 60](verification/motion_owl.png) · [Test results](tests/acceptance.md)

## Choose how much moves

Press **V** on the field, during a fight or in Home. You can also click **Home → V / Motion**. Both Classic and Long Watch share the setting.

- **Full** adds breathing in preparation, footsteps, wing beats, wind-ups, strikes, recovery, casts, hit reactions, stuns and knockouts. Flying enemies lift above their shadows. Some creatures hop or swim as they cross the field.
- **[Reduced](verification/long_reduced.png)** keeps units in their resting poses. It removes idle motion, bobs, attack trails, impact flashes, drifting labels and defeat bursts. Units still travel, turn, shrink and disappear when defeated. You can still see health, shields, status symbols, damage, healing, blocks, bell coverage and [boss warnings](verification/fx_quiet.png).
- **P** pauses the action. **X** changes between 1× and 2×. The effects follow battle time, including when a fight resumes from a checkpoint. Switching windows still pauses a fight.

The preference is stored separately in `user://bellwood-motion-v1.cfg`. If Home says **UNSAVED**, the current scene uses the choice but the next scene or launch may revert. Changing motion costs nothing and leaves the formation and progression intact.

## Read the field

| Look for | What it means |
| --- | --- |
| [Gold streak, pink thrust or blue arc](verification/fx_volley.png) | Bow releases an arrow, Pike thrusts or Ward swings. Enemy attacks use coral. |
| [Embers, ice rings or twin pink trails](verification/fx_cast.png) | Spark, Tide or Moth attacks. An extra ring highlights a timed strike. |
| [Sound rings and green crosses](verification/fx_heal.png) | Bell attacks with rings. Healing shows a plus sign and the restored HP. |
| [Blue shield and BLOCK](verification/fx_guard.png) | A hit was stopped. The blue strip at the health bar shows remaining shield. |
| [Flames](verification/fx_burn.png), gold sparks, roots or blue chevrons | Burning, stunned, rooted or slowed. |
| [A gold circle around the group](verification/fx_ring.png) | The formation bell is active. An elite enemy also has a gold star. |
| [Red circle with a countdown](verification/fx_warning.png) | A boss area strike will land inside a 45-pixel radius. The warning starts 0.8 battle seconds before the [impact](verification/fx_blast.png). |
| [Fading sprite and sparks](verification/fx_fall.png) | The fighter has been defeated. Remaining particles cannot be hit. |

The simulation resolves hits immediately. Trails show who hit whom and do not add travel time. Nearby ticks of damage or healing on one target can share a rounded label. During a crowded fight the game draws up to ten labels and skips labels that would cover health bars or each other. Use **Recap** for totals.

## How the art works

The [pose renderer](arena/sprite_pose.gd) moves pixel regions of Bellwood's existing 32 × 32 sprites. It uses 12 shared poses with class and creature variations. The original colors, outlines and nearest-neighbor sampling carry through to all 215 forms and 77 enemies. The [first](verification/long_poses0.png), [second](verification/long_poses1.png) and [third](verification/long_poses2.png) sheets pair a step and a strike for every sprite in atlas order. Characters share this animation system instead of having individually painted frame sequences.

[Battle events](arena/motion.gd) hold short-lived snapshots. The renderer keeps at most 48 recent events, 12 defeats and four blast centers. It draws impact traces for up to the last 18 events. Replaying a saved fight recreates the effects from combat ticks without adding them to the save format or consuming gameplay random numbers. The [effect renderer](arena/field_fx.gd) uses the same cues in both modes. Since Phase 7, the [audio system](AUDIO.md) also reads new events during live combat. Checkpoint restoration stays silent.
