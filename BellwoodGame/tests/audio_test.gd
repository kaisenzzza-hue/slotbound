extends SceneTree
## Audio is driven by live steps and successful actions only. Never open a real profile.
const Sound := preload("res://arena/sound.gd")
const Team := preload("res://arena/company.gd")
const M := preload("res://arena/motion.gd")
var failures := 0
var heard := []


func check(ok: bool, why: String) -> void:
	if not ok:
		failures += 1
		push_error(why)


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-"):
		quit(2)
		return
	_run.call_deferred()


func _run() -> void:
	var path := "user://test-audio-%d.cfg" % Time.get_ticks_usec()
	var mix := Sound.new()
	mix.settings = path
	root.add_child(mix)
	mix.played.connect(func(key): heard.append(key))
	_assets(mix)
	_mix(mix)
	_combat(mix)
	var playback: WeakRef = weakref(mix.music[1].get_stream_playback())
	_actions()
	_preferences(mix, path)
	mix.queue_free()
	await process_frame
	await process_frame
	# The headless dummy driver processes queued stops on its own thread.
	# Fixed-FPS tests can advance a scene timer faster than the audio driver.
	var deadline := Time.get_ticks_msec() + 550
	while Time.get_ticks_msec() < deadline:
		OS.delay_msec(5)
		await process_frame
	check(playback.get_ref() == null, "Disposed scene released the combat music")
	print("Audio / music, regions, %d cues, combat, limits, mute, config / failures = " %
		Sound.CUES.size(), failures)
	quit(1 if failures else 0)


func _assets(mix: Sound) -> void:
	for bed in Sound.BEDS:
		check(bed.loop and absf(bed.get_length() - 8.0) < 0.1, "Ambient loop")
	for i in Sound.TRACKS.size():
		var stream: AudioStreamOggVorbis = Sound.TRACKS[i]
		check(stream.loop and absf(stream.get_length() - [48, 40][i]) < 0.1, "Music loop")
	for key in Sound.CUES:
		var src: AudioStreamWAV = Sound.CUES[key][0]
		check(src.get_length() > 0.04 and src.loop_mode == 0, key)
		check(mix.cue(key) and heard.back() == key, "Cue " + key)
		mix.stop_effects()
	check(not mix.cue("missing"), "Unknown cue")


func _mix(mix: Sound) -> void:
	var party := Team.new(921)
	var state := party.snapshot()
	mix.update_mix(1.0, party, "")
	check(mix.music[0].playing and mix.music[0].volume_linear > 0.0, "Planning music")
	for i in 6:
		party.choose_region(i)
		mix.update_mix(1.0, party, "")
		check(mix.bed.stream == Sound.BEDS[i] and mix.bed.playing, "Ambience " + str(i))
		if i: party.undo()
	check(state == party.snapshot(), "No state changes")
	for i in Sound.LIMIT:
		mix.cue("hit")
	check(not mix.cue("hit"), "Voice limit")
	check(mix.cue("warning") and not mix.cue("hit"), "Warning wins a voice")
	mix.focus(false)
	check(not mix.cue("match") and mix.music[0].stream_paused, "Focus loss")
	mix.focus(true)
	check(not mix.music[0].stream_paused, "Restore audio")
	mix.stop_effects()


