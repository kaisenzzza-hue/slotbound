extends SceneTree
## Standalone regression checks. This script is not loaded by the main scene.

const Formation := preload("res://game/formation.gd")
const Plan := preload("res://ui/plan.gd")
const OKAY := Formation.Result.OK

var _failures := 0
var _events := 0
var _payload: Dictionary = {}


func _initialize() -> void:
	_hiring()
	_positions()
	_retirement()
	_confirmation()
	_choices()
	_controls()
	if _failures == 0:
		print("Formation checks passed.")
	quit(0 if _failures == 0 else 1)


func _check(condition: bool, reason: String) -> void:
	if not condition:
		_failures += 1
		push_error(reason)


func _hiring() -> void:
	var board := Formation.new()
	_check(board.supplies == 6 and not board.can_undo(), "Fresh budget and history")
	for role in 6:
		_check(board.recruit(role, 0) == OKAY, "All six classes must be available")
		var unit := board.unit_at(0)
		_check(unit.role == role and unit.rank == 1 and unit.grade == 0, "Base profile")
		_check(board.undo() == OKAY, "Undo hiring")
	_check(board.recruit(-1, 0) == Formation.Result.INVALID, "Negative role")
	_check(board.recruit(6, 0) == Formation.Result.INVALID, "Special is not a recruit")
	_check(board.recruit(0, -1) == Formation.Result.INVALID, "Negative position")
	_check(board.recruit(0, 12) == Formation.Result.INVALID, "Beyond bench")
	_check(not board.can_undo(), "Rejected actions never enter history")
	_check(board.recruit(0, 1) == OKAY, "Bow")
	_check(board.recruit(1, 1) == Formation.Result.OCCUPIED, "Protect existing unit")
	_check(board.supplies == 4 and board.unit_at(1).id == 1, "Exactly one payment")
	_check(board.recruit(2, 4) == OKAY and board.recruit(1, 7) == OKAY, "Ward and Pike")
	_check(board.recruit(0, 9) == Formation.Result.NO_SUPPLIES, "No overdraft")
	_check(board.open_roads().is_empty() and board.supplies == 0, "Covered opening")
	_check(board.undo() == OKAY and board.unit_at(7).is_empty(), "Undo skips rejection")


func _positions() -> void:
	var board := Formation.new()
	_check(Formation.reach_tiles(0, 0) == Vector2i(0, 7), "West clipped")
	_check(Formation.reach_tiles(0, 1) == Vector2i(2, 10), "Central Bow")
	_check(Formation.reach_tiles(0, 2) == Vector2i(5, 12), "East clipped")
	_check(Formation.reach_tiles(0, 9) == Vector2i(-1, -1), "Bench has no range")
	for i in 3:
		_check(board.recruit(0, 9 + i) == OKAY, "Three identical recruits on bench")
	_check(board.open_roads().size() == 3 and board.bench_count() == 3, "Inactive bench")
	_check(board.relocate(9, 6) == OKAY and board.road_count(2) == 1, "Deploy from bench")
	_check(board.relocate(6, 10) == OKAY, "Swap with bench")
	_check(board.unit_at(6).id == 2 and board.unit_at(10).id == 1, "Preserve identities")
	_check(board.relocate(6, 6) == Formation.Result.INVALID, "Reject self move")
	_check(board.relocate(1, 6) == Formation.Result.EMPTY, "Reject empty source")
	_check(board.relocate(6, -1) == Formation.Result.INVALID, "Reject invalid destination")
	_check(board.undo() == OKAY and board.unit_at(6).id == 1, "Restore previous positions")
	_check(board.supplies == 0, "Moves are free")


