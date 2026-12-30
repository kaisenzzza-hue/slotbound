extends "res://ui/guide_collections.gd"
## Full-screen sample pages. Hidden while the original road or rank study has input.

signal leave(route: int, role: int)

enum View {
	INDEX, STAGE, FORMATION, MERGE, CORES, STONES, UNITS, ITEMS, TREE,
	BADGES, STATS, VICTORY, DEFEAT, SCORES, HELP, CONFIRM,
	IMPRINTS, BESTIARY, TRAITS,
}
enum Exit { RETURN, TITLE, ROAD, SHOP, RANK, RECAP }
enum Cmd {
	BACK = 30, CLOSE, ROAD, TITLE, SHOP, RANK, RECAP, NEXT, PREV,
	SWAP, SOCKET, SKIP, CANCEL_MOVE, TAKE_STONE,
	PREVIEW_MARK, CLEAR_MARK, PREVIEW_TRAIT, RESET_TRAITS,
}

const GRADE := 50
const TAB := 200
const FILTER := 400
const Cores := preload("res://ui/core_catalog.gd")
const CORE_ART := preload("res://art/watch-cores.png")
const Data := preload("res://ui/guide_data.gd")
const Samples := preload("res://ui/promotion_samples.gd")
const ICONS := preload("res://art/guide.png")
const CAMP := preload("res://art/camp.png")
const FOREST := preload("res://art/crossing.png")
const TITLES := [
	"FIELD GUIDE", "STAGE AND DIFFICULTY", "BATTLE PREPARATION", "MERGE UNITS",
	"FORMATION CORES", "FATE STONES", "UNIT COLLECTION", "ITEM COLLECTION",
	"UPGRADE TREE", "ACHIEVEMENTS", "BATTLE STATISTICS", "VICTORY", "DEFEAT",
	"LEADERBOARD", "HOW TO PLAY", "REVIEW FORMATION",
	"IMPRINTS", "BESTIARY", "TRAITS",
]
const SECTIONS := [
	[View.STAGE, View.STONES, View.CORES, View.FORMATION, View.MERGE, View.HELP],
	[View.UNITS, View.ITEMS, View.TREE, View.IMPRINTS, View.TRAITS, View.BESTIARY],
	[View.BADGES, View.STATS, View.VICTORY, View.DEFEAT, View.SCORES, Cmd.RECAP],
]
const SYMBOLS := [[10, 12, 11, 15, 0, 10], [4, 7, 9, 0, 0, 0], [14, 8, 13, 15, 14, 5]]
const INITIAL_POSTS := [1, -1, 2, -1, 0, -1, 3, 4, -1, 5, 6, 7]
const EXITS := {
	Cmd.CLOSE: Exit.RETURN, Cmd.TITLE: Exit.TITLE, Cmd.ROAD: Exit.ROAD,
	Cmd.SHOP: Exit.SHOP, Cmd.RANK: Exit.RANK, Cmd.RECAP: Exit.RECAP,
}

var view: int = View.INDEX
var history: Array[Vector2i] = []
var chapter := 0
var difficulty := 1
var role_id := 0
var item_id := 0
var item_filter := 0
var item_level := 0
var core_id := 5
var core_filter := 1
var sockets: Array[int] = [2, 5]
var socket := 1
var highlighted_core := -1
var objectives: Array[int] = [0, 3, 5]
var inspecting: Array[int] = [1, 2, 4]
var seats: Array = INITIAL_POSTS.duplicate()
var held := -1
var reverse_merge := false
var lesson := 0
var stat_column := 1
var score_column := 1
var badge_id := 0
var path_id := 0
var selected_form: int = Form.BASE


func open_view(section: int, keyboard: bool, position_in_view: Vector2) -> void:
	history.clear()
	view = section
	held = -1
	by_keyboard = keyboard
	pointer = position_in_view
	show()
	_refresh(0)


func resume_view(section: int, keyboard: bool, position_in_view: Vector2) -> void:
	by_keyboard = keyboard
	pointer = position_in_view
	show()
	if section >= 0:
		_go(section)
	else:
		_refresh(focus_index)


func handle_key(key: InputEventKey) -> void:
	if key.keycode == KEY_ESCAPE:
		by_keyboard = true
		visit(Cmd.BACK)
	else:
		navigate(key)


func _refresh(index: int) -> void:
	areas.clear()
	destinations.clear()
	focus_index = index if by_keyboard else -1
	queue_redraw()


func _go(section: int) -> void:
	if section == View.IMPRINTS and view == View.UNITS:
		imprint_id = Marks.family_mark(role_id, unit_grade)
		imprint_level = 0
	if section == View.BESTIARY and view == View.STAGE:
		inspect_enemy(Foes.WATCH_BOSSES[chapter])
	if section == View.INDEX:
		history.clear()
	elif view != section:
		# A cross-link back to an earlier screen must not make a cycle.
		var prior := -1
		for i in history.size():
			if history[i].x == section:
				prior = i
				break
		if prior >= 0:
			history.resize(prior)
		else:
			history.append(Vector2i(view, focus_index))
	view = section
	held = -1
	_refresh(0)


func visit(destination: int) -> void:
	if destination == Cmd.BACK:
		if history.is_empty():
			leave.emit(Exit.RETURN, role_id)
		else:
			var previous: Vector2i = history.pop_back()
			view = previous.x
			held = -1
			_refresh(previous.y)
		return
	if EXITS.has(destination):
		leave.emit(EXITS[destination], role_id)
		return
	if destination < Cmd.BACK:
		_go(destination)
		return
	if destination >= FILTER:
		core_filter = destination - FILTER
		for i in Cores.CATALOG.size():
			if Cores.matches_filter(Cores.CATALOG[i], core_filter):
				core_id = i
				break
	elif destination >= LEVEL:
		if view == View.IMPRINTS:
			imprint_level = destination - LEVEL
		elif view == View.TRAITS:
			trait_value = destination - LEVEL
		else:
			item_level = destination - LEVEL
	elif destination >= TAB:
		_select_tab(destination - TAB)
	elif destination >= PICK:
		_select_entry(destination - PICK)
	elif destination >= GRADE:
		unit_grade = destination - GRADE
	else:
		_command(destination)
	_refresh(focus_index)


