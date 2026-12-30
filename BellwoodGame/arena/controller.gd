extends "res://arena/panels.gd"
## Mouse, emulated single touch and keyboard drive the same planning actions.

const RunFile := preload("res://arena/run_file.gd")
var press_pos := Vector2.ZERO
var pressed_unit := -1
var down := false
var was_selected := false
var checkpoint := RunFile.new()
var retry_at := 0
var menu_return := ""


func _ready() -> void:
	if OS.get_user_data_dir().contains("Bellwood-QA-") and Engine.has_meta("test_checkpoint"):
		checkpoint = RunFile.new(Engine.get_meta("test_checkpoint"))
	_load_company()


func _load_company() -> void:
	sound = Sound.new()
	add_child(sound)
	sound.focus(get_window().has_focus())
	get_window().focus_entered.connect(sound.focus.bind(true))
	_load_motion()
	lodge = Lodge.new()
	journal = Journal.new()
	team = checkpoint.resume_run(lodge)
	if checkpoint.blocked:
		# Direct scene entry and the campaign shortcuts bypass the slot picker.
		# Redirect without creating progress for a temporary replacement party.
		save_error = true
		get_tree().change_scene_to_file.call_deferred("res://title.tscn")
		return
	if not team.battle and not team.can_undo() and team.wave == 1:
		team.notice = "WARD READY / " + Battle.MODES[team.difficulty]
	lodge.sync(team)
	team.command = lodge.command_limit()
	item = team.market.offers[0]
	if team.battle and team.battle.outcome != Battle.PLAYING:
		_show("report")
	get_window().focus_exited.connect(_lost_focus)
	_save()


func _save(force := false) -> void:
	if journal and not checkpoint.blocked:
		journal.observe(team, force)
	if force and lodge and lodge.dirty:
		lodge.flush()
	if not force and save_error and Time.get_ticks_msec() < retry_at:
		return
	var failed := not checkpoint.save(team, force)
	if failed:
		retry_at = Time.get_ticks_msec() + 5000
	if failed != save_error:
		save_error = failed
		queue_redraw()


func _process(delta: float) -> void:
	sound.update_mix(delta, team, modal)
	if team.revision != checkpoint.revision or team != checkpoint.last_team or team.battle:
		_save()


func _exit_tree() -> void:
	_save(true)


func _lost_focus() -> void:
	sound.focus(false)
	_reset_gesture()
	if team.battle != null and team.battle.outcome == Battle.PLAYING:
		team.battle.paused = true
	_save(true)
	queue_redraw()


func _physics_process(delta: float) -> void:
	if growth_time < 1.0:
		growth_time += delta
		queue_redraw()
	if celebration > 0 and modal.is_empty():
		celebration = maxf(0, celebration - delta)
		queue_redraw()
	if not modal.is_empty():
		return
	if spin_left > 0:
		spin_left = maxf(0.0, spin_left - delta)
		if spin_left == 0:
			sound.cue("miss" if team.lines.is_empty() else "match")
		queue_redraw()
		return
	if pulse > 0:
		pulse = maxf(0.0, pulse - delta)
		queue_redraw()
	var fight := team.battle
	if fight == null:
		if not reduced:
			var keyframe := floori(planning_time * 6)
			planning_time = fmod(planning_time + delta, 8.0)
			if floori(planning_time * 6) != keyframe:
				queue_redraw()
		return
	if fight.paused or fight.outcome != Battle.PLAYING:
		return
	var previous := fight.tick
	fight.advance(delta)
	sound.after_step(fight, previous)
	if fight.outcome != Battle.PLAYING:
		_reset_gesture()
		_show("report")
	queue_redraw()


func _reset_gesture() -> void:
	down = false
	dragging = false
	pressed_unit = -1
	held = ""


func _clear() -> void:
	reserve_index = 0
	offer = -1
	selected = -1
	aiming = false
	focus_key = ""


