extends "res://arena/growth_view.gd"
## Free-position preview and socket controls share the combat eligibility checks.
const Cores := preload("res://arena/core_catalog.gd")
const SIGILS := preload("res://art/watch-cores.png")

var core_slot := 0
var core_id := 0
var core_tab := 0
var test_ring := 1


func _icon(id: int, x: int, y: int, size_px := 24, tint := WHITE) -> void:
	draw_texture_rect_region(SIGILS, Rect2(x, y, size_px, size_px),
		Rect2(id % 8 * 24, (id >> 3) * 24, 24, 24), tint)


func _core_strip() -> void:
	var title := "CORES / C"
	if team.wave < 3:
		title = "CORES / W3"
	elif team.sockets[0] < 0 or (team.wave >= 7 and team.sockets[1] < 0):
		title = "PICK CORE"
	elif team.wave >= 11 and not team.replaced:
		title = "SWAP CORE"
	var team_view := team.units
	if (offer >= 0 or selected > 0) and team.room(pointer.round(), selected):
		team_view = team.units.duplicate(true)
		if offer >= 0 and team_view.size() < team.field_limit():
			team_view.append(Recruitment.recruit(offer, -1, pointer.round()))
		elif selected > 0:
			for u in team_view:
				if u.id == selected:
					u.pos = pointer.round()
	var group := Cores.suggested(team_view)
	_button("cores", Rect2i(223, 68, 80, 25), title, JADE, GOLD)
	if team.sockets[0] < 0:
		if team.wave >= 3:
			cut(307, 68, 163, 25, Color("#211e2be6"))
			center("CHOOSE A CORE TO EQUIP", 388, 77, IVORY)
		return
	for i in 2:
		var x := 308 + i * 142
		var id := team.sockets[i]
		cut(x, 68, 139, 25, Color("#211e2bed"))
		_target("socket%d" % i, Rect2i(x, 68, 139, 25))
		if id < 0:
			center("NEW SOCKET" if team.wave >= 7 else "NEXT AT WAVE 7", x + 69, 77, GOLD)
			continue
		var count := Cores.coverage(id, team_view, group)
		_icon(id, x + 3, 69, 24, WHITE if count else Color("#948997"))
		if hit(pointer) == "socket%d" % i:
			for u in team.units:
				if Cores.eligible(id, u, team.units, group):
					draw_arc(u.pos, 17, 0, TAU, 24, MINT, 2)
		var info: Dictionary = Cores.CATALOG[id]
		label(info.name, x + 31, 72, Gear.INKS[info.grade])
		var note := "%d ELIGIBLE" % count
		if info.family == 1:
			note += " / " + Cores.GROUPS[group]
		label(note, x + 31, 83, MINT if count else MUTED)


func _live_cores() -> void:
	var fight := team.battle
	var fx := fight.cores
	for i in fx.slots.size():
		var id: int = fx.slots[i]
		var x := 221 + 281 * i
		var fired := fx.fired.has(id)
		cut(x, 68, 94, 35, Color("#211e2bf9"))
		_icon(id, x + 3, 69, 20)
		label("FIRED" if fired else "WAITING", x + 29, 75, MINT if fired else MUTED)
		center(Cores.CATALOG[id].name, x + 47, 91, LIGHT)
	var boon := ""
	if fight.bonus.moth:
		boon = "MOTH SCOUT"
	if fight.bonus.haste > 0:
		boon += "  +20% SPEED"
	if fight.bonus.reach:
		boon += "  +60 REACH"
	if fight.bonus.guard:
		boon += "  GUARD X%d" % fight.bonus.guard
	if fight.bonus.boss:
		boon += "  +30% BOSS"
	if not boon.is_empty():
		cut(310, 109, 196, 13, Color("#211e2be6"))
		center(boon.strip_edges(), 408, 112, GOLD)


func _filtered() -> Array[int]:
	var picks: Array[int] = []
	for i in Cores.CATALOG.size():
		var data: Dictionary = Cores.CATALOG[i]
		if data.family == core_tab or data.grade + 3 == core_tab:
			picks.append(i)
	return picks


func _pick_slot(slot: int) -> void:
	core_slot = slot
	var equipped := team.sockets[slot]
	if equipped >= 0:
		core_id = equipped
		core_tab = Cores.CATALOG[core_id].family
	else:
		core_tab = 0
		if slot == 1 and team.sockets[0] >= 0 and Cores.CATALOG[team.sockets[0]].family == 0:
			core_tab = 1
		core_id = _filtered()[0]