func _command(code: int) -> void:
	match code:
		Cmd.PREVIEW_TRAIT:
			if trait_warning().is_empty():
				u1_traits[trait_slot] = trait_id
				u1_values[trait_slot] = trait_value
		Cmd.RESET_TRAITS:
			reset_traits()
		Cmd.PREVIEW_MARK:
			u1_mark = imprint_id
			u1_level = imprint_level
		Cmd.CLEAR_MARK:
			u1_mark = -1
		Cmd.NEXT:
			lesson = mini(lesson + 1, Data.LESSONS.size() - 1)
		Cmd.PREV:
			lesson = maxi(0, lesson - 1)
		Cmd.SWAP:
			reverse_merge = not reverse_merge
		Cmd.SOCKET:
			if _can_socket():
				sockets[socket] = core_id
				highlighted_core = socket
		Cmd.SKIP:
			objectives[chapter] = -1
		Cmd.TAKE_STONE:
			var previous := objectives[chapter]
			objectives[chapter] = inspecting[chapter]
			if previous < 0:
				var choices: Array = Fate.CHAPTER_IDS[chapter]
				previous = choices[1] if objectives[chapter] == choices[0] else choices[0]
			inspecting[chapter] = previous
		Cmd.CANCEL_MOVE:
			held = -1


func _select_tab(index: int) -> void:
	match view:
		View.TRAITS:
			select_trait_tab(index)
		View.BESTIARY:
			select_enemy_tab(index)
		View.STAGE:
			difficulty = index
		View.STONES:
			chapter = index
		View.CORES:
			select_socket(index)
		View.ITEMS:
			item_filter = index
			for i in Gear.CATALOG.size():
				if Gear.matches_filter(Gear.CATALOG[i], item_filter):
					item_id = i
					item_level = 0
					break
		View.UNITS:
			selected_form = index
			path_id = 1 if index >= Form.BRANCH_B else 0
		View.TREE:
			path_id = index
			selected_form = promotion_form(index, true)
		View.STATS:
			stat_column = index + 1
		View.SCORES:
			score_column = index + 1


func _select_entry(index: int) -> void:
	match view:
		View.TRAITS:
			inspect_trait(index)
		View.IMPRINTS:
			imprint_id = index
		View.BESTIARY:
			enemy_id = index
		View.STAGE:
			chapter = index
		View.STONES:
			if objectives[chapter] != index:
				inspecting[chapter] = index
		View.CORES:
			core_id = index
		View.ITEMS:
			item_id = index
			item_level = 0
		View.UNITS, View.TREE, View.MERGE:
			role_id = index
		View.BADGES:
			badge_id = index
		View.HELP:
			lesson = index
		View.FORMATION:
			if index >= seats.size():
				var slot := index - seats.size()
				highlighted_core = -1 if highlighted_core == slot else slot
				return
			if held == -1:
				if seats[index] != -1:
					held = index
			else:
				var old: int = seats[held]
				seats[held] = seats[index]
				seats[index] = old
				held = -1


func _draw() -> void:
	areas.clear()
	destinations.clear()
	stamp(CAMP, 0, 0)
	box(0, 0, 640, 360, Color("#190f22a0"))
	_study_frame(586, 332, TITLES[view], "BELLWOOD")
	match view:
		View.INDEX:
			_index()
		View.STAGE:
			_stage()
		View.FORMATION:
			_formation()
		View.MERGE:
			_merge()
		View.CORES:
			_cores()
		View.STONES:
			_stones()
		View.UNITS:
			_units()
		View.IMPRINTS:
			_imprints()
			_link(147, 102, "CLEAR U1", Cmd.CLEAR_MARK)
			_link(258, 156, "UNIT COLLECTION", View.UNITS)
			_link(423, 169, "PREVIEW ON U1 >", Cmd.PREVIEW_MARK, true)
		View.TRAITS:
			_traits(TAB)
			_link(147, 110, "RESET U1", Cmd.RESET_TRAITS)
			_link(266, 130, "IMPRINTS", View.IMPRINTS)
			if trait_warning().is_empty():
				_link(405, 188, "PREVIEW ON U1 >", Cmd.PREVIEW_TRAIT, true)
			else:
				cut(405, 299, 188, 29, DARK)
				center("CHOOSE ANOTHER SLOT", 499, 310, MUTED)
		View.BESTIARY:
			var active := enemy_tab()
			for i in Foes.REGIONS.size() + 1:
				var tab: String = "BOSSES" if i == Foes.REGIONS.size() else Foes.REGIONS[i]
				_option(Rect2i(47 + 78 * i, 69, 75, 21), tab, TAB + i, i == active)
			_bestiary()
			_link(147, 129, "CHAPTERS", View.STAGE)
			_link(285, 139, "IMPRINTS", View.IMPRINTS)
			_link(433, 160, "ROAD PREVIEW >", Cmd.ROAD, true)
		View.ITEMS:
			_items()
		View.TREE:
			_tree()
		View.BADGES:
			_badges()
		View.STATS:
			_stats()
		View.VICTORY, View.DEFEAT:
			_outcome()
		View.SCORES:
			_scores()
		View.HELP:
			_tutorial()
		View.CONFIRM:
			_confirm()
	if view != View.INDEX:
		study_link(Rect2i(46, 32, 66, 22), "GUIDE", View.INDEX)
	study_link(Rect2i(526, 32, 65, 22), "CLOSE", Cmd.CLOSE)
	study_link(Rect2i(47, 299, 90, 29), "< BACK", Cmd.BACK)
	if focus_index >= areas.size():
		focus_index = 0
	draw_focus()