func _show(page: String) -> void:
	if page in ["settings", "reset", "details"] and modal != "audio":
		menu_return = modal
	if page == "growth":
		growth_time = 0.0
	if page == "audio":
		audio_return = modal
	if page != modal and page in ["audio", "home", "shop", "cores", "lodge", "intel", "route"]:
		sound.cue("tap")
	if page == "report":
		lodge.sync(team)
		if journal and not checkpoint.blocked:
			journal.observe(team, true)
	if page == "collection":
		if journal and not checkpoint.blocked:
			journal.observe(team)
		_open_book()
	if page == "lodge":
		lodge_return = modal
		var id := lodge.unlocked if modal == "report" else lodge.chosen
		showcase = Lodge.ITEMS.find(id) if id >= 0 else maxi(0, lodge.count_open() - 1)
	if page == "intel":
		_open_scout()
	if page == "cores":
		test_ring = Cores.suggested(team.units)
		_pick_slot(1 if team.wave >= 7 and team.sockets[0] >= 0 and team.sockets[1] < 0 else 0)
	if page == "shop":
		wearer = selected if selected > 0 else team.units[0].id
		item = team.market.offers[0]
		shop_note = ""
		selling = false
	modal = page
	focus_key = ""
	targets.clear()
	queue_redraw()


func _cancel() -> void:
	if modal == "collection":
		_show(book_return)
	elif modal in ["settings", "reset", "details"]:
		_show(menu_return)
	elif modal == "audio":
		_show(audio_return)
	elif modal == "lodge":
		_show(lodge_return)
	elif modal == "traits" and promoting:
		_show("combine")
	elif modal == "replace" or modal == "source":
		_show("combine" if modal == "replace" else "rank")
	elif modal == "shop" and selling:
		selling = false
		shop_note = ""
	elif not modal.is_empty():
		_show("")
	elif team.battle != null:
		_main_action()
	else:
		_clear()
		team.notice = "DRAG TO MOVE OR COMBINE"


func _main_action() -> void:
	if modal == "shop":
		_show("")
	elif team.battle == null:
		if team.start():
			celebration = 0.0
			sound.begin(team.battle.boss_wave())
			lodge.unlocked = -1
			_clear()
			pulse = 0.0
	elif team.battle.outcome != Battle.PLAYING:
		_show("report")
	else:
		team.battle.paused = not team.battle.paused
		sound.stop_effects()
		if team.battle.paused:
			_show("pause")
		elif modal == "pause":
			_show("")


func _pull() -> void:
	if spin_left > 0 or not modal.is_empty() or selected > 0:
		return
	last_price = team.price()
	if team.pull():
		sound.cue("pull")
		_clear()
		_reset_gesture()
		pulse = 0.0
		spin_left = SPIN_TIME
		targets.clear()


func _select_reserve(step := 0) -> void:
	if team.reserve.is_empty():
		return
	reserve_index = posmod(reserve_index + step, team.reserve.size())
	offer = -1
	selected = -1
	aiming = false
	focus_key = ""
	if team.units.size() < team.field_limit():
		offer = team.reserve[reserve_index]
		team.notice = "PLACE " + Rules.Roster.FAMILIES[offer][0].name


func _place(where: Vector2) -> void:
	var pos := where.round()
	var target := team.at(pos, selected)
	if offer >= 0:
		if team.place(offer, pos):
			sound.cue("place")
			_pulse(pos)
			_clear()
	elif selected >= 0 and target > 0:
		donor = selected
		recipient = target
		choice = -2
		replacing = -1
		if team.choices(donor, recipient).is_empty():
			team.notice = "UNLOCK BEFORE DONATING" if team.get_unit(donor).get(
				"locked", false) else "IMPRINT ALREADY AT LEVEL V"
			_clear()
		else:
			_show("combine")
	elif selected >= 0 and team.move(selected, pos):
		sound.cue("move")
		_pulse(pos)
		_clear()


func _pulse(where: Vector2) -> void:
	last_point = where
	pulse = 0.5


