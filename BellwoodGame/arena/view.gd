extends "res://arena/watch_skin.gd"
## Draw the open clearing, roster, HUD and action strip on the native pixel grid.

const Rules := preload("res://arena/rules.gd")
const Recruitment := preload("res://arena/recruitment.gd")
const SPIN_TIME := 0.82
const Company := preload("res://arena/company.gd")
const Battle := preload("res://arena/battle.gd")
const Fighter := preload("res://arena/fighter.gd")
const Growth := preload("res://arena/growth.gd")
const Book := preload("res://game/wave_book.gd")
const Kit := preload("res://arena/equipment.gd")
const Gear := preload("res://ui/item_catalog.gd")
const ROLE := Rules.Role
const FORM := Rules.FORM
const Land := preload("res://arena/landscape.gd")
const UNITS := preload("res://art/watch-215.png")
const FOES := preload("res://art/watch-bestiary.png")
const SEALS := preload("res://art/watch-imprints.png")
const Badges := preload("res://arena/traits.gd")
const SHIELDS := preload("res://art/watch-traits.png")
const ITEMS := preload("res://art/watch-items.png")
const STALL := preload("res://art/stall.png")
const CAMP := preload("res://art/camp.png")
const JADE := Color("#305c50")
const RUBY := Color("#783e51")
const PLUM := Color("#392d42")
const WOOD := Color("#513545")
const COPPER := Color("#ac7867")
const SHADOW := Color("#27203677")

var team := Company.new()
var modal := ""
var selected := -1
var offer := -1
var spin_left := 0.0
var last_price := 1
var reserve_index := 0
var donor := -1
var recipient := -1
var choice := -2
var branch_class := 0
var branch_form := 0
var replacing := -1
var shown_seal := -1
var save_error := false
var item := 0
var wearer := 1
var shop_note := ""
var selling := false
var pointer := Vector2(-1, -1)
var held := ""
var dragging := false
var focus_key := ""
var targets: Dictionary[String, Rect2i] = {}
var keyboard := false
var aiming := false
var pulse := 0.0
var last_point := Vector2.ZERO


func _target(key: String, rect: Rect2i) -> void:
	targets[key] = rect


func hit(point: Vector2) -> String:
	for key in targets:
		if Rect2(targets[key]).has_point(point):
			return key
	return ""


func _button(key: String, rect: Rect2i, text: String, fill := PANEL, edge := RIM,
		enabled := true, zoom := 1) -> void:
	var mid := rect.get_center()
	var pressed := enabled and key == held
	var face := TEAL if fill == JADE else fill
	_keycap(rect, (ACTIVE if pressed else face) if enabled else DARK, edge if enabled else RIM,
		pressed)
	var compact := zoom == 2 and text.length() * 12 > rect.size.x - 10
	var size_px := 1 if compact else zoom
	var badge := ""
	if key == "pull" and enabled:
		badge = "pack"
	elif key == "main" and text in ["FIGHT", "PAUSE", "RESUME"]:
		badge = "pause" if text == "PAUSE" else "play"
	elif key == "resume":
		badge = "play"
	elif key in ["new", "continue"] and enabled:
		badge = "play"
	elif key == "tutorial":
		badge = "shield"
	elif key == "settings":
		badge = "gear"
	elif key == "collection":
		badge = "book"
	var offset := 0
	if badge and text.length() * 6 * size_px + 38 <= rect.size.x:
		offset = 10
		_symbol(badge, mid.x - text.length() * 3 * size_px - 6, mid.y - 1 + int(pressed),
			GOLD if enabled else MUTED)
	center(text, mid.x + offset, mid.y - size_px * 4 + int(pressed),
		LIGHT if enabled else MUTED, size_px)
	if enabled:
		_target(key, rect)


func _focus_trim() -> void:
	var key := focus_key if keyboard else hit(pointer)
	if not targets.has(key) or dragging or aiming or spin_left > 0:
		return
	var rect := targets[key].grow(-1)
	if keyboard:
		draw_rect(Rect2(rect.grow(-1)), NIGHT, false, 2)
		draw_rect(Rect2(rect), GOLD, false, 1)
	_corners(rect, WHITE if keyboard else IVORY, 2)


func _hint_line() -> void:
	if dragging or aiming or spin_left > 0 or modal not in ["", "shop"]:
		return
	var key := focus_key if keyboard else hit(pointer)
	if not targets.has(key):
		return
	var text := _action_hint(key)
	if text.is_empty():
		return
	box(212, 346, 393, 14, NIGHT)
	center(text, 408, 349, IVORY)


func _action_hint(key: String) -> String:
	if key.begins_with("item") or key.begins_with("stock"):
		var id := key.trim_prefix("item").trim_prefix("stock").to_int()
		var gear: Dictionary = Gear.CATALOG[id]
		var owner := team.owner(id)
		var note := "1 MARK" if Kit.cost(id) == 1 else "%d MARKS" % Kit.cost(id)
		if owner >= 0:
			note = ("POUCH" if owner == 0 else "U%02d" % owner) + " / LV %d" % team.level(id)
		return "%s / %s / %s" % [gear.name, Gear.RARITIES[gear.grade], note]
	if key.begins_with("slot"):
		var u := team.get_unit(selected)
		var index := key.right(1).to_int()
		if u and index < u.gear.size():
			return _action_hint("item%d" % u.gear[index])
		return "EMPTY EQUIPMENT SLOT / OPEN SHOP AND POUCH"
	if key.begins_with("ring"):
		return "RING FOR THE %s GROUP / ONCE THIS WAVE" % Company.Cores.GROUPS[key.right(1).to_int()]
	return _context_hint(key)


