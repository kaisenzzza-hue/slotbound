extends RefCounted
## Run-only experience. "level" in a unit record is reserved for its last imprint.
const Rules := preload("res://arena/rules.gd")
const R := Rules.Role
const CAP := 9
const PERKS := [
	"+12 PX RANGE", "+10 MOVE SPEED", "+5 ARMOR", "IGNORE 10 ARMOR",
	"+12 PX RANGE", "+3 HEALING", "+12 PX RANGE"
]
const GIFTS := [
	"STARFLIGHT", "BRIAR RUSH", "OAK SANCTUM", "STORM THREAD", "ICE BLOOM",
	"DAYBREAK", "MOON SIGHT"
]
const EFFECTS := [
	"FIRST SHOT PIERCES UP TO 3 MORE FOES FOR 75% HIT.",
	"FIRST STRIKE DASHES AND SWEEPS A 55 PX ARC FOR 75% HIT.",
	"START WITH A 20 HP BARRIER FOR SELF AND ALLIES WITHIN 86 PX.",
	"FIRST STRIKE CHAINS TO 3 MORE FOES WITHIN 75 PX PER JUMP FOR 60% HIT.",
	"FIRST STRIKE FREEZES FOES WITHIN 55 PX FOR 1.5S. BOSSES RESIST.",
	"REVIVE ONE FALLEN ALLY WITH 35% HP WHILE THE BELL IS ALIVE.",
	"REVEAL ALL PRESENT FOES AND BREAK 25 ARMOR FOR 4S ON FIRST CONTACT."
]


static func valid(unit: Dictionary) -> bool:
	var xp = unit.get("xp", 0)
	return xp is int and xp >= 0 and xp <= CAP and unit.get("locked", false) is bool


static func level(unit: Dictionary) -> int:
	return unit.get("xp", 0) + 1


static func awake(unit: Dictionary) -> bool:
	return level(unit) == CAP + 1 and unit.rank == 3


static func milestone(unit: Dictionary, lv: int) -> String:
	if lv == 5:
		return "-10% COOLDOWN" if Rules.card(unit).cooldown else "IGNORE 5 ARMOR"
	if lv == 9:
		return PERKS[unit.role]
	if lv in [2, 3, 4, 6, 7, 8]:
		return ["+5% MAX HP", "+5% HIT", "+5% ATTACK SPEED"][(lv - 2) % 4]
	return "JOIN THE WATCH" if lv == 1 else "AWAKEN AT RANK 3"


static func apply(a, unit: Dictionary) -> void:
	var lv := level(unit)
	a.xp = lv - 1
	a.awake = awake(unit)
	a.max_hp = roundi(a.max_hp * (100 + 5 * (int(lv >= 2) + int(lv >= 6))) / 100.0)
	a.hit *= 1.0 + 0.05 * (int(lv >= 3) + int(lv >= 7))
	a.interval /= 1.0 + 0.05 * (int(lv >= 4) + int(lv >= 8))
	if lv >= 5:
		if a.cooldown_ticks > 0:
			a.cooldown_ticks = maxi(1, roundi(a.cooldown_ticks * 0.9))
		else:
			a.training_pierce = 5
	if lv >= 9:
		match a.role:
			R.BOW, R.TIDE, R.MOTH: a.reach += 12
			R.WARD: a.armor += 5
			R.PIKE: a.speed += 10
			R.SPARK: a.training_pierce += 10
			R.BELL: a.heal_bonus = 3