func _accept() -> void:
	match modal:
		"traits":
			if promoting:
				if not team.combine(donor, recipient, choice, replacing, badge_id, badge_index):
					return
				sound.cue("promote")
				_pulse(team.get_unit(recipient).pos)
				_clear()
				selected = recipient
			elif not team.learn(badge_unit, badge_slot, badge_id, badge_index):
				return
			else:
				sound.cue("learn")
		"intel":
			if not team.battle and team.choose_region(scout_region):
				_clear()
		"cores":
			if not team.choose_core(core_slot, core_id):
				return
			sound.cue("socket")
			_clear()
		"combine":
			var a := team.get_unit(donor)
			var b := team.get_unit(recipient)
			if choice >= 0:
				_browse_traits(recipient, b.rank, true)
				_show("traits")
				return
			if choice == Company.ABSORB and Rules.needs_replace(a, b) and (
					Rules.capacity(b) > 1 and replacing < 0):
				shown_seal = -1
				_show("replace")
				return
			if not team.combine(donor, recipient, choice, replacing):
				return
			sound.cue("absorb")
			_pulse(team.get_unit(recipient).pos)
			_clear()
		"retire":
			team.retire(selected)
			_clear()
		"report":
			# The report may have unlocked another Lodge position for incoming allies.
			team.command = lodge.command_limit()
			if team.wave < team.last_wave():
				_celebrate_win()
			if not team.recover() and not team.advance():
				team = checkpoint.new_run(lodge, team.difficulty)
			_clear()
			_save(true)
		"reset":
			team = checkpoint.new_run(lodge, team.difficulty)
			_clear()
		"rank":
			team.select_grade(Rules.grade_of(branch_class))
			_clear()
	_show("")


func _lodge_input(key: String) -> void:
	if key == "back":
		_cancel()
		return
	if key.begins_with("heir"):
		showcase = key.trim_prefix("heir").to_int()
	elif key == "adopt":
		lodge.select(Lodge.ITEMS[showcase])
	elif key == "clear_pick":
		lodge.select(-1)
	elif key == "retry_save":
		lodge.flush()
	focus_key = "heir%d" % showcase
	targets.clear()
	queue_redraw()


func _menu_input(key: String) -> bool:
	if modal == "collection":
		if key == "back":
			_cancel()
		elif targets.has(key):
			_book_action(key)
	elif key == "collection" and journal:
		_show("collection")
	elif key == "title":
		_save(true)
		if not save_error and not lodge.dirty:
			get_tree().change_scene_to_file("res://title.tscn")
	elif key == "resume" and modal == "pause":
		_main_action()
	elif key in ["settings", "reset", "details"]:
		_show(key)
	elif key == "back" and modal in ["settings", "reset", "details"]:
		_cancel()
	elif modal == "settings" and key != "audio":
		_change_display(key)
	elif modal == "audio":
		if key == "back":
			_cancel()
		else:
			_audio_action(key)
	else:
		return false
	return true


