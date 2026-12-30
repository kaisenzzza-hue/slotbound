extends SceneTree
## Standalone checks for the playable Road. Never loaded by the main scene.

const Plan := preload("res://ui/plan.gd")
const Field := preload("res://ui/field_layout.gd")
const Wave := preload("res://game/wave.gd")
const Formation := preload("res://game/formation.gd")
const Gear := preload("res://ui/item_catalog.gd")

var _failures := 0


func _initialize() -> void:
	_geometry()
	_planning()
	_during_wave()
	quit(0 if _failures == 0 else 1)


func _check(ok: bool, reason: String) -> void:
	if not ok:
		_failures += 1
		push_error(reason)


func _bounds(plan: Plan) -> void:
	var actions := plan.controls()
	_check(not actions.is_empty(), "Keyboard focus always has a destination")
	for action in actions:
		var box := Plan.rect(action)
		_check(Rect2i(0, 0, 640, 360).encloses(box), "Control fits canvas")
		_check(plan.hit(Vector2(box.get_center())) == action, "Pointer and button agree")
		for other in actions:
			if action < other:
				_check(not box.intersects(Plan.rect(other)), "Active targets must not overlap")


func _geometry() -> void:
	_check(Field.FOREST == Rect2i(218, 32, 380, 260), "Full preview scene")
	_check(Field.tile_x(0) > Field.tile_x(12), "Enemies enter on the right")
	for slot in Formation.FIELD_SIZE:
		var box := Plan.rect(Plan.FIRST_SLOT + slot)
		var center := box.get_center()
		_check(Field.FOREST.encloses(box), "Post stays on map")
		_check(center.x == Field.tile_x(Formation.POST_TILES[slot % 3]), "Attack origin")
		_check(center.y == Field.road_y(floori(slot / 3.0)), "Correct road")


func _planning() -> void:
	var plan := Plan.new()
	_bounds(plan)
	_check(not plan.available(Plan.UNIT), "No fictional party member")
	plan.activate(0)
	plan.activate(Plan.FIRST_SLOT + 1)
	plan.activate(Plan.UNIT)
	_check(plan.sheet() == 1 and not plan.available(0), "Inspect the recruited Bow")
	_bounds(plan)
	var before := plan.model.deployment()
	plan.activate(Plan.RANK)
	plan.activate(Plan.ACCEPT)
	_check(plan.dialog == Plan.Dialog.RANK and plan.rank_role == 1, "Browse branches")
	plan.cancel()
	plan.activate(Plan.FIRST_ITEM + 2)
	_check(plan.dialog == Plan.Dialog.SHOP and plan.item == 2, "Icon opens matching offer")
	_check(not plan.available(Plan.RETIRE), "Shop blocks retirement")
	_bounds(plan)
	plan.activate(Plan.PREV_STOCK)
	plan.activate(Plan.FIRST_STOCK + 4)
	_check(plan.item == Gear.CATALOG.size() - 1, "Last page includes the last item")
	plan.activate(Plan.NEXT_STOCK)
	_check(plan.stock_page == 0 and plan.item == 0, "Wrap shelf")
	plan.activate(Plan.ROAD)
	_check(plan.sheet() == 1 and plan.model.deployment() == before, "Shop preserves selection")
	plan.activate(Plan.CLOSE_SHEET)
	plan.activate(Plan.RECAP)
	_check(plan.dialog == Plan.Dialog.FORECAST, "Forecast before deployment")
	plan.cancel()
	plan.activate(Plan.UNDO)
	_check(plan.model.supplies == 6, "Browsing keeps undo intact")


func _during_wave() -> void:
	var plan := Plan.new()
	plan.model.supplies = 24
	for i in Formation.SIZE:
		plan.model.recruit(i % 6, i)
	plan.activate(Plan.PRIMARY)
	plan.activate(Plan.ACCEPT)
	plan.activate(Plan.ACCEPT)
	var wave := plan.model.wave
	_bounds(plan)
	plan.activate(Plan.PAGE_PARTY)
	plan.activate(Plan.FIRST_MEMBER + 3)
	_check(plan.sheet() == 8, "Second party page uses real post IDs")
	_bounds(plan)
	plan.activate(Plan.CLOSE_SHEET)
	_check(plan.party_page == 1, "Return to same party page")
	plan.activate(Plan.FIRST_COLUMN)
	plan.activate(Plan.SHOP)
	plan.advance(5.0)
	_check(wave.tick == 0 and not plan.available(Plan.RING), "Shop suspends wave and controls")
	plan.cancel()
	plan.activate(Plan.RING)
	_check(wave.combat.bell_column == 0, "Column choice survives inspection")
	plan.activate(Plan.RECAP)
	plan.advance(5.0)
	_check(wave.tick == 0 and plan.dialog == Plan.Dialog.STATS, "Live recap freezes time")
	plan.activate(Plan.ACCEPT)
	_check(wave.state == Wave.State.PAUSED, "Pause from recap")
	plan.activate(Plan.SHOP)
	plan.activate(Plan.ROAD)
	_check(wave.state == Wave.State.PAUSED, "Shop preserves pause")
	plan.activate(Plan.PAUSE)
	plan.advance(30.0)
	_check(plan.dialog == Plan.Dialog.REPORT, "Wave still resolves")
	plan.cancel()
	_bounds(plan)
	plan.activate(Plan.REPORT)
	plan.activate(Plan.ACCEPT)
	_check(plan.model.wave_number == 2 and plan.sheet() == -1, "Back to planning")
