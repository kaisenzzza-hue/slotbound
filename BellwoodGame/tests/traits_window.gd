extends SceneTree
## Fixed party, production main scene, real window and viewport input.
const Team := preload("res://arena/company.gd")
var game: Control
var failures := 0
var losses := 0
var paused_count := 0
var inspected := 0


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-") or DisplayServer.get_name() == "headless":
		push_error("Run only with an isolated Bellwood-QA- window")
		quit(2)
		return
	_run.call_deferred()


func check(ok: bool, why: String) -> void:
	if not ok:
		failures += 1
		push_error(why)


func _mouse(position: Vector2, down: bool) -> void:
	var event := InputEventMouseButton.new()
	event.position = position
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = down
	root.push_input(event, true)


func _drag(from: Vector2, to: Vector2) -> void:
	await RenderingServer.frame_post_draw
	_mouse(from, true)
	var drag := InputEventMouseMotion.new()
	drag.position = to
	drag.button_mask = MOUSE_BUTTON_MASK_LEFT
	root.push_input(drag, true)
	_mouse(to, false)
	await RenderingServer.frame_post_draw


func _click(key: String) -> void:
	await RenderingServer.frame_post_draw
	if not game.targets.has(key):
		check(false, "Missing " + key + " in " + game.modal)
		return
	var point: Vector2 = game.targets[key].get_center()
	check(game.hit(point) == key, "Overlap " + key)
	_mouse(point, true)
	_mouse(point, false)
	await RenderingServer.frame_post_draw


func _capture(file: String) -> void:
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png("user://" + file + ".png") == OK, file)


func _run() -> void:
	Engine.set_meta("test_checkpoint", "user://traits-%d.bin" % Time.get_ticks_usec())
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	root.focus_exited.connect(func(): losses += 1)
	var team := Team.new(15)
	game.team = team
	team._deploy(2, Vector2(396, 246))
	team._deploy(2, Vector2(370, 196))
	team._deploy(2, Vector2(410, 156))
	team._deploy(0, Vector2(295, 194))
	var point: Vector2 = team.units[0].pos
	await _drag(point, point)
	await _click("traits")
	for id in range(1, 32):
		await _click("badge_id%d" % id)
		check(game.badge_id == id, "Inspect trait %d" % id)
		for variant in Team.Traits.CATALOG[id - 1].values.size():
			await _click("badge_value%d" % variant)
			check(game.badge_index == variant, "Inspect value")
			inspected += 1
		if id == 31:
			check(not game.targets.has("accept"), "Rank gate")
	await _click("badge_id1")
	await _click("badge_value2")
	await _capture("trait_picker")
	await _click("accept")
	check(team.get_unit(1).get("traits", {}) == {0:[1,2]}, "Learn Edgewise")
	await _click("learn0")
	await _click("badge_id5")
	check(not game.targets.has("accept"), "Cannot overwrite")
	await _click("back")
	await _click("close_unit")
	if failures:
		quit(1)
		return
	await _promote(team, 2, 1, 1, 13, 2)
	await _promote(team, 4, 3, 2, 31, 0)
	await _promote(team, 3, 1, 1, 30, 2)
	check(team.get_unit(1).traits == {0:[1,2], 1:[13,2], 2:[30,2]}, "Keep three choices")
	await _drag(point, point)
	await _capture("trait_unit")
	await _click("close_unit")
	var source: Vector2 = team.get_unit(5).pos
	await _drag(source, source)
	await _click("learn0")
	await _click("badge_id7")
	await _click("badge_value3")
	await _click("accept")
	await _drag(source, point)
	await _click("pick0")
	await _capture("trait_absorb")
	await _click("accept")
	check(team.units.size() == 1 and team.get_unit(1).get("ration", 0) == 4, "Absorb bonus")
	check(team.get_unit(1).seals == {0:1}, "Imprint")
	await _click("undo")
	check(team.units.size() == 2 and not team.get_unit(1).has("ration"), "Undo absorption")
	await _drag(source, point)
	await _click("pick0")
	await _click("accept")
	if failures:
		quit(1)
		return
	await _click("main")
	await _click("study1")
	var tick: int = team.battle.tick
	await _click("socket_badge2")
	check(not game.targets.has("accept") and team.battle.tick == tick, "Combat inspection")
	await _capture("trait_combat")
	await _click("back")
	for frame in 4800:
		if team.battle.outcome != Team.Battle.PLAYING:
			break
		if team.battle.paused:
			check(losses > paused_count, "Unexpected pause")
			paused_count += 1
			game._main_action()
		await process_frame
	check(team.battle.outcome == Team.Battle.WIN and game.modal == "report", "Win wave")
	await _click("accept")
	check(team.wave == 2 and not team.units[0].has("ration"), "Advance and expire")
	game._save(true)
	var reloaded: Team = game.checkpoint.resume_run()
	check(not game.save_error and reloaded.units == team.units, "Resume committed plan")
	print("Traits window / 31 profiles / ", inspected, " values / both promotions / ",
		"absorption / undo / battle / reload / focus pauses ", paused_count,
		" / failures = ", failures)
	quit(1 if failures else 0)


func _promote(team: Team, donor: int, receiver: int, branch: int, id: int, value: int) -> void:
	var unit := team.get_unit(receiver)
	await _drag(team.get_unit(donor).pos, unit.pos)
	await _click("pick%d" % branch)
	await _click("accept")
	check(game.modal == "traits" and game.promoting, "Open promotion selection")
	if donor == 2:
		await _click("badge_id1")
		check(not game.targets.has("accept"), "Duplicate blocked")
		await _click("back")
		check(team.units.size() == 5 and unit.rank == 1, "Cancel keeps donor")
		await _click("accept")
	await _click("badge_id%d" % id)
	await _click("badge_value%d" % value)
	if id == 30:
		await _capture("trait_promotion")
	await _click("accept")
	check(team.get_unit(donor).is_empty(), "Confirmed donor")
	await _click("close_unit")