func _combat(mix: Sound) -> void:
	var team := Team.new(317)
	team.start()
	var fight := team.battle
	mix.update_mix(1.0, team, "")
	var playing := mix.music[1].volume_linear
	check(playing > 0.0 and mix.music[0].stream_paused, "Combat crossfade")
	mix.update_mix(1.0, team, "intel")
	check(mix.music[1].volume_linear < playing, "Duck for menus")
	var expected := ["bow", "pike", "ward", "spark", "tide", "chime", "moth"]
	for role in 7:
		check(Sound.strike({"type":M.HIT, "ally":true, "role":role}) == expected[role],
			"Class " + str(role))
	for pair in [[M.CAST,"cast"], [M.BLOCK,"block"], [M.HEAL,"heal"],
			[M.BURN,"burn"], [M.ECHO,"echo"]]:
		check(Sound.strike({"type":pair[0], "ally":true, "role":0}) == pair[1], pair[1])
	heard.clear()
	fight.advance(0.5)
	mix.after_step(fight, fight.tick)
	check(heard.is_empty(), "No catch-up on restore")
	for i in 300:
		var previous := fight.tick
		fight.advance(0.1)
		mix.after_step(fight, previous)
		mix.stop_effects()
		if fight.outcome != fight.PLAYING:
			break
	check(heard.has("ward") and heard.count("victory") == 1, "Live fight and victory")
	mix.after_step(fight, fight.tick)
	check(heard.count("victory") == 1, "No repeat on reports")
	team = Team.new(781)
	team.wave = 12
	team.start()
	team.battle.advance(91.0)
	mix.after_step(team.battle, 0)
	check(heard.back() == "defeat", "Defeat")


func _actions() -> void:
	var field := load("res://main.tscn").instantiate() as Control
	Engine.set_meta("test_checkpoint", "user://sound-test-%d.bin" % Time.get_ticks_usec())
	root.add_child(field)
	field.team = Team.new(921)
	field.sound.focus(true)
	field.sound.played.connect(func(key): heard.append(key))
	heard.clear()
	field.team.market.offers[0] = 0
	field.team.marks = 0
	field._show("shop")
	field.item = 0
	field._shop_action("trade_buy")
	check(not heard.has("buy"), "Silent failed trade")
	field.team.marks = 100
	field._shop_action("trade_buy")
	field._shop_action("trade_upgrade")
	check(heard.count("buy") == 1 and heard.count("upgrade") == 1, "Buy and upgrade")
	field._shop_action("trade_sell")
	check(not heard.has("sell"), "No cue on first confirmation")
	field._shop_action("trade_sell")
	check(heard.count("sell") == 1, "Confirmed sale")
	field.sound.stop_effects()
	field.team.wave = 3
	field._show("cores")
	field._accept()
	check(heard.count("socket") == 1, "Core chosen")
	field.team._deploy(2, Vector2(325, 190))
	field.donor = 2
	field.recipient = 1
	field.choice = 1
	field._show("combine")
	field._accept()
	check(not heard.has("promote"), "No cue until trait confirmed")
	field._accept()
	check(heard.count("promote") == 1 and field.team.units.size() == 1, "Promotion")
	field.queue_free()


func _preferences(mix: Sound, path: String) -> void:
	mix.set_level(1, 199)
	mix.set_level(2, -22)
	check(mix.levels[1] == 100 and mix.levels[2] == 0 and not mix.cue("bell"), "Clamp")
	mix.set_level(2, 40)
	mix.toggle_mute()
	check(not mix.cue("bell") and not mix.unsaved, "Global mute")
	var other := Sound.new()
	other.settings = path
	root.add_child(other)
	check(other.muted and other.levels == mix.levels, "Round trip")
	other.reset()
	check(not other.muted and other.levels == Sound.DEFAULTS, "Restore defaults")
	other.settings = "user://missing-audio-dir/test.cfg"
	other.set_level(1, 30)
	check(other.unsaved and other.levels[1] == 30, "Failed write")
	other.queue_free()
	var bad := ConfigFile.new()
	bad.set_value("audio", "music", "invalid")
	bad.set_value("audio", "muted", "yes")
	bad.set_value("audio", "ambient", -3)
	bad.set_value("audio", "effects", 900)
	check(bad.save(path) == OK, "Invalid sample written")
	var safe := Sound.new()
	safe.settings = path
	root.add_child(safe)
	check(safe.levels == [80, 60, 100, 0] and not safe.muted, "Bad value recovery")
	safe.queue_free()
