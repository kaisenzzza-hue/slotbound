extends "res://arena/long_controller.gd"
## The campaign's training, combat controls and camp tools work between every pair of waves.
const EndlessSlot := preload("res://arena/endless_file.gd")
const Endless := preload("res://arena/endless_watch.gd")
const Trail := preload("res://arena/endless_route.gd")


func _ready() -> void:
	checkpoint = EndlessSlot.new()
	_load_company()
	run = team as Endless
	if run.wave == 1 and not run.battle:
		run.notice = "ENDLESS / ONE ATTEMPT / BOSS EVERY FIVE WAVES"


func _context_hint(key: String) -> String:
	match key:
		"home": return "HOME / PERSONAL BESTS / SETTINGS / SAVE AND TITLE"
		"route", "route_side": return "M / SCOUT THIS LAP AND CHECK ENEMY STRENGTH"
		"train": return "G / TRAIN YOUR PARTY WITH LESSONS FROM VICTORIES"
	return super(key)


func _route_label() -> String:
	return "ENDLESS / MAP"


func _arrival(n: int) -> String:
	if n > 5:
		return ""
	var role := Rules.class_of(Trail.FAMILIES[n + 1])
	return "%s JOINS W%02d" % [Rules.NAMES[role], n]


func _progress() -> void:
	var color := Color(Journey.COLOR[run.region])
	var step := Trail.step(run.wave)
	center(NAMES[run.region], 93, 51, color)
	center("WAVE %02d" % run.wave, 93, 67, LIGHT, 2)
	for i in Trail.LENGTH:
		var x := 26 + i * 27
		var ink := GOLD if i == 4 else MINT
		box(x, 91, 25, 5, ink if i < step else RIM)
		if i + 1 == step:
			box(x, 99, 25, 2, WHITE)
	var boss := Trail.boss(run.wave)
	panel(21, 108, 144, 71, PLUM, color)
	_foe(boss, Vector2(93, 134), 43)
	center(Book.profile(boss).name, 93, 163, GOLD)
	var n := run.wave + run.boss_in()
	center("BOSS NOW" if n == run.wave else "BOSS ON WAVE %02d" % n, 93, 187, LIGHT)
	center("LAP %d  /  BEST %d" % [Trail.lap(run.wave), (run as Endless).best()], 93, 206, MINT)
	_button("intel_side", Rect2i(21, 222, 144, 31), "F / ENEMY SCOUT")
	_button("train", Rect2i(16, 287, 154, 29), "TRAIN / " + _lesson_count(), JADE, MINT)
	center(_arrival(run.wave + 1) if run.wave < 5 else "ONE ATTEMPT", 93, 328, color)


func _map() -> void:
	panel(16, 10, 608, 340, PLUM, PAPER)
	label("ENDLESS", 35, 25, LIGHT, 2)
	label("LAP %d   /   SELECT A REGION TO SCOUT" % Trail.lap(run.wave), 158, 30, MINT)
	_button("back", Rect2i(525, 20, 79, 25), "< BACK")
	for z in 6:
		var y := 54 + 43 * z
		var color := Color(Journey.COLOR[z])
		var n := Trail.projected(run.wave, z)
		var boss := Trail.boss(n)
		var last := n + run.boss_in(n)
		panel(31, y, 576, 41, ACTIVE if z == run.region else DARK, color if z <= run.region else RIM)
		Land.preview(self, z, Rect2i(37, y + 6, 89, 28))
		label(NAMES[z], 134, y + 9, color)
		var status: String = ["AHEAD", "CURRENT", "CLEARED"][1 + signi(run.region - z)]
		label(status, 134, y + 24, LIGHT if z == run.region else MUTED)
		label("W%02d - %02d" % [last - 4, last], 233, y + 9, LIGHT)
		label("SCOUT W%02d" % n, 233, y + 24, MINT)
		_foe(boss, Vector2(339, y + 21), 34)
		label(Book.profile(boss).name, 365, y + 9, GOLD)
		label("BOSS W%02d" % last, 365, y + 24, LIGHT)
		label("HP  +%d%%" % (Trail.health_pct(n) - 100), 514, y + 9, LIGHT)
		label("HIT +%d%%" % (Trail.hit_pct(n) - 100), 514, y + 24, CORAL)
		_target("scout_row%d" % z, Rect2i(31, y, 576, 41))
	center("AFTER EACH BOSS / +6% BASE HP AND +3% BASE HIT / DEFEAT ENDS THE RUN", 320, 324, GOLD)


