extends SceneTree
## Run separately from the main scene. Combat assertions use simulation time.

const Formation := preload("res://game/formation.gd")
const Wave := preload("res://game/wave.gd")
const Book := preload("res://game/wave_book.gd")
const Combat := preload("res://game/combat.gd")
const Marcher := preload("res://game/marcher.gd")
const Plan := preload("res://ui/plan.gd")

var _failures := 0


func _initialize() -> void:
	_opening()
	_first_watch()
	_range_and_recovery()
	_priority()
	_armor()
	_splash()
	_tide()
	_support()
	_aura()
	_bell()
	_live_controls()
	if _failures == 0:
		print("Automatic combat checks passed.")
	quit(0 if _failures == 0 else 1)


func _check(condition: bool, reason: String) -> void:
	if not condition:
		_failures += 1
		push_error(reason)


func _make(posts: Array, number := 1) -> Wave:
	var board := Formation.new()
	for pair in posts:
		_check(board.recruit(pair[0], pair[1]) == Formation.Result.OK, "Place test defender")
	var snapshot := board.deployment()
	snapshot.wave = number
	return Wave.new(snapshot)


func _opening() -> void:
	var posts := [[Combat.Role.BOW, 1], [Combat.Role.WARD, 4], [Combat.Role.PIKE, 7]]
	var wave := _make(posts)
	var accelerated := _make(posts)
	accelerated.toggle_speed()
	accelerated.advance(15.0)
	for i in 300:
		wave.advance(0.1)
	_check(wave.state == Wave.State.CLEARED and wave.defeated == 6, "All six defeated")
	_check(wave.hearts == 10 and wave.escaped == 0, "Opening protects all roads")
	_check(wave.combat.shots == 16 and wave.combat.damage == 144.0, "Exclude overkill")
	_check(wave.tick == accelerated.tick, "2x finish tick")
	_check(wave.combat.shots == accelerated.combat.shots, "2x shot count")
	_check(accelerated.combat.damage == wave.combat.damage, "2x damage")
	_check(wave.combat.strongest().id == 1, "Stable first contributor on a tie")
	var reserve := _make([[Combat.Role.BOW, 9]])
	reserve.advance(20.0)
	_check(reserve.combat.shots == 0 and reserve.hearts == 4, "No bench fire")


func _first_watch() -> void:
	# Real recruitment, time and combat. No HP overrides or manual resolutions.
	var board := Formation.new()
	board.recruit(Combat.Role.BOW, 1)
	board.recruit(Combat.Role.WARD, 4)
	board.recruit(Combat.Role.PIKE, 7)
	for number in range(1, 5):
		if number == 2:
			board.recruit(Combat.Role.BOW, 0)
		if number == 3:
			board.recruit(Combat.Role.BOW, 2)
		board.confirm()
		_check(board.start_wave(), "Start First Watch")
		board.wave.advance(45.0)
		_check(board.wave.state == Wave.State.CLEARED, "Clear wave %d" % number)
		_check(board.wave.escaped == 0, "Protect gate on wave %d" % number)
		if not board.next_wave():
			_check(false, "Continue from wave %d" % number)
			return
	_check(board.wave_number == 5 and board.marks == 14, "First chapter payout")


func _range_and_recovery() -> void:
	var center := _make([[Combat.Role.BOW, 1]])
	center.advance(119.0 / Wave.HZ)
	_check(center.combat.shots == 0, "Wait for inclusive west edge")
	center.advance(Wave.STEP)
	_check(center.combat.shots == 1 and center.leader(0).hp == 16, "Fire at tile 2")
	center.advance(Wave.STEP)
	_check(center.combat.shots == 1, "Idle time cannot bank volleys")
	var west := _make([[Combat.Role.BOW, 0]])
	_check(west.combat.shots == 1 and west.enemies[0].hp == 16, "Spawn tick hit")
	west.report_hp(1, 0)
	west.enemies.append(Marcher.new(100, Book.PIP, 0, 1.0))
	west.advance(47.0 / Wave.HZ)
	_check(west.combat.shots == 1, "Target change preserves recovery")
	west.advance(Wave.STEP)
	_check(west.combat.shots == 2 and west.leader(0).hp == 16, "Retarget on tick 48")


