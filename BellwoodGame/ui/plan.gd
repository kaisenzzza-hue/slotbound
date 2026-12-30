extends RefCounted
## Input-independent planning decisions and the available controls for each state.

enum Dialog { NONE, RETIRE, RESET, REVIEW, READY, FORECAST, REPORT, PROMOTE, SHOP, RANK, STATS }

const Formation := preload("res://game/formation.gd")
const Wave := preload("res://game/wave.gd")
const Book := preload("res://game/wave_book.gd")
const Field := preload("res://ui/field_layout.gd")
const Gear := preload("res://ui/item_catalog.gd")
const CARD_COUNT := Formation.Roster.MAIN_CLASSES
const FIRST_SLOT := CARD_COUNT
const UNDO := FIRST_SLOT + Formation.SIZE
const RESET := UNDO + 1
const RETIRE := RESET + 1
const PRIMARY := RETIRE + 1
const BACK := PRIMARY + 1
const ACCEPT := BACK + 1
const FORECAST := ACCEPT + 1
const SPEED := FORECAST + 1
const PAUSE := SPEED + 1
const FIRST_COLUMN := PAUSE + 1
const RING := FIRST_COLUMN + 3
const REPORT := RING + 1
const PATH_A := REPORT + 1
const PATH_B := PATH_A + 1
const SWAP := PATH_B + 1
const RANK := SWAP + 1
const RECAP := RANK + 1
const UNIT := RECAP + 1
const SHOP := UNIT + 1
const ROAD := SHOP + 1
const CLOSE_SHEET := ROAD + 1
const PAGE_PARTY := CLOSE_SHEET + 1
const PREV_STOCK := PAGE_PARTY + 1
const NEXT_STOCK := PREV_STOCK + 1
const FIRST_ITEM := NEXT_STOCK + 1
const FIRST_STOCK := FIRST_ITEM + Gear.OFFERS
const FIRST_MEMBER := FIRST_STOCK + Gear.OFFERS
const MEMBERS := 5
const END := FIRST_MEMBER + MEMBERS
const BUTTONS := [
	# Undo, Home, Retire, Review, Back and Confirm.
	Rect2i(581, 1, 57, 23), Rect2i(601, 56, 39, 37), Rect2i(18, 201, 147, 28),
	Rect2i(461, 303, 132, 38), Rect2i(144, 267, 165, 30), Rect2i(331, 267, 165, 30),
	# Forecast ribbon, speed, pause, columns (entry to gate), bell and report.
	Rect2i(328, 36, 158, 26), Rect2i(517, 1, 56, 23), Rect2i(581, 1, 57, 23),
	Rect2i(117, 309, 50, 34), Rect2i(65, 309, 50, 34), Rect2i(13, 309, 50, 34),
	Rect2i(461, 303, 132, 38), Rect2i(461, 303, 132, 38),
	# Promotion cards, swap, then the five lower map tabs.
	Rect2i(85, 79, 230, 137), Rect2i(325, 79, 230, 137), Rect2i(237, 304, 166, 29),
	Rect2i(601, 97, 39, 37), Rect2i(601, 138, 39, 37), Rect2i(601, 180, 39, 37),
	Rect2i(601, 220, 39, 37), Rect2i(601, 260, 39, 37),
	Rect2i(14, 16, 155, 30), Rect2i(18, 47, 147, 27),
	Rect2i(236, 270, 65, 21), Rect2i(515, 270, 65, 21),
]

var model := Formation.new()
var dialog := Dialog.NONE
var offer := -1
var origin := -1
var notice := ""
var focus := -1
var keyboard := false
var bell_choice := -1
var destination := -1
var promotion := -1
var inspected := -1
var party_page := 0
var rank_role := 0
var stock_page := 0
var item := 0


static func rect(action: int) -> Rect2i:
	# One set of bounds for painting, pointer gestures and directional focus.
	if action < 0:
		return Rect2i()
	if action < FIRST_SLOT:
		return Rect2i(21, 71 + 27 * action, 142, 26)
	if action < UNDO:
		return Field.slot(action - FIRST_SLOT)
	if action < FIRST_ITEM:
		return BUTTONS[action - UNDO]
	return _row_rect(action)


static func _row_rect(action: int) -> Rect2i:
	if action < FIRST_STOCK:
		return Rect2i(222 + (action - FIRST_ITEM) * 46, 300, 44, 44)
	if action < FIRST_MEMBER:
		return Rect2i([251, 309, 367, 453, 511][action - FIRST_STOCK], 184, 52, 72)
	return Rect2i(21, 77 + 32 * (action - FIRST_MEMBER), 142, 31) if action < END else Rect2i()


static func is_slot(action: int) -> bool:
	return action >= FIRST_SLOT and action < UNDO


func selecting() -> bool:
	return offer >= 0 or origin >= 0


func role_in_hand() -> int:
	if origin >= 0:
		return model.unit_at(origin).role
	return offer