func _activate(key: String) -> void:
	if _menu_input(key):
		return
	if modal == "lodge" or key == "lodge" or key.is_empty():
		if key == "lodge":
			_show("lodge")
		elif not key.is_empty():
			_lodge_input(key)
		return
	if modal == "traits" and key != "accept":
		if key == "back":
			_cancel()
		else:
			_badge_input(key)
		return
	if key == "traits" or key.begins_with("learn") or key.begins_with("study"):
		var id := key.trim_prefix("study").to_int() if key.begins_with("study") else selected
		var slot := key.trim_prefix("learn").to_int() if key.begins_with("learn") else -1
		_browse_traits(id, slot)
		_show("traits")
		return
	if key == "wave_info" or key.begins_with("inspect_"):
		_show("intel")
		if key != "wave_info":
			scout_kind = key.get_slice("_", 1).to_int()
			scout_actor = key.get_slice("_", 2).to_int()
			if not team.battle:
				scout_order = scout_actor
		return
	if modal == "intel" and key not in ["back", "accept"]:
		_scout_input(key)
		return
	if key == "long_watch":
		_enter_long_watch()
	elif key == "grades":
		_action("rank")
	elif key in ["marks", "source"]:
		shown_seal = -1
		_show(key)
	elif key.begins_with("seal"):
		shown_seal = key.trim_prefix("seal").to_int()
	elif key == "replace_seal":
		replacing = shown_seal
		_show("combine")
	elif key == "back" and modal in ["source", "replace"]:
		_cancel()
	elif key.begins_with("grade"):
		branch_class = Units.column(0, key.trim_prefix("grade").to_int())
		branch_form = 0
	elif key.begins_with("family"):
		branch_class = key.trim_prefix("family").to_int()
		branch_form = 0
	elif key.begins_with("form"):
		branch_form = key.trim_prefix("form").to_int()
	elif modal == "cores" and key not in ["back", "accept"]:
		_core_input(key)
	elif key in ["fate", "claim"]:
		_show(key)
	elif key.begins_with("track") or key == "skip":
		if team.track(-1 if key == "skip" else key.trim_prefix("track").to_int()):
			_show("")
	elif key.begins_with("gift"):
		if team.claim(key.trim_prefix("gift").to_int()):
			sound.cue("learn")
			_clear()
			_show("")
	elif key == "cores" or key.begins_with("socket"):
		_show("cores")
		if key != "cores":
			_core_input(key)
	elif key.begins_with("ring"):
		if team.ring(key.trim_prefix("ring").to_int()):
			sound.cue("bell")
	elif key.begins_with("nudge"):
		if team.nudge(key.trim_prefix("nudge").to_int()):
			sound.cue("nudge")
			sound.cue("miss" if team.lines.is_empty() else "match")
			_clear()
			targets.clear()
	elif key == "pull":
		_pull()
	elif key == "reserve":
		if offer >= 0:
			_cancel()
		else:
			_select_reserve()
	elif key in ["older", "newer"]:
		_select_reserve(1 if key == "newer" else -1)
	elif key.begins_with("pick"):
		var options := team.choices(donor, recipient)
		choice = options[key.trim_prefix("pick").to_int()]
		focus_key = "accept"
	elif key.begins_with("slot"):
		var gear: Array = team.get_unit(selected).gear
		var slot := key.trim_prefix("slot").to_int()
		var id: int = gear[slot] if slot < gear.size() else team.pouch.front() if (
			not team.pouch.is_empty()) else team.market.offers[0]
		_inspect(id)
	elif key.begins_with("item") or key.begins_with("stock"):
		_inspect(key.trim_prefix("item").trim_prefix("stock").to_int())
	else:
		_action(key)


func _inspect(id: int) -> void:
	if modal != "shop":
		_show("shop")
	item = id
	selling = false
	shop_note = ""


func _shop_action(key: String) -> void:
	shop_note = ""
	if key == "trade_sell" and not selling:
		selling = true
		shop_note = "SELL THIS ITEM?"
		return
	selling = false
	if key.begins_with("trade_"):
		var verb := key.trim_prefix("trade_")
		if team.trade(verb, item, wearer):
			sound.cue("move" if verb == "remove" else verb)
		shop_note = team.notice
	elif key == "refresh":
		if team.refresh():
			sound.cue("buy")
			item = team.market.offers[0]
			shop_note = team.notice
	elif key == "undo":
		if team.can_undo():
			sound.cue("undo")
			team.undo()
			_clear()
			if team.get_unit(wearer).is_empty():
				wearer = team.units[0].id
			shop_note = "UNDONE"
	elif key == "next_unit" or key == "prior_unit":
		var index := team.units.find(team.get_unit(wearer))
		var step := 1 if key == "next_unit" else -1
		wearer = team.units[posmod(index + step, team.units.size())].id
	if team.owner(item) < 0 and item not in team.market.offers:
		item = team.market.offers[0]
	targets.clear()
	focus_key = ""