func _context_hint(key: String) -> String:
	if key.begins_with("study"):
		var id := key.trim_prefix("study").to_int()
		for a in team.battle.allies:
			if a.id == id:
				return "U%02d %s / %d OF %d HP / %.1f DMG / %.1f HEAL" % [
					id, a.name, ceili(a.hp), a.max_hp, a.damage, a.healing]
	if key.begins_with("inspect_"):
		var foe := Book.profile(key.get_slice("_", 1).to_int())
		return "%s / %s / OPEN ENEMY SCOUT" % [foe.name, foe.skill]
	var tip := ""
	match key:
		"home": tip = "HOME / LODGE / SETTINGS / SAVE AND TITLE"
		"rank":
			if team.last_wave() != Book.LAST:
				tip = "PARTY STATS" if team.battle else "G / TRAIN AT CAMP"
			else:
				tip = "G / BROWSE UNIT FORMS AND PROMOTION PATHS"
		"intel", "wave_info": tip = "F / SCOUT ENEMIES AND ARRIVAL TIMES"
		"stats": tip = "PARTY STATS" if team.battle else "F / SCOUT THIS WAVE"
		"unit": tip = "PARTY STATS" if team.battle else "U / SELECT THE NEXT ALLY"
		"shop": tip = "INSPECT EQUIPMENT / TRADE IN PLANNING" if team.battle else (
			"SHOP / BUY AND UPGRADE WITH MARKS")
		"field": tip = "RETURN TO THE FIELD" if modal == "shop" or selected >= 0 else ""
		"traits": tip = "B / INSPECT OR LEARN A TRAIT"
		"grades": tip = "CHOOSE A GRADE AND INSPECT AVAILABLE UNITS"
		"cores": tip = "C / CHECK CONDITIONS AND MANAGE CORE SOCKETS"
		"fate": tip = "T / VIEW CHAPTER OBJECTIVES"
		"refresh": tip = "REPLACE FIVE OFFERS / OWNED ITEMS AND LEVELS STAY"
		"undo": tip = "Z / UNDO THE LAST PLANNING ACTION"
		"speed": tip = "X / SWITCH BETWEEN 1X AND 2X"
		"pull": tip = "S / THREE ALIKE ON ANY ROW / COLUMN / DIAGONAL"
		"main":
			if modal == "shop":
				tip = "ESC / RETURN TO THE FIELD"
			elif not team.battle:
				tip = "R / START WAVE %02d / FORMATION LOCKS DURING BATTLE" % team.wave
			else:
				tip = "P / PAUSE OR RESUME" if team.battle.outcome == Battle.PLAYING else "OPEN REPORT"
	return tip


func _portrait(role: int, form: int, pos: Vector2, scale_by := 1, tint := Color.WHITE) -> void:
	var size_px := Vector2(32, 32) * scale_by
	draw_texture_rect_region(UNITS, Rect2((pos - size_px * 0.5).round(), size_px),
		Rect2(role * 32, form * 32, 32, 32), tint)


func _foe(kind: int, pos: Vector2, size_px := 32, tint := Color.WHITE) -> void:
	var dest := Rect2((pos - Vector2.ONE * size_px * 0.5).round(), Vector2.ONE * size_px)
	draw_texture_rect_region(FOES, dest, Battle.Map.cell(kind), tint)


func _seal(index: int, x: int, y: int) -> void:
	draw_texture_rect_region(SEALS, Rect2(x, y, 24, 24),
		Rect2(index % 6 * 24, floori(index / 6.0) * 24, 24, 24))


static func wrap_text(text: String, count: int) -> PackedStringArray:
	var lines := PackedStringArray()
	var line := ""
	for word in text.split(" ", false):
		if line and line.length() + 1 + word.length() > count:
			lines.append(line)
			line = ""
		line += ("" if line.is_empty() else " ") + word
	if line:
		lines.append(line)
	return lines


func _lines(text: String, x: int, y: int, count: int, color := WHITE) -> void:
	for line in wrap_text(text, count):
		label(line, x, y, color)
		y += 11


func _chrome() -> void:
	box(0, 0, 640, 360, NIGHT)
	for x in range(0, 640, 16):
		box(x, 0, 1, 360, Color("#30243b"))
	panel(182, 9, 450, 344, SLATE, Color("#56455c"))
	box(212, 345, 393, 15, NIGHT)
	cut(191, 277, 428, 69, DARK)
	cut(208, 28, 401, 281, Color("#917057"), 9)
	cut(209, 24, 399, 277, PAPER, 7)
	box(214, 28, 389, 268, Color("#af9d7d"))
	box(215, 29, 386, 266, LIGHT)
	if modal != "shop":
		Land.draw(self, team.region, Land.time(planning_time, team.battle, reduced), reduced)
		if dim_field:
			box(218, 32, 380, 260, Color("#1a142860"))
	for x in [219, 590]:
		for y in [32, 283]:
			cut(x, y, 7, 7, WOOD, 2)
			box(x + 2, y + 2, 3, 3, GOLD)
	_resources(team.battle)


func _resources(fight: Battle) -> void:
	panel(213, 0, 380, 25, SLATE, STROKE)
	for x in [291, 355, 431, 508]:
		box(x, 5, 1, 14, NIGHT)
		box(x + 1, 6, 1, 12, STROKE)
	if team.last_wave() == Book.LAST:
		_symbol("pack", 227, 12, MINT)
		label("%d SUP" % team.supplies, 240, 8, LIGHT)
	_symbol("coin", 305, 12)
	center(str(team.marks), 332, 5 if team.marks < 1000 else 8, GOLD, 2 if team.marks < 1000 else 1)
	_symbol("shield", 368, 12, BLUE)
	var count := fight.alive(fight.allies) if fight else team.units.size()
	var cap := team.units.size() if fight else team.field_limit()
	var color := MINT if fight else GOLD if count >= cap else LIGHT
	if fight and count * 2 <= cap:
		color = CORAL
	var over := not fight and count > cap
	center("%d/%d" % [count, cap], 401, 8, FOAM if over else color)
	var until := team.boss_in()
	_symbol("crown", 444, 12, CORAL if until == 0 else GOLD)
	center("BOSS" if not until else "BOSS +%d" % until, 478, 8, CORAL if until == 0 else LIGHT)
	if fight == null:
		var status := "MARKET" if modal == "shop" else "PREPARE"
		if modal != "shop" and over:
			status = "1 GUEST" if count == cap + 1 else "%d GUESTS" % (count - cap)
		center(status, 550, 8, FOAM)
		_button("undo", Rect2i(595, 0, 44, 25), "UNDO", PANEL, RIM, team.can_undo())
	else:
		center("%04.1fS" % (fight.tick * Battle.STEP), 550, 8, LIGHT)
		_button("speed", Rect2i(595, 0, 44, 25), "%dX" % fight.speed)
	var classic := team.last_wave() == Book.LAST
	cut(172, -5, 35, 46, NIGHT, 6)
	cut(174, -5, 31, 43, BRASS, 5)
	cut(176, -5, 27, 41, WINE if classic else TEAL, 4)
	_symbol("heart" if classic else "bell", 189, 9, CORAL if classic else GOLD)
	var small := team.wave >= 100
	center(str(team.hearts if classic else team.wave), 189, 21 if small else 17, LIGHT,
		1 if small else 2)


