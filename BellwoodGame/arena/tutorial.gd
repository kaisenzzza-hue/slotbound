extends "res://arena/controller.gd"
## Practice with fixed companions. Neither campaign nor the Lodge is written.
const SPOT := Vector2(448, 188)
const STEPS := [
	"Your Ward guards the front. Choose Meet the Team.",
	"Call a Bell to support your front line.",
	"Move the Bell to the gold ring to support nearby allies.",
	"Bring in the two remaining practice companions.",
	"Drag the Bow onto the Ward to pass on its imprint.",
	"Drag the new Bell onto the first Bell to promote it.",
	"Open the shop. Your Ward can wear up to three items.",
	"Buy the Bark Glove with marks. It goes into your pouch.",
	"Equip the glove on the Ward to strengthen basic hits.",
	"Select Field to return to your formation.",
	"Fight starts automatic combat. The Ward protects the Bell.",
	"Watch the health bars. You can pause or speed up combat.",
]
const BUTTONS := ["meet", "helper", "", "company", "", "", "shop", "trade_buy",
	"trade_equip", "field", "main", "speed"]
var step := 0


func _ready() -> void:
	_load_motion()
	sound = Sound.new()
	add_child(sound)
	sound.focus(get_window().has_focus())
	get_window().focus_entered.connect(sound.focus.bind(true))
	get_window().focus_exited.connect(_lost_focus)
	lodge = Lodge.new()
	_begin_lesson()


func _begin_lesson() -> void:
	team = Company.new(1261)
	team.market.offers.assign([15, 1, 2, 3, 4])
	item = 15
	step = 0
	pulse = 0
	_clear()
	_show("")


func _save(_force := false) -> void:
	pass


func _show(page: String) -> void:
	# Never sync practice victories to the Lodge.
	if page == "report":
		super("finished")
	else:
		super(page)


func _overlay() -> void:
	if modal != "finished":
		super()
		return
	var won := team.battle.outcome == Battle.WIN
	_window("WATCH TRAINING", "PRACTICE ONLY  /  CAMPAIGNS AND RENOWN UNCHANGED")
	for i in team.units.size():
		var u := team.units[i]
		_portrait(Rules.family_of(u), u.form, Vector2(272 + i * 96, 139), 2)
	center("WAVE CLEARED" if won else "TRY AGAIN", 320, 192, GOLD, 2)
	center("YOU SUMMONED, MOVED, ABSORBED, PROMOTED AND EQUIPPED.", 320, 229, LIGHT)
	center("CHOOSE A CAMPAIGN FROM NEW GAME.", 320, 248, MINT)
	_button("again", Rect2i(107, 279, 190, 34), "PRACTICE AGAIN")
	_button("exit", Rect2i(309, 279, 224, 34), "RETURN TO TITLE", JADE, GOLD)


func _recruitment() -> void:
	cut(14, 43, 158, 223, DARK)
	center("TRAINING", 93, 54, GOLD, 2)
	for i in 4:
		var y := 78 + i * 34
		var role: int = [2, 5, 5, 0][i]
		var member := team.get_unit(i + 1)
		var available := not member.is_empty()
		var name_tag: String = Rules.NAMES[role]
		if available:
			name_tag = Rules.card(member).name
		cut(20, y, 146, 32, JADE if available else PLUM)
		_portrait(role, member.get("form", 0), Vector2(40, y + 16))
		label(name_tag, 65, y + 6, LIGHT)
		var status := "IN CAMP" if step < 4 else "COMBINED"
		label(Rules.JOBS[role] if available else status, 65, y + 19, MINT if available else MUTED)
	if step in [0, 1, 3]:
		var caption: String = {0:"MEET THE TEAM", 1:"CALL BELL", 3:"CALL BELL AND BOW"}[step]
		_button(BUTTONS[step], Rect2i(21, 222, 144, 36), caption, JADE, GOLD)
	else:
		center("TRAINING PARTY", 93, 235, GOLD)
	center("TIP", 93, 293, MINT)
	center("DRAG OR PRESS ENTER", 93, 312, LIGHT)
	center("TO FOLLOW THE GUIDE", 93, 328, LIGHT)


