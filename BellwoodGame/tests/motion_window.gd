extends "res://tests/long_window.gd"
## Inspect real frames using the same arena and input path as both campaigns.
const FIXTURE := preload("res://tests/encounters_test.gd").CompanyForWave
const M := preload("res://arena/motion.gd")
var frames := 0
var hits := {}
var captured := {}


func _run() -> void:
	root.focus_exited.connect(func(): losses += 1)
	Engine.set_meta("test_checkpoint", "user://motion-window-%d.bin" % Time.get_ticks_usec())
	change_scene_to_file("res://main.tscn")
	await _scene("res://main.tscn")
	if game.reduced:
		await _key_v()
	await _proof()
	await _idle()
	if failures == 0:
		await _showcase()
	if failures == 0:
		await _casters()
	if failures == 0:
		await _preferences()
	print("Motion window / ", frames, " frames / ", hits.keys(), " / captures ", captured,
		" / focus pauses ", pauses, " / failures = ", failures)
	quit(1 if failures else 0)


func _key_v() -> void:
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_V
		key.pressed = down
		root.push_input(key, true)
	await _frame()


func _proof() -> void:
	var sheet := Sheet.new()
	sheet.size = Vector2(640, 360)
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(sheet)
	await _frame()
	await _capture("poses")
	for index in 3:
		sheet.page = index
		sheet.queue_redraw()
		await _frame()
		await _capture("poses%d" % index)
	sheet.queue_free()
	await _frame()


func _snap() -> PackedByteArray:
	return root.get_texture().get_image().get_data()


func _idle() -> void:
	var before := _snap()
	var plan: Dictionary = game.team.snapshot()
	var changed := false
	for i in 55:
		await _frame()
		if i % 5 == 0 and _snap() != before:
			changed = true
	check(changed and game.team.snapshot() == plan, "Breathing, stationary plan")
	await _key_v()
	before = _snap()
	for i in 30:
		await _frame()
	check(game.reduced and _snap() == before, "Reduced idle")
	await _key_v()


func _shot(tag: String) -> void:
	if captured.has(tag):
		return
	captured[tag] = game.team.battle.tick
	var img := root.get_texture().get_image()
	check(img.save_png("user://fx_" + tag + ".png") == OK, "Save " + tag)


func _showcase() -> void:
	game.team = FIXTURE.make(12)
	game.team.choose_region(5)
	# The regional regression party plus a real one-use guard.
	game.team.units[0].gear.append(2)
	game.team.levels[2] = 1
	game._clear()
	game._show("")
	await _frame()
	await _click("main")
	var b: Run.Battle = game.team.battle
	check(b != null and b.enemies[0].role == 76, "Owl encounter")
	if failures:
		return
	var rang := false
	for i in 1800:
		if b.outcome != b.PLAYING or failures:
			break
		if b.paused:
			check(losses > pauses, "Unexpected pause")
			pauses += 1
			await _click("main")
		if b.tick >= 20 and not rang:
			await _click("ring%d" % b.allies[0].group)
			rang = true
			_shot("ring")
		for event in b.motion.events:
			hits[event.type] = true
			if event.type == M.BLOCK:
				_shot("guard")
			if event.type == M.HEAL:
				_shot("heal")
		if b.motion.events.size() >= 4:
			_shot("volley")
		if b.motion.fallen:
			_shot("fall")
		if b.motion.blasts:
			_shot("blast")
		if b.enemies and b.enemies[0].warning_at > b.tick:
			_shot("warning")
		if "--capture" in OS.get_cmdline_user_args():
			var pic := root.get_texture().get_image()
			check(pic.save_png("user://frame%04d.png" % frames) == OK, "Sequence")
		frames += 1
		await _frame()
	check(b.outcome == b.WIN and game.modal == "report" and not game.save_error, "Boss victory")
	check(captured.has_all(["ring", "warning", "blast", "fall", "volley"]), "Visible sequence")
	check(hits.has(M.HIT) and hits.has(M.BLOCK), "Blocks and attacks")


