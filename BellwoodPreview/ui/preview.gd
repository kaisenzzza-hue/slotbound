extends "res://ui/study_surface.gd"
## Screen studies only. All choices affect the preview in memory. The current
## drawing pass owns the only clickable and keyboard-focusable regions.

enum Page { TITLE, FIELD, SHOP, HERO }
enum Overlay { NONE, PROMOTION, RESULTS, PAUSE, SETTINGS }
enum Action {
	PROMOTE = 20, RESULTS, PAUSE, SETTINGS, BACK, PATH_A, PATH_B, RANK,
	SPEED, LABELS, SHADE, DEFAULTS,
	BOOK, PLAN, HELP, STATS, CORES, MERGE, CATALOG, UNIT_ART,
	PREV_GRADE, NEXT_GRADE, PREV_STOCK, NEXT_STOCK,
	IMPRINTS, BESTIARY, TRAITS,
}

# Page, class, action, enemy and item destinations occupy separate ranges.
const ENEMY_OFFSET := 200
const ITEM_OFFSET := 100
const TRAIT_OFFSET := 70
const CLASS_OFFSET := 10
const Samples := preload("res://ui/promotion_samples.gd")
const Guide := preload("res://ui/watch_book.gd")
const BOOK_LINKS := {
	Action.BOOK: Guide.View.INDEX, Action.PLAN: Guide.View.STAGE,
	Action.HELP: Guide.View.HELP, Action.STATS: Guide.View.STATS,
	Action.CORES: Guide.View.CORES, Action.MERGE: Guide.View.MERGE,
	Action.CATALOG: Guide.View.ITEMS,
	Action.IMPRINTS: Guide.View.IMPRINTS, Action.BESTIARY: Guide.View.BESTIARY,
	Action.TRAITS: Guide.View.TRAITS,
}
const CAMP := preload("res://art/camp.png")
const FOREST := preload("res://art/crossing.png")
const STALL := preload("res://art/stall.png")
const NAMES := ["BOW", "PIKE", "WARD", "SPARK", "TIDE", "BELL", "BOW", "WARD"]
const ROLES := ["VOLLEY", "RUNNERS", "BREAK", "SPLASH", "SLOW", "SUPPORT", "RANGED", "BREAK"]
const FIELD_POS := [Vector2i(312, 215), Vector2i(267, 185), Vector2i(362, 200),
	Vector2i(279, 246), Vector2i(373, 248)]
const TAB_Y := [56, 260, 220, 180]
const TAB_NAMES := ["HOME", "ROAD", "SHOP", "UNIT"]

var page: int = Page.TITLE
var selected_item := 1
var stock_page := 0
var stock_level := 0
var overlay := Overlay.NONE
var saved_focus := -1
var from_pause := false
var class_index := 0
var branch := 0
var u2_path := 0
var rank_target := 2
var show_mastery := false
var double_speed := false
var class_labels := false
var dark_backdrop := false
var return_to_book := false
var previous_overlay := Overlay.NONE
@onready var book: Guide = $FieldGuide


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	book.leave.connect(_leave_book)


func _leave_book(route: int, role: int) -> void:
	book.hide()
	by_keyboard = book.by_keyboard
	pointer = book.pointer
	match route:
		Guide.Exit.ROAD:
			visit(Page.FIELD)
		Guide.Exit.TITLE:
			visit(Page.TITLE)
		Guide.Exit.SHOP:
			if book.view == Guide.View.ITEMS:
				_select_stock(book.item_id, book.item_level)
			visit(Page.SHOP)
		Guide.Exit.RANK, Guide.Exit.RECAP:
			previous_overlay = overlay
			return_to_book = true
			visit(Action.PROMOTE if route == Guide.Exit.RANK else Action.RESULTS)
			class_index = role
			unit_grade = book.unit_grade
			if book.view in [Guide.View.TREE, Guide.View.UNITS]:
				branch = book.path_id
				u2_path = branch
				if book.view == Guide.View.UNITS:
					show_mastery = book.selected_form in [Form.MASTERY_A, Form.MASTERY_B]
			if book.view == Guide.View.MERGE and book.reverse_merge:
				rank_target = 1
		_:
			queue_redraw()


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
	if overlay != Overlay.NONE:
		# Discard the background links before building a modal's tab order.
		areas.clear()
		destinations.clear()
		box(0, 0, 640, 360, Color("#130f20e8") if dark_backdrop else Color("#130f20ab"))
		match overlay:
			Overlay.PROMOTION:
				promotion()
			Overlay.RESULTS:
				results()
			Overlay.PAUSE:
				pause_menu()
			Overlay.SETTINGS:
				settings()
	draw_focus()