func _link(x: int, w: int, text: String, action: int, primary := false) -> void:
	study_link(Rect2i(x, 299, w, 29), text, action, primary)


func _option(rect: Rect2i, caption: String, code: int, active: bool) -> void:
	var p := rect.position
	var s := rect.size
	cut(p.x, p.y, s.x, s.y, ACTIVE if active else PANEL)
	center(caption, p.x + (s.x >> 1), p.y + ((s.y - 8) >> 1), WHITE if active else MUTED)
	if active:
		box(p.x + 6, p.y + s.y - 2, s.x - 12, 2, GOLD)
	target(p.x, p.y, s.x, s.y, code)


func _classes() -> void:
	for i in Roster.GRADES.size():
		var x := 48 + 68 * i
		_option(Rect2i(x, 70, 65, 20), Roster.GRADES[i], GRADE + i, unit_grade == i)
		grade_line(i, x + 6, 88, 53)
		if unit_grade == i:
			box(x + 6, 70, 53, 2, LIGHT)
	if unit_grade == Roster.SPECIAL:
		center("LANTERN MOTH   /   SPECIAL FAMILY   /   5 FORMS", 320, 99, Roster.COLORS[unit_grade])
		return
	for i in Roster.MAIN_CLASSES:
		_option(Rect2i(48 + 91 * i, 94, 87, 18), Samples.CLASSES[i]["name"], PICK + i, role_id == i)


func _index() -> void:
	var groups := ["PREPARE", "COLLECTIONS", "REPORTS"]
	for col in 3:
		var x := 47 + col * 184
		center(groups[col], x + 88, 74, GOLD)
		for row in SECTIONS[col].size():
			var y := 87 + 34 * row
			var dest: int = SECTIONS[col][row]
			var title: String = TITLES[dest] if dest != Cmd.RECAP else "WAVE RECAP"
			panel(x, y, 177, 31, PANEL, RIM)
			if dest == View.STONES:
				stone_icon(inspecting[chapter] if objectives[chapter] < 0 else objectives[chapter],
					x + 3, y - 1)
			elif dest == View.IMPRINTS:
				imprint_icon(imprint_id, x + 6, y + 3)
			elif dest == View.TRAITS:
				trait_icon(trait_id, x + 6, y + 3)
			elif dest == View.BESTIARY:
				enemy_sprite(enemy_id, x + 3, y - 1)
			else:
				cell(ICONS, SYMBOLS[col][row], x + 9, y + 7)
			label(title, x + 37, y + 11, LIGHT)
			label(">", x + 161, y + 11, GOLD)
			target(x, y, 177, 31, dest)
	_link(148, 106, "TITLE", Cmd.TITLE)
	_link(264, 126, "ROAD PREVIEW", Cmd.ROAD)
	_link(399, 194, "PLAN A RUN  >", View.STAGE, true)


func _stage() -> void:
	var zone: Array = Data.CHAPTERS[chapter]
	panel(47, 76, 204, 212, PANEL, EDGE)
	stamp(FOREST, 54, 83, 1)
	cut(63, 92, 95, 18, DARK)
	label("FOREST ROAD", 76, 98, LIGHT)
	enemy_sprite(Foes.WATCH_BOSSES[chapter], 117, 126, 2)
	study_link(Rect2i(79, 191, 140, 21), "INSPECT BOSS >", View.BESTIARY)
	center(zone[0], 149, 226, LIGHT, 2)
	center("BOSS  /  " + zone[2], 149, 252, CORAL)
	center(zone[4], 149, 269, MUTED)
	label("CHOOSE A CHAPTER", 268, 80, GOLD)
	for i in 3:
		var y := 98 + 32 * i
		var entry: Array = Data.CHAPTERS[i]
		_option(Rect2i(267, y, 325, 27), entry[0] + "   /   WAVES " + entry[1],
			PICK + i, chapter == i)
	label("DIFFICULTY  /  PREVIEW ONLY", 268, 207, GOLD)
	for i in 3:
		_option(Rect2i(267 + i * 110, 225, 105, 25), Data.BRIEFS[i][0], TAB + i, difficulty == i)
	center(Data.BRIEFS[difficulty][1], 430, 265, LIGHT)
	_link(269, 132, "TUTORIAL", View.HELP)
	_link(410, 183, "FATE STONES  >", View.STONES, true)


func _stones() -> void:
	for i in Fate.CHAPTER_IDS.size():
		var title := "%s / %s" % [Data.CHAPTERS[i][0], Data.CHAPTERS[i][1]]
		_option(Rect2i(48 + 184 * i, 69, 177, 22), title, TAB + i, i == chapter)
	var choices: Array = Fate.CHAPTER_IDS[chapter]
	var tracked := objectives[chapter]
	var candidate := inspecting[chapter]
	for i in choices.size():
		var id: int = choices[i]
		var entry: Dictionary = Fate.CATALOG[id]
		var x := 48 + 109 * i
		var ink: Color = Fate.INKS[entry.grade]
		var fill := ACTIVE if candidate == id else PANEL
		panel(x, 96, 105, 55, fill, GOLD if tracked == id else RIM)
		stone_icon(id, x + 36, 101)
		label(Fate.GRADES[entry.grade], x + 11, 109, ink, 2)
		if tracked == id:
			star(x + 83, 110, GOLD)
		center(entry.name, x + 52, 136, LIGHT)
		target(x, 96, 105, 55, PICK + id)
	_stone_card(48, tracked, true)
	_stone_card(324, candidate, false)
	_link(145, 72, "SKIP", Cmd.SKIP)
	_link(225, 173, "CHOOSE " + Fate.CATALOG[candidate].name, Cmd.TAKE_STONE, true)
	_link(407, 186, "CHOOSE CORES  >", View.CORES, true)