func _ribbon() -> void:
	cut(319, 42, 178, 22, NIGHT, 6)
	cut(320, 41, 176, 21, BRASS, 5)
	cut(322, 42, 172, 18, SLATE, 4)
	for offset in [-2, -1, 1, 2]:
		var n: int = team.wave + offset
		if team.has_wave(n):
			var pos: int = 408 + 32 * offset
			center(str(n), pos, 47, GOLD if team.boss_in(n) == 0 else LILAC)
			if n < team.wave:
				box(pos - 5, 57, 10, 1, MINT)
	_diamond(329, 51)
	_diamond(487, 51)
	cut(386, 34, 44, 33, NIGHT, 7)
	cut(387, 35, 42, 30, GOLD, 7)
	cut(389, 37, 38, 26, WINE, 6)
	center(str(team.wave), 408, 46 if team.wave >= 100 else 42, WHITE, 1 if team.wave >= 100 else 2)
	_button("intel", Rect2i(223, 39, 88, 24), "F / " + Battle.Map.REGIONS[maxi(0, team.region)],
		SLATE, FOAM)
	var group := team.orders(team.region).size() if not team.battle else (
		team.battle.pending() + team.battle.enemies.size())
	panel(510, 39, 80, 23, NIGHT, STROKE)
	var wait := team.battle.until_arrival() if team.battle else 0
	if wait > 0:
		center("NEXT %.1fS" % (ceili(wait / 3.0) * 0.1), 550, 46, GOLD)
	else:
		_crossed(524, 50)
		center("%02d FOE%s" % [group, "" if group == 1 else "S"], 558, 46, CORAL)
	_target("wave_info", Rect2i(319, 35, 178, 33))


func _tabs() -> void:
	var keys := ["home", "rank", "stats", "unit", "shop", "field"]
	var names := ["HOME", "RANK", "RECAP" if team.battle else "SCOUT", "UNIT", "SHOP", "FIELD"]
	if team.last_wave() != Book.LAST:
		names[1] = "STATS" if team.battle else "TRAIN"
	for i in keys.size():
		var y: int = [56, 97, 138, 180, 220, 260][i]
		var active: bool = modal == keys[i] or (modal.is_empty() and (
			i == 3 if selected > 0 and not team.battle else i == 5))
		_keycap(Rect2i(601, y, 39, 37), TEAL if active else SLATE, GOLD if active else RIM,
			held == keys[i])
		if active:
			_diamond(602, y + 16, FOAM)
		match i:
			0:
				for row in 6:
					box(619 - row * 2, y + 6 + row, 3 + row * 4, 1, GOLD)
				box(614, y + 12, 13, 8, PAPER)
				box(619, y + 14, 4, 6, PANEL)
			1: _symbol("crown", 620, y + 13)
			2:
				for n in 3:
					box(612 + 6 * n, y + 15 - 4 * n, 4, 4 + 4 * n, MINT)
			3: _symbol("shield", 620, y + 13, BLUE)
			4: _symbol("shop", 620, y + 13, GOLD)
			5:
				_crossed(620, y + 13)
		center(names[i], 620, y + 23, LIGHT)
		_target(keys[i], Rect2i(601, y, 39, 37))


func _crossed(x: int, y: int) -> void:
	for side in [-1, 1]:
		for i in range(-7, 8):
			box(x + side * i - 1, y + i - 1, 3, 3, INK)
	for side in [-1, 1]:
		for i in range(-7, 8):
			box(x + side * i, y + i, 2, 2, WHITE if i < 4 else BRASS)
		for j in range(-2, 3):
			box(x + side * (4 + j), y + 4 - j, 2, 2, GOLD)


func _strip() -> void:
	if modal == "shop":
		var owned := team.owner(item) >= 0
		var block := team.trade_block("upgrade", item)
		var cost := Kit.cost(item)
		if owned:
			var title := "UPGRADE / %d MARKS" % cost
			if not block.is_empty():
				title = block if block != "NEED %d MORE" % (cost - team.marks) else (
					"UP %d / NEED %d MORE" % [cost, cost - team.marks])
			_button("trade_upgrade", Rect2i(222, 303, 144, 38), title, JADE, GOLD, block.is_empty())
		else:
			panel(222, 303, 144, 38, SLATE, RIM)
			center("PURCHASE PRICE", 294, 311, LILAC)
			center("%d MARKS" % cost, 294, 325, GOLD if team.marks >= cost else CORAL)
		_button("main", Rect2i(505, 303, 86, 38), "BACK", JADE, MINT, true, 2)
		var note := shop_note if not shop_note.is_empty() else "FIVE OFFERS"
		center(note, 435, 313, GOLD)
		center("1 MARK" if team.marks == 1 else "%d MARKS" % team.marks, 435, 328, MINT)
		center("SELECT A CARD   /   ARROWS CHANGE UNIT   /   ESC BACK", 409, 349, LILAC)
		return
	var icons := team.pouch.duplicate()
	for id in team.market.offers:
		if id not in icons:
			icons.append(id)
	for i in Gear.OFFERS:
		var x := 222 + 46 * i
		var id: int = icons[i]
		var packed := i < team.pouch.size()
		panel(x, 300, 44, 44, JADE if packed else PANEL, MINT if packed else RIM)
		cell(ITEMS, id, x + 6, 305, 2)
		box(x + 6, 337, 32, 2, Gear.INKS[Gear.CATALOG[id].grade])
		if team.owner(id) >= 0:
			cut(x + 2, 302, 13, 12, NIGHT, 2)
			center(str(team.level(id)), x + 8, 304, MINT)
		else:
			cut(x + 28, 327, 14, 11, NIGHT, 2)
			center(str(Kit.cost(id)), x + 35, 329, GOLD if team.marks >= Kit.cost(id) else CORAL)
		_target("item%d" % id, Rect2i(x, 300, 44, 44))
	var fight := team.battle
	var tip := "S PULL   /   DRAG TO MOVE OR COMBINE   /   R FIGHT"
	var button := "FIGHT"
	if fight != null:
		button = "RESUME" if fight.paused else "PAUSE"
		if fight.outcome != Battle.PLAYING:
			button = "REPORT"
		tip = "P PAUSE   /   X SPEED   /   RECAP FOR TEAM STATS"
	elif spin_left > 0:
		tip = "ROWS / COLUMNS / DIAGONALS   -   ONE UNIT PER MATCH"
	elif offer >= 0:
		tip = "CHOOSE OPEN GROUND   /   ESC CANCEL"
	elif selected >= 0:
		tip = "MOVE TO GRASS   /   DROP ON AN ALLY TO COMBINE"
	elif team.last_wave() == Book.LAST and team.units.size() >= team.field_limit():
		tip = "FIELD FULL   /   ALL %d FIGHT   /   MERGE OR ABSORB FOR ROOM" % team.units.size()
	elif not team.reserve.is_empty():
		tip = "DRAG RESERVE TO GRASS   /   Q AND E CYCLE"
	_button("main", Rect2i(461, 302, 132, 40), button, JADE, MINT, true, 2)
	center(tip, 409, 349, MUTED)


