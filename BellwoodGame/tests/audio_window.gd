extends "res://tests/arena_window.gd"
## Run at normal speed in a private profile. Capture only the game's master bus.
const Market := preload("res://arena/market.gd")
const FIXTURE := preload("res://tests/encounters_test.gd").CompanyForWave
var meter := AudioEffectCapture.new()
var heard := []
var samples := PackedVector2Array()


func _key(code: Key) -> void:
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = code
		key.pressed = down
		root.push_input(key, true)
	await RenderingServer.frame_post_draw


func _measure(tag: String, duration: float, silent := false, settle := 0.35) -> void:
	# Drain buffered frames from the previous button click before isolating a channel.
	if settle > 0:
		await create_timer(settle).timeout
	meter.clear_buffer()
	await create_timer(duration).timeout
	var frames := meter.get_buffer(meter.get_frames_available())
	var peak := 0.0
	for x in frames:
		peak = maxf(peak, maxf(absf(x.x), absf(x.y)))
	print(tag, " / ", frames.size(), " frames / peak ", peak, " / focused ", screen.sound.focused)
	expect(frames.size() > 1000, "Audio clock " + tag)
	expect(peak < 0.0001 if silent else peak > 0.0002 and peak < 1.0, "Signal " + tag)


func _settle(path: String) -> void:
	for i in 60:
		await RenderingServer.frame_post_draw
		if current_scene != null and current_scene.scene_file_path == path:
			break
	screen = current_scene
	expect(screen != null and screen.scene_file_path == path, "Load " + path)
	await RenderingServer.frame_post_draw
	root.focus_entered.emit()
	screen.sound.played.connect(func(key): heard.append(key))


# Isolate foreground mix measurements from desktop focus changes. The game still
# receives each exit. Only the QA window simulates a subsequent focus entry.
func _return_mix() -> void:
	if not is_instance_valid(screen) or screen != current_scene or screen.sound.focused:
		return
	var mix = screen.sound
	# The inactive soundtrack may never have started and has no playback to pause.
	for player in [mix.bed, mix.music[0], mix.music[1]]:
		expect(not player.playing or player.stream_paused, "No active loop after focus loss")
	print("Audio focus loss / simulating focus entry")
	root.focus_entered.emit()
	expect(mix.focused, "Audio focus restored")


func run() -> void:
	root.title = "Bellwood / local audio verification"
	root.focus_exited.connect(func(): print("Audio focus exit / ", Engine.get_process_frames()))
	root.focus_entered.connect(func(): print("Audio focus entry / ", Engine.get_process_frames()))
	meter.buffer_length = 40
	AudioServer.add_bus_effect(0, meter)
	change_scene_to_file("res://main.tscn")
	await _settle("res://main.tscn")
	root.focus_exited.connect(_return_mix, CONNECT_DEFERRED)
	var mix = screen.sound
	var plan: Dictionary = screen.team.snapshot()
	await _key(KEY_A)
	expect(screen.modal == "audio", "Keyboard access")
	await tap("defaults")
	await capture("audio_menu")
	await tap("less1")
	await _key(KEY_LEFT)
	expect(mix.levels[1] == 40, "Mouse and keyboard volume")
	await tap("mute")
	await capture("audio_muted")
	expect(mix.muted and not screen.targets.has("listen"), "Mute blocks preview")
	await _measure("Muted", 0.32, true)
	await tap("mute")
	await tap("defaults")
	mix.set_level(1, 0)
	mix.set_level(3, 0)
	await _measure("Music and ambience off", 0.26, true)
	await tap("listen")
	await _measure("Effects only", 0.35)
	mix.set_level(2, 0)
	mix.set_level(3, 80)
	await _measure("Regional bed", 0.45)
	mix.set_level(1, 70)
	mix.set_level(3, 0)
	await _measure("Music only", 0.55)
	var loop = mix.music[0]
	loop.seek(loop.stream.get_length() - 0.2)
	var playback = loop.get_stream_playback()
	await _measure("Music loop", 0.35)
	print("Wrap / position ", loop.get_playback_position(), " / count ", playback.get_loop_count())
	expect(loop.playing and loop.get_playback_position() < 2.0 and
		playback.get_loop_count() > 0 and loop.get_stream_playback() == playback,
		"Music wraps in place")
	await tap("defaults")
	for index in 4:
		mix.set_level(index, 100)
	for cue in ["ward", "block", "cast", "spark", "warning", "blast", "pike", "heal"]:
		mix.cue(cue)
	await _measure("Maximum levels", 0.75, false, 0.0)
	await tap("defaults")
	mix.set_level(1, 70)
	mix.set_level(2, 0)
	mix.set_level(3, 0)
	await _key(KEY_ESCAPE)
	expect(screen.modal == "" and plan == screen.team.snapshot(), "Plan protected")
	await tap("home")
	await tap("audio")
	await tap("back")
	expect(screen.modal == "home", "Return to Home")
	await tap("long_watch")
	await _settle("res://long_watch.tscn")
	expect(screen.sound.levels == [80,70,0,0], "Preferences loaded in Long Watch")
	await tap("home")
	await tap("audio")
	await tap("defaults")
	await tap("back")
	await tap("leave")
	await _settle("res://main.tscn")
	expect(screen.sound.levels == screen.Sound.DEFAULTS, "Defaults shared with Classic")
	if failures == 0:
		await _field()
	AudioServer.remove_bus_effect(0, AudioServer.get_bus_effect_count(0) - 1)
	print("Audio window / ", heard.size(), " cues / failures = ", failures)
	quit(1 if failures else 0)


