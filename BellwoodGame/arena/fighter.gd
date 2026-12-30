extends RefCounted
## A transient combatant. No references to planning records survive deployment.

const Growth := preload("res://arena/growth.gd")
const Rules := preload("res://arena/rules.gd")
const Book := preload("res://game/wave_book.gd")
const I := preload("res://arena/equipment.gd").Id
const ROLE := Rules.Role
const FORM := Rules.FORM
const Map := preload("res://arena/encounters.gd")
const Loadout := preload("res://arena/trait_loadout.gd")
var badges: Loadout
var shots_cast := -1
var xp := 0
var gift_points: Array[Vector2] = []
var awake := false
var gift_tick := -1
var training_pierce := 0
var heal_bonus := 0
var barrier := 0.0

# Enemy mechanics use local actor time in seconds. References use combat IDs.
var elite := false
var flight := false
var journey := 0.0
var tile := 0
var triggers := 0
var received := 0
var base_armor := 0
var next_power := 0.0
var shell_until := 0.0
var dash_until := 0.0
var dash := 0.0
var resist_until := 0.0
var slow_scale := 1.0
var ward_pool := {}
var passed := {}
var leap_at := 0.0
var range_cuts := {}
var speed_cuts := {}
var weak_until := 0.0
var weak_hits := 0
var half_hit := false
var lock_until := 0.0
var steam_until := 0.0
var charm_id := 0
var lure_id := 0
var lure_until := 0.0
var reverse_until := 0.0
var warning_at := 0
var danger := Vector2.ZERO
var last_proc := -99.0

var id: int
var role: int
var ally := true
var pos: Vector2
var name: String
var form := 0
var grade := 0
var family := 0
var skill_id := 0
var skill_name := ""
var cooldown_ticks := 0
var next_skill := 0
var casts := 0
var seals := {}
var tithe := 0
var paid := false
var singers := 0
var seal_contacts := {}
var mirror := {}
var water_until := 0
var spring_until := 0
var spring_used := false
var fast_until := 0
var haste_buffs := {}
var pierce_buffs := {}
var skill_contacts := {}
var stun := 0.0
var flee := 0.0
var shrink := 0.0
var penalties := {}
var fire := {}
var death_flames := {}
var rank := 1
var seal := -1
var level := 0
var hp: float
var max_hp: float
var hit: float
var reach: float
var speed: float
var interval: float
var armor := 0
var boss := false
var hidden := false
var age := 0.0
var cooldown := 0.0
var next_heal := 2.0
# Visual clocks never influence targeting or the attack cycle.
var swing_at := -100
var cast_at := -100
var hurt_at := -100
var walked_at := -100
var stride := 0.0
var fell := false
var face := 1
var stage := 0
var damage := 0.0
var kills := 0
var healing := 0.0
var shots := 0
var streak := 0
var last_target := -1
var runner_hits := 0
var charged := false
var burn_owner := -1
var burn_timer := 0
var burn_ticks := 0
var root := 0.0
var slows: Dictionary[int, float] = {}
var marks: Dictionary[int, float] = {}
var breaks: Dictionary[int, float] = {}
var gear: Array = []
var values: Dictionary[int, float] = {}
var copies: Array[int] = []
var guard_left := 0
var rally_speed := 0.0
var primer_points := 0
var heal_penalty := 0.0
var last_attack := 0.0
var base_reach := 0.0
var shield := 0.0
var revealed_until := 0.0
var antiheal_until := 0.0
var silence_until := 0.0
var hurt_until := 0.0
var rally_until := 0.0
var range_until := 0.0
var first_hit_time := -1.0
var primer_until := 0.0
var briar_ready := false
var next_proc := {}
var contacts := {}
var attackers := {}
var cores: Array[int] = []
var start_row := 0
var group := 0
var form_hit := 0.0
var coverage := false
var timber := false
var runner_ready := 0
var caught := {}
var first_ring := true
var torch_owner := 0
var torch_next := 0
var torch_left := 0


