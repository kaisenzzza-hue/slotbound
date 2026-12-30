extends "res://arena/core_panel.gd"
## The same family index selects the atlas column, profile and reel symbol.
const Units := preload("res://game/unit_roster.gd")
const Marks := preload("res://game/imprint_catalog.gd")


func _rank() -> void:
	var grade := Rules.grade_of(branch_class)
	var role := Rules.class_of(branch_class)
	var color: Color = Units.COLORS[grade]
	panel(23, 12, 594, 336, PLUM, PAPER)
	label("WATCH ROSTER", 42, 25, LIGHT, 2)
	label("43 FAMILIES / 215 FORMS", 274, 30, MUTED)
	_button("back", Rect2i(516, 21, 86, 24), "< BACK")
	for i in 8:
		var x := 36 + i * 71
		var open: bool = team.wave >= Recruitment.OPEN[i]
		_button("grade%d" % i, Rect2i(x, 53, 68, 28), Units.GRADES[i],
			ACTIVE if grade == i else PANEL, Units.COLORS[i])
		var note := "OPEN" if open else "WAVE %d" % Recruitment.OPEN[i]
		center("ON REEL" if i == team.reel_grade else note, x + 34, 86, MINT if open else MUTED)
	for i in (1 if grade == 7 else 6):
		var index := Units.column(i, grade)
		var y := 104 + i * 38
		panel(35, y, 123, 36, JADE if branch_class == index else DARK, color)
		_portrait(index, 0, Vector2(55, y + 18))
		label(Rules.NAMES[Rules.class_of(index)], 75, y + 7, GOLD)
		label(Units.FAMILIES[index][0].name, 75, y + 21, LIGHT)
		_target("family%d" % index, Rect2i(35, y, 123, 36))
	if grade == 7:
		_lines("SPECIAL REELS INCLUDE MOTH AND TWO RANDOM NORMAL FAMILIES.", 45, 157, 17)
	for i in 5:
		var x := 167 + 87 * i
		var info: Dictionary = Units.FAMILIES[branch_class][i]
		panel(x, 104, 84, 73, ACTIVE if i == branch_form else DARK, color)
		center(["BASE", "A2", "A3", "B2", "B3"][i], x + 42, 111, GOLD)
		_portrait(branch_class, i, Vector2(x + 42, 138))
		center(info.name, x + 42, 160, LIGHT)
		_target("form%d" % i, Rect2i(x, 104, 84, 73))
	_profile(grade, role)
	var text: String = "USE " + Units.GRADES[grade] + " REEL"
	if team.battle:
		text = "IN BATTLE"
	elif team.wave < Recruitment.OPEN[grade]:
		text = "UNLOCKS WAVE %d" % Recruitment.OPEN[grade]
	elif grade == team.reel_grade:
		text = "ACTIVE REEL"
	_button("accept", Rect2i(166, 297, 239, 32), text, JADE, GOLD,
		not team.battle and team.wave >= Recruitment.OPEN[grade] and grade != team.reel_grade)
	center("GRADE ONLY / RANDOM FAMILY", 505, 302, MINT)
	center("MATCH FAMILY AND RANK", 505, 317, MUTED)


func _profile(grade: int, role: int) -> void:
	var info := Rules.profile(role, branch_form, grade)
	panel(166, 182, 433, 108, DARK, RIM)
	label(info.skill, 179, 193, GOLD)
	label(Units.timing(info), 340, 193, BLUE)
	var rank: int = [1, 2, 3, 2, 3][branch_form]
	label("%d HP" % Rules.health(role, rank), 421, 193, LIGHT)
	label("%.1f DPS" % (info.hit / info.interval), 511, 193, MINT)
	var reach := Rules.reach(role, branch_form, grade)
	label(Units.stats(info) + " / %d PX" % reach, 179, 209, LIGHT)
	label("MOVE %d PX/S" % Rules.PACE[role], 493, 209, BLUE)
	_lines(Rules.effect(role, branch_form, grade), 179, 224, 66, WHITE)
	var id := Marks.family_mark(role, grade)
	_seal(id, 176, 252)
	label("GIVES " + Marks.CATALOG[id].name, 205, 260, Units.COLORS[grade])
	label("%d SLOTS" % Marks.SLOTS[grade], 408, 260, LIGHT)
	_button("source", Rect2i(478, 251, 109, 26), "VIEW IMPRINT")


func _marks_panel() -> void:
	var replacing_slot := modal == "replace"
	var u := team.get_unit(recipient if replacing_slot else selected)
	var source_only := modal == "source"
	var marks := {} if source_only else Rules.inherited(u)
	var ids := marks.keys()
	var source := Marks.family_mark(Rules.class_of(branch_class), Rules.grade_of(branch_class))
	if not source_only:
		source = Rules.source(u)
	if not replacing_slot and not ids.has(source):
		ids.append(source)
	if shown_seal not in ids:
		shown_seal = ids[0]
	panel(62, 29, 516, 303, PLUM, PAPER)
	center("REPLACE IMPRINT" if replacing_slot else "IMPRINTS", 320, 46, GOLD, 2)
	var hint := "SOURCE SEAL IS GIVEN TO THE RECEIVER ON ABSORB"
	if replacing_slot:
		hint = "PICK THE SEAL TO REMOVE / CONFIRM ON THE NEXT SCREEN"
	center(hint, 320, 71, MUTED)
	for i in ids.size():
		var id: int = ids[i]
		var row := 90 + 31 * i
		panel(74, row, 170, 30, JADE if id == shown_seal else DARK, RIM)
		_seal(id, 77, row + 3)
		label(Marks.CATALOG[id].name, 106, row + 6, LIGHT)
		var note := "SOURCE"
		if marks.has(id):
			note = "HELD " + Rules.LEVELS[marks[id]] + (" / SOURCE" if source == id else "")
		label(note, 106, row + 17, MINT)
		_target("seal%d" % id, Rect2i(74, row, 170, 30))
	var record: Dictionary = Marks.CATALOG[shown_seal]
	var level: int = marks.get(shown_seal, 1)
	panel(253, 90, 309, 183, DARK, RIM)
	_seal(shown_seal, 266, 102)
	label(record.name + " " + Rules.LEVELS[level], 300, 105, GOLD)
	label(Units.GRADES[record.grade] + " / " + record.source, 300, 119, LIGHT)
	label(Rules.seal_trigger(shown_seal), 266, 143, BLUE)
	_lines(Rules.seal_info(shown_seal, level), 266, 159, 46, LIGHT)
	for i in 5:
		var x := 264 + 57 * i
		center(Rules.LEVELS[i + 1], x + 28, 224, MINT if level == i + 1 else MUTED)
		center(record.levels[i].replace(" TILES", "T"), x + 28, 243, GOLD)
	_button("back", Rect2i(77, 284, 166, 32), "< BACK")
	if replacing_slot:
		_button("replace_seal", Rect2i(253, 284, 309, 32), "REPLACE " + record.name, RUBY, GOLD)
	else:
		center("REPEAT TO LEVEL UP / MAX V", 407, 297, MUTED)