func _stone_card(x: int, id: int, tracked: bool) -> void:
	panel(x, 156, 267, 133, DARK, GOLD if tracked else BLUE)
	if id == -1:
		center("SKIPPED", x + 133, 183, LIGHT, 2)
		center("NO OBJECTIVE FOR THIS CHAPTER", x + 133, 215, MUTED)
		center("SELECT AN ICON AND CHOOSE IT", x + 133, 241, GOLD)
		center("TO TRACK A NEW OBJECTIVE.", x + 133, 256, MUTED)
		return
	var stone: Dictionary = Fate.CATALOG[id]
	var ink: Color = Fate.INKS[stone.grade]
	var caption := "TRACKED" if tracked else "COMPARE"
	stone_icon(id, x + 9, 163)
	label(caption + " / " + stone.name, x + 46, 166, GOLD if tracked else BLUE)
	label("%s / %s / BY WAVE %d" % [Fate.GRADES[stone.grade],
		Fate.RARITIES[stone.grade], stone.due], x + 46, 181, ink)
	center(stone.quest[0], x + 133, 199, WHITE)
	center(stone.quest[1], x + 133, 211, WHITE)
	cut(x + 9, 224, 249, 19, PANEL)
	center(stone.reward, x + 133, 230, MINT)
	var wave: int = Fate.SAMPLE_WAVES[chapter]
	label("W%d SAMPLE / %s" % [wave, Fate.progress_text(stone)], x + 13, 250, MUTED)
	if stone.sample >= stone.goal:
		box(x + 182, 253, 2, 2, MINT)
		box(x + 184, 255, 2, 2, MINT)
		for step in 5:
			box(x + 186 + step, 254 - step, 1, 2, MINT)
	center(Fate.time_text(stone, chapter), x + 221, 250, LIGHT)
	var width := floori(240.0 / stone.goal)
	for i in stone.goal:
		box(x + 13 + i * width, 267, width - 3, 7, ink if i < stone.sample else RIM)


func _objective_label() -> String:
	var id := objectives[chapter]
	if id < 0:
		return "FATE / SKIPPED"
	var stone: Dictionary = Fate.CATALOG[id]
	return "%s / %s / %d OF %d" % [Fate.GRADES[stone.grade], stone.name,
		stone.sample, stone.goal]


func select_socket(index: int) -> void:
	socket = index
	core_id = sockets[index]
	core_filter = Cores.CATALOG[core_id].family


func _can_socket() -> bool:
	return Cores.CATALOG[core_id].family != Cores.CATALOG[sockets[1 - socket]].family


func _core_icon(id: int, x: int, y: int, scale_by := 1, dim := false) -> void:
	var source := Rect2((id % 8) * 24, (id >> 3) * 24, 24, 24)
	var color := Color(1, 1, 1, 0.46) if dim else Color.WHITE
	var bounds := Rect2(x, y, 24 * scale_by, 24 * scale_by)
	draw_texture_rect_region(CORE_ART, bounds, source, color)


func _cores() -> void:
	for i in 2:
		var id := sockets[i]
		var x := 48 + 274 * i
		var info: Dictionary = Cores.CATALOG[id]
		var text := "%d / %s / %s" % [i + 1, Cores.FAMILIES[info.family], info.name]
		_option(Rect2i(x, 68, 269, 29), text, TAB + i, socket == i)
		_core_icon(id, x + 6, 70)
		box(x + 248, 76, 11, 11, Gear.INKS[info.grade])
	for i in Cores.FILTERS.size():
		var x := 48 + 78 * i
		_option(Rect2i(x, 101, 75, 20), Cores.FILTERS[i], FILTER + i, i == core_filter)
		if i >= 3:
			box(x + 6, 119, 63, 2, Gear.INKS[i - 3])
	var count := 0
	for id in Cores.CATALOG.size():
		var info: Dictionary = Cores.CATALOG[id]
		if not Cores.matches_filter(info, core_filter):
			continue
		var x := 48 + 52 * (count % 4)
		var y := 127 + 41 * (count >> 2)
		var chosen := id == core_id
		panel(x, y, 48, 38, ACTIVE if chosen else PANEL, WHITE if chosen else RIM)
		_core_icon(id, x + 12, y + 5)
		box(x + 8, y + 30, 32, 2, Gear.INKS[info.grade])
		if sockets.has(id):
			star(x + 34, y + 4)
		target(x, y, 48, 38, PICK + id)
		count += 1
	_core_details()
	center("%d SHOWN / WAVE 6 SAMPLE" % count, 267, 310, MUTED)
	_link(399, 194, "PREPARE FORMATION  >", View.FORMATION, true)


