extends RefCounted
## One road occupant. World distance is measured in tiles, independent of screen pixels.

const Book := preload("res://game/wave_book.gd")
const EPSILON := 0.0000001

## Track each strength separately so a weaker, longer effect can outlast a
## stronger one. Reapplication at equal strength only refreshes its timer.
class Effect:
	var power := 0
	var remaining := 0
	var _durations: Dictionary[int, int] = {}

	func apply(amount: int, ticks: int) -> void:
		_durations[amount] = maxi(_durations.get(amount, 0), ticks)
		if amount >= power:
			power = amount
			remaining = _durations[amount]

	func advance() -> void:
		if remaining == 0:
			return
		remaining -= 1
		for amount in _durations.keys():
			_durations[amount] -= 1
			if _durations[amount] == 0:
				_durations.erase(amount)
		if remaining == 0:
			power = 0
			for amount in _durations:
				if amount > power:
					power = amount
					remaining = _durations[amount]


var id: int
var kind: int
var road: int
var tile: float
var hp: float
var armor: int
var speed: float
var wait := 0.0
var calls := 0
var age_ticks := 0
var slow := Effect.new()
var dent := Effect.new()
var mark := Effect.new()
var root_ticks := 0
var burn_source := -1
var burn_next := 0
var burn_until := 0
var _checkpoint := 0
var _next_road := -1


func _init(serial: int, enemy: int, lane: int, start_tile := 0.0) -> void:
	id = serial
	kind = enemy
	road = lane
	tile = start_tile
	var info := Book.profile(kind)
	hp = float(info.hp)
	armor = info.armor
	speed = info.speed


func hidden() -> bool:
	return kind == Book.MOLE and tile + EPSILON >= 3.0 and tile + EPSILON < 7.0


func effective_armor() -> int:
	return clampi(armor - dent.power, 0, 90)


func runner() -> bool:
	return Book.profile(kind).speed >= 1.4


func effective_speed() -> float:
	if root_ticks > 0:
		return 0.0
	if slow.power == 0:
		return speed
	var reduction := slow.power * (0.005 if Book.profile(kind).boss else 0.01)
	return speed * (1.0 - reduction)


func advance_tick(seconds: float) -> void:
	# Effects applied after an attack influence the following movement interval.
	march(seconds)
	age_ticks += 1
	root_ticks = maxi(0, root_ticks - 1)
	slow.advance()
	dent.advance()
	mark.advance()


func _stop_tile() -> float:
	if kind == Book.BARON and _checkpoint == 0:
		return 5.0
	if kind == Book.WITCH and _checkpoint < 2:
		return 4.0 if _checkpoint == 0 else 8.0
	return float(Book.GATE_TILE)


func _arrive() -> void:
	if kind == Book.BARON:
		armor = 0
		wait = 2.0
	elif kind == Book.WITCH:
		_next_road = 0 if _checkpoint == 0 else 2
		wait = 1.0
	_checkpoint += 1


func march(seconds: float) -> void:
	# Consume fractional time up to each stop, including any remainder after a turn.
	while seconds > EPSILON and tile < Book.GATE_TILE:
		if wait > 0.0:
			var spent := minf(seconds, wait)
			seconds -= spent
			wait -= spent
			if wait <= EPSILON:
				wait = 0.0
				if _next_road >= 0:
					road = _next_road
					_next_road = -1
			continue
		var destination := _stop_tile()
		var pace := effective_speed()
		if pace <= 0.0:
			return
		var travel := (destination - tile) / pace
		if travel > seconds + EPSILON:
			tile += pace * seconds
			break
		tile = destination
		seconds -= travel
		if tile < Book.GATE_TILE:
			_arrive()