func visit(destination: int) -> void:
	if destination >= TRAIT_OFFSET and destination < TRAIT_OFFSET + 3:
		book.inspect_trait_slot(destination - TRAIT_OFFSET)
		destination = Action.TRAITS
	if destination >= ENEMY_OFFSET and destination < ENEMY_OFFSET + Foes.CATALOG.size():
		book.inspect_enemy(destination - ENEMY_OFFSET)
		destination = Action.BESTIARY
	if return_to_book:
		if destination == Action.BACK or BOOK_LINKS.has(destination):
			return_to_book = false
			overlay = previous_overlay
			if destination == Action.CORES:
				book.select_socket(1)
			book.resume_view(BOOK_LINKS.get(destination, -1), by_keyboard, pointer)
			queue_redraw()
			return
		if destination <= Page.HERO:
			return_to_book = false
	if BOOK_LINKS.has(destination):
		book.unit_art = unit_art
		if destination == Action.CORES:
			book.select_socket(1)
		elif destination == Action.MERGE:
			book.role_id = 0
			book.unit_grade = PARTY_GRADES[0]
		elif destination == Action.CATALOG:
			book.inspect_item(selected_item, stock_level)
		elif destination == Action.IMPRINTS and book.u1_mark >= 0:
			book.imprint_id = book.u1_mark
			book.imprint_level = book.u1_level
		book.open_view(BOOK_LINKS[destination], by_keyboard, pointer)
		return
	var previous := overlay
	if destination >= ITEM_OFFSET:
		_select_stock(destination - ITEM_OFFSET)
		overlay = Overlay.NONE
		page = Page.SHOP
	elif destination >= Action.PROMOTE:
		study_action(destination)
	elif destination >= CLASS_OFFSET:
		class_index = destination - CLASS_OFFSET
		branch = 0
		u2_path = 0
	else:
		overlay = Overlay.NONE
		page = destination
	if previous == Overlay.NONE and overlay != Overlay.NONE:
		saved_focus = focus_index
	if overlay == Overlay.NONE:
		focus_index = saved_focus if destination == Action.BACK else -1
	elif previous != overlay:
		focus_index = 0 if by_keyboard else -1
	areas.clear()
	destinations.clear()
	queue_redraw()