func _core_details() -> void:
	var info: Dictionary = Cores.CATALOG[core_id]
	var ink: Color = Gear.INKS[info.grade]
	var count := Cores.count_posts(core_id, seats, UNIT_TYPES)
	panel(260, 127, 331, 161, DARK, RIM)
	_core_icon(core_id, 270, 133, 2, count == 0)
	label(info.name, 330, 138, LIGHT, 2)
	label("%s / %s / %02d OF 48" % [Cores.FAMILIES[info.family],
		Gear.RARITIES[info.grade], core_id + 1], 330, 161, ink)
	label(info.stat + "  /  " + info.trigger, 276, 184, GOLD)
	label(info.effect[0], 276, 199)
	label(info.effect[1], 276, 211)
	box(274, 224, 300, 1, RIM)
	# The mini-map follows the actual nine posts. Empty seats stay dark.
	for i in 9:
		var shade := INK if seats[i] < 0 else RIM
		if Cores.benefits(core_id, i, seats, UNIT_TYPES):
			shade = MINT
		box(276 + (i % 3) * 15, 233 + floori(i / 3.0) * 15, 12, 12, shade)
	if count == 0:
		label(Cores.NEEDS[info.target], 330, 234, CORAL)
	else:
		var hint := "%d ELIGIBLE / MINT POSTS" % count
		if info.family == 1:
			hint = "%d ELIGIBLE / MIDDLE BELL" % count
		label(hint, 330, 234, MINT)
	if not _can_socket():
		label("OTHER SLOT USES THIS FAMILY", 330, 259, CORAL)
	elif sockets[socket] == core_id:
		label("IN SLOT %d / PICK ANOTHER TO SWAP" % (socket + 1), 330, 259, GOLD)
	else:
		study_link(Rect2i(329, 249, 246, 26), "PREVIEW IN SLOT %d" % (socket + 1),
			Cmd.SOCKET, true)


func _active_core() -> int:
	if not by_keyboard:
		for i in 2:
			if Rect2(382, 200 + 27 * i, 201, 26).has_point(pointer):
				return i
	return highlighted_core


func _benefits(index: int) -> bool:
	var slot := _active_core()
	return slot >= 0 and Cores.benefits(sockets[slot], index, seats, UNIT_TYPES)


func _tile(index: int, x: int, y: int) -> void:
	var unit: int = seats[index]
	var picked := index == held
	var fill := ACTIVE if picked else PANEL
	var eligible := _benefits(index)
	var outline := MINT if eligible else RIM
	cut(x, y, 78, 32, GOLD if picked else outline)
	cut(x + 2, y + 2, 74, 28, fill, 2)
	if unit < 0:
		center("OPEN", x + 39, y + 12, MUTED)
	else:
		party_unit(unit, x + 2, y)
		if unit_art:
			label("U%d" % (unit + 1), x + 36, y + 6, BLUE)
		var name_y := y + 17 if unit_art else y + 12
		label(Samples.CLASSES[UNIT_TYPES[unit]]["name"], x + 36, name_y, LIGHT)
		if eligible:
			star(x + 66, y + 1, MINT)
	if held >= 0 or unit >= 0:
		target(x, y, 78, 32, PICK + index)


func _exposed() -> String:
	var roads := PackedStringArray()
	for road in 3:
		var start := road * 3
		if seats.slice(start, start + 3).count(-1) == 3:
			roads.append(Data.ROADS[road])
	return " / ".join(roads)


func _formation() -> void:
	label("ROAD", 49, 80, GOLD)
	for column in 3:
		center(["WEST", "MIDDLE", "EAST"][column], 155 + column * 82, 80, GOLD)
	for row in 3:
		label(Data.ROADS[row], 49, 111 + row * 41, LIGHT)
		for column in 3:
			_tile(row * 3 + column, 116 + column * 82, 99 + row * 41)
	label("BENCH", 49, 238, MUTED)
	for i in 3:
		_tile(9 + i, 116 + i * 82, 226)
	panel(373, 76, 219, 182, PANEL, RIM)
	center("OPENING FORECAST", 482, 87, GOLD)
	center(Data.CHAPTERS[chapter][0] + " / " + Data.BRIEFS[difficulty][0], 482, 104, LIGHT)
	for row in 3:
		label(Data.ROADS[row], 384, 119 + row * 16, BLUE)
		label(Data.QUEUES[chapter][row], 436, 119 + row * 16)
	cut(382, 164, 201, 34, DARK)
	if objectives[chapter] >= 0:
		stone_icon(objectives[chapter], 383, 165)
	center(_objective_label(), 497, 171, MINT)
	center("FATE STONES  >", 497, 184, MUTED)
	target(382, 164, 201, 34, View.STONES)
	for i in 2:
		var id := sockets[i]
		var core: Dictionary = Cores.CATALOG[id]
		var y := 200 + 27 * i
		var inactive := Cores.count_posts(id, seats, UNIT_TYPES) == 0
		_option(Rect2i(382, y, 201, 26), "%d / %s" % [i + 1, core.name],
			PICK + seats.size() + i, _active_core() == i)
		_core_icon(id, 385, y, 1, inactive)
		box(569, y + 8, 8, 8, Gear.INKS[core.grade])
	if held >= 0:
		label("CHOOSE A DESTINATION TO MOVE OR SWAP.", 49, 274, GOLD)
		study_link(Rect2i(294, 265, 82, 23), "CANCEL", Cmd.CANCEL_MOVE)
	elif not _exposed().is_empty():
		label("OPEN ROAD  /  " + _exposed(), 49, 274, CORAL)
	else:
		label("SELECT A UNIT THEN A POST OR BENCH SPACE.", 49, 274, MUTED)
	var active := _active_core()
	if active >= 0:
		var id := sockets[active]
		var core: Dictionary = Cores.CATALOG[id]
		var count := Cores.count_posts(id, seats, UNIT_TYPES)
		var hint := "%d ELIGIBLE POSTS" % count
		if core.family == 1:
			hint = "%d POSTS / MIDDLE BELL" % count
		if count == 0:
			hint = Cores.NEEDS[core.target]
		center(hint, 483, 274, CORAL if count == 0 else GOLD)
	elif difficulty == 0:
		center(Data.TIPS[chapter], 483, 274, GOLD)
	else:
		center("PICK A CORE TO SHOW POSTS", 483, 274, BLUE)
	_link(147, 107, "CORES", View.CORES)
	_link(265, 125, "MERGE STUDY", View.MERGE)
	_link(400, 193, "REVIEW FORMATION >", View.CONFIRM, true)


