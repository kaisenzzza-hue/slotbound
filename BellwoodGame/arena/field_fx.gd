extends "res://ui/pixel_canvas.gd"
## All positions are in the 640 x 360 canvas. Effects use simulation ticks only.
const M := preload("res://arena/motion.gd")
const R := preload("res://arena/rules.gd").Role
const TINT := [
	Color("#ffce6e"), Color("#ff9ca8"), Color("#abceff"),
	Color("#ff9666"), Color("#7ae6fa"), Color("#9ce5b7"), Color("#ff85ce")
]
const EMBER := Color("#ff9a41")
const PINK := Color("#ff79bc")
const ICE := Color("#8cf7ff")
const BOUNDS := Rect2(219, 109, 378, 182)
const SETTINGS := "user://bellwood-motion-v1.cfg"
const Rig := preload("res://arena/sprite_pose.gd")
var rig := Rig.new()
var reduced := false
var planning_time := 0.0
var motion_unsaved := false
var dim_field := false
var unit_labels := false


func _load_motion() -> void:
	var cfg := ConfigFile.new()
	if FileAccess.file_exists(SETTINGS) and cfg.load(SETTINGS) == OK:
		reduced = cfg.get_value("display", "reduced", false) == true
		dim_field = cfg.get_value("display", "dim", false) == true
		unit_labels = cfg.get_value("display", "labels", false) == true


func _toggle_motion() -> void:
	reduced = not reduced
	_save_display()


func _save_display() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("display", "reduced", reduced)
	cfg.set_value("display", "dim", dim_field)
	cfg.set_value("display", "labels", unit_labels)
	motion_unsaved = cfg.save(SETTINGS) != OK
	queue_redraw()


func _motion_label() -> String:
	return "V / MOTION   " + ("REDUCED" if reduced else "FULL") + (
		" / UNSAVED" if motion_unsaved else "")


func _point_in_field(p: Vector2) -> Vector2:
	return p.round().clamp(BOUNDS.position, BOUNDS.end - Vector2.ONE)


func _ray(start: Vector2, end: Vector2, ink: Color, width := 1.0) -> void:
	draw_line(_point_in_field(start), _point_in_field(end), ink, width, false)


func _gem(p: Vector2, radius: int, color: Color) -> void:
	var x := roundi(p.x)
	var y := roundi(p.y)
	if not BOUNDS.grow(-radius).has_point(p):
		return
	box(x - radius, y, radius * 2 + 1, 1, color)
	box(x, y - radius, 1, radius * 2 + 1, color)
	if radius > 1:
		box(x - 1, y - 1, 3, 3, color)
		box(x, y, 1, 1, WHITE)


func _ring_at(p: Vector2, radius: float, color: Color, width := 1, count := 28) -> void:
	# Clip segments at the turf, leaving both the HUD and item strip untouched.
	var last := p + Vector2.RIGHT * radius
	for i in range(1, count + 1):
		var next := p + Vector2.from_angle(TAU * i / count) * radius
		if BOUNDS.has_point(last) or BOUNDS.has_point(next):
			_ray(last, next, color, width)
		last = next


func _sweep(p: Vector2, angle: float, radius: float, width: float, color: Color) -> void:
	var edge := PackedVector2Array()
	var inner := PackedVector2Array()
	for i in 12:
		var k := i / 11.0
		var d := Vector2.from_angle(angle + (k - 0.5) * 2.5)
		edge.append((p + d * radius).round())
		inner.append((p + d * (radius - width * sin(PI * k))).round())
	for i in 11:
		if BOUNDS.has_point(edge[i]) and BOUNDS.has_point(edge[i + 1]):
			_ray(inner[i], edge[i], color, 2)
			_ray(edge[i], edge[i + 1], WHITE, 2)
			_ray(inner[i], inner[i + 1], color, 2)


func _spray(p: Vector2, ink: Color, age: int, seed_id: int, n: int) -> void:
	for i in n:
		var dir := Vector2.from_angle(seed_id * 0.61 + i * TAU / n)
		var tip := p + dir * (4 + age * (1.1 + float(i % 3) * 0.60))
		tip.y += age * (age - 7) * 0.1
		if not BOUNDS.grow(-3).has_point(tip):
			continue
		if i % 3 == 0:
			_gem(tip, 2 if age <= 5 else 1, ink)
		else:
			_ray(tip - dir * (4 if age < 5 else 2), tip, ink, 2)