func study_action(action: int) -> void:
	match action:
		Action.PROMOTE:
			overlay = Overlay.PROMOTION
			unit_grade = 0
			show_mastery = false
			class_index = 0
			branch = 0
			u2_path = 0
			rank_target = 2
		Action.PREV_STOCK, Action.NEXT_STOCK:
			var offset := -1 if action == Action.PREV_STOCK else 1
			var pages := ceili(float(Gear.CATALOG.size()) / Gear.OFFERS)
			stock_page = posmod(stock_page + offset, pages)
			_select_stock(Gear.stock_start(stock_page))
		Action.RESULTS:
			overlay = Overlay.RESULTS
		Action.PAUSE:
			overlay = Overlay.PAUSE
		Action.SETTINGS:
			from_pause = overlay == Overlay.PAUSE
			overlay = Overlay.SETTINGS
		Action.BACK:
			if overlay == Overlay.SETTINGS and from_pause:
				overlay = Overlay.PAUSE
			else:
				overlay = Overlay.NONE
		Action.PATH_A, Action.PATH_B:
			branch = action - Action.PATH_A
		Action.PREV_GRADE, Action.NEXT_GRADE:
			var step := -1 if action == Action.PREV_GRADE else 1
			unit_grade = posmod(unit_grade + step, Roster.GRADES.size())
		Action.RANK:
			# Keep the chosen path on the merge destination. The other
			# unit in the mastery example illustrates the opposite path.
			if show_mastery:
				branch = u2_path if rank_target == 2 else 1 - u2_path
			else:
				u2_path = branch if rank_target == 2 else 1 - branch
			show_mastery = not show_mastery
		Action.SPEED:
			double_speed = not double_speed
		Action.LABELS:
			class_labels = not class_labels
		Action.SHADE:
			dark_backdrop = not dark_backdrop
		Action.UNIT_ART:
			unit_art = not unit_art
		Action.DEFAULTS:
			double_speed = false
			class_labels = false
			dark_backdrop = false
			unit_art = true


func _input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return
	if book.visible:
		book.handle_key(key)
		get_viewport().set_input_as_handled()
		return
	match key.keycode:
		KEY_8, KEY_9:
			if overlay == Overlay.NONE:
				by_keyboard = true
				visit(Action.BOOK if key.keycode == KEY_8 else Action.PLAN)
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_P:
			if overlay != Overlay.NONE:
				if overlay == Overlay.PAUSE and key.keycode in [KEY_7, KEY_P]:
					by_keyboard = true
					visit(Action.BACK)
				get_viewport().set_input_as_handled()
				return
			by_keyboard = true
			match key.keycode:
				KEY_5:
					visit(Action.PROMOTE)
				KEY_6:
					visit(Action.RESULTS)
				KEY_7, KEY_P:
					visit(Action.PAUSE)
				_:
					visit(key.keycode - KEY_1)
		KEY_ESCAPE:
			by_keyboard = true
			visit(Page.TITLE if overlay == Overlay.NONE else Action.BACK)
		KEY_TAB, KEY_RIGHT, KEY_LEFT, KEY_UP, KEY_DOWN, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			navigate(key)
		_:
			return
	get_viewport().set_input_as_handled()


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
	study_link(Rect2i(548, 10, 82, 24), "SETTINGS", Action.SETTINGS)
	study_link(Rect2i(10, 10, 82, 24), "TUTORIAL", Action.HELP)
	study_link(Rect2i(94, 185, 132, 36), "9  PLAN A RUN", Action.PLAN, true)
	study_link(Rect2i(414, 185, 132, 36), "8  FIELD GUIDE", Action.BOOK)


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
	study_link(Rect2i(581, 1, 56, 23), "PAUSE", Action.PAUSE)
	panel(601, 97, 39, 37, Color("#574036"), GOLD)
	star(610, 107)
	star(622, 104)
	center("RANK", 620, 120, LIGHT)
	target(601, 97, 39, 37, Action.PROMOTE)
	panel(601, 138, 39, 37, PANEL, EDGE)
	for i in 3:
		box(612 + 6 * i, 154 - 4 * i, 4, 4 + 4 * i, MINT)
	center("RECAP", 620, 161, LIGHT)
	target(601, 138, 39, 37, Action.RESULTS)