func _casters() -> void:
	var plan := FIXTURE.make(12)
	plan.units.clear()
	for i in 7:
		var family := 6 + i if i < 6 else 30
		plan._deploy(family, Run.POSITIONS[[1, 5, 0, 3, 4, 2, 6][i]])
		plan.units.back().form = 4 if i in [3, 6] else 2
		plan.units.back().rank = 3
	plan.choose_region(3)
	game.team = plan
	game._clear()
	game._show("")
	await _frame()
	await _click("main")
	var b := plan.battle
	var sources := {}
	for i in 1600:
		if b.outcome != b.PLAYING or failures:
			break
		if b.paused:
			check(losses > pauses, "Unexpected caster pause")
			pauses += 1
			await _click("main")
		for event in b.motion.events:
			hits[event.type] = true
			if event.ally and event.type in [M.CAST, M.HIT]:
				sources[event.role] = true
			if event.type == M.CAST and b.tick == event.tick + 2:
				_shot("cast")
			if event.type == M.BURN:
				_shot("burn")
		if "--capture" in OS.get_cmdline_user_args():
			var pic := root.get_texture().get_image()
			check(pic.save_png("user://caster%04d.png" % i) == OK, "Caster frames")
		await _frame()
	check(hits.size() == 6 and sources.size() == 7, "All feedback types and classes")
	check(not game.save_error and game.modal == "report", "Mixed party complete")
	print("Spell effects / ", sources.keys(), " / outcome ", b.outcome, " / ticks ", b.tick)


func _preferences() -> void:
	await _click("back")
	await _open()
	await _click("home")
	await _click("motion")
	await _capture("reduced")
	check(game.reduced, "Long menu setting")
	await _click("leave")
	await _scene("res://main.tscn")
	check(game.reduced, "Shared after changing modes")
	var t := FIXTURE.make(12)
	t.choose_region(5)
	game.team = t
	game._show("")
	await _frame()
	await _click("main")
	var b := t.battle
	for i in 600:
		if b.outcome != b.PLAYING or b.enemies[0].warning_at > b.tick:
			break
		await _frame()
	check(b.outcome == b.PLAYING and b.enemies[0].warning_at > b.tick, "Reduced warning")
	_shot("quiet")
	await _click("main")
	await _click("back")
	var tick := b.tick
	var frozen := _snap()
	for i in 18:
		await _frame()
	check(b.paused and b.tick == tick and frozen == _snap(), "Pause freezes rendered pixels")
	await _click("home")
	await _click("motion")
	await _click("back")
	check(not game.reduced and b.tick == tick, "Change without advancing")
	await _click("main")
	await _click("speed")
	await _frame()
	check(b.speed == 2 and b.tick > tick, "Resume at double speed")


class Sheet extends "res://ui/pixel_canvas.gd":
	const Rig := preload("res://arena/sprite_pose.gd")
	const U := preload("res://art/watch-215.png")
	const E := preload("res://art/watch-bestiary.png")
	var rig := Rig.new()
	var page := -1

	func _draw() -> void:
		box(0, 0, 640, 360, DARK)
		if page >= 0:
			_all()
			return
		var names := ["REST", "BREATHE", "LEFT", "PASS", "RIGHT", "WIND", "STRIKE",
			"RETURN", "CAST", "HIT", "STUN", "FALL"]
		for i in names.size():
			var x := 34 + 52 * i
			center(names[i], x, 11, GOLD)
			for j in 8:
				var y := 44 + j * 41
				cut(x - 25, y - 19, 49, 39, Color("#9bb879") if j % 2 == 0 else PANEL)
				var role: int = [0, 1, 2, 3, 4, 5, 6, 76][j]
				var src := Rect2((30 if j == 6 else j) * 32, 0, 32, 32) if j < 7 else M.Map.cell(76)
				rig.draw(self, U if j < 7 else E, src, Vector2(x, y), j < 7, role,
					1 if j < 7 else -1, 32, i)

	func _all() -> void:
		var index := 0
		for n in range(page * 100, mini(292, (page + 1) * 100)):
			var ally := n < 215
			var x := 32 + 64 * (index % 10)
			var y := 18 + 36 * floori(index / 10.0)
			var family := floori(n / 5.0)
			var role := Run.Rules.class_of(family) if ally else n - 215
			var src := Rect2(family * 32, n % 5 * 32, 32, 32) if ally else M.Map.cell(role)
			rig.draw(self, U if ally else E, src, Vector2(x - 15, y), ally, role,
				1 if ally else -1, 25, M.LEFT)
			rig.draw(self, U if ally else E, src, Vector2(x + 14, y), ally, role,
				1 if ally else -1, 25, M.STRIKE)
			index += 1
