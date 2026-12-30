extends SceneTree
## Planning state, cross-system interactions and deterministic save replay.
const Team := preload("res://arena/company.gd")
const B := Team.Battle
const Save := preload("res://arena/run_file.gd")
const F := B.Fighter
var failures := 0
var forms := 0


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-"):
		push_error("Run with the isolated QA profile")
		quit(2)
		return
	_all_forms()
	_promote()
	_merge_rewards()
	_stack()
	_safety()
	_carry()
	_restore()
	print("Traits / ", forms, " forms / planning, damage, saves and caps / failures = ", failures)
	quit(1 if failures else 0)


func check(ok: bool, why: String) -> void:
	if not ok:
		failures += 1
		push_error(why)


func near(n: float, expected: float, why: String) -> void:
	check(absf(n - expected) < 0.001, "%s expected %.4f got %.4f" % [why, expected, n])


func _all_forms() -> void:
	for family in 43:
		for form in 5:
			var team := Team.new(5)
			team._deploy(family, Vector2(398, 206))
			var u := team.get_unit(2)
			u.rank = [1, 2, 3, 2, 3][form]
			u.form = form
			check(team.learn(2, 0, 1, 2), "Edgewise")
			if u.rank > 1:
				check(team.learn(2, 1, 21, 4), "Clockvine")
			if u.rank > 2:
				check(team.learn(2, 2, 24, 0), "Twin Needles")
			var actor := F.new(2, u.role, u.pos, u)
			var hit := actor.hit
			var delay := actor.interval
			var cooldown := actor.cooldown_ticks
			B.TraitEffects.preview(team, actor)
			near(actor.hit, hit * 1.07 * (0.8 if u.rank == 3 else 1.0), "forecast")
			near(actor.interval, delay / (1.35 if u.rank == 3 else 1.0), "interval")
			check(team.start(), "start")
			var live := team.battle.allies[1]
			var ticks := roundi(cooldown * 0.82) if u.rank > 1 else cooldown
			check(live.cooldown_ticks == ticks and actor.cooldown_ticks == ticks, "cooldown")
			check(live.badges.stats.size() == u.rank, "all slots active")
			live.shots = 1
			var scale := live.badges.multiplier(team.battle, live, team.battle.enemies[0])
			near(live.hit * scale, actor.hit, "forecast and live")
			live.shots = 0
			team.battle.advance(91)
			check(team.battle.outcome == B.WIN and live.shots > 0, "full fight %d" % live.skill_id)
			forms += 1
	check(forms == 215, "forms")


func _promote() -> void:
	var team := Team.new(11)
	for i in 3:
		team._deploy(2, Vector2(305 + i * 50, 210))
	check(not team.learn(1, 1, 19, 0), "rank lock")
	check(not team.learn(1, 0, 21, 0), "stage")
	check(not team.learn(1, 0, 1, 5), "value")
	check(team.learn(1, 0, 10, 0), "Notch")
	team.get_unit(1).notches = 11
	check(team.learn(2, 0, 7, 3), "food")
	var prior := team.snapshot()
	check(not team.combine(2, 1, 1, -1, 10, 0), "duplicate")
	check(not team.combine(2, 1, 1, -1, 13, 8), "bad value")
	check(team.snapshot() == prior, "failed promotion transactional")
	check(team.combine(2, 1, 1, -1, 13, 3), "promote with Gale")
	var u := team.get_unit(1)
	check(u.traits == {0:[10,0],1:[13,3]} and u.notches == 11 and u.ration == 4,
		"retain and consume exactly once")
	check(team.combine(4, 3, 3, -1, 28, 0), "other branch")
	check(not team.combine(3, 1, 2, -1, 13, 1), "same ID different value")
	check(team.combine(3, 1, 2, -1, 30, 4), "mastery")
	check(u.traits == {0:[10,0],1:[13,3],2:[30,4]} and u.ration == 4, "3 slots")
	for i in 3:
		team.undo()
	check(team.snapshot() == prior, "full promotion undo")
	team.retire(2)
	check(not team.get_unit(1).has("ration") and team.trait_bank.is_empty(), "no retire bonus")


func _merge_rewards() -> void:
	var team := Team.new(9)
	team.wave = 3
	for i in 4:
		team._deploy(i, Vector2(248 + i * 52, 225))
		check(team.learn(i + 2, 0, 8 if i < 2 else 9, [1,4,2,3][i]), "merge trait")
		check(team.combine(i + 2, 1, -1), "absorb")
	check(team.trait_bank == {"cache":2,"claimed":true,"seed":100}, "first cache, capped seed")
	team.undo()
	check(team.trait_bank.seed == 60, "undo restores fractional seed")
	var before := team.marks
	team.start()
	check(not team.learn(1, 0, 1, 0), "combat lock")
	check(not team.advance() and team.marks == before, "no early reward")
	team.battle.outcome = B.WIN
	team.advance()
	check(team.marks == before + 4 and team.trait_bank.seed == 60, "paid once")
	team._deploy(0, Vector2(253, 165))
	team.learn(6, 0, 8, 4)
	check(team.combine(6, 1, -1), "second cache merge")
	check(not team.trait_bank.has("cache"), "no second cache payment")
	check(team.combine(5, 1, -1), "remaining purse")
	team.start()
	team.battle.outcome = B.WIN
	team.advance()
	check(team.marks == before + 10 and team.trait_bank.is_empty(), "chapter boundary")


