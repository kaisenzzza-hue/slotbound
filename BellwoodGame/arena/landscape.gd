extends RefCounted
## The arena, Scout and route map share the same six original 190 x 130 paintings.
const Battle := preload("res://arena/battle.gd")
const FIELD := Rect2i(218, 32, 380, 260)
const PANORAMA := Rect2i(0, 4, 190, 56)
const SCENES := [
	preload("res://art/regions/watch.png"), preload("res://art/regions/grotto.png"),
	preload("res://art/regions/dunes.png"), preload("res://art/regions/fen.png"),
	preload("res://art/regions/kiln.png"), preload("res://art/regions/veil.png")
]
const LIGHTS := ["#ffef98", "#abf5ff", "#ffe5aa", "#dffb91", "#ffb45c", "#fff7ff"]


static func scene(region: int) -> Texture2D:
	return SCENES[region] if region >= 0 and region < SCENES.size() else SCENES[0]


static func time(idle_seconds: float, fight: Battle, reduced: bool) -> int:
	if reduced:
		return 0
	return floori(idle_seconds * 30) if fight == null else fight.tick


static func preview(c: CanvasItem, region: int, dest: Rect2i) -> void:
	c.draw_texture_rect_region(scene(region), Rect2(dest), Rect2(PANORAMA))


static func draw(c: CanvasItem, region: int, tick: int, reduced: bool) -> void:
	c.draw_texture_rect(scene(region), Rect2(FIELD), false)
	if reduced:
		return
	var id := region if region in range(6) else 0
	var tint := Color(LIGHTS[id])
	# Stay above the deployment zone. Eight seconds loops exactly with the idle clock.
	for i in 12:
		var step := (tick + i * 47) % 80
		var x := 3 + (i * 37 + id * 11) % 181
		var y := 19 + (i * 17) % 32
		var drift := roundi(2.0 * sin((tick + i * 19) * TAU / 80))
		var width := 1
		var height := 1
		match id:
			0: # Floating pollen
				x += drift
				y -= step / 8
			1: # Falling droplets
				y = 13 + step / 2
				height = 2
			2: # Wind across the dunes
				x = 3 + (x + step) % 181
				width = 4
			3: # Fireflies
				x += drift
				y += roundi(3.0 * sin((tick + i * 9) * TAU / 48))
			4: # Floating cinders
				y = 48 - step / 2
				x += drift
			5: # Snow
				x += drift
				y = 6 + step / 2
		var pos := FIELD.position + Vector2i(x, y) * 2
		tint.a = 0.9 * minf(1.0, minf(step, 80 - step) / 14.0)
		c.draw_rect(Rect2i(pos, Vector2i(width, height) * 2), tint)
