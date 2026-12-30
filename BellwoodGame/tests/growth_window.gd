extends "res://tests/arena_window.gd"
## Normal controller input with a fixed, experienced party. No production save paths.
const Team := preload("res://arena/company.gd")


func _key(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		root.push_input(event, true)
		await process_frame
	await RenderingServer.frame_post_draw


func run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("A real QA window is required")
		quit(2)
		return
	change_scene_to_file("res://main.tscn")
	await scene_changed
	screen = current_scene
	if not screen.has_method("_activate"):
		quit(2)
		return
	var t := Team.new(709)
	t.get_unit(1).pos = Vector2(453, 204)
	t.get_unit(1).xp = 8
	t._deploy(2, Vector2(373, 248))
	t._deploy(2, Vector2(370, 162))
	t.get_unit(3).rank = 2
	t.get_unit(3).form = 1
	t._deploy(0, Vector2(307, 198))
	t.get_unit(4).xp = 4
	screen.team = t
	screen.queue_redraw()
	await RenderingServer.frame_post_draw
	await click(t.get_unit(1).pos)
	await tap("lock")
	expect(not screen.targets.has("retire") and t.get_unit(1).get("locked", false), "Lock")
	await tap("growth")
	for frame in 24:
		await process_frame
	await capture("growth")
	await tap("back")
	await drag(t.get_unit(1).pos, t.get_unit(2).pos)
	expect(screen.modal.is_empty() and t.units.size() == 4, "Prevent locked donor")
	await drag(t.get_unit(2).pos, t.get_unit(1).pos)
	await tap("pick1")
	await capture("evolution")
	await tap("accept")
	await capture("comparison")
	await tap("accept")
	expect(t.get_unit(1).rank == 2 and t.get_unit(1).xp == 8, "Keep experience")
	await drag(t.get_unit(3).pos, t.get_unit(1).pos)
	await tap("pick1")
	await tap("accept")
	await tap("accept")
	expect(t.get_unit(1).rank == 3 and t.get_unit(1).locked, "Mastery")
	await tap("main")
	if not t.battle:
		quit(1)
		return
	await tap("speed")
	await wait_report()
	expect(t.battle.outcome == Team.Battle.WIN, "First victory")
	await capture("xp_report")
	await tap("details")
	await capture("xp_details")
	await tap("back")
	await tap("accept")
	expect(t.wave == 2 and t.get_unit(1).xp == 9, "Level ten")
	await capture("level_up")
	for frame in 32:
		await process_frame
	await click(t.get_unit(1).pos)
	await capture("awakened")
	await _key(KEY_I)
	expect(screen.modal == "growth", "Keyboard growth")
	await capture("mastery")
	await tap("back")
	await _key(KEY_K)
	expect(not t.get_unit(1).locked, "Keyboard unlock")
	await _key(KEY_K)
	await tap("main")
	if not t.battle:
		quit(1)
		return
	await capture("sanctum")
	expect(t.battle.allies[0].gift_tick == 0, "Barrier on deployment")
	await tap("speed")
	await wait_report()
	expect(t.battle.outcome == Team.Battle.WIN, "Second victory")
	await tap("accept")
	screen._save(true)
	var restored: Team = screen.checkpoint.resume_run()
	expect(restored.wave == 3 and restored.get_unit(1).locked and (
		restored.get_unit(1).xp == 9 and restored.get_unit(4).xp == 6), "Load and cap")
	await _render_gifts()
	print("Growth window / protection, both promotions, level 10, awakening, two victories, ",
		"reload / failures = ", failures)
	quit(1 if failures else 0)


func _render_gifts() -> void:
	# Staged encounters for the renderer only, after the two controller-driven battles.
	screen.set_physics_process(false)
	screen.set_process(false)
	var previous: Team = screen.team
	for family in [0, 1, 2, 3, 4, 5, 30]:
		var t := Team.new(900 + family)
		t.units.clear()
		t._deploy(family, Vector2(344, 204))
		t.units[0].rank = 3
		t.units[0].form = 4
		t.units[0].xp = 9
		t._deploy(0, Vector2(300, 250))
		t.start()
		screen.team = t
		var b := t.battle
		b.enemies.clear()
		for x in [377, 414, 459, 503]:
			b._summon(0, Vector2(x, 204))
			b.enemies.back().hp = 900
			b.enemies.back().max_hp = 900
		if family == 5:
			b.allies[1].hp = 0
		b.advance(6 * b.STEP)
		expect(b.allies[0].gift_tick >= 0, "Field effect for family %d" % family)
		screen.reduced = false
		screen.queue_redraw()
		await capture("gift_%d" % family)
		var motion := root.get_texture().get_image().get_data()
		screen.reduced = true
		screen.queue_redraw()
		await RenderingServer.frame_post_draw
		var still := root.get_texture().get_image().get_data()
		expect(motion != still, "Reduced frame changes for family %d" % family)
		screen.queue_redraw()
		await RenderingServer.frame_post_draw
		expect(still == root.get_texture().get_image().get_data(), "Consistent reduced frame")
	screen.team = previous
	screen.reduced = false
	print("Rendered seven staged awakening effects and reduced-motion frames")