func _field() -> void:
	heard.clear()
	screen.team = Duo.ward_and_bow(1261)
	screen.team.market = Market.new(771)
	screen.queue_redraw()
	await RenderingServer.frame_post_draw
	meter.clear_buffer()
	await spin()
	expect(heard.count("pull") == 1 and heard.count("miss") == 1, "One miss")
	await tap("nudge0")
	expect(heard.has("nudge") and heard.has("match"), "Nudge match")
	await tap("undo")
	await spin()
	expect(heard.count("pull") == 2 and heard.count("match") == 2, "One cue per pull")
	var pos := Vector2(358, 183)
	await drag(Vector2(90, 323), pos)
	await drag(pos, Vector2(295, 228))
	await tap("pick0")
	await tap("accept")
	expect(heard.has("place") and heard.has("absorb"), "Placement and absorption")
	await tap("shop")
	await tap("stock2")
	await tap("trade_buy")
	await tap("trade_equip")
	expect(heard.has("buy") and heard.has("equip"), "Shop feedback")
	await tap("field")
	screen.team = FIXTURE.make(12)
	screen.team.choose_region(5)
	screen._clear()
	screen._show("")
	await RenderingServer.frame_post_draw
	await tap("main")
	await tap("ring%d" % screen.team.battle.allies[0].group)
	await tap("speed")
	await create_timer(0.85).timeout
	await _key(KEY_A)
	var tick: int = screen.team.battle.tick
	await create_timer(0.3).timeout
	expect(screen.team.battle.tick == tick, "Audio panel freezes battle")
	await _key(KEY_ESCAPE)
	await wait_report()
	await create_timer(0.5).timeout
	for event in ["boss", "bell", "warning", "blast", "victory"]:
		expect(heard.has(event), "Battle cue " + event)
	expect(heard.count("victory") == 1, "One victory")
	await tap("back")
	await tap("main")
	expect(heard.count("victory") == 1, "No report replay")
	samples = meter.get_buffer(meter.get_frames_available())
	_write_mix()
	root.focus_exited.disconnect(_return_mix)
	root.focus_exited.emit()
	await _measure("Focus loss", 0.3, true)
	root.focus_entered.emit()
	await _measure("Focus return", 0.4)


func _write_mix() -> void:
	var clip := AudioStreamWAV.new()
	clip.stereo = true
	clip.mix_rate = roundi(AudioServer.get_mix_rate())
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	var data := PackedByteArray()
	data.resize(samples.size() * 4)
	var peak := 0.0
	for i in samples.size():
		var frame := samples[i]
		peak = maxf(peak, maxf(absf(frame.x), absf(frame.y)))
		data.encode_s16(i * 4, roundi(frame.x * 32767.0))
		data.encode_s16(i * 4 + 2, roundi(frame.y * 32767.0))
	clip.data = data
	print("Live mix / ", samples.size(), " frames / peak ", peak)
	expect(peak > 0.02 and peak < 1.0, "Live mix signal and headroom")
	expect(clip.save_to_wav("user://arena-mix.wav") == OK, "Write mix")