func _action(key: String) -> void:
	if modal == "shop" and (key.begins_with("trade_") or key in [
			"refresh", "prior_unit", "next_unit", "undo"]):
		_shop_action(key)
		return
	match key:
		"lock":
			if team.toggle_lock(selected):
				sound.cue("tap")
				targets.clear()
				queue_redraw()
		"growth":
			if selected > 0 and not team.battle:
				aiming = false
				_show("growth")
		"audio":
			_show("audio")
		"motion":
			_toggle_motion()
		"main":
			_main_action()
		"speed":
			if team.battle != null:
				team.battle.speed = 3 - team.battle.speed
		"field", "close_unit":
			_clear()
			_show("")
		"undo":
			if team.can_undo():
				sound.cue("undo")
			team.undo()
			_clear()
		"back":
			_show("")
		"accept":
			_accept()
		"unit":
			_show("")
			if team.battle != null:
				_show("stats")
			elif not team.units.is_empty():
				_cycle_unit(1)
			else:
				team.notice = "RECRUIT A UNIT FIRST"
		"rank":
			branch_class = offer if offer >= 0 else Units.column(0, team.reel_grade)
			branch_form = 0
			if selected > 0:
				branch_class = Rules.family_of(team.get_unit(selected))
				branch_form = team.get_unit(selected).form
			_show("rank")
		"stats":
			_show("intel" if team.battle == null else "stats")
		"home", "intel", "shop", "retire":
			_show(key)


func _enter_long_watch() -> void:
	_save(true)
	if not save_error:
		get_tree().change_scene_to_file("res://long_watch.tscn")


func _cycle_unit(step: int) -> void:
	if team.units.is_empty():
		return
	var index := team.units.find(team.get_unit(selected))
	_clear()
	selected = team.units[posmod(index + step, team.units.size())].id
	pointer = team.get_unit(selected).pos


func _press(point: Vector2) -> void:
	down = true
	held = hit(point)
	press_pos = point
	if not held.is_empty() or team.battle != null or not modal.is_empty():
		return
	if not Rules.FIELD.has_point(point):
		return
	pressed_unit = team.at(point)
	was_selected = selected == pressed_unit


func _motion(point: Vector2) -> void:
	if not down or dragging or press_pos.distance_to(point) < 4:
		return
	if held == "reserve":
		_select_reserve()
		dragging = true
	elif pressed_unit > 0:
		offer = -1
		selected = pressed_unit
		dragging = true


func _release(point: Vector2) -> void:
	if not down:
		return
	_motion(point)
	if dragging:
		if Rules.FIELD.has_point(point):
			_place(point)
		else:
			_clear()
	elif not held.is_empty():
		if hit(point) == held:
			_activate(held)
	elif modal.is_empty() and team.battle == null and Rules.FIELD.has_point(point):
		if offer >= 0:
			_place(point)
		elif pressed_unit > 0 and (selected < 0 or was_selected):
			selected = -1 if was_selected else pressed_unit
		elif selected > 0:
			_place(point)
	_reset_gesture()


func _gui_input(event: InputEvent) -> void:
	if spin_left > 0:
		return
	if event is InputEventMouse:
		keyboard = false
		aiming = false
		pointer = event.position
		if event is InputEventMouseMotion:
			_motion(pointer)
		elif event is InputEventMouseButton:
			if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
				_reset_gesture()
				_cancel()
			elif event.button_index == MOUSE_BUTTON_LEFT:
				if event.pressed:
					_press(pointer)
				else:
					_release(pointer)
		queue_redraw()
		accept_event()