func _bolt(tail: Vector2, head: Vector2, color: Color, role: int, age: int) -> void:
	var d := tail.direction_to(head)
	if d == Vector2.ZERO:
		return
	var side := d.orthogonal()
	# The simulation resolves a hit immediately. A travelling glint follows that trace.
	var p := tail.lerp(head, minf(1.0, 0.36 + age * 0.16))
	var stem := tail.lerp(head, 0.08 + age * 0.13)
	_ray(stem, head, Color(INK, 0.62), 3)
	_ray(stem, head, color)
	if role == R.BOW or role == R.PIKE:
		var shaft := p - d * minf(p.distance_to(tail), 14 if role == R.BOW else 25)
		_ray(shaft, p, color, 4)
		_ray(shaft, p, WHITE, 2)
		for signum in [-1, 1]:
			_ray(p, p - d * 6 + side * signum * 3, color, 2)
			_ray(shaft, shaft - d * 4 + side * signum * 2, color, 2)
		return
	_gem(p, 4, color)
	for k in 4:
		if p.distance_to(tail) < 6 + k * 5:
			break
		var q := p - d * (6 + k * 5)
		var offset := side * (3 + k) * sin(k + age * 0.6)
		match role:
			R.SPARK: _gem(q + offset, 3 - (k >> 1), GOLD if k < 2 else EMBER)
			R.TIDE:
				_ring_at(q + offset, 2 + k % 2, ICE, 1, 8)
				_gem(q - offset, 1, WHITE)
			R.MOTH:
				_gem(q + offset, 2, PINK)
				_gem(q - offset, 2, WHITE)
			_: _gem(q + offset, 2, color)


func _attack_fx(e: Dictionary, age: int, color: Color) -> void:
	var start: Vector2 = e.from
	var end: Vector2 = e.to
	var role: int = e.role if e.ally else -1
	var heading := start.angle_to_point(end)
	if e.type == M.CAST:
		_ring_at(start, 12 + age, Color(color, 0.85), 2, 8)
		_ring_at(end, 9 + age * 2, color, 2, 8)
		for i in 4:
			_gem(end + Vector2.from_angle(i * PI * 0.5 + age * 0.12) * (10 + age * 2),
				2, WHITE)
	if role == R.WARD or (role == -1 and not e.ranged):
		var angle := heading + (age - 2) * 0.24
		_sweep(start, angle, (19 if e.boss else 14) + age, 5, color)
	elif role == R.BELL:
		_ring_at(end, 5 + age * 2, color, 2, 14)
		_ring_at(end, 2 + age * 2, WHITE, 1, 14)
	else:
		_bolt(start, end, color, role, age)


func _impact(e: Dictionary, tick: int) -> void:
	var age: int = tick - e.tick
	var p: Vector2 = e.to
	var color := _color(e)
	if age >= 10:
		return
	if e.type == M.BLOCK:
		var s := p + Vector2(-9 if e.from.x < p.x else 9, 0)
		var shield := PackedVector2Array()
		for v in [Vector2(-6,-7), Vector2(6,-7), Vector2(5,2), Vector2(0,7),
				Vector2(-5,2), Vector2(-6,-7)]:
			shield.append(_point_in_field(s + v))
		draw_polyline(shield, INK, 4)
		draw_polyline(shield, ICE, 2)
		_gem(s - Vector2(0, 2), 2, WHITE)
	elif e.type == M.HEAL:
		if e.from != p and age < 6:
			var q: Vector2 = e.from.lerp(p, (age + 1) / 6.0)
			_gem(q + Vector2(0, -sin(PI * age / 5.0) * 9), 3, MINT)
		for i in 3:
			var k := p + Vector2(i * 11 - 11, -age - 4 * (i % 2))
			var x := int(k.x)
			var y := int(k.y)
			box(x - 4, y - 1, 9, 3, Color("#2e805b"))
			box(x - 1, y - 4, 3, 9, Color("#2e805b"))
			box(x - 3, y, 7, 1, MINT)
			box(x, y - 3, 1, 7, MINT)
	elif e.type == M.BURN:
		_gem(p + Vector2(4, -age), 3, EMBER)
		_gem(p + Vector2(-3, -age - 2), 2, GOLD)
	else:
		if e.type != M.ECHO and age < 6:
			_attack_fx(e, age, color)
		if age < 3:
			_gem(p, 5 - age, WHITE)
		_spray(p, color, age, e.id + e.tick, 8 if e.type == M.CAST else 5)