func _init(identity: int, kind: int, point: Vector2, record: Dictionary = {}) -> void:
	id = identity
	role = kind
	pos = point
	ally = not record.is_empty()
	if ally:
		if not record.get("traits", {}).is_empty() or record.has("ration"):
			badges = Loadout.new(record)
		form = record.form
		grade = record.get("grade", 0)
		family = Rules.Roster.column(role, grade)
		skill_id = family * 5 + form
		seals = Rules.inherited(record)
		tithe = record.get("tithe", 0)
		paid = record.get("paid", false)
		rank = record.rank
		seal = record.seal
		level = record.level
		var info := Rules.profile(role, form, grade)
		skill_name = info.skill
		cooldown_ticks = int(info.cooldown * 30)
		name = info.name
		hit = info.hit
		interval = info.interval
		reach = Rules.reach(role, form, grade)
		speed = Rules.PACE[role]
		max_hp = Rules.health(role, rank)
		armor = 25 if role == ROLE.WARD else 0
		Growth.apply(self, record)
	else:
		var info := Book.profile(role)
		name = info.name
		max_hp = info.hp
		armor = info.armor
		speed = info.speed * 36.0
		base_armor = armor
		skill_name = info.skill
		var attack: Array = Map.ATTACK[role]
		hit = attack[0]
		interval = attack[1]
		reach = attack[2]
		flight = role + 1 in [15, 63, 65, 77]
		boss = info.boss
		face = -1
		next_heal = 3.0
	hp = max_hp
	form_hit = hit
	base_reach = reach


func reaches(other: RefCounted) -> bool:
	if coverage:
		return absf(pos.x - other.pos.x) <= reach
	return pos.distance_to(other.pos) <= reach


func wears(item: int) -> bool:
	return gear.has(item)


func amount(item_id: int) -> float:
	return values.get(item_id, 0.0)


func pct(item_id: int) -> float:
	return amount(item_id) * 0.01


func trigger(item: int, seconds := 999.0) -> bool:
	if not wears(item) or age + 0.00001 < next_proc.get(item, 0.0):
		return false
	next_proc[item] = age + seconds
	return true


func value(id_mark: int) -> float:
	return Rules.seal_value(id_mark, seals[id_mark]) if seals.has(id_mark) else 0.0


func power(id_mark := -1) -> float:
	return value(seal if id_mark < 0 else id_mark) * 0.01


func burning() -> bool:
	return burn_ticks > 0 or torch_left > 0 or not fire.is_empty()


func aura() -> float:
	if not ally or hp <= 0:
		return 0.0
	if role != ROLE.BELL:
		return pct(I.CHIME_SCROLL)
	var speed_up: float = [0.10, 0.15, 0.25, 0.0, 0.0][form] if grade == 0 else 0.0
	return speed_up + pct(I.CHIME_SCROLL)


func pace() -> float:
	if root > 0 or stun > 0:
		return 0.0
	var move := speed + (dash if age < dash_until else 0.0)
	var immune := not ally and role + 1 == 23 and age < resist_until
	var slow := 0 if immune else strongest(slows)
	return move * (1.0 - slow * slow_scale * (0.005 if boss else 0.01))


func runner() -> bool:
	return not ally and Book.profile(role).speed >= 1.4


static func strongest(effects: Dictionary) -> int:
	var value := 0
	for strength in effects:
		value = maxi(value, strength)
	return value


static func extend(effects: Dictionary, magnitude: int, seconds: float) -> void:
	effects[magnitude] = maxf(seconds, effects.get(magnitude, 0.0))


func advance(delta: float) -> void:
	if not range_cuts.is_empty():
		reach = base_reach
	age += delta
	cooldown -= delta
	root = maxf(0, root - delta)
	stun = maxf(0, stun - delta)
	flee = maxf(0, flee - delta)
	shrink = maxf(0, shrink - delta)
	hidden = not ally and role == Book.MOLE and age >= maxf(0.7, revealed_until) and age < 2.3
	for effects in [slows, marks, breaks, penalties, haste_buffs, pierce_buffs,
			range_cuts, speed_cuts]:
		if effects.is_empty():
			continue
		for amount in effects.keys():
			effects[amount] -= delta
			if effects[amount] <= 0.00001:
				effects.erase(amount)


