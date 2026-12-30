extends SceneTree
## Check fresh starts and returning players through the real main scene.
const Team := preload("res://arena/company.gd")
const Checkpoint := preload("res://arena/run_file.gd")
const Fixture := preload("res://tests/formation_fixture.gd")
const B := Team.Battle
var failures := 0
var focus_losses := 0


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-"):
		push_error("Run only in an isolated Bellwood-QA- profile")
		quit(2)
		return
	_run.call_deferred()


func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1


func _fresh(team: Team, action: String) -> void:
	check(team.wave == 1 and team.battle == null and not team.can_undo(), action + " resets")
	check(team.units.size() == 1 and team.reserve.is_empty(), action + " exactly one unit")
	var u := team.get_unit(1)
	check(u.role == Team.Rules.Role.WARD and u.rank == 1 and u.grade == 0, action + " Ward")
	check(team.room(u.pos, 1) and team.capacity() == 5, action + " legal start")
	check(u.gear.is_empty() and u.seals.is_empty(), action + " clean stats")


func _focus_lost() -> void:
	focus_losses += 1
	print("Window lost focus at frame ", Engine.get_frames_drawn())


func _run() -> void:
	var file := Checkpoint.new("user://solo-%d.bin" % Time.get_ticks_usec())
	Engine.set_meta("test_checkpoint", file.path)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	root.focus_exited.connect(_focus_lost)
	await process_frame
	_fresh(game.team, "First launch")
	var team: Team = game.team
	var origin: Vector2 = team.get_unit(1).pos
	team.retire(1)
	check(team.units.size() == 1, "Keep last defender")
	check(team.move(1, Vector2(330, 208)), "Drag to open grass")
	team.undo()
	check(team.get_unit(1).pos == origin, "Undo move")
	game._main_action()
	await process_frame
	var fight := team.battle
	check(fight != null and fight.allies.size() == 1, "One fighter")
	var resumes := 0
	for frame in 6000:
		if fight.outcome != B.PLAYING:
			break
		if fight.paused:
			if focus_losses <= resumes:
				check(false, "Unexpected pause")
				break
			var frozen := fight.tick
			for i in 8:
				await process_frame
			check(fight.tick == frozen and fight.paused, "Focus loss freezes combat")
			game._main_action()
			resumes = focus_losses
			print("Test resumed via controller after focus loss at tick ", frozen)
		await process_frame
	print("Opening wave / ", fight.defeated, " defeated / Ward HP ", fight.allies[0].hp,
		" / tick ", fight.tick, " / paused ", fight.paused)
	check(fight.outcome == B.WIN and fight.defeated == 6 and game.modal == "report",
		"Unaided victory")
	if fight.outcome == B.WIN:
		game._accept()
		check(team.wave == 2 and team.units.size() == 1, "Advance without adding a unit")
		game._save(true)
		var resumed := file.resume_run()
		check(resumed.wave == 2 and resumed.units == team.units, "Resume solo campaign")
	game._show("home")
	game._activate("reset")
	game._accept()
	_fresh(game.team, "Home reset")
	for won in [false, true]:
		game.team.wave = 12 if won else 4
		game._main_action()
		game.team.battle.outcome = B.WIN if won else B.LOSS
		game._show("report")
		game._accept()
		_fresh(game.team, "Final victory reset" if won else "Defeat reset")
	check(not game.save_error, "Scene saved")
	game.queue_free()
	await process_frame
	# This test frees the entire scene before quitting. Give the audio thread
	# time to release its playbacks after the scene's shutdown hook is gone.
	# Fixed-FPS tests can advance a scene timer faster than the audio driver.
	var deadline := Time.get_ticks_msec() + 550
	while Time.get_ticks_msec() < deadline:
		OS.delay_msec(5)
		await process_frame
	var old := Fixture.ward_and_bow(818)
	old.wave = 3
	check(file.save(old, true), "Write two-unit checkpoint")
	var loaded := file.resume_run()
	check(loaded.wave == 3 and loaded.units == old.units, "Restore existing team unchanged")
	print("Solo starts, restarts, legacy team and wave 1 / failures = ", failures)
	quit(1 if failures else 0)
