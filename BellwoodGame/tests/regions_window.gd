extends "res://tests/long_window.gd"
## Use actual screen controls and check displayed pixels on both campaigns.
const Land := preload("res://arena/landscape.gd")


func _key(code: Key) -> void:
	for down in [true, false]:
		var key := InputEventKey.new()
		key.keycode = code
		key.pressed = down
		root.push_input(key, true)
	await _frame()


func _edge() -> PackedByteArray:
	return root.get_texture().get_image().get_region(Rect2i(234, 278, 344, 14)).get_data()


func _run() -> void:
	root.title = "Bellwood QA / region and map checks"
	Engine.set_meta("test_checkpoint", "user://land-%d.bin" % Time.get_ticks_usec())
	change_scene_to_file("res://main.tscn")
	await _scene("res://main.tscn")
	var sheet := Atlas.new()
	sheet.size = Vector2(640, 360)
	sheet.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(sheet)
	await _capture("region_atlas")
	sheet.queue_free()
	await _frame()
	if not game.reduced:
		await _key(KEY_V)
	var before: Dictionary = game.team.snapshot()
	var seen := []
	for region in 6:
		await _key(KEY_F)
		await _click("region%d" % region)
		check(game.scout_region == region and game.team.snapshot() == before, "Read-only tab")
		if region == 3:
			await _capture("region_scout")
		await _click("accept" if region else "back")
		check(game.team.region == region and game.modal == "", "Selected region")
		var pixels := _edge()
		check(pixels not in seen, "Unique painted field")
		seen.append(pixels)
		await _capture("region_%d" % region)
		if region and region != 5:
			await _click("undo")
			check(_edge() == seen[0] and game.team.snapshot() == before, "Restored forest")
		if failures:
			quit(1)
			return
	await _key(KEY_V)
	var top := Rect2i(221, 117, 370, 20)
	var frame := root.get_texture().get_image().get_region(top).get_data()
	var changed := false
	for i in 60:
		await _frame()
		if i % 5 == 0 and frame != root.get_texture().get_image().get_region(top).get_data():
			changed = true
	check(changed and not game.reduced, "Snow moves")
	await _key(KEY_V)
	frame = root.get_texture().get_image().get_region(top).get_data()
	for i in 30:
		await _frame()
	check(frame == root.get_texture().get_image().get_region(top).get_data(), "Quiet snow")
	await _click("main")
	await _click("main")
	check(game.team.battle.paused, "Paused")
	await _click("back")
	await _click("intel")
	await _click("region0")
	check(not game.targets.has("accept") and game.team.region == 5, "Fight locked")
	await _key(KEY_ESCAPE)
	await _open()
	await _map_inputs()
	await _click("home")
	await _click("leave")
	await _scene("res://main.tscn")
	check(game.team.region == 5 and game.team.battle.paused and _edge() == seen[5],
		"Restore Veil with its paused combat")
	print("Region window / 6 fields, motion, undo, lock, map and reload / failures = ", failures)
	quit(1 if failures else 0)


func _map_inputs() -> void:
	var plan: Dictionary = game.team.snapshot()
	await _key(KEY_M)
	await _capture("region_map")
	for i in 6:
		await _click("scout_row%d" % i)
		check(game.modal == "intel" and game.scout_region == i, "Map to bestiary")
		check(not game.targets.has("accept"), "Route is fixed")
		if i % 2:
			await _key(KEY_ESCAPE)
		else:
			await _click("back")
		check(game.modal == "route" and game.team.snapshot() == plan, "Return to map")
	await _key(KEY_ENTER)
	check(game.modal == "intel" and game.scout_region == 5, "Keyboard restores row focus")
	await _key(KEY_ESCAPE)
	await _key(KEY_ESCAPE)
	await _key(KEY_F)
	await _click("back")
	check(game.modal == "", "Direct scout returns to field")


class Atlas extends "res://ui/pixel_canvas.gd":
	const Map := preload("res://arena/encounters.gd")
	const Route := preload("res://arena/long_route.gd")

	func _draw() -> void:
		box(0, 0, 640, 360, INK)
		for i in 6:
			var x := 17 + (i % 3) * 208
			var y := 10 + (i / 3) * 174
			var tone := Color(Route.COLOR[i])
			cut(x - 3, y - 3, 196, 136, tone, 2)
			draw_texture(Land.scene(i), Vector2(x, y))
			label(Map.NAMES[i], x, y + 141, LIGHT)
			label("%02d - %02d" % [1 + 10 * i, 10 + 10 * i], x + 149, y + 141, tone)
