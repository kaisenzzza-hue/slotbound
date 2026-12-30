extends "res://ui/pixel_canvas.gd"
## Navigation and inspection only. The selected page and highlighted item are the
## only content state. Hit regions are registered where their artwork is drawn.

enum Page { TITLE, FIELD, SHOP, HERO }

const ITEM_OFFSET := 4
const CAMP := preload("res://art/camp.png")
const FOREST := preload("res://art/crossing.png")
const STALL := preload("res://art/stall.png")
const ITEMS := preload("res://art/trinkets.png")
const NAMES := ["BOW", "PIKE", "WARD", "SPARK", "TIDE", "BELL", "BOW", "WARD"]
const ROLES := ["VOLLEY", "RUNNERS", "BREAK", "SPLASH", "SLOW", "SUPPORT", "RANGED", "BREAK"]
const GOODS := ["JAY FEATHER", "BRASS BELL", "LEAF GUARD", "ROSE TONIC", "FIELD NOTES"]
const PRICES := [3, 7, 2, 4, 2]
const NOTES := [
	["LIGHT AS AIR.", "+1 TILE OF", "BOW RANGE."],
	["THE OLD BELL", "RINGS FOR", "2 EXTRA SECONDS."],
	["A WOVEN SHIELD.", "GUARDS 1 GATE", "HEART."],
	["SWEET BRIAR.", "RESTORES ONE", "GATE HEART."],
	["FIRST HIT", "MARKS A TARGET", "FOR 3 SECONDS."]
]
const FIELD_POS := [Vector2i(312, 215), Vector2i(267, 185), Vector2i(362, 200),
	Vector2i(279, 246), Vector2i(373, 248)]
const TAB_Y := [56, 260, 220, 180]
const TAB_NAMES := ["HOME", "ROAD", "SHOP", "UNIT"]

var page: int = Page.TITLE
var selected_item := 1
var areas: Array[Rect2] = []
var destinations: Array[int] = []
var focus_index := -1
var pointer := Vector2(-1, -1)
var by_keyboard := false


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _draw() -> void:
	areas.clear()
	destinations.clear()
	if page == Page.TITLE:
		title_screen()
	else:
		chrome()
		if page == Page.SHOP:
			shop()
		else:
			field()
		if page == Page.HERO:
			hero_sheet()
		else:
			roster()
		tabs()
		item_strip()
	if not by_keyboard:
		focus_index = hit_at(pointer)
	mouse_default_cursor_shape = CURSOR_POINTING_HAND if hit_at(pointer) >= 0 else CURSOR_ARROW
	if focus_index >= 0 and focus_index < areas.size():
		var bounds := areas[focus_index]
		draw_rect(bounds, Color(1, 0.91, 0.63, 0.12))
		draw_rect(bounds.grow(-1), LIGHT, false, 2)


func target(x: int, y: int, w: int, h: int, destination: int) -> void:
	areas.append(Rect2(x, y, w, h))
	destinations.append(destination)


func hit_at(pos: Vector2) -> int:
	for i in areas.size():
		if areas[i].has_point(pos):
			return i
	return -1


func visit(destination: int) -> void:
	# Values after the four screen IDs are shop inspection targets.
	if destination >= ITEM_OFFSET:
		selected_item = destination - ITEM_OFFSET
		page = Page.SHOP
	else:
		page = destination
	focus_index = -1
	areas.clear()
	destinations.clear()
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		pointer = event.position
		var over := hit_at(pointer)
		if by_keyboard or over != focus_index:
			by_keyboard = false
			queue_redraw()
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			pointer = event.position
			by_keyboard = false
			var index := hit_at(pointer)
			if index >= 0:
				visit(destinations[index])
				accept_event()


func _input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return
	match key.keycode:
		KEY_1, KEY_2, KEY_3, KEY_4:
			by_keyboard = true
			visit(key.keycode - KEY_1)
		KEY_ESCAPE:
			by_keyboard = true
			visit(Page.TITLE)
		KEY_TAB, KEY_RIGHT, KEY_LEFT, KEY_UP, KEY_DOWN:
			if areas.is_empty():
				return
			by_keyboard = true
			var back := key.shift_pressed or key.keycode in [KEY_LEFT, KEY_UP]
			if focus_index < 0:
				focus_index = areas.size() - 1 if back else 0
			else:
				focus_index = posmod(focus_index + (-1 if back else 1), areas.size())
			queue_redraw()
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			if focus_index >= 0 and focus_index < destinations.size():
				visit(destinations[focus_index])
		_:
			return
	get_viewport().set_input_as_handled()


