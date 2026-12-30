extends SceneTree
## Controlled encounters exercise the live combat hooks for each item, in atlas order.
const Team := preload("res://arena/company.gd")
const FormationFixture := preload("res://tests/formation_fixture.gd")
const Fight := preload("res://arena/battle.gd")
const Kit := preload("res://arena/equipment.gd")
const ROLE := Kit.ROLE
const I := Kit.Id
const BOOK := Fight.Book
const F := Fight.Fighter
const FX := Fight.FX
var b: Fight
var a: F
var ally: F
var t: F
var other: F
var data := preload("res://tests/preview_data.gd").new()
var pass_level := 1
var lv := 1
var n := 0.0
var percent := 0.0
var failures := 0
var covered := {}


func check(id: int, ok: bool) -> void:
	covered[Vector2i(id, lv)] = true
	if not ok:
		failures += 1
		push_error("Item %d / %s lv %d" % [id + 1, I.keys()[id], lv])


func _initialize() -> void:
	for level in range(1, 4):
		pass_level = level
		_field()
		_opening()
		_team()
		_control()
		_response()
		_training()
		_late()
	if covered.size() != 131:
		failures += 1
	print("Independent combat level checks = ", covered.size(), " / 131")
	_wave_checks()
	print("Combat failures = ", failures)
	quit(1 if failures else 0)


func fixture(id: int, role := -1) -> void:
	lv = mini(pass_level, data.count(id))
	n = data.magnitude(id, lv)
	percent = n * 0.01
	var team := FormationFixture.ward_and_bow()
	team.levels[id] = lv
	var u := team.get_unit(1)
	u.role = Kit.CLASSES.get(id, ROLE.BOW) if role < 0 else role
	u.gear = [id]
	if id == I.FORAGER_PACK:
		team.pouch.assign([I.LEAF_GUARD, I.BARK_GLOVE, I.STONE_FILE, I.SHORT_FUSE])
	team.start()
	b = team.battle
	a = b.allies[0]
	ally = b.allies[1]
	a.pos = Vector2(400, 210)
	ally.pos = Vector2(375, 175)
	t = b.enemies[0]
	t.pos = Vector2(440, 210)
	t.max_hp = 500
	t.hp = 500
	other = b.enemies[1]
	other.pos = Vector2(469, 210)
	b.enemies[2].pos = Vector2(555, 160)


func strike() -> float:
	a.begin_attack(t, b._haste(a))
	var before := t.hp
	b._attack(a, t)
	return before - t.hp


func close(x: float, y: float) -> bool:
	return is_equal_approx(x, y)


func _field() -> void:
	fixture(I.JAY_FEATHER)
	check(I.JAY_FEATHER, a.base_reach == 96 + 24 * n)
	fixture(I.BRASS_BELL)
	check(I.BRASS_BELL, close(b._haste(ally), 0.15))
	a.age = 6.1
	check(I.BRASS_BELL, b._haste(ally) == 0)
	fixture(I.LEAF_GUARD)
	for i in int(n):
		b._damage(t, a, 6)
		check(I.LEAF_GUARD, a.hp == a.max_hp)
	b._damage(t, a, 6)
	check(I.LEAF_GUARD, a.hp == 46 and b.spent == [I.LEAF_GUARD])
	fixture(I.ROSE_TONIC, ROLE.WARD)
	b._damage(t, a, 120)
	check(I.ROSE_TONIC, a.hp == 50 + 35 * n and b.spent == [I.ROSE_TONIC])
	fixture(I.FIELD_NOTES)
	strike()
	check(I.FIELD_NOTES, t.marks.get(int(n), 0) == 3)
	fixture(I.SPLIT_SHAFT, ROLE.SPARK)
	strike()
	check(I.SPLIT_SHAFT, close(other.max_hp - other.hp, 10 * (0.5 + percent)))
	fixture(I.STONE_FILE)
	t.armor = 25
	check(I.STONE_FILE, close(strike(), 8 * (0.75 + percent)))
	fixture(I.RIVER_GLASS, ROLE.TIDE)
	strike()
	check(I.RIVER_GLASS, close(t.slows.get(30, 0), 2.0 + n))
	fixture(I.SHORT_FUSE)
	a.shots = 3
	check(I.SHORT_FUSE, close(strike(), 8 + n))
	fixture(I.SIGNAL_FLAG)
	check(I.SIGNAL_FLAG, close(b._haste(a), percent))


