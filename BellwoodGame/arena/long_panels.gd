extends "res://arena/controller.gd"
## Long Watch shares the arena, shop, combat inspector and trait selector.
const Campaign := preload("res://arena/long_watch.gd")
const SaveSlot := preload("res://arena/long_file.gd")
const NAMES := Battle.Map.NAMES
var run: Campaign
var pupil := 1
var lesson_seal := 0
var training := false


func _draw() -> void:
	if not run:
		return
	targets.clear()
	_chrome()
	var accent := Color(Journey.COLOR[run.region])
	panel(214, 1, 78, 23, PLUM, RIM)
	center(_lesson_count(), 253, 8, accent)
	_cabinet()
	_button("route", Rect2i(9, 4, 159, 29), _route_label(), PLUM, accent)
	if modal == "shop":
		_inventory()
		_shop()
		_strip()
		_tabs()
	else:
		_ribbon()
		if run.battle:
			_live_team()
			_battlefield()
			_live_cores()
		else:
			if selected > 0 and run.get_unit(selected):
				_unit_card(run.get_unit(selected))
			else:
				_progress()
			_setup_field()
			_core_strip()
			_button("route_side", Rect2i(180, 53, 29, 40), "MAP", PLUM, accent)
		_tabs()
		_strip()
		if not run.battle:
			box(217, 346, 379, 14, Color("#291f2e"))
			center("G TRAIN    B TRAITS    F SCOUT    M MAP    R FIGHT", 408, 349, LIGHT)
		if not modal.is_empty():
			targets.clear()
			box(0, 0, 640, 360, Color("#171022bf"))
			_overlay()
	if save_error:
		cut(228, 0, 350, 24, RUBY)
		center("SAVE UNAVAILABLE / CHECK RUN FILE", 403, 8, WHITE)
	_hint_line()
	_focus_trim()


func _lesson_count() -> String:
	return "1 LESSON" if run.lessons == 1 else "%d LESSONS" % run.lessons


func _route_label() -> String:
	return "LONG WATCH / MAP"


func _progress() -> void:
	var color := Color(Journey.COLOR[run.region])
	var step := Journey.local(run.wave)
	center(NAMES[run.region], 93, 55, color)
	center("%02d / 60" % run.wave, 93, 75, LIGHT, 2)
	for i in Journey.LENGTH:
		var x := 23 + i * 14
		var ink := GOLD if i + 1 in Journey.CHIEFS else MINT
		box(x, 102, 12, 6, ink if i < step else RIM)
		if i + 1 == step:
			box(x, 111, 12, 2, WHITE)
	var n := run.wave + run.boss_in()
	var boss: int = Journey.PACKS[n - 1][0] - 1
	panel(21, 121, 144, 74, PLUM, color)
	_foe(boss, Vector2(93, 148), 44)
	center(Book.profile(boss).name, 93, 179, GOLD)
	center("BOSS NOW" if n == run.wave else "BOSS ON WAVE %02d" % n, 93, 205, LIGHT)
	_button("intel_side", Rect2i(21, 224, 144, 31), "F / ENEMY SCOUT")
	_button("train", Rect2i(16, 287, 154, 29), "TRAIN / " + _lesson_count(), JADE, MINT)
	var next := "PARTY COMPLETE"
	for i in Campaign.JOINS.size():
		if Campaign.JOINS[i] > run.wave:
			next = "%s JOINS W%02d" % [Rules.NAMES[Campaign.ROLES[i]], Campaign.JOINS[i]]
			break
	center(next, 93, 328, color)


func _unit_card(unit: Dictionary) -> void:
	super(unit)
	_button("close_unit", Rect2i(16, 47, 153, 25), "< BACK TO ROUTE", DARK)
	targets.erase("retire")
	_button("train", Rect2i(105, 230, 60, 27), "TRAIN", JADE, MINT)


func _overlay() -> void:
	match modal:
		"route": _map()
		"train": _lessons()
		"home": _camp_menu()
		_: super()


func _core_panel() -> void:
	super()
	box(35, 280, 570, 18, PLUM)
	center("ONE CORE SWAP PER REGION FROM WAVE 11", 320, 286, GOLD)