func _draw() -> void:
	super()
	if modal == "finished":
		return
	var hint: String = STEPS[step]
	var active: Array = [BUTTONS[step]]
	box(212, 345, 390, 15, DARK)
	center("PRACTICE ONLY   /   FOLLOW THE GOLD HIGHLIGHT", 408, 349, LIGHT)
	if modal == "combine":
		hint = "Choose Absorb. The Ward stays and inherits the Bow imprint."
		active = ["pick0"]
		if step == 5:
			active = ["pick1", "pick2"]
			hint = "Choose either promotion branch for the two matching Bells."
		if choice != -2:
			active = ["accept"]
			hint = "Confirm your choice. The donor leaves the field."
	elif modal == "traits":
		hint = "Choose a trait or keep the highlighted one. Confirm to promote."
		active = ["accept"]
	elif modal == "shop" and step == 9:
		active.append("main")
	elif step == 11:
		active = ["main", "speed"]
		if team.battle.paused:
			hint = "Select Resume when ready."
	elif step in [2, 4, 5]:
		var source := _source()
		var dest := _destination()
		if not reduced:
			draw_dashed_line(source, dest, GOLD, 2, 5)
		draw_arc(source, 21, 0, TAU, 24, WHITE, 2)
		draw_arc(dest, 22, 0, TAU, 24, INK, 4)
		draw_arc(dest, 22, 0, TAU, 24, GOLD, 2)
	for key in targets.keys():
		if key in active:
			draw_rect(Rect2(targets[key]).grow(1), GOLD, false, 2)
		elif modal != "traits" or not key.begins_with("badge_"):
			if modal != "traits" and not key.begins_with("inspect_"):
				draw_rect(Rect2(targets[key]), Color("#19122488"))
			targets.erase(key)
	_hint(hint)


func _hint(hint: String) -> void:
	if modal.is_empty():
		panel(217, 69, 382, 49, DARK, GOLD)
		var progress := "PRACTICE   /   %02d OF 11" % (step + 1) if step < 11 else "PRACTICE BATTLE"
		label(progress, 229, 80, MINT)
		center(hint.to_upper(), 408, 100, LIGHT)
		_button("exit", Rect2i(539, 73, 55, 22), "EXIT", RUBY, COPPER)
	elif modal == "traits":
		box(20, 15, 598, 36, PLUM)
		label(hint.to_upper(), 32, 28, GOLD)
		_button("exit", Rect2i(551, 19, 55, 26), "EXIT", RUBY, COPPER)
	else:
		panel(0, 0, 640, 26, DARK, GOLD)
		label(hint.to_upper(), 11, 9, LIGHT)
		_button("exit", Rect2i(579, 0, 55, 26), "EXIT", RUBY, COPPER)
	if keyboard and targets.has(focus_key):
		draw_rect(Rect2(targets[focus_key]).grow(-3), WHITE, false, 2)


func _press(point: Vector2) -> void:
	# Avoid opening unit panels that would cover the next lesson's controls.
	if modal == "" and hit(point).is_empty():
		if step not in [2, 4, 5]:
			return
		if point.distance_to(_source()) >= 19 and selected < 0:
			return
	super(point)


func _source() -> Vector2:
	return team.get_unit({2:2, 4:4, 5:3}[step]).pos


func _destination() -> Vector2:
	if step == 2:
		return SPOT
	return team.get_unit(1 if step == 4 else 2).pos


func _place(where: Vector2) -> void:
	if step not in [2, 4, 5] or selected != {2:2, 4:4, 5:3}[step] or (
			where.round().distance_to(_destination()) >= 19):
		_clear()
		return
	if step == 2:
		super(SPOT)
		step = 3
	else:
		super(where)


func _activate(key: String) -> void:
	if not targets.has(key):
		return
	if key == "exit":
		get_tree().change_scene_to_file("res://title.tscn")
		return
	if key == "again":
		_begin_lesson()
		return
	if key == "main" and team.battle:
		team.battle.paused = not team.battle.paused
		return
	var previous := modal
	match key:
		"meet":
			sound.cue("tap")
		"helper":
			team._deploy(Rules.Role.BELL, Vector2(322, 237))
			sound.cue("place")
		"company":
			team._deploy(Rules.Role.BELL, Vector2(362, 158))
			team._deploy(Rules.Role.BOW, Vector2(258, 215))
			sound.cue("place")
		_: super(key)
	if previous == "traits" and modal == "":
		_clear()
		step = 6
	elif previous == "combine" and modal == "":
		step = 5
	elif step == 9 and key == "main":
		step = 10
	elif key == BUTTONS[step] and step < 11:
		step += 1
	focus_key = ""
	targets.clear()
	queue_redraw()


func _cancel() -> void:
	if modal in ["combine", "traits"]:
		super()
		_clear()
	else:
		get_tree().change_scene_to_file("res://title.tscn")


func _key(key: Key, shift: bool) -> void:
	if key == KEY_ESCAPE:
		_cancel()
	elif key == KEY_TAB:
		var keys := targets.keys()
		if keys:
			focus_key = keys[posmod(keys.find(focus_key) + (-1 if shift else 1), keys.size())]
	elif key in [KEY_SPACE, KEY_ENTER]:
		if targets.has(focus_key):
			_activate(focus_key)
		elif step in [2, 4, 5] and modal == "":
			selected = {2:2, 4:4, 5:3}[step]
			_place(_destination())
		elif targets.has("accept"):
			_activate("accept")
		elif targets:
			_activate(targets.keys()[0])
	elif step == 11 and key == KEY_P:
		_activate("main")
