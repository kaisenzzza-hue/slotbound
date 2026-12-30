extends SceneTree
## Exercise the real 30 Hz clock without rendering, changing balance or loading a player run.
const Team := preload("res://arena/company.gd")
const Long := preload("res://arena/long_watch.gd")
const Save := preload("res://arena/run_file.gd")
const Camp := preload("res://arena/long_file.gd")
const M := preload("res://arena/motion.gd")
const B := Team.Battle
const F := B.Fighter
var failures := 0


func check(pass_case: bool, note: String) -> void:
	if not pass_case:
		failures += 1
		push_error(note)


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-"):
		quit(2)
		return
	_poses()
	_hits()
	_clock(Team.new(123), Save)
	_clock(Long.new(123), Camp)
	_boss()
	print("Motion / 215 allies, 77 foes, feedback, boss, two replays / failures = ", failures)
	quit(1 if failures else 0)


func _poses() -> void:
	for family in 43:
		var team := Team.new(32)
		team._deploy(family, Vector2(392, 189))
		for form in 5:
			var unit: Dictionary = team.units.back()
			unit.form = form
			unit.rank = [1, 2, 3, 2, 3][form]
			var f := F.new(2, unit.role, unit.pos, unit)
			check(M.cell(f) == Rect2(family * 32, form * 32, 32, 32), "Ally atlas")
			_actor(f)
	for kind in 77:
		var f := F.new(-1, kind, Vector2(494, 211))
		check(M.cell(f) == B.Map.cell(kind), "Enemy atlas")
		_actor(f)


func _actor(f: F) -> void:
	f.age = 2
	var origin := f.pos
	var poses := {}
	for i in 60:
		poses[M.pose(f, i)] = true
		check(M.pose(f, i, true) == M.REST, "Reduced motion")
	check(poses.has(M.REST) and poses.has(M.BREATHE), "Idle cycle")
	f.walked_at = 60
	f.stride = 0
	check(M.pose(f, 60) == M.LEFT, "First foot")
	f.stride = 8
	check(M.pose(f, 60) == M.RIGHT, "Other foot")
	f.swing_at = 60
	check(M.pose(f, 60) == M.STRIKE and M.pose(f, 65) == M.RECOVER, "Attack keys")
	f.hurt_at = 68
	check(M.pose(f, 68) == M.HURT, "Hit")
	f.stun = 1
	check(M.pose(f, 68) == M.STUN, "Disable")
	check(f.pos == origin and f.hp == f.max_hp, "Pose is purely visual")


func _hits() -> void:
	var team := Team.new(3)
	team.start()
	var b := team.battle
	var a := b.allies[0]
	var e := b.enemies[0]
	var v := b.motion
	b.bonus.guard = 1
	b._damage(e, a, 20)
	check(v.events.back().type == M.BLOCK and a.hp == a.max_hp, "Block")
	b._damage(e, a, 20)
	b.restore(a, a, 3)
	check(v.events.back().type == M.HEAL and v.events.back().amount == -3, "Actual heal")
	b._damage(a, e, 1, true)
	check(v.events.back().type == M.BURN, "Burn tick")
	b._damage(a, e, 1, false, false, true, 0, false, true)
	check(v.events.back().type == M.CAST, "Timed skill")
	b._damage(a, e, 999)
	b.advance(B.STEP)
	check(v.fallen.size() == 1 and not e in b.enemies, "Death retains the image only")
	var target := b.enemies[0]
	for i in 100:
		v.trace(b.tick, a, target, 1.0, M.HIT)
	check(v.events.size() == M.LIMIT, "Bounded burst")
	v.expire(b.tick + 21)
	check(v.events.is_empty() and v.fallen.is_empty(), "No stale traces")
	check(not team.ring(-1) and team.ring(a.group) and not team.ring(a.group), "Bell once")


func _sample(b) -> Array:
	var state := [b.tick, b.motion.events.duplicate(true), b.motion.fallen.duplicate(true)]
	for x in b.allies + b.enemies:
		state.append([x.id, x.hp, x.pos, x.stride, M.pose(x, b.tick), x.shots, x.casts])
	return state


func _clock(t: Team, slot_script: GDScript) -> void:
	var plan := t.snapshot()
	check(t.start(), "Opening")
	var b := t.battle
	b.advance(0.5)
	t.ring(b.allies[0].group)
	b.speed = 2
	for i in 90:
		b.advance(B.STEP)
		if not b.motion.events.is_empty():
			break
	check(b.tick > 15 and b.tick % 2 == 1 and b.motion.events.size() > 0, "Double speed")
	var sample := _sample(b)
	b.paused = true
	b.advance(6.5)
	check(_sample(b) == sample and plan == t.snapshot(), "Frozen state")
	var slot = slot_script.new("user://motion-%d.bin" % Time.get_ticks_usec())
	check(slot.save(t, true), "Save")
	var resumed = slot.resume_run()
	check(resumed.battle.paused and _sample(resumed.battle) == sample, "Exact visual replay")
	for battle in [b, resumed.battle]:
		battle.paused = false
		battle.advance(91)
	check(_sample(b) == _sample(resumed.battle) and b.outcome == B.WIN, "Replay result")


func _boss() -> void:
	var t := Team.new(1)
	t.wave = 4
	t.start()
	var b := t.battle
	var boss := b.enemies[0]
	check(boss.boss, "Boss spawned")
	boss.warning_at = 3
	boss.danger = b.allies[0].pos
	b.advance(2 * B.STEP)
	check(b.motion.blasts.is_empty(), "Warning only")
	b.advance(B.STEP)
	check(b.motion.blasts.size() == 1 and b.motion.blasts[0].pos == boss.danger,
		"Impact on resolution tick")
	b.motion.expire(b.tick + 15)
	check(b.motion.blasts.is_empty(), "Blast expires")
