extends "res://tests/encounters_test.gd"
## Real viewport, isolated checkpoint. Fixed armies keep the encounter fixtures repeatable.
var game: Control
var focus_losses := 0
var resumed := 0


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-") or DisplayServer.get_name() == "headless":
		push_error("Use a window in an isolated Bellwood-QA- project copy")
		quit(2)
		return
	_run.call_deferred()


func _click(key: String) -> void:
	await RenderingServer.frame_post_draw
	if not game.targets.has(key):
		check(false, "Missing control " + key)
		return
	var point: Vector2 = game.targets[key].get_center()
	check(game.hit(point) == key, "Overlapped " + key)
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = point
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		root.push_input(event, true)
	await RenderingServer.frame_post_draw


func _capture(file: String) -> void:
	await RenderingServer.frame_post_draw
	var picture := root.get_texture().get_image()
	check(picture.save_png("user://" + file + ".png") == OK, "Capture " + file)


func _run() -> void:
	Engine.set_meta("test_checkpoint", "user://enemy-window-%d.bin" % Time.get_ticks_usec())
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	root.focus_exited.connect(func(): focus_losses += 1)
	game.team = CompanyForWave.make(6)
	game.queue_redraw()
	await _click("intel")
	for region in 6:
		await _click("region%d" % region)
		for i in 77:
			if B.Book.profile(i).region == region:
				await _click("enemy%d" % i)
				check(game.scout_kind == i and game.modal == "intel", "Inspect E%d" % (i + 1))
				if i == 13: await _capture("watch_catalog")
				if i == 76: await _capture("owl_catalog")
	check(game.team.region == 0, "Browsing has no side effects")
	await _click("region0")
	await _click("log")
	await _capture("arrival_log")
	await _click("newer_pack")
	check(game.scout_index == 1, "Second page")
	await _click("back")
	await _click("wave_info")
	await _click("region4")
	await _click("accept")
	check(game.team.region == 4, "Commit region")
	await _capture("kiln_plan")
	await _click("undo")
	check(game.team.region == 0, "Undo")
	if failed:
		quit(1)
		return
	for region in 6:
		for wave in [4, 8, 12]:
			await _fight(region, wave)
			if failed:
				quit(1)
				return
	check(wins == 18, "All bosses defeated")
	print("Inspected 77 profiles, regional boss victories ", wins, "/18, focus pauses ",
		resumed, " / failures = ", failed)
	quit(1 if failed else 0)


func _fight(region: int, wave: int) -> void:
	game.team = CompanyForWave.make(wave)
	game._show("")
	game._clear()
	await _click("intel")
	if region:
		await _click("region%d" % region)
		await _click("accept")
	else:
		await _click("back")
	await _click("main")
	var b: B = game.team.battle
	if b == null:
		check(false, "Start battle")
		return
	check(b.region == region, "Right region")
	if wave == 4 and region == 0:
		await _click("inspect_8_-1")
		check(game.scout_kind == 8 and not game.targets.has("accept"), "Inspect in combat")
		var tick := b.tick
		await _click("region3")
		check(b.tick == tick and b.region == 0, "Read-only scout freezes time")
		await _click("back")
	await _click("speed")
	var captured := false
	for frame in 6000:
		if b.outcome != B.PLAYING:
			break
		if b.paused:
			if focus_losses <= resumed:
				check(false, "Unexpected pause")
				return
			game._main_action()
			resumed = focus_losses
		if region == 5 and wave == 12 and not captured and b.enemies and (
				b.enemies[0].warning_at > b.tick):
			captured = true
			await _capture("owl_strike")
		await process_frame
	await RenderingServer.frame_post_draw
	check(not game.save_error and game.modal == "report" and b.outcome == B.WIN,
		"Finish wave " + str(wave))
	if b.outcome == B.WIN:
		wins += 1
	print("Region ", region, " wave ", wave, " defeated ", b.defeated, " tick ", b.tick)
	if region == 5 and wave == 12:
		await _capture("owl_win")
