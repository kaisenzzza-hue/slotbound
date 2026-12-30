extends "res://arena/options.gd"
## Shared title and in-run field guide. Browsing changes only the local index.
const Journal := preload("res://arena/journal.gd")
const Index := preload("res://arena/field_index.gd")
const GEMS := preload("res://art/fate-stones.png")
var journal: Journal
var guide: Index
var book_return := ""
var typing := false


func _open_book() -> void:
	book_return = modal
	guide = Index.new(journal, lodge)
	typing = false


func _book_action(key: String) -> void:
	typing = key == "search"
	if key.begins_with("category"):
		guide.open(key.right(1).to_int())
	elif key.begins_with("entry"):
		guide.inspect(key.trim_prefix("entry").to_int())
	elif key.begins_with("branch"):
		guide.branch(key.right(1).to_int())
	elif key.begins_with("value"):
		guide.variant = key.right(1).to_int()
	elif key == "reset_filters":
		guide.reset()
	elif key in ["rarity", "group", "found"]:
		guide.cycle(key)
	elif key in ["pg_prev", "pg_next"]:
		guide.turn(guide.page + (1 if key == "pg_next" else -1))
	focus_key = key
	targets.clear()
	queue_redraw()


func _book_key(event: InputEventKey) -> bool:
	var code := event.keycode
	if typing:
		if code in [KEY_ESCAPE, KEY_ENTER, KEY_TAB]:
			typing = false
			return code != KEY_TAB
		if code == KEY_BACKSPACE:
			guide.query = guide.query.left(-1)
		elif event.unicode > 0 and guide.query.length() < 21:
			var letter := String.chr(event.unicode).to_upper()
			if "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 -".contains(letter):
				guide.query += letter
		guide.filter()
	elif code in [KEY_LEFT, KEY_RIGHT]:
		_book_action("pg_prev" if code == KEY_LEFT else "pg_next")
	elif code in [KEY_SLASH, KEY_F]:
		_book_action("search")
	else:
		return false
	return true


func _book_panel() -> void:
	panel(3, 3, 634, 352, PLUM, COPPER)
	label("FIELD GUIDE", 18, 17, LIGHT, 2)
	_meter(174, "DISCOVERIES", journal.count(), 480, MINT)
	_meter(356, "HONORS", guide.earned, guide.awards.size(), GOLD)
	_button("back", Rect2i(537, 11, 86, 27), "< BACK", PANEL, PAPER)
	for i in Index.TABS.size():
		var active := guide.tab == i
		_button("category%d" % i, Rect2i(14 + i * 77, 44, 74, 26), Index.TABS[i],
			JADE if active else DARK, GOLD if active else RIM)
	_filters()
	_gallery()
	if guide.selected >= 0:
		_folio(guide.rows[guide.selected])
	else:
		panel(310, 107, 316, 237, DARK, RIM)
		center("NO MATCHES", 468, 201, LIGHT, 2)
		center("CLEAR FILTERS TO SEE ALL ENTRIES", 468, 231, MUTED)
	if journal.blocked or journal.dirty or journal.recovered:
		var status := "READING BACKUP"
		if journal.dirty:
			status = "DISCOVERIES UNSAVED"
		if journal.blocked:
			status = "JOURNAL UNREADABLE / PROTECTED"
		cut(165, 11, 360, 27, RUBY)
		center(status, 345, 21, LIGHT)


func _meter(x: int, title: String, n: int, total: int, color: Color) -> void:
	label("%s  %d / %d" % [title, n, total], x, 15, color)
	box(x, 28, 146, 4, INK)
	box(x, 28, roundi(146.0 * n / total), 4, color)


func _filters() -> void:
	var text := guide.query + ("/" if typing else "")
	_button("search", Rect2i(14, 76, 158, 25), "F / SEARCH NAME" if text == "" else text,
		DARK, GOLD if typing else RIM)
	var enemies := guide.tab == Journal.FOES
	var rarity := "ANY TYPE" if enemies else "ANY RARITY"
	var group := ["CLASS", "REGION", "SHELF", "FAMILY", "DEADLINE", "SOURCE", "SLOT", "-"]
	_button("rarity", Rect2i(176, 76, 104, 25), rarity if not guide.grade else guide.grade + " >",
		PANEL, RIM, guide.grades.size() > 1)
	var tag := "ANY " + str(group[guide.tab]) if not guide.group else guide.group + " >"
	if guide.tab == Journal.HONORS:
		tag = "PERMANENT"
	_button("group", Rect2i(284, 76, 128, 25), tag, PANEL, RIM, guide.groups.size() > 1)
	_button("found", Rect2i(416, 76, 108, 25), Index.MODES[guide.state] + " >", JADE, MINT)
	_button("reset_filters", Rect2i(528, 76, 98, 25), "CLEAR")


