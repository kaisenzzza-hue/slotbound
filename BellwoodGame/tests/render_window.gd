extends SceneTree
## Wall time inside the real draw callback, excluding GPU and presentation.
## Fixed inputs, warm-up draws and native captures make comparisons repeatable.
const Sweep := preload("res://tests/balance_sweep.gd")
const SAMPLES := 60
var failures := 0


class Meter extends "res://arena/controller.gd":
	var timings: Array[int] = []

	func _draw() -> void:
		var start := Time.get_ticks_usec()
		super()
		timings.append(Time.get_ticks_usec() - start)

	func _save(_force := false) -> void:
		pass


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-") or DisplayServer.get_name() == "headless":
		quit(2)
		return
	_run.call_deferred()


func _measure(scene: Meter, tag: String) -> void:
	for i in 6:
		scene.queue_redraw()
		await RenderingServer.frame_post_draw
	scene.timings.clear()
	for i in SAMPLES:
		scene.queue_redraw()
		await RenderingServer.frame_post_draw
	var sample := scene.timings.duplicate()
	var pic := root.get_texture().get_image()
	if sample.size() < SAMPLES or pic.get_size() != Vector2i(640, 360) or (
			pic.save_png("user://render_" + tag + ".png") != OK):
		failures += 1
		push_error(tag)
		return
	sample.sort()
	print("Render ", tag, " samples ", sample.size(), " median_us ", sample[sample.size() / 2],
		" p95_us ", sample[ceili(0.95 * sample.size()) - 1])


func _run() -> void:
	var scene := Meter.new()
	scene.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	root.add_child(scene)
	scene.set_process(false)
	scene.set_physics_process(false)
	scene.set_process_input(false)
	scene.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scene.reduced = true
	scene.pointer = Vector2(-1, -1)
	scene.team = Sweep.company("branch_a", 12)
	scene.team.sockets.assign([0, 34])
	scene.team.hearts = 2
	await _measure(scene, "field")
	scene._show("shop")
	await _measure(scene, "shop")
	scene._show("")
	scene.team.start()
	scene.team.battle.advance(1.0)
	scene.team.battle.paused = true
	await _measure(scene, "boss")
	scene._show("pause")
	await _measure(scene, "pause")
	print("Render comparison / failures = ", failures)
	quit(1 if failures else 0)