func begin_attack(target: RefCounted, haste: float) -> void:
	streak = streak + 1 if last_target == target.id else 1
	last_target = target.id
	shots += 1
	if ally and role == ROLE.PIKE and target.runner():
		runner_hits += 1
	if seals.has(ROLE.BELL):
		haste += mini(streak, 4) * power(ROLE.BELL)
	if first_hit_time < 0:
		first_hit_time = age
	cooldown = maxf(-0.03333, cooldown) + interval / (1.0 + haste)
	if not speed_cuts.is_empty():
		cooldown /= 1.0 - strongest(speed_cuts) * 0.01
	if age < steam_until:
		cooldown += 0.3
	if shots == 1 and wears(I.NIGHT_PACT):
		cooldown *= 1.0 - pct(I.NIGHT_PACT)
	if badges and cooldown_ticks == 0 and shots % 5 == 0:
		cooldown *= 1.0 - badges.pct(Loadout.T.CLOCK)


func primary_damage(target: RefCounted) -> float:
	var raw := hit
	if age >= lock_until and grade == 0 and role == ROLE.BOW and form == FORM.B3 and target.boss:
		raw *= 1.25
	if age >= lock_until and grade == 0 and role == ROLE.PIKE and target.runner():
		if form == FORM.B2:
			raw *= 1.25
		elif form == FORM.B3:
			raw *= 1.5
	if seals.has(ROLE.WARD) and streak % 2 == 0:
		raw *= 1.0 + power(ROLE.WARD)
	if seals.has(ROLE.TIDE) and charged:
		raw *= 1.0 + power(ROLE.TIDE)
		charged = false
	return raw


func apply_skill(target: RefCounted, primary: bool) -> void:
	if target.hp <= 0 or grade != 0 or age < lock_until:
		return
	match role:
		ROLE.WARD:
			if form == FORM.A3:
				extend(target.breaks, 100, 4)
			elif form == FORM.A2:
				extend(target.breaks, 25, 3)
			elif form != FORM.B2:
				extend(target.breaks, 10, 3)
		ROLE.PIKE:
			if target.runner() and form == FORM.A2:
				var power_up := 3 if wears(I.TIDE_ATLAS) else 0
				extend(target.slows, 25 + power_up, 1.0 + amount(I.RIVER_GLASS)
					+ amount(I.TIDE_ATLAS))
			elif target.runner() and form == FORM.A3 and runner_hits % 3 == 0 and not target.boss:
				target.root = maxf(target.root, 1.0 + amount(I.MAGNET_CLOGS))
		ROLE.SPARK:
			if form == FORM.B3 or (form == FORM.B2 and primary):
				if target.burn_ticks == 0 and target.fire.is_empty():
					target.burn_timer = 30
				target.burn_owner = id
				target.burn_ticks = 3
		ROLE.TIDE:
			var amount: int = [30, 40, 50, 30, 30][form]
			var duration := 3.0 if form == FORM.A3 else 2.0
			if wears(I.TIDE_ATLAS):
				duration += amount(I.TIDE_ATLAS)
				amount += 3
			extend(target.slows, amount, duration + self.amount(I.RIVER_GLASS))
		ROLE.BELL:
			if form >= FORM.B2:
				extend(target.marks, 10 if form == FORM.B2 else 20, 2)


func area() -> float:
	if grade != 0 or age < lock_until:
		return 0
	match role:
		ROLE.SPARK:
			return [1.0, 1.5, 2.0, 0.0, 1.0][form] * Rules.TILE
		ROLE.WARD:
			return Rules.TILE if form >= FORM.B2 else 0.0
		ROLE.TIDE:
			return [0, 0, 0, 1, 2][form] * Rules.TILE
	return 0.0