func _gallery() -> void:
	for i in Index.PAGE:
		var offset := guide.page * Index.PAGE + i
		if offset >= guide.found.size():
			break
		var id := guide.found[offset]
		var row := guide.rows[id]
		var x := 14 + i % 3 * 97
		var y := 107 + floori(i / 3.0) * 51
		var active := guide.selected == id
		var ink: Color = row.color if row.known else MUTED
		panel(x, y, 94, 49, ACTIVE if active else PANEL if row.known else DARK,
			GOLD if active else ink if row.known else RIM)
		_art(row, x + 47, y + 19, 30)
		if not row.known:
			label("?", x + 8, y + 8, MUTED)
		var text: String = row.name
		if text.length() > 14:
			text = text.left(13) + "."
		center(text, x + 47, y + 36, ink)
		_target("entry%d" % id, Rect2i(x, y, 94, 49))
	_button("pg_prev", Rect2i(14, 314, 51, 30), "<", PANEL, RIM, guide.page > 0)
	_button("pg_next", Rect2i(253, 314, 49, 30), ">", PANEL, RIM, guide.page + 1 < guide.pages())
	center("PAGE %d/%d  /  %d RESULTS" % [mini(guide.page + 1, guide.pages()),
		guide.pages(), guide.found.size()], 159, 319, LIGHT)
	center("%d / %d FOUND" % [guide.unlocked, guide.rows.size()], 159, 331, MINT)


func _art(row: Dictionary, x: int, y: int, pixels: int) -> void:
	var id: int = row.id
	var tint := Color.WHITE if row.known else Color.BLACK
	var rect := Rect2(x - (pixels >> 1), y - (pixels >> 1), pixels, pixels)
	if guide.tab == Journal.HONORS:
		var r := pixels >> 1
		cut(x - r, y - r, pixels, pixels, GOLD if row.known else RIM, 7)
		cut(x - r + 3, y - r + 3, pixels - 6, pixels - 6, JADE if row.known else INK, 6)
		center("%02d" % (id + 1), x, y - 4, LIGHT if row.known else MUTED)
	elif guide.tab == Journal.FORMS:
		draw_texture_rect_region(UNITS, rect, Rect2(floori(id / 5.0) * 32, id % 5 * 32, 32, 32), tint)
	elif guide.tab == Journal.FOES:
		draw_texture_rect_region(FOES, rect, Battle.Map.cell(id), tint)
	else:
		var sheet: Texture2D = [ITEMS, SIGILS, GEMS, SEALS, SHIELDS][guide.tab - 2]
		var side: int = [16, 24, 32, 24, 24][guide.tab - 2]
		var cols := floori(float(sheet.get_width()) / side)
		if guide.tab == Journal.STONES:
			id = row.data.cell
		var src := Rect2(id % cols * side, floori(float(id) / cols) * side, side, side)
		draw_texture_rect_region(sheet, rect, src, tint)


func _folio(row: Dictionary) -> void:
	panel(310, 107, 316, 237, DARK, row.color)
	panel(319, 115, 52, 52, PANEL if row.known else RIM, row.color)
	_art(row, 345, 140, 46)
	label(row.name, 380, 119, LIGHT, 2 if row.name.length() <= 19 else 1)
	var tags := "%03d / %s / %s" % [row.id + 1, row.grade, row.group]
	if guide.tab == Journal.HONORS:
		tags = "HONOR %02d / 50" % (row.id + 1)
	label(tags, 380, 140, row.color)
	var note := "EARNED" if row.known else "IN PROGRESS"
	if guide.tab != Journal.HONORS:
		note = "DISCOVERED" if row.known else "MISSING / " + Index.HINTS[guide.tab]
		if row.known and guide.tab in [Journal.ITEMS, Journal.IMPRINTS]:
			note += " / BEST LEVEL %d" % journal.seen[guide.tab][row.id]
	label(note, 380, 153, MINT if row.known else MUTED)
	box(322, 172, 292, 1, RIM)
	match guide.tab:
		Journal.FORMS: _tree_card(row)
		Journal.FOES: _enemy_card(row)
		Journal.ITEMS: _gear_card(row)
		Journal.CORES:
			label(row.data.stat, 324, 187, GOLD)
			_lines(Cores.FIELD[row.id], 324, 209, 47, LIGHT)
			_lines("SOCKETS OPEN AT WAVES 3 AND 7. CHOOSE TWO DIFFERENT FAMILIES.", 324, 285, 47, MINT)
		Journal.STONES:
			label("CLASSIC / TRACK AT WAVE %d" % Index.stone_start(row.id), 324, 187, GOLD)
			_lines(Company.Fate.TASK[row.id], 324, 209, 47, LIGHT)
			label("REWARD", 324, 264, MINT)
			_lines(Company.Fate.PRIZE[row.id], 324, 282, 47, LIGHT)
		Journal.IMPRINTS, Journal.TRAITS: _passive_card(row)
		Journal.HONORS: _honor_card(row.data)