func _frame() -> void:
	_cabinet()
	if team.battle == null and modal != "shop":
		var grade := team.reel_grade
		_button("grades", Rect2i(9, 4, 159, 29), "GRADE / " + Rules.Roster.GRADES[grade] + " >",
			SLATE, Rules.Roster.COLORS[grade])
	else:
		_symbol("bell", 92, 19, GOLD, 2)
		_filigree(92, 19, 62, 22)


func _cabinet() -> void:
	for x in [30, 149]:
		box(x, 0, 5, 45, COPPER)
		for i in 7:
			box(x + 1, i * 7, 2, 4, PAPER)
	var card := selected > 0 and not team.battle and modal != "shop"
	panel(8, 38, 170, 249 if card else 234, WOOD, COPPER)
	cut(13, 43, 160, 238 if card else 223, NIGHT, 4)
	for x in [13, 172]:
		_stud(x, 43)
		_stud(x, 280 if card else 265)
	panel(8, 288 if card else 279, 170, 64 if card else 73, SLATE, COPPER)


func _recruitment() -> void:
	var busy := spin_left > 0
	var empty := team.grid.is_empty()
	var price := last_price if busy else team.price()
	center("8 LINES / 1 SUPPLY" if price else "CORE / FREE PULL", 93, 52, IVORY)
	_diamond(27, 55)
	_diamond(159, 55)
	var wins := {}
	if not busy:
		for index in team.lines:
			for cell_id in Recruitment.LINES[index]:
				wins[cell_id] = true
	for i in 9:
		var p := _cell_center(i)
		var x := int(p.x) - 22
		var y := int(p.y) - 21
		var matched := wins.has(i)
		cut(x, y + 2, 44, 42, BRASS if matched else WOOD, 3)
		cut(x, y, 44, 42, GOLD if matched else Color("#c99b72"), 3)
		cut(x + 2, y + 2, 40, 38, JADE if matched else Color("#e1cda4"), 2)
		box(x + 4, y + 2, 36, 2, Color("#fff7c899"))
		box(x + 2, y + 37, 40, 3, Color("#46394e44"))
		var symbol: int = [0, 2, 1, 4, 5, 3, 2, 0, 5][i] if empty else team.grid[i]
		var remaining := spin_left - (2 - i % 3) * 0.16
		if remaining > 0.0:
			_spin_cell(p, symbol, remaining)
		else:
			_portrait(symbol, 0, p, 1, Color("#ffffffb0") if empty else WHITE)
	if not busy:
		for index in team.lines:
			_highlight(index)
	var status := "MATCH 3 TO SUMMON"
	var color := LIGHT
	if busy:
		status = "ROLLING..."
	elif not empty:
		var count := team.lines.size()
		color = MINT if count else CORAL
		status = "NO MATCH" if not count else ("1 LINE / +1 UNIT" if count == 1
			else "%d LINES / +%d UNITS" % [count, count])
	if team.can_shift and not busy:
		for i in 3:
			_button("nudge%d" % i, Rect2i(22 + i * 48, 202, 46, 21),
				"DOWN %d" % (i + 1), JADE, MINT)
	else:
		center(status, 93, 209, color)
	var block := team.pull_block()
	var ready := block.is_empty() and not busy
	var title := "PULL  -1" if price else "FREE PULL"
	if not ready:
		title = "ROLLING" if busy else block
	_button("pull", Rect2i(21, 225, 144, 34), title, RUBY, GOLD, ready, 2 if ready else 1)
	_reserve()


func _cell_center(i: int) -> Vector2:
	return Vector2(45 + (i % 3) * 48, 86 + floori(i / 3.0) * 46)


func _spin_cell(p: Vector2, symbol: int, remaining: float) -> void:
	# Scroll vertically within the cell, landing on the actual precomputed result.
	var travel := remaining * 12.0
	var shift := floori(travel)
	var offset := roundi((travel - shift) * 38.0)
	for j in 2:
		var y := 3 - offset + j * 38
		var top := maxi(0, y)
		var height := mini(y + 32, 38) - top
		if height > 0:
			var role := (symbol + shift + j) % 43
			draw_texture_rect_region(UNITS, Rect2(p.x - 16, p.y - 19 + top, 32, height),
				Rect2(role * 32, top - y, 32, height))


func _highlight(index: int) -> void:
	var line: Array = Recruitment.LINES[index]
	var a := _cell_center(line[0])
	var b := _cell_center(line[2])
	var dir := a.direction_to(b)
	var reach := 24 if index < 6 else 30
	draw_line(a - dir * reach, b + dir * reach, Color("#ffe07999"), 2)
	for end in [a - dir * reach, b + dir * reach]:
		cut(roundi(end.x) - 3, roundi(end.y) - 3, 7, 7, INK, 2)
		cut(roundi(end.x) - 2, roundi(end.y) - 2, 5, 5, GOLD, 1)