func form_in_hand() -> int:
	return model.unit_at(origin).form if origin >= 0 else Formation.Roster.Form.BASE


func sheet() -> int:
	return origin if model.wave == null else inspected


func party() -> Array[int]:
	var indices: Array[int] = []
	for i in Formation.FIELD_SIZE:
		if not model.unit_at(i).is_empty():
			indices.append(i)
	return indices


func available(action: int) -> bool:
	if action < 0 or action >= END:
		return false
	if dialog == Dialog.PROMOTE:
		return _promotion_control(action)
	if dialog == Dialog.SHOP:
		return _shop_control(action)
	if dialog != Dialog.NONE:
		return action == BACK or action == ACCEPT
	if action in [RANK, RECAP, SHOP, ROAD, RESET] or (action >= FIRST_ITEM and action < FIRST_STOCK):
		return true
	return _road_control(action)


func _shop_control(action: int) -> bool:
	if action == UNIT:
		return _road_control(action)
	return action in [RESET, RANK, RECAP, ROAD, PREV_STOCK, NEXT_STOCK] or (
		action >= FIRST_ITEM and action < FIRST_MEMBER)


func _road_control(action: int) -> bool:
	if action == CLOSE_SHEET:
		return sheet() >= 0
	if action == UNIT:
		return model.bench_count() > 0 or not party().is_empty()
	if model.wave != null:
		return _wave_control(action)
	if action in [RETIRE, UNDO]:
		return origin >= 0 if action == RETIRE else model.can_undo()
	if action < FIRST_SLOT:
		return origin < 0
	return is_slot(action) or action in [PRIMARY, FORECAST]


func _promotion_control(action: int) -> bool:
	match action:
		BACK:
			return true
		SWAP:
			return origin >= 0
		PATH_A, PATH_B:
			return model.unit_at(destination).rank == 1
		ACCEPT:
			return promotion >= 0 and model.can_merge(origin, destination, offer)
	return false


func _wave_control(action: int) -> bool:
	if is_slot(action):
		return not model.unit_at(action - FIRST_SLOT).is_empty()
	if action == PAGE_PARTY or action >= FIRST_MEMBER:
		var count := party().size()
		var index := party_page * MEMBERS + action - FIRST_MEMBER
		return inspected < 0 and (count > MEMBERS if action == PAGE_PARTY else index < count)
	if model.wave.finished():
		return action == REPORT
	if action in [PAUSE, SPEED]:
		return true
	if model.wave.state != Wave.State.RUNNING or action < FIRST_COLUMN or action > RING:
		return false
	var column := bell_choice if action == RING else action - FIRST_COLUMN
	return model.wave.combat.can_ring(column)


func controls() -> Array[int]:
	var ids: Array[int] = []
	for action in END:
		if available(action):
			ids.append(action)
	return ids


func hit(point: Vector2) -> int:
	for action in controls():
		if Rect2(rect(action)).has_point(point):
			return action
	return -1


func _clear_selection() -> void:
	origin = -1
	inspected = -1
	party_page = 0
	offer = -1
	destination = -1
	promotion = -1
	notice = ""


func _choose(role: int) -> void:
	var deselect := role == offer
	_clear_selection()
	if deselect:
		return
	if model.supplies < Formation.COST:
		notice = "NEED 2 SUPPLIES. RETIRE OR UNDO."
	else:
		offer = role


func _place(index: int) -> void:
	var occupant := model.unit_at(index)
	if model.can_merge(origin, index, offer):
		dialog = Dialog.PROMOTE
		destination = index
		promotion = occupant.form + 1 if occupant.rank == 2 else -1
	elif offer >= 0:
		var result := model.recruit(offer, index)
		if result == Formation.Result.OCCUPIED:
			notice = "OCCUPIED. PICK AN EMPTY SPACE."
		elif result == Formation.Result.OK:
			_clear_selection()
		else:
			notice = "CANNOT RECRUIT HERE."
	elif origin >= 0:
		if origin != index:
			model.relocate(origin, index)
		_clear_selection()
	elif not occupant.is_empty():
		origin = index
		notice = ""
	else:
		notice = "PICK A CLASS OR AN EXISTING UNIT."


func _promote(action: int) -> void:
	match action:
		PATH_A, PATH_B:
			promotion = Formation.Roster.Form.A2 if action == PATH_A else Formation.Roster.Form.B2
			return
		BACK:
			destination = -1
			promotion = -1
			dialog = Dialog.NONE
			return
		SWAP:
			model.relocate(origin, destination)
		ACCEPT:
			model.merge(origin, destination, promotion, offer)
	_clear_selection()
	dialog = Dialog.NONE


