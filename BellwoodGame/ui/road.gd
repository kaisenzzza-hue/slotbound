extends "res://ui/pixel_canvas.gd"
## The playable road uses the same 640 x 360 frame and art as BellwoodPreview.
## All controls, including the sidebar and shelf, route through the session.

const Plan := preload("res://ui/plan.gd")
const Formation := preload("res://game/formation.gd")
const Wave := preload("res://game/wave.gd")
const Book := preload("res://game/wave_book.gd")
const Combat := preload("res://game/combat.gd")
const Field := preload("res://ui/field_layout.gd")
const Gear := preload("res://ui/item_catalog.gd")
const ITEMS := preload("res://art/watch-items.png")
const STALL := preload("res://art/stall.png")
const CAMP := preload("res://art/camp.png")
const FORMS := Formation.Roster.Form
const UNITS := preload("res://art/watch-215.png")
const ENEMIES := preload("res://art/watch-bestiary.png")
const ROLES := ["RANGED", "FAST", "BREAK", "SPLASH", "SLOW", "HASTE"]
const ACCENTS := [
	Color("#ffca72"), Color("#ffadbf"), Color("#b6cafa"),
	Color("#ff9280"), Color("#8adffa"), Color("#9de5b7")
]
const JADE := Color("#305c50")
const RUST := Color("#76404a")
const BASE := Color("#382e42")

var plan: Plan
var model: Formation


func present(session: Plan) -> void:
	plan = session
	model = session.model
	queue_redraw()


func _sprite(role: int, x: int, y: int, form := 0, tint := Color.WHITE) -> void:
	var source := Rect2(role * 32, form * 32, 32, 32)
	draw_texture_rect_region(UNITS, Rect2(x, y, 32, 32), source, tint)


func _portrait(kind: int, x: int, y: int) -> void:
	var source := Rect2(kind * 32, 0, 32, 32)
	draw_texture_rect_region(ENEMIES, Rect2(x, y, 32, 32), source)


func _button(action: int, text: String, fill := PANEL, edge := RIM) -> void:
	var rect := Plan.rect(action)
	var p := rect.position
	var dim := not plan.available(action)
	panel(p.x, p.y, rect.size.x, rect.size.y, DARK if dim else fill, RIM if dim else edge)
	var mid := rect.get_center()
	center(text, mid.x, mid.y - 4, MUTED if dim else LIGHT)


func _road_screen() -> void:
	var shop := plan.dialog == Plan.Dialog.SHOP
	var wave := model.wave
	_hud()
	if shop:
		_shop()
	else:
		_wave_ribbon()
		if wave == null:
			_formation()
		else:
			_live_field(wave)
	if plan.sheet() >= 0 and not shop:
		_unit_sheet(plan.sheet())
	else:
		_party_panel()
	_bench()
	if shop or (wave == null and plan.origin < 0):
		_pouch()
	elif wave != null:
		_watch_bell(wave)
	_tabs()
	_item_strip()


func _hud() -> void:
	center(str(model.wave_number), 190, 8, Color("#684537"), 2)
	panel(235, 0, 339, 25, PANEL, RIM)
	for x in [295, 347, 409, 467, 515]:
		box(x, 6, 2, 13, RIM)
	cell(ITEMS, 4, 241, 4)
	label(str(model.supplies), 266, 8, GOLD)
	box(304, 9, 12, 5, CORAL)
	box(305, 7, 4, 3, CORAL)
	box(311, 7, 4, 3, CORAL)
	box(306, 14, 8, 2, CORAL)
	box(308, 16, 4, 2, CORAL)
	label(str(model.hearts), 325, 8, CORAL)
	cell(ITEMS, 2, 352, 4)
	label("%d/9" % plan.party().size(), 374, 8, LIGHT)
	cell(ITEMS, 1, 415, 4)
	label(str(model.marks), 437, 8, BLUE)
	star(475, 8)
	var boss_in := (4 - model.wave_number % 4) % 4
	label("NOW" if boss_in == 0 else "+%d" % boss_in, 490, 8, GOLD)
	var wave := model.wave
	if plan.dialog == Plan.Dialog.SHOP:
		center("STOCK", 545, 8, MUTED)
	elif wave == null:
		center("PLAN", 545, 8, MINT)
		_button(Plan.UNDO, "UNDO")
	elif wave.finished():
		center("DONE", 545, 8, GOLD)
	else:
		_button(Plan.SPEED, "%dX" % wave.speed)
		_button(Plan.PAUSE, "RESUME" if wave.state == Wave.State.PAUSED else "PAUSE")