func _reserve() -> void:
	var count := team.reserve.size() if spin_left <= 0 else 0
	var full := team.units.size() >= team.field_limit()
	center("RESERVE %d / FIELD %d/%d" % [count, team.units.size(), team.field_limit()],
		93, 289, GOLD if full else MINT)
	if count == 0:
		box(24, 303, 138, 1, STROKE)
		center("ONE ALLY PER LINE", 93, 310, LIGHT)
		center("ROWS / COLUMNS / DIAGS", 93, 327, LILAC)
		return
	var role := team.reserve[reserve_index]
	if count > 1:
		_button("older", Rect2i(15, 304, 24, 39), "<")
		_button("newer", Rect2i(147, 304, 24, 39), ">")
	panel(41, 303, 104, 41, JADE if offer >= 0 else PANEL, GOLD if offer >= 0 else RIM)
	_portrait(role, 0, Vector2(62, 323))
	var grade := Rules.grade_of(role)
	center(Rules.Roster.FAMILIES[role][0].name, 109, 308, LIGHT)
	center(Rules.Roster.GRADES[grade], 109, 320, Rules.Roster.COLORS[grade])
	center("WAIT" if full else "DRAG", 109, 332, MUTED if full else MINT)
	if not full:
		_target("reserve", Rect2i(41, 303, 104, 41))


func _gear_slot(id: int, rect: Rect2i, clickable := true) -> void:
	var active := id == item and clickable
	var p := rect.position
	var m := rect.get_center()
	var color: Color = Gear.INKS[Gear.CATALOG[id].grade] if id >= 0 else RIM
	panel(p.x, p.y, rect.size.x, rect.size.y, ACTIVE if active else DARK,
		GOLD if active else color)
	if id < 0:
		cut(p.x + 5, p.y + 5, rect.size.x - 10, rect.size.y - 10, NIGHT, 2)
		center("+", m.x, m.y - 4, LILAC)
		return
	var scale_by := 2 if rect.size.x >= 40 else 1
	cell(ITEMS, id, m.x - 8 * scale_by, m.y - 8 * scale_by, scale_by)
	if team.level(id) > 1:
		cut(p.x + 1, p.y + 1, 10, 11, DARK, 2)
		center(str(team.level(id)), p.x + 6, p.y + 3, GOLD)
	if clickable:
		_target("item%d" % id, rect)


func _badge(id: int, x: int, y: int, pixels := 24) -> void:
	var i := id - 1
	draw_texture_rect_region(SHIELDS, Rect2(x, y, pixels, pixels),
		Rect2(i % 8 * 24, floori(i / 8.0) * 24, 24, 24))


func _trait_strip(unit: Dictionary) -> void:
	_button("traits", Rect2i(21, 259, 62, 25), "B TRAITS", JADE, MINT)
	for i in 3:
		var x := 84 + i * 27
		var pair: Array = unit.get("traits", {}).get(i, [])
		var ink: Color = Badges.INKS[Badges.CATALOG[pair[0] - 1].grade] if pair else RIM
		panel(x, 259, 26, 25, DARK, ink)
		if pair:
			_badge(pair[0], x + 1, 259)
		else:
			center("+" if i < unit.rank else "R%d" % (i + 1), x + 13, 268,
				MINT if i < unit.rank else MUTED)
		if i < unit.rank:
			_target("learn%d" % i, Rect2i(x, 259, 26, 25))


func _unit_card(unit: Dictionary) -> void:
	var info := Rules.card(unit)
	_button("close_unit", Rect2i(16, 47, 153, 25), "< BACK TO REELS", DARK)
	var grade_color: Color = Rules.Roster.COLORS[unit.grade]
	cut(19, 76, 146, 59, SLATE)
	cut(20, 77, 60, 57, NIGHT.lerp(grade_color, 0.16))
	_corners(Rect2i(20, 77, 60, 57), grade_color)
	_portrait(Rules.family_of(unit), unit.form, Vector2(49, 106), 2)
	label(info.name, 85, 81, TINT[unit.role])
	label(Rules.Roster.GRADES[unit.grade], 85, 94, grade_color.lightened(0.22))
	label("U%02d R%d LV%d" % [unit.id, unit.rank, Growth.level(unit)], 85, 107, LIGHT)
	if unit.get("locked", false):
		label("LOCK", 132, 121, GOLD)
	for i in unit.rank:
		star(86 + i * 13, 120)
	cut(19, 138, 146, 29, SLATE)
	box(90, 142, 1, 21, RIM)
	var stats := Fighter.new(unit.id, unit.role, unit.pos, unit)
	Battle.FX.prepare(stats, unit, team.pouch, team.levels)
	if stats.badges:
		Battle.TraitEffects.preview(team, stats)
	var hit := stats.hit * (1.0 + stats.pct(Kit.Id.BARK_GLOVE))
	var key := "OPEN" if stats.badges else "HIT"
	center("%d HP" % stats.max_hp, 54, 142, FOAM)
	center("%.2f %s" % [hit, key], 128, 142, IVORY)
	center("%.2fS" % stats.interval, 54, 155, BLUE)
	center("%d PX" % stats.base_reach, 128, 155, BLUE)
	var timer := " / %.2fS" % (stats.cooldown_ticks / 30.0) if stats.cooldown_ticks else ""
	center(info.skill + timer, 93, 173, GOLD)
	_lines(Rules.effect(unit.role, unit.form, unit.grade), 21, 184, 24, LIGHT)
	for i in Kit.SLOTS:
		var x := 21 + 28 * i
		var id: int = unit.gear[i] if i < unit.gear.size() else -1
		_gear_slot(id, Rect2i(x, 230, 26, 27), false)
		_target("slot%d" % i, Rect2i(x, 230, 26, 27))
	var can_retire: bool = team.units.size() > 1 and not unit.get("locked", false)
	var reason := "LOCKED" if unit.get("locked", false) else "LAST"
	_button("retire", Rect2i(105, 230, 60, 27), "RETIRE" if can_retire
		else reason, RUBY, COPPER, can_retire)
	_trait_strip(unit)
	var slots := Rules.inherited(unit)
	center("IMPRINTS %d/%d / VIEW" % [slots.size(), Rules.capacity(unit)], 93, 294, GOLD)
	_target("marks", Rect2i(9, 288, 168, 64))
	for i in Rules.capacity(unit):
		var x := 93 - 15 * Rules.capacity(unit) + 30 * i
		panel(x, 303, 30, 29, NIGHT, RIM)
		if i >= slots.size():
			center("+", x + 15, 313, RIM)
		else:
			var id: int = slots.keys()[i]
			_seal(id, x + 3, 305)
			center(Rules.LEVELS[slots[id]], x + 15, 335, MINT)
	if slots.is_empty():
		center("DRAG ALLY TO INHERIT", 93, 335, MUTED)