func marker(id: int, x: int, y: int, factor := 1) -> void:
	var size_px: int = 24 * factor
	var fill := ACTIVE if id >= 0 else Color("#894453")
	var code := "U" + str(id + 1) if id >= 0 else "E" + str(-id)
	cut(x + 4 * factor, y + 4 * factor, size_px, size_px, INK, 4 * factor)
	cut(x + 6 * factor, y + 6 * factor, 20 * factor, 20 * factor, fill, 3 * factor)
	center(code, x + 16 * factor, y + 12 * factor, WHITE, factor)


func title_screen() -> void:
	stamp(CAMP, 0, 0)
	# Layered lettering and small gold stars form the original wordmark.
	for d in [Vector2i(-4, 0), Vector2i(4, 0), Vector2i(0, -4), Vector2i(0, 8)]:
		glyphs("BELLWOOD", 154 + d.x, 37 + d.y, INK, 7, 4)
	glyphs("BELLWOOD", 154, 42, Color("#7d4250"), 7, 3)
	glyphs("BELLWOOD", 154, 37, Color("#edaf6c"), 7, 3)
	glyphs("BELLWOOD", 154, 37, LIGHT, 7, 1)
	box(184, 111, 63, 4, INK)
	box(393, 111, 63, 4, INK)
	box(185, 111, 61, 2, GOLD)
	box(394, 111, 61, 2, GOLD)
	star(174, 108)
	star(457, 108)
	center("WATCH", 320, 99, GOLD, 4)
	panel(241, 139, 158, 119, Color("#312437ed"), EDGE)
	var options := ["BATTLEFIELD", "SHOP", "UNIT"]
	for i in 3:
		var y := 147 + i * 35
		if i == 0:
			cut(247, y, 146, 33, Color("#604356"))
		else:
			box(259, y - 2, 122, 1, RIM)
		center(options[i], 320, y + 9, LIGHT if i == 0 else WHITE, 2)
		target(247, y, 146, 33, Page.FIELD + i)
	for i in 3:
		var x := 237 + 83 * i
		var item: int = [0, 1, 4][i]
		cut(x - 19, 283, 38, 33, Color("#2a1b3199"))
		cell(ITEMS, item, x - 16, 279, 2)
		center(["FEATHER", "BELL", "JOURNAL"][i], x, 319, LIGHT)
		target(x - 25, 276, 50, 53, ITEM_OFFSET + item)
	cut(223, 337, 194, 17, INK)
	center("UI PREVIEW  /  SAMPLE DATA", 320, 342, GOLD)


func chrome() -> void:
	box(0, 0, 640, 360, Color("#2b202e"))
	panel(182, 9, 450, 344, Color("#392d42"), Color("#56455c"))
	cut(192, 276, 427, 70, DARK)
	# Paper map and curled top left corner.
	cut(208, 28, 401, 281, Color("#917057"), 9)
	cut(209, 24, 399, 277, PAPER, 7)
	box(214, 28, 389, 268, Color("#af9d7d"))
	box(215, 29, 386, 266, LIGHT)
	panel(235, 0, 339, 25, PANEL, RIM)
	for x in [295, 347, 409, 470]:
		box(x, 6, 2, 13, RIM)
	cell(ITEMS, 4, 244, 4)
	label("14", 268, 8, GOLD)
	box(304, 9, 12, 5, CORAL)
	box(305, 7, 4, 3, CORAL)
	box(311, 7, 4, 3, CORAL)
	box(306, 14, 8, 2, CORAL)
	box(308, 16, 4, 2, CORAL)
	label("7", 325, 8, CORAL)
	cell(ITEMS, 2, 354, 4)
	label("5/9", 377, 8)
	cell(ITEMS, 1, 417, 4)
	label("1", 443, 8, BLUE)
	star(481, 8)
	label("BOSS IN 2", 500, 8, LIGHT)
	box(174, 0, 31, 35, Color("#ad926b"))
	box(178, 0, 23, 31, PAPER)
	cut(171, 29, 37, 8, Color("#c5ad80"), 2)
	glyphs("6", 184, 8, Color("#684537"), 2)


