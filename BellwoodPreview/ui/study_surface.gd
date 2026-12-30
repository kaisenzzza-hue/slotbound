extends "res://ui/pixel_canvas.gd"
## Shared drawing, pointer hit testing and keyboard focus for both preview layers.

enum Form { BASE, BRANCH_A, MASTERY_A, BRANCH_B, MASTERY_B }

const Roster := preload("res://ui/unit_roster.gd")
const Fate := preload("res://ui/fate_stones.gd")
const FATE_ART := preload("res://art/fate-stones.png")
const Gear := preload("res://ui/item_catalog.gd")
const ITEMS := preload("res://art/watch-items.png")
const UNIT_ATLAS := preload("res://art/watch-215.png")
const Marks := preload("res://ui/imprint_catalog.gd")
const Traits := preload("res://ui/trait_catalog.gd")
const TRAIT_ART := preload("res://art/watch-traits.png")
const Foes := preload("res://ui/enemy_catalog.gd")
const IMPRINT_ART := preload("res://art/watch-imprints.png")
const ENEMY_ART := preload("res://art/watch-bestiary.png")
# Party identifiers are independent of class. U7 and U8 repeat Bow and Ward.
const UNIT_TYPES := [0, 1, 2, 3, 4, 5, 0, 2]
const PARTY_GRADES := [0, 1, 2, 3, 4, 0, 0, 0]

var unit_art := true
var unit_grade := 0
var areas: Array[Rect2] = []
var destinations: Array[int] = []
var focus_index := -1
var pointer := Vector2(-1, -1)
var by_keyboard := false


func visit(_destination: int) -> void:
	pass


func draw_focus() -> void:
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


func navigate(key: InputEventKey) -> void:
	match key.keycode:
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


func promotion_form(path: int, mastery := false) -> int:
	if path == 0:
		return Form.MASTERY_A if mastery else Form.BRANCH_A
	return Form.MASTERY_B if mastery else Form.BRANCH_B


func grade_line(grade: int, x: int, y: int, width: int) -> void:
	if grade != Roster.RAINBOW:
		box(x, y, width, 2, Roster.COLORS[grade])
		return
	for i in Roster.SPECTRUM.size():
		var start := (width * i) >> 3
		var end_x := (width * (i + 1)) >> 3
		box(x + start, y, end_x - start, 2, Roster.SPECTRUM[i])


func imprint_icon(id: int, x: int, y: int, factor := 1) -> void:
	var source := Rect2((id % 6) * 24, floori(id / 6.0) * 24, 24, 24)
	draw_texture_rect_region(IMPRINT_ART, Rect2(x, y, 24 * factor, 24 * factor), source)


func trait_icon(id: int, x: int, y: int, factor := 1) -> void:
	var source := Rect2((id % 8) * 24, floori(id / 8.0) * 24, 24, 24)
	draw_texture_rect_region(TRAIT_ART, Rect2(x, y, 24 * factor, 24 * factor), source)


func enemy_sprite(id: int, x: int, y: int, factor := 1) -> void:
	if not unit_art:
		marker(-id - 1, x, y, factor)
		return
	var row := floori(float(id) / Foes.COLUMNS)
	var source := Rect2((id % Foes.COLUMNS) * 32, row * 32, 32, 32)
	draw_texture_rect_region(ENEMY_ART, Rect2(x, y, 32 * factor, 32 * factor), source)


func stone_icon(id: int, x: int, y: int) -> void:
	var tile: int = Fate.CATALOG[id].cell
	var source := Rect2((tile % 5) * 32, floori(tile / 5.0) * 32, 32, 32)
	draw_texture_rect_region(FATE_ART, Rect2(x, y, 32, 32), source)


func unit_sprite(role: int, form: int, x: int, y: int, factor := 1, grade := -1) -> void:
	var col := Roster.column(role, unit_grade if grade < 0 else grade)
	var source := Rect2(col * 32, form * 32, 32, 32)
	draw_texture_rect_region(UNIT_ATLAS, Rect2(x, y, 32 * factor, 32 * factor), source)


func party_unit(id: int, x: int, y: int, factor := 1) -> void:
	if unit_art:
		var form := Form.MASTERY_A if id == 0 else Form.BASE
		unit_sprite(UNIT_TYPES[id], form, x, y, factor, PARTY_GRADES[id])
	else:
		marker(id, x, y, factor)


func marker(id: int, x: int, y: int, factor := 1) -> void:
	var size_px: int = 24 * factor
	var fill := ACTIVE if id >= 0 else Color("#894453")
	var code := "U" + str(id + 1) if id >= 0 else "E" + str(-id)
	cut(x + 4 * factor, y + 4 * factor, size_px, size_px, INK, 4 * factor)
	cut(x + 6 * factor, y + 6 * factor, 20 * factor, 20 * factor, fill, 3 * factor)
	center(code, x + 16 * factor, y + 12 * factor, WHITE, factor)


# Overlay controls use the same targets as the four original pages.
func study_link(rect: Rect2i, text: String, action: int, primary := false) -> void:
	var x := rect.position.x
	var y := rect.position.y
	var w := rect.size.x
	var h := rect.size.y
	panel(x, y, w, h, Color("#38594f") if primary else PANEL, MINT if primary else RIM)
	center(text, x + (w >> 1), y + ((h - 8) >> 1), LIGHT if primary else WHITE)
	target(x, y, w, h, action)


func _study_frame(width: int, height: int, heading: String, caption: String) -> void:
	var x := (640 - width) >> 1
	var y := (360 - height) >> 1
	cut(x - 4, y - 3, width + 8, height + 10, INK, 10)
	cut(x, y, width, height, Color("#a27855"), 7)
	cut(x, y, width, height - 3, PAPER, 7)
	cut(x + 4, y + 4, width - 8, height - 10, DARK, 5)
	cut(x + 9, y + 9, width - 18, 42, PANEL, 4)
	for dx in [x + 19, 640 - x - 28]:
		star(dx, y + 24)
	center(caption + "  /  SAMPLE DATA", 320, y + 15, GOLD)
	center(heading, 320, y + 29, LIGHT, 2)


func _emblem(pattern: String, x: int, y: int, accent: Color) -> void:
	var rows := pattern.split("/")
	cut(x - 5, y - 5, 32, 32, INK, 4)
	for j in rows.size():
		var row := rows[j]
		for i in row.length():
			if row[i] != ".":
				box(x + i * 2, y + j * 2, 2, 2, LIGHT if row[i] == "#" else accent)
