extends RefCounted
## Integer sprite poses pinned at the boots, waist and shoulders.
const M := preload("res://arena/motion.gd")
const R := preload("res://arena/rules.gd").Role
const WINGED := [15, 19, 63, 65, 77]
const SWIMMERS := [2, 38, 41, 43, 47, 51, 64]
const HOPPERS := [4, 5, 6, 12, 17, 21, 28, 42, 44, 52, 53]
# Archer recoil, Pike thrust, Ward slam, high casts for the back line.
const LEAD := [-1, 3, 2, 1, 1, -1, 1]
const LIFT := [0, 0, 1, -1, -1, -2, -1]
# Staff tips extend below the ankle, so only the boots alternate.
const BOOT := [24, 23, 22, 24, 23, 22]
var canvas: CanvasItem
var sheet: Texture2D
var origin: Vector2
var ink: Color


func draw(c: CanvasItem, atlas: Texture2D, tile: Rect2, point: Vector2, ally: bool,
		role: int, face: int, size: int, pose: int, tint := Color.WHITE) -> void:
	canvas = c
	sheet = atlas
	origin = tile.position
	ink = tint
	var mirror := face if ally else -face
	var scale_by := size / 32.0
	var at := point.round()
	if pose == M.FALL:
		at += Vector2(-face * 3, 4)
	elif pose == M.HURT:
		at.x -= face * 2
	elif pose == M.STRIKE and not (ally and role == R.BOW):
		at.x += face * (2 if ally else 3)
	elif pose == M.WIND:
		at.x -= face
	c.draw_set_transform(at, 0, Vector2(mirror, 1) * scale_by)
	if pose == M.REST:
		_part(0, 0, 32, 32)
	elif (ally and role == R.MOTH) or (not ally and role + 1 in WINGED):
		_wings(pose)
	elif ally:
		_defender(role, pose)
	else:
		_beast(role + 1, pose)
	c.draw_set_transform(Vector2.ZERO)
	canvas = null


func _part(x: int, y: int, w: int, h: int, dx := 0, dy := 0) -> void:
	var dst := Rect2(x + dx - 16, y + dy - 16, w, h)
	canvas.draw_texture_rect_region(sheet, dst, Rect2(origin + Vector2(x, y), Vector2(w, h)), ink)


func _feet(y: int, pose: int, end := 32) -> void:
	match pose:
		M.LEFT:
			_part(0, y, 16, 32 - y, -1)
			_part(16, y, end - 16, 32 - y, 1, -2)
		M.RIGHT:
			_part(0, y, 16, 32 - y, 1, -2)
			_part(16, y, end - 16, 32 - y, -1)
		_:
			_part(0, y, end, 32 - y)


func _defender(role: int, pose: int) -> void:
	var boot: int = BOOT[role]
	var lean := 0
	var lift := 0
	match pose:
		M.BREATHE: lift = -1
		M.LEFT, M.RIGHT: lean = 1
		M.PASS: lift = -1
		M.WIND:
			lean = -1
			lift = 1
		M.STRIKE, M.CHANNEL:
			lean = LEAD[role]
			lift = LIFT[role] - int(pose == M.CHANNEL)
		M.RECOVER: lean = 1
		M.HURT: lean = -1
		M.STUN: lift = 1
		M.FALL: lift = 3
	# Weapons overlap faces in some grades. Move the whole silhouette above the
	# shoulders and distribute the shift down the torso, one pixel per joint.
	_feet(26, pose, boot)
	_part(boot, 26, 32 - boot, 6, 0, lift)
	var shift := lean
	var top := 0
	for i in absi(lean):
		var joint := 25 - 4 * (absi(lean) - 1 - i)
		_part(0, top, 32, joint - top, shift, lift)
		shift -= signi(shift)
		top = joint
	_part(0, top, 32, 26 - top + maxi(0, -lift), 0, lift)
	if pose == M.WIND or pose == M.CHANNEL:
		_charge(role, lean, lift)


func _charge(role: int, lean: int, lift: int) -> void:
	var tip: Vector2 = [Vector2(12,3), Vector2(9,-11), Vector2(9,-6),
		Vector2(11,-1), Vector2(11,-7), Vector2(9,3)][role]
	var color: Color = [Color("#ffdb69"), Color("#ff91ae"), Color("#a8eaff"),
		Color("#ff994a"), Color("#94fffc"), Color("#a1ffb1")][role]
	tip += Vector2(lean, lift)
	canvas.draw_rect(Rect2(tip - Vector2(3,0), Vector2(7,1)), color)
	canvas.draw_rect(Rect2(tip - Vector2(0,3), Vector2(1,7)), color)
	canvas.draw_rect(Rect2(tip - Vector2(1,1), Vector2(3,3)), Color.WHITE)


func _wings(pose: int) -> void:
	var fold := 0
	var rise := 0
	match pose:
		M.LEFT, M.BREATHE, M.WIND:
			fold = -1
			rise = 1
		M.PASS, M.HURT, M.STUN, M.FALL:
			fold = 1
		M.RIGHT, M.STRIKE, M.CHANNEL:
			fold = 1
			rise = -2
	_part(8, 0, 16, 32, 0, rise)
	for i in 4:
		_part(6 - i * 2, 0, 2, 32, 0, rise + fold * i)
		_part(24 + i * 2, 0, 2, 32, 0, rise + fold * i)


func _beast(id: int, pose: int) -> void:
	if id in SWIMMERS:
		var wave := -1 if pose in [M.LEFT, M.WIND, M.BREATHE] else 1
		var tail := wave * (2 if pose in [M.LEFT, M.RIGHT, M.STRIKE] else 1)
		_part(0, 0, 16, 32, 0, -wave)
		_part(16, 0, 6, 32)
		_part(22, 0, 5, 32, 0, wave)
		_part(27, 0, 5, 32, 0, tail)
		return
	if id in HOPPERS and pose in [M.PASS, M.RIGHT, M.LEFT]:
		_part(0, 0, 32, 32, 0, -3 if pose == M.PASS else 0)
		return
	var bend := 1 if pose in [M.WIND, M.STUN, M.FALL] else 0
	var lean := -1 if pose in [M.STRIKE, M.LEFT, M.RIGHT] else int(pose == M.HURT)
	if pose in [M.PASS, M.BREATHE, M.CHANNEL]:
		bend = -1
	_feet(24, pose)
	_part(0, 0, 32, 24 + maxi(0, -bend), lean, bend)