func item_strip() -> void:
	for i in 5:
		var x := 222 + 46 * i
		var chosen := page == Page.SHOP and i == selected_item
		panel(x, 300, 44, 44, ACTIVE if chosen else PANEL, GOLD if chosen else RIM)
		cell(ITEMS, i, x + 6, 305, 2)
		box(x + 6, 337, 32, 2, Gear.INKS[Gear.CATALOG[i].grade])
		target(x, 300, 44, 44, ITEM_OFFSET + i)
	panel(461, 304, 132, 36, DARK, EDGE)
	center("8 GUIDE", 527, 310, GOLD, 2)
	center("SAMPLE DATA", 527, 329, MUTED)
	target(461, 304, 132, 36, Action.BOOK)
	center("1 HOME  2 ROAD  3 SHOP  4 UNIT  5 RANK  6 RECAP  7 PAUSE", 408, 349, MUTED)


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
		party_unit(i, 24, y - 1)
		var grade: int = PARTY_GRADES[i]
		label(NAMES[i], 63, y + 6, GOLD if i == 0 else WHITE)
		if unit_art:
			label("U%d" % (i + 1), 103, y + 6, BLUE)
		if grade > 0 and unit_art:
			var family := Roster.family(UNIT_TYPES[i], grade)
			var subtitle := "%s/%s" % [Roster.GRADES[grade], family[Form.BASE].name]
			label(subtitle, 59, y + 19, Roster.COLORS[grade])
			grade_line(grade, 59, y + 28, 54)
		else:
			label(ROLES[i], 63, y + 17, MUTED)
		for n in (3 if i == 0 else 1):
			star(125 + 11 * n, y + 11)
		if i == 0:
			target(21, y, 142, 31, Page.HERO)
	label("BENCH", 24, 248, MUTED)
	for i in 3:
		party_unit(i + 5, 62 + i * 34, 236)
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
		party_unit(i, pos.x, pos.y)
		if class_labels:
			var caption: String = "U%d %s" % [i + 1, NAMES[i]] if unit_art else NAMES[i]
			var width := caption.length() * 6 + 6
			cut(pos.x + 16 - (width >> 1), pos.y - 11, width, 12, INK, 2)
			center(caption, pos.x + 16, pos.y - 9, LIGHT)
	target(308, 211, 40, 40, Page.HERO)
	for i in Foes.ROAD_SAMPLE.size():
		var x: int = [507, 544, 563][i]
		var y: int = [220, 191, 241][i]
		var foe_id: int = Foes.ROAD_SAMPLE[i]
		cut(x + 4, y + 26, 24, 6, Color("#34412d77"), 2)
		enemy_sprite(foe_id, x, y)
		if class_labels:
			var threat: String = Foes.CATALOG[foe_id].role
			var width := threat.length() * 6 + 6
			cut(x + 16 - (width >> 1), y - 11, width, 12, INK, 2)
			center(threat, x + 16, y - 9, CORAL)
		target(x, y, 32, 32, ENEMY_OFFSET + foe_id)
	if page == Page.HERO:
		# Keep the stat panel clear of both the tokens and optional road labels.
		cut(349, 108, 101, 79, Color("#211e2bea"))
		label("BOW", 360, 115, WHITE, 2)
		box(356, 134, 87, 1, RIM)
		var hero: Dictionary = Roster.family(UNIT_TYPES[0], PARTY_GRADES[0])[Form.MASTERY_A]
		label("DAMAGE    %s" % hero.hit, 358, 141, MINT)
		label("REACH      %d" % hero.reach, 358, 153, BLUE)
		label("SHOT   %.2fS" % hero.interval, 358, 165, LIGHT)
		for i in 3:
			star(382 + i * 13, 176)


func _select_stock(index: int, level := 0) -> void:
	selected_item = index
	stock_level = level
	var first := Gear.stock_start(stock_page)
	if index < first or index >= first + Gear.OFFERS:
		stock_page = floori(float(index) / Gear.OFFERS)