func _stack() -> void:
	var team := Team.new(88)
	team.wave = 4
	var u := team.units[0]
	u.rank = 3
	u.role = 0
	u.form = 2
	u.pos = Vector2(320, 200)
	team.learn(1, 0, 1, 2)
	team.learn(1, 1, 13, 2)
	team.learn(1, 2, 30, 2)
	team.start()
	var b := team.battle
	b.enemies.clear()
	b._summon(0, Vector2(352, 200))
	b._summon(0, Vector2(365, 200))
	var a := b.allies[0]
	var t := b.enemies[0]
	t.hp = 100
	b._act(a)
	near(100 - t.hp, 34.8, "Preview Briarshot example")
	near(b.enemies[1].hp, 24 - 24 * 0.60, "no trailing bonus")
	b._damage(a, t, 200, false, false, true)
	near(a.interval / (1.0 + b._haste(a)), 0.8 / 1.22, "Gale")
	team.battle = null
	u.traits = {0:[23,0],1:[20,1],2:[24,0]}
	team.start()
	b = team.battle
	b.enemies.clear()
	a = b.allies[0]
	for x in [350, 290, 310]:
		b._summon(0, Vector2(x, 200))
	b.enemies[0].hp = 1
	b.enemies[2].hp = 7
	check(b._target(a) == b.enemies[2], "guard precedes lowest HP")
	b.enemies[1].hp = 7
	check(b._target(a) == b.enemies[1], "HP tie west")
	b.enemies[1].hp = 99
	b.enemies[2].hp = 99
	b._act(a)
	near(99 - b.enemies[1].hp, 24 * 1.19 * 0.80, "Twin penalty after bonus")


func _safety() -> void:
	var team := Team.new(5)
	team._deploy(0, Vector2(405, 210))
	team.learn(1, 0, 2, 0)
	team.learn(2, 0, 6, 0)
	team.start()
	var b := team.battle
	var a := b.allies[1]
	var enemy := b.enemies[0]
	b._damage(enemy, a, 999)
	check(a.hp == a.max_hp and b.traits.rescue == null, "shield before rescue")
	b._damage(enemy, a, 999)
	check(a.hp == 1 and b.traits.rescue == a, "rescue")
	b._damage(b.allies[0], enemy, 999)
	b.outcome = B.WIN
	team.advance()
	check(team.trait_bank.saved, "once per run")
	team.start()
	b = team.battle
	b.tick = 100
	b._damage(b.enemies[0], b.allies[1], 999)
	check(b.allies[1].hp == 0, "rescue already spent")
	team = Team.new(6)
	team.wave = 4
	team.learn(1, 0, 6, 0)
	team.start()
	b = team.battle
	b._damage(b.enemies[0], b.allies[0], 999)
	check(b.allies[0].hp == 0 and b.traits.bank.is_empty(), "boss bypass")


func _carry() -> void:
	var team := Team.new(11)
	team.wave = 3
	var u := team.units[0]
	u.rank = 3
	u.form = 2
	team.learn(1, 0, 10, 0)
	team.learn(1, 1, 12, 4)
	team.learn(1, 2, 16, 4)
	team.start()
	var b := team.battle
	for i in 8:
		b._summon(0, Vector2(510, 156))
		b._damage(b.allies[0], b.enemies.back(), 99, false, false, true)
	b.outcome = B.WIN
	team.advance()
	check(u.notches == 8 and u.copper == 3 and u.copper_paid == 1, "counters carry")
	team.start()
	b = team.battle
	check(b.allies[0].badges.direct == 0, "wave count reset")
	b.outcome = B.WIN
	team.advance()
	check(u.notches == 8 and u.copper == 0 and u.copper_paid == 0, "chapter reset")
	team = Team.new(2)
	team.learn(1, 0, 22, 0)
	team.units[0].chimes = 3
	for i in 2:
		team.start()
		b = team.battle
		team.ring(b.allies[0].group)
		b.tick = b.cores.end
		b.traits.finish_tick(b)
		b.outcome = B.WIN
		team.advance()
		check(team.units[0].chimes == 4, "ring cap")


func _restore() -> void:
	var team := Team.new(93)
	var file := Save.new("user://traits-flow-%d.bin" % Time.get_ticks_usec())
	var old := team.snapshot()
	old.erase("trait_bank")
	check(file._valid_plan(old), "old plan accepted")
	team.restore(old)
	check(team.trait_bank.is_empty() and not team.units[0].has("traits"), "optional empty slot")
	for bad in [{1:[31,0]}, {0:[1,5]}, {0:[32,0]}, {0:[1]}, {"1":[1,1]}, {0:[6,"x"]}]:
		var plan := team.snapshot()
		plan.units[0].traits = bad
		check(not file._valid_plan(plan), "reject malformed badge")
	var invalid := team.snapshot()
	invalid.trait_bank = {"seed":101}
	check(not file._valid_plan(invalid), "invalid bank")
	team._deploy(0, Vector2(338, 212))
	team.learn(2, 0, 9, 2)
	team.learn(1, 0, 22, 0)
	team.combine(2, 1, -1)
	check(file.save(team, true), "plan checkpoint")
	var restored := file.resume_run()
	check(restored.snapshot() == team.snapshot(), "plan restored")
	restored.undo()
	check(restored.units.size() == 2 and restored.trait_bank.is_empty(), "undo after reload")
	team.start()
	team.ring(team.battle.allies[0].group)
	team.battle.advance(2)
	check(file.save(team, true), "save fight")
	restored = file.resume_run()
	check(restored.battle.paused and restored.battle.tick == 60, "restore frozen fight")
	restored.battle.paused = false
	for run in [team, restored]:
		run.battle.advance(91)
		check(run.battle.outcome == B.WIN, "replayed victory")
		run.advance()
	check(team.snapshot() == restored.snapshot(), "same persistent results after replay")
