extends "res://arena/collection_panel.gd"
## A read-only landing page until the player explicitly starts a campaign.
const Classic := preload("res://arena/run_file.gd")
const Long := preload("res://arena/long_file.gd")
const Endless := preload("res://arena/endless_file.gd")
const SCENES := ["res://main.tscn", "res://long_watch.tscn", "res://endless.tscn"]
const MODES := ["CLASSIC", "LONG WATCH", "ENDLESS"]
const Moonrise := preload("res://arena/moonrise.gd")

var build_id := "V" + str(ProjectSettings.get_setting("application/config/version", "")).to_upper()
var slots := [Classic.new(), Long.new(), Endless.new()]
var summaries := []
var campaign := 0
var level := 1
var note := ""
var busy := false


func _ready() -> void:
	_load_motion()
	lodge = Lodge.new()
	journal = Journal.new()
	sound = Sound.new()
	add_child(sound)
	sound.focus(get_window().has_focus())
	get_window().focus_entered.connect(sound.focus.bind(true))
	get_window().focus_exited.connect(_blur)
	for file in slots:
		summaries.append(file.preview())
	_page("")


func _blur() -> void:
	held = ""
	sound.focus(false)
	queue_redraw()


func _process(delta: float) -> void:
	sound.update_mix(delta, team, "audio")
	if not reduced and modal == "":
		var old := int(planning_time * Moonrise.FPS)
		planning_time = fmod(planning_time + delta, Moonrise.LOOP)
		if old != int(planning_time * Moonrise.FPS):
			queue_redraw()


func _draw() -> void:
	targets.clear()
	var tick := 0 if reduced else floori(planning_time * Moonrise.FPS)
	Moonrise.scene(self, tick)
	if modal.is_empty():
		Moonrise.title(self, tick)
		_menu(tick)
	else:
		box(0, 0, 640, 360, Color("#100e24bc"))
		match modal:
			"collection": _book_panel()
			"settings": _settings_panel()
			"audio": _audio_panel()
			"new", "continue": _campaigns()
			"confirm": _confirm_start()
		_focus_trim()


func _menu(tick: int) -> void:
	var resume := _can_continue()
	var keys := ["new", "tutorial", "collection", "settings", "quit"]
	if resume:
		keys.push_front("continue")
	var stride := 31 if resume else 35
	var top := 144 if resume else 151
	for i in keys.size():
		var key: String = keys[i]
		var rect := Rect2i(58, top + stride * i, 216, stride)
		_target(key, rect)
		Moonrise.option(self, key, rect, tick, key == focus_key, key == held)
	Moonrise.footer(self, build_id, note)


func _can_continue() -> bool:
	for i in slots.size():
		if _readable(i):
			return true
	return false


func _readable(index: int) -> bool:
	return not summaries[index].is_empty() and not summaries[index].get("blocked", false)


func _page(page: String) -> void:
	modal = page
	note = ""
	targets.clear()
	held = ""
	focus_key = "back"
	if page == "":
		focus_key = "continue" if _can_continue() else "new"
	elif page in ["new", "continue"]:
		if summaries[campaign].get("blocked", false) or (page == "continue" and not _readable(campaign)):
			for i in slots.size():
				if _readable(i) or (page == "new" and summaries[i].is_empty()):
					campaign = i
					break
		if not summaries[campaign].get("blocked", false):
			focus_key = "slot%d" % campaign
	queue_redraw()


func _campaigns() -> void:
	var fresh := modal == "new"
	panel(12, 19, 616, 323, PLUM, PAPER)
	label("NEW GAME" if fresh else "CONTINUE", 65, 38, LIGHT, 2)
	label("CHOOSE A CAMPAIGN", 208, 42, GOLD)
	_button("back", Rect2i(477, 32, 100, 27), "< BACK")
	for i in slots.size():
		_card(i, 26 + i * 198, fresh)
	if fresh:
		for i in 3:
			_button("level%d" % i, Rect2i(65 + 173 * i, 220, 164, 30), Battle.MODES[i],
				JADE if i == level else DARK, MINT if i == level else EDGE)
		var strength: String = ["80%", "100%", "105% TO 120% BY WAVE 4"][level]
		center("ENEMY HP AND HIT DAMAGE  /  " + strength + "  /  SAME REWARDS", 320, 260, LIGHT)
	else:
		center("EACH CAMPAIGN KEEPS ITS OWN CHECKPOINT", 320, 229, MINT)
		center("ACTIVE BATTLES RESUME PAUSED.", 320, 252, LIGHT)
	var available: bool = not summaries[campaign].get("blocked", false)
	var text := "START " if fresh else "CONTINUE "
	if fresh and _readable(campaign):
		text = "REPLACE "
	if not note.is_empty():
		center(note, 320, 275, CORAL)
	_button("go", Rect2i(156, 289, 328, 36), text + MODES[campaign], JADE, GOLD,
		available and (fresh or _readable(campaign)), 2)


