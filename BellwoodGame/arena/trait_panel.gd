extends "res://arena/scout_panel.gd"
## Browsing and promotion are previews until the single confirmation action.
var badge_unit := 0
var badge_slot := 0
var badge_id := 1
var badge_index := 0
var promoting := false


func _browse_traits(id: int, slot := -1, promotion := false) -> void:
	badge_unit = id
	promoting = promotion
	var unit := team.get_unit(id)
	if slot < 0:
		slot = 0
		for i in unit.rank:
			if not unit.get("traits", {}).has(i):
				slot = i
				break
	_switch_badge_slot(unit, slot)


func _switch_badge_slot(unit: Dictionary, slot: int) -> void:
	badge_slot = slot
	var pair: Array = unit.get("traits", {}).get(slot, [])
	if pair:
		badge_id = pair[0]
		badge_index = pair[1]
		return
	badge_index = 0
	for id in range(1, Badges.CATALOG.size() + 1):
		if Badges.reason(unit, slot, id, 0, promoting).is_empty():
			badge_id = id
			break


func _badge_input(key: String) -> void:
	var unit := team.get_unit(badge_unit)
	if key.begins_with("socket_badge"):
		_switch_badge_slot(unit, key.trim_prefix("socket_badge").to_int())
	elif key.begins_with("badge_value"):
		badge_index = key.trim_prefix("badge_value").to_int()
	elif key.begins_with("badge_id"):
		badge_id = key.trim_prefix("badge_id").to_int()
		badge_index = 0
		for pair in unit.get("traits", {}).values():
			if pair[0] == badge_id:
				badge_index = pair[1]
	queue_redraw()


func _traits_panel() -> void:
	var unit := team.get_unit(badge_unit)
	var title := "PROMOTION" if promoting else "UNIT TRAITS"
	var title_name: String = Rules.card(unit).name
	if promoting:
		title_name = Rules.profile(unit.role, choice, unit.grade).name
	panel(14, 10, 612, 338, PLUM, PAPER)
	label(title, 31, 23, LIGHT, 2)
	_portrait(Rules.family_of(unit), choice if promoting else unit.form, Vector2(219, 32))
	label("U%02d  %s  /  %s" % [unit.id, title_name, Units.GRADES[unit.grade]], 246, 28, GOLD)
	_button("back", Rect2i(539, 18, 70, 26), "< BACK")
	_badge_slots(unit)
	_badge_grid(unit)
	_badge_details(unit)
	_badge_progress(unit)


func _badge_slots(unit: Dictionary) -> void:
	for slot in 3:
		var x := 30 + slot * 194
		var active := slot == badge_slot
		var pair: Array = unit.get("traits", {}).get(slot, [])
		var locked: bool = slot >= unit.rank + int(promoting)
		var text := "LOCKED" if locked else "CHOOSE TRAIT"
		var color := MUTED if locked else LIGHT
		panel(x, 53, 190, 44, ACTIVE if active else DARK, GOLD if active else RIM)
		if pair:
			var card: Dictionary = Badges.CATALOG[pair[0] - 1]
			text = card.name + " " + card.values[pair[1]]
			color = Badges.INKS[card.grade]
			_badge(pair[0], x + 9, 63)
		else:
			center("-" if locked else "+", x + 21, 67, color, 2)
		label(Badges.SLOTS[slot], x + 40, 62, MINT if active else MUTED)
		label(text, x + 40, 78, color)
		if not locked and not promoting:
			_target("socket_badge%d" % slot, Rect2i(x, 53, 190, 44))


func _badge_grid(unit: Dictionary) -> void:
	var equipped := Badges.values(unit)
	label("SHIELDS / 31", 32, 112, GOLD)
	label("DIM / UNAVAILABLE", 198, 112, MUTED)
	for i in Badges.CATALOG.size():
		var x := 30 + i % 8 * 35
		var y := 128 + floori(i / 8.0) * 37
		var current := i + 1 == badge_id
		var worn := equipped.has(i + 1)
		var ok := Badges.reason(unit, badge_slot, i + 1, 0, promoting).is_empty()
		var ink: Color = Badges.INKS[Badges.CATALOG[i].grade]
		panel(x, y, 34, 36, ACTIVE if current else JADE if worn else DARK,
			LIGHT if current else ink if ok or worn else RIM)
		_badge(i + 1, x + 5, y + 6)
		if worn:
			star(x + 22, y + 2, GOLD)
		elif not current and not ok:
			box(x + 2, y + 2, 30, 32, Color("#231e3290"))
		_target("badge_id%d" % (i + 1), Rect2i(x, y, 34, 36))
	label("COMMON", 34, 286, Badges.INKS[0])
	label("RARE", 100, 286, Badges.INKS[1])
	label("LEGEND", 146, 286, Badges.INKS[2])
	label("STAR / WORN", 228, 286, MINT)


