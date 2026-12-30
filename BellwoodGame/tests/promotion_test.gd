extends SceneTree
## Promotion lifecycle and planner controls, independent of scene rendering.

const Formation := preload("res://game/formation.gd")
const Plan := preload("res://ui/plan.gd")
const FORM := Formation.Roster.Form
const OKAY := Formation.Result.OK
const INVALID := Formation.Result.INVALID
const FIRST := Plan.FIRST_SLOT

var _failures := 0


func _initialize() -> void:
	_paths()
	_rejections()
	_purchase()
	_planner()
	_mastery_dialog()
	_carry_over()
	if _failures == 0:
		print("Promotion checks passed.")
	quit(0 if _failures == 0 else 1)


func _check(condition: bool, reason: String) -> void:
	if not condition:
		_failures += 1
		push_error(reason)


func _pair(board: Formation, role: int, dest: int, form: int) -> void:
	_check(board.recruit(role, dest) == OKAY, "Recruit base")
	_check(board.recruit(role, 11) == OKAY, "Recruit on bench")
	_check(board.merge(11, dest, form) == OKAY, "Merge from bench")


func _paths() -> void:
	for role in Formation.Roster.MAIN_CLASSES:
		for branch in [FORM.A2, FORM.B2]:
			var board := Formation.new()
			board.supplies = 8
			_pair(board, role, 1, branch)
			_pair(board, role, 4, FORM.B2 if branch == FORM.A2 else FORM.A2)
			var before := board.deployment()
			_check(board.merge(4, 1, branch + 1) == OKAY, "Cross-path mastery")
			var unit := board.unit_at(1)
			_check(unit.id == 1 and unit.role == role and unit.grade == 0, "Destination identity")
			_check(unit.form == branch + 1 and unit.rank == 3, "Keep destination branch")
			_check(unit.paid == 8 and board.supplies == 0, "Four paid copies")
			_check(board.unit_at(4).is_empty() and board.road_count(1) == 0, "Remove donor")
			_check(before.active[0].rank == 2, "Old deployment stays detached")
			_check(board.retire(1) == OKAY and board.supplies == 8, "Mastery refund")
			_check(board.undo() == OKAY and board.unit_at(1) == unit, "Undo retirement")
			_check(board.undo() == OKAY and board.deployment() == before, "Undo both branches")
			_check(board.merge(1, 4, board.unit_at(4).form + 1) == OKAY, "Reverse pair")
			_check(board.unit_at(4).id == 3, "Reversing keeps the other recruit")


func _rejections() -> void:
	var board := Formation.new()
	board.supplies = 20
	board.recruit(0, 0)
	board.recruit(0, 1)
	board.recruit(1, 2)
	var before := board.deployment()
	for bad in [[0, 0], [0, 2], [3, 0], [0, 10], [-2, 1], [0, 12]]:
		_check(board.merge(bad[0], bad[1], FORM.A2) == INVALID, "Reject mismatched pair")
	_check(board.merge(0, 1, FORM.A3) == INVALID, "No skipping ranks")
	_check(board.merge(0, 1, FORM.A2, 0) == INVALID, "Cannot hire and consume a donor")
	_check(board.deployment() == before, "No partial mutations")
	board.confirm()
	_check(board.merge(0, 1, FORM.A2) == Formation.Result.LOCKED, "Locked during review")
	board.reopen()
	board.merge(0, 1, FORM.A2)
	board.recruit(0, 0)
	_check(not board.can_merge(0, 1), "Ranks must match")
	board.merge(-1, 0, FORM.A2, 0)
	_check(board.merge(0, 1, FORM.B3) == INVALID, "Cannot change mastery")
	_check(board.merge(0, 1, FORM.A3) == OKAY, "Same-path mastery")
	_pair(board, 0, 3, FORM.B2)
	_pair(board, 0, 4, FORM.A2)
	board.merge(3, 4, FORM.A3)
	_check(not board.can_merge(4, 1), "No fourth rank")
	_check(board.undo() == OKAY and board.unit_at(3).rank == 2, "Rejected edits skip history")


