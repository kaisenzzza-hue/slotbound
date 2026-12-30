extends SceneTree
## The six environments share one walkable rectangle and no simulation state.
const Land := preload("res://arena/landscape.gd")
const Team := preload("res://arena/company.gd")
const Route := preload("res://arena/long_route.gd")
const Art := preload("res://tools/paint_regions.gd")
const SITES := ["watch", "grotto", "dunes", "fen", "kiln", "veil"]
var failures := 0


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-"):
		quit(2)
		return
	var skies := []
	var floors := []
	var painter := Art.new()
	for id in 6:
		var tex := Land.scene(id)
		check(tex.resource_path == "res://art/regions/" + SITES[id] + ".png", "Region order")
		var pic := tex.get_image()
		pic.convert(Image.FORMAT_RGB8)
		check(pic.get_size() == Vector2i(190, 130), "2x pixel grid")
		check(pic.get_data() == painter.paint(id).get_data(), "Source matches " + SITES[id])
		var sky := pic.get_region(Land.PANORAMA).get_data()
		var floor_pixels := pic.get_region(Rect2i(6, 60, 177, 58)).get_data()
		check(sky not in skies and floor_pixels not in floors, "Distinct sky and floor")
		skies.append(sky)
		floors.append(floor_pixels)
		check(Land.scene(id) == tex, "Texture reused")
		_classic(id)
	check(Land.scene(-1) == Land.scene(0) and Land.scene(6) == Land.scene(0), "Safe fallback")
	for n in range(1, 61):
		check(Land.scene(Route.region(n)) == Land.scene(floori((n - 1) / 10.0)), "Route")
	check(Land.FIELD == Rect2i(218, 32, 380, 260), "Field frame")
	check(Rect2(Land.FIELD).encloses(Team.Rules.DEPLOY), "Entire deployment area")
	check(Land.time(2.0, null, false) == 60 and Land.time(2.0, null, true) == 0, "Idle time")
	print("Landscapes / six paintings, Classic and 60 route waves / failures = ", failures)
	quit(1 if failures else 0)


func _classic(id: int) -> void:
	var plan := Team.new(103)
	var before := plan.snapshot()
	if id > 0:
		check(plan.choose_region(id), "Commit " + str(id))
		plan.undo()
		check(plan.snapshot() == before, "Undo restores the original plan")
		plan.choose_region(id)
	check(plan.start(), "Begin")
	var fight := plan.battle
	fight.advance(0.5)
	fight.paused = true
	var tick := fight.tick
	fight.advance(1.0)
	check(Land.time(9.0, fight, false) == tick and Land.time(9.0, fight, true) == 0, "Pause")
	check(not plan.choose_region((id + 1) % 6) and plan.region == id, "Combat lock")
