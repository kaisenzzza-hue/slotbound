extends "res://arena/view.gd"
## The XP ribbon and the two evolution previews use the same base fighter as combat.
var growth_time := 1.0
var leveled: Array[int] = []
var celebration := 0.0


func _context_hint(key: String) -> String:
	if key == "growth":
		return "VIEW LEVELS / EVOLUTION STATS / AWAKENING"
	if key == "lock":
		return "K / PROTECT FROM DONATION AND RETIREMENT"
	return super(key)


func _field_tip(tip: String, active: bool) -> void:
	var hovering_ally := Rules.DEPLOY.has_point(pointer) and team.at(pointer, selected) > 0
	if selected <= 0 or dragging or aiming or hovering_ally or not team.get_unit(selected):
		super(tip, active)
		return
	var unit := team.get_unit(selected)
	var lv := Growth.level(unit)
	var locked: bool = unit.get("locked", false)
	var reward := "NEXT " + Growth.milestone(unit, lv + 1)
	if lv == 10:
		reward = Growth.GIFTS[unit.role] if Growth.awake(unit) else "NEED RANK 3"
	cut(224, 95, 207, 23, NIGHT)
	label("LV %02d" % lv, 232, 99, GOLD)
	_xp_bar(271, 100, 16, lv - 1)
	label(reward, 232, 109, FOAM if Growth.awake(unit) else IVORY)
	_button("growth", Rect2i(433, 95, 86, 24), "I / GROWTH", TEAL, FOAM)
	_button("lock", Rect2i(520, 95, 71, 24), "UNLOCK" if locked else "K LOCK",
		WINE if locked else PANEL, GOLD if locked else RIM)


func _xp_bar(x: int, y: int, step: int, xp: int) -> void:
	var fraction := 1.0 if reduced else clampf(growth_time * 2.0, 0, 1)
	for i in Growth.CAP:
		var left := x + step * i
		box(left, y, step - 2, 5, STROKE)
		if i < xp:
			var width := step - 2 if i < xp - 1 else roundi((step - 2) * fraction)
			if width > 0:
				box(left, y, width, 5, BRASS if xp == Growth.CAP else TEAL)
				box(left, y, width, 3, GOLD if xp == Growth.CAP else FOAM)


func _growth_screen() -> void:
	var unit := team.get_unit(selected)
	var lv := Growth.level(unit)
	var awake := Growth.awake(unit)
	var tint: Color = TINT[unit.role]
	panel(21, 13, 598, 334, PLUM, PAPER)
	cut(31, 23, 578, 50, NIGHT)
	_portrait(Rules.family_of(unit), unit.form, Vector2(58, 48))
	label(Rules.card(unit).name, 84, 30, tint, 2)
	label("U%02d / %s / RANK %d" % [unit.id, Rules.Roster.GRADES[unit.grade], unit.rank],
		85, 54, LIGHT)
	label("LEVEL %02d     %d/9 XP" % [lv, lv - 1], 285, 33, GOLD)
	_xp_bar(285, 53, 14, lv - 1)
	var locked: bool = unit.get("locked", false)
	_button("lock", Rect2i(430, 32, 82, 31), "UNLOCK" if locked else "LOCK UNIT",
		WINE if locked else PANEL, GOLD if locked else RIM)
	_button("back", Rect2i(518, 32, 81, 31), "< BACK")
	panel(32, 80, 211, 217, SLATE, RIM)
	label("WATCH RECORD", 47, 93, GOLD)
	for i in 10:
		var y := 113 + 17 * i
		if i + 1 == lv:
			cut(41, y - 4, 193, 15, TEAL)
		if i < lv:
			_diamond(52, y + 3, GOLD)
		else:
			box(51, y + 2, 3, 3, RIM)
		label("%02d" % (i + 1), 64, y, GOLD if i < lv else MUTED)
		label(Growth.milestone(unit, i + 1), 90, y, LIGHT if i < lv else MUTED)
	panel(251, 80, 357, 80, NIGHT.lerp(tint, 0.1), tint if awake else RIM)
	label(Growth.GIFTS[unit.role], 265, 93, tint, 2)
	label("AWAKE" if awake else "LV 10 + RANK 3", 493, 97, GOLD)
	_lines(Growth.EFFECTS[unit.role], 266, 118, 53, LIGHT)
	label("ONCE PER BATTLE", 266, 144, FOAM)
	_evolutions(unit)
	center("LOCKED / CAN MOVE AND PROMOTE. CANNOT DONATE OR RETIRE." if locked else
		"ONE XP PER VICTORY FOR EVERY DEPLOYED ALLY. FALLEN ALLIES COUNT.", 320, 307, IVORY)
	center("THE RECEIVER KEEPS ITS LEVEL. DONOR XP IS LOST.", 320, 324, MUTED)


