extends RefCounted
## The shop owns an independent shuffle bag. Only committed restocks draw offers.
const Catalog := preload("res://ui/item_catalog.gd")
const PRICE := 1
const PERIOD := 2

var offers: Array[int] = []
var bag: Array[int] = []
var rng := RandomNumberGenerator.new()


func _init(run_seed := -1) -> void:
	if run_seed < 0:
		rng.randomize()
	else:
		rng.seed = run_seed ^ 0x57B9
	refresh({})


func _refill() -> void:
	bag.assign(range(Catalog.CATALOG.size()))
	for i in range(bag.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var temp := bag[i]
		bag[i] = bag[j]
		bag[j] = temp


func refresh(owned: Dictionary) -> void:
	var prior := offers.duplicate()
	offers.clear()
	while offers.size() < Catalog.OFFERS:
		if bag.is_empty():
			_refill()
		var id: int = bag.pop_back()
		if not owned.has(id) and id not in offers and id not in prior:
			offers.append(id)


func snapshot() -> Dictionary:
	return {"offers": offers.duplicate(), "bag": bag.duplicate(), "stream": rng.state}


func restore(data: Dictionary) -> void:
	offers.assign(data.offers)
	bag.assign(data.bag)
	rng.state = data.stream