func tabs() -> void:
	for i in 4:
		var y: int = TAB_Y[i]
		var chosen := i == page
		panel(601, y, 39, 37, ACTIVE if chosen else PANEL, LIGHT if chosen else EDGE)
		match i:
			Page.TITLE:
				for row in 6:
					box(619 - row * 2, y + 6 + row, 3 + row * 4, 1, GOLD)
				box(614, y + 12, 13, 8, PAPER)
				box(619, y + 14, 4, 6, PANEL)
			Page.FIELD:
				cell(ITEMS, 2, 612, y + 5)
			Page.SHOP:
				cell(ITEMS, 1, 612, y + 5)
			Page.HERO:
				star(616, y + 9)
		center(TAB_NAMES[i], 620, y + 23, LIGHT)
		target(601, y, 39, 37, i)


func item_strip() -> void:
	for i in 5:
		var x := 222 + 46 * i
		var chosen := page == Page.SHOP and i == selected_item
		panel(x, 300, 44, 44, ACTIVE if chosen else PANEL, GOLD if chosen else RIM)
		cell(ITEMS, i, x + 6, 305, 2)
		target(x, 300, 44, 44, ITEM_OFFSET + i)
	panel(461, 304, 132, 36, DARK, EDGE)
	center("UI PREVIEW", 527, 310, GOLD, 2)
	center("SAMPLE DATA", 527, 329, MUTED)
	center("1 HOME   2 ROAD   3 SHOP   4 UNIT", 335, 349, MUTED)


func roster() -> void:
	for x in [32, 142]:
		box(x, 0, 5, 48, EDGE)
		for i in 7:
			box(x + 1, 7 * i, 3, 4, PAPER)
	panel(10, 39, 164, 236, Color("#513545"), Color("#936577"))
	cut(16, 46, 152, 222, DARK)
	cell(ITEMS, 1, 68, 1, 3)
	center("WATCH PARTY", 92, 54, LIGHT, 2)
	for i in 5:
		var y := 77 + i * 32
		cut(21, y, 142, 31, Color("#485755") if i == 0 else PANEL)
		marker(i, 24, y - 1)
		label(NAMES[i], 63, y + 6, GOLD if i == 0 else WHITE)
		label(ROLES[i], 63, y + 17, MUTED)
		for n in (3 if i == 0 else 1):
			star(125 + 11 * n, y + 11)
		if i == 0:
			target(21, y, 142, 31, Page.HERO)
	label("BENCH", 24, 248, MUTED)
	for i in 3:
		marker(i + 5, 62 + i * 34, 236)
	panel(10, 282, 164, 70, DARK, Color("#865d70"))
	label("POUCH", 22, 293, LIGHT)
	label("5/8", 140, 293, GOLD)
	for i in 8:
		var x := 24 + 36 * (i % 4)
		var y := 306 if i < 4 else 326
		cut(x, y, 28, 18, PANEL, 2)
		if i < 5:
			cell(ITEMS, i, x + 6, y + 1)
			target(x, y, 28, 18, ITEM_OFFSET + i)


func field() -> void:
	stamp(FOREST, 218, 32)
	cut(328, 40, 158, 17, INK)
	cut(332, 42, 150, 13, PANEL)
	center("4  5", 361, 45, MUTED)
	center("7  8", 454, 45, MUTED)
	star(331, 44)
	star(474, 44)
	cut(393, 36, 30, 26, Color("#713951"))
	center("6", 408, 41, WHITE, 2)
	for i in FIELD_POS.size():
		var pos: Vector2i = FIELD_POS[i]
		cut(pos.x + 5, pos.y + 26, 23, 6, Color("#34412d77"), 2)
		if i == 0:
			var line := LIGHT if page == Page.HERO else Color("#ffef9888")
			for dx in [0, 1]:
				for dy in [0, 1]:
					var x: int = pos.x + dx * 30
					var y: int = pos.y + dy * 30
					box(x - 6 * dx, y, 8, 2, line)
					box(x, y - 6 * dy, 2, 8, line)
		marker(i, pos.x, pos.y)
	target(308, 211, 40, 40, Page.HERO)
	for i in 3:
		var x: int = [507, 544, 563][i]
		var y: int = [220, 191, 241][i]
		cut(x + 4, y + 26, 24, 6, Color("#34412d77"), 2)
		marker(-i - 1, x, y)
	if page == Page.HERO:
		cut(349, 136, 101, 79, Color("#211e2bea"))
		label("BOW", 360, 143, WHITE, 2)
		box(356, 162, 87, 1, RIM)
		label("DAMAGE    24", 358, 169, MINT)
		label("REACH      4", 358, 181, BLUE)
		label("SHOT    0.8S", 358, 193, LIGHT)
		for i in 3:
			star(382 + i * 13, 204)