func shop() -> void:
	stamp(STALL, 218, 32)
	for x in [374, 419]:
		box(x, 0, 4, 77, Color("#a99580"))
		for n in 10:
			box(x + 1, n * 8, 2, 5, LIGHT)
	panel(363, 74, 73, 36, PANEL, EDGE)
	center("SHOP", 399, 84, LIGHT, 2)
	_offer_details()
	panel(236, 174, 344, 94, PANEL, RIM)
	panel(245, 92, 104, 56, DARK, EDGE)
	center("STOCK", 297, 101, GOLD, 2)
	study_link(Rect2i(250, 120, 94, 23), "ALL 63 ITEMS >", Action.CATALOG)
	box(435, 182, 2, 76, RIM)
	for i in Gear.OFFERS:
		var index := Gear.stock_start(stock_page) + i
		var entry: Dictionary = Gear.CATALOG[index]
		var x: int = [251, 309, 367, 453, 511][i]
		var chosen := selected_item == index
		panel(x, 184, 52, 72, ACTIVE if chosen else DARK, WHITE if chosen else RIM)
		cell(ITEMS, index, x + 10, 190, 2)
		box(x + 6, 223, 40, 2, Gear.INKS[entry.grade])
		cut(x + 4, 227, 44, 23, PANEL)
		label("M", x + 10, 234, MUTED)
		center(str(entry.marks), x + 31, 231, GOLD, 2)
		target(x, 184, 52, 72, ITEM_OFFSET + index)
	var pages := ceili(float(Gear.CATALOG.size()) / Gear.OFFERS)
	study_link(Rect2i(236, 270, 65, 21), "< PREV", Action.PREV_STOCK)
	cut(304, 270, 208, 21, INK)
	center("STOCK %02d/%02d  /  INSPECT ONLY" % [stock_page + 1, pages], 408, 277, LIGHT)
	study_link(Rect2i(515, 270, 65, 21), "NEXT >", Action.NEXT_STOCK)


func _offer_details() -> void:
	var item: Dictionary = Gear.CATALOG[selected_item]
	var level: Array = item.levels[stock_level]
	var ink: Color = Gear.INKS[item.grade]
	panel(444, 40, 147, 124, PANEL, EDGE)
	cut(450, 46, 135, 22, DARK)
	center(item.name, 517, 53, LIGHT)
	center("%s / LV %d" % [Gear.RARITIES[item.grade], stock_level + 1], 517, 74, ink)
	center(item.stat + "  " + level[0], 517, 88, GOLD)
	for line in level[1].size():
		label(level[1][line], 455, 104 + line * 11, WHITE)
	center("SAMPLE  /  %d MARKS" % item.marks, 517, 145, MUTED)


func hero_sheet() -> void:
	panel(8, 10, 167, 341, PANEL, RIM)
	cut(14, 16, 155, 30, DARK)
	label("<", 20, 23, GOLD, 2)
	label("BOW", 39, 23, WHITE, 2)
	label("UNIT 01", 110, 27, LIGHT)
	target(14, 16, 155, 30, Page.FIELD)
	party_unit(0, 16, 45, 2)
	label("RANK 3", 82, 54, LIGHT, 2)
	for n in 3:
		star(82 + n * 15, 76)
	var family := Roster.family(UNIT_TYPES[0], PARTY_GRADES[0])
	label(Roster.GRADES[PARTY_GRADES[0]] + " / " + family[Form.BRANCH_A].name, 80, 92, MINT)
	box(18, 108, 146, 2, RIM)
	panel(17, 115, 149, 43, Color("#385447"), Color("#759779"))
	cell(ITEMS, 0, 22, 120, 2)
	label(family[Form.MASTERY_A].name, 58, 125, GOLD)
	label(family[Form.MASTERY_A].skill, 58, 140, WHITE)
	study_link(Rect2i(17, 161, 149, 22), "COMPARE BRANCHES >", Action.PROMOTE, true)
	study_link(Rect2i(17, 186, 149, 22), "MERGE PREVIEW >", Action.MERGE)
	panel(17, 211, 149, 30, DARK, RIM)
	if book.u1_mark >= 0:
		imprint_icon(book.u1_mark, 21, 214)
		var mark: Dictionary = Marks.CATALOG[book.u1_mark]
		label("IMPRINT " + Marks.LEVELS[book.u1_level] + "  >", 51, 217, MUTED)
		label(mark.name, 51, 228, Roster.COLORS[mark.grade])
	else:
		center("EMPTY IMPRINT  >", 91, 222, MUTED)
	target(17, 211, 149, 30, Action.IMPRINTS)
	label("TRAITS", 20, 252, LIGHT)
	for i in book.u1_traits.size():
		var x := 66 + 34 * i
		panel(x, 243, 31, 26, DARK, RIM)
		trait_icon(book.u1_traits[i], x + 3, 244)
		target(x, 243, 31, 26, TRAIT_OFFSET + i)
	label("ITEM SLOTS", 20, 272, LIGHT)
	label("2/3", 140, 272, GOLD)
	for i in 3:
		var x := 19 + i * 49
		panel(x, 282, 45, 43, DARK, EDGE if i < 2 else RIM)
		if i < 2:
			var item := i * 2
			cell(ITEMS, item, x + 6, 287, 2)
			box(x + 6, 318, 32, 2, Gear.INKS[Gear.CATALOG[item].grade])
			target(x, 282, 45, 43, ITEM_OFFSET + item)
		else:
			center("EMPTY", x + 22, 300, MUTED)
	center("< BACK TO PARTY", 91, 333, GOLD)
	target(16, 328, 151, 18, Page.FIELD)