func _core_input(key: String) -> void:
	if key.begins_with("socket"):
		_pick_slot(key.trim_prefix("socket").to_int())
	elif key.begins_with("filter"):
		core_tab = key.trim_prefix("filter").to_int()
		core_id = _filtered()[0]
	elif key.begins_with("sigil"):
		core_id = key.trim_prefix("sigil").to_int()
	elif key.begins_with("try"):
		test_ring = key.trim_prefix("try").to_int()
	targets.clear()
	focus_key = ""


func _core_panel() -> void:
	panel(26, 9, 588, 342, PLUM, PAPER)
	label("CORES", 45, 25, GOLD, 2)
	label("TWO FAMILIES / SWAP W11", 118, 29, LIGHT)
	for i in 2:
		var id := team.sockets[i]
		var value := "WAVE %d" % Cores.OPEN[i] if team.wave < Cores.OPEN[i] else "EMPTY"
		if id >= 0:
			value = Cores.CATALOG[id].name
		_button("socket%d" % i, Rect2i(270 + i * 167, 19, 160, 27),
			"%d / %s" % [i + 1, value], JADE if i == core_slot else PANEL,
			GOLD if i == core_slot else RIM)
	for i in Cores.FILTERS.size():
		_button("filter%d" % i, Rect2i(42 + i * 80, 53, 77, 22), Cores.FILTERS[i],
			ACTIVE if i == core_tab else PANEL, GOLD if i == core_tab else RIM)
	var picks := _filtered()
	cut(41, 82, 211, 194, DARK)
	for i in picks.size():
		var id := picks[i]
		var data: Dictionary = Cores.CATALOG[id]
		var x := 43 + i % 4 * 52
		var y := 83 + (i >> 2) * 48
		var edge: Color = Gear.INKS[data.grade]
		panel(x, y, 49, 46, ACTIVE if id == core_id else PANEL, edge)
		_icon(id, x + 12, y + 4)
		center("%02d" % (id + 1), x + 24, y + 32, edge)
		if id == core_id:
			draw_rect(Rect2(x + 3, y + 3, 43, 40), WHITE, false, 1)
		if id in team.sockets:
			star(x + 36, y + 3, GOLD)
		_target("sigil%d" % id, Rect2i(x, y, 49, 46))
	_core_detail()
	center("FIRST PAID MISS WITH A QUALIFYING CORE / NEXT PULL FREE THIS WAVE", 320, 286, GOLD)
	_button("back", Rect2i(43, 303, 207, 34), "< BACK")
	var block := team.core_block(core_slot, core_id)
	var text := "SWAP" if team.sockets[core_slot] >= 0 else "EQUIP"
	text += " IN SOCKET %d" % (core_slot + 1)
	_button("accept", Rect2i(263, 303, 336, 34), text if block.is_empty() else block,
		JADE, MINT, block.is_empty())


func _core_detail() -> void:
	var data: Dictionary = Cores.CATALOG[core_id]
	var color: Color = Gear.INKS[data.grade]
	panel(263, 82, 336, 194, DARK, RIM)
	var eligible := Cores.coverage(core_id, team.units, test_ring)
	_icon(core_id, 274, 90, 48, WHITE if eligible else Color("#948997"))
	label(data.name, 333, 93, LIGHT, 2)
	label(Cores.GRADES[data.grade] + " / " + Cores.FAMILIES[data.family], 333, 115, color)
	label(data.stat, 333, 129, GOLD)
	_lines(Cores.FIELD[core_id], 278, 146, 50, LIGHT)
	box(275, 184, 312, 1, RIM)
	var total := 0
	for x in 3:
		for y in 3:
			box(276 + 50 * x, 196 + 22 * y, 49, 21, JADE if x == test_ring else PLUM)
	for u in team.units:
		var ok := Cores.eligible(core_id, u, team.units, test_ring)
		total += int(ok)
		var p: Vector2 = (u.pos - Rules.DEPLOY.position) / Rules.DEPLOY.size
		var x := 276 + roundi(p.x * 149)
		var y := 196 + roundi(p.y * 65)
		box(x - 4, y - 4, 9, 9, INK)
		box(x - 3, y - 3, 7, 7, MINT if ok else RIM)
	center("MINT / %d ELIGIBLE" % total if total else "NONE IN POSITION", 509, 194,
		MINT if total else CORAL)
	center("PREVIEW RING GROUP", 509, 208, LIGHT)
	for i in 3:
		_button("try%d" % i, Rect2i(434 + i * 52, 221, 49, 22), Cores.GROUPS[i],
			JADE if test_ring == i else PANEL, MINT if test_ring == i else RIM)
	center("ROW ACROSS / GROUP DOWN", 509, 250, MUTED)
	center("FULL MEANS 3 OR MORE", 509, 262, MUTED)