func _map() -> void:
	panel(16, 10, 608, 340, PLUM, PAPER)
	label("LONG WATCH", 35, 25, LIGHT, 2)
	label("CHOOSE A REGION TO SCOUT  /  FIXED ROUTE", 206, 30, MINT)
	_button("back", Rect2i(525, 20, 79, 25), "< BACK")
	for z in 6:
		var y := 54 + 43 * z
		var color := Color(Journey.COLOR[z])
		panel(31, y, 576, 41, ACTIVE if z == run.region else DARK, color if z <= run.region else RIM)
		Land.preview(self, z, Rect2i(37, y + 6, 95, 28))
		label(NAMES[z], 139, y + 9, color)
		var status: String = ["AHEAD", "CURRENT", "CLEARED"][1 + signi(run.region - z)]
		label(status, 139, y + 24, LIGHT if z == run.region else MUTED)
		_target("scout_row%d" % z, Rect2i(31, y, 576, 41))
		for local in range(1, 11):
			var n := z * 10 + local
			var x := 229 + (local - 1) * 27
			var ink := WHITE if n == run.wave else color if n < run.wave else MUTED
			var boss := local in Journey.CHIEFS
			panel(x, y + 7, 25, 27, JADE if n < run.wave else PLUM,
				GOLD if boss else ink if n == run.wave else RIM)
			center("%02d" % n, x + 12, y + 17, ink)
			if n == run.wave:
				draw_rect(Rect2(x, y + 7, 25, 27), WHITE, false, 2)
		for j in 3:
			var n: int = z * 10 + Journey.CHIEFS[j]
			_foe(Journey.PACKS[n - 1][0] - 1, Vector2(518 + j * 34, y + 21), 32)
	center("GOLD / BOSS     WHITE / CURRENT     GREEN / CLEARED", 320, 324, GOLD)


func _camp_menu() -> void:
	_window("LONG WATCH", "%s  /  WAVE %02d OF 60" % [NAMES[run.region], run.wave])
	_button("back", Rect2i(108, 91, 424, 32), "RESUME", JADE, MINT)
	_button("lodge", Rect2i(108, 127, 424, 32), _lodge_link(), PLUM, GOLD)
	_button("route", Rect2i(108, 163, 193, 32), "VIEW SIX REGIONS")
	_button("motion", Rect2i(307, 163, 225, 32), _motion_label(), PANEL, BLUE)
	_button("audio", Rect2i(108, 199, 124, 32), "A / AUDIO", PLUM, GOLD)
	_button("leave", Rect2i(239, 199, 293, 32), "SAVE AND RETURN TO 12-WAVE GAME",
		PANEL, RIM, not save_error)
	_button("settings", Rect2i(108, 235, 207, 32), "ALL SETTINGS")
	_button("title", Rect2i(323, 235, 209, 32), "SAVE AND TITLE", PANEL, GOLD, not save_error)
	_button("collection", Rect2i(108, 276, 207, 34), "J / FIELD GUIDE", DARK, GOLD)
	_button("reset", Rect2i(323, 276, 209, 34), "RESTART...", RUBY, CORAL, not save_error)


func _lessons() -> void:
	var unit := run.get_unit(pupil)
	panel(14, 10, 612, 338, PLUM, PAPER)
	label("TRAINING", 30, 25, GOLD, 2)
	label(_lesson_count() + "  /  ONE PER VICTORY", 184, 29, MINT)
	_button("back", Rect2i(533, 20, 76, 25), "< BACK")
	for i in run.units.size():
		var u: Dictionary = run.units[i]
		var x := 31 + i * 83
		panel(x, 52, 79, 55, ACTIVE if u.id == pupil else DARK, GOLD if u.id == pupil else RIM)
		_portrait(Rules.family_of(u), u.form, Vector2(x + 25, 72))
		label("R%d" % u.rank, x + 53, 64, GOLD)
		label("L%d" % Growth.level(u), x + 53, 78, FOAM)
		center(Rules.card(u).name, x + 39, 93, LIGHT)
		_target("pupil%d" % u.id, Rect2i(x, 52, 79, 55))
	_branches(unit)
	_lessons_imprints(unit)
	center("ONE LESSON PER ACTION   /   Z UNDO IN PLANNING", 320, 322, MUTED)


func _branches(unit: Dictionary) -> void:
	panel(30, 115, 284, 194, DARK, RIM)
	label("PROMOTE + LEARN A TRAIT", 44, 127, GOLD)
	if unit.rank == 3:
		_portrait(Rules.family_of(unit), unit.form, Vector2(172, 195), 2)
		center(Rules.card(unit).name, 172, 243, TINT[unit.role], 2)
		var note: String = Growth.GIFTS[unit.role] if Growth.awake(unit) else "AWAKEN AT LV 10"
		center(note, 172, 277, GOLD)
		return
	for i in (2 if unit.rank == 1 else 1):
		var branch: int = 1 + i * 2 if unit.rank == 1 else unit.form + 1
		var y := 145 + i * 79
		var form := Rules.profile(unit.role, branch, unit.grade)
		var why := run.train_block(unit.id, branch)
		panel(39, y, 266, 74, JADE if why.is_empty() else PANEL, MINT if why.is_empty() else RIM)
		_portrait(Rules.family_of(unit), branch, Vector2(61, y + 24))
		label(form.name + " / " + form.skill, 85, y + 9, LIGHT)
		_lines(Rules.effect(unit.role, branch, unit.grade), 85, y + 23, 34, MUTED)
		center("CHOOSE TRAIT >" if why.is_empty() else why, 172, y + 58, GOLD)
		if why.is_empty():
			_target("lesson%d" % branch, Rect2i(39, y, 266, 74))


