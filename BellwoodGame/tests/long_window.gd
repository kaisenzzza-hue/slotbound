extends SceneTree
## Real window, fixed simulation speed, no scene state edits or injected rewards.
const Run := preload("res://arena/long_watch.gd")
var game: Control
var failures := 0
var wins := 0
var bosses := 0
var pauses := 0
var losses := 0
var blurred_fight := 0
var blurred_tick := -1


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-Long-") or (
			DisplayServer.get_name() == "headless"):
		push_error("Use the isolated Long Watch QA window")
		quit(2)
		return
	_run.call_deferred()


func check(ok: bool, text: String) -> void:
	if not ok:
		failures += 1
		push_error(text)


func _notification(what: int) -> void:
	if what == Node.NOTIFICATION_WM_CLOSE_REQUEST:
		print("OS close request after ", wins, " wins, focus events ", losses)


func _frame() -> void:
	await RenderingServer.frame_post_draw
	game = current_scene


func _point(point: Vector2) -> void:
	for down in [true, false]:
		var ev := InputEventMouseButton.new()
		ev.position = point
		ev.button_index = MOUSE_BUTTON_LEFT
		ev.pressed = down
		root.push_input(ev, true)
	await _frame()


func _click(key: String) -> void:
	if failures:
		return
	if not game.targets.has(key):
		check(false, "Missing " + key + " in " + game.modal)
		return
	var point: Vector2 = game.targets[key].get_center()
	check(game.hit(point) == key, "Covered " + key)
	await _point(point)


func _capture(tag: String) -> void:
	await _frame()
	var pic := root.get_texture().get_image()
	check(pic.save_png("user://long_" + tag + ".png") == OK, "Screenshot " + tag)


func _scene(path: String) -> void:
	for i in 60:
		await _frame()
		if game != null and game.scene_file_path == path:
			await _frame()
			return
	check(false, "Failed to open " + path)


func _open() -> void:
	await _click("home")
	await _click("long_watch")
	await _scene("res://long_watch.tscn")


func _run() -> void:
	root.title = "Bellwood QA / 60 waves in progress"
	root.close_requested.connect(func(): print("Window close requested at wave ", wins + 1))
	root.focus_exited.connect(_record_blur)
	change_scene_to_file("res://main.tscn")
	await _scene("res://main.tscn")
	var old: Dictionary = game.team.snapshot()
	await _open()
	if failures:
		quit(1)
		return
	if game.modal != "":
		await _click("back")
	await _click("home")
	await _click("reset")
	await _click("accept")
	await _capture("start")
	for n in range(1, 61):
		check(game.run.wave == n and not game.save_error, "Wave " + str(n))
		check(game.run.region == floori((n - 1) / 10.0), "Field region " + str(n))
		if n % 10 == 1:
			await _capture("arrival%d" % n)
		await _prepare(n)
		if failures:
			break
		await _fight(n)
		if failures:
			break
		if n % 10 == 0 and n < 60:
			await _capture("crossing%d" % n)
		await _click("accept")
		if n == 30:
			var plan: Dictionary = game.run.snapshot()
			await _click("home")
			await _click("leave")
			await _scene("res://main.tscn")
			check(game.team.snapshot() == old, "Original slot unchanged")
			await _open()
			check(game.run.snapshot() == plan, "Resume wave 31")
	if not failures:
		check(game.modal == "home" and game.run.wave == 60, "Campaign menu")
		await _click("leave")
		await _scene("res://main.tscn")
		check(game.team.snapshot() == old, "Original run still unchanged")
		await _open()
		check(game.modal == "report" and game.team.wave == 60, "Restore victory")
	if failures:
		await _capture("failure")
	print("Window wins ", wins, "/60 bosses ", bosses, "/18 focus pauses ", pauses,
		" / failures = ", failures)
	quit(1 if failures or wins != 60 else 0)


func _prepare(n: int) -> void:
	var run: Run = game.run
	if n in [3, 7]:
		await _click("cores")
		if n == 7:
			await _click("filter2")
			await _click("sigil47")
		await _click("accept")
	for u in run.units:
		if not u.get("traits", {}).is_empty():
			continue
		await _point(u.pos)
		await _click("learn0")
		await _click("badge_id1")
		await _click("badge_value2")
		await _click("accept")
		await _click("close_unit")
	if n == 31:
		await _click("route")
		await _capture("map")
		await _click("back")
	if n in [11, 40, 60]:
		await _click("intel")
		check(not game.targets.has("accept"), "Fixed region")
		await _capture("scout" + str(n))
		await _click("back")
	if n < 3 or n > 50 or failures:
		return
	await _click("train")
	for rank in [1, 2]:
		for u in run.units:
			if u.rank == rank and run.lessons and n >= (3 if rank == 1 else 9):
				await _click("pupil%d" % u.id)
				if n == 4 and u.id == 3:
					await _capture("train")
				await _click("lesson%d" % rank)
				await _click("badge_id%d" % (13 if rank == 1 else 30))
				await _click("badge_value2")
				await _click("accept")
	for u in run.units:
		if run.lessons and n >= 16 and u.level < 5:
			await _click("pupil%d" % u.id)
			await _click("practice0")
			await _click("teach")
	await _click("back")


func _record_blur() -> void:
	losses += 1
	if not is_instance_valid(game) or not game.team.battle:
		return
	var b: Run.Battle = game.team.battle
	if b.outcome == b.PLAYING and not b.paused:
		blurred_fight = b.get_instance_id()
		blurred_tick = b.tick
		print("Focus lost on wave ", b.wave, " at tick ", b.tick)


func _resume_focus(b: Run.Battle) -> void:
	check(blurred_fight == b.get_instance_id() and blurred_tick == b.tick and (
		game.modal == ""), "Unexpected pause without matching focus loss")
	if failures:
		return
	blurred_fight = 0
	for i in 5:
		await process_frame
	check(b.paused and b.tick == blurred_tick, "Focus pause freezes combat")
	if failures:
		return
	pauses += 1
	await _click("main")
	check(not b.paused, "Resume by button")
	print("Verified focus pause and resumed wave ", b.wave)


func _ring_at_opening(b: Run.Battle) -> void:
	for i in 120:
		if b.paused:
			await _resume_focus(b)
			if failures:
				return
		if b.tick >= 15:
			break
		await process_frame
	await _click("ring%d" % b.allies[0].group)
	check(b.cores.start >= 0, "Bell activated")


func _fight(n: int) -> void:
	await _click("main")
	var b: Run.Battle = game.run.battle
	if not b:
		check(false, "No battle")
		return
	await _ring_at_opening(b)
	if failures:
		return
	await _click("speed")
	if n == 60:
		await _capture("owl")
	for frame in 6000:
		if b.outcome != b.PLAYING:
			break
		if b.paused:
			await _resume_focus(b)
			if failures:
				return
		await process_frame
	await _frame()
	check(not game.save_error and game.modal == "report" and b.outcome == b.WIN,
		"Complete wave " + str(n))
	if b.outcome == b.WIN:
		wins += 1
		bosses += int(b.boss_wave())
	print("Wave ", n, " / ", b.tick, " ticks / ", b.alive(b.allies), " standing / frame ",
		Engine.get_process_frames(), " / focus losses ", losses)
	if n in [10, 60]:
		await _capture("win" + str(n))
