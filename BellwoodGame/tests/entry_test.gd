extends SceneTree
## Both save formats must agree with the campaign preview and the live spawner.
const Team := preload("res://arena/company.gd")
const Save := preload("res://arena/run_file.gd")
const Long := preload("res://arena/long_file.gd")
var failures := 0


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-"):
		quit(2)
		return
	var prefix := "user://entry-%d-" % Time.get_ticks_usec()
	for mode in 2:
		var file: Save = Long.new(prefix + "long") if mode else Save.new(prefix + "short")
		check(file.preview().is_empty(), "Empty slot")
		for level in 3:
			_slot(file, level)
		var old := file.new_run().snapshot()
		old.erase("difficulty")
		if old.has("camp"):
			old.camp.erase("difficulty")
		check(file._valid_plan(old), "Legacy slot")
		var team := file.new_run(null, 2)
		team.restore(old)
		check(team.difficulty == 1, "Legacy uses standard tuning")
		old.difficulty = 3
		check(not file._valid_plan(old), "Reject invalid setting")
		# Both saves at the end of _slot were made with the same difficulty.
		FileAccess.open(file.path, FileAccess.WRITE).store_8(0)
		check(file.preview().get("difficulty") == 2, "Previous generation")
		FileAccess.open(file.path + ".prev", FileAccess.WRITE).store_8(0)
		check(file.preview().get("blocked", false), "Protect damaged checkpoint")
	for n in range(1, 61):
		check(Team.Battle.percent(2, n) == [105,110,115,120][mini(n, 4) - 1], "Veteran ramp")
	print("Entry / two modes, three difficulties, save previews and replay / failures = ",
		failures)
	quit(1 if failures else 0)


func _slot(file: Save, level: int) -> void:
	var team := file.new_run(null, level)
	check(team.difficulty == level and team.units.size() == 1, "Start with one Ward")
	check(file.save(team, true), "Save plan")
	check(file.preview().get("wave") == 1 and file.preview().get("difficulty") == level,
		"Preview plan")
	var base := file.new_run()
	base.start()
	team.start()
	var factor: float = [0.8, 1.0, 1.05][level]
	var fight := team.battle
	for kind in [0, 20, 76]:
		base.battle._summon(kind, Vector2(550, 200), true)
		fight._summon(kind, Vector2(550, 200), true)
	for i in fight.enemies.size():
		var foe := fight.enemies[i]
		var ref := base.battle.enemies[i]
		check(foe.hp == ceilf(ref.hp * factor) and is_equal_approx(foe.hit, ref.hit * factor),
			"Live HP and damage for initial foes and reinforcements")
	# Save only the natural wave for replay.
	team = file.resume_run()
	team.start()
	team.battle.advance(0.8)
	check(file.save(team, true), "Save combat")
	var restored := file.resume_run()
	check(restored.difficulty == level and restored.battle.paused and
		restored.battle.tick == team.battle.tick, "Paused resume")
	restored.battle.paused = false
	restored.battle.advance(91)
	team.battle.advance(91)
	check(restored.battle.tick == team.battle.tick and
		restored.battle.outcome == team.battle.outcome, "Replay parity")
	if team.has_method("retry"):
		team.battle.outcome = Team.Battle.LOSS
		check(team.retry(true) and team.difficulty == level, "Regroup keeps difficulty")