func _modal(action: int) -> void:
	if action == BACK:
		if dialog == Dialog.READY:
			model.reopen()
		dialog = Dialog.NONE
		return
	match dialog:
		Dialog.RANK:
			rank_role = (rank_role + 1) % CARD_COUNT
			return
		Dialog.STATS:
			if model.wave.finished():
				dialog = Dialog.REPORT
			else:
				model.wave.toggle_pause()
				dialog = Dialog.NONE
			return
		Dialog.RESET:
			model.reset()
			bell_choice = -1
		Dialog.FORECAST:
			dialog = Dialog.REVIEW
			_clear_selection()
			return
		Dialog.RETIRE:
			model.retire(origin)
		Dialog.REVIEW:
			dialog = Dialog.READY
			model.confirm()
			return
		Dialog.READY:
			bell_choice = -1
			model.start_wave()
		Dialog.REPORT:
			bell_choice = -1
			if model.wave.state == Wave.State.DEFEAT or model.wave_number == Book.LAST:
				model.reset()
			else:
				model.next_wave()
	_clear_selection()
	dialog = Dialog.NONE


func activate(action: int) -> void:
	if not available(action):
		return
	if dialog == Dialog.PROMOTE:
		_promote(action)
	elif dialog == Dialog.SHOP:
		_stock_action(action)
	elif dialog != Dialog.NONE:
		_modal(action)
	elif action >= RANK:
		_tab(action)
	elif action == RESET:
		dialog = Dialog.RESET
	elif action == FORECAST:
		dialog = Dialog.FORECAST
	elif model.wave != null:
		_wave_action(action)
	elif action < FIRST_SLOT:
		_choose(action)
	elif is_slot(action):
		_place(action - FIRST_SLOT)
	elif action == UNDO:
		model.undo()
		_clear_selection()
	elif action == RETIRE:
		dialog = Dialog.RETIRE
	elif action == PRIMARY:
		if selecting():
			_clear_selection()
		else:
			notice = ""
			dialog = Dialog.REVIEW


func _tab(action: int) -> void:
	match action:
		ROAD, CLOSE_SHEET:
			if model.wave == null:
				_clear_selection()
			else:
				inspected = -1
		SHOP:
			dialog = Dialog.SHOP
		RANK:
			var index := sheet()
			rank_role = model.unit_at(index).role if index >= 0 else maxi(offer, 0)
			dialog = Dialog.RANK
		RECAP:
			dialog = Dialog.FORECAST if model.wave == null else Dialog.STATS
		UNIT:
			if sheet() >= 0:
				_tab(CLOSE_SHEET)
				return
			for i in Formation.SIZE:
				if not model.unit_at(i).is_empty():
					if model.wave == null:
						_clear_selection()
						origin = i
					else:
						inspected = i
					break
		PAGE_PARTY:
			party_page = 1 - party_page
		_:
			if action >= FIRST_MEMBER:
				inspected = party()[party_page * MEMBERS + action - FIRST_MEMBER]
			else:
				dialog = Dialog.SHOP
				_stock_action(action)


func _stock_action(action: int) -> void:
	if action == ROAD:
		dialog = Dialog.NONE
	elif action == RESET:
		dialog = Dialog.RESET
	elif action in [UNIT, RANK, RECAP]:
		dialog = Dialog.NONE
		if action != UNIT or sheet() < 0:
			_tab(action)
	elif action in [PREV_STOCK, NEXT_STOCK]:
		var count := ceili(float(Gear.CATALOG.size()) / Gear.OFFERS)
		stock_page = posmod(stock_page + (1 if action == NEXT_STOCK else -1), count)
		item = Gear.stock_start(stock_page)
	elif action >= FIRST_STOCK:
		item = Gear.stock_start(stock_page) + action - FIRST_STOCK
	else:
		stock_page = 0
		item = action - FIRST_ITEM


func cancel() -> void:
	if dialog == Dialog.SHOP:
		activate(ROAD)
	elif dialog != Dialog.NONE:
		activate(BACK)
	elif model.wave != null:
		activate(REPORT if model.wave.finished() else PAUSE)
	else:
		_clear_selection()


func _wave_action(action: int) -> void:
	if is_slot(action):
		var index := action - FIRST_SLOT
		inspected = index if inspected != index else -1
		return
	match action:
		REPORT:
			dialog = Dialog.REPORT
		SPEED:
			model.wave.toggle_speed()
		PAUSE:
			model.wave.toggle_pause()
		RING:
			if model.wave.ring(bell_choice):
				bell_choice = -1
		_:
			var column := action - FIRST_COLUMN
			bell_choice = -1 if column == bell_choice else column


func advance(seconds: float) -> void:
	if dialog != Dialog.NONE or model.wave == null or model.wave.state != Wave.State.RUNNING:
		return
	model.wave.advance(seconds)
	if model.wave.finished():
		dialog = Dialog.REPORT


func begin_drag(source: int) -> bool:
	if dialog != Dialog.NONE or model.wave != null:
		return false
	if source >= 0 and source < FIRST_SLOT:
		_clear_selection()
		_choose(source)
		return offer >= 0
	if is_slot(source) and not model.unit_at(source - FIRST_SLOT).is_empty():
		_clear_selection()
		origin = source - FIRST_SLOT
		return true
	return false