func _branch_card(sample: Array, index: int) -> void:
	var x := 86 + 240 * index
	var chosen := branch == index
	var accent := MINT if index == 0 else BLUE
	var tint := Color("#304745") if index == 0 else Color("#343f59")
	panel(x, 131, 228, 135, tint if chosen else PANEL, GOLD if chosen else RIM)
	cut(x + 6, 137, 216, 59, DARK)
	for step in 2:
		var form := promotion_form(index, step == 1)
		var unit: Dictionary = sample[form]
		var y := 141 + 62 * step
		if unit_art:
			unit_sprite(class_index, form, x + 11, y + 9)
		elif step == 0:
			var role := Roster.profile_index(class_index, unit_grade)
			_emblem(Samples.CLASSES[role]["icons"][index], x + 16, y + 14, accent)
		var title := "R%d / %s" % [step + 2, unit.name]
		if step == 0 and show_mastery:
			title += " / U%d" % (2 if index == u2_path else 1)
		var left := x + 48
		label(title, left, y, LIGHT)
		label(Roster.stats(unit), left, y + 11, accent)
		label(unit.skill + " / " + Roster.timing(unit), left, y + 22, GOLD)
		label(unit.effect[0], left, y + 33)
		label(unit.effect[1], left, y + 44)
	if chosen:
		star(x + 204, 141)
	target(x, 131, 228, 135, Action.PATH_A + index)