func _color(e: Dictionary) -> Color:
	match e.type:
		M.HEAL: return MINT
		M.BLOCK: return ICE
		M.BURN: return EMBER
		_: return TINT[e.role] if e.ally else CORAL


func _numbers(events: Array[Dictionary], tick: int, bars: Array[Rect2i]) -> void:
	var groups := {}
	for e in events:
		var key := Vector2i(e.id, int(signf(e.amount)))
		if not groups.has(key) or tick - groups[key].tick > 6:
			groups[key] = e.duplicate()
		else:
			groups[key].amount += e.amount
			groups[key].to = e.to
			groups[key].tick = e.tick
	var sorted := groups.values()
	sorted.reverse()
	for e in sorted.slice(0, 10):
		var label_text := "BLOCK" if e.amount == 0 else (
			"+" if e.amount < 0 else "") + str(maxi(1, roundi(absf(e.amount))))
		var w := label_text.length() * 6 + 6
		var y: int = roundi(e.to.y) - 34 - (0 if reduced else tick - e.tick)
		var x := clampi(roundi(e.to.x) - (w >> 1), 220, 596 - w)
		for shift in [0, -12, 12, -24, 24, -36, 36]:
			var rect := Rect2i(x, clampi(y + shift, 109, 277), w, 11)
			if bars.any(func(r): return r.intersects(rect)):
				continue
			bars.append(rect)
			cut(x, rect.position.y, w, 11, Color("#211828dc"), 2)
			center(label_text, rect.get_center().x, rect.position.y + 2, _color(e))
			break


func _awake_halo(p: Vector2, role: int, tick: int) -> void:
	var ink: Color = TINT[role]
	var base := p + Vector2(0, 12)
	var last := base + Vector2(18, 0)
	for i in range(1, 19):
		var point := base + Vector2.from_angle(i * TAU / 18) * Vector2(18, 6)
		_ray(last, point, Color(ink, 0.85), 2)
		last = point
	for i in 3:
		var angle := (0.0 if reduced else tick * 0.06) + i * TAU / 3
		_gem(p + Vector2.from_angle(angle) * Vector2(19, 15), 2, GOLD)


func _gift_fx(a: M.F, tick: int) -> void:
	var age := tick - a.gift_tick
	if reduced or a.gift_tick < 0 or age >= 16:
		return
	var path := a.gift_points
	var ink: Color = TINT[a.role]
	match a.role:
		R.BOW:
			for signum in [-1, 1]:
				var offset := Vector2(0, 5 * signum)
				_bolt(path[0] + offset, path.back() + offset, GOLD, R.BOW, mini(age, 6))
		R.PIKE:
			_ray(path[0], a.pos, ink, 3)
			_sweep(a.pos, path[0].angle_to_point(path[1]), 21 + age * 2, 8, ink)
		R.WARD:
			for point in path.slice(1):
				_ring_at(point, 17 + (age >> 1), ink, 2, 8)
		R.SPARK:
			for i in range(1, path.size()):
				var mid := path[i - 1].lerp(path[i], 0.5)
				mid.y += 7 if (age + i) % 6 < 3 else -7
				_ray(path[i - 1], mid, GOLD, 2)
				_ray(mid, path[i], WHITE, 2)
				_gem(path[i], 3, ink)
		R.TIDE:
			_ring_at(path[1], 10 + age * 3, ICE, 2, 12)
			for point in path.slice(2):
				_gem(point, 5, WHITE)
		R.BELL:
			_ray(path[1], path[1] + Vector2.UP * (10 + age * 2), WHITE, 3)
			_spray(path[1], ink, age, a.id, 12)
		R.MOTH:
			for point in path.slice(1):
				_ring_at(point, 12 + age, ink, 1, 6)
				_gem(point - Vector2(0, age + 4), 2, ink)
