extends Node
## One scene-local mixer. Playback never touches global buses or the simulation.
signal played(key: String)
const Team := preload("res://arena/company.gd")
const Battle := preload("res://arena/battle.gd")
const M := preload("res://arena/motion.gd")
const TRACKS := [preload("res://audio/hearth.ogg"), preload("res://audio/foray.ogg")]
const BEDS := [
	preload("res://audio/watch.ogg"), preload("res://audio/grotto.ogg"),
	preload("res://audio/dunes.ogg"), preload("res://audio/fen.ogg"),
	preload("res://audio/kiln.ogg"), preload("res://audio/veil.ogg")
]
const LIMIT := 8
const DEFAULTS := [80, 60, 70, 50]
const KEYS := ["master", "music", "effects", "ambient"]
const CLASSES := ["bow", "pike", "ward", "spark", "tide", "chime", "moth"]
const TAP := preload("res://audio/tap.wav")
const WOOD := preload("res://audio/wood.wav")
const COIN := preload("res://audio/coin.wav")
const DRUM := preload("res://audio/drum.wav")
const METAL := preload("res://audio/metal.wav")
const BELL := preload("res://audio/bell.wav")
const MAGIC := preload("res://audio/magic.wav")
const WATER := preload("res://audio/water.wav")
const BLADE := preload("res://audio/blade.wav")
const ARROW := preload("res://audio/bow.wav")
const HIT := preload("res://audio/thud.wav")
# Source, pitch, linear level, priority. Low-priority sounds never steal a warning.
const CUES := {
	"tap": [TAP, 1.12, 0.29, 1],
	"pull": [preload("res://audio/ratchet.wav"), 1.0, 0.64, 2],
	"nudge": [WOOD, 1.35, 0.64, 2],
	"miss": [WOOD, 0.72, 0.66, 2],
	"match": [COIN, 1.18, 0.86, 2],
	"place": [HIT, 1.08, 0.54, 1],
	"move": [WOOD, 1.18, 0.35, 1],
	"absorb": [MAGIC, 0.81, 0.63, 2],
	"promote": [METAL, 1.41, 0.77, 2],
	"buy": [COIN, 1.0, 0.77, 2],
	"sell": [COIN, 0.75, 0.67, 2],
	"equip": [METAL, 1.62, 0.39, 2],
	"upgrade": [MAGIC, 1.46, 0.78, 2],
	"learn": [COIN, 1.52, 0.58, 2],
	"socket": [BELL, 1.68, 0.52, 2],
	"undo": [WOOD, 0.9, 0.45, 1],
	"start": [DRUM, 1.13, 0.65, 2],
	"boss": [DRUM, 0.76, 0.84, 2],
	"bell": [BELL, 1.0, 0.83, 4],
	"hit": [HIT, 0.94, 0.29, 0],
	"bow": [ARROW, 1.24, 0.38, 0],
	"pike": [preload("res://audio/pike.wav"), 1.03, 0.40, 0],
	"ward": [BLADE, 0.88, 0.40, 0],
	"spark": [BLADE, 1.51, 0.36, 0],
	"tide": [WATER, 1.33, 0.31, 0],
	"chime": [COIN, 0.95, 0.25, 0],
	"moth": [ARROW, 1.65, 0.32, 0],
	"cast": [MAGIC, 1.62, 0.39, 1],
	"heal": [COIN, 1.37, 0.44, 1],
	"block": [METAL, 1.28, 0.39, 1],
	"burn": [WATER, 1.82, 0.16, 0],
	"echo": [TAP, 0.89, 0.17, 0],
	"fall": [HIT, 0.62, 0.47, 1],
	"warning": [BELL, 0.65, 0.97, 4],
	"blast": [DRUM, 0.91, 0.82, 3],
	"victory": [METAL, 1.11, 0.89, 5],
	"defeat": [DRUM, 0.57, 0.85, 5],
}
var settings := "user://bellwood-audio-v1.cfg"
var levels := DEFAULTS.duplicate()
var muted := false
var unsaved := false
var focused := true
var music: Array[AudioStreamPlayer] = []
var bed: AudioStreamPlayer
var voices: Array[AudioStreamPlayer] = []
var gains := [0.0, 0.0]
var bed_gain := 0.0
var cooldown := {}
var accent := 0.0


func _ready() -> void:
	get_tree().root.tree_exiting.connect(_drain_on_shutdown, CONNECT_ONE_SHOT)
	var cfg := ConfigFile.new()
	if FileAccess.file_exists(settings) and cfg.load(settings) == OK:
		var flag = cfg.get_value("audio", "muted", false)
		muted = flag is bool and flag
		for i in KEYS.size():
			var value = cfg.get_value("audio", KEYS[i], DEFAULTS[i])
			if value is int:
				levels[i] = clampi(value, 0, 100)
	for stream in TRACKS:
		var player := _new_player()
		player.stream = stream
		music.append(player)
	bed = _new_player()
	for i in LIMIT:
		var player := _new_player()
		player.set_meta("level", 0.0)
		player.set_meta("priority", 0)
		voices.append(player)


