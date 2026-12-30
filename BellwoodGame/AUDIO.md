# Bellwood Watch sound

[Audio controls](verification/audio_menu.png) · [Captured gameplay mix, WAV](verification/arena-mix.wav) · [MP3](verification/arena-mix.mp3) · [Test results](tests/acceptance.md)

## Adjust the mix

Open **Settings → Audio** from the title or pause menu. Press **A** on the field or select **Home → Audio** in either campaign. Opening the panel holds the simulation at the current tick. Press **A**, **Esc** or **Back** to return to the screen you opened it from. The audio shortcut waits until the reels finish spinning.

Use **−** and **+** to change a level in steps of ten. With the keyboard, press **Tab** or **Shift + Tab** to focus a control and **Enter** or **Space** to activate it. **Left** and **Right** adjust the focused level. Choose **Test Bell** to preview the formation bell.

| Channel | Default | What it controls |
| --- | ---: | --- |
| Master | 80% | Overall game output |
| Music | 60% | Planning and battle themes |
| Effects | 70% | Buttons, reels, transactions, abilities and results |
| Ambience | 50% | Sounds of the current region |

**[Mute All](verification/audio_muted.png)** silences the game without changing the levels. **Defaults** restores the four levels and clears mute. The test bell is unavailable while muted or when Master or Effects is zero. Focus loss silences all channels and pauses a live fight. Returning to the game restores the mix. Resume combat manually.

The game saves changes immediately in `user://bellwood-audio-v1.cfg`. Both campaigns share the same preferences. Restarting a run keeps them. If **Settings unsaved** appears, the current scene still uses your choice. Adjust a level again to retry saving. Missing or invalid values fall back to defaults, and integer levels are limited to 0–100.

## Listen during a run

- **Preparation.** The flute and plucked strings of [Hearth](audio/hearth.ogg) play while you plan. A ratchet marks a successful pull. A wood knock means a miss, and a bright chime means one or more matches. A nudge plays its own click followed by its result.
- **Party and shop.** Moving, placing, absorbing and promoting sound different. A promotion plays its confirmation after the required trait choice. Buying, equipping, upgrading and selling have separate cues. A rejected transaction or the first sell confirmation cannot play the success cue.
- **Combat.** The music crosses into [Foray](audio/foray.ogg). The seven classes have distinct basic attack sounds. A low bell warns of a boss area strike, and a drum marks the impact. The formation bell has a higher pitch. Healing, blocks, burning, casts, secondary hits, knockouts, victory and defeat also have cues. The [visual warnings](MOTION.md) remain available with all sound off.
- **Scenery.** [Watch](audio/watch.ogg) has birdsong, [Grotto](audio/grotto.ogg) a cavern echo, [Dunes](audio/dunes.ogg) wind, [Fen](audio/fen.ogg) soft water and rustling, [Kiln](audio/kiln.ogg) fire and [Veil](audio/veil.ogg) a distant whistle. Browsing Scout keeps the current soundscape in place. Committing a region change or advancing the campaign switches it.
- **Pause and speed.** Music softens on pause and in most menus. The Audio panel lets you hear the mix while adjusting it. Combat at 2× retains the audio's normal pitch. A checkpoint restores game state without replaying earlier sounds. Music playback position is local to each scene.

## Assets and limits

The [mixer](arena/sound.gd) uses two looping music tracks, six ambient loops and 13 one-shot samples. The 37 game cues reuse these samples with different pitches, levels and priorities. Up to eight effects can play concurrently. Boss warnings, the formation bell and results take priority. Fast hits share a short cooldown so a crowded fight stays readable. The [panel](arena/audio_panel.gd) controls only Bellwood's players.

The original instrumental music, sound effects and regional recordings were generated for Bellwood with Sound. The music was level-adjusted and trimmed for looping. Ambient beds use short crossfades, and the individual effects were cut, filtered and balanced. The game loads local Ogg Vorbis loops and mono PCM WAV effects. It needs no network connection or additional software for playback.

The short demo is a recording of the Godot game bus from a scripted QA session. It includes a seeded recruitment sequence, party and shop actions, followed by an Eclipse Owl battle using a prepared party. No microphone or system audio is included.
