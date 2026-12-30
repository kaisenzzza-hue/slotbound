extends "res://ui/pixel_canvas.gd"
## Combat and motion layer. Only simulation ticks advance the effects.

const Plan := preload("res://ui/plan.gd")
const Field := preload("res://ui/field_layout.gd")
const Book := preload("res://game/wave_book.gd")
const Marcher := preload("res://game/marcher.gd")
const Combat := preload("res://game/combat.gd")
const Wave := preload("res://game/wave.gd")
const UNITS := preload("res://art/watch-215.png")
const ENEMIES := preload("res://art/watch-bestiary.png")
const TRAILS := [
	Color("#ffda80"), Color("#ffd4ea"), Color("#bad7ff"),
	Color("#ffa25b"), Color("#73e9ff"), Color("#acffa8")
]

var session: Plan


func _draw() -> void:
	if session == null or session.dialog != Plan.Dialog.NONE:
		return
	var wave := session.model.wave
	if wave == null:
		return
	for unit in wave.combat.defenders:
		_defender(wave, unit)
	# Identical reinforcements can occupy the same tile. Fan out their portraits
	# without changing the simulation coordinate or the crossing time.
	var stacks := {}
	for enemy in wave.enemies:
		var x := Field.tile_x(enemy.tile)
		var key := Vector2i(x, enemy.road)
		var depth: int = stacks.get(key, 0)
		stacks[key] = depth + 1
		var y := Field.road_y(enemy.road) + 4
		_enemy(enemy, x + (8 if x < 410 else -8) * depth, y - 4 * depth)
	if not wave.finished():
		_impacts(wave)


func _defender(wave: Wave, unit: Combat.Defender) -> void:
	var x := Field.tile_x(unit.tile)
	var y := Field.road_y(unit.road) + 7
	var bell := wave.combat
	var ringing := bell.bell_left > 0 and bell.bell_column == unit.column
	var selected := session.bell_choice == unit.column and not wave.finished()
	var tint := MINT
	if ringing or selected or session.inspected == 3 * unit.road + unit.column:
		tint = GOLD
		cut(x - 18, y - 32, 36, 35, Color("#ffcb6059"), 6)
		star(x + 11, y - 30)
	var age := wave.tick - unit.last_tick
	var lean := 0
	if age < 9 and not wave.finished():
		lean = 3 if age < 4 else 1
	cut(x - 15, y - 5, 30, 7, Color("#2d443e"))
	var origin := Vector2(x - lean * unit.facing, y - 14)
	draw_set_transform(origin, 0.0, Vector2(-unit.facing, 1))
	var source := Rect2(unit.role * 32, unit.form * 32, 32, 32)
	draw_texture_rect_region(UNITS, Rect2(-16, -16, 32, 32), source)
	draw_set_transform(Vector2.ZERO)
	var progress := 1.0 - (unit.next_tick - wave.tick) / (unit.interval * Combat.HZ)
	box(x - 12, y - 2, 24, 4, INK)
	var width := roundi(22 * clampf(progress, 0.0, 1.0))
	if width > 0:
		box(x - 11, y - 1, width, 2, tint)


func _enemy(enemy: Marcher, x: int, y: int) -> void:
	var info := Book.profile(enemy.kind)
	if enemy.hidden():
		cut(x - 12, y + 7, 24, 6, Color("#844e3f"), 2)
		cut(x - 9, y + 3, 16, 8, Color("#a9714c"), 3)
		box(x - 6, y + 3, 6, 2, PAPER)
		box(x + 3, y + 6, 3, 2, PAPER)
		return
	var bob := 0
	if enemy.wait <= 0.0:
		bob = roundi(sin(enemy.tile * 5.0 + enemy.id))
	cut(x - 12, y + 10, 24, 5, Color("#3f233c88"), 2)
	var cell_x := enemy.kind % Book.Catalog.COLUMNS
	var cell_y := floori(float(enemy.kind) / Book.Catalog.COLUMNS)
	var source := Rect2(cell_x * 32, cell_y * 32, 32, 32)
	draw_texture_rect_region(ENEMIES, Rect2(x - 16, y + bob - 16, 32, 32), source)
	var width := 30 if info.boss else 20
	var left := x - (width >> 1)
	var bar_y := y - 20
	box(left - 1, bar_y - 1, width + 2, 5, INK)
	var filled := ceili(width * enemy.hp / float(info.hp))
	box(left, bar_y, filled, 3, GOLD if info.boss else CORAL)
	if enemy.effective_armor() > 0:
		var stripe := GOLD if enemy.dent.remaining > 0 else BLUE
		box(left, bar_y + 3, width, 2, stripe)
	if enemy.root_ticks > 0:
		label("X", left - 7, bar_y - 2, GOLD)
	elif enemy.slow.remaining > 0:
		label("-", left - 7, bar_y - 2, BLUE)
		box(left - 5, bar_y - 1, 1, 6, BLUE)
	if enemy.burn_source >= 0:
		cut(left + width + 3, bar_y - 2, 5, 8, CORAL, 2)
		box(left + width + 5, bar_y, 1, 4, GOLD)
	if enemy.mark.remaining > 0:
		star(left, bar_y - 10, MINT)
	if enemy.wait > 0.0:
		box(x - 4, bar_y - 6, 3, 4, WHITE)
		box(x + 1, bar_y - 6, 3, 4, WHITE)


func _impacts(wave: Wave) -> void:
	var lanes := {}
	for hit in wave.combat.impacts:
		var age: int = wave.tick - hit.tick
		var heal: bool = hit.role == Combat.HEAL
		var color: Color = MINT if heal else TRAILS[hit.role]
		var start := Vector2(Field.tile_x(hit.origin.x), Field.road_y(int(hit.origin.y)) - 7)
		if heal:
			start.y += 11
		var x := Field.tile_x(hit.end.x)
		var y := Field.road_y(int(hit.end.y)) + 4
		if age < 8:
			var end := Vector2(x, y)
			if hit.primary:
				var tail := start.lerp(end, age / 8.0).round()
				draw_line(tail, end, Color("#261d3791"), 3.0)
				draw_line(tail, end, color, 1.0)
			if hit.role == Combat.Role.SPARK and hit.primary:
				draw_arc(end, 5 + age * 2.2, 0.0, TAU, 12, color, 1.0)
			var extent := 3 + age
			for direction in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
				var spark: Vector2 = end + direction * extent
				box(roundi(spark.x) - 1, roundi(spark.y) - 1, 3, 3, color)
		var key := Vector2i(roundi(x / 24.0), y)
		var stack: int = lanes.get(key, 0)
		lanes[key] = stack + 1
		var number := "%.1f" % hit.amount
		number = ("+" if heal else "-") + number.trim_suffix(".0")
		var offset := (stack % 3) * 9
		var top := y - 23 - floori(age / 3.0) - offset
		center(number, x, top, GOLD if hit.fatal else color)