func _evolutions(unit: Dictionary) -> void:
	var mastered: bool = unit.rank == 3
	panel(251, 167, 357, 130, SLATE, RIM)
	var title := "MASTERY" if mastered else "EVOLUTION"
	label(title + " / BASE STATS AT THIS LEVEL", 265, 179, GOLD)
	var forms := [1, 3] if unit.rank == 1 else [unit.form if mastered else unit.form + 1]
	for i in forms.size():
		var form: int = forms[i]
		var y := 201 + 46 * i
		var data := Rules.profile(unit.role, form, unit.grade)
		_portrait(Rules.family_of(unit), form, Vector2(279, y + 14))
		label(data.name + "  /  " + data.skill, 303, y, TINT[unit.role])
		label(_stat_change(unit, form), 303, y + 15, WHITE)
		if i == 0:
			box(265, y + 34, 327, 1, PANEL)
	if unit.rank > 1:
		var info := Rules.effect(unit.role, forms[0], unit.grade)
		_lines(info, 266, 242, 53, LIGHT)


func _stat_change(unit: Dictionary, form: int) -> String:
	var future := unit.duplicate(true)
	future.form = form
	future.rank = 3 if form in [FORM.A3, FORM.B3] else 2
	var a := Fighter.new(unit.id, unit.role, unit.pos, unit)
	var b := Fighter.new(unit.id, unit.role, unit.pos, future)
	if unit.form == form:
		return "%d HP   %.1f HIT   %.2fS   %d PX" % [a.max_hp, a.hit, a.interval, a.reach]
	return "HP %d>%d  HIT %.1f>%.1f  %.2f>%.2fS" % [
		a.max_hp, b.max_hp, a.hit, b.hit, a.interval, b.interval]


func _live_team() -> void:
	super()
	var fight := team.battle
	if fight.traits.rescue:
		return
	var last: Fighter
	for ally in fight.allies:
		if ally.gift_tick >= 0 and fight.tick - ally.gift_tick < 60 and (
				not last or ally.gift_tick > last.gift_tick):
			last = ally
	if last:
		cut(18, 253, 150, 14, NIGHT)
		center("U%02d / %s" % [last.id, Growth.GIFTS[last.role]], 93, 256, GOLD)


func _growth_report() -> void:
	var count := 0
	var awakened := 0
	for actor in team.battle.allies:
		if team.battle.result_xp(actor) > actor.xp:
			count += 1
			if actor.xp == Growth.CAP - 1 and actor.rank == 3:
				awakened += 1
	var message := "ALL UNITS AT MAX LEVEL"
	if count:
		message = "+1 XP   /   %d OF %d LEVELED UP" % [count, team.battle.allies.size()]
	if awakened:
		message += "   /   %d AWAKENED" % awakened
	center(message, 320, 158, FOAM if not awakened else GOLD)


func _celebrate_win() -> void:
	leveled.clear()
	if team.battle.outcome == Battle.WIN and not reduced:
		for a in team.battle.allies:
			if a.xp < team.battle.result_xp(a):
				leveled.append(a.id)
	celebration = 1.0 if leveled else 0.0


func _setup_field() -> void:
	super()
	if celebration <= 0 or reduced:
		return
	var age := floori(16 * (1.0 - celebration))
	for unit in team.units:
		if unit.id in leveled:
			_spray(unit.pos, GOLD, age, unit.id, 9)
			var y := maxi(118, roundi(unit.pos.y) - 32 - age)
			var text := "LV %d" % Growth.level(unit)
			if Growth.awake(unit):
				text = "AWAKE"
			cut(int(unit.pos.x) - 18, y, 36, 12, NIGHT, 2)
			center(text, int(unit.pos.x), y + 2, GOLD)