func _card(index: int, x: int, fresh: bool) -> void:
	var s: Dictionary = summaries[index]
	var on := index == campaign
	var active: bool = not s.get("blocked", false) and (fresh or not s.is_empty())
	var bounds := Rect2i(x, 71, 192, 138)
	panel(x, 71, 192, 138, JADE if on else DARK, GOLD if on else RIM)
	var area: int = maxi(0, s.get("region", 0)) if _readable(index) else [0, 5, 3][index]
	Land.preview(self, area, Rect2i(x + 7, 78, 178, 46))
	label(MODES[index], x + 11, 131, LIGHT if active else MUTED, 2)
	if on and active:
		panel(x + 12, 84, 70, 19, NIGHT, GOLD)
		center("SELECTED", x + 47, 90, IVORY)
	var description: String = ["12 WAVES / OPEN FIELD", "60 WAVES / TRAINING",
		"NO LIMIT / ONE ATTEMPT"][index]
	label(description, x + 11, 153, MINT)
	if _readable(index):
		var status := "REPORT" if s.get("result", false) else "FIGHT" if s.combat else "PLAN"
		label("W%02d / %s / %s" % [s.wave, Battle.MODES[s.difficulty], status], x + 11, 170, GOLD)
		if index == 2:
			var d: int = level if fresh else s.difficulty
			label("%s BEST / %d CLEARED" % [Battle.MODES[d], s.records[d]], x + 11, 186, WHITE)
		else:
			label("%s / %d UNITS / %d MARKS" % [
				Battle.Map.REGIONS[area], s.count, s.marks], x + 11, 186, WHITE)
			cut(x + 11, 199, 170, 4, NIGHT, 1)
			box(x + 12, 200, floori(168.0 * s.wave / (60 if index else 12)), 2, MINT)
	elif s.is_empty():
		label("EMPTY SLOT", x + 11, 177, MUTED)
		if index == 2:
			label("BOSS EVERY 5 WAVES", x + 11, 191, GOLD)
	else:
		var reason := "NEWER VERSION" if s.get("newer", false) else "UNREADABLE"
		label(reason + " / PROTECTED", x + 11, 177, CORAL)
	if active:
		_target("slot%d" % index, bounds)


func _confirm_start() -> void:
	panel(79, 61, 482, 237, PLUM, GOLD)
	center("REPLACE %s?" % MODES[campaign], 320, 88, LIGHT, 2)
	center("YOUR WAVE %02d RUN WILL BE REPLACED." % summaries[campaign].wave, 320, 133, CORAL)
	center("NEW RUN   /   " + Battle.MODES[level] + "   /   WAVE 1", 320, 159, GOLD)
	center("OTHER RUNS AND PERSONAL BESTS STAY.", 320, 184, MINT)
	center(note, 320, 212, CORAL)
	_button("back", Rect2i(107, 238, 189, 36), "KEEP RUN", JADE, MINT)
	_button("replace", Rect2i(310, 238, 222, 36), "REPLACE AND START", RUBY, CORAL)


func _launch() -> void:
	var file: Classic = slots[campaign]
	var slot := file.preview()
	if slot != summaries[campaign] or slot.get("blocked", false):
		summaries[campaign] = slot
		_page("new" if modal == "confirm" else modal)
		note = "SAVE CHANGED / CHECK SLOT"
		return
	if modal == "continue":
		if not _readable(campaign):
			return
	elif modal == "new" and _readable(campaign):
		_page("confirm")
		return
	elif not file.save(file.new_run(lodge, level), true):
		note = "SAVE FAILED / CHECK STORAGE"
		return
	_switch(SCENES[campaign])


func _switch(path: String) -> void:
	busy = true
	if get_tree().change_scene_to_file(path) != OK:
		note = "UNABLE TO OPEN SCENE"
		busy = false


func _act(key: String) -> void:
	if busy or not targets.has(key):
		return
	if key == "quit":
		get_tree().quit()
		return
	if key == "collection":
		_open_book()
		_page("collection")
	elif modal == "collection" and key != "back":
		_book_action(key)
	elif key == "back":
		_page({"audio": "settings", "confirm": "new"}.get(modal, ""))
	elif modal == "audio":
		_audio_action(key)
		return
	elif key in ["new", "continue", "settings", "audio"]:
		_page(key)
	elif key == "tutorial":
		_switch("res://tutorial.tscn")
		return
	elif modal == "settings":
		_change_display(key)
		return
	elif key.begins_with("slot"):
		campaign = key.right(1).to_int()
	elif key.begins_with("level"):
		level = key.right(1).to_int()
	elif key in ["go", "replace"]:
		_launch()
		return
	sound.cue("tap")


func _gui_input(event: InputEvent) -> void:
	if not event is InputEventMouse:
		return
	keyboard = false
	pointer = event.position
	if modal.is_empty() and not hit(pointer).is_empty():
		focus_key = hit(pointer)
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			held = hit(pointer)
		else:
			var key := held
			held = ""
			if hit(pointer) == key:
				_act(key)
	queue_redraw()
	accept_event()


func _input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo or busy:
		return
	keyboard = true
	var keys := targets.keys()
	if modal == "collection" and _book_key(event):
		pass
	elif event.keycode == KEY_J and modal == "":
		_act("collection")
	elif event.keycode == KEY_ESCAPE:
		_act("back")
	elif event.keycode in [KEY_ENTER, KEY_SPACE]:
		_act(focus_key)
	elif modal == "audio" and event.keycode in [KEY_LEFT, KEY_RIGHT] and (
			focus_key.begins_with("more") or focus_key.begins_with("less")):
		_adjust(focus_key.right(1).to_int(), 1 if event.keycode == KEY_RIGHT else -1)
	elif not keys.is_empty() and event.keycode in [KEY_TAB, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]:
		var prev: bool = event.shift_pressed or event.keycode in [KEY_UP, KEY_LEFT]
		focus_key = keys[posmod(keys.find(focus_key) + (-1 if prev else 1), keys.size())]
	queue_redraw()
	get_viewport().set_input_as_handled()
