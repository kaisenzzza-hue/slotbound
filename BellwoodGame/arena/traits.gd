extends "res://game/trait_catalog.gd"
## Keys are slot 0..2. Values are [Preview T number, zero-based choice].
enum Id {
	EDGEWISE = 1, OAK, QUILL, DAWN, EMBER, STAY, RATION, CACHE, PURSE, NOTCH,
	BRIAR, COPPER, GALE, HOT, RAMPART, PATIENT, CHAIRS, MOSS, UNIQUE, WATCH,
	CLOCK, CLEAR, SCENT, TWIN, ROOT, ECHO, WIDE, SOLSTICE, FLOOD, CROWN, CRAFTS
}
const FIELDS := {"notches": 30, "chimes": 4, "copper": 8, "copper_paid": 2, "ration": 9999}
const TEXT := {
	2: "BLOCK ONE ORDINARY HIT ON THE TEAM IN THE FIRST @. BOSSES BYPASS IT.",
	3: "GAIN @ ATTACK SPEED.",
	6: "SAVE AN ALLY AT 1 HP FOR @. DEFEAT A FOE IN TIME OR LOSE THEM. ONCE PER RUN. NO BOSSES.",
	7: "WHEN ABSORBED OR MERGED, GIVE THE SURVIVOR @ PRIMARY HITS AT +25% NEXT FIGHT.",
	9: "BANK @ OF A SHOP MARK. COLLECT AT 100% ON CLEAR. LIMIT ONE PER WAVE.",
	14: "DEAL @ BASIC DAMAGE. LOSE 24 PX REACH AFTER GEAR, MINIMUM 27 PX.",
	15: "DEAL @ BASIC DAMAGE WHILE TOTAL PARTY HP IS AT OR BELOW 30%.",
	17: "GAIN @ BASIC DAMAGE PER MISSING ALLY IN YOUR STARTING ROW. MAX TWO.",
	18: "AFTER @ DIRECT KILLS THIS WAVE, HEAL THE MOST INJURED ALLY FOR 10% MAX HP ONCE.",
	19: "GAIN @ BASIC DAMAGE AND 24 PX REACH AS THE ONLY ALLY OF THIS BASE CLASS.",
	20: "PRIORITIZE FOES WEST OF X 330 IN REACH. DEAL @ BASIC DAMAGE TO THEM.",
	21: "REDUCE FORM COOLDOWNS BY @. PASSIVE FORMS SHORTEN EVERY FIFTH SHOT DELAY INSTEAD.",
	22: "GAIN @ BASIC DAMAGE FOR EACH FULL RING IN YOUR GROUP WITH NO ALLY DOWN. MAX FOUR.",
	23: "TARGET LOWEST HP IN REACH. TIES FAVOR THE WESTMOST FOE. GATE WATCH FILTERS FIRST.",
	25: "GAIN 48 PX REACH AND 12% BASIC DAMAGE. NO CROSS-ROW REACH FROM THE BELL.",
	27: "RESERVE A VACANCY IN YOUR STARTING ROW FOR @ BASIC DAMAGE AND 15 ARMOR PIERCE.",
	28: "ABOVE 50% TEAM HP GAIN 20% BASIC DAMAGE. OTHERWISE GAIN 48 PX REACH AND 25% SPEED.",
	29: "GAIN @ BASIC DAMAGE WITH FOUR OR MORE LIVE FOES IN THE TARGET ROW.",
	31: "EQUIP ALL SIX BASIC BOOKS. THEIR NORMAL CONDITIONS APPLY. SPECIALIST LIMITS REMAIN."
}
const TRIGGERS := {
	6: "LETHAL ORDINARY HIT", 15: "TEAM HP AT 30% OR LESS", 20: "FOE WEST OF X 330",
	22: "FULL CLEAN BELL RING", 29: "CROWDED ROW"
}


static func effect(id: int, index: int) -> String:
	var card: Dictionary = CATALOG[id - 1]
	var text: String = TEXT.get(id, " ".join(card.effect))
	return text.replace("@", card.values[index])


static func number(id: int, index: int) -> int:
	return CATALOG[id - 1].values[index].to_int()


static func values(unit: Dictionary) -> Dictionary:
	var result := {}
	for pair in unit.get("traits", {}).values():
		result[pair[0]] = number(pair[0], pair[1])
	return result


static func reason(unit: Dictionary, slot: int, id: int, index: int, promoting := false) -> String:
	if unit.is_empty() or slot < 0 or slot > 2 or id <= 0 or id > CATALOG.size():
		return "INVALID TRAIT"
	var card: Dictionary = CATALOG[id - 1]
	if index < 0 or index >= card.values.size():
		return "INVALID VALUE"
	if slot >= unit.rank + int(promoting):
		return "REQUIRES RANK %d" % (slot + 1)
	if unit.get("traits", {}).has(slot):
		return "SLOT FILLED"
	if values(unit).has(id):
		return "ALREADY ON THIS UNIT"
	return _eligibility(unit, slot, card)


static func _eligibility(unit: Dictionary, slot: int, card: Dictionary) -> String:
	if card.limited and unit.get("grade", 0) > 2:
		return "NORMAL TO RARE UNITS ONLY"
	if card.source == "RECRUIT" and slot != 0:
		return "FIRST SLOT ONLY"
	if card.source == "PROMOTION" and slot == 0:
		return "PROMOTION SLOTS ONLY"
	return ""


static func bind(unit: Dictionary, slot: int, id: int, index: int) -> void:
	if not unit.has("traits"):
		unit.traits = {}
	unit.traits[slot] = [id, index]


static func valid(unit: Dictionary) -> bool:
	var slots = unit.get("traits", {})
	if not slots is Dictionary or slots.size() > 3:
		return false
	var check := {"rank": unit.rank, "grade": unit.get("grade", 0)}
	for slot in slots:
		var pair = slots[slot]
		if not slot is int or not pair is Array or pair.size() != 2 or not (
				pair[0] is int and pair[1] is int):
			return false
		if reason(check, slot, pair[0], pair[1]) != "":
			return false
		bind(check, slot, pair[0], pair[1])
	for field in FIELDS:
		var n = unit.get(field, 0)
		if not n is int or n < 0 or n > FIELDS[field]:
			return false
	return true


static func valid_bank(bank: Variant) -> bool:
	if not bank is Dictionary:
		return false
	for key in bank:
		if key in ["saved", "claimed"]:
			if not bank[key] is bool:
				return false
		elif key in ["cache", "seed"]:
			var limit := 5 if key == "cache" else 100
			if not bank[key] is int or bank[key] < 0 or bank[key] > limit:
				return false
		else:
			return false
	return true


static func consume(bank: Dictionary, donor: Dictionary, survivor: Dictionary) -> String:
	var v := values(donor)
	if v.has(Id.RATION):
		survivor.ration = survivor.get("ration", 0) + v[Id.RATION]
		return "TRAIL RATION / %d BONUS SHOTS" % survivor.ration
	if v.has(Id.CACHE) and not bank.get("claimed", false):
		bank.claimed = true
		bank.cache = v[Id.CACHE]
		return "AMBER CACHE / +%d ON CLEAR" % bank.cache
	if v.has(Id.PURSE):
		bank.seed = mini(100, bank.get("seed", 0) + v[Id.PURSE])
		return "SEED PURSE / %d%% OF A MARK" % bank.seed
	return ""
