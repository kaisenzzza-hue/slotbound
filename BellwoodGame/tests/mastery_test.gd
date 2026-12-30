extends SceneTree
## Verify promoted profiles using the regular deployment, hit and wave paths.

const Formation := preload("res://game/formation.gd")
const Wave := preload("res://game/wave.gd")
const Combat := preload("res://game/combat.gd")
const Marcher := preload("res://game/marcher.gd")
const Book := preload("res://game/wave_book.gd")
const FORM := Formation.Roster.Form
const ROLE := Combat.Role

var _failures := 0


func _initialize() -> void:
	_profiles()
	_archers()
	_runners()
	_armor()
	_fire()
	_water()
	_bells()
	if _failures == 0:
		print("Mastery skill checks passed.")
	quit(0 if _failures == 0 else 1)


func _check(condition: bool, reason: String) -> void:
	if not condition:
		_failures += 1
		push_error(reason)


func _deploy(board: Formation, role: int, form: int, slot: int) -> void:
	board.recruit(role, slot)
	if form == FORM.BASE:
		return
	var branch := FORM.A2 if form in [FORM.A2, FORM.A3] else FORM.B2
	board.merge(-1, slot, branch, role)
	if form != branch:
		board.recruit(role, 11)
		board.merge(-1, 11, branch, role)
		board.merge(11, slot, form)


func _duel(role: int, form: int, targets: Array) -> Wave:
	# The east post cannot reach the entrance on tick zero, even as Farshot.
	var board := Formation.new()
	board.supplies = 8
	_deploy(board, role, form, 2)
	board.confirm()
	board.start_wave()
	var wave := board.wave
	wave.enemies.assign(targets)
	wave.advance(Wave.STEP)
	return wave


func _stationary(serial: int, kind: int, tile: float) -> Marcher:
	var enemy := Marcher.new(serial, kind, 0, tile)
	enemy.wait = 10.0
	return enemy


func _profiles() -> void:
	for role in Formation.Roster.MAIN_CLASSES:
		for form in 5:
			var target := _stationary(101, Book.IRON, 9.0)
			var wave := _duel(role, form, [target])
			var unit := wave.combat.defenders[0]
			var info := Formation.profile(role, form)
			_check(unit.form == form and unit.hit == info.hit, "Use listed hit exactly once")
			_check(unit.interval == info.interval and unit.reach == info.reach, "Timing and range")
			_check(unit.shots == 1, "First eligible attack")


func _archers() -> void:
	for form in [FORM.A2, FORM.A3]:
		var lead := _stationary(111, Book.POD, 10.0)
		var first := _stationary(112, Book.PIP, 9.0)
		var second := _stationary(113, Book.PIP, 8.0)
		var extra := _stationary(114, Book.PIP, 7.0)
		var other := Marcher.new(115, Book.PIP, 1, 9.5)
		_duel(ROLE.BOW, form, [extra, second, lead, first, other])
		var portion := 7.0 if form == FORM.A2 else 14.4
		_check(is_equal_approx(first.hp, 24 - portion), "Pierce nearest trailing enemy")
		_check(is_equal_approx(second.hp, 24 if form == FORM.A2 else 9.6), "Pierce count")
		_check(extra.hp == 24 and other.hp == 24, "No chaining or crossing roads")
	var boss := _stationary(116, Book.BARON, 4.0)
	_duel(ROLE.BOW, FORM.B3, [boss])
	_check(boss.hp == 179, "Farshot six-tile reach and bonus before armor")


func _runners() -> void:
	for form in [FORM.A2, FORM.A3, FORM.B2, FORM.B3]:
		var runner := Marcher.new(121, Book.FIN, 0, 6.0)
		runner.armor = 90
		var lead := _stationary(122, Book.IRON, 11.0)
		var wave := _duel(ROLE.PIKE, form, [lead, runner])
		_check(lead.hp == 72, "Keep fastest priority")
		match form:
			FORM.A2:
				_check(runner.slow.power == 25 and runner.slow.remaining == 60, "Intercept")
			FORM.A3:
				wave.advance(1.8)
				_check(runner.root_ticks == 60 and runner.slow.power == 0, "Third hit roots")
				var position := runner.tile
				wave.advance(1.0)
				_check(runner.tile == position and runner.root_ticks == 0, "One second root")
			FORM.B2:
				_check(is_equal_approx(runner.hp, 16.125), "Pursuit bonus")
			FORM.B3:
				_check(is_equal_approx(runner.hp, 14.25), "Sprint bonus")


