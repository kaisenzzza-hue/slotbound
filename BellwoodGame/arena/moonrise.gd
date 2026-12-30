extends RefCounted
## The title clock is independent of campaign state and never consumes gameplay randomness.
const Canvas := preload("res://arena/watch_skin.gd")
const VALLEY := preload("res://art/title/moonrise.png")
const FENN := preload("res://art/title/fenn.png")
const LOGO := preload("res://art/title/bellwood.png")
const RIBBON := preload("res://art/title/ribbon.png")
const LABELS := preload("res://art/title/menu.png")
const ROWS := ["new", "continue", "tutorial", "collection", "settings", "quit"]
const LOOP := 12.0
const FPS := 24
const STARS: Array[Vector2i] = [Vector2i(277, 22), Vector2i(333, 47), Vector2i(372, 18),
	Vector2i(403, 53), Vector2i(198, 16), Vector2i(506, 24), Vector2i(347, 88), Vector2i(536, 94)]
const FIREFLIES: Array[Vector2i] = [Vector2i(305, 198), Vector2i(610, 160), Vector2i(558, 130),
	Vector2i(389, 260), Vector2i(344, 290), Vector2i(37, 213), Vector2i(409, 290),
	Vector2i(269, 307), Vector2i(590, 301), Vector2i(634, 207), Vector2i(284, 154),
	Vector2i(529, 319), Vector2i(42, 147), Vector2i(313, 247), Vector2i(367, 238)]


static func _cel(canvas: Canvas, sheet: Texture2D, frame: int, pos: Vector2, zoom := 1) -> void:
	# Both LibreSprite sheets use four columns, four rows and 125 ms per cel.
	var size := sheet.get_size() / 4
	var origin := Vector2(frame % 4, frame >> 2) * size
	canvas.draw_texture_rect_region(sheet, Rect2(pos, size * zoom), Rect2(origin, size))


static func scene(canvas: Canvas, tick: int) -> void:
	canvas.draw_texture(VALLEY, Vector2.ZERO)
	_sky(canvas, tick)
	_lake(canvas, tick)
	_leaves(canvas, tick)
	_cel(canvas, FENN, (tick / 3) % 16, Vector2(418, 136), 2)
	_lights(canvas, tick)


static func _gleam(canvas: Canvas, pos: Vector2i, strength: int) -> void:
	if strength <= 0:
		return
	canvas.box(pos.x, pos.y - strength, 1, strength * 2 + 1, Color("ffdfa9"))
	canvas.box(pos.x - strength, pos.y, strength * 2 + 1, 1, Color("ffdfa9"))
	if strength >= 3:
		canvas.box(pos.x - 1, pos.y - 1, 3, 3, Color("fffde7"))


static func _sky(canvas: Canvas, tick: int) -> void:
	for i in STARS.size():
		var phase := posmod(tick + 23 * i, 96)
		_gleam(canvas, STARS[i], clampi(3 - absi(phase - 16) / 4, 0, 3))
	# A short meteor passes over the village once per loop.
	var age := tick - 70
	if age in range(34):
		for i in mini(age, 14):
			var tail := age - i
			var alpha := (1.0 - i / 14.0) * minf(1.0, (34 - age) / 9.0)
			canvas.box(410 - tail * 3, 9 + tail, 3, 1, Color(1, 0.93, 0.78, alpha))


static func _lake(canvas: Canvas, tick: int) -> void:
	for i in 42:
		var phase := TAU * (tick / (48.0 if i % 2 else 72.0) + i * 0.375)
		var width := roundi((4 + i % 6) * (1.0 + sin(phase)))
		if width <= 0:
			continue
		var x := 343 + (i * 73) % 99 + roundi(4 * cos(phase))
		var y := 216 + i * 23 % 64
		var tint := Color("ffc385b8") if x > 411 or absi(x - 377) < 7 else Color("a398df8a")
		canvas.box(x - (width >> 1), y, width, 1, tint)
	for i in 6:
		var x: int = [325, 343, 364, 377, 400, 422][i]
		var blink := 0.5 + 0.5 * sin(TAU * tick / 72.0 + i * 4)
		canvas.box(x, 206, 2, 2, Color(1, 0.84, 0.44, blink))
		canvas.box(x - 1, 218 + i % 3, 4, 1, Color(1, 0.76, 0.48, blink))