func _confirm() -> void:
	var exposed := _exposed()
	var occupied := 9 - seats.slice(0, 9).count(-1)
	panel(85, 87, 470, 182, PANEL, EDGE)
	cell(ICONS, 15, 304, 97, 2)
	center("OPEN THE ROAD PREVIEW?", 320, 139, LIGHT, 2)
	center("%s   /   %d POSTS FILLED" % [Data.CHAPTERS[chapter][0], occupied], 320, 167)
	if exposed.is_empty():
		center("ALL THREE ROADS ARE STAFFED", 320, 189, MINT)
	else:
		center("WARNING  /  NO UNITS ON " + exposed, 320, 189, CORAL)
	center("FATE / " + _objective_label() if objectives[chapter] >= 0 else "FATE / SKIPPED",
		320, 210, MINT)
	center("THE ROAD DISPLAYS A FIXED WAVE 6 EXAMPLE.", 320, 228, MUTED)
	center("YOUR PRACTICE FORMATION STAYS IN THIS GUIDE.", 320, 242, MUTED)
	_link(149, 155, "EDIT FORMATION", Cmd.BACK)
	_link(389, 204, "OPEN ROAD PREVIEW >", Cmd.ROAD, true)


func _merge() -> void:
	_classes()
	var sample := Roster.family(role_id, unit_grade)
	var target_id := 0 if reverse_merge else 1
	for i in 2:
		var x := 49 + 190 * i
		var kept := i == target_id
		panel(x, 115, 143, 112, PANEL, MINT if kept else RIM)
		var post := "EAST POST" if i else "WEST POST"
		center("U%d  /  %s" % [i + 1, post], x + 71, 126, LIGHT)
		if unit_art:
			unit_sprite(role_id, Form.BASE, x + 39, 138, 2)
		else:
			marker(i, x + 39, 138, 2)
		center("KEEP" if kept else "VACATE", x + 71, 208, MINT if kept else CORAL)
	center("+", 215, 162, GOLD, 2)
	center(">", 401, 162, GOLD, 2)
	panel(420, 115, 171, 112, Color("#364d49"), GOLD)
	center(sample[Form.BASE].name, 505, 129, LIGHT, 2)
	center("U%d  /  RANK 2" % (target_id + 1), 505, 158, MINT)
	var hit_a: String = str(sample[Form.BRANCH_A].hit)
	var hit_b: String = str(sample[Form.BRANCH_B].hit)
	center("HIT  %s > A %s / B %s" % [sample[Form.BASE].hit, hit_a, hit_b], 505, 178, WHITE)
	center("0/3 ITEMS", 505, 206, MUTED)
	center("MATCHING RANK 1 PAIR   /   " + Roster.GRADES[unit_grade], 320, 247, GOLD)
	center("THE VACATED POST LOSES COVERAGE. NO UNITS OR ITEMS ARE SPENT.", 320, 267, LIGHT)
	_link(150, 159, "SWAP DESTINATION", Cmd.SWAP)
	_link(370, 223, "COMPARE BOTH BRANCHES >", Cmd.RANK, true)


func _units() -> void:
	_classes()
	var family := Roster.family(role_id, unit_grade)
	var ranks := ["BASE / R1", "A / R2", "A / R3", "B / R2", "B / R3"]
	for i in family.size():
		var x := 48 + 109 * i
		var chosen := selected_form == i
		panel(x, 117, 105, 107, ACTIVE if chosen else PANEL, GOLD if chosen else RIM)
		center(ranks[i], x + 52, 125, LIGHT if chosen else MUTED)
		if unit_art:
			unit_sprite(role_id, i, x + 20, 134, 2)
		else:
			marker(Roster.profile_index(role_id, unit_grade), x + 20, 134, 2)
		center(family[i].name, x + 52, 199, WHITE)
		center("%s HIT" % family[i].hit, x + 52, 210, GOLD)
		target(x, 117, 105, 107, TAB + i)
	var unit: Dictionary = family[selected_form]
	var family_id := Roster.column(role_id, unit_grade) + 1
	panel(48, 229, 541, 61, DARK, RIM)
	var total := Roster.FAMILIES.size()
	label("FAMILY %02d/%d   %d FORMS" % [family_id, total, total * family.size()], 61, 240, MUTED)
	label(unit.name, 61, 255, LIGHT)
	label("%.1f DPS" % (unit.hit / unit.interval), 151, 255, GOLD)
	label(Roster.stats(unit), 61, 270, MINT)
	box(238, 237, 1, 42, RIM)
	label(unit.skill + "   /   " + Roster.timing(unit), 254, 240, GOLD)
	label(unit.effect[0], 254, 255)
	label(unit.effect[1], 254, 270)
	_link(145, 94, "UPGRADE TREE", View.TREE)
	var slots: int = Marks.SLOTS[unit_grade]
	var slot_text := "1 SLOT" if slots == 1 else "%d SLOTS" % slots
	_link(245, 128, "IMPRINT / " + slot_text, View.IMPRINTS)
	_link(379, 62, "TRAITS", View.TRAITS)
	_link(447, 146, "COMPARE BRANCHES >", Cmd.RANK, true)


func inspect_item(index: int, level: int) -> void:
	item_id = index
	item_filter = Gear.CATALOG[index].shelf
	item_level = level