func _wave_ribbon() -> void:
	cut(328, 40, 158, 17, INK)
	cut(332, 42, 150, 13, PANEL)
	var current := model.wave_number
	for offset in [-2, -1, 1, 2]:
		var n: int = current + offset
		var x: int = 408 + 24 * offset
		if n >= 1 and n <= Book.LAST:
			center(str(n), x, 45, GOLD if n % 4 == 0 else MUTED)
	star(331, 44)
	star(474, 44)
	cut(392, 36, 32, 26, Color("#713951"))
	center(str(current), 408, 41, WHITE, 2)


func _tabs() -> void:
	var actions := [Plan.RESET, Plan.RANK, Plan.RECAP, Plan.UNIT, Plan.SHOP, Plan.ROAD]
	var names := ["HOME", "RANK", "RECAP", "UNIT", "SHOP", "ROAD"]
	var selected := Plan.ROAD
	if plan.dialog == Plan.Dialog.SHOP:
		selected = Plan.SHOP
	elif plan.sheet() >= 0:
		selected = Plan.UNIT
	for i in actions.size():
		var action: int = actions[i]
		var y := Plan.rect(action).position.y
		var active := selected == action
		var edge := LIGHT if active else EDGE
		var fill := ACTIVE if active else PANEL
		if action == Plan.RANK:
			fill = Color("#574036")
			edge = GOLD
		panel(601, y, 39, 37, fill, edge)
		match action:
			Plan.RESET:
				for row in 6:
					box(619 - row * 2, y + 6 + row, 3 + row * 4, 1, GOLD)
				box(614, y + 12, 13, 8, PAPER)
				box(619, y + 14, 4, 6, PANEL)
			Plan.RANK:
				star(610, y + 10)
				star(622, y + 7)
			Plan.RECAP:
				for n in 3:
					box(612 + 6 * n, y + 15 - 4 * n, 4, 4 + 4 * n, MINT)
			Plan.UNIT:
				star(616, y + 9)
			Plan.SHOP, Plan.ROAD:
				cell(ITEMS, 1 if action == Plan.SHOP else 2, 612, y + 5)
		center(names[i], 620, y + 23, LIGHT if plan.available(action) else MUTED)


func _item_strip() -> void:
	var shop := plan.dialog == Plan.Dialog.SHOP
	for i in Gear.OFFERS:
		var x := Plan.rect(Plan.FIRST_ITEM + i).position.x
		var chosen := shop and plan.item == i
		panel(x, 300, 44, 44, ACTIVE if chosen else PANEL, GOLD if chosen else RIM)
		cell(ITEMS, i, x + 6, 305, 2)
		box(x + 6, 337, 32, 2, Gear.INKS[Gear.CATALOG[i].grade])
	var tip := "1-6 RECRUIT   F FORECAST   R REVIEW   Z UNDO"
	var wave := model.wave
	if shop:
		panel(461, 303, 132, 38, DARK, EDGE)
		center("SHOP", 527, 310, GOLD, 2)
		center("INSPECT ONLY", 527, 329, MUTED)
		tip = "SELECT AN OFFER   /   ROAD OR ESC TO RETURN"
	elif wave == null:
		_button(Plan.PRIMARY, "CANCEL" if plan.selecting() else "REVIEW  >", JADE, MINT)
		tip = _plan_tip(tip)
	elif wave.finished():
		_button(Plan.REPORT, "REPORT  >", JADE, MINT)
		tip = "WAVE ENDED  /  R FOR REPORT"
	else:
		var caption := "RING BELL"
		if wave.combat.bell_column >= 0:
			caption = "RINGING" if wave.combat.bell_left else "BELL SPENT"
		_button(Plan.RING, caption, JADE, MINT)
		tip = "1-3 COLUMN   B RING   P PAUSE   X SPEED   RECAP FOR STATS"
	if plan.focus >= Plan.FIRST_ITEM and plan.focus < Plan.FIRST_STOCK:
		tip = "INSPECT  /  " + Gear.CATALOG[plan.focus - Plan.FIRST_ITEM].name
	center(tip, 408, 349, CORAL if not plan.notice.is_empty() and not shop else MUTED)