func _opening() -> void:
	fixture(I.BRASS_COMPASS)
	other.speed = 99
	check(I.BRASS_COMPASS, b._target(a) == other)
	a.begin_attack(other, 0)
	b._attack(a, other)
	check(I.BRASS_COMPASS, close(t.hp, 500 - (3.2 if lv == 2 else 0)))
	fixture(I.GATE_KEY)
	t.pos.x = 470
	check(I.GATE_KEY, close(strike(), 8 * (1 + percent)))
	fixture(I.ASH_SEAL, ROLE.SPARK)
	a.form = Fight.FORM.B2
	strike()
	ally.cooldown = 1.0
	t.burn_timer = 1
	b._step()
	check(I.ASH_SEAL, t.hp == 488 - n)
	fixture(I.STILLWATER_INK)
	t.slows[30] = 2
	check(I.STILLWATER_INK, close(strike(), 8 * (1 + percent)))
	fixture(I.DAWN_LENS)
	check(I.DAWN_LENS, close(strike(), 16) and close(strike(), 8))
	fixture(I.BARK_GLOVE)
	check(I.BARK_GLOVE, close(strike(), 8 * (1 + percent)))
	fixture(I.HONEY_DROP)
	a.max_hp = 100
	a.hp = n * 10 + 2
	b._damage(t, a, 1)
	check(I.HONEY_DROP, b.spent.is_empty())
	b._damage(t, a, 1)
	check(I.HONEY_DROP, a.hp == n * 10 + 26 and b.spent == [I.HONEY_DROP])
	fixture(I.SHELL_BROOCH)
	b._damage(t, a, 1)
	check(I.SHELL_BROOCH, close(b._haste(a), percent) and a.hurt_until == 5)
	fixture(I.FERN_VEST)
	strike()
	check(I.FERN_VEST, t.breaks.get(int(n), 0) == 2)
	fixture(I.MOSS_HOOD)
	t.role = BOOK.MOLE
	t.hidden = true
	FX.tick(b, a)
	check(I.MOSS_HOOD, not t.hidden and t.revealed_until == n and b.reveal_end == n * 30)


func _team() -> void:
	fixture(I.CINDER_CAP)
	t.burn_owner = a.id
	t.burn_ticks = 2
	t.hp = 1
	strike()
	check(I.CINDER_CAP, close(other.max_hp - other.hp, 4 * percent))
	fixture(I.ROOT_LOOP)
	t.role = BOOK.FIN
	strike()
	check(I.ROOT_LOOP, close(t.root, n))
	fixture(I.ACORN_CAIRN)
	b._summon(BOOK.FIN, Vector2(490, 240))
	FX.tick(b, a)
	check(I.ACORN_CAIRN, b.enemies.back().slows.get(int(n), 0) == 3)
	fixture(I.SWIFT_SCARF)
	a.hp = 20
	FX.tick(b, a)
	check(I.SWIFT_SCARF, a.reach == 96 + 24 * n)
	fixture(I.BRIAR_BUD)
	t.hp -= 20
	b.restore(other, t, 12)
	check(I.BRIAR_BUD, close(strike(), 8 * (1 + percent)) and close(strike(), 8))
	fixture(I.NEST_HELM)
	b._damage(t, ally, 500)
	check(I.NEST_HELM, close(b._haste(a), percent) and a.rally_until == 6)
	fixture(I.LONE_ACORN)
	ally.pos = Vector2(260, 186)
	check(I.LONE_ACORN, close(strike(), 8 * (1 + percent)))
	fixture(I.ORCHARD_CUP)
	ally.hp -= 4
	b.restore(a, ally, 12)
	b._damage(t, a, 9)
	check(I.ORCHARD_CUP, a.hp == a.max_hp - 1 and a.shield == 0)
	fixture(I.OWL_TOTEM)
	a.age = 3
	FX.tick(b, a)
	check(I.OWL_TOTEM, t.hp == 500 and other.hp == other.max_hp - 6)
	fixture(I.FOXFIRE_HEART)
	check(I.FOXFIRE_HEART, close(strike(), 11.6) and a.base_reach == 72)
	fixture(I.FORAGER_PACK)
	check(I.FORAGER_PACK, a.gear.size() == 3 and a.wears(I.LEAF_GUARD))
	b._damage(t, a, 4)
	check(I.FORAGER_PACK, close(strike(), 8.56) and b.spent.is_empty() and a.hp == 52)