func _items() -> void:
	for i in Gear.FILTERS.size():
		var x := 48 + 68 * i
		_option(Rect2i(x, 72, 65, 22), Gear.FILTERS[i], TAB + i, i == item_filter)
		if i >= 3 and i <= 6:
			box(x + 6, 92, 53, 2, Gear.INKS[i - 3])
	var count := 0
	for id in Gear.CATALOG.size():
		var item: Dictionary = Gear.CATALOG[id]
		if not Gear.matches_filter(item, item_filter):
			continue
		var x := 48 + 45 * (count % 6)
		var y := 102 + 46 * floori(count / 6.0)
		var chosen := id == item_id
		panel(x, y, 41, 42, ACTIVE if chosen else DARK, WHITE if chosen else RIM)
		cell(ITEMS, id, x + 5, y + 4, 2)
		box(x + 6, y + 36, 29, 2, Gear.INKS[item.grade])
		target(x, y, 41, 42, PICK + id)
		count += 1
	_item_details()
	center("%d ITEMS  /  INSPECT ONLY" % count, 274, 310, MUTED)
	_link(411, 182, "VIEW IN SHOP >", Cmd.SHOP, true)


func _item_details() -> void:
	var item: Dictionary = Gear.CATALOG[item_id]
	var level: Array = item.levels[item_level]
	var ink: Color = Gear.INKS[item.grade]
	panel(324, 102, 266, 180, DARK, RIM)
	panel(334, 112, 57, 57, PANEL, ink)
	cell(ITEMS, item_id, 339, 116, 3)
	label(item.name, 400, 116, LIGHT, 2)
	label("%s  /  %d MARKS" % [Gear.RARITIES[item.grade], item.marks], 400, 139, ink)
	var kind := "TRAINING" if item.training else "BATTLE"
	label("%s/%s/%s" % [Gear.SHELVES[item.shelf], kind, item.tag], 400, 153, WHITE)
	box(337, 174, 240, 1, RIM)
	label(item.stat + "  " + level[0], 339, 185, GOLD)
	label("ITEM %02d / %d" % [item_id + 1, Gear.CATALOG.size()], 499, 185, MUTED)
	for line in level[1].size():
		label(level[1][line], 339, 201 + line * 11)
	label("LEVEL", 339, 251, MUTED)
	for i in item.levels.size():
		_option(Rect2i(384 + i * 65, 242, 59, 24), "LV %d" % (i + 1), LEVEL + i, item_level == i)


func _tree() -> void:
	_classes()
	var sample := Roster.family(role_id, unit_grade)
	var base: Dictionary = sample[Form.BASE]
	# One base node forks into two branches, each ending in one mastery.
	box(165, 157, 2, 79, RIM)
	box(153, 196, 14, 2, RIM)
	panel(48, 157, 106, 79, PANEL, EDGE)
	if unit_art:
		unit_sprite(role_id, Form.BASE, 85, 161)
	var base_name: String = base.name
	center(base_name, 101, 195 if unit_art else 178, LIGHT, 2 if base_name.length() < 8 else 1)
	center("R1 / %s HIT" % base.hit, 101, 218 if unit_art else 206, MUTED)
	for i in 2:
		var branch: Dictionary = sample[promotion_form(i)]
		var mastery: Dictionary = sample[promotion_form(i, true)]
		var y := 124 + 78 * i
		var chosen := i == path_id
		box(165, y + 32, 43, 2, GOLD if chosen else RIM)
		box(334, y + 32, 27, 2, GOLD if chosen else RIM)
		panel(180, y, 154, 64, ACTIVE if chosen else PANEL, GOLD if chosen else RIM)
		var branch_x := 274 if unit_art else 257
		if unit_art:
			unit_sprite(role_id, promotion_form(i), 185, y + 15)
		center("R2 / %s HIT" % branch.hit, branch_x, y + 11, LIGHT)
		var branch_name: String = branch.name
		center(branch_name, branch_x, y + 23, WHITE, 2 if branch_name.length() < 9 else 1)
		center(branch.skill, branch_x, y + 45, MINT)
		panel(360, y, 231, 64, Color("#364d49") if chosen else PANEL, MINT if chosen else RIM)
		var mastery_x := 495 if unit_art else 475
		if unit_art:
			unit_sprite(role_id, promotion_form(i, true), 368, y + 15)
		center("R3 / %s / %s HIT" % [mastery.name, mastery.hit], mastery_x, y + 9, GOLD)
		center(mastery.skill + " / " + Roster.timing(mastery), mastery_x, y + 21, MINT)
		center(mastery.effect[0], mastery_x, y + 34)
		center(mastery.effect[1], mastery_x, y + 46)
		target(180, y, 411, 64, TAB + i)
	center("ONE COPY     >     TWO COPIES     >     FOUR COPIES", 320, 277, MUTED)
	_link(154, 149, "UNIT COLLECTION", View.UNITS)
	_link(395, 198, "PREVIEW THIS PATH >", Cmd.RANK, true)


func _badges() -> void:
	for i in Data.BADGES.size():
		var entry: Array = Data.BADGES[i]
		var y := 78 + i * 35
		cut(48, y, 219, 31, ACTIVE if badge_id == i else PANEL)
		cell(ICONS, 14 if entry[2] == entry[3] else 11, 58, y + 7)
		label(entry[0], 86, y + 12, LIGHT)
		label("%d/%d" % [entry[2], entry[3]], 231, y + 12, GOLD)
		target(48, y, 219, 31, PICK + i)
	var badge: Array = Data.BADGES[badge_id]
	var complete: bool = badge[2] == badge[3]
	panel(282, 78, 310, 206, PANEL, EDGE)
	cell(ICONS, 14 if complete else 11, 405, 94, 4)
	center(badge[0], 437, 168, LIGHT, 2)
	center(badge[1], 437, 196)
	cut(321, 218, 232, 13, INK)
	var length := roundi(224.0 * float(badge[2]) / float(badge[3]))
	box(325, 222, length, 5, MINT if complete else BLUE)
	center("COMPLETE" if complete else "IN PROGRESS", 437, 247, GOLD)
	center("FICTIONAL PROFILE  /  3 OF 6", 284, 310, MUTED)
	_link(420, 173, "LEADERBOARD >", View.SCORES, true)