func _tree_card(row: Dictionary) -> void:
	var data: Dictionary = row.data
	var family := floori(row.id / 5.0)
	var role := Rules.class_of(family)
	var grade := Rules.grade_of(family)
	var form: int = row.id % 5
	var hp := Rules.health(role, [1, 2, 3, 2, 3][form])
	label("%s / %d HP / %s HIT / %.2fS / %d PX" % [Index.BRANCH[form], hp, data.hit,
		data.interval, Rules.reach(role, form, grade)], 323, 180, LIGHT)
	label(data.skill + " / " + Units.timing(data), 323, 194, GOLD)
	_lines(Rules.effect(role, form, grade), 323, 207, 48, LIGHT)
	label(guide.requirement(), 323, 244, MINT)
	if grade == 0:
		label("LONG WATCH / 1 LESSON EACH FROM WAVES 3 AND 9", 323, 257, MUTED)
	else:
		label("RANK 3 FOLLOWS THE SURVIVING BRANCH", 323, 257, MUTED)
	box(402, 299, 10, 2, EDGE)
	box(412, 285, 2, 31, EDGE)
	for y in [285, 314]:
		box(413, y, 105, 2, EDGE)
	for i in 5:
		var other := guide.rows[family * 5 + i]
		var x: int = [321, 421, 520, 421, 520][i]
		var y: int = [287, 273, 273, 303, 303][i]
		_button("branch%d" % i, Rect2i(x, y, 91, 26), other.name, JADE if form == i else PANEL,
			GOLD if form == i else MINT if other.known else RIM)


func _enemy_card(row: Dictionary) -> void:
	var e: Dictionary = row.data
	var attack: Array = Battle.Map.ATTACK[row.id]
	label("BASE / %s / %d HP / %d ARMOR" % [e.role, e.hp, e.armor], 323, 183, LIGHT)
	label("%.1f HIT / %.2fS / %d PX / %.2f SPD" % [attack[0], attack[1], attack[2], e.speed],
		323, 198, BLUE)
	label(e.skill, 323, 218, GOLD)
	_lines(Battle.Map.rule(row.id), 323, 232, 48)
	label("COUNTER", 323, 280, MINT)
	_lines(Battle.Map.advice(row.id), 323, 294, 48)


func _gear_card(row: Dictionary) -> void:
	var level := guide.variant + 1
	var id: int = row.id
	var total := Kit.maximum(id)
	label("%s / LV %d OF %d / %d MARKS PER LEVEL" % [row.data.tag, level, total, Kit.cost(id)],
		323, 182, GOLD)
	label(row.data.stat + " / " + Kit.stat(id, level), 323, 197, BLUE)
	_lines(Kit.effect(id, level), 323, 210, 47)
	if total > 1:
		var compare := level + 1 if level < total else level - 1
		label("COMPARE LV %d / %s" % [compare, Kit.stat(id, compare)], 323, 252, MINT)
		_lines(Kit.effect(id, compare), 323, 266, 47)
	else:
		label("SINGLE LEVEL", 323, 258, MINT)
	_options_line(range(1, total + 1), "LV ")


func _passive_card(row: Dictionary) -> void:
	var id: int = row.id
	var n := guide.variant
	var data: Dictionary = row.data
	if guide.tab == Journal.IMPRINTS:
		label(data.stat + " / LV %d" % (n + 1), 323, 185, GOLD)
		_lines(Rules.seal_trigger(id), 323, 202, 47, MINT)
		_lines(Rules.seal_info(id, n + 1), 323, 230, 47)
		label("SELECT AN IMPRINT LEVEL", 323, 286, MUTED)
		_options_line(data.levels)
	else:
		label("NORMAL TO RARE" if data.limited else "ALL UNIT GRADES", 323, 185, GOLD)
		_lines(Badges.TRIGGERS.get(id + 1, data.trigger), 323, 202, 47, MINT)
		_lines(Badges.effect(id + 1, n), 323, 230, 47)
		label("FIXED VALUE" if data.values.size() == 1 else "COMPARE VALUES", 323, 286, MUTED)
		_options_line(data.values)


func _options_line(values: Array, prefix := "") -> void:
	for i in values.size():
		var x := 322 + i * 59
		_button("value%d" % i, Rect2i(x, 305, 56, 26), prefix + str(values[i]),
			JADE if i == guide.variant else PANEL, GOLD if i == guide.variant else RIM)


func _honor_card(award: Dictionary) -> void:
	_lines(award.task, 323, 188, 47, LIGHT)
	center("%d / %d" % [award.count, award.goal], 468, 222, GOLD, 2)
	box(332, 249, 272, 9, RIM)
	box(332, 249, roundi(272.0 * award.count / award.goal), 9, MINT)
	center("BOTH CAMPAIGNS / PERMANENT RECORD", 468, 281, MINT)
	center("HONORS GRANT NO COMBAT BONUS", 468, 303, MUTED)