func _purchase() -> void:
	var plan := Plan.new()
	var board := plan.model
	board.supplies = 26
	for slot in Formation.SIZE:
		board.recruit(0, slot)
	var before := board.deployment()
	plan.activate(0)
	plan.activate(FIRST + 9)
	_check(plan.dialog == Plan.Dialog.PROMOTE, "Direct purchase on a full bench")
	_check(not plan.available(Plan.SWAP), "A recruit cannot swap")
	plan.activate(Plan.PATH_A)
	plan.cancel()
	_check(board.deployment() == before, "Cancel without charging")
	plan.activate(FIRST + 9)
	plan.activate(Plan.PATH_B)
	plan.activate(Plan.ACCEPT)
	plan.activate(Plan.ACCEPT)
	_check(board.supplies == 0 and board.unit_at(9).paid == 4, "Charge only once")
	_check(board.unit_at(9).id == 10 and board.bench_count() == 3, "No spare seat")
	_check(not board.can_merge(-1, 0, 0), "No overdraft")
	plan.activate(Plan.UNDO)
	_check(board.deployment() == before, "Undo direct purchase atomically")


func _planner() -> void:
	var plan := Plan.new()
	plan.model.recruit(0, 1)
	plan.model.recruit(0, 4)
	plan.activate(FIRST + 1)
	plan.activate(FIRST + 4)
	_check(plan.dialog == Plan.Dialog.PROMOTE and plan.destination == 4, "Open pair")
	_check(not plan.available(Plan.ACCEPT), "Require path choice")
	plan.activate(Plan.ACCEPT)
	plan.activate(Plan.RESET)
	_check(plan.model.unit_at(4).rank == 1 and plan.origin == 1, "Modal isolates board")
	plan.activate(Plan.SWAP)
	_check(plan.model.unit_at(1).id == 2 and not plan.selecting(), "Swap instead")
	plan.activate(Plan.UNDO)
	_check(plan.begin_drag(FIRST + 1), "Drag existing Bow")
	plan.activate(FIRST + 4)
	plan.activate(Plan.PATH_A)
	plan.activate(Plan.PATH_B)
	_check(plan.promotion == FORM.B2 and plan.available(Plan.ACCEPT), "Switch preview")
	for action in plan.controls():
		var rect := Plan.rect(action)
		_check(plan.hit(Vector2(rect.get_center())) == action, "Overlay hit area")
	plan.activate(Plan.ACCEPT)
	var bow := plan.model.unit_at(4)
	_check(bow.id == 2 and bow.rank == 2 and bow.form == FORM.B2, "Confirm Focus")
	_check(Formation.reach_tiles(0, 4, bow.form) == Vector2i(1, 11), "Promoted range")
	_check(plan.model.open_roads().has("NORTH"), "Exposed source")
	plan.activate(Plan.UNDO)
	_check(plan.model.unit_at(1).id == 1 and plan.model.unit_at(4).id == 2, "Undo exact IDs")


func _mastery_dialog() -> void:
	var plan := Plan.new()
	plan.model.supplies = 8
	_pair(plan.model, 2, 9, FORM.B2)
	_pair(plan.model, 2, 3, FORM.A2)
	plan.activate(FIRST + 9)
	plan.activate(FIRST + 3)
	_check(plan.promotion == FORM.A3 and plan.available(Plan.ACCEPT), "Mastery fixed")
	_check(not plan.available(Plan.PATH_B), "Block changing paths")
	plan.activate(Plan.PATH_B)
	plan.activate(Plan.ACCEPT)
	_check(plan.model.unit_at(3).form == FORM.A3, "Destination mastery in planner")


func _carry_over() -> void:
	var board := Formation.new()
	_pair(board, 0, 1, FORM.B2)
	board.confirm()
	board.start_wave()
	var unit := board.wave.combat.defenders[0]
	_check(unit.form == FORM.B2 and unit.hit == 16 and unit.reach == 5, "Deploy Focus")
	board.wave.advance(20.0)
	_check(board.next_wave() and board.unit_at(1).form == FORM.B2, "Keep form across waves")
	_check(not board.can_undo(), "Cannot undo past deployment")
	board.reset()
	_check(board.unit_at(1).is_empty() and board.supplies == 6, "No mastery after reset")