func _armor() -> void:
	for form in [FORM.A2, FORM.A3, FORM.B2, FORM.B3]:
		var lead := _stationary(131, Book.IRON, 9.0)
		var near := _stationary(132, Book.IRON, 8.0)
		_duel(ROLE.WARD, form, [lead, near])
		match form:
			FORM.A2:
				_check(lead.effective_armor() == 15 and near.hp == 72, "Fracture")
			FORM.A3:
				_check(lead.effective_armor() == 0 and lead.dent.remaining == 240, "Shatter")
			FORM.B2:
				_check(is_equal_approx(near.hp, 66.48) and lead.dent.power == 0, "Tremor")
			FORM.B3:
				_check(is_equal_approx(near.hp, 62.64), "Apply Quake before its break")
				_check(lead.effective_armor() == 30 and near.effective_armor() == 30, "Quake")


func _fire() -> void:
	for form in [FORM.A2, FORM.A3]:
		var lead := _stationary(141, Book.IRON, 9.0)
		var near := _stationary(142, Book.PIP, 7.5)
		var far := _stationary(143, Book.PIP, 7.0)
		_duel(ROLE.SPARK, form, [lead, near, far])
		_check(near.hp == (15.25 if form == FORM.A2 else 9.0), "Burst radius")
		_check(far.hp == (24 if form == FORM.A2 else 9), "Bloom radius")
	for form in [FORM.B2, FORM.B3]:
		var lead := _stationary(151, Book.IRON, 9.0)
		var near := _stationary(152, Book.PIP, 8.0)
		var wave := _duel(ROLE.SPARK, form, [lead, near])
		_check(near.hp == 24, "Burn replaces instant splash")
		var after_hit := lead.hp
		wave.combat.defenders[0].next_tick = 500
		wave.advance(59.0 / Wave.HZ)
		_check(lead.hp == after_hit, "Wait one second")
		wave.toggle_pause()
		wave.advance(10.0)
		wave.toggle_pause()
		wave.advance(Wave.STEP)
		_check(is_equal_approx(lead.hp, after_hit - 2.0), "Burn ignores armor")
		wave.advance(2.0)
		_check(is_equal_approx(lead.hp, after_hit - 6.0) and lead.burn_source < 0, "Three ticks")
		_check(near.hp == (24 if form == FORM.B2 else 18), "Wildfire burns neighbors")
	var pod := _stationary(153, Book.POD, 8.0)
	pod.hp = 18.0
	var split := _duel(ROLE.SPARK, FORM.B2, [pod])
	split.advance(1.0)
	_check(split.extras == 2 and split.combat.strongest().kills == 1, "Burn kill and split")


func _water() -> void:
	for form in [FORM.A2, FORM.A3, FORM.B2, FORM.B3]:
		var lead := _stationary(161, Book.IRON, 9.0)
		var near := _stationary(162, Book.PIP, 8.0)
		var far := _stationary(163, Book.PIP, 7.0)
		_duel(ROLE.TIDE, form, [lead, near, far])
		_check(lead.slow.power == [30, 40, 50, 30, 30][form], "Slow strength")
		_check(lead.slow.remaining == (180 if form == FORM.A3 else 120), "Duration")
		_check(near.hp == 24 and near.slow.power == (30 if form >= FORM.B2 else 0), "Ripple")
		_check(far.hp == 24 and far.slow.power == (30 if form == FORM.B3 else 0), "Flood")
	var enemy := Marcher.new(164, Book.BARON, 0)
	enemy.slow.apply(50, 1)
	enemy.slow.apply(30, 3)
	_check(is_equal_approx(enemy.effective_speed(), 0.65 * 0.75), "Strongest and boss resistance")
	enemy.advance_tick(Wave.STEP)
	_check(enemy.slow.power == 30 and enemy.slow.remaining == 2, "Remaining weaker slow")


func _bells() -> void:
	var board := Formation.new()
	board.supplies = 16
	_deploy(board, ROLE.BOW, FORM.BASE, 0)
	_deploy(board, ROLE.BELL, FORM.A2, 3)
	_deploy(board, ROLE.BELL, FORM.A3, 6)
	var fight := Combat.new(board.deployment().active)
	_check(is_equal_approx(fight.defenders[0].interval, 0.8 / 1.25), "Strongest aura")
	_check(is_equal_approx(fight.defenders[2].interval, 0.7 / 1.15), "No self aura")
	for form in [FORM.B2, FORM.B3]:
		var team := Formation.new()
		team.supplies = 10
		_deploy(team, ROLE.BELL, form, 0)
		_deploy(team, ROLE.BOW, FORM.BASE, 1)
		var wave := Wave.new(team.deployment())
		var target := _stationary(171, Book.IRON, 5.0)
		wave.enemies.assign([target])
		wave.combat.defenders[0].next_tick = 1
		wave.advance(Wave.STEP)
		var bonus := 0.1 if form == FORM.B2 else 0.2
		var bell_hit: float = Formation.profile(ROLE.BELL, form).hit
		var expected := 72 - (bell_hit + 8 * (1 + bonus)) * 0.6
		_check(is_equal_approx(target.hp, expected), "Mark helps later shots only")
		_check(target.mark.remaining == 120, "Two-second mark")