func _plan_tip(default_text: String) -> String:
	if not plan.notice.is_empty():
		return plan.notice
	if Plan.is_slot(plan.focus):
		return _slot_tip(plan.focus - Plan.FIRST_SLOT)
	if plan.selecting():
		return "CHOOSE A POST OR BENCH   /   GOLD + TO MERGE"
	return default_text


func _slot_tip(slot: int) -> String:
	var loc := Field.location(slot)
	if model.can_merge(plan.origin, slot, plan.offer):
		return loc + "  /  PREVIEW MERGE"
	if slot == plan.origin:
		return loc + "  /  MOVE / MERGE / RETIRE"
	if not model.unit_at(slot).is_empty():
		if plan.offer >= 0:
			return loc + "  /  OCCUPIED"
		return loc + ("  /  SWAP" if plan.origin >= 0 else "  /  INSPECT")
	return loc + ("  /  PLACE HERE" if plan.selecting() else "  /  EMPTY")


func _party_panel() -> void:
	for x in [32, 142]:
		box(x, 0, 5, 48, EDGE)
		for i in 7:
			box(x + 1, i * 7, 3, 4, PAPER)
	panel(10, 39, 164, 236, Color("#513545"), Color("#936577"))
	cut(16, 46, 152, 222, DARK)
	cell(ITEMS, 1, 68, 1, 3)
	if model.wave == null and plan.dialog != Plan.Dialog.SHOP:
		center("RECRUIT", 92, 51, LIGHT, 2)
		_recruits()
	else:
		_members()


func _recruits() -> void:
	for role in Plan.CARD_COUNT:
		var y := Plan.rect(role).position.y
		var chosen := plan.offer == role
		var fill := Color("#485755") if chosen else PANEL
		cut(21, y, 142, 26, fill)
		_sprite(role, 23, y - 3)
		label(Formation.profile(role).name, 60, y + 4, GOLD if chosen else WHITE)
		label(ROLES[role], 60, y + 15, ACCENTS[role])
		cut(105, y + 6, 14, 14, INK, 2)
		center(str(role + 1), 112, y + 9, MUTED)
		cell(ITEMS, 4, 125, y + 5)
		label(str(Formation.COST), 147, y + 9, GOLD if model.supplies >= Formation.COST else CORAL)


func _members() -> void:
	var slots := plan.party()
	if slots.size() > Plan.MEMBERS and plan.dialog != Plan.Dialog.SHOP:
		center("WATCH PARTY   %d/2 >" % (plan.party_page + 1), 92, 55, GOLD)
	else:
		center("WATCH PARTY", 92, 54, LIGHT, 2)
	for i in Plan.MEMBERS:
		var index := plan.party_page * Plan.MEMBERS + i
		var y := Plan.rect(Plan.FIRST_MEMBER + i).position.y
		cut(21, y, 142, 31, PANEL if index < slots.size() else INK)
		if index >= slots.size():
			center("-", 92, y + 11, RIM)
			continue
		var slot := slots[index]
		var unit := model.unit_at(slot)
		var info := Formation.profile(unit.role, unit.form)
		_sprite(unit.role, 24, y - 1, unit.form)
		label(info.name, 59, y + 5, GOLD if i == 0 else WHITE)
		label("U%02d" % unit.id, 59, y + 18, BLUE)
		label(Formation.ROADS[floori(slot / 3.0)], 84, y + 18, MUTED)
		for n in unit.rank:
			star(125 + 11 * n, y + 10)


func _bench() -> void:
	label("BENCH", 24, 248, MUTED)
	for i in 3:
		_position(Formation.FIELD_SIZE + i)


func _pouch() -> void:
	panel(10, 282, 164, 70, DARK, Color("#865d70"))
	label("POUCH", 22, 293, LIGHT)
	label("0/8", 140, 293, GOLD)
	for i in 8:
		cut(24 + 36 * (i % 4), 306 + 20 * (i >> 2), 28, 18, PANEL, 2)