func _live_team() -> void:
	var fight := team.battle
	center("WATCH PARTY", 93, 52, IVORY, 2)
	var stride := mini(26, floori(181.0 / fight.allies.size()))
	for i in fight.allies.size():
		var unit := fight.allies[i]
		var y := 73 + i * stride
		_target("study%d" % unit.id, Rect2i(18, y, 150, stride - 1))
		cut(18, y, 150, stride - 1, PANEL if unit.hp > 0 else INK)
		var icon := stride - 3
		draw_texture_rect_region(UNITS, Rect2(22, y + 1, icon, icon),
			Rect2(unit.family * 32, unit.form * 32, 32, 32))
		label(unit.name, 49, y + 2, TINT[unit.role] if unit.hp > 0 else MUTED)
		label("%d" % ceili(unit.hp) if unit.hp > 0 else "OUT", 135, y + 2, LIGHT)
		var low := unit.hp <= unit.max_hp * 0.25
		_bar(49, y + stride - 8, 109, unit, CORAL if low else FOAM)
		if unit.cooldown_ticks > 0:
			var ratio := 1.0 - clampf((unit.next_skill - fight.tick) / float(unit.cooldown_ticks), 0, 1)
			box(81, y + stride - 3, int(76 * ratio), 2, GOLD)
		if unit.hp > 0:
			label(["W", "M", "E"][unit.group], 121, y + 2, GOLD)
		for slot in mini(3, unit.gear.size()):
			var id: int = unit.gear[slot]
			box(49 + slot * 7, y + stride - 3, 5, 2, GOLD if id in fight.spent else BLUE)
	if fight.traits.rescue:
		center("SAVE U%d / %.1fS" % [fight.traits.rescue.id,
			(fight.traits.deadline - fight.tick) / 30.0], 93, 256, CORAL)
	else:
		center("SELECT ALLY / TRAITS", 93, 256, MUTED)
	_bell_controls(fight)


func _bell_controls(fight: Battle) -> void:
	var bell := fight.cores
	if bell.start < 0:
		var duration := "7S" if fight.bonus.extra else "5S"
		if Company.Cores.Id.ROUNDELAY in bell.slots:
			duration += " / 3+ ADD 1.5S"
		center("RING / " + duration, 93, 289, GOLD)
		for i in 3:
			_button("ring%d" % i, Rect2i(16 + 52 * i, 304, 50, 22),
				Company.Cores.GROUPS[i], JADE, MINT, bell.available(fight, i))
		center("VERTICAL REACH / 1-3", 93, 335, MUTED)
	else:
		var status := "RING SPENT"
		if bell.ringing():
			status = "%s / %.1fS" % [Company.Cores.GROUPS[bell.group], (bell.end - fight.tick) / 30.0]
		center(status, 93, 289, GOLD)
		if bell.slots.is_empty():
			center("%d DOWN / %d QUEUED" % [fight.defeated, fight.pending()], 93, 307, LIGHT)
			center("%d / %d STANDING" % [fight.alive(fight.allies), team.units.size()], 93, 325, MINT)
		for i in bell.slots.size():
			var id: int = bell.slots[i]
			var triggered := bell.fired.has(id)
			var prefix := "+ " if triggered else "- "
			center(prefix + Company.Cores.CATALOG[id].name, 93, 307 + 16 * i,
				MINT if triggered else MUTED)


func _bar(x: int, y: int, w: int, actor: Fighter, color: Color) -> void:
	box(x, y, w, 5, INK)
	var width := ceili((w - 2) * actor.hp / actor.max_hp)
	if width > 0:
		box(x + 1, y + 1, width, 3, color)