func shop() -> void:
	stamp(STALL, 218, 32)
	for x in [374, 419]:
		box(x, 0, 4, 77, Color("#a99580"))
		for n in 10:
			box(x + 1, n * 8, 2, 5, LIGHT)
	panel(363, 74, 73, 36, PANEL, EDGE)
	center("SHOP", 399, 84, LIGHT, 2)
	panel(457, 45, 123, 118, PANEL, EDGE)
	cut(463, 51, 111, 24, DARK)
	center(GOODS[selected_item], 518, 59, BLUE)
	var desc: Array = NOTES[selected_item]
	for line in desc.size():
		label(desc[line], 469, 87 + line * 14, WHITE)
	label("SAMPLE ITEM", 469, 143, GOLD)
	panel(236, 174, 344, 94, PANEL, RIM)
	panel(245, 92, 104, 56, DARK, EDGE)
	center("STOCK", 297, 103, GOLD, 2)
	center("5 SAMPLE ITEMS", 297, 128, LIGHT)
	box(435, 182, 2, 76, RIM)
	for i in 5:
		var x: int = [251, 309, 367, 453, 511][i]
		var chosen := selected_item == i
		panel(x, 184, 52, 72, ACTIVE if chosen else DARK, WHITE if chosen else RIM)
		cell(ITEMS, i, x + 10, 190, 2)
		cut(x + 4, 227, 44, 23, PANEL)
		cell(ITEMS, 4, x + 7, 230)
		label(str(PRICES[i]), x + 29, 231, GOLD, 2)
		target(x, 184, 52, 72, ITEM_OFFSET + i)
	center("SUPPLY POST  /  INSPECT ONLY", 408, 275, LIGHT)


func hero_sheet() -> void:
	panel(8, 10, 167, 341, PANEL, RIM)
	cut(14, 16, 155, 30, DARK)
	label("<", 20, 23, GOLD, 2)
	label("BOW", 39, 23, WHITE, 2)
	label("UNIT 01", 110, 27, LIGHT)
	target(14, 16, 155, 30, Page.FIELD)
	marker(0, 16, 45, 2)
	label("RANK 3", 82, 54, LIGHT, 2)
	for n in 3:
		star(82 + n * 15, 76)
	label("VOLLEY", 82, 92, MINT)
	box(18, 108, 146, 2, RIM)
	panel(17, 115, 149, 43, Color("#385447"), Color("#759779"))
	cell(ITEMS, 0, 22, 120, 2)
	label("BRIARSHOT", 58, 125, GOLD)
	label("PIERCE +2", 58, 140, WHITE)
	for i in 3:
		var y := 164 + i * 33
		panel(17, y, 149, 30, Color("#2c2131"), Color("#57465a"))
		cut(24, y + 5, 20, 20, INK)
		box(30, y + 8, 8, 7, RIM)
		box(32, y + 10, 4, 5, INK)
		box(28, y + 13, 12, 8, MUTED)
		box(33, y + 15, 2, 4, DARK)
		label("LOCKED", 65, y + 11, MUTED)
	label("ITEM SLOTS", 20, 269, LIGHT)
	label("2/3", 140, 269, GOLD)
	for i in 3:
		var x := 19 + i * 49
		panel(x, 282, 45, 43, DARK, EDGE if i < 2 else RIM)
		if i < 2:
			var item := i * 2
			cell(ITEMS, item, x + 6, 287, 2)
			target(x, 282, 45, 43, ITEM_OFFSET + item)
		else:
			center("EMPTY", x + 22, 300, MUTED)
	center("< BACK TO PARTY", 91, 333, GOLD)
	target(16, 328, 151, 18, Page.FIELD)