func _unit_sheet(index: int) -> void:
	var unit := model.unit_at(index)
	var info := Formation.profile(unit.role, unit.form)
	panel(8, 10, 167, 341, PANEL, RIM)
	cut(14, 16, 155, 30, DARK)
	label("<", 20, 23, GOLD, 2)
	label(Formation.profile(unit.role).name, 39, 23, WHITE, 2)
	label("UNIT %02d" % unit.id, 110, 27, LIGHT)
	var src := Rect2(unit.role * 32, unit.form * 32, 32, 32)
	draw_texture_rect_region(UNITS, Rect2(16, 45, 64, 64), src)
	label("RANK %d" % unit.rank, 82, 54, LIGHT, 2)
	for n in unit.rank:
		star(82 + n * 15, 76)
	label(info.name, 82, 92, MINT)
	box(18, 108, 146, 2, RIM)
	panel(17, 115, 149, 43, Color("#385447"), Color("#759779"))
	label(info.skill, 23, 123, GOLD)
	label("%s HIT  /  %.2fS" % [info.hit, info.interval], 23, 138, WHITE)
	center("REACH %d  /  %s" % [info.reach, Field.location(index)], 92, 170, LIGHT)
	if model.wave == null:
		center("MOVE OR MERGE ON ROAD", 92, 185, MUTED)
		_button(Plan.RETIRE, "RETIRE  +%d" % unit.paid, RUST, CORAL)
	else:
		var summary := "ON BENCH"
		for unit_stat in model.wave.combat.defenders:
			if unit_stat.id == unit.id:
				summary = "%.1f DMG / %d KILLS" % [unit_stat.damage, unit_stat.kills]
		center(summary, 92, 187, MINT)
		label("ITEMS 0/3", 22, 213, MUTED)
		for i in 3:
			panel(89 + i * 25, 206, 21, 21, DARK, RIM)
	if model.wave == null:
		label("ITEM SLOTS", 20, 275, LIGHT)
		label("0/3", 140, 275, GOLD)
		for i in 3:
			panel(19 + i * 49, 286, 45, 40, DARK, RIM)
			center("EMPTY", 41 + i * 49, 302, MUTED)
		center("EQUIPMENT PREVIEW", 91, 333, MUTED)


func _inspect_card(role: int, form: int) -> void:
	var info := Formation.profile(role, form)
	cut(307, 78, 202, 65, Color("#211e2bee"), 5)
	center("%s  /  %s" % [info.name, info.skill], 408, 86, GOLD)
	box(319, 99, 178, 1, RIM)
	center(Formation.Roster.stats(info), 408, 104, MINT)
	center(info.effect[0], 408, 117, WHITE)
	center(info.effect[1], 408, 129, WHITE)


func _formation() -> void:
	for col in 3:
		var x := Field.tile_x(Formation.POST_TILES[col])
		cut(x - 29, 150, 58, 14, Color("#211e2bce"))
		center("%s %d" % [Field.COLUMNS[col], Formation.POST_TILES[col]], x, 153, LIGHT)
	for row in 3:
		var mid := Field.road_y(row)
		var staffed := model.road_count(row) > 0
		cut(224, mid - 12, 50, 25, Color("#211e2bda"))
		center(Formation.ROADS[row], 249, mid - 9, LIGHT)
		center("%d/3" % model.road_count(row) if staffed else "OPEN", 249, mid + 2,
			MINT if staffed else CORAL)
		var groups := Book.groups(model.wave_number, row)
		var total := 0
		for group in groups:
			total += int(group.count)
		cut(553, mid + 9, 23, 6, Color("#34412d77"))
		_portrait(groups[0].kind, 549, mid - 17)
		cut(575, mid + 4, 20, 13, INK, 2)
		center("%dX" % total, 585, mid + 6, GOLD)
		for col in 3:
			_position(row * 3 + col)
	_range_preview()
	if plan.selecting():
		_inspect_card(plan.role_in_hand(), plan.form_in_hand())
	elif plan.focus >= 0 and plan.focus < Plan.FIRST_SLOT:
		_inspect_card(plan.focus, 0)
	elif Plan.is_slot(plan.focus):
		var unit := model.unit_at(plan.focus - Plan.FIRST_SLOT)
		if not unit.is_empty():
			_inspect_card(unit.role, unit.form)
	elif model.wave_number == 4:
		_route_mark(5, 0, "STOP")
	elif model.wave_number == 8:
		_route_mark(4, 1, "TO N")
		_route_mark(8, 0, "TO S")


