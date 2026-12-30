# Bellwood Watch · Arena verification
## Endless Watch

[Player guide](../ENDLESS.md) · [Results](../verification/endless/results.txt) · [Before Endless](../backups/before-endless.tar.gz)

The 0.15.0-endless build passed **39 headless suites**, **six source window tests** and **one extracted-pack window test**. Godot 4.8 ran the source in a temporary copy with a private data directory. The pack ran in a separate temporary home. All 21 changed GDScripts passed gdparse and gdlint. The initial project backup was extracted and compared byte for byte with the 659 included files before changes. It omits earlier backups, the Godot cache and the external player profile.

### Route and combat

The [Endless suite](endless_test.gd) checked 90 scheduled groups across six regions, all 18 bosses, 24 elite appearances, regular and summoned enemy scaling, boss countdowns and the next rotation. It also tested training, a purchase, absorption and replacement, XP progression through combat, marks, lessons, undo, disabled retries, core swap resets, score retention, checkpoint validation and replay. Staged victories tested advancing and restoring at boundaries through wave 10,001. These were boundary checks, not continuous play to that wave.

A fixed training strategy used the party, traits, cores, bell and lessons with no shop purchases during the endurance runs. The results describe this strategy only.

| Difficulty | Cleared | Defeat wave | Enemy types seen |
| --- | ---: | ---: | ---: |
| Story | 89 | 90 | 77 |
| Standard | 58 | 59 | 70 |
| Veteran | 56 | 57 | 70 |

The first score test incorrectly lowered the expected best on a shorter repeat run. The corrected check requires the higher record to survive. All three difficulty records persisted through a confirmed restart.

### Window results

- The [Endless window driver](endless_window.gd) started via the [title](../verification/endless/campaigns.png), restored a paused fight, used the map and training panels, reached the [second lap](../verification/endless/second_lap.png) and restored the wave 31 formation. It [cleared 58 waves and 11 bosses](../verification/endless/endless_run.log), reopened the defeat report, inspected the field, canceled a restart, confirmed a restart and changed difficulty. [Home retained the Standard best](../verification/endless/records.png).
- The first Long Watch window run tried to ring while [paused on wave 22](../verification/endless/initial_paused.png). Its test checked for pauses only after ringing. The revised driver checks for an observed focus exit on that exact battle and tick before and after ringing. It verifies the clock stays frozen before pressing Resume. The [rerun](../verification/endless/long_rerun.log) cleared 60 waves and 18 bosses. It confirmed a focus pause on wave 36. Endless confirmed one on wave 23. The game's focus behavior is unchanged.
- Classic cleared 12 waves with the fixed party. Entry, tutorial, title animation, settings and [newer-save protection for all three slots](../verification/endless/protected.png) passed.
- The packaging tool checked 118 dependencies and 60 startup frames. The ZIP passed integrity and extraction checks. The extracted launcher started Endless, cleared wave 1 and [restored wave 2](../verification/endless/packed_wave2.png) through Continue.

Window input was automated, with a fixed frame rate and dummy audio. The full Endless window run used Standard in the source copy. The extracted launcher test stopped after the first save and resume. Story and Veteran endurance runs were headless. Listening quality, other platforms and long sessions beyond the simulated runs remain unverified.

The sections below record earlier milestones.

## Phase 14 unit growth and awakening

