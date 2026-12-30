extends RefCounted
## One deterministic march, independent of frame rate, input and render nodes.
## Damage and healing share one resolution path with threshold and death effects.

enum State { RUNNING, PAUSED, CLEARED, DEFEAT }

const Book := preload("res://game/wave_book.gd")
const Marcher := preload("res://game/marcher.gd")
const Combat := preload("res://game/combat.gd")
const HZ := Combat.HZ
const STEP := 1.0 / HZ

var number: int
var hearts: int
var initial_hearts: int
var state := State.RUNNING
var speed := 1
var tick := 0
var spawned := 0
var defeated := 0
var escaped := 0
var extras := 0
var combat: Combat
var last_event := "DEFEND THE GATE"
var escaped_boss := false
var deployment: Dictionary
var enemies: Array[Marcher] = []
var orders: Array[Dictionary]
var _cursor := 0
var _fraction := 0.0


func _init(confirmed: Dictionary) -> void:
	deployment = confirmed.duplicate(true)
	number = deployment.wave
	hearts = deployment.hearts
	initial_hearts = hearts
	orders = Book.schedule(number)
	combat = Combat.new(deployment.active)
	_spawn_due()
	combat.resolve(tick, enemies, _apply_hp)


func ring(column: int) -> bool:
	if state != State.RUNNING or not combat.ring(column):
		return false
	last_event = "BELL / ALL ROADS FOR 5S"
	return true


func pending() -> int:
	return orders.size() - _cursor


func elapsed() -> float:
	return float(tick) / HZ


func finished() -> bool:
	return state == State.CLEARED or state == State.DEFEAT


func toggle_pause() -> void:
	if not finished():
		state = State.RUNNING if state == State.PAUSED else State.PAUSED


func toggle_speed() -> void:
	if not finished():
		speed = 2 if speed == 1 else 1


func leader(road := -1) -> Marcher:
	var front: Marcher
	for enemy in enemies:
		if road >= 0 and enemy.road != road:
			continue
		if front == null or enemy.tile > front.tile:
			front = enemy
	return front


func _spawn(kind: int, road: int, tile := 0.0) -> void:
	spawned += 1
	enemies.append(Marcher.new(spawned, kind, road, tile))


func _spawn_due() -> void:
	while _cursor < orders.size() and orders[_cursor].second * HZ <= tick:
		var order := orders[_cursor]
		_spawn(order.kind, order.road)
		_cursor += 1


func _reinforce(enemy: Marcher) -> void:
	extras += 2
	if enemy.kind == Book.HART:
		enemy.calls += 1
		enemy.wait += 2.0
		_spawn(Book.FIN, 0)
		_spawn(Book.FIN, 2)
		last_event = "HART CALL / TWO FLEETFINS"
	else:
		_spawn(Book.PIPLET, enemy.road, enemy.tile)
		_spawn(Book.PIPLET, enemy.road, enemy.tile)
		last_event = "PODMOTHER / TWO PIPLETS"


func report_hp(spawn_id: int, remaining: float) -> bool:
	if state != State.RUNNING or not is_finite(remaining):
		return false
	var target: Marcher
	for enemy in enemies:
		if enemy.id == spawn_id:
			target = enemy
			break
	if target == null:
		return false
	# Splitting or summoning can change the roster. Finish the lookup first.
	_apply_hp(target, remaining)
	return true


func _apply_hp(enemy: Marcher, remaining: float) -> void:
	var info := Book.profile(enemy.kind)
	enemy.hp = clampf(remaining, 0.0, float(info.hp))
	if enemy.kind == Book.BOAR and enemy.speed < 1.2 and enemy.hp <= 60.0:
		enemy.speed = 1.2
		last_event = "BRIARBACK / DOUBLE SPEED"
	if enemy.kind == Book.HART:
		while enemy.calls < 2 and enemy.hp <= (630.0 if enemy.calls == 0 else 315.0):
			_reinforce(enemy)
	if enemy.hp <= 0.0:
		enemies.erase(enemy)
		defeated += 1
		last_event = info.name + " / DEFEATED"
		if enemy.kind == Book.POD:
			_reinforce(enemy)
		_check_clear()


func _escape(enemy: Marcher) -> void:
	var info := Book.profile(enemy.kind)
	escaped += 1
	escaped_boss = info.boss
	hearts = 0 if escaped_boss else maxi(0, hearts - int(info.loss))
	last_event = info.name + " / GATE -" + info.loss
	if escaped_boss:
		last_event = info.name + " / GATE BREACHED"
	if hearts == 0:
		state = State.DEFEAT


func _check_clear() -> void:
	if state == State.RUNNING and enemies.is_empty() and pending() == 0:
		state = State.CLEARED


func _step() -> void:
	tick += 1
	# Resolve simultaneous crossings in spawn order, removing each exactly once.
	var i := 0
	while i < enemies.size():
		var enemy := enemies[i]
		enemy.advance_tick(STEP)
		if enemy.tile < Book.GATE_TILE:
			i += 1
			continue
		enemies.remove_at(i)
		_escape(enemy)
		if state == State.DEFEAT:
			return
	_spawn_due()
	combat.resolve(tick, enemies, _apply_hp)
	_check_clear()


func advance(seconds: float) -> void:
	if state != State.RUNNING or seconds <= 0.0 or not is_finite(seconds):
		return
	_fraction += seconds * speed
	while state == State.RUNNING and _fraction + 0.000000001 >= STEP:
		_fraction -= STEP
		_step()
