extends "res://ui/study_surface.gd"
## Inspect an imprint, a personal trait or a road threat. All values are sample data.

const PICK := 100
const LEVEL := 300
const SOURCE_NAMES := ["BOW", "PIKE", "WARD", "SPARK", "TIDE", "BELL"]
const INITIAL_TRAITS: Array[int] = [0, 12, 29]
const INITIAL_VALUES: Array[int] = [2, 2, 2]

var imprint_id := 0
var imprint_level := 0
var u1_mark := 0
var u1_level := 0
var enemy_id := 0
var bosses_only := false
var u1_traits: Array[int] = INITIAL_TRAITS.duplicate()
var u1_values: Array[int] = INITIAL_VALUES.duplicate()
var trait_id := 0
var trait_value := 2
var trait_filter := 0
var trait_slot := 0


func reset_traits() -> void:
	u1_traits.assign(INITIAL_TRAITS)
	u1_values.assign(INITIAL_VALUES)
	inspect_trait_slot(0)


func inspect_trait_slot(index: int) -> void:
	trait_filter = 0
	inspect_trait(u1_traits[index])


func inspect_trait(index: int) -> void:
	trait_id = index
	var existing := u1_traits.find(index)
	if existing >= 0:
		trait_slot = existing
		trait_value = u1_values[existing]
		return
	trait_value = 0
	match Traits.CATALOG[index].source:
		"RECRUIT":
			trait_slot = 0
		"PROMOTION":
			trait_slot = maxi(1, trait_slot)


func select_trait_tab(index: int) -> void:
	if index >= 4:
		trait_slot = index - 4
		return
	trait_filter = index
	if index == 0 or Traits.CATALOG[trait_id].grade == index - 1:
		return
	for i in Traits.CATALOG.size():
		if Traits.CATALOG[i].grade == index - 1:
			inspect_trait(i)
			break


func trait_warning() -> String:
	var existing := u1_traits.find(trait_id)
	if existing >= 0 and existing != trait_slot:
		return "ALREADY AT " + Traits.SLOTS[existing]
	var origin: String = Traits.CATALOG[trait_id].source
	if origin == "RECRUIT" and trait_slot != 0:
		return "RECRUIT ONLY"
	if origin == "PROMOTION" and trait_slot == 0:
		return "RANK 2 OR RANK 3 ONLY"
	return ""


func _traits(tab: int) -> void:
	for i in 4:
		var caption: String = "ALL" if i == 0 else Traits.RARITIES[i - 1]
		study_link(Rect2i(47 + i * 66, 70, 63, 21), caption, tab + i, trait_filter == i)
	var count := 0
	for i in Traits.CATALOG.size():
		if trait_filter > 0 and Traits.CATALOG[i].grade != trait_filter - 1:
			continue
		var x := 47 + 33 * (count % 8)
		var y := 97 + 33 * floori(count / 8.0)
		var chosen := i == trait_id
		panel(x, y, 30, 30, ACTIVE if chosen else PANEL, WHITE if chosen else RIM)
		trait_icon(i, x + 3, y + 3)
		if i in u1_traits:
			star(x + 21, y + 1)
		target(x, y, 30, 30, PICK + i)
		count += 1
	label("U1 / NORMAL BOW / SELECT SLOT", 48, 233, LIGHT)
	label("%d/31" % count, 275, 233, GOLD)
	for i in 3:
		var x := 47 + 88 * i
		var entry: Dictionary = Traits.CATALOG[u1_traits[i]]
		var chosen := i == trait_slot
		panel(x, 246, 85, 44, ACTIVE if chosen else DARK, GOLD if chosen else RIM)
		center(Traits.SLOTS[i], x + 42, 252, LIGHT)
		trait_icon(u1_traits[i], x + 5, 262)
		center(entry["values"][u1_values[i]], x + 55, 271, WHITE)
		target(x, 246, 85, 44, tab + 4 + i)
	_trait_details()