func _lessons_imprints(unit: Dictionary) -> void:
	panel(323, 115, 286, 194, DARK, RIM)
	label("PRACTICE IMPRINT", 337, 127, GOLD)
	for id in 6:
		var x := 336 + 44 * id
		panel(x, 144, 41, 40, ACTIVE if lesson_seal == id else PANEL,
			LIGHT if lesson_seal == id else RIM)
		_seal(id, x + 8, 152)
		_target("practice%d" % id, Rect2i(x, 144, 41, 40))
	var same: bool = unit.seal == lesson_seal
	var level: int = mini(5, unit.level + 1) if same else 1
	label(Marks.CATALOG[lesson_seal].name + " " + Rules.LEVELS[level], 338, 194, MINT)
	_lines(Rules.seal_info(lesson_seal, level), 338, 211, 42, LIGHT)
	var capped: bool = same and unit.level == 5
	var action := "LEARN IMPRINT"
	if same:
		action = "MAX LEVEL" if capped else "LEVEL UP"
	elif unit.seal >= 0:
		action = "REPLACE " + Marks.CATALOG[unit.seal].name
	_button("teach", Rect2i(336, 264, 260, 32), action if run.lessons else "NEED 1 LESSON",
		JADE, MINT, run.lessons > 0 and not capped)


func _report() -> void:
	var fight := run.battle
	var won := fight.outcome == Battle.WIN
	var n := run.wave
	var final := won and n == Journey.LAST
	var title := "WAVE CLEARED" if won else "REGROUP"
	if won and Journey.local(n) == 10:
		title = "LONG WATCH COMPLETE" if final else "REGION CLEARED"
	_window(title, "WAVE %02d OF 60 / %s" % [n, NAMES[run.region]])
	for i in 3:
		var x := 108 + i * 143
		var count: String = [str(fight.defeated), "%d/%d" % [
			fight.alive(fight.allies), run.units.size()], "%.1fS" % (fight.tick / 30.0)][i]
		_result_metric(x, 91 if won else 97, i, count)
	if won:
		_growth_report()
	if not won:
		center("TIME LIMIT" if fight.alive(fight.allies) else "ALL ALLIES FELL", 320, 178, CORAL)
		center("RETRY KEEPS YOUR PLAN. REGROUP RESTORES THE WAVE START.", 320, 201, LIGHT)
		_button("regroup", Rect2i(107, 231, 426, 31), "REGROUP / RESTORE WAVE START")
		_footer("RETRY WAVE")
		return
	if final:
		center("SIX REGIONS   /   18 BOSSES   /   60 VICTORIES", 320, 176, GOLD)
		for i in 6:
			_foe(Journey.PACKS[9 + i * 10][0] - 1, Vector2(172 + i * 59, 228), 42)
		_footer("CAMPAIGN MENU")
		return
	var extra := fight.traits.reward(fight)
	center("+1 LESSON   /   +%d MARKS" % (Journey.reward(n) + extra), 320, 180, GOLD, 2)
	var upcoming := Journey.region(n + 1)
	if upcoming != run.region:
		panel(108, 207, 424, 55, DARK, Color(Journey.COLOR[upcoming]))
		Land.preview(self, upcoming, Rect2i(115, 213, 142, 42))
		center("NEXT / " + NAMES[upcoming], 395, 219, Color(Journey.COLOR[upcoming]))
		center("NEW REGION / CORE SWAP READY", 395, 240, LIGHT)
		_footer("PREPARE WAVE %02d >" % (n + 1))
		return
	center("NEXT / " + NAMES[upcoming], 320, 212, Color(Journey.COLOR[upcoming]))
	var info := "TRAIN AT CAMP OR PREPARE YOUR FORMATION"
	if n + 1 in Campaign.JOINS:
		info = Rules.NAMES[Campaign.ROLES[Campaign.JOINS.find(n + 1)]] + " JOINS THE WATCH"
	elif run.boss_in(n + 1) == 0:
		info = "BOSS / " + Book.profile(Journey.PACKS[n][0] - 1).name
	center(info, 320, 237, LIGHT)
	_footer("PREPARE WAVE %02d >" % (n + 1))