func _retirement() -> void:
	var board := Formation.new()
	board.recruit(2, 11)
	_check(board.retire(11) == OKAY and board.supplies == 6, "Refund purchase")
	_check(board.retire(11) == Formation.Result.EMPTY, "Block second refund")
	_check(board.undo() == OKAY and board.supplies == 4, "Undo refund")
	_check(board.unit_at(11).id == 1, "Restore exact recruit")
	board.reset()
	_check(board.unit_at(11).is_empty() and board.supplies == 6, "Reset")
	_check(board.undo() == Formation.Result.NO_HISTORY, "No cross-reset undo")


func _remember_deployment(data: Dictionary) -> void:
	_events += 1
	_payload = data


func _confirmation() -> void:
	var board := Formation.new()
	board.formation_confirmed.connect(_remember_deployment)
	board.recruit(1, 5)
	board.recruit(5, 10)
	_check(board.confirm() == OKAY and _events == 1, "Allow exposed formation")
	_check(_payload.open_roads.size() == 2, "Include open roads in payload")
	_check(_payload.active.size() == 1 and _payload.bench.size() == 1, "Separate bench")
	_check(_payload.active[0].road == 1 and _payload.active[0].tile == 9, "Map east post")
	_payload.active[0].role = 4
	_check(board.unit_at(5).role == 1, "Event is a detached copy")
	_check(board.confirm() == Formation.Result.LOCKED and _events == 1, "No double fire")
	_check(board.retire(10) == Formation.Result.LOCKED, "Lock retirement")
	_check(board.recruit(3, 0) == Formation.Result.LOCKED, "Lock hiring")
	_check(board.relocate(5, 0) == Formation.Result.LOCKED, "Lock moving")
	_check(board.undo() == Formation.Result.LOCKED, "Lock undo")
	board.reopen()
	_check(board.undo() == OKAY and board.bench_count() == 0, "Edit plan retains history")


func _choices() -> void:
	var plan := Plan.new()
	plan.activate(0)
	plan.cancel()
	_check(plan.model.supplies == 6 and not plan.selecting(), "Cancel without cost")
	_check(plan.begin_drag(1), "Drag a recruit")
	plan.activate(Plan.FIRST_SLOT)
	plan.activate(2)
	plan.activate(Plan.FIRST_SLOT)
	_check(plan.offer == 2 and plan.model.supplies == 4, "Retry after occupied destination")
	plan.cancel()
	plan.activate(Plan.FIRST_SLOT)
	plan.activate(Plan.RETIRE)
	plan.activate(Plan.FIRST_SLOT + 1)
	_check(plan.model.unit_at(1).is_empty(), "Modal blocks the field")
	plan.cancel()
	_check(plan.origin == 0 and plan.model.supplies == 4, "Keep unit")
	plan.activate(Plan.RETIRE)
	plan.activate(Plan.ACCEPT)
	_check(plan.model.supplies == 6 and not plan.selecting(), "Retire and clear hand")
	plan.activate(Plan.UNDO)
	plan.activate(Plan.PRIMARY)
	plan.activate(Plan.ACCEPT)
	_check(plan.dialog == Plan.Dialog.READY and plan.model.locked, "Ready locks the plan")
	_check(plan.model.wave == null, "Confirm and start are distinct")
	plan.cancel()
	_check(plan.dialog == Plan.Dialog.NONE and not plan.model.locked, "Edit after review")
	plan.activate(Plan.RESET)
	plan.cancel()
	_check(plan.model.unit_at(0).id == 1, "Cancel reset to planner")


func _controls() -> void:
	var plan := Plan.new()
	plan.activate(3)
	plan.activate(Plan.FIRST_SLOT)
	plan.activate(Plan.FIRST_SLOT)
	for action in plan.controls():
		var bounds := Plan.rect(action)
		_check(Rect2i(0, 0, 640, 360).encloses(bounds), "Inside canvas")
		_check(plan.hit(Vector2(bounds.get_center())) == action, "Hit agrees with draw")
		for other in plan.controls():
			if other > action:
				_check(not bounds.intersects(Plan.rect(other)), "No target overlap")
	plan.activate(Plan.RETIRE)
	_check(plan.controls().size() == 2, "Only modal choices focusable")
