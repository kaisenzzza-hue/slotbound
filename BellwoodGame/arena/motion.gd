extends RefCounted
## A tick-indexed visual history. No fighter references, timers, save fields or random stream.
enum { REST, BREATHE, LEFT, PASS, RIGHT, WIND, STRIKE, RECOVER, CHANNEL, HURT, STUN, FALL }
enum { HIT, CAST, HEAL, BLOCK, BURN, ECHO }
const F := preload("res://arena/fighter.gd")
const Map := preload("res://arena/encounters.gd")
const LIMIT := 48
const DURATION := 15
var events: Array[Dictionary] = []
var fallen: Array[Dictionary] = []
var blasts: Array[Dictionary] = []


static func cell(a: F) -> Rect2:
	return Rect2(a.family * 32, a.form * 32, 32, 32) if a.ally else Map.cell(a.role)


static func rest(tick: int, id: int) -> int:
	return BREATHE if posmod(tick + id * 7, 48) < 16 else REST


static func pose(a: F, tick: int, reduced := false) -> int:
	if reduced:
		return REST
	if a.stun > 0.0:
		return STUN
	if tick - a.hurt_at < 4 and a.hurt_at > a.swing_at:
		return HURT
	if tick - a.swing_at < 8:
		if tick - a.cast_at < 5:
			return CHANNEL
		return STRIKE if tick - a.swing_at < 4 else RECOVER
	return _travel(a, tick)


static func _travel(a: F, tick: int) -> int:
	if tick - a.cast_at < 6 or (not a.ally and a.age - a.last_proc < 0.18):
		return CHANNEL
	if a.warning_at > tick:
		return WIND
	if tick - a.walked_at <= 1 and a.root <= 0:
		return [LEFT, PASS, RIGHT, PASS][floori(a.stride / 4.0) % 4]
	if a.cooldown > 0 and a.cooldown <= 0.15 and a.shots > 0:
		return WIND
	return rest(tick, a.id)


static func center(a: F, reduced: bool) -> Vector2:
	var p := a.pos.round()
	if a.flight:
		p.y -= 7 if reduced else 7 + roundi(2.0 * sin(a.age * 5.0))
	return p


func expire(tick: int) -> void:
	while events and tick - events.front().tick >= DURATION:
		events.pop_front()
	while fallen and tick - fallen.front().tick >= 12:
		fallen.pop_front()
	while blasts and tick - blasts.front().tick >= 10:
		blasts.pop_front()


func trace(tick: int, actor: F, victim: F, amount: float, type: int) -> void:
	if events.size() >= LIMIT:
		events.pop_front()
	if amount < 0:
		type = HEAL
		if actor != victim:
			actor.cast_at = tick
	elif amount == 0:
		type = BLOCK
	else:
		victim.hurt_at = tick
	events.append({"tick": tick, "from": center(actor, false), "to": center(victim, false),
		"role": actor.role, "id": victim.id, "amount": amount, "type": type,
		"ally": actor.ally, "ranged": actor.reach >= 70, "boss": actor.boss})


func fall(a: F, tick: int) -> void:
	if a.hidden or a.fell:
		return
	a.fell = true
	if fallen.size() >= 12:
		fallen.pop_front()
	fallen.append({"tick": tick, "id": a.id, "pos": center(a, false), "ally": a.ally,
		"frame": cell(a), "face": a.face, "boss": a.boss, "role": a.role})


func return_ally(id: int) -> void:
	for i in range(fallen.size() - 1, -1, -1):
		if fallen[i].id == id:
			fallen.remove_at(i)


func blast(tick: int, pos: Vector2) -> void:
	if blasts.size() >= 4:
		blasts.pop_front()
	blasts.append({"tick": tick, "pos": pos})