[Player guide](../ROSTER.md#experience-and-awakening) · [Test output](../verification/phase14/results.txt) · [Verified source backup](../backups/before-phase14.tar.gz)

**All 32 selected headless suites and five window runs passed.** The installed standard Godot 4.8 ran an imported source copy with isolated home and save directories. All 26 changed or added scripts passed gdparse and gdlint. The final logs contain no engine errors or warnings.

### Automated checks

- The [growth suite](growth_test.gd) compared 215 forms at ten levels against the roster CSV and independent bonus tables. It exercised lock protection, retirement, both promotion orders, imprints, XP for fallen allies, replacement units, defeat, retry, regroup, checkpoint replay, both campaign saves and undo after load.
- The [awakening suite](awakening_test.gd) passed 284 checks. Both mastery branches of all 43 families activated in staged combat. Targeted cases covered blocked triggers, single use, distance, hidden targets, movement, boss immunity, shields, healing, revival and cooldowns.
- The fixed Classic party cleared 12 waves and Long Watch cleared 60 waves at Story, Standard and Veteran difficulty in the headless tests. Long Watch encountered all 77 enemy types on each route.
- The [arrival tests](arrival_test.gd) passed 369 checks. Their original whole-record comparison failed because deployed allies now gain XP. The revised comparison requires one XP as the only change to the original units and verifies zero XP on newcomers.

### Window checks

- The [growth window](growth_window.gd) passed at 1280 × 720 and 640 × 360. It starts a fixed party with an experienced Ward, tests a blocked donation, [two promotions](../verification/phase14/comparison.png), two battles, [level 10](../verification/phase14/mastery.png), the Ward barrier, keyboard lock controls and reload. Seven separate staged fights exercised the effects and reduced-motion rendering. The larger window paused on focus loss at wave 2 tick 123. The test verified a frozen clock and resumed via the controller.
- The [arrival window](arrival_window.gd) passed two battles, new allies, movement, imprint transfer, undo, reload and core selection at 1280 × 720.
- The [Classic window](mixed_window.gd) logged a focus exit at tick zero, then [cleared 12/12](../verification/phase14/mixed_final.png) with a fixed party. The [Long Watch window](long_window.gd) used the campaign's regular arrivals and [training](../verification/phase14/long_train.png), resumed at wave 31, completed [60 waves and 18 bosses](../verification/phase14/long_win60.png), and restored the final report. It logged one combat pause and resumed. Focus-loss behavior remains enabled.

### Reproduction and limits

Use an imported copy with an empty temporary home and a custom user directory whose name begins with `Bellwood-QA-Long-Legacy-`. The [log](../verification/phase14/results.txt) lists the scripts, window sizes and fixed frame rates. Headless runs used `--headless --audio-driver Dummy --fixed-fps 60`. Window runs used the compatibility renderer, scripted viewport input and Dummy audio. Do not run these QA scripts against a player profile.

Two GDScript type inference errors prevented the first window load. Explicit declarations fixed them. The solo and audio tests also reproduced a cleanup problem under accelerated timing. Their original scene timers advanced faster than the audio thread. Both now allow the mixer 550 ms of real time without changing playback. The final 32-suite accelerated pass was clean, as were normal-clock repeats of the solo, audio, growth and awakening suites.

These checks cover combat behavior in controlled formations. A late Classic arrival may have too few waves left to awaken. The tests do not establish that all 86 masteries can be earned during ordinary play. Paid random recruitment, physical controllers, audible output and the older packaged launcher were outside this pass.

The pre-edit archive extracted and matched 625 files. Its SHA-256 is `d438ebe85c3f6a9f8b14448bee0a56ec2db5fe6ab1717e9c6f17aecf0562bcc8`. Player saves, older backups and generated Godot data are separate. The seven existing profile files retained their paths, sizes and modification times. All 170 BellwoodPreview checksums matched.

## Moonrise · Animated title

[Animated capture](../verification/moonrise/Moonrise.gif) · [Window log](../verification/moonrise/results.txt) · [Editable art](../art/title/source/README.md) · [Pre-edit backup](../backups/before-moonbell-menu.tar.gz)

The [title window suite](title_window.gd) passed at 640 × 360 and 1280 × 720 with isolated Godot 4.8 profiles. It checked the two sprite sheets, animation while idle, a stopped clock behind dialogs, identical reduced-motion frames, focus order, hit areas, the guide shortcut, saving a synthetic Long Watch slot, read-only browsing, Continue and Quit. The [entry suite](entry_window.gd) also passed practice, both campaign slots, settings, confirmation, pause and resume. Headless import, 60-frame startup, [save previews](entry_test.gd), gdparse and gdlint passed.

The first recording invocation only wrote stills. The corrected `-- --capture` option wrote 288 distinct native frames, stepped at 24 frames per second for the 12-second GIF. This checks the artwork and loop timing. It does not measure real-time performance. Window input was scripted with Dummy audio. The packaged build and physical input devices were outside this check.

The pre-edit backup extracted and matched 597 files. The seven existing player files retained their paths, sizes and modification times. All 170 Preview checksums matched. No save migration was introduced.

## Phase 13 · Free companions and field placement

[Source project](../project.godot) · [Command guide](../README.md#classic-command-and-hearts) · [Test logs](../verification/phase13/results.txt) · [Verified backup](../backups/before-phase13.tar.gz)

**30 headless suites passed** in an imported copy using the standard Godot 4.8 executable. The [arrival suite](arrival_test.gd) passed 349 checks on the solo start, story positions, command limits 5–8, partial and full overflow, older reserves, chapter changes, guest combat, absorption, gifts, undo and recovery after reload. The [Fate suite](fate_test.gd) covered 15 stones with met and unmet objectives. Two earlier assertions expected Twinseed and Moonstone to wait in reserve. The revised cases verify the arriving units, rank, spacing or combat presence. The scripted Classic and Long Watch parties cleared their campaigns at all three difficulties.

### Window checks

- [Free arrivals](arrival_window.gd) passed at 1280 × 720 and 640 × 360. The test checked one Ward on entry, then added three fixed allies to set up Twinseed. It used the actual objective selector and combat to earn [both Bows](../verification/phase13/twins.png). It moved one, transferred an imprint, undid both changes, [loaded the formation](../verification/phase13/guests_resumed.png), [fought with six](../verification/phase13/guests_fighting.png) and [equipped a core](../verification/phase13/guests_cores.png). The guest count occupies the top HUD so the socket controls stay clear.
- The [fixed Classic party](mixed_window.gd) initially stopped at wave 6, paused at tick 118 with no report. The original log did not record focus events. After adding focus logging, both fresh profiles cleared 12/12 waves, including wave 6 at tick 120. The first successful repeat logged one focus exit at startup. The second logged none.
- [Long Watch](long_window.gd) initially reached a paused wave 4 before the bell input. The test expected an active bell button. Two independent repeats each cleared 60/60 waves and 18/18 bosses. Each logged one combat pause and resumed. Tick and survivor counts matched across both successful runs. The original pause causes remain unconfirmed. The game still pauses on focus loss.

### Scope and reproducibility

Use an imported copy with an empty temporary home and custom user directory beginning with `Bellwood-QA-Long-Legacy-`. Run the headless scripts listed in the log with `--headless --script res://tests/<name>_test.gd`. Use separate empty profiles, the compatibility renderer, Dummy audio and fixed rates of 60 fps for arrivals, 20 for Classic and 10 for Long Watch. The earlier Mono import failed without a .NET runtime. The installed standard editor imported successfully. A sandbox system-certificate diagnostic was absent from the final isolated runs. All 12 changed or added scripts passed gdparse and gdlint.

These are source tests with scripted input. The paid random reel and its reward handling were outside this pass. The Phase 12 ZIP and launcher are unchanged. The pre-edit source archive extracted and matched 588 files, excluding the Godot cache and previous backups. Its SHA-256 is `850033ad16210260f6f254a2712ff7a69c2c94d77e391ee51ffe224f8b31f215`. The seven real profile entries retained their paths, sizes and modification times. All 170 Preview file checksums matched.

## Phase 12 · Release candidate 0.12.0-rc1 (packaged build)

[Play and rebuild](../RELEASE.md) · [Release ZIP](../builds/Bellwood-Watch-0.12.0-rc1.zip) · [Logs and timing data](../verification/phase12/results.txt) · [Verified source backup](../backups/before-phase12.tar.gz)

**35 of 35 headless suites and 17 of 17 source window suites passed** with Godot 4.8 stable on an Apple M5 Mac. The 19 successful source window launches include two sizes for the UI check and two Lodge checks. The additional ZIP tests included a failed first attempt at the full Long Watch run. Two complete repeats passed.

### What the ZIP ran

- Validated the archive, extracted it separately, checked the pack checksum and compared all five files with the built folder. The builder collected 103 source dependencies including the settings. The pack started for 60 frames outside the project. No game development files or live profile were required.
- [External window checks](packed_game.gd) through the actual launcher passed 130 checks on first launch and 120 on relaunch. Both launches loaded all 102 resources on the manifest. The checks exercised the [versioned title](../verification/phase12/packed_title.png), guide, practice, a [paid random pull](../verification/phase12/packed_field.png), shop offers, battle, [wave report](../verification/phase12/packed_win.png), saving, [both campaign slots](../verification/phase12/packed_saves.png), paused continuation and Quit.
- The [fixed-party Classic test](mixed_window.gd) cleared [12 of 12 waves](../verification/phase12/packed_classic.png) in the extracted pack. The external driver inlined the test-only formation and assertion helpers because the pack excludes the tests directory. Each logged wave matched the source run. This measures the preset party, not the probability of recruiting it.
- The [Long Watch driver](long_window.gd) ran externally against the same ZIP. It used the production controls for training, cores, battle and a mid-campaign reload. Both completed runs cleared all [60 waves](../verification/phase12/long_win60.png) and [18 bosses](../verification/phase12/long_owl.png) with no focus pauses. Every wave had the same tick count and survivor count as the source run, which resumed once after a recorded focus loss.

### Timing issue and retests

The first packed Long Watch run reported **Missing speed in report** on wave 43. The driver waited for a rendered frame between the bell and speed clicks. The process counter advanced by 35,099 frames between reports. The [captured screen](../verification/phase12/late_input.png) already showed victory and the speed control was no longer available. No additional focus loss was recorded at that wave. The underlying cause of the rendering gap remains unknown.

Repeated without changing the code or ZIP, using a clean profile, then again with Godot's `--frame-delay 8` to simulate extra load. Both completed and restored the final victory. No focus handling or test assertion was removed. The [log](../verification/phase12/results.txt) includes the initial failure and the successful traces.

### Save and gameplay checks

The first 40 [save checks](release_test.gd) reproduced 23 failed assertions on the extracted Phase 11 copy. The final set passed 42 of 42 including two extra checks for future battle rules. It covered preserving a distinct prior save across repeated flushes, recovering a damaged primary, ignoring invalid undo records, refusing newer versions and rejecting invalid reel indices, resources, positions and duplicate stock. [Direct scene checks](release_window.gd) confirmed [protected slots](../verification/phase12/protected.png) could not be overwritten through either entry path.

The [compatibility probe](../verification/phase12/compatibility.gd) wrote synthetic Classic and Long Watch saves, Lodge records and discoveries using Phase 11. The release pack read the same files, replayed undo and recruitment, retained upgraded gear, resumed a paused Veteran fight at tick 30 and 2× speed, cleared it and saved the next wave.

Existing suites covered 215 forms, 155 imprint levels, 31 traits, 48 cores, 15 Fate Stones, 63 items with 131 levels, 77 enemies, promotion and absorption, 396 encounter configurations, the six regions, control flows, motion, audio and progression. Headless scripted teams cleared both campaigns on Story, Standard and Veteran. The source Lodge completion test read 72 Renown.

### Drawing performance

The [benchmark](render_window.gd) times CPU work inside the actual draw callback at 1280 × 720, with a fixed party, reduced motion and the same UI state in each version. It excludes GPU presentation and simulation. After six warm-up draws, each screen supplied 60 samples. The four native PNGs matched byte for byte across the two builds. The atlas is created lazily, so these figures exclude its first draw.

| View | Previous median | Candidate median | Previous p95 | Candidate p95 |
| --- | ---: | ---: | ---: | ---: |
| Planning | 2.423 ms | 0.705 ms | 2.558 ms | 0.813 ms |
| Shop | 2.867 ms | 0.753 ms | 3.081 ms | 0.795 ms |
| Boss | 2.469 ms | 0.613 ms | 2.590 ms | 0.649 ms |
| Pause | 3.312 ms | 0.751 ms | 3.419 ms | 0.790 ms |

### Reproduction and boundaries

- Run the project suites on an imported copy with a temporary home and a custom user directory starting with `Bellwood-QA-Long-Legacy-`. Use headless mode for each `*_test.gd`. The road test is silent on success. Use the compatibility renderer and Dummy audio for the window tests. Keep the windows visible. Use 10 fixed fps for Long Watch, 20 for Lodge and mixed, 30 for motion, a real-time 60 fps cap for audio and 60 fixed fps for the other tests. Run fresh Lodge, mixed, Long Watch and completion Lodge in sequence. Use fresh profiles for the protected slot, entry, UI and package checks.
- The pack checks use the unpacked launcher with an external `--script` and no project copy. Use a disposable home containing `/Bellwood-QA-`, point `BELLWOOD_TEST_HOME` to that home and `BELLWOOD_MANIFEST` to the extracted CONTENTS.txt. Run packed_game.gd once, then again with `-- resume` on the same QA profile. The compatibility probe uses its own empty home, first with `-- create` against the older source and then `-- load` against the candidate pack.
- The 557-file source archive was extracted and compared before editing. All 170 Preview checksums matched after testing. The original profile retained its seven paths, sizes and modification times. Tests used synthetic saves. Changed scripts passed gdparse and gdlint.
- All window checks used scripted input. The Mac launcher was executed from the shell. Finder launch, physical speakers and touch, other operating systems, power loss during file rotation, every possible random team and a signed standalone build remain untested. No export templates were installed.

## Phase 11 · Interface and visual polish (historical)

[Interface guide](../UI.md) · [Results and wave traces](../verification/phase11/results.txt) · [Verified backup](../backups/before-phase11.tar.gz)

**34 of 34 headless suites and 15 of 15 Godot window suites passed on macOS with Godot 4.8 stable.** The window log covers 18 successful launches. It includes both UI sizes, the two Lodge scenarios and a second Long Watch run. The Phase 10 balance measurements below are historical. This pass kept game rules, saves and timing unchanged.

### What changed and what was checked

| Area | Evidence |
| --- | --- |
| Title and navigation | Compared the [original](../verification/phase11/before_title.png), [fresh](../verification/phase11/ui_title.png) and [returning](../verification/phase11/return_title.png) menus. Exercised the tutorial, both campaign slots, settings, pause, save, resume and reports. |
| Field and equipment | [Window checks](polish_window.gd) at 640 × 360 and 1280 × 720 covered nine states each. Checked control bounds, hit tests at their centers, Tab and pointer focus, unchanged party snapshots after hints, three gear slots, separation of traits and imprints, and a frozen pause screen. Compared [the previous layout](../verification/phase11/before_sockets.png) with the [two-core field](../verification/phase11/ui_sockets.png). Inspected the [ten-ally party](../verification/phase11/guide_party.png), [shop](../verification/phase11/ui_shop.png), [upgrade](../verification/phase11/upgraded.png) and [promotion](../verification/phase11/promote.png). |
| Text and placement | [Catalog checks](polish_test.gd) covered 215 form descriptions, 155 imprint levels, 48 socket names, 131 item levels and all 63 offer hints. Ghost Choir needed five lines at all five levels. Enlarged the choice cards and checked line width, count and word preservation. Tested blocked destinations, valid moves, reserve placement and identifying the recipient for absorption or promotion. |
| Regression coverage | The full headless set included recruitment, effects, progression, recovery, 396 encounter configurations and 2,292 enemy profiles. Scripted teams cleared 12 Classic waves and 60 Long Watch waves on each of three difficulties. The shop and combat tests covered every item and level. |
| Window campaigns | Separate runs exercised reel misses and matches, placement, combining, traits, cores, retries, trading, gear, scouting and combat. A fixed team cleared [Classic](../verification/phase11/complete.png). Long Watch used the actual controls for training, core choices, bells, a wave 31 checkpoint and the [last boss](../verification/phase11/long_owl.png). The [final report](../verification/phase11/long_win60.png) reopened after returning to Classic. The completion check read 72 Renown. |

### Rendering delays and retest

On the first Long Watch pass the frame counter jumped between reports 42 and 43, and again before report 60. The window was brought forward for the final report. The test logged two focus pauses and completed all 60 waves. Its pause handler requires a preceding focus loss before it clicks Resume. The evidence does not establish the cause of both delays.

Repeated the entire Long Watch window script with a fresh isolated profile and Godot's `--always-on-top` option. There were **zero combat pauses**, 60 victories and 18 bosses. The largest gap between logged frames, including startup, fell from 4,213,884 to 99. All 60 tick counts and all 60 survivor counts matched exactly. Both traces are in the [log](../verification/phase11/results.txt). The foreground flag was used only for the retest. The game retains its existing focus-loss behavior.

### Reproduction and limits

- Run from a copy with a disposable home and a fresh Godot custom user directory beginning with `Bellwood-QA-Long-Legacy-`. Import first. Run every `tests/*_test.gd` headlessly. The first sandboxed run printed a macOS system certificate lookup diagnostic. The isolated repeat passed all 34 with no errors or warnings. Import and 60-frame startup also passed. The old road suite exits silently on success. All eight changed or added GDScript files passed gdparse and gdlint.
- For real windows use the compatibility renderer and Dummy audio. Run the UI check at each size with fresh profiles. Use 1280 × 720 for entry, motion and regions, and 640 × 360 for the rest. Use fixed 10 fps for Long Watch, 20 for mixed and Lodge, 30 for motion, and 60 for the other window scripts except audio, which uses a real-time 60 fps cap. Run fresh Lodge, mixed, Long Watch and Lodge with `-- --complete` in order on one clean profile.
- Window checks inject input into Godot's viewport. The UI test uses a fixed party for the two-core boss encounter. Screenshots capture the native 640 × 360 viewport. Physical input devices, speakers, other display scales, exported builds and every possible random party were outside this test. Audio checks measure the internal mix.
- The pre-edit archive extracted and matched 513 project files. Its SHA-256 is `2773e23b932d436e2ec963d17d87ef23b3f84dd35259069a01f9bf6bdc463711`. All 170 Preview file checksums matched after testing. The original player directory retained the same seven file paths, sizes and modification times. No player save was loaded for testing.

## Phase 10 · Combat balance and enemy difficulty (historical)

[Player guide](../README.md#difficulty) · [Tuning and measurements](../BALANCE.md) · [Before](../verification/balance_before.csv) · [After](../verification/balance_after.csv) · [Results and wave logs](../verification/balance_results.txt)

**33 of 33 headless scripts and 14 of 14 window scripts passed on Godot 4.8 stable for macOS.** Results combine isolated runs and the retests below. The [log](../verification/balance_results.txt) lists 15 successful window launches because Lodge has separate fresh and completion checks. The balance sweep ran separately. The last change was confined to the audio test harness, followed by another audio window run, headless audio and balance checks, import, startup and lint.

### Verification

| Check | Coverage |
| --- | --- |
| [Independent checks](balance_test.gd) | All 72 Classic region/wave combinations and 60 Long Watch waves on three difficulties. Tested 396 schedules, 2,292 scheduled enemy profiles in combat, boss selection, regular and elite values, 215 ally profiles, the opening at three placements, held heals, pause timing and replay boundaries. |
| [Controlled fights](balance_sweep.gd) | 828 fights against the extracted previous build and the same 828 on the update. Repeats matched byte for byte. Every encounter ended before the time limit. The sweep counts both victories and defeats as valid outcomes. See the [measurements](../BALANCE.md#measured-results) for exact counts and limitations. |
| [Scout window](balance_window.gd) | Compared the [elite](../verification/balance_elite.png) and [regular](../verification/balance_regular.png) Ironcaps on Standard Classic Watch 11 with actual spawns, selected the [live regular](../verification/balance_inspect.png), checked clock freeze, previewed the [Veil boss](../verification/balance_boss.png) and observed the [opening gap](../verification/balance_gap.png). |
| [Arena window](arena_window.gd) | Used seeded two-ally scenarios for a miss, free nudge, multi-line reward, placement, drag, absorption, promotion, undo, reserve persistence, equipment upgrades, cores, boss progression, [Classic victory](../verification/balance_win12.png), pause and bell replay. A lone Bell lost wave 2 five times. Four regroups preserved the plan and funds, then [the final loss](../verification/balance_last_heart.png) started a new run with one Ward and five hearts. |
| Campaigns | The [mixed party](mixed_test.gd) cleared 12/12 Classic waves on each difficulty. [Long Watch](long_watch_test.gd) cleared 60/60 on each difficulty, with real purchases from run funds for Veteran's final boss. The mixed team starts promoted. These campaign tests establish a route through the content for the tested parties. |
| Campaign windows | Standard Classic cleared 12/12 with the mixed team and again in the seeded arena scenario. [Long Watch](../verification/balance_win60.png) cleared 60/60 with all 18 bosses, one resumed focus pause and all seven allies standing at the end. The Lodge confirmed 72 Renown. Separately, the regional window won all 18 Classic boss encounters. |
| Additional windows | The shop bought, equipped, maximized and sold all 63 items. The roster browsed all 215 forms. Tests also covered both promotion paths, 119 trait choices, tutorial, both slots, shared discoveries, 10 deployed allies, options, effects and all six regional landscapes. |
| Catalog regressions | Covered 215 form encounters, 86 masteries, 155 imprint levels, 119 trait values, all 131 equipment levels, 48 cores, 96 paired core combat cases, 30 Fate cases, 77 enemies, 18 bosses, 480 journal records and 50 honors. Collection completion uses synthetic data. |
| Replay from the previous build | Created seven QA saves in the verified Phase 9 copy at tick 75 after ringing at tick 15. Classic waves 1, 6 and 12 and Long Watch waves 1, 16, 40 and 60 matched at restoration and resolution. Compared ticks, outcomes, spawn and defeat counts, actor IDs, roles, HP, positions, hit, damage, healing, casts, shots and kills. The fourteen recorded states included victories and losses. |

### Issues found and retested

- A slower trial Pike broke the existing wave 12 regression. The final pace is 58 px/s. The initial Classic late-wave hit adjustment also let a regular enemy outdamage its elite. The updated pack rates keep all tested elites ahead in both HP and hit.
- The first Scout test targeted the third arrival. The regular Ironcap is fourth, one second into combat. The updated test verifies both the specific arrival and its live actor.
- An older window assertion expected a fresh run after one ordinary defeat. It now plays through all four retries. The report uses singular wording for a single kill or heart and identifies the boss from the schedule. In Watch the first arrival on wave 12 is a Podmother, while the boss is Hollow Hart.
- An early Scout test and an arena run stopped on unexpected pauses. The window helper now records focus exits by fight and tick, verifies a matching pause freezes eight rendered frames, and uses the visible resume control. It still fails an unexplained pause. This affects test input only. The game retains focus-loss pause and mute.
- The audio test recorded silence when focus left during foreground measurements, including on an isolated retry. The harness now checks that any running loops pause on that event, then simulates a focus return inside the QA window. The dedicated focus test disables that helper and measures actual silence and resumed signal. The final pass registered 83 cues, a loop wrap, zero peak on focus loss and 0.051 after focus return. No production audio behavior changed.
- One Field Guide run passed its assertions but logged 11 ObjectDB instances and five resources still in use at engine exit. Two fresh runs with verbose diagnostics passed with no such message. The cause of that single shutdown warning is unresolved.

### Reproduction and limits

Use a copy of the game, a disposable home and a separate Godot user directory starting with `Bellwood-QA-Long-Legacy-`. Import the copy before running each `tests/*_test.gd` via Godot's headless script option. The older road test exits silently on success. The [sweep instructions](../BALANCE.md#reproduce-the-comparison) cover the CSVs. Keep the real player directory separate.

Window scripts send viewport events in actual Godot windows using the compatibility renderer. Entry, motion and regional art use 1280 × 720. Other scripts use 640 × 360. Use fixed 10 fps for Long Watch, 20 for the mixed team and Lodge, 30 for motion, 60 for other scripts except audio, which uses a real-time 60 fps cap. Run fresh Lodge, mixed, Long Watch and Lodge with `-- --complete` in that order on one clean profile. Use fresh profiles for the other scenarios. Dummy audio measures the game mix internally. Physical speakers, hardware touch, exported builds and every possible team or random sequence remain unverified.

Import and main-scene startup passed. Changed scripts passed gdparse and gdlint. The macOS headless runner printed a system certificate lookup diagnostic on startup. The passing tests logged no game errors or warnings.

The [pre-Phase 10 archive](../backups/before-phase10.tar.gz) extracted and matched 493 files before edits. SHA-256 is `ec5b53581164a50b5832bc03cc36cbed99ba1c626e374de9692cb703324aef38`. The archive excludes older backups, caches and player files. All 170 Preview checksums and all seven real player file paths, sizes and modification times matched preflight. The real saves were never used as test inputs.

## Phase 9 · Classic command, recovery and the Field Guide (historical)

[Player guide](../README.md#classic-command-and-hearts) · [Field Guide](../FIELD_GUIDE.md) · [Screenshots](../verification/guide_forms.png) · [Test results and wave logs](../verification/guide_results.txt)

Godot 4.8 stable on macOS ran **27 of 32 headless scripts** and **10 of 13 graphical scripts** on isolated copies of the final game. All selected scripts passed. There were eleven graphical launches because the Lodge script ran twice. Earlier sections describe their own historical builds.

| Check | Observed result |
| --- | --- |
| [Command and recovery](command_test.gd) | Checked all 73 Renown scores, manual deployment through eight places, two extra direct Fate gifts, a waiting gift, undo, ten allies in combat, recovery after a win, four paid heart retries, ordinary and boss loss boundaries, consumed donor removal, Pearl healing and a legacy record without hearts. |
| [Collection logic](collection_test.gd) | Checked all 480 entries, 50 distinct honors, branch links, page selection, filtering, the correct tracking chapter for all 15 stones, discovery after undo, shared mode records, file recovery and newer-format protection. Full completion used a synthetic journal. |
| [Collection window](collection_window.gd) | Confirmed title browsing left the journal and campaigns untouched. Searched for Ward, explored both branches and opened all eight tabs. Confirmed 18 boss results, pause isolation, back navigation, reload and shared Long Watch progress. A prepared lone Ward lost a real wave 3 battle and [regrouped](../verification/guide_retry.png) with four hearts. A separate ten-ally fixture [fought](../verification/guide_party.png), opened [stats](../verification/guide_stats.png), won and advanced intact. |
| Campaigns | Headless tests cleared 12/12 Classic waves and 60/60 Long Watch waves on each difficulty. Standard desktop tests cleared Classic with a fixed squad and Long Watch with its campaign party, winning 18/18 boss fights. Long Watch registered one focus change by wave 1 and zero combat pauses. The final Lodge check reported 72 Renown. |
| Content | Tested 215 form encounters, 86 masteries, 155 imprint levels, 119 trait values, all 131 equipment levels in combat, 96 core combat cases, 30 Fate cases and 77 enemy profiles. The shop window bought, equipped, maxed and sold all 63 items. Separate trait and enemy windows exercised all 119 choices and all 18 regional boss fights. |
| Other checks | Title and tutorial, both saves, pause and options, motion, six landscapes, audio logic, import and main scene startup passed. The changed scripts passed gdparse and gdlint. The headless macOS runner printed a system CA lookup diagnostic on startup. There were no game script errors in the final runs. |

The first gallery test exposed a blank search that returned no results. The filter now handles an empty search explicitly. The Fate card now derives the choice wave from chapter membership, including objectives with early deadlines. The final suites include both fixes.

### Limits and reproduction

These runs used disposable profiles and copies of the game. The title, motion and regions scripts ran at 1280 × 720, other windows at 640 × 360, with the Dummy audio driver. The campaign runs establish that the tested parties can clear both modes. They do not establish balance for every composition. The new tests do not demonstrate earning all 480 records naturally. Touch hardware, external exports and physical audio were outside this pass.

The existing supply-based recruitment system was left unchanged. The headless core selection, reel, roster, shop and upgrades scripts and the graphical arena, audio and roster scripts exercise that system and were excluded. The command tests cover deploying waiting allies and direct Fate gifts. Ordinary recruitment limits remain separate from command. No trait waives the limit. The new heart cost, boss boundaries and two extra places are Bellwood rules.

For the new tests, use a clean copied project with a disposable home and a custom user directory starting with `Bellwood-QA-Long-Legacy-`. After importing that copy, run `tests/command_test.gd` and `tests/collection_test.gd` as headless Godot scripts. Run `tests/collection_window.gd` in a fresh graphical profile with the compatibility renderer and fixed 60 fps. Never use the live player directory.

The [pre-Phase 9 backup](../backups/before-phase9.tar.gz) extracted and matched 462 files before editing. Its SHA-256 is `2c96fab0ec8ad34e5efbfc15895d0e34a1196bce28804740f423803f275f9960`. All 170 Preview file checksums and the seven player file paths, sizes and modification times matched the preflight. The real player files were never loaded by the tests.

## Phase 8 · Title, practice and campaign controls (historical)

[Player guide](../README.md#start-here) · [Title](../verification/entry_first_title.png) · [Practice](../verification/entry_lesson_move.png) · [Campaigns](../verification/entry_campaigns.png) · [Pause](../verification/entry_pause.png) · [Results and wave log](../verification/entry_results.txt)

On Godot 4.8 stable for macOS, **25 of 30 headless scripts and 9 of 12 graphical scripts ran on the final build. All selected scripts passed.** The Lodge ran twice. The final pass excludes the headless cores, reel, roster, shop and upgrades scripts and the graphical arena, audio and roster scripts because those scenarios exercise supply-based spins. The pre-existing recruitment flow remains unchanged. Earlier results below apply to their own builds.

| Check | Observed result |
| --- | --- |
| [Entry logic](entry_test.gd) | Both slots, all three difficulty levels, one starting Ward, initial spawns, reinforcements, live stats, exact paused replay, Long Watch regroup, missing difficulty in older records, malformed levels, fallback generation and protection when neither record reads. |
| [Entry window](entry_window.gd) | Started from a clean title. Chose the two campaigns, changed and reloaded audio and visual options, inspected stats, canceled restart and replacement, confirmed replacement, returned to the title, continued a live battle at the saved tick and earned Renown. Verified the other campaign survived replacement. |
| [Tutorial](../arena/tutorial.gd) | The fixed company cleared the practice wave through both branches. Verified a misplaced drop, movement into support range, inheritance, promotion with trait, glove purchase and equipment, pause, replay and keyboard navigation. Practice created no campaign or Lodge record on a clean profile. Existing records and previous generations matched their pre-practice checksums. |
| [Long Watch sweep](long_watch_test.gd) | All 60 waves passed on Story, Standard and Veteran. A flat 120% Veteran start had defeated the starting Ward. The final curve begins at 105% and reaches 120% at wave 4. The Veteran test spent earned marks on upgrades and equipment for wave 60. |
| [Classic sweep](mixed_test.gd) | A prepared mixed party cleared 12 waves on all three difficulties. These are combat fixtures. They do not demonstrate every possible party can complete a run. |
| Standard desktop campaigns | A fixed Classic party cleared 12/12. Long Watch cleared 60/60 and 18/18 bosses, resumed at wave 31 and restored final victory. Combat ticks and survivors matched the [Phase 7 record](../verification/audio_results.txt) for all 60 waves. The Lodge reached 72 Renown. |
| Other desktop checks | All 63 shop cards through purchase, equipment, maximum level and resale. All 119 trait choices. All 77 enemy profiles and 18 regional boss victories. Motion, reduced effects, six fields and the route map passed. |

The title, motion and region scripts used 1280 × 720. Other windows used 640 × 360. The window tests used viewport input and the Dummy audio driver. Physical audio output, touch devices, exports, exhaustive balance and arbitrary party combinations remain unverified. The sandboxed headless engine logged its macOS certificate lookup error. The tests used no network service. Import, title startup and parsing and lint of the changed scripts passed.

To repeat the new checks, copy the game without the Godot cache. Use a temporary home and a fresh custom user directory starting with `Bellwood-QA-Long-Legacy-`. Import the isolated copy first. Run `godot --headless --path . --script res://tests/entry_test.gd`. For the window test use `godot --path . --resolution 1280x720 --rendering-method gl_compatibility --audio-driver Dummy --fixed-fps 60 --disable-vsync --script res://tests/entry_window.gd`. The window test refuses a populated campaign or Lodge profile.

The [pre-update backup](../backups/before-phase8.tar.gz) extracted and matched 436 files before edits. Its SHA-256 is `822f2d17045e6eca7bf469b35b8ee6d4cfd6bdd1bac0a61e7ab5d1934554b960`. All 170 BellwoodPreview file checksums matched. The player's file names, sizes and modification times matched the starting inventory. The three final QA copies matched the source scripts, project settings, scenes, tools, tests, artwork and audio.

## Phase 7 · Sound and music

[Audio guide](../AUDIO.md) · [Controls](../verification/audio_menu.png) · [Muted](../verification/audio_muted.png) · [Recorded gameplay mix](../verification/arena-mix.mp3) · [Test totals, mix levels and 60-wave log](../verification/audio_results.txt)

**29 of 29 headless suites and all 11 graphical scripts passed** with Godot 4.8 stable on macOS using disposable copies and separate profiles. The Lodge script ran twice. Import, main scene startup, parsing and lint of the changed scripts passed. The sandboxed system certificate lookup still logged a macOS error in headless mode. These checks work offline.

| Check | Result |
| --- | --- |
| [Audio logic](audio_test.gd) | Checked two music loops, six regional loops, 37 cue definitions, seven class mappings, priority at eight simultaneous effects, mute, focus, quieter menus, promotion, confirmed and rejected transactions, victory, defeat and silent checkpoint catch-up. Verified defaults, invalid fields, out-of-range values, failed writes and preference reload. |
| [Audio window](audio_window.gd) | Opened the panel with A and from Home, adjusted the mix by keyboard and mouse, switched between campaigns, and checked a frozen combat tick while adjusting audio. Recorded 94 cue events during a seeded miss, nudge, match, recruitment, absorption, shop actions and a prepared Eclipse Owl victory. Reopening the report did not replay the win. |
| Game output | Captured the game bus with Godot's Dummy driver. Mute and simulated focus loss produced zero signal. Effects, music and ambience each produced signal in isolation. Seeking near the end of Hearth confirmed a wrap on the same playback instance. The eight-effect burst with all controls at maximum peaked at 0.656 and the live mix at 0.316 on a 1.0 scale. The [stereo sample](../verification/arena-mix.wav) contains 524,288 frames at 44.1 kHz. |
| Campaigns | Classic completed 12/12. Long Watch won 60/60 with 18/18 bosses and zero combat focus pauses. Wave numbers, combat ticks and survivors matched the [Phase 6 log](../verification/region_results.txt) on all 60 waves. The Lodge showed 72 Renown at completion. |
| Other regressions | Passed arena controls, focus pause, all 63 shop cards through maximum level and sale, all 131 item levels, 215 form profiles, 119 trait values, all 77 enemies, the six fields, motion, saves and reload. The headless suites also cover reels, imprints, cores and Fate Stones. |

A stale import initially disabled ambient looping. A fresh import and explicit loop checks verified the shipped settings. Repeated headless runs exposed intermittent audio references at exit when tests freed their scenes immediately before quitting. The solo and audio tests now allow the background mixer to release its buffers. The audio test also checks that the combat playback object was released. Six extra audio runs and two extra solo runs passed with verbose logging and no resource warnings.

For a repeat, copy the project without its cache and use a temporary home and a fresh Godot custom user directory starting with `Bellwood-QA-Long-Legacy-`. Import that copy first. Run `godot --headless --path . --script res://tests/audio_test.gd`, then `godot --path . --resolution 1280x720 --rendering-method gl_compatibility --audio-driver Dummy --disable-vsync --max-fps 60 --script res://tests/audio_window.gd`. Allow real time for the mixer. The region and motion windows also ran at 1280 × 720. Campaigns and other windows ran at 640 × 360.

These were scripted desktop runs. The audio test measured the engine mix. Physical speakers, mobile builds, every party combination and all possible overlapping sounds remain untested. The runtime, assets, project settings and scenes matched the tested copies. Checksums of all 170 Preview files and the player directory's filenames, sizes and modification times stayed unchanged.

The [pre-audio archive](../backups/before-phase7.tar.gz) was extracted and compared before editing. It contains 380 files, excluding generated caches, older archives and external saves. SHA-256 `06c4ffa15b9a648958225d8eb3908830368c84c70e463f09280732ea8149cbef`. Earlier results below refer to their respective builds.

## Phase 6 · Regional battlefields and scouting

[Regional guide](../REGIONS.md) · [Six landscapes](../verification/region_atlas.png) · [Map](../verification/region_map.png) · [Scout](../verification/region_scout.png) · [Suite results and 60-wave log](../verification/region_results.txt)

**28 of 28 headless suites and all 10 graphical scripts passed** using the installed Godot 4.8 stable on macOS. The Lodge script ran twice, once for each end of progression. Import, main scene startup, GDScript parsing and lint of changed scripts passed. A macOS system certificate lookup error appeared in sandboxed headless logs. No network service was needed and the final passing logs had no other errors.

| Test | Evidence |
| --- | --- |
| [Landscape checks](regions_test.gd) | Rebuilt each of six 190 × 130 paintings in memory and compared the RGB pixels with the imported textures. Checked distinct skies and floors, all 60 route assignments, selection, undo, fight lock, pause timing, bounds and fallback. This test caught two stale PNGs during revision. Both were replaced and the suite passed on the final files. |
| [Region window](regions_window.gd) | Used the real controls to visit all six fields, checked six different rendered foregrounds, canceled or undid changes, toggled ambient motion, inspected another region during a locked battle, opened all six map rows, returned with Back and Esc, reopened a row with Enter and restored Classic with Veil combat paused. |
| [Long Watch](long_window.gd) | Cleared all 60 waves and 18 bosses, captured all five region changes, resumed at 31 and reopened the [wave 60 victory](../verification/region_victory.png). The window logged a focus change before its first clear and zero combat focus pauses. Wave numbers, combat ticks and survivors matched the completed Phase 5 run for every wave. |
| Other windows | Classic 12/12, fresh Lodge and completion at 72 Renown, arena actions and focus pause, 63 shop transactions through max and sale, 215 roster profiles, all 119 trait choices, 77 enemies and 18 regional boss wins. Both motion fixtures passed, including [Mirror Fen](../verification/region_fen.png) and [Aurora Veil](../verification/region_owl.png). |

The region and animation scripts ran at 1280 × 720. Campaign and other graphical checks ran at 640 × 360. For a repeat use disposable copies, a temporary home and fresh custom user directories starting with `Bellwood-QA-Long-Legacy-`. After importing, run Godot with `--headless --path . --script res://tests/regions_test.gd` and then `--path . --resolution 1280x720 --rendering-method gl_compatibility --audio-driver Dummy --fixed-fps 60 --disable-vsync --script res://tests/regions_window.gd`. The campaign follows the order below with a separate profile.

The runtime, art, project settings, scenes, tools and test scripts matched both tested copies. All 170 Preview file checksums and the player save directory's filenames, sizes and modification times matched their initial inventories. The [pre-update backup](../backups/before-phase6.tar.gz) was extracted and compared before edits. It contains 341 files, excluding caches, older archives and external player saves. SHA-256 `5b22e49ebbd6d92dbc788604c9a36fe950999537820143058023b1c998f410df`.

These are scripted desktop runs with selected parties and test fixtures. Device builds, every team composition and a full 1280 × 720 Long Watch run were outside this pass. Earlier screenshots and results below describe their respective builds.

## Phase 5 · Character motion and combat effects

[Player guide](../MOTION.md) · [Combat video](../verification/combat-motion.mp4) · [Pose sheet](../verification/long_poses.png) · [Suite summaries and wave log](../verification/motion_results.txt)

**27 of 27 headless suites passed in isolated profiles with Godot 4.8 on macOS.** The installed GDScript parser and linter passed on the changed scripts. The sandboxed macOS system certificate lookup reported an error. The offline tests needed no network and the passing logs contained no other errors.

| Check | Result |
| --- | --- |
| [Motion tests](motion_test.gd) | All 215 forms and 77 enemies used the expected atlas cells. Checked pose selection, reduced motion, event limits and expiry, blocks, healing, casts, burns, a knockout, bell, boss warning and impact, pause, 2× and two mid-fight checkpoint replays. |
| [Rendered motion test](motion_window.gd) | Two scripted parties fought Eclipse Owl and Mirror Gar in a real window. Both won. Observed attacks from all seven classes and six event types across the fights. Checked live idle changes, static reduced idle, the V key, both Home menus, preference carryover, warnings, identical paused pixels over 18 frames and resuming at 2×. Captured 551 and 304 frames respectively. The silent 30 fps clip decodes to 855 frames. |
| [Classic](mixed_window.gd) and [Lodge](lodge_window.gd) | A fresh Lodge opening and the fixed-party 12/12 Classic clear passed in graphical sessions. |
| [Long Watch](long_window.gd) | The completed graphical run recorded 60 wins, 18 bosses, zero focus pauses and zero failed checks. It switched campaigns after wave 30, resumed at wave 31 and reopened the [final victory](../verification/motion_win60.png). [Wave 60](../verification/motion_owl.png) ended in 509 ticks with six standing. |
| Pre-update comparison | In temporary copies, all 72 regional battle records matched byte for byte across the six regions and 12 waves. These included ticks, outcome, defeated and spawned counts, ally IDs, positions, HP, damage, healing, kills, shots and casts. All 60 Long Watch duration and survivor summaries also matched. These samples do not cover every possible build. |

A separate headless input pass used temporary copies of the existing window scripts with the display requirement and screenshot steps omitted and process frames in place of rendered frame waits. The game files were unchanged. Fresh Lodge, 12 Classic waves, 60 Long Watch waves, completion at 72 Renown, arena controls and simulated focus loss, all 63 shop items, 215 profiles, 119 trait choices, 77 enemy profiles and 18 regional boss wins passed. This pass checks UI input and state. Only the graphical runs above verify rendered output for Phase 5.

**Desktop limitation.** Earlier graphical attempts ended at different points without a completion marker. There was no logged script failure, close-request diagnostic or combat pause explaining the exits. The native-size run below completed. The cause remains unknown and a full 1280 × 720 Long Watch run is unconfirmed. The motion test was captured in a 1280 × 720 window. The sheets show all 292 sprites in two poses plus 12 poses for representative roles. Individual animation frames for every form and every possible effect combination were not manually reviewed.

**Repeat in a disposable project copy** with an empty custom user directory beginning with `Bellwood-QA-Long-Legacy-` and a temporary home. Import the copy first. Use the installed Godot executable for these commands. The optional capture argument writes PNGs to that test profile.

```sh
godot --headless --path . --script res://tests/motion_test.gd
godot --path . --rendering-method gl_compatibility --resolution 1280x720 --fixed-fps 30 --disable-vsync --script res://tests/motion_window.gd -- --capture
```

For the graphical campaign use a separate clean QA profile. Run the fresh Lodge and mixed-party Classic tests in the order described below, followed by the successful native-size configuration.

```sh
godot --path . --rendering-method gl_compatibility --audio-driver Dummy --resolution 640x360 --fixed-fps 10 --disable-vsync --script res://tests/long_window.gd
```

The [pre-update archive](../backups/before-motion.tar.gz) was extracted and compared before editing. Its 312 files exclude older backup archives, caches and external saves. SHA-256 `d2a980804d5b10c0e584c7ee776ca5b592eacb022fcd9d51e1c3429c9b2ee1b2`.

## Earlier Phase 4 · Watch Lodge

[Player guide](../LODGE.md) · [Results by suite](../verification/lodge_results.txt) · [First clear](../verification/lodge_first.png) · [Shared menu](../verification/lodge_menu.png) · [Final rank](../verification/lodge_complete.png)

**26 of 26 headless suites passed** with Godot 4.8 on macOS. Every `tests/*_test.gd` process exited zero. The road script is silent on success. The installed GDScript parser and linter passed on the edited files. The macOS certificate lookup warning appeared in sandboxed headless runs. The logs contained no script errors or failed assertions.

| Check | What was verified |
| --- | --- |
| [Lodge tests](lodge_test.gd) | Checked each score from 0 to 72, all 15 unlock requirements, Preview item caps and 90 wave 1 fights across the two modes. Checked actual equipment values, Bark Glove damage at each tier, a seeded first shelf collision, trade, upgrade, sale, undo, regroup and opting out. |
| Persistence | Loaded existing plans and paused combat without changing the running loadout. Checked duplicate reports, both finales, unearned choices, invalid totals, an interrupted rotation, fallback, unknown future format, failed writes, retry and preservation of two invalid generations. Failure cases use disposable files. |
| [Lodge window](lodge_window.gd) | Opened a fresh Classic game, checked the locked final card, cleared wave 1, selected Bark Glove, opened Long Watch and earned the second unlock. Changed the next item by keyboard, verified saved teams were unchanged, replayed a clear, removed the selection and restarted both modes. |
| [Classic arena](arena_window.gd) and [roster](roster_window.gd) | Verified reserve placement, nudge, overflow, free movement, focus pause, defeat, promotion with trait choice, cores and campaign completion. Inspected 215 forms, promoted to mastery, replaced an imprint, undid it and reloaded combat. |
| [Shop](shop_window.gd), [traits](traits_window.gd) and [enemies](enemies_window.gd) | The shop test bought, equipped, upgraded to the cap and sold all 63 items with a funded party after the opening scenario. The other tests inspected 119 trait options and 77 enemies, with all 18 regional boss fights won. |

Five older headless suites failed on both the first pass and the extracted pre-update game. They still assumed a starting Bow beside the Ward. The affected tests now use the explicit [two-ally fixture](formation_fixture.gd) where a second unit is required, and compare a miss to the actual starting roster. [Solo](solo_test.gd) and the fresh Lodge window exercise the real one-Ward opening. Older window scripts now confirm promotion traits and close the selected-unit panel before further placement. An initial Lodge test also attempted to access a Long Watch property in Classic. The corrected window tests passed.

To repeat the Lodge window checks, use a disposable copy with a **new empty** custom user directory whose name starts with `Bellwood-QA-Long-Legacy-`. Run the installed Godot with `--path . --rendering-method gl_compatibility --resolution 1280x720 --fixed-fps 20 --disable-vsync --script res://tests/lodge_window.gd`. In the same isolated profile run [mixed_window.gd](mixed_window.gd), then [long_window.gd](long_window.gd), then the Lodge script again with `-- --complete` appended. Use a separate profile for other fixture tests.

All eight window scripts passed. In the same isolated profile across separate launches, the [fixed-party Classic test](mixed_window.gd) cleared 12 waves, then [Long Watch](long_window.gd) cleared 60 waves and 18 bosses with no combat focus pauses. The completion check loaded 72 Renown, inspected all 15 unlocked cards, selected Elk Saddle, reopened the recorded final victory and won a new first wave wearing it.

This verifies scripted desktop flows and selected teams. It does not establish balance for every possible build. Recovery tests simulate interrupted writes on disposable files. No real power cut or other operating system was tested. Prior campaigns already replaced before this update cannot be credited from missing checkpoints.

The tested runtime, art, scripts, scenes and project settings matched the project. The QA copy had a separate profile override. All 170 Preview checksums and the normal save directory's file names, sizes and modification times matched the initial inventories. The [verified archive](../backups/before-legacy.tar.gz) contained 294 files and was extracted and compared before edits. SHA-256 `7a24ecffa586ad25fb0daca9fdcd0b49d7ab3f9496b06b63981fdd9ba042990a`.

## Earlier Long Watch

[Campaign guide](../LONG_WATCH.md) · [Map](../verification/long_map.png) · [Training](../verification/long_train.png) · [Final fight](../verification/long_owl.png) · [Victory](../verification/long_win60.png) · [Window log](../verification/long_window.txt)

**20 of 20 targeted headless suites passed.** The [new campaign suite](long_watch_test.gd) and a [scripted macOS window run](long_window.gd) each cleared 60 consecutive waves in Godot 4.8. The window run used actual scene controls in a copy with a dedicated QA profile. The original 12-wave party in that profile was unchanged after switching modes twice.

| Check | Result |
| --- | --- |
| Route and combat | All 77 enemy types appeared, including summons. All 18 bosses fell. The final fight took 509 simulation ticks (17.0 seconds) with six of seven defenders standing. |
| Progress | Checked arrival schedules, bonus marks, lesson spending, training limits, party growth, returned donors, one clear per wave and the final lock. The sweep used Edgewise, Gale Sprint, Crown Hunter, Double Nock and two cores. |
| Recovery | Paused saves replayed to the same tick and defeated count on waves 1, 10, 13, 21, 34, 48, 59 and 60. Checked undo after reload, inventory, rejected invalid plans, retry, regroup and fallback after damaging a disposable checkpoint. Some isolated recovery cases force loss or victory to check settlement. |
| Window | Entered through Home, started over, trained, inspected the map and Scout, used cores and bells, resumed wave 31 after leaving, and reopened the final victory. One focus change was logged by wave 1. Zero combat pauses and zero failed checks. |
| Regressions | Passed traits, trait flow, encounters, enemy effects, solo, mixed, form effects, imprints, arena skills, arena, combat, core effects, Fate, formation, item effects, mastery, promotion, road and wave. The road test reports by exit code. |

Early balance runs lost to the last group. The final route pairs Eclipse Owl with four escorts. The first window attempt stopped after wave 56 without a completion report. Its cause remains unknown. Two later runs completed, including the final UI build. Both required an explicit victory count. The installed parser and linter passed for the changed scripts. Headless runs printed a macOS certificate lookup diagnostic. No script errors or failed checks remained.

This verifies one winning build. It does not cover all party combinations, a full equipment shopping pass, random recruitment or other platforms. The Fate regression covers the original mode. Long Watch uses a fixed company and the same clearing across regions.

Runtime files, art, tests, scenes and project settings matched the tested copy. All 170 Preview checksums and the normal player files' names, sizes and modification times matched their pre-edit inventories. The [pre-campaign backup](../backups/before-long-watch.tar.gz) was extracted and compared before edits. Its SHA-256 is `4b0d5d5a9ff6b7ed2e3c37d99cbb9946fa967687c36b1cc74a61d37954439e8e`.

## Earlier unit traits

[Player rules and all 119 choices](../TRAITS.md) · [Verified pre-trait backup](../backups/before-traits.tar.gz) · [Picker](../verification/trait_picker.png) · [Promotion](../verification/trait_promotion.png) · [Absorption](../verification/trait_absorb.png) · [Equipped](../verification/trait_unit.png) · [Live inspection](../verification/trait_combat.png)

**19 of 19 targeted headless suites passed**, plus a scripted Godot 4.8 window test on macOS. Tests used an isolated project copy and QA user directory. The tested runtime files, tests, art, scene and project settings matched BellwoodGame. The isolated copy also had a profile override. The normal player file list, sizes and modification times were unchanged. All 170 Preview file checksums matched the pre-edit inventory.

| Check | Final result |
| --- | --- |
| [Trait effects](traits_test.gd) | 31 profiles and 119 values passed against the [Preview CSV](fixtures/preview_traits.csv). Includes grade and slot restrictions, raw hit and cooldown expectations, guard timing, target order, marks, consumption, class restrictions, six basic books and limits on repeated triggers. |
| [Trait planning and persistence](trait_flow_test.gd) | All 215 forms completed a wave 1 battle alongside a Ward with one to three assigned traits. Checked opening forecasts, cooldowns, the 34.8 Briarshot hit and separate trailing damage, both promotion stages, absorption, retirement, chapter reset, undo, invalid badges, legacy plans, planning reload and combat replay. Some isolated reward checks force a victory to examine settlement separately. |
| Existing 17 headless suites | Passed encounters, enemy effects, solo, mixed, form effects, imprints, arena skills, arena, combat, core effects, Fate, formation, item effects, mastery, promotion, road and wave. Includes 72 regional fights, 77 enemy effects, 86 mastery paths and 155 imprint levels. |
| [Actual window](traits_window.gd) | Opened 31 profiles and selected 119 values for inspection in the production scene. Chose Edgewise, Gale Sprint and Crown Hunter, checked cancellation, both promotion ranks, locked slots, cross-class absorption, undo, re-absorption, frozen combat inspection, a wave 1 win, wave 2 advance and checkpoint reload. Zero failures or focus pauses. |

The first effect run included six incorrect expectations. Five missed Double Nock's independent third-shot echo after absorbing a Bow. The sixth included a bonus from the other Pike branch. The revised test asserts both sources of damage and tests the Pike Ledger on a Bow. The final runs passed. The installed parser and linter passed on all edited arena scripts and new tests. The sandbox printed the macOS certificate lookup diagnostic during headless runs. No script errors or failed assertions remained.

The window test used a fixed party. The form tests cover representative legal loadouts, not every combination of traits, gear, enemies and cores. This pass did not exercise random recruitment, full shop transactions, or a new continuous campaign with traits. The choice rules and open-field adaptations are Bellwood decisions. The [backup](../backups/before-traits.tar.gz) was extracted and compared with the project before edits. Its SHA-256 is `f4f93e2c415bb5e61fa459b83b2a91ee7b95975cd7fd566d7d8efb079245d7d8`.

## Earlier regional enemies and bosses

[Enemy guide](../ENEMIES.md) · [Pre-update archive](../backups/before-enemies.tar.gz) · [Scout](../verification/watch_catalog.png) · [Schedule](../verification/arrival_log.png) · [Eclipse Owl](../verification/owl_strike.png) · [Result](../verification/owl_win.png)

**17 of 17 targeted headless suites passed** on Godot 4.8 for macOS. The [window test](enemies_window.gd) passed separately. All runs used a project copy and a separate QA profile. The tested scripts, scene, project file, art and fixtures matched the final project. The earlier sections below are historical.

| Check | Result |
| --- | --- |
| [Regional encounters](encounters_test.gd) | Matched 77 names, roles, boss flags, skill names, base HP, armor, movement and art cells to the [independent Preview CSV](fixtures/preview_enemies.csv). Confirmed a solo opening win in each of six regions and fixed-party wins in 72 of 72 encounters. Checked schedule order and eligibility, 18 bosses and 18 elite arrivals, including their bonuses. Piplets appear through a Podmother defeat. |
| [Enemy effects](enemy_effects_test.gd) | Passed 77 enemy checks plus boundary cases. Coverage includes movement and health thresholds, targeting, armor, heals, shared shields, summons, disabling attacks, resistance changes and cancellation of a pending strike on boss death. |
| Region selection and recovery | Rejected invalid selections and combat changes. Verified undo, an older plan without a region, a bad saved region and a mid-battle save and replay with matching tick, kills and allied HP. |
| [Solo](solo_test.gd) and 14 previous regression suites | Passed solo, mixed, form effects, imprints, arena skills, arena, combat, core effects, Fate, formation, item effects, mastery, promotion, road and wave. The older road test checks legacy code. The active arena uses free placement. |
| Actual Godot window | Scripted viewport clicks opened all 77 profiles, paged the arrival log, switched regions, undid a change and inspected a live boss. Time remained frozen while browsing. All 18 boss waves reached a winning report. Zero unexpected pauses, focus pauses or failures. The last fight ended at 18.4 seconds with seven survivors. |

The encounter fixtures use five to seven ordinary allies, rank 1 on waves 1–3, rank 2 on 4–8 and rank 3 on 9–12. The six solo openings are separate tests. Each boss window fight begins with a prepared party. These results establish that the encounters can be won. They do not cover six continuous campaigns from a new save, every team combination or human difficulty. Recruitment and shop transaction tests were outside this pass.

The first effect run exposed test assumptions about refreshing reach each tick and applying armor before a shared shield. The corrected cases passed on rerun. The installed GDScript parser and linter passed on the changed arena scripts and tests. Headless runs printed a macOS system certificate lookup diagnostic in the sandbox. No script errors or failed assertions remained. The final window log had no warnings or errors.

The backup was extracted and compared against the project before editing. Its SHA-256 is `fac2000604382181e07bd5546d2c59e03643bf46622554bf776980e2bec7d0a7`. The Preview catalog, enemy atlas and CSV matched their game copies byte for byte. Checksums of all 170 Preview files stayed unchanged. The normal player profile's file list, sizes and modification times were unchanged.

## Earlier single-unit start

[Unit paths and imprints](../ROSTER.md) · [Pre-roster project backup](../backups/before-roster.tar.gz) · [Final battle](../verification/mixed_battle.png) · [Final result](../verification/mixed_final.png)

Every new run starts with one rank 1 Ward and an empty reserve. The former center position lost to the sixth Pipguard in wave 1. From the lower flank at (488, 254), the Ward defeated all six and finished with 23 HP in both headless and windowed Godot 4.8. Stats and wave definitions are unchanged. Moving the Ward can change the outcome.

The [solo check](solo_test.gd) exercised first launch, moving and undoing the move, last-unit protection, wave 1 combat, advancing, saving and restoring. It also checked the Home reset and the reset after simulated defeat and final victory reports. A two-unit checkpoint restored both allies. The first window attempt paused during the fight. A repeat confirmed a focus loss. The passing window run checked that combat stayed frozen, then resumed through the controller. The game still pauses on focus loss.

All **15 targeted headless suites** passed, including the solo check and the 14 suites listed in the roster section. Existing encounters requiring two allies use an [explicit test formation](formation_fixture.gd). The longer campaign checks use predefined parties. The solo check covers the first wave. Recruitment and shop transaction suites were outside this pass. The installed parser and linter passed on all changed scripts.

The test files used a temporary home and a separate QA profile. The [pre-change project archive](../backups/before-solo.tar.gz) was extracted and compared before editing. It excludes player saves.

## Earlier roster update

**14 of 14 targeted headless suites passed** on the final runtime files with Godot 4.8 on macOS. The fixed-party window test also passed. The earlier suite counts below describe an older build.

| Test | Result |
| --- | --- |
| [Mixed party](mixed_test.gd) | Checked all 215 profiles against [Preview](fixtures/preview_roster.csv), including grade, class, atlas cell, stats, rank, skill text, timing, donation and capacity. Both mastery routes passed in all 43 families. Verified undo, explicit multi-slot replacement, old single-imprint migration, invalid records, overlapping statuses, and all 12 waves. Replayed saves on waves 1, 4, 8 and 12. |
| [Form effects](form_effects_test.gd) | 215 controlled encounters with [separate numeric expectations](fixtures/skill_expectations.csv), 120 timed casts with before/after cooldown checks and 215 wave 10 simulations. A simulation must finish before timeout. Some parties lose. |
| [Imprints](imprints_test.gd) | 155 of 155 [imprint levels](fixtures/preview_imprints.csv) exercised in combat, including donation, level cap, group eligibility, boss immunities and chapter progress. |
| [Open field](arena_test.gd) and [arena skills](arena_skills_test.gd) | Free placement, promotion, absorption, support, targeting, defeat, pause, time limits and the original 12-wave campaign passed. |
| [Item effects](item_effects_test.gd), [core effects](core_effects_test.gd), [Fate](fate_test.gd) | 131 equipment levels, 96 paired core combat cases and 30 objective cases passed. The Moonstone reward includes a Moth in reserve. |
| [Combat](combat_test.gd), [formation](formation_test.gd), [mastery](mastery_test.gd), [promotion](promotion_test.gd), [road](road_test.gd), [waves](wave_test.gd) | All six earlier regression suites exited successfully. |

The [window check](mixed_window.gd) started a fixed rank 3 party of Splinter, Nightfall, Daystar, Overture and Rosette in the production scene. It ran physics, exercised pause, resume, double speed and group ringing through keyboard events, and advanced the reports through all 12 waves. Wave 12 ended with 16 defeated, five survivors and zero test failures. The team was deliberately strong. This verifies combat and the report flow. It does not measure campaign balance or progression from the starting units.

An earlier window check browsed 215 profiles and exercised [promotion](../verification/family_promotion.png), [multiple imprints](../verification/multi_imprint.png), [replacement](../verification/replace.png), undo and resumed combat. These three screenshots predate minor text and combat corrections. The final window pass focused on combat. The final 14-suite count excludes recruitment and shop transaction tests. Equipment effects were retested. The tests do not exhaust every possible unit, core, gear and imprint combination.

Five additional cases initially failed. The fixes let Inferno, Curse and Ebon Ash trigger on a lethal first strike, limit Splinter's secondary damage to armored targets, and let Veil reveal hidden foes along its piercing line. All five passed on rerun. The installed parser and linter passed on the targeted roster, combat and test scripts. Headless macOS printed a system-certificate lookup diagnostic in the sandbox. No script errors or failed assertions remained in these final logs.

Tests used a project copy, temporary home and separate Bellwood-QA profile. The window harness checks for that profile before it loads the main scene. The normal save directory gained two checkpoint files during the work. They were left in place. The test profile has its own checkpoints. The pre-roster archive was extracted and compared with the original project before editing. Its SHA-256 is `07b55d8103a529ed93e318e4cd2be9d74bcb7343df7b198a1e0c6333de9114ca`. The archive contains project files only.

## Historical core and chapter build

Everything below records pre-roster results, screenshots and procedures.

[Player guide](../README.md) · [Pricing, restocks and all 131 levels](../EQUIPMENT.md) · [Cores and objectives](../CORES.md) · [Verified pre-core archive](../backups/before-cores.tar.gz)

### Earlier results

The run below used the installed Godot 4.8 stable compatibility renderer on macOS. All results below are from the final core and objective build. Two new panel strings needed explicit types during development. The first effect test overlooked the Bell aura on Wick Keeper, and an Opal test tried to ring an empty group. Those expectations were corrected before the full rerun. The final arena scripts and tests were compared with the isolated project copy. No software was installed.

**15 of 15 headless suites passed.** Each process returned zero. Both windowed tests also printed zero failures. The installed GDScript parser and linter passed with no unresolved lint. Headless Godot printed a macOS system-certificate lookup diagnostic in the sandbox. No script errors or assertion failures remained in the final logs.

| Suite | Final check |
| --- | --- |
| [cores_test.gd](cores_test.gd) | 48 source profiles, rarity, coordinates, eligibility for selection, wave resolution, locks, swap, credits, nudging, undo, old save defaults and replay passed. |
| [core_effects_test.gd](core_effects_test.gd) | 96 cases across 48 cores, one trigger and one control per core. Damage, speed, range, status, timing, repeat and stacking checks passed. |
| [fate_test.gd](fate_test.gd) | 15 objectives with 30 qualifying and unmet cases. Deadlines, bonus effects, carryover, free claims, capacity blocks and persistence passed. |
| [upgrades_test.gd](upgrades_test.gd) | 131 of 131 Preview records, mark prices and charges, level caps, ownership, undo, random stock, refresh timing, persistence and fallback recovery passed. |
| [item_effects_test.gd](item_effects_test.gd) | 131 of 131 item-level pairs passed independent effect checks. A separate wave 10 simulation for each pair reached an outcome before timeout. |
| [shop_test.gd](shop_test.gd) | All 63 item transactions passed. Includes class and capacity restrictions, sale, transfer, absorption, promotion, retirement and consumption. |
| [arena_skills_test.gd](arena_skills_test.gd) | Targeting, support range, imprints, stacking, replacement and timeout passed. |
| [arena_test.gd](arena_test.gd) | Placement, promotion, battle state, defeat, rewards and all 12 waves passed. |
| [reel_test.gd](reel_test.gd) | Eight lines, simultaneous summons, misses, costs, overflow, undo and last-supply recovery passed. |
| [combat_test.gd](combat_test.gd) | Earlier automatic combat regressions passed. |
| [formation_test.gd](formation_test.gd) | Earlier formation regressions passed. |
| [mastery_test.gd](mastery_test.gd) | Mastery regressions passed. |
| [promotion_test.gd](promotion_test.gd) | Branching promotion regressions passed. |
| [road_test.gd](road_test.gd) | Retained road-screen regression suite exited zero. The playable main scene uses the arena. |
| [wave_test.gd](wave_test.gd) | Wave-book schedule regressions passed. |

### Earlier Preview and effect coverage

[Core data](fixtures/preview_cores.csv), [objective data](fixtures/preview_fate.csv) and the two corresponding art atlases matched Preview byte for byte. The core test reads the CSV independently of the live catalog. It checks name, family, rarity, stat, condition, source effect, target and artwork coordinates. The combat test uses independent numerical expectations and controlled fights, including armor, target and position changes, timers immediately before and after activation, and limits on repeated bonuses. A separate no-core campaign cleared all 12 waves, with three survivors and 26.8 seconds in the final wave.

The [production catalog](../ui/item_catalog.gd) was byte-identical to BellwoodPreview/ui/item_catalog.gd. The [independent test fixture](fixtures/preview_items.csv) was byte-identical to BellwoodPreview/source-art/items.csv. The full Preview file checksum listing matched before and after testing.

[The CSV reader](preview_data.gd) supplies expected names, rarity, training flags, prices, level counts, values and effect text independently of the production level reader. Tests check each purchase and available upgrade at the exact price and one mark short, maximum-level rejection, undo, deployed values, resale and repurchase. The level table consists of 72 Common, 40 Uncommon, 10 Rare and 9 Legendary records.

Controlled encounters check damage, armor, speed, range, cooldowns, healing, shields, targeting, duration, status, charge and reaction effects. Examples include the second target of Brass Compass, properly extended roots from Magnet Clogs, actual burn ticks, surplus healing stored by Orchard Cup and level-1 temporary copies from Forager Pack. The [open-field adaptations](../EQUIPMENT.md#open-field-adaptations) are tested against Bellwood rules. A resolved encounter may be a win or a loss.

The stock test runs 50 paired seeds. It checks five distinct offers, matching deterministic streams, no immediate carry-over and all 63 IDs seen by the thirteenth shelf without purchases. It checks off-shelf buying, ownership across rotation, automatic refresh after two clears, manual refresh cost, undo, battle lock and independence from the recruitment stream.

The persistence check reloads the plan and undo history, restores a partly used level-2 Leaf Guard during battle, reopens a completed report, prevents duplicate payouts, and verifies recovery from a deliberately damaged test checkpoint. Only test files in the disposable profile were used for corruption checks.

### Earlier Godot window

Both tests send pointer events through the viewport of the production main scene. Both reached their completion assertions with **Window test failures = 0**.

- [Shop and upgrades](shop_window.gd) used market seed 771 and normal starting funds. It bought and equipped Leaf Guard, transferred it, tested removal, resale and undo, then verified use in combat and restocking. It bought Bark Glove on wave 2, showed [insufficient marks](../verification/short.png), earned marks and checked the free refresh on wave 3. It [upgraded to level 2](../verification/upgraded.png), [paid to refresh](../verification/restock.png), [reloaded the main scene](../verification/resumed.png), compared the saved plan, verified the deployed 10% stat and [cleared wave 3](../verification/after_level.png).
- The second shop scenario used a test-only budget of 900 marks, six classes and market seed 207. Across 13 five-card shelves it bought, equipped, raised to the available cap and sold every one of the 63 items. [Level 2 Brass Compass](../verification/gear10.png) · [Level 3 Chime Scroll](../verification/gear52.png)
- [Arena campaign](arena_window.gd) started on a fresh checkpoint, exercised a miss, a [paying nudge](../verification/nudged.png), undo, simultaneous matches, reserve placement, free dragging, cross-class absorption, promotion, pause, focus loss, defeat and restart. The full campaign used reel seed 21744 and market seed 1078 with normal supplies and marks. It earned Flint, chose First Light, bought Stone File and Field Notes, upgraded Field Notes, and used a [free follow-up pull](../verification/discount.png). It rejected a same-family second core, equipped [Crown Toll](../verification/crown.png), rang west and [swapped](../verification/swapped.png) First Light for Long Bridge. Field Notes still had its 14% value in the final battle.
- All 12 waves and three bosses cleared. [The final report](../verification/complete.png) recorded 16 foes down, six of seven allies standing, 22.1 simulated seconds and both cores triggered. Restart cleared equipment, marks and sockets. Another new run selected Moss Eye, used the bell before any socket unlock, [reloaded mid-ring](../verification/restored_ring.png), continued from pause and [claimed](../verification/gift.png) and undid a free item.

### Earlier reproduction and limits

1. Use a disposable copy with a separate Godot user directory. The window scripts require a user directory containing `Bellwood-QA-`. Set the copy's `application/config/use_custom_user_dir` to true and give `application/config/custom_user_dir_name` a unique name with that prefix. Import textures in the copy.
2. Run the installed Godot executable from that copy with `--headless --path . --script res://tests/<filename>` for each file ending in `_test.gd`. Keep the source CSV fixtures unchanged.
3. Run `--path . --rendering-method gl_compatibility --resolution 1280x720 --fixed-fps 60 --disable-vsync --script res://tests/shop_window.gd`. Repeat for `res://tests/arena_window.gd`. Keep the window focused until the completion message. Open captures afterwards.

The tests used an isolated project and a temporary home. The normal profile's file names, modification times and sizes matched the preflight snapshot. The older checkpoint test used a v1 record with the new fields omitted. No personal save was used. The backup was extracted and compared recursively with the original before editing. Its SHA-256 is `185f7db764dd30714e7931394658c576bb3e53f350ab80c4c4a827045f585da2`. Tests cover scene reload and file reconstruction, including combat replay. A forced process crash, a power interruption during a write, future save-format migrations, export builds, physical touch, every loadout combination and long-term economy balance were not tested. The scripted window runs use synthetic viewport input. Individual core and Fate Stone effects were checked in controlled headless cases. Only the selections detailed above were exercised in a full window. The extra-funded shop scenario checks access and controls. A normal 12-wave run has a limited budget.