func _priority() -> void:
	var wave := _make([[Combat.Role.BOW, 1], [Combat.Role.PIKE, 3]])
	var fight := wave.combat
	var bow := fight.defenders[0]
	var pike := fight.defenders[1]
	var targets: Array[Marcher] = [
		Marcher.new(9, Book.PIP, 0, 10.0), Marcher.new(2, Book.PIP, 0, 10.0),
		Marcher.new(1, Book.PIP, 0, 10.1), Marcher.new(5, Book.FIN, 1, 3.0),
		Marcher.new(6, Book.MOLE, 1, 5.5), Marcher.new(4, Book.PIP, 1, 5.0),
	]
	_check(fight.target_for(bow, targets).id == 2, "Inclusive east edge and spawn ID")
	_check(fight.target_for(pike, targets).id == 5, "Fastest in range")
	targets.remove_at(3)
	_check(fight.target_for(pike, targets).id == 4, "Cannot hit buried foe")
	targets[4].road = 2
	_check(fight.target_for(pike, targets) == null, "Follow road changes")


func _armor() -> void:
	var wave := _make([[Combat.Role.WARD, 0]], 3)
	var iron := wave.leader(0)
	_check(is_equal_approx(iron.hp, 63.6), "14 hit into 40 armor deals 8.4")
	_check(iron.effective_armor() == 30 and iron.dent.remaining == 180, "Dent follows hit")
	wave.advance(1.4)
	_check(is_equal_approx(iron.hp, 53.8), "Next hit benefits from Dent")
	_check(iron.effective_armor() == 30 and iron.dent.remaining == 180, "Refresh without stacking")
	for i in 180:
		iron.advance_tick(Wave.STEP)
	_check(iron.effective_armor() == 40, "Restore underlying armor after expiry")
	iron.armor = 99
	_check(iron.effective_armor() == 90, "Upper armor limit")
	iron.armor = 0
	iron.dent.apply(10, 180)
	_check(iron.effective_armor() == 0, "No negative armor")


func _splash() -> void:
	var wave := _make([[Combat.Role.SPARK, 1]])
	var parent := Marcher.new(101, Book.POD, 0, 5.0)
	parent.hp = 8.0
	var near := Marcher.new(102, Book.POD, 0, 4.0)
	var far := Marcher.new(103, Book.POD, 0, 3.5)
	var other := Marcher.new(104, Book.POD, 1, 5.0)
	var hidden := Marcher.new(105, Book.MOLE, 0, 5.0)
	wave.enemies.assign([parent, near, far, other, hidden])
	wave.advance(Wave.STEP)
	_check(near.hp == 31 and far.hp == 36, "One-tile splash without chaining")
	_check(other.hp == 36 and hidden.hp == 44, "Splash respects roads and burrows")
	_check(wave.extras == 2 and wave.combat.damage == 13, "No overkill or newborn splash")
	for enemy in wave.enemies:
		if enemy.kind == Book.PIPLET:
			_check(enemy.hp == 9, "Children survive parent blast")


func _tide() -> void:
	var wave := _make([[Combat.Role.TIDE, 0]])
	var first := wave.leader(0)
	_check(first.slow.remaining == 120 and first.effective_speed() == 0.7, "Ordinary slow")
	wave.advance(1.0)
	_check(is_equal_approx(first.tile, 0.7) and first.slow.remaining == 120, "Refresh only")
	for i in 120:
		first.advance_tick(Wave.STEP)
	_check(first.effective_speed() == 1.0, "Slow expires")
	var boss := _make([[Combat.Role.TIDE, 0]], 4).leader(0)
	_check(is_equal_approx(boss.effective_speed(), 0.65 * 0.85), "Boss halves the slow")