func _key(key: Key, shift: bool) -> void:
	if key == KEY_J and journal and modal in ["", "home", "pause", "report"]:
		_show("collection")
	elif key == KEY_ESCAPE or (modal == "growth" and key == KEY_I):
		_cancel()
	elif key == KEY_K and modal == "growth":
		_action("lock")
	elif key in [KEY_P, KEY_R] and modal == "pause":
		_main_action()
	elif key == KEY_A and modal in ["", "home", "audio", "settings"]:
		if modal == "audio":
			_cancel()
		else:
			_show("audio")
	elif modal == "audio" and key in [KEY_LEFT, KEY_RIGHT]:
		if focus_key.is_empty() or focus_key.begins_with("less") or focus_key.begins_with("more"):
			_adjust(focus_key.right(1).to_int(), -1 if key == KEY_LEFT else 1)
	elif key == KEY_V and modal in ["", "home"]:
		_toggle_motion()
	elif key == KEY_H and modal in ["", "home", "report", "lodge"]:
		if modal == "lodge":
			_cancel()
		else:
			_show("lodge")
	elif modal == "lodge" and key in [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]:
		var stride := 5 if key in [KEY_UP, KEY_DOWN] else 1
		var step := -stride if key in [KEY_UP, KEY_LEFT] else stride
		showcase = posmod(showcase + step, Lodge.ITEMS.size())
		focus_key = "heir%d" % showcase
		targets.clear()
	elif key == KEY_TAB:
		aiming = false
		var keys := targets.keys()
		if not keys.is_empty():
			focus_key = keys[posmod(keys.find(focus_key) + (-1 if shift else 1), keys.size())]
	elif key == KEY_ENTER or key == KEY_SPACE:
		if modal == "lodge" and focus_key == "heir%d" % showcase and targets.has("adopt"):
			_lodge_input("adopt")
		elif aiming and modal.is_empty() and team.battle == null:
			_place(pointer)
		elif targets.has(focus_key):
			_activate(focus_key)
		elif modal == "pause":
			_main_action()
		elif targets.has("accept") and modal != "reset":
			_accept()
		elif targets.has("main"):
			_main_action()
	elif modal == "shop" and key in [KEY_LEFT, KEY_RIGHT, KEY_Z]:
		if key == KEY_Z:
			_shop_action("undo")
		else:
			_shop_action("prior_unit" if key == KEY_LEFT else "next_unit")
	elif modal == "combine" and key >= KEY_1 and key <= KEY_3:
		var action := "pick%d" % (key - KEY_1)
		if targets.has(action):
			_activate(action)
	elif modal.is_empty():
		_shortcut(key, shift)


func _shortcut(key: Key, shift: bool) -> void:
	if key in [KEY_I, KEY_K] and not team.battle and selected > 0:
		_action("growth" if key == KEY_I else "lock")
	elif key == KEY_L:
		_enter_long_watch()
	elif key == KEY_B and not team.battle and not team.units.is_empty():
		if selected < 0:
			_clear()
			selected = team.units[0].id
		_activate("traits")
	elif key == KEY_G:
		_action("rank")
	elif key == KEY_F:
		_show("intel")
	elif key in [KEY_1, KEY_2, KEY_3]:
		var action := ("ring" if team.battle else "nudge") + str(key - KEY_1)
		if targets.has(action):
			_activate(action)
	elif team.battle != null:
		if key in [KEY_P, KEY_R]:
			_main_action()
		elif key == KEY_X:
			_action("speed")
	elif key == KEY_C:
		_show("cores")
	elif key == KEY_T:
		_show("fate")
	elif key == KEY_S:
		_pull()
	elif key in [KEY_Q, KEY_E, KEY_D]:
		_select_reserve(-1 if key == KEY_Q else (1 if key == KEY_E else 0))
		pointer = Vector2(329, 179)
		aiming = offer >= 0
	elif key == KEY_U:
		_cycle_unit(1)
	elif key == KEY_Z:
		_action("undo")
	elif key == KEY_R:
		_main_action()
	elif key in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN] and (selected > 0 or offer >= 0):
		aiming = true
		var step := 1 if shift else 6
		var dirs := {KEY_LEFT: Vector2.LEFT, KEY_RIGHT: Vector2.RIGHT,
			KEY_UP: Vector2.UP, KEY_DOWN: Vector2.DOWN}
		pointer = (pointer + dirs[key] * step).clamp(Rules.DEPLOY.position, Rules.DEPLOY.end)


func _input(event: InputEvent) -> void:
	if spin_left > 0:
		return
	if event is InputEventKey and event.pressed and not down:
		if event.echo and event.keycode not in [KEY_LEFT, KEY_RIGHT, KEY_UP, KEY_DOWN]:
			return
		keyboard = true
		if modal != "collection" or not _book_key(event):
			_key(event.keycode, event.shift_pressed)
		queue_redraw()
		get_viewport().set_input_as_handled()