func _stats() -> void:
	_option(Rect2i(48, 78, 148, 24), "DAMAGE", TAB, stat_column == 1)
	_option(Rect2i(201, 78, 148, 24), "DEFEATS", TAB + 1, stat_column == 2)
	label("WAVE 6  /  ALL THREE ROADS", 419, 86, GOLD)
	var limit := 160 if stat_column == 1 else 4
	for i in Data.STATS.size():
		var row: Array = Data.STATS[i]
		var y := 110 + 30 * i
		var value: int = row[stat_column]
		party_unit(i, 48, y - 3)
		label(row[0], 84, y + 9, LIGHT)
		cut(144, y + 5, 380, 14, INK)
		var width := roundi(372.0 * value / limit)
		box(148, y + 9, width, 6, BLUE if stat_column == 1 else MINT)
		box(148, y + 9, width, 2, LIGHT)
		label(str(value), 544, y + 9, GOLD)
	center("TOTAL  /  460 DAMAGE     11 DEFEATED     0 ESCAPED", 320, 272, MINT)
	_link(155, 140, "VICTORY", View.VICTORY)
	_link(303, 125, "DEFEAT", View.DEFEAT)
	_link(437, 155, "WAVE RECAP >", Cmd.RECAP, true)


func _outcome() -> void:
	var won := view == View.VICTORY
	var tint := MINT if won else CORAL
	panel(48, 80, 248, 200, PANEL, RIM)
	draw_texture_rect_region(FOREST, Rect2(57, 89, 230, 144), Rect2(37, 20, 115, 72))
	if not won:
		box(57, 89, 230, 144, Color("#6a223694"))
	cut(135, 122, 74, 74, Color("#27243aea"), 9)
	cell(ICONS, 13 if won else 15, 140, 127, 4)
	center("GATE SECURED" if won else "GATE BREACHED", 172, 247, tint, 2)
	center("WATCH REPORT", 452, 90, GOLD)
	center("12 / 12" if won else "7 / 12", 452, 114, LIGHT, 3)
	center("WAVES CLEARED", 452, 149, MUTED)
	box(327, 168, 250, 1, RIM)
	center("SIEGE DEFEATED" if won else "CROSSING REACHED THE GATE", 452, 186, tint)
	center("7 HEARTS  /  11:08" if won else "3 HEARTS  /  07:34", 452, 208, WHITE)
	center("ALL REINFORCEMENTS CLEARED." if won else "A BOSS ESCAPE ENDS THE RUN.", 452, 232)
	center("NO SCORE UPLOADED", 452, 259, MUTED)
	_link(148, 139, "LEADERBOARD", View.SCORES)
	_link(297, 135, "TITLE", Cmd.TITLE)
	_link(442, 151, "PLAN AGAIN >", View.STAGE, true)


func _scores() -> void:
	_option(Rect2i(48, 78, 142, 24), "CLEAR TIME", TAB, score_column == 1)
	_option(Rect2i(195, 78, 142, 24), "HEARTS LEFT", TAB + 1, score_column == 2)
	label("OFFLINE  /  FICTIONAL ENTRIES", 411, 86, MUTED)
	label("RANK", 68, 115, GOLD)
	label("WATCH", 170, 115, GOLD)
	label("TIME", 385, 115, GOLD)
	label("HEARTS", 501, 115, GOLD)
	# Both orders show the same illustrative records.
	var order := [0, 1, 2, 3, 4] if score_column == 1 else [1, 4, 0, 2, 3]
	for i in order.size():
		var entry: Array = Data.RECORDS[order[i]]
		var y := 132 + 30 * i
		var yours: bool = order[i] == 2
		cut(48, y, 544, 26, ACTIVE if yours else PANEL)
		label("0" + str(i + 1), 74, y + 9, GOLD)
		if i == 0:
			cell(ICONS, 13, 98, y + 5)
		label(entry[0], 170, y + 9, LIGHT if yours else WHITE)
		label(entry[1], 382, y + 9)
		label(str(entry[2]), 515, y + 9, CORAL)
	center("NO ONLINE SERVICES", 280, 310, MUTED)
	_link(409, 184, "ACHIEVEMENTS >", View.BADGES, true)


func _tutorial() -> void:
	var entry: Array = Data.LESSONS[lesson]
	for i in Data.LESSONS.size():
		_option(Rect2i(48 + i * 110, 78, 104, 23), "STEP %d" % (i + 1), PICK + i, i == lesson)
	panel(48, 111, 544, 168, PANEL, RIM)
	cell(ITEMS if lesson == 3 else ICONS, entry[1], 296, 121, 3)
	center(entry[0], 320, 179, GOLD, 2)
	center(entry[2], 320, 211, LIGHT)
	center(entry[3], 320, 231, WHITE)
	center("TUTORIAL  /  %d OF 5" % (lesson + 1), 320, 256, MUTED)
	if lesson > 0:
		_link(147, 120, "PREVIOUS", Cmd.PREV)
	_link(277, 134, "FORMATION", View.FORMATION)
	if lesson == 4:
		_link(420, 173, "PLAN A RUN >", View.STAGE, true)
	else:
		_link(420, 173, "NEXT STEP >", Cmd.NEXT, true)