func _control() -> void:
	fixture(I.LIME_POUCH)
	t.slows[10] = 2.0
	strike()
	check(I.LIME_POUCH, t.breaks.get(int(n), 0) == 3)
	fixture(I.CLAY_PLATE)
	t.armor = 50
	check(I.CLAY_PLATE, close(strike(), 4 * (1 + percent)))
	fixture(I.MAGNET_CLOGS, ROLE.PIKE)
	a.form = Fight.FORM.A3
	t.role = BOOK.FIN
	a.runner_hits = 2
	strike()
	check(I.MAGNET_CLOGS, close(t.root, 1.0 + n))
	fixture(I.SKIPPING_FLINT)
	t.hp = 2
	strike()
	check(I.SKIPPING_FLINT, close(other.max_hp - other.hp, 6 * percent))
	fixture(I.YEW_STRING)
	check(I.YEW_STRING, close(strike(), 8 * (1 + percent)) and close(a.cooldown, 1.0))
	fixture(I.CREST_PENNANT)
	a.age = 6
	FX.tick(b, a)
	check(I.CREST_PENNANT, t.marks.get(int(n), 0) == 3)
	fixture(I.CLOCK_RUNE)
	check(I.CLOCK_RUNE, close(strike(), 7.2) and close(a.interval, 0.8 * (1 - percent)))
	fixture(I.TWIN_FLARE)
	t.hp = 2
	strike()
	check(I.TWIN_FLARE, close(ally.damage, 8 * percent))
	fixture(I.THORN_TARGE)
	strike()
	var before := t.hp
	b.restore(other, t, 10)
	check(I.THORN_TARGE, close(t.hp - before, minf(8, 10 * (1 - percent))))
	fixture(I.WIND_BLADE)
	a.age = 3.0
	FX.tick(b, a)
	check(I.WIND_BLADE, close(a.damage, 8 * percent) and b.enemies[2].hp < b.enemies[2].max_hp)


func _response() -> void:
	fixture(I.MOLE_SPADE)
	t.role = BOOK.MOLE
	check(I.MOLE_SPADE, close(strike(), 15.2) and close(strike(), 8))
	fixture(I.STAG_VISOR)
	t.pos.x = 485
	check(I.STAG_VISOR, b._target(a) == t and close(strike(), 10.24))
	fixture(I.PIPER_REED)
	t.role = BOOK.GLOW
	t.next_heal = 0
	other.hp -= 10
	strike()
	b._heal(t)
	check(I.PIPER_REED, t.silence_until == 4 and t.healing == 0)
	fixture(I.KIN_CHAIN)
	t.attackers[ROLE.BELL] = true
	check(I.KIN_CHAIN, close(strike(), 9.12))
	fixture(I.GRANITE_CUB)
	ally.hp -= 20
	b.restore(a, ally, 8)
	b.restore(a, ally, 8)
	check(I.GRANITE_CUB, close(a.damage, 8.8))
	fixture(I.ELK_SADDLE)
	FX.tick(b, a)
	check(I.ELK_SADDLE, a.reach == 120 and close(b._haste(a), 0.35))
	b._damage(t, ally, 80)
	FX.tick(b, a)
	check(I.ELK_SADDLE, a.reach == 96 and b._haste(a) == 0)