func _trait_details() -> void:
	var entry: Dictionary = Traits.CATALOG[trait_id]
	var ink: Color = Traits.INKS[entry.grade]
	var value: String = entry["values"][trait_value]
	panel(317, 70, 276, 220, DARK, RIM)
	trait_icon(trait_id, 326, 78, 2)
	label(entry.name, 382, 81, WHITE, 2)
	var origin: String = "ANY STAGE" if entry.source == "EITHER" else entry.source + " ONLY"
	label("T%02d / %s / %s" % [trait_id + 1, Traits.RARITIES[entry.grade], origin], 382, 102, ink)
	label("NORMAL TO RARE" if entry.limited else "ALL UNIT GRADES", 382, 115, MUTED)
	box(329, 132, 252, 1, RIM)
	label(entry.stat + "  " + value, 330, 141, GOLD)
	label(entry.trigger, 330, 155, MINT)
	for line in entry.effect.size():
		var words: String = entry.effect[line]
		label(words.replace("@", value), 330, 170 + line * 12, LIGHT)
	if entry["values"].size() == 1:
		cut(329, 218, 252, 24, PANEL)
		center("FIXED VALUE  /  " + value, 455, 226, ink)
	else:
		for i in entry["values"].size():
			var rect := Rect2i(329 + 51 * i, 218, 48, 24)
			study_link(rect, entry["values"][i], LEVEL + i, i == trait_value)
	box(329, 251, 252, 1, RIM)
	var warning := trait_warning()
	var slot: String = "U1 / " + Traits.SLOTS[trait_slot]
	if not warning.is_empty():
		center(warning, 455, 267, CORAL)
	elif u1_traits[trait_slot] == trait_id and u1_values[trait_slot] == trait_value:
		center(slot + "  /  CURRENT SAMPLE", 455, 267, MINT)
	else:
		center(slot + "  /  REPLACE " + Traits.CATALOG[u1_traits[trait_slot]].name, 455, 267, GOLD)


func _imprints() -> void:
	for i in SOURCE_NAMES.size():
		center(SOURCE_NAMES[i], 123 + 32 * i, 77, MUTED)
	for row in 6:
		var grade: int = Roster.SPECIAL if row == 5 else row
		var y := 92 + 33 * row
		label(Roster.GRADES[grade], 48, y + 11, Roster.COLORS[grade])
		grade_line(grade, 48, y + 22, 49)
	for i in Marks.CATALOG.size():
		var x := 108 + 32 * (i % 6)
		var y := 92 + 33 * floori(i / 6.0)
		var chosen := i == imprint_id
		panel(x, y, 30, 30, ACTIVE if chosen else PANEL, WHITE if chosen else RIM)
		imprint_icon(i, x + 3, y + 3)
		if i == u1_mark:
			star(x + 21, y + 1, GOLD)
		target(x, y, 30, 30, PICK + i)
	label("MOTH  /  31 IMPRINTS", 147, 268, MUTED)
	_imprint_details()


func _imprint_details() -> void:
	var mark: Dictionary = Marks.CATALOG[imprint_id]
	var ink: Color = Roster.COLORS[mark.grade]
	var value: String = mark.levels[imprint_level]
	panel(306, 71, 286, 219, DARK, RIM)
	imprint_icon(imprint_id, 317, 80, 2)
	label(mark.name, 373, 85, LIGHT, 2)
	label("%s / %s" % [Roster.GRADES[mark.grade], mark.source], 373, 108, ink)
	grade_line(mark.grade, 373, 121, 201)
	label(mark.stat + "  " + value, 319, 137, GOLD)
	label(mark.trigger, 319, 151, MINT)
	for line in mark.effect.size():
		var words: String = mark.effect[line]
		label(words.replace("@", value), 319, 167 + 11 * line, WHITE)
	for i in Marks.LEVELS.size():
		var x := 317 + 53 * i
		var chosen := i == imprint_level
		panel(x, 206, 51, 40, ACTIVE if chosen else PANEL, ink if chosen else RIM)
		center(Marks.LEVELS[i], x + 25, 214, WHITE)
		var reading: String = mark.levels[i]
		center(reading.trim_suffix(" TILES"), x + 25, 229, GOLD if chosen else LIGHT)
		target(x, 206, 51, 40, LEVEL + i)
	box(318, 254, 262, 1, RIM)
	if u1_mark < 0:
		label("U1 / EMPTY IMPRINT SLOT", 320, 266, MUTED)
	else:
		imprint_icon(u1_mark, 317, 257)
		label("U1 / %s %s" % [Marks.CATALOG[u1_mark].name, Marks.LEVELS[u1_level]],
			348, 266, MINT)


