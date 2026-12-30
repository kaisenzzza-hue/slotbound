extends RefCounted
## Shared roster and stock queries. The company commits trades with its planning history.
const Market := preload("res://arena/market.gd")
const Kit := preload("res://arena/equipment.gd")
const Rules := preload("res://arena/rules.gd")
const Battle := preload("res://arena/battle.gd")

var marks := 3
var market: Market
var levels: Dictionary[int, int] = {}
var pouch: Array[int] = []
var units: Array[Dictionary] = []
var battle: Battle


func get_unit(id: int) -> Dictionary:
	for unit in units:
		if unit.id == id:
			return unit
	return {}


func level(id: int) -> int:
	return levels.get(id, 1)


# -1 means unowned, 0 means packed, positive IDs are wearers.
func owner(id: int) -> int:
	if id in pouch:
		return 0
	for unit in units:
		if unit.gear.has(id):
			return unit.id
	return -1


func trade_block(verb: String, id: int, wearer := -1) -> String:
	if battle != null:
		return "PLAN ONLY"
	if not Kit.valid(id):
		return "INVALID ITEM"
	var current := owner(id)
	if verb in ["buy", "upgrade"]:
		return _price_block(verb, current, id)
	if current < 0 or verb == "sell":
		return "NOT OWNED" if current < 0 else ""
	if verb == "remove" and current > 0:
		return "POUCH FULL" if pouch.size() >= Kit.POUCH else ""
	return _equip_block(verb, id, wearer, current)


func _price_block(verb: String, current: int, id: int) -> String:
	if verb == "upgrade":
		if current < 0:
			return "NOT OWNED"
		if level(id) >= Kit.maximum(id):
			return "MAX LEVEL"
	else:
		if current >= 0 or id not in market.offers:
			return "OWNED" if current >= 0 else "OFF SHELF"
		if pouch.size() >= Kit.POUCH:
			return "POUCH FULL"
	return "NEED %d MORE" % (Kit.cost(id) - marks) if marks < Kit.cost(id) else ""


func _equip_block(verb: String, id: int, wearer: int, current: int) -> String:
	var unit := get_unit(wearer)
	if verb != "equip" or unit.is_empty() or current == wearer:
		return "CHOOSE UNIT"
	if not Kit.allowed(id, unit.role) and not Kit.cross_training(id, unit):
		return Rules.NAMES[Kit.CLASSES[id]] + " ONLY"
	return "SLOTS FULL" if unit.gear.size() >= Kit.SLOTS else ""


func can_pack(unit: Dictionary) -> bool:
	return pouch.size() + unit.gear.size() <= Kit.POUCH