func _setup_field() -> void:
	var orders := team.orders(team.region)
	var clock := floori(planning_time * 30)
	for i in orders.size():
		if orders[i].second > 0:
			break
		var pos := Battle.entrance(i)
		var kind: int = orders[i].kind
		cut(int(pos.x) - 11, int(pos.y) + 10, 23, 6, SHADOW)
		rig.draw(self, FOES, Battle.Map.cell(kind), pos, false, kind, -1,
			40 if Book.profile(kind).boss else 32, M.REST if reduced else M.rest(clock, -i))
		star(int(pos.x) - 4, int(pos.y) - 25, CORAL)
		if orders[i].get("elite", false):
			center("ELITE", int(pos.x), int(pos.y) - 32, GOLD)
		_target("inspect_%d_%d" % [kind, i],
			Rect2i(Vector2i(pos) - Vector2i(15, 15), Vector2i(30, 30)))
	var active := offer >= 0 or selected >= 0
	if active:
		var rect := Rules.DEPLOY
		draw_rect(rect, Color("#fff9dc18"))
		draw_rect(rect, Color("#fff7c499"), false, 1)
	for index in team.units.size():
		var unit := team.units[index]
		var pos: Vector2 = unit.pos
		if unit_labels:
			_unit_label(unit.id, pos)
		if unit.role == ROLE.BELL and (unit.id == selected or not active):
			_aura(pos)
		cut(int(pos.x) - 12, int(pos.y) + 10, 24, 6, SHADOW)
		if Growth.awake(unit):
			_awake_halo(pos, unit.role, clock)
		if unit.id == selected:
			var frame := Rect2i(Vector2i(pos) - Vector2i(19, 19), Vector2i(39, 39))
			_corners(frame, NIGHT, 4)
			_corners(frame.grow(-1), GOLD)
		elif not active and index >= team.units.size() - team.arrivals:
			var welcome := Rect2i(Vector2i(pos) - Vector2i(17, 17), Vector2i(35, 35))
			_corners(welcome, NIGHT, 4)
			_corners(welcome.grow(-1), FOAM)
		var cell_rect := Rect2(Rules.family_of(unit) * 32, unit.form * 32, 32, 32)
		rig.draw(self, UNITS, cell_rect, pos, true, unit.role, 1, 32,
			M.REST if reduced else M.rest(clock, unit.id))
		for i in unit.rank:
			star(int(pos.x) - 5 * unit.rank + i * 10, int(pos.y) - 25, Color("#ffce46"))
		if unit.seal >= 0:
			_seal(unit.seal, int(pos.x) + 8, int(pos.y) - 12)
	if active and Rules.DEPLOY.grow(0.1).has_point(pointer):
		var other := team.at(pointer.round(), selected)
		var color := MINT if team.room(pointer.round(), selected) else CORAL
		if other > 0 and selected > 0 and not team.choices(selected, other).is_empty():
			color = GOLD
		draw_arc(pointer, 18, 0.0, TAU, 24, color, 2)
		if (offer >= 0 and Rules.class_of(offer) == ROLE.BELL) or (
				selected >= 0 and team.get_unit(selected).role == ROLE.BELL):
			_aura(pointer)
		if offer >= 0:
			_portrait(offer, 0, pointer, 1, Color(1, 1, 1, 0.65))
		elif dragging or aiming:
			var u := team.get_unit(selected)
			_portrait(Rules.family_of(u), u.form, pointer, 1, Color(1, 1, 1, 0.65))
	if pulse > 0:
		draw_arc(last_point, 19 + (0.5 - pulse) * 16, 0, TAU, 18, GOLD, 1)
	var tip := team.notice
	if active and not (tip.begins_with("LEAVE") or tip.begins_with("PICK")):
		tip = _placement_hint()
	if spin_left > 0:
		tip = "ROLLING / -1 SUPPLY" if last_price else "ROLLING / FREE"
	elif team.can_shift and not active:
		tip = "NO MATCH / ONE FREE NUDGE / DOWN 1-3"
	_field_tip(tip, active)


func _field_tip(tip: String, active: bool) -> void:
	var width := tip.length() * 6 + 22
	cut(408 - (width >> 1), 98, width, 18, Color("#181426eb"))
	center(tip, 408, 103, IVORY if active else LIGHT)


func _placement_hint() -> String:
	if Rules.FIELD.has_point(pointer):
		var id := team.at(pointer.round(), selected)
		if id > 0 and selected > 0:
			var options := team.choices(selected, id)
			if options.is_empty():
				var locked: bool = team.get_unit(selected).get("locked", false)
				return "LOCKED / UNLOCK BEFORE DONATING" if locked else "NO COMBINATION"
			var dest: Dictionary = team.get_unit(id)
			var action := "ABSORB" if options == [Company.ABSORB] else (
				"ABSORB OR PROMOTE" if Company.ABSORB in options else "PROMOTE")
			return "%s / KEEP U%02d %s" % [action, id, Rules.card(dest).name]
		if not team.room(pointer.round(), selected):
			return "BLOCKED / CHOOSE OPEN GRASS"
		if dragging or aiming:
			return "PLACE HERE" if offer >= 0 else "MOVE HERE"
	if offer >= 0:
		return "PLACE " + Rules.Roster.FAMILIES[offer][0].name
	return "DRAG TO MOVE / DROP ON ALLY TO COMBINE"


func _aura(pos: Vector2) -> void:
	for i in 32:
		var angle := i * TAU / 32.0
		var p := pos + Vector2.from_angle(angle) * Rules.AURA
		if Rules.FIELD.grow(-3).has_point(p):
			box(roundi(p.x) - 1, roundi(p.y) - 1, 4, 4, Color("#33554177"))
			box(roundi(p.x), roundi(p.y), 2, 2, MINT)


func _battlefield() -> void:
	var fight := team.battle
	for zone in fight.powers.fog:
		var fog := Rect2(zone.pos - Vector2(90, 16), Vector2(90, 32))
		draw_rect(fog.intersection(BOUNDS), Color("#dceaff66"))
	for foe in fight.enemies:
		if foe.warning_at > fight.tick:
			_danger(foe.danger, foe.warning_at - fight.tick)
	if not reduced:
		_defeats(fight)
		for blast in fight.motion.blasts:
			var age: int = fight.tick - blast.tick
			_ring_at(blast.pos, 45 - age * 2, CORAL, 2)
			_ring_at(blast.pos, (age + 1) * 4.0, GOLD, 2)
			_spray(blast.pos, EMBER, age, 3, 12)
	var actors := fight.allies + fight.enemies
	actors.sort_custom(func(a, b): return a.pos.y < b.pos.y)
	var blocked: Array[Rect2i] = []
	for a in actors:
		if a.hp > 0:
			_draw_fighter(fight, a)
	if not reduced:
		for ally in fight.allies:
			_gift_fx(ally, fight.tick)
		var events := fight.motion.events
		for i in range(maxi(0, events.size() - 18), events.size()):
			_impact(events[i], fight.tick)
	for a in actors:
		if a.hp > 0 and not a.hidden:
			_condition(fight, a, blocked)
	_numbers(fight.motion.events, fight.tick, blocked)
	if fight.paused:
		cut(355, 127, 106, 28, DARK)
		center("PAUSED", 408, 134, GOLD, 2)


func _danger(p: Vector2, remaining: int) -> void:
	# Keep the true 45 px damage radius, even beside the frame.
	for y in range(-44, 45, 2):
		var half := sqrt(45 * 45 - y * y)
		var row := Rect2(p.x - half, p.y + y, half * 2, 2).intersection(BOUNDS)
		if row.has_area():
			draw_rect(row, Color("#db304847"))
	_ring_at(p, 45, Color("#922744"), 3, 44)
	_ring_at(p, 44, CORAL, 1, 44)
	for i in remaining:
		var dir := Vector2.from_angle(TAU * i / 24 - PI / 2)
		if BOUNDS.has_point(p + dir * 42):
			_ray(p + dir * 39, p + dir * 42, GOLD, 3)
	for dir in [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]:
		if BOUNDS.has_point(p + dir * 36):
			_ray(p + dir * 27, p + dir * 36, WHITE, 2)