static func _leaves(canvas: Canvas, tick: int) -> void:
	# A leaf turns edge-on at the ends of its arc and disappears behind the bank.
	for i in 4:
		var t := posmod(tick + i * 72, 288) / 188.0
		if t >= 1.0:
			continue
		var angle := TAU * (t * 3 + i * 0.35)
		var x := roundi(531 + i * 18 - t * 201 + 21 * sin(angle))
		var y := roundi(18 + t * 295 - 8 * sin(2 * angle))
		var slope := roundi(sin(angle))
		var tint := Color("ffd175") if i % 2 else Color("ff8860")
		var opacity := clampf(minf(t, 1.0 - t) * 10.0, 0, 1)
		for j in range(-3, 4):
			var depth := 1 + roundi(absf(cos(angle)) * (3 - absi(j)))
			canvas.box(x + j, y + roundi(j * slope * 0.6), 1, depth,
				Color(tint.darkened(0.24) if j < 0 else tint, opacity))


static func _lights(canvas: Canvas, tick: int) -> void:
	for i in FIREFLIES.size():
		var t := TAU * (tick / (LOOP * FPS) + i / 5.0)
		var x := FIREFLIES[i].x + roundi(11 * cos(t * 2) + 3 * sin(t * 5))
		var y := FIREFLIES[i].y + roundi(9 * sin(t * 3 + i))
		var glow := 0.5 + 0.5 * cos(t * 4 + i)
		var light := Color("a5ffdf") if i % 3 == 0 else Color("ffcd63")
		canvas.cut(x - 4, y - 4, 10, 10, Color(light, glow * 0.11), 3)
		canvas.cut(x - 2, y - 2, 6, 6, Color(light, glow * 0.29), 2)
		canvas.box(x, y, 2, 2, Color(light, 0.25 + 0.75 * glow))
		if glow > 0.9:
			canvas.box(x, y, 1, 1, Color("fffbd8"))


static func title(canvas: Canvas, tick: int) -> void:
	canvas.draw_texture(LOGO, Vector2(0, 5))
	_gleam(canvas, Vector2i(160, 28), maxi(0, 4 - absi(tick % 144 - 9) / 3))
	_gleam(canvas, Vector2i(280, 58), maxi(0, 3 - absi(tick % 144 - 35) / 3))


static func option(canvas: Canvas, key: String, rect: Rect2i, tick: int, active: bool,
		down: bool) -> void:
	var mid := rect.get_center()
	var pos := Vector2(mid.x - 84, mid.y - 12 + int(down))
	if active:
		_cel(canvas, RIBBON, (tick / 3) % 16, Vector2(mid.x - 108, mid.y - 16))
		pos.x += 3
	var color := Color.WHITE if active else Color("e3def0")
	if down:
		color = Color("ffce82")
	var source := Rect2(0, ROWS.find(key) * 24, 168, 24)
	canvas.draw_texture_rect_region(LABELS, Rect2(pos, source.size), source, color)
	if key == "collection":
		_key(canvas, "J", mid.x + 76, mid.y - 1 + int(down))


static func _key(canvas: Canvas, text: String, x: int, y: int) -> void:
	var half := text.length() * 3 + 4
	canvas.cut(x - half, y - 6, half * 2 + 1, 14, Canvas.STROKE, 2)
	canvas.cut(x - half + 1, y - 5, half * 2 - 1, 11, Canvas.NIGHT, 1)
	canvas.center(text, x, y - 3, Canvas.IVORY)


static func footer(canvas: Canvas, version: String, note: String) -> void:
	for row in 12:
		canvas.box(0, 336 + row * 2, 640, 2, Color(0.04, 0.05, 0.13, minf(0.8, row * 0.12)))
	if note.is_empty():
		_key(canvas, "TAB", 89, 346)
		canvas.label("CHOOSE", 109, 343, Canvas.LILAC)
		_key(canvas, "ENTER", 187, 346)
		canvas.label("SELECT", 213, 343, Canvas.LILAC)
	else:
		canvas.center(note, 166, 343, Canvas.CORAL)
	canvas.label(version, 624 - version.length() * 6, 343, Canvas.LILAC)