func _camp_menu() -> void:
	var current := run as Endless
	_window("ENDLESS", "%s  /  WAVE %02d  /  %s" % [
		Battle.MODES[run.difficulty], run.wave, NAMES[run.region]])
	_button("back", Rect2i(108, 93, 424, 32), "RESUME", JADE, MINT)
	center("PERSONAL BESTS   /   WAVES CLEARED", 320, 142, GOLD)
	for i in 3:
		var value := current.best() if i == run.difficulty else current.records[i]
		center("%s %d" % [Battle.MODES[i], value], 176 + i * 144, 162,
			MINT if i == run.difficulty else LIGHT)
	center("ONE ATTEMPT  /  NO HEIRLOOMS  /  NO LODGE RENOWN", 320, 185, MUTED)
	_button("route", Rect2i(108, 207, 207, 30), "LAP MAP")
	_button("settings", Rect2i(323, 207, 209, 30), "SETTINGS")
	_button("collection", Rect2i(108, 243, 207, 30), "J / FIELD GUIDE", DARK, GOLD)
	_button("title", Rect2i(323, 243, 209, 30), "SAVE AND TITLE", PANEL, GOLD, not save_error)
	_button("reset", Rect2i(108, 279, 424, 31), "RESTART ENDLESS...", RUBY, CORAL, not save_error)


func _lodge_report() -> void:
	var current := run as Endless
	var score := current.cleared()
	cut(93, 333, 454, 24, DARK)
	center("%s  /  %d CLEARED  /  BEST %d  /  %d BOSSES DOWN" % [
		Battle.MODES[run.difficulty], score, current.best(), score / Trail.LENGTH], 320, 341, MINT)


func _report() -> void:
	var current := run as Endless
	var fight := run.battle
	var won := fight.outcome == Battle.WIN
	var n := run.wave
	var title := "REGION CLEARED" if run.boss_in() == 0 else "WAVE CLEARED"
	_window(title if won else "RUN ENDED", "ENDLESS / %s / LAP %d / WAVE %02d" % [
		Battle.MODES[run.difficulty], Trail.lap(n), n])
	var survivors := fight.alive(fight.allies)
	var counts := [str(fight.defeated), "%d/%d" % [survivors, run.units.size()],
		"%.1fS" % (fight.tick * Battle.STEP)]
	for i in 3:
		_result_metric(108 + i * 143, 91, i, counts[i])
	if not won:
		center("TIME LIMIT" if survivors else "ALL ALLIES FELL", 320, 166, CORAL)
		center("%d WAVES CLEARED" % current.cleared(), 320, 190, LIGHT, 2)
		center("THE WATCH ENDS IN " + NAMES[run.region], 320, 222, GOLD)
		center("CHOOSE TITLE TO LEAVE OR START A NEW ATTEMPT.", 320, 250, LIGHT)
		_button("back", Rect2i(107, 280, 181, 34), "VIEW FIELD")
		_button("accept", Rect2i(303, 280, 230, 34), "NEW RUN...", JADE, MINT, not save_error)
		return
	_growth_report()
	var reward := run.wave_marks() + fight.traits.reward(fight)
	center("+1 LESSON   /   +%d MARKS" % reward, 320, 180, GOLD, 2)
	var upcoming := Trail.region(n + 1)
	panel(108, 205, 424, 60, DARK, Color(Journey.COLOR[upcoming]))
	Land.preview(self, upcoming, Rect2i(115, 213, 136, 43))
	center("NEXT / " + NAMES[upcoming], 391, 217, Color(Journey.COLOR[upcoming]))
	var info := "BOSS IN %d WAVES" % run.boss_in(n + 1)
	if run.boss_in(n + 1) == 1:
		info = "BOSS IN 1 WAVE"
	if upcoming != run.region:
		info = "LAP %d / +%d%% HP / +%d%% HIT" % [Trail.lap(n + 1),
			Trail.health_pct(n + 1) - 100, Trail.hit_pct(n + 1) - 100]
	elif n < 5:
		info = _arrival(n + 1) + (" / BOSS" if n == 4 else "")
	elif run.boss_in(n + 1) == 0:
		info = "BOSS / " + Book.profile(Trail.boss(n + 1)).name
	center(info, 391, 240, LIGHT)
	_footer("PREPARE WAVE %02d >" % (n + 1))


func _restart_prompt() -> void:
	_window("RESTART ENDLESS?", "%s  /  WAVE %02d" % [Battle.MODES[run.difficulty], run.wave])
	for i in 3:
		_portrait(Trail.FAMILIES[i], 0, Vector2(253 + 67 * i, 132), 2)
	center("START AT WAVE 1 WITH A FRESH PARTY?", 320, 186, LIGHT)
	center("THIS REPLACES YOUR ENDLESS RUN ON THE SAME DIFFICULTY.", 320, 211, CORAL)
	center("PERSONAL BESTS AND OTHER CAMPAIGNS STAY.", 320, 236, MINT)
	_footer("RESTART", not save_error)


func _accept() -> void:
	if modal == "report" and run.battle.outcome == Battle.LOSS:
		_show("reset")
		return
	super()