func _new_player() -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.volume_db = -80
	add_child(player)
	return player


func set_level(index: int, value: int) -> void:
	levels[index] = clampi(value, 0, 100)
	_save()


func toggle_mute() -> void:
	muted = not muted
	_save()


func reset() -> void:
	muted = false
	levels = DEFAULTS.duplicate()
	_save()


func _save() -> void:
	_apply()
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "muted", muted)
	for i in KEYS.size():
		cfg.set_value("audio", KEYS[i], levels[i])
	unsaved = cfg.save(settings) != OK


func focus(active: bool) -> void:
	focused = active
	_apply()


func _volume(channel: int) -> float:
	if muted or not focused:
		return 0.0
	return levels[0] * levels[channel] * 0.0001


func stop_effects() -> void:
	for player in voices:
		player.stop()


func _loop(player: AudioStreamPlayer, level: float) -> void:
	if not player.stream or level <= 0.0:
		if not player.stream_paused:
			player.stream_paused = true
		return
	player.volume_linear = level
	if player.stream_paused:
		player.stream_paused = false
	if not player.playing:
		player.play()


func _apply() -> void:
	for i in music.size():
		_loop(music[i], gains[i] * _volume(1))
	_loop(bed, bed_gain * _volume(3))
	if _volume(2) == 0.0:
		stop_effects()
	else:
		for player in voices:
			if player.playing:
				player.volume_linear = player.get_meta("level") * _volume(2)


func update_mix(delta: float, team: Team, modal: String) -> void:
	accent = maxf(0.0, accent - delta)
	for key in cooldown.keys():
		cooldown[key] -= delta
		if cooldown[key] <= 0:
			cooldown.erase(key)
	var fight := team.battle
	var active := fight != null and fight.outcome == Battle.PLAYING
	var quiet := (active and fight.paused) or modal not in ["", "audio"]
	var level := 0.34 if quiet else 1.0
	if accent > 0:
		level = minf(level, 0.43)
	var next: AudioStream = BEDS[maxi(0, team.region)]
	if bed.stream != next:
		bed_gain = move_toward(bed_gain, 0.0, delta * 5.0)
		if bed_gain == 0.0:
			bed.stream = next
	if bed.stream == next:
		bed_gain = move_toward(bed_gain, (0.39 if active else 0.85) * level, delta * 2)
	for i in 2:
		gains[i] = move_toward(gains[i], level if i == int(active) else 0.0, delta * 2)
	_apply()


func _voice(priority: int) -> AudioStreamPlayer:
	var best: AudioStreamPlayer
	for player in voices:
		if not player.playing:
			return player
		var rank: int = player.get_meta("priority")
		if rank < priority:
			best = player
			priority = rank
	return best


func cue(key: String) -> bool:
	if not CUES.has(key) or _volume(2) <= 0:
		return false
	var spec: Array = CUES[key]
	var player := _voice(spec[3])
	if not player:
		return false
	player.stop()
	player.stream = spec[0]
	player.pitch_scale = spec[1]
	player.volume_linear = spec[2] * _volume(2)
	player.set_meta("level", spec[2])
	player.set_meta("priority", spec[3])
	player.play()
	if spec[3] >= 3:
		accent = 0.6
	played.emit(key)
	return true


static func strike(event: Dictionary) -> String:
	const SPECIAL := {M.CAST:"cast", M.BLOCK:"block", M.HEAL:"heal", M.BURN:"burn", M.ECHO:"echo"}
	if SPECIAL.has(event.type):
		return SPECIAL[event.type]
	if not event.ally:
		return "hit"
	return CLASSES[event.role]


func _limited(key: String, seconds: float) -> void:
	if not cooldown.has(key) and cue(key):
		cooldown[key] = seconds


func begin(boss: bool) -> void:
	cooldown.clear()
	cue("boss" if boss else "start")


func after_step(fight: Battle, previous: int) -> void:
	# Only read events generated by this advance. Checkpoint replay and redraw are silent.
	if fight.tick <= previous:
		return
	if fight.outcome != Battle.PLAYING:
		stop_effects()
		cue("victory" if fight.outcome == Battle.WIN else "defeat")
		return
	for enemy in fight.enemies:
		if enemy.warning_at > previous + 24 and enemy.warning_at <= fight.tick + 24:
			_limited("warning", 0.25)
	for blast in fight.motion.blasts:
		if blast.tick > previous:
			_limited("blast", 0.2)
	if fight.motion.fallen and fight.motion.fallen.back().tick > previous:
		_limited("fall", 0.26)
	for event in fight.motion.events:
		if event.tick <= previous:
			continue
		var key := strike(event)
		if key in ["cast", "block", "heal", "burn"]:
			_limited(key, 0.48)
		elif not cooldown.has("impact") and cue(key):
			cooldown.impact = 0.095


func _exit_tree() -> void:
	for player in get_children():
		player.stop()
		player.stream = null


func _drain_on_shutdown() -> void:
	# Only when the entire window is going away, never between scenes. Allow the
	# asynchronous mixer to release its pending playback references before cleanup.
	OS.delay_msec(90)