func inspect_enemy(id: int) -> void:
	enemy_id = id
	bosses_only = false


func enemy_tab() -> int:
	return Foes.REGIONS.size() if bosses_only else Foes.CATALOG[enemy_id].region


func select_enemy_tab(index: int) -> void:
	# Retain the selected boss when moving between its region and the boss list.
	var current: Dictionary = Foes.CATALOG[enemy_id]
	bosses_only = index == Foes.REGIONS.size()
	if bosses_only and current.boss:
		return
	if not bosses_only and current.region == index:
		return
	for i in Foes.CATALOG.size():
		var entry: Dictionary = Foes.CATALOG[i]
		if bosses_only:
			if entry.region == current.region and entry.boss:
				enemy_id = i
				return
		elif entry.region == index:
			enemy_id = i
			return


func _bestiary() -> void:
	var region: int = Foes.CATALOG[enemy_id].region
	var ordinary := 0
	var bosses := 0
	# Four regional columns with a dedicated boss row, or five columns for all 18.
	var columns := 5 if bosses_only else 4
	var step := 41 if bosses_only else 51
	for i in Foes.CATALOG.size():
		var entry: Dictionary = Foes.CATALOG[i]
		if bosses_only and not entry.boss:
			continue
		if not bosses_only and entry.region != region:
			continue
		var slot := ordinary
		if entry.boss:
			slot = bosses if bosses_only else bosses + 12
			bosses += 1
		else:
			ordinary += 1
		var x := 47 + step * (slot % columns)
		var y := 95 + 49 * floori(float(slot) / columns)
		var chosen := i == enemy_id
		var rim := GOLD if entry.boss else RIM
		var mid := x + ((step - 3) >> 1)
		panel(x, y, step - 3, 45, ACTIVE if chosen else PANEL, WHITE if chosen else rim)
		enemy_sprite(i, mid - 16, y + 1)
		center("E%d" % (i + 1), mid, y + 33, GOLD if entry.boss else LIGHT)
		target(x, y, step - 3, 45, PICK + i)
	var cx := 211 if bosses_only else 224
	center("%d" % (ordinary + bosses), cx, 248, GOLD, 2)
	center("BOSSES" if bosses_only else "TOTAL", cx, 268, MUTED)
	_enemy_details()


func _enemy_details() -> void:
	var foe: Dictionary = Foes.CATALOG[enemy_id]
	var ink := GOLD if foe.boss else CORAL
	panel(255, 95, 337, 194, DARK, RIM)
	panel(264, 101, 66, 66, PANEL, ink)
	enemy_sprite(enemy_id, 265, 102, 2)
	label(foe.name, 339, 104, LIGHT, 2)
	var kind: String = "BOSS" if foe.boss else foe.scope
	label("E%d / %s / %s / %s" % [enemy_id + 1, Foes.REGIONS[foe.region],
		foe.role, kind], 339, 124, ink)
	label("%d HP   /   %d%% ARMOR" % [foe.hp, foe.armor], 339, 137, WHITE)
	var cost: String = "FATAL" if foe.boss else foe.loss + " HP"
	label("%.2f TILES/S   /   GATE %s" % [foe.speed, cost], 339, 150, LIGHT)
	label("WAVES", 269, 174, MUTED)
	for wave in range(1, 13):
		var x := 315 + 22 * (wave - 1)
		var present: bool = wave in foe.waves
		cut(x, 169, 20, 16, ACTIVE if present else PANEL, 2)
		center(str(wave), x + 10, 174, WHITE if present else MUTED)
		if present:
			box(x + 3, 184, 14, 2, ink)
	label("SKILL / " + foe.skill, 269, 193, GOLD)
	for i in foe.rule.size():
		label(foe.rule[i], 269, 205 + 11 * i, WHITE)
	box(269, 239, 308, 1, RIM)
	label("COUNTER", 269, 245, MINT)
	for i in foe.counter.size():
		label(foe.counter[i], 269, 256 + 11 * i, LIGHT)