func _route_mark(tile: int, row: int, title: String) -> void:
	var x := Field.tile_x(tile)
	var y := Field.road_y(row)
	cut(x - 20, y - 17, 40, 12, INK, 2)
	center(title, x, y - 15, GOLD)
	box(x - 1, y - 4, 3, 10, GOLD)


func _position(index: int) -> void:
	var action := Plan.FIRST_SLOT + index
	var mid := Plan.rect(action).get_center()
	var unit := model.unit_at(index)
	var held := index == plan.sheet()
	var bench := index >= Formation.FIELD_SIZE
	var moving := plan.selecting() and plan.dialog == Plan.Dialog.NONE
	var pair := moving and model.can_merge(plan.origin, index, plan.offer)
	var legal := plan.offer < 0 or unit.is_empty() or pair
	var hover := moving and plan.focus == action and not held
	var ink := GOLD if held or pair else MINT
	if not legal:
		ink = CORAL
	if unit.is_empty():
		if hover:
			_sprite(plan.role_in_hand(), mid.x - 16, mid.y - 16,
				plan.form_in_hand(), Color(1, 1, 1, 0.8))
		else:
			var fill := Color("#211e2b85") if bench else Color("#35493485")
			cut(mid.x - 12, mid.y - 11, 24, 23, fill, 5)
			center("+", mid.x, mid.y - 4, ink if moving else LIGHT)
	else:
		cut(mid.x - 12, mid.y + 10, 24, 6, Color("#34412d77"))
		_sprite(unit.role, mid.x - 16, mid.y - 16, unit.form)
		if not bench:
			cut(mid.x + 9, mid.y + 4, 22, 12, INK, 2)
			center("U%02d" % unit.id, mid.x + 20, mid.y + 6, GOLD if held else LIGHT)
		if pair or unit.rank > 1:
			var left := mid.x - (16 if bench else 24)
			cut(left, mid.y - 15, 16, 12, INK, 2)
			center("+" if pair else "R%d" % unit.rank, left + 8, mid.y - 13, GOLD)
	if held or pair or hover or (moving and unit.is_empty()):
		for dx in [-1, 1]:
			for dy in [-1, 1]:
				var x: int = mid.x + dx * 15
				var y: int = mid.y + dy * 14
				box(x - (6 if dx == 1 else 0), y, 8, 2, ink)
				box(x, y - (6 if dy == 1 else 0), 2, 8, ink)


func _range_preview() -> void:
	if not Plan.is_slot(plan.focus):
		return
	var index := plan.focus - Plan.FIRST_SLOT
	if index >= Formation.FIELD_SIZE:
		return
	var role := plan.role_in_hand()
	var form := plan.form_in_hand()
	var occupant := model.unit_at(index)
	if role < 0 and not occupant.is_empty():
		role = occupant.role
		form = occupant.form
	if role < 0 or (plan.offer >= 0 and not occupant.is_empty()):
		return
	var span := Formation.reach_tiles(role, index, form)
	var y := Field.road_y(floori(index / 3.0)) + 17
	var x := Field.tile_x(span.y)
	var w := Field.tile_x(span.x) - x
	box(x - 2, y - 1, w + 5, 4, INK)
	box(x, y, w, 2, MINT)
	for edge in [x, x + w]:
		box(edge - 1, y - 2, 3, 6, LIGHT)


func _live_field(wave: Wave) -> void:
	if plan.inspected >= 0:
		var unit := model.unit_at(plan.inspected)
		_inspect_card(unit.role, unit.form)
	elif wave.state == Wave.State.PAUSED:
		panel(354, 88, 108, 33, DARK, RIM)
		center("PAUSED", 408, 96, GOLD, 2)
	for row in 3:
		var y := Field.road_y(row)
		cut(219, y - 11, 18, 22, Color("#322538cc"))
		center(["N", "M", "S"][row], 228, y - 4, LIGHT)
		box(237, y - 14, 2, 29, Color("#d2f59d99"))
	if wave.finished():
		return
	cut(226, 39, 84, 19, Color("#211e2bcc"))
	var time := "PAUSED" if wave.state == Wave.State.PAUSED else "%05.1fS" % wave.elapsed()
	center(time, 268, 45, LIGHT)
	cut(508, 39, 82, 19, Color("#211e2bcc"))
	center("%02d LEFT" % (wave.pending() + wave.enemies.size()), 549, 45, LIGHT)


