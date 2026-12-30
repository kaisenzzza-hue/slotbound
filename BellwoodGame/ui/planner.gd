extends Control
## Mouse and emulated single-touch share one press/release path. Keyboard and
## controller navigation dispatch exactly the same actions to the session.

const Plan := preload("res://ui/plan.gd")
const Board := preload("res://ui/board.gd")
const March := preload("res://ui/march.gd")
const Wave := preload("res://game/wave.gd")
const DRAG_DISTANCE := 5.0

var session := Plan.new()
var _pressed := -1
var _start := Vector2.ZERO
var _dragging := false
var _moved := false

@onready var _board: Board = $Display
@onready var _march: March = $March
@onready var _ghost: Sprite2D = $DraggedUnit


func _ready() -> void:
	mouse_exited.connect(_mouse_left)
	get_window().focus_exited.connect(_lost_focus)
	_march.session = session
	_board.present(session)


func _refresh() -> void:
	_board.queue_redraw()
	_march.queue_redraw()


func _physics_process(delta: float) -> void:
	var wave := session.model.wave
	if wave == null or wave.state != Wave.State.RUNNING or session.dialog != Plan.Dialog.NONE:
		return
	var before := wave.tick
	session.advance(delta)
	_march.queue_redraw()
	if wave.finished():
		_end_gesture()
		session.focus = Plan.BACK if session.keyboard else -1
	elif session.keyboard and not session.available(session.focus):
		session.focus = Plan.PAUSE
	# Redraw the text layer at tenths of a second, and immediately on resolution.
	if wave.finished() or floori(before / 6.0) != floori(wave.tick / 6.0):
		_board.queue_redraw()


func _mouse_left() -> void:
	_ghost.hide()
	if not session.keyboard:
		_focus(-1)


func _lost_focus() -> void:
	if _dragging:
		session.cancel()
	if session.model.wave != null and session.model.wave.state == Wave.State.RUNNING:
		session.model.wave.toggle_pause()
	_end_gesture()
	_refresh()


func _focus(action: int) -> void:
	if action != session.focus:
		if session.offer >= 0 and Plan.is_slot(action):
			session.notice = ""
		session.focus = action
		_board.queue_redraw()


func _end_gesture() -> void:
	_ghost.hide()
	_pressed = -1
	_dragging = false
	_moved = false


func _pointer_motion(point: Vector2) -> void:
	if session.keyboard:
		session.keyboard = false
		_board.queue_redraw()
	var departed := _pressed >= 0 and not Rect2(Plan.rect(_pressed)).has_point(point)
	if departed and not _moved and point.distance_to(_start) >= DRAG_DISTANCE:
		_moved = true
		_dragging = session.begin_drag(_pressed)
		_board.queue_redraw()
	_focus(session.hit(point))
	if _dragging:
		# Empty slots draw a snapped preview of their own.
		var snap := Plan.is_slot(session.focus)
		if snap:
			snap = session.model.unit_at(session.focus - Plan.FIRST_SLOT).is_empty()
		_ghost.visible = not snap and Rect2(Vector2.ZERO, size).has_point(point)
		_ghost.region_rect = Rect2(session.role_in_hand() * 32, session.form_in_hand() * 32, 32, 32)
		_ghost.position = point.round() + Vector2(0, -18)


func _release(point: Vector2) -> void:
	var dest := session.hit(point)
	var source := _pressed
	var drop := _dragging
	if not _moved and source >= 0 and Plan.is_slot(dest) and dest != source:
		drop = session.begin_drag(source)
	_end_gesture()
	if drop:
		if Plan.is_slot(dest) and dest != source:
			session.activate(dest)
		else:
			session.cancel()
	elif dest >= 0 and dest == source:
		session.activate(dest)
	session.focus = session.hit(point)
	_refresh()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_pointer_motion(event.position)
	elif event is InputEventMouseButton:
		session.keyboard = false
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			_end_gesture()
			session.cancel()
			session.focus = session.hit(event.position)
			_refresh()
			accept_event()
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_start = event.position
				_pressed = session.hit(_start)
				_dragging = false
				_moved = false
				_focus(_pressed)
				_board.queue_redraw()
			else:
				_release(event.position)
			accept_event()


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey or event is InputEventJoypadButton):
		return
	if not event.is_pressed() or event.is_echo() or _pressed >= 0:
		return
	if _navigate(event):
		session.keyboard = true
		_refresh()
		get_viewport().set_input_as_handled()