func _training() -> void:
	fixture(I.WARD_PRIMER)
	strike()
	t.armor = 30
	check(I.WARD_PRIMER, close(strike(), 14 * (0.8 + percent)))
	fixture(I.FLIGHT_CHARTS)
	check(I.FLIGHT_CHARTS, close(b._haste(a), percent))
	fixture(I.PIKE_LEDGER)
	t.role = BOOK.FIN
	check(I.PIKE_LEDGER, close(strike(), 10 * (1 + percent)))
	fixture(I.EMBER_PAGES)
	check(I.EMBER_PAGES, close(strike(), 10 * (1 + percent)) and FX.burn_hit(a) == 3)
	fixture(I.TIDE_ATLAS)
	strike()
	check(I.TIDE_ATLAS, close(t.slows.get(33, 0), 2 + n))
	fixture(I.CHIME_SCROLL)
	check(I.CHIME_SCROLL, close(b._haste(ally), 0.1 + percent))
	fixture(I.STONE_CODEX)
	t.armor = 30
	check(I.STONE_CODEX, close(strike(), 14 * (0.7 + percent)))
	fixture(I.VOLLEY_FOLIO)
	check(I.VOLLEY_FOLIO, close(b._haste(a), percent))
	a.age = 3.5
	b._act(a)
	check(I.VOLLEY_FOLIO, a.shots == 0)


func _late() -> void:
	fixture(I.NIGHT_PACT)
	strike()
	check(I.NIGHT_PACT, close(a.cooldown, 0.8 * (1 - percent)) and close(strike(), 4))
	fixture(I.SAND_DIAL)
	t.hp = 1
	strike()
	check(I.SAND_DIAL, close(a.cooldown, 0.544))
	fixture(I.PEARL_PEAR)
	t.hidden = true
	other.hidden = true
	FX.tick(b, a)
	check(I.PEARL_PEAR, not t.hidden and not other.hidden and b.reveal_end == 150)
	fixture(I.DUSK_COWL)
	t.hp = 1
	strike()
	FX.tick(b, a)
	check(I.DUSK_COWL, a.reach == 144 and a.range_until == 5)
	fixture(I.ECHO_STAMP)
	strike()
	t.hp = 480
	b.restore(other, t, 10)
	check(I.ECHO_STAMP, t.hp == 482)
	fixture(I.BOG_SCEPTER)
	strike()
	check(I.BOG_SCEPTER, t.root == 1.5 and other.root == 1.5 and b.enemies[2].root == 1.5)
	fixture(I.POD_AEGIS)
	t.role = BOOK.POD
	t.hp = 1
	strike()
	check(I.POD_AEGIS, b.spawned == 5 and b.enemies[3].hp < b.enemies[3].max_hp
		and b.enemies[4].hp < b.enemies[4].max_hp)
	fixture(I.WAYSTAR)
	t.pos.x = 490
	check(I.WAYSTAR, close(strike(), 10.56) and a.base_reach == 120)


func _wave_checks() -> void:
	for id in 63:
		for rank in range(1, data.count(id) + 1):
			var team := FormationFixture.ward_and_bow(91)
			team.wave = 10
			var unit := team.get_unit(2)
			unit.role = Kit.CLASSES.get(id, ROLE.BOW)
			unit.gear = [id]
			team.levels[id] = rank
			team.start()
			team.battle.advance(91)
			if team.battle.outcome == Fight.PLAYING or team.battle.tick >= 2700:
				failures += 1
				push_error("Stall %d level %d" % [id, rank])
