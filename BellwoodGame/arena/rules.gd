extends RefCounted
## Shared Bellwood profiles and arena tuning. All distances are canvas pixels.

enum Role { BOW, PIKE, WARD, SPARK, TIDE, BELL, MOTH }

const Roster := preload("res://game/unit_roster.gd")
const Seals := preload("res://game/imprint_catalog.gd")
const FORM := Roster.Form
const FIELD := Rect2(218, 32, 380, 260)
const DEPLOY := Rect2(237, 143, 277, 126)
const TILE := 30
const AURA := 86.0
const SPACING := 30.0
const NAMES := ["BOW", "PIKE", "WARD", "SPARK", "TIDE", "BELL", "MOTH"]
const JOBS := ["RANGED", "HUNTER", "TANK", "BURST", "SLOW", "SUPPORT", "SCOUT"]
const HP := [52, 96, 140, 54, 61, 62, 52]
const PACE := [40, 58, 39, 38, 39, 38, 44]
const LEVELS := ["-", "I", "II", "III", "IV", "V"]
const TIPS := [
	"SHOOTS FROM THE BACK LINE", "HUNTS FAST FOES", "ARMORED FRONTLINE GUARD",
	"KEEP BEHIND A GUARD", "SLOWS FAST ATTACKERS", "HEALS NEARBY ALLIES", "FINDS BURROWERS"
]


static func profile(role: int, form: int, grade := 0) -> Dictionary:
	return Roster.family(role, grade)[form]


static func grade_of(family: int) -> int:
	if family == 30:
		return Roster.SPECIAL
	return floori((family - int(family > 30)) / 6.0)


static func class_of(family: int) -> int:
	return 6 if family == 30 else (family - int(family > 30)) % 6


static func family_of(unit: Dictionary) -> int:
	return Roster.column(unit.role, unit.get("grade", 0))


static func card(unit: Dictionary) -> Dictionary:
	return Roster.FAMILIES[family_of(unit)][unit.form]


static func source(unit: Dictionary) -> int:
	return Seals.family_mark(unit.role, unit.get("grade", 0))


static func capacity(unit: Dictionary) -> int:
	return Seals.SLOTS[unit.get("grade", 0)]


static func inherited(unit: Dictionary) -> Dictionary:
	var values: Dictionary = unit.get("seals", {}).duplicate()
	if unit.seal >= 0:
		values[unit.seal] = unit.level
	return values


static func needs_replace(a: Dictionary, b: Dictionary) -> bool:
	var filled := inherited(b)
	return filled.size() >= capacity(b) and not filled.has(source(a))


static func seal_value(id: int, lv: int) -> float:
	return Seals.CATALOG[id].levels[lv - 1].to_float()


static func health(role: int, rank: int, legacy := false) -> int:
	var base: int = 84 if legacy and role == Role.PIKE else HP[role]
	return roundi(base * [0.0, 1.0, 1.55, 2.4][rank])


static func reach(role: int, form: int, grade := 0) -> int:
	var tiles: int = profile(role, form, grade).reach
	if role in [Role.WARD, Role.PIKE]:
		return (29 if role == Role.WARD else 43) + (tiles - 3) * 24
	return tiles * 24


static func effect(role: int, form: int, grade := 0) -> String:
	if grade > 0:
		var description := " ".join(profile(role, form, grade).effect)
		description = description.replace("THE POST", "THIS UNIT")
		description = description.replace("PAST TILE 6", "WEST OF MIDFIELD")
		return description.replace("ROAD", "ROW").replace("COLUMN", "GROUP")
	if role == Role.BOW and form == FORM.BASE:
		return "AIM AT THE NEAREST FOE."
	if role == Role.BOW and form == FORM.B2:
		return "RANGE INCREASES TO 120 PX."
	if role == Role.WARD and form == FORM.BASE:
		return "DRAW FOES CLOSE. BREAK 10 ARMOR FOR 3S."
	if role == Role.BELL and form <= FORM.A3:
		return "HEAL NEARBY ALLIES. +%d%% SPEED." % [10, 15, 25][form]
	var info := profile(role, form)
	var text := " ".join(info.effect)
	return text.replace("1.5 TILES", "45 PX").replace("1 TILE", "30 PX").replace("2 TILES", "60 PX")


static func seal_trigger(seal: int) -> String:
	match seal:
		10, 20, 27: return "ON YOUR GROUP'S RING"
		16: return "FIRST FOE WEST OF MIDFIELD"
		22: return "FIRST ALLY DAMAGED"
		23: return "WHILE YOUR GROUP RINGS"
		25: return "WHEN YOUR GROUP'S RING ENDS"
	return Seals.CATALOG[seal].trigger


static func seal_info(seal: int, level: int) -> String:
	var mark: Dictionary = Seals.CATALOG[seal]
	var amount: String = mark.levels[level - 1]
	match seal:
		10: return "RING / BLOCK ONE NORMAL HIT FOR " + amount
		11: return "ONCE A CHAPTER / " + amount + " KILLS HEAL TEAM 10 HP"
		16: return "FIRST FOE WEST OF MID / +48 PX +" + amount + " HIT FOR 4S"
		22: return "FIRST ALLY HIT / HEAL 10 HP AND +" + amount + " SPEED 4S"
	var text := " ".join(mark.effect).replace("@", amount).replace("ANOTHER POST", "AN ALLY")
	text = text.replace("ROAD ENTRANCE", "EAST EDGE").replace("THE ENTRANCE", "THE EAST EDGE")
	return text.replace("ROAD", "ROW")


static func seal_name(unit: Dictionary) -> String:
	if unit.seal < 0:
		return "EMPTY IMPRINT"
	return Seals.CATALOG[unit.seal].name + " " + LEVELS[unit.level]