func _navigate(event: InputEvent) -> bool:
	if event.is_action_pressed("ui_cancel"):
		session.cancel()
		_retarget()
	elif event.is_action_pressed("ui_accept"):
		if session.available(session.focus):
			_activate(session.focus)
		else:
			_focus(session.controls()[0])
	elif event.is_action_pressed("ui_focus_prev"):
		_cycle(-1)
	elif event.is_action_pressed("ui_focus_next"):
		_cycle(1)
	elif event.is_action_pressed("ui_left"):
		_step(Vector2.LEFT)
	elif event.is_action_pressed("ui_right"):
		_step(Vector2.RIGHT)
	elif event.is_action_pressed("ui_up"):
		_step(Vector2.UP)
	elif event.is_action_pressed("ui_down"):
		_step(Vector2.DOWN)
	elif event is InputEventKey and session.dialog == Plan.Dialog.PROMOTE:
		if event.keycode not in [KEY_1, KEY_2]:
			return false
		_activate(Plan.PATH_A if event.keycode == KEY_1 else Plan.PATH_B)
	elif event is InputEventKey and session.dialog == Plan.Dialog.NONE:
		return _shortcut(event.keycode)
	else:
		return false
	return true


func _shortcut(key: Key) -> bool:
	if session.model.wave != null:
		return _wave_shortcut(key)
	match key:
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6:
			_activate(key - KEY_1)
		KEY_Z:
			_activate(Plan.UNDO)
		KEY_F:
			_activate(Plan.FORECAST)
		KEY_R:
			if session.selecting():
				session.cancel()
			_activate(Plan.PRIMARY)
		_:
			return false
	return true


func _wave_shortcut(key: Key) -> bool:
	match key:
		KEY_P:
			_activate(Plan.PAUSE)
		KEY_X:
			_activate(Plan.SPEED)
		KEY_1, KEY_2, KEY_3:
			_activate(Plan.FIRST_COLUMN + key - KEY_1)
		KEY_B:
			_activate(Plan.RING)
		KEY_R:
			_activate(Plan.REPORT)
		_:
			return false
	return true


func _retarget() -> void:
	if session.dialog == Plan.Dialog.SHOP:
		if not session.available(session.focus):
			_focus(Plan.ROAD)
	elif session.dialog == Plan.Dialog.PROMOTE:
		_focus(Plan.PATH_A if session.promotion < 0 else Plan.ACCEPT)
	elif session.dialog != Plan.Dialog.NONE:
		_focus(Plan.BACK)
	elif session.model.wave != null:
		if not session.available(session.focus):
			_focus(Plan.REPORT if session.model.wave.finished() else Plan.PAUSE)
	elif not session.available(session.focus):
		_focus(Plan.PRIMARY)


func _activate(action: int) -> void:
	if action >= 0 and action < Plan.FIRST_SLOT and session.origin >= 0:
		session.cancel()
	if not session.available(action):
		return
	session.activate(action)
	_retarget()
	if action >= Plan.FIRST_SLOT or session.offer < 0:
		return
	# Offer the center posts first. Any other valid space remains selectable.
	for i in [1, 4, 7, 0, 2, 3, 5, 6, 8, 9, 10, 11]:
		if session.model.unit_at(i).is_empty():
			_focus(Plan.FIRST_SLOT + i)
			return
	# A full formation can still purchase a matching base copy in place.
	for i in Plan.Formation.SIZE:
		if session.model.can_merge(-1, i, session.offer):
			_focus(Plan.FIRST_SLOT + i)
			return


func _cycle(delta: int) -> void:
	var actions := session.controls()
	var index := actions.find(session.focus)
	if index == -1:
		_focus(actions[0] if delta > 0 else actions[-1])
	else:
		_focus(actions[posmod(index + delta, actions.size())])


func _step(direction: Vector2) -> void:
	var actions := session.controls()
	if not session.available(session.focus):
		_focus(actions[0])
		return
	var here := Vector2(Plan.rect(session.focus).get_center())
	var best := INF
	var next := session.focus
	for action in actions:
		var offset := Vector2(Plan.rect(action).get_center()) - here
		var distance := offset.dot(direction)
		if distance <= 0:
			continue
		# Prefer a straight line of posts before crossing between panels.
		var score := distance + absf(offset.cross(direction)) * 2.0
		if score < best:
			best = score
			next = action
	_focus(next)