func _watch_bell(wave: Wave) -> void:
	var fight := wave.combat
	panel(10, 282, 164, 70, DARK, Color("#865d70"))
	center("WATCH BELL  /  5S", 92, 293, GOLD)
	if wave.finished() or fight.bell_column >= 0 or fight.defenders.is_empty():
		var state := "NO DEFENDERS"
		if wave.finished():
			state = "WAVE OVER"
		elif fight.bell_left > 0:
			var seconds := float(fight.bell_left) / Combat.HZ
			state = "%s / %.1fS" % [Field.COLUMNS[fight.bell_column], seconds]
		elif fight.bell_column >= 0:
			state = "BELL SPENT"
		center(state, 92, 314, LIGHT)
		box(24, 332, 136, 4, INK)
		if not wave.finished() and fight.bell_left > 0:
			box(24, 332, roundi(136.0 * fight.bell_left / Combat.RING_TICKS), 4, GOLD)
		return
	for col in 3:
		var chosen := col == plan.bell_choice
		var action := Plan.FIRST_COLUMN + col
		var x := Plan.rect(action).get_center().x
		_button(action, "", JADE if chosen else PANEL, GOLD if chosen else RIM)
		var tint := LIGHT if plan.available(action) else MUTED
		center(str(col + 1), x, 315, GOLD if chosen else tint)
		center(Field.COLUMNS[col], x, 328, tint)


func _shop() -> void:
	stamp(STALL, Field.FOREST.position.x, Field.FOREST.position.y)
	for x in [374, 419]:
		box(x, 26, 4, 51, Color("#a99580"))
		for n in range(4, 10):
			box(x + 1, n * 8, 2, 5, LIGHT)
	panel(363, 74, 73, 36, PANEL, EDGE)
	center("SHOP", 399, 84, LIGHT, 2)
	_offer_details()
	panel(236, 174, 344, 94, PANEL, RIM)
	panel(245, 92, 104, 56, DARK, EDGE)
	center("STOCK", 297, 101, GOLD, 2)
	center("63 ITEMS", 297, 126, LIGHT)
	box(435, 182, 2, 76, RIM)
	for i in Gear.OFFERS:
		var index := Gear.stock_start(plan.stock_page) + i
		var entry: Dictionary = Gear.CATALOG[index]
		var x := Plan.rect(Plan.FIRST_STOCK + i).position.x
		var chosen := plan.item == index
		panel(x, 184, 52, 72, ACTIVE if chosen else DARK, WHITE if chosen else RIM)
		cell(ITEMS, index, x + 10, 190, 2)
		box(x + 6, 223, 40, 2, Gear.INKS[entry.grade])
		cut(x + 4, 227, 44, 23, PANEL)
		label("M", x + 10, 234, MUTED)
		center(str(entry.marks), x + 31, 231, GOLD, 2)
	var pages := ceili(float(Gear.CATALOG.size()) / Gear.OFFERS)
	_button(Plan.PREV_STOCK, "< PREV")
	cut(304, 270, 208, 21, INK)
	center("STOCK %02d/%02d  /  INSPECT ONLY" % [plan.stock_page + 1, pages], 408, 277, LIGHT)
	_button(Plan.NEXT_STOCK, "NEXT >")


func _offer_details() -> void:
	var item: Dictionary = Gear.CATALOG[plan.item]
	var level: Array = item.levels[0]
	var ink: Color = Gear.INKS[item.grade]
	panel(444, 40, 147, 124, PANEL, EDGE)
	cut(450, 46, 135, 22, DARK)
	center(item.name, 517, 53, LIGHT)
	center("%s / LV 1" % Gear.RARITIES[item.grade], 517, 74, ink)
	center(item.stat + "  " + level[0], 517, 88, GOLD)
	for line in level[1].size():
		label(level[1][line], 455, 104 + line * 11, WHITE)
	center("SAMPLE  /  %d MARKS" % item.marks, 517, 145, MUTED)
