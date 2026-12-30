extends "res://arena/long_panels.gd"
## Independent campaign checkpoint and the shared Watch Lodge.
var scout_from_map := false


func _ready() -> void:
	checkpoint = SaveSlot.new()
	_load_company()
	run = team as Campaign


func _select_pupil(id: int) -> void:
	pupil = id
	lesson_seal = maxi(0, run.get_unit(id).seal)
	_show("train")


func _cancel() -> void:
	if scout_from_map and modal == "intel":
		scout_from_map = false
		_show("route")
		focus_key = "scout_row%d" % scout_region
	elif training and modal == "traits":
		training = false
		_show("train")
	else:
		super()


func _accept() -> void:
	match modal:
		"traits":
			if not training:
				super()
				return
			if not run.train(pupil, choice, badge_id, badge_index):
				return
			sound.cue("promote")
			training = false
			_show("train")
		"report":
			if run.has_wave(run.wave + 1):
				_celebrate_win()
			if not run.retry() and not run.advance():
				_show("home")
				return
			_clear()
			_show("")
		"reset":
			run = checkpoint.new_run(lodge, team.difficulty) as Campaign
			team = run
			_clear()
			_show("")
			_save(true)
		"home", "rank", "train", "route":
			return
		_:
			super()


func _activate(key: String) -> void:
	if modal == "route" and key.begins_with("scout_row"):
		_show("intel")
		scout_from_map = true
		_scout_input("region" + key.trim_prefix("scout_row"))
	elif scout_from_map and modal == "intel" and key == "back":
		_cancel()
	elif key in ["route", "route_side"]:
		_show("route")
	elif key in ["train", "rank"] and not run.battle:
		_select_pupil(selected if selected > 0 else run.units[0].id)
	elif key == "rank":
		_show("stats")
	elif key == "intel_side":
		_show("intel")
	elif modal == "train" and key.begins_with("pupil"):
		_select_pupil(key.trim_prefix("pupil").to_int())
	elif modal == "train" and key.begins_with("lesson"):
		choice = key.trim_prefix("lesson").to_int()
		training = true
		_browse_traits(pupil, run.get_unit(pupil).rank, true)
		_show("traits")
	elif modal == "train" and key.begins_with("practice"):
		lesson_seal = key.trim_prefix("practice").to_int()
	elif modal == "train" and key == "teach":
		if run.study(pupil, lesson_seal):
			sound.cue("learn")
		focus_key = ""
		targets.clear()
	elif key == "regroup" and run.retry(true):
		_clear()
		_show("")
	elif key == "reset":
		_show("reset")
	elif key == "leave":
		_save(true)
		if not save_error:
			get_tree().change_scene_to_file("res://main.tscn")
	else:
		super(key)
	queue_redraw()


func _shortcut(key: Key, shift: bool) -> void:
	if key == KEY_M:
		_show("route")
	elif key == KEY_G:
		_activate("rank")
	elif key in [KEY_I, KEY_K, KEY_F, KEY_B, KEY_1, KEY_2, KEY_3, KEY_C, KEY_U, KEY_Z, KEY_P, KEY_X,
			KEY_R, KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
		super(key, shift)