func _badge_details(unit: Dictionary) -> void:
	var card: Dictionary = Badges.CATALOG[badge_id - 1]
	var ink: Color = Badges.INKS[card.grade]
	panel(319, 106, 290, 190, DARK, RIM)
	_badge(badge_id, 330, 117, 48)
	label(card.name, 388, 117, ink, 2)
	label("T%02d  /  %s  /  %s" % [badge_id, Badges.RARITIES[card.grade],
		card.source], 389, 140, ink)
	label("NORMAL TO RARE" if card.limited else "ALL UNIT GRADES", 389, 153, MUTED)
	label(Badges.TRIGGERS.get(badge_id, card.trigger), 332, 175, MINT)
	_lines(Badges.effect(badge_id, badge_index), 332, 191, 43, LIGHT)
	var why := Badges.reason(unit, badge_slot, badge_id, badge_index, promoting)
	if team.battle:
		why = "INSPECT ONLY / IN BATTLE"
	var prompt := "CHOOSE VALUE" if why.is_empty() else "PREVIEW VALUES"
	label("FIXED" if card.values.size() == 1 else prompt, 332, 237, GOLD)
	var width := 52 if card.values.size() > 1 else 120
	for i in card.values.size():
		var x: int = 331 + (width + 2) * i
		_button("badge_value%d" % i, Rect2i(x, 251, width, 31), card.values[i],
			ACTIVE if i == badge_index else PANEL, ink if i == badge_index else RIM)
	var action := "PROMOTE + LEARN" if promoting else "LEARN FOR THIS RUN"
	_button("accept", Rect2i(319, 303, 290, 31), action if why.is_empty() else why,
		JADE, MINT, why.is_empty())


func _badge_progress(unit: Dictionary) -> void:
	if promoting:
		var note := "AWAKENS" if Growth.level(unit) == 10 and unit.rank == 2 else "KEEPS XP"
		label("BASE AT LV %02d / %s" % [Growth.level(unit), note], 32, 306, GOLD)
		label(_stat_change(unit, choice), 32, 322, FOAM)
		return
	var bank := team.trait_bank
	var info := "CHOOSE ONCE PER SLOT / Z TO UNDO"
	var live = team.battle._roster[unit.id].badges if team.battle else null
	var saved := Badges.values(unit)
	if saved.has(badge_id) and Badges.number(badge_id, badge_index) == saved[badge_id]:
		info = "EQUIPPED / " + Badges.CATALOG[badge_id - 1].name
		match badge_id:
			10: info = "NOTCHES / %d OF 30" % (live.notches if live else unit.get("notches", 0))
			22: info = "CLEAN RINGS / %d OF 4" % (live.chimes if live else unit.get("chimes", 0))
			12:
				var count: int = live.copper if live else unit.get("copper", 0)
				var paid: int = live.copper_paid if live else unit.get("copper_paid", 0)
				info = "KILLS %d/%d   /   MARKS %d/2" % [count, saved[12], paid]
	if team.battle:
		bank = team.battle.traits.bank
		if not saved.has(badge_id):
			info = "VIEWING TRAITS / BATTLE FROZEN"
	var shots: int = unit.get("ration", 0)
	if live:
		shots = maxi(0, shots - team.battle._roster[unit.id].shots)
	label(info, 32, 306, LIGHT)
	label("SEED %d%% / CACHE %d / RATION %d / LEAF %s" % [bank.get("seed", 0),
		bank.get("cache", 0), shots, "USED" if bank.get("saved", false)
		else "OPEN"], 32, 322, MINT)