func _defeats(fight: Battle) -> void:
	for ghost in fight.motion.fallen:
		var age: int = fight.tick - ghost.tick
		var p: Vector2 = ghost.pos
		if age < 7:
			var alpha := 0.76 - age * 0.09
			rig.draw(self, UNITS if ghost.ally else FOES, ghost.frame, p, ghost.ally,
				ghost.role, ghost.face, 36 if ghost.boss else 29, M.FALL, Color(1, 0.8, 0.9, alpha))
		_spray(p, MINT if ghost.ally else GOLD, age, ghost.role, 7)
		_ring_at(p, 3 + age, Color(PAPER, 0.85 - age * 0.07), 1, 12)


func _draw_fighter(fight: Battle, a: Fighter) -> void:
	var p := M.center(a, reduced)
	cut(roundi(a.pos.x) - 11, roundi(a.pos.y) + 10, 23, 6, SHADOW)
	if a.hidden:
		cut(int(p.x) - 9, int(p.y) + 5, 18, 7, WOOD)
		return
	var pose := M.pose(a, fight.tick, reduced)
	if a.elite:
		_ring_at(p, 18, GOLD)
	if a.ally:
		if a.awake:
			_awake_halo(p, a.role, fight.tick)
		var key := focus_key if keyboard else hit(pointer)
		if key == "study%d" % a.id:
			_corners(Rect2i(Vector2i(p) - Vector2i(18, 18), Vector2i(37, 37)), GOLD)
		if a.coverage:
			_ring_at(p, 17, GOLD)
		elif fight.cores.start < 0 and key == "ring%d" % a.group:
			_ring_at(p, 17, MINT)
		if fight.cores.ringing() and a.group == fight.cores.group:
			var elapsed := fight.tick - fight.cores.start
			_ring_at(p, 17, GOLD)
			if not reduced and elapsed < 14:
				_ring_at(p, 12 + elapsed, LIGHT, 2, 12)
				_spray(p, GOLD, elapsed, a.id, 5)
	else:
		_target("inspect_%d_%d" % [a.role, a.id],
			Rect2i(Vector2i(p) - Vector2i(15, 15), Vector2i(30, 30)))
	var size_px := 23 if a.shrink > 0 else 42 if a.boss else 32
	var tint := Color.WHITE
	if not reduced:
		if fight.tick - a.hurt_at < 3:
			tint = Color(1.5, 1.2, 1.1)
		elif pose == M.CHANNEL:
			tint = Color(1.2, 1.2, 1.4)
			_spray(p, TINT[a.role] if a.ally else PINK, 5, fight.tick >> 1, 5)
		elif pose in [M.LEFT, M.RIGHT] and not a.flight:
			_gem(p + Vector2(-a.face * 11, 11), 1, PAPER)
	rig.draw(self, UNITS if a.ally else FOES, M.cell(a), p, a.ally, a.role, a.face,
		size_px, pose, tint)
	if unit_labels and a.ally:
		_unit_label(a.id, p)


func _unit_label(id: int, p: Vector2) -> void:
	cut(int(p.x) - 12, int(p.y) + 12, 25, 12, INK, 2)
	center("U%02d" % id, int(p.x), int(p.y) + 14, LIGHT)


func _condition(fight: Battle, a: Fighter, blocked: Array[Rect2i]) -> void:
	var p := M.center(a, reduced)
	var x := int(p.x)
	var y := int(p.y) - (27 if a.boss else 20)
	if a.ward_pool and a.ward_pool.left > 0 and fight.tick < a.ward_pool.until:
		_ring_at(p, 18, BLUE, 2)
	_bar(x - 11, y, 22, a, MINT if a.ally else CORAL)
	blocked.append(Rect2i(x - 15, y - 3, 30, 20))
	if a.elite:
		star(x - 19, y - 2, GOLD)
	if a.ally and (a.age < a.lock_until or a.age < a.weak_until
			or a.weak_hits or a.half_hit or a.range_cuts or a.speed_cuts):
		center("!", x + 16, y - 1, CORAL)
	if a.shield > 0 or a.barrier > 0:
		box(x - 11, y - 2, 22, 2, BLUE)
	_status_marks(a, p, 0 if reduced else fight.tick)
	if a.boss:
		_boss_bar(fight, a)


func _status_marks(a: Fighter, p: Vector2, tick: int) -> void:
	if a.stun > 0:
		for i in 3:
			var offset := Vector2.from_angle(tick * 0.16 + i * TAU / 3)
			_gem(p + offset * Vector2(8, 3) - Vector2(0, 11), 2, GOLD)
	if a.burning():
		for i in 3:
			var j := (tick + i * 4) % 12
			var point := p + Vector2(8 + i * 2, 6 - j)
			_ray(point, point + Vector2.UP * 4, Color("#cb383a"), 4)
			_ray(point, point + Vector2.UP * 2, GOLD, 2)
	if a.root > 0:
		for d in [-1, 1]:
			_ray(p + Vector2(0, 13), p + Vector2(9 * d, 10), WOOD, 4)
			_ray(p + Vector2(8 * d, 11), p + Vector2(11 * d, 6), MINT, 3)
	if not a.slows.is_empty():
		for dy in [4, 8]:
			for dx in [-3, 3]:
				_ray(p + Vector2(dx - 11, dy), p + Vector2(-11, dy + 2), ICE, 2)


func _boss_bar(fight: Battle, actor: Fighter) -> void:
	cut(316, 68, 184, 39, Color("#211e2bf9"))
	var phase := actor.stage + 1
	if actor.role + 1 in Battle.Powers.PERIODS:
		phase = 1 + actor.stage % 2
	center("%s  P%d  %d HP" % [actor.name, phase, ceili(actor.hp)], 408, 73, GOLD)
	_bar(322, 84, 172, actor, CORAL)
	for i in range(1, 4):
		box(322 + i * 43, 85, 1, 3, NIGHT)
	var alert := "WATCH THE BOSS" if fight.region < 0 else Battle.Powers.warning(actor)
	if actor.warning_at > fight.tick:
		alert = "AREA STRIKE / %.1fS" % ((actor.warning_at - fight.tick) / 30.0)
	center(alert, 408, 94, CORAL if actor.warning_at > 0 else BLUE)