func promotion() -> void:
	# Standalone example. U1 and U2 here are a matching pair, not the road roster.
	var sample := Roster.family(class_index, unit_grade)
	var selected: Dictionary = sample[promotion_form(branch)]
	var other: Dictionary = sample[promotion_form(1 - branch)]
	var heading := "CHOOSE THE DESTINATION" if show_mastery else "CHOOSE A BRANCH"
	_study_frame(508, 328, heading, "PROMOTION / " + Roster.GRADES[unit_grade])
	study_link(Rect2i(82, 33, 82, 24), "< GRADE", Action.PREV_GRADE)
	study_link(Rect2i(476, 33, 82, 24), "GRADE >", Action.NEXT_GRADE)
	grade_line(unit_grade, 274, 41, 92)
	_promotion_classes()
	_promotion_pair(sample)
	_branch_card(sample, 0)
	_branch_card(sample, 1)
	cut(86, 272, 468, 20, INK)
	if show_mastery:
		var kept := 2 if branch == u2_path else 1
		var keep := "KEEP U%d / %s" % [kept, selected.name]
		var lose := "LOSE U%d / %s" % [3 - kept, other.name]
		label(keep, 96, 279, MINT)
		label(lose, 254, 279, CORAL)
		label("> " + sample[promotion_form(branch, true)].name, 445, 279, GOLD)
	else:
		var result := "U%d  /  %s  /  %s" % [rank_target, sample[Form.BASE].name, selected.name]
		label(result, 96, 279, GOLD)
		var lost := "U1 LEAVES THE WEST POST" if rank_target == 2 else "U2 LEAVES THE EAST POST"
		label(lost, 404, 279, MUTED)
	study_link(Rect2i(86, 299, 114, 29), "< BACK", Action.BACK)
	# The highlighted path has its own example, independent of the road's U1.
	var offer: int = [29, 27][branch] if show_mastery else [12, 19][branch]
	var badge: Dictionary = Traits.CATALOG[offer]
	trait_icon(offer, 210, 301)
	label("TRAIT / " + Traits.RARITIES[badge.grade], 240, 303, Traits.INKS[badge.grade])
	label(badge.name + "  " + badge["values"][0], 240, 316, LIGHT)
	var next := "RANK 2 CHOICE" if show_mastery else "RANK 3 PREVIEW"
	study_link(Rect2i(392, 299, 162, 29), next + "  >", Action.RANK, true)


func _promotion_classes() -> void:
	if unit_grade == Roster.SPECIAL:
		center("LANTERN MOTH   /   SPECIAL FAMILY", 320, 81, Roster.COLORS[unit_grade])
		return
	for i in Roster.MAIN_CLASSES:
		var x := 86 + i * 78
		var active := i == class_index
		var role: String = Samples.CLASSES[i]["name"]
		cut(x, 74, 74, 21, ACTIVE if active else PANEL)
		center(role, x + 37, 81, WHITE if active else MUTED)
		if active:
			box(x + 7, 93, 60, 2, LIGHT)
		target(x, 74, 74, 21, CLASS_OFFSET + i)


func _promotion_pair(sample: Array) -> void:
	if unit_art:
		label("U1", 80, 109, LIGHT)
		unit_sprite(class_index, promotion_form(1 - u2_path) if show_mastery else Form.BASE, 92, 97)
		label("+", 125, 109, GOLD)
		label("U2", 135, 109, LIGHT)
		unit_sprite(class_index, promotion_form(u2_path) if show_mastery else Form.BASE, 147, 97)
	else:
		marker(0, 84, 97)
		label("+", 121, 109, GOLD)
		marker(1, 132, 97)
	var rank := 2 if show_mastery else 1
	label("RANK %d PAIR  >  RANK %d" % [rank, rank + 1], 186, 109, LIGHT)
	var before: Dictionary = sample[promotion_form(branch) if show_mastery else Form.BASE]
	var after: Dictionary = sample[promotion_form(branch, show_mastery)]
	label("BASE HIT   %s > %s" % [before.hit, after.hit], 379, 109, BLUE)