func _support() -> void:
	var wave := _make([])
	var healer := Marcher.new(91, Book.GLOW, 0, 2.0)
	var a := Marcher.new(92, Book.IRON, 0, 2.2)
	var b := Marcher.new(93, Book.PIP, 0, 2.0)
	var boss := Marcher.new(94, Book.BARON, 0, 1.5)
	var away := Marcher.new(95, Book.IRON, 1, 2.0)
	healer.hp = 5.0
	a.hp = 50.0
	b.hp = 15.0
	boss.hp = 20.0
	away.hp = 2.0
	wave.enemies.assign([healer, a, b, boss, away])
	wave.advance(179.0 / Wave.HZ)
	_check(a.hp == 50 and wave.combat.restored == 0, "Wait three seconds from spawn")
	wave.advance(Wave.STEP)
	_check(a.hp == 62 and b.hp == 15, "Most missing HP on this road")
	_check(healer.hp == 5 and boss.hp == 20 and away.hp == 2, "No invalid patients")
	wave.advance(3.0)
	_check(a.hp == 72 and wave.combat.restored == 22, "Healing capped at max HP")


func _aura() -> void:
	var wave := _make([[Combat.Role.BOW, 0], [Combat.Role.BELL, 3], [Combat.Role.BELL, 6]])
	var bow := wave.combat.defenders[0]
	_check(is_equal_approx(bow.interval, 0.8 / 1.1), "Two auras do not stack")
	wave.advance(43.0 / Wave.HZ)
	_check(bow.shots == 1, "No early shot at fractional deadline")
	wave.advance(Wave.STEP)
	_check(bow.shots == 2, "Bonus attack ready on tick 44")
	wave.advance(87.0 / Wave.HZ)
	_check(bow.shots == 4, "Fractional remainder carried to tick 131")
	var solo := _make([[Combat.Role.BOW, 0], [Combat.Role.BELL, 4], [Combat.Role.BELL, 9]])
	_check(solo.combat.defenders[0].interval == 0.8, "No adjacent or benched aura")
	_check(solo.combat.defenders[1].interval == 0.7, "No self aura")


func _bell() -> void:
	var wave := _make([[Combat.Role.BOW, 0]])
	wave.report_hp(1, 0.0)
	_check(not wave.ring(1) and wave.ring(0), "Only occupied columns")
	_check(not wave.ring(0) and wave.combat.shots == 1, "No double ring or free shot")
	wave.advance(0.8)
	_check(wave.leader(1).hp == 16 and wave.leader(2).hp == 24, "One cross-road target")
	wave.toggle_pause()
	var timer := wave.combat.bell_left
	var shots := wave.combat.shots
	wave.advance(10.0)
	_check(wave.combat.bell_left == timer and wave.combat.shots == shots, "Freeze on pause")
	wave.toggle_pause()
	wave.advance(4.2)
	_check(wave.combat.bell_left == 0 and not wave.ring(0), "Once per wave for 300 ticks")
	var distant: Array[Marcher] = [Marcher.new(200, Book.PIP, 1, 5.0)]
	var fight := wave.combat
	_check(fight.target_for(fight.defenders[0], distant) == null, "Back to original road")


func _live_controls() -> void:
	var session := Plan.new()
	session.model.recruit(Combat.Role.BOW, 1)
	session.activate(Plan.PRIMARY)
	session.activate(Plan.ACCEPT)
	session.activate(Plan.ACCEPT)
	_check(not session.available(Plan.RING), "Choose a column before confirming")
	_check(not session.available(Plan.FIRST_COLUMN), "Disable empty west")
	session.activate(Plan.FIRST_COLUMN + 1)
	_check(session.available(Plan.RING), "Center ready")
	session.activate(Plan.PAUSE)
	session.activate(Plan.RING)
	_check(session.model.wave.combat.bell_column == -1, "Ring disabled during pause")
	session.activate(Plan.PAUSE)
	session.activate(Plan.RING)
	_check(session.model.wave.combat.bell_column == 1, "Confirm ring")
	session.advance(30.0)
	_check(session.dialog == Plan.Dialog.REPORT, "Real combat advances to report")
	session.activate(Plan.ACCEPT)
	session.activate(Plan.PRIMARY)
	session.activate(Plan.ACCEPT)
	session.activate(Plan.ACCEPT)
	_check(session.model.wave.combat.can_ring(1), "Fresh bell for wave 2")
	_check(session.model.wave.combat.shots == 0, "No prior shots carried over")