func results() -> void:
	# Wave 6: 2 north + 2 splitters and 4 fragments + 3 south.
	_study_frame(416, 302, "WAVE 6 CLEARED", "ROAD REPORT")
	var totals := ["11", "0", "7/10"]
	var captions := ["DEFEATED", "ESCAPED", "GATE HEARTS"]
	for i in 3:
		var x := 130 + i * 128
		cut(x, 89, 124, 43, PANEL)
		center(totals[i], x + 62, 96, CORAL if i == 2 else LIGHT, 2)
		center(captions[i], x + 62, 117, MUTED)
	center("NORTH 2   /   MIDDLE 6 INCLUDING 4 FRAGMENTS   /   SOUTH 3", 320, 141)
	cut(130, 158, 380, 30, Color("#385147"))
	cell(ITEMS, 4, 143, 165)
	label("+2 SUPPLIES", 167, 169, LIGHT)
	label("+2 MARKS", 266, 169, GOLD)
	study_link(Rect2i(366, 159, 139, 26), "CORE SLOT 2 OPEN >", Action.CORES)
	_stone_recap()
	box(132, 222, 376, 1, RIM)
	center("WAVE 7 FORECAST", 320, 228, GOLD)
	for i in 3:
		var x := 192 + 128 * i
		center(["NORTH", "MIDDLE", "SOUTH"][i], x, 245, MUTED)
		center(["4 RUNNERS / 1 MARCHER", "1 CHARGE", "2 SPLITTERS"][i], x, 259, LIGHT)
	study_link(Rect2i(130, 282, 74, 30), "< BACK", Action.BACK)
	study_link(Rect2i(211, 282, 74, 30), "STATS", Action.STATS)
	study_link(Rect2i(292, 282, 74, 30), "SHOP", Page.SHOP)
	study_link(Rect2i(373, 282, 137, 30), "ROAD PREVIEW >", Page.FIELD, true)


func _stone_recap() -> void:
	# This report always illustrates wave 6, regardless of the chapter being edited.
	var id: int = book.objectives[1]
	if id < 0:
		center("RIVER BEND / FATE STONE SKIPPED", 320, 202, MUTED)
		return
	var stone: Dictionary = Fate.CATALOG[id]
	var ink: Color = Fate.INKS[stone.grade]
	stone_icon(id, 131, 189)
	label("%s / %s / %s" % [Fate.GRADES[stone.grade], stone.name, stone.label], 169, 195, ink)
	label(stone.reward, 169, 208, MINT)
	var width := floori(84.0 / stone.goal)
	for i in stone.goal:
		box(362 + width * i, 195, width - 2, 7, ink if i < stone.sample else RIM)
	center("%d/%d" % [stone.sample, stone.goal], 479, 195, LIGHT)
	center(Fate.time_text(stone, 1), 470, 208, GOLD)


func pause_menu() -> void:
	_study_frame(302, 240, "PAUSED", "FLOW PREVIEW")
	var speed := "2X" if double_speed else "1X"
	center("WAVE 6  /  7 HEARTS  /  SPEED " + speed, 320, 124, MUTED)
	study_link(Rect2i(203, 145, 234, 34), "RESUME PREVIEW", Action.BACK, true)
	study_link(Rect2i(203, 186, 234, 34), "SETTINGS", Action.SETTINGS)
	study_link(Rect2i(203, 227, 234, 34), "TITLE MENU", Page.TITLE)
	center("ESC TO RETURN", 320, 274, MUTED)


func settings() -> void:
	_study_frame(364, 256, "SETTINGS", "PREVIEW")
	var values := [
		"2X" if double_speed else "1X",
		"ON" if class_labels else "OFF",
		"DARK" if dark_backdrop else "SOFT",
		"ART" if unit_art else "IDS",
	]
	var titles := ["SPEED SAMPLE", "ROAD CLASS LABELS", "PANEL BACKDROP", "UNIT DISPLAY"]
	var actions := [Action.SPEED, Action.LABELS, Action.SHADE, Action.UNIT_ART]
	for i in actions.size():
		var y := 109 + 30 * i
		cut(159, y, 322, 27, PANEL)
		label(titles[i], 171, y + 10, LIGHT)
		cut(391, y + 3, 84, 21, INK)
		center("<  " + values[i] + "  >", 433, y + 10, MINT)
		target(159, y, 322, 27, actions[i])
	center("SESSION ONLY  /  SPEED CHANGES THE READOUT ONLY", 320, 232, MUTED)
	study_link(Rect2i(159, 255, 153, 32), "RESET DEFAULTS", Action.DEFAULTS)
	study_link(Rect2i(326, 255, 155, 32), "BACK", Action.BACK, true)
