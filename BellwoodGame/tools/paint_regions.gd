extends RefCounted
## Pixel scenery source. Bake offline with tools/bake_regions.gd, never in a battle.
const NAMES := ["watch", "grotto", "dunes", "fen", "kiln", "veil"]
const FRAME := Rect2i(0, 0, 190, 130)
var canvas: Image
var dice := RandomNumberGenerator.new()


func paint(id: int) -> Image:
	canvas = Image.create(190, 130, false, Image.FORMAT_RGB8)
	dice.seed = 83591 + 202 * id
	match id:
		0: _watch()
		1: _cave()
		2: _sand()
		3: _marsh()
		4: _forge()
		5: _aurora()
	return canvas


func _r(x: int, y: int, w: int, h: int, ink: String) -> void:
	var rect := FRAME.intersection(Rect2i(x, y, w, h))
	if rect.has_area():
		canvas.fill_rect(rect, Color(ink))


func _disc(x: int, y: int, radius: int, ink: String) -> void:
	for i in range(-radius, radius + 1):
		var dx := roundi(sqrt(radius * radius - i * i))
		_r(x - dx, y + i, 2 * dx + 1, 1, ink)


func _sky(colors: Array) -> void:
	for i in colors.size():
		_r(0, i * 10, 190, 10, colors[i])


func _range(y: int, low: int, high: int, ink: String, step := 8) -> void:
	var a := dice.randi_range(low, high)
	for x in range(0, 190, step):
		var b := dice.randi_range(low, high)
		for i in step:
			var top := y + roundi(lerpf(a, b, float(i) / step))
			_r(x + i, top, 1, 70 - top, ink)
		a = b


func _field(colors: Array, level := 55) -> void:
	# Keep the middle of the field quiet. Frame the front edge with broken silhouettes.
	_r(0, level, 190, 130 - level, colors[0])
	for i in 30:
		var x := dice.randi_range(-12, 180)
		var y := dice.randi_range(level + 1, 118)
		var w := dice.randi_range(6, 38)
		_r(x, y, w, 2, colors[1])
		_r(x + 5, y + 2, w - 3, 1, colors[1])
	for i in 55:
		var x := dice.randi_range(0, 189)
		var y := dice.randi_range(level + 1, 120)
		_r(x, y, dice.randi_range(1, 3), 1, colors[2 if i % 3 else 1])
	for j in 3:
		for x in range(0, 190, 2):
			var top := 122 + 3 * j + dice.randi_range(-2, 2) - maxi(0, 20 - mini(x, 190 - x)) / 4
			_r(x, top, 4, 12, colors[j + 3])


func _tree(x: int, y: int, h: int, dark: String, light: String) -> void:
	_r(x - 1, y - h, 3, h, dark)
	for i in 3:
		var width := 2 + i + floori(h / 8.0)
		var top := y - h + i * floori(h / 5.0)
		for k in width:
			var edge := floori(k * 0.85)
			_r(x - edge, top + k, edge * 2 + 1, 2, dark)
			_r(x - edge, top + k, edge + 1, 1, light)


func _cloud(x: int, y: int, ink: String) -> void:
	_r(x - 21, y, 42, 2, ink)
	_r(x - 13, y - 2, 25, 3, ink)
	_r(x - 7, y - 5, 12, 3, ink)
	_r(x + 24, y + 1, 6, 1, ink)


func _leaves(x: int, y: int, base: int, colors: Array) -> void:
	for i in 16:
		var px := x + dice.randi_range(-base, base)
		var py := y + dice.randi_range(-base, base)
		var size := dice.randi_range(3, 8)
		_disc(px, py, size, colors[0])
		_disc(px - 1, py - 2, size - 1, colors[1])
		_r(px - 3, py - size, 4, 2, colors[2])
		_r(px + 2, py - size + 2, 2, 2, colors[2])


func _watch() -> void:
	_sky(["6094be", "73aecf", "89c4d9", "acdae0", "d9eac8", "fff1b9"])
	_disc(122, 34, 16, "ffdc87")
	_disc(122, 34, 14, "fff5bf")
	_cloud(47, 26, "fffbde")
	_cloud(145, 39, "fff2ca")
	_range(38, -6, 8, "81b7ae", 18)
	_range(43, -4, 5, "649999", 12)
	for x in range(0, 190, 5):
		_tree(x, 55, dice.randi_range(8, 19), "416c64", "59856b")
	# The belfry is on the left so the boss banner never hides the bell.
	_r(24, 32, 18, 21, "533949")
	_r(26, 34, 14, 19, "ab7450")
	_r(28, 34, 10, 12, "433947")
	for i in 12:
		_r(33 - i, 21 + i, 1 + 2 * i, 2, "543d46")
		_r(33 - i, 21 + i, 1 + i, 1, "cb6341")
	_r(22, 33, 23, 1, "ffbc65")
	_r(33, 16, 1, 6, "513644")
	_r(34, 17, 7, 3, "e9704c")
	_r(32, 35, 2, 6, "e69a46")
	_r(30, 37, 6, 5, "ffce5c")
	_r(29, 41, 8, 2, "e09244")
	_r(31, 37, 2, 4, "fff4a0")
	_r(32, 43, 2, 2, "ffce5c")
	_r(23, 46, 20, 2, "624146")
	_leaves(20, 0, 12, ["305a54","5f9447","a6c960"])
	_leaves(173, 9, 15, ["275055","44774a","8bb459"])
	for x in [6, 179]:
		for y in 55:
			var offset := int(3 * sin(y / 10.0))
			_r(x + offset, y, 9, 1, "413343")
			_r(x + offset + 2, y, 5, 1, "8d5849")
			_r(x + offset + 5, y, 2, 1, "c08050")
		_leaves(x, 16, 10, ["254953","528042","90af4d"])
	for x in range(-2, 202, 15):
		_leaves(x, 55, 3, ["36584c","668940","97b653"])
	_field(["a2bc6f","aec777","91af65","79934a","466c4e","304e45"])
	for x in [4, 23, 62, 143, 173]:
		var y := dice.randi_range(65, 118)
		_r(x, y, 6, 1, "829e4e")
		_r(x + 1, y - 2, 1, 2, "78974b")
		_r(x + 4, y - 3, 1, 3, "819f4b")
		_r(x + 3, y - 4, 2, 2, "fff1b3")


func _crystal(x: int, y: int, h: int, tilt: int, colors: Array) -> void:
	for j in h:
		var px := x + roundi(float(j * tilt) / h)
		var w := mini(h / 5, ceili((h - j) * 0.6))
		_r(px - w, y - j, 2 * w + 1, 1, colors[0])
		_r(px - w + 1, y - j, w, 1, colors[1])
		_r(px + 1, y - j, w - 1, 1, colors[2])
		_r(px - w + 1, y - j, 1, 1, colors[3])


func _cave() -> void:
	_sky(["251f42", "343157", "4a4872", "596494", "5992aa", "76cfc1"])
	for i in 34:
		var x := dice.randi_range(0, 190)
		_r(x, 0, dice.randi_range(1, 4), dice.randi_range(12, 33), "423768")
	_range(48, -12, 6, "3c446e", 9)
	_range(51, -8, 4, "312e54", 8)
	for x in range(0, 190, 4):
		var h := 6 + (absi(95 - x) / 15) + dice.randi_range(0, 8)
		_r(x, 0, 8, h, "242240")
		for i in 3:
			_r(x + i, h - 1, 6 - i * 2, (i + 1) * 3, "242240")
	for x in [24, 34, 40, 148, 154, 164]:
		var h := dice.randi_range(20, 29)
		_r(x, 0, 1, h, "c18066")
		_r(x - 2, h, 5, 2, "fedca1")
		_r(x - 1, h + 2, 3, 6, "c08556")
		_r(x, h + 2, 1, 9, "ffe78d")
	_r(0, 50, 190, 5, "378897")
	for i in 45:
		_r(dice.randi_range(0, 185), dice.randi_range(50, 54), 6, 1, "80c5c6")
	var gems := ["26345e","64d7e4","5578be","c0fff3"]
	for x in [4, 16, 48, 140, 170, 185]:
		var h := 32 if x < 20 or x > 168 else 15
		_crystal(x, 55, h, 4, gems)
		_crystal(x, 55, h * 2 / 3, -5, ["35315e","a697fc","745db7","f9ccff"])
		_crystal(x + 5, 55, h / 2, 5, gems)
	_field(["7278a2","787faa","646b97","4a4b76","373453","272540"])
	for x in [5, 28, 159, 181]:
		_crystal(x, 132, dice.randi_range(9, 16), -3, gems)
		_crystal(x + 5, 131, 9, 3, gems)


func _palm(x: int, height: int) -> void:
	for i in height:
		var dx := roundi(sin(PI * i / height) * 3)
		_r(x + dx, 53 - i, 4, 1, "663d43")
		_r(x + dx, 53 - i, 2, 1, "bb6a43" if i % 4 else "f7ac56")
	for signum in [-1, 1]:
		for i in 14:
			var y := 53 - height + roundi(i * (i - 11) * 0.16)
			_r(x + 2 + signum * i, y, 2, 4, "315451")
			_r(x + 2 + signum * i, y, 2, 1, "71954d")
			_r(x + 1 + signum * i, y + 3 + i / 2, 2, 2, "416948")


func _sand() -> void:
	_sky(["b86360","df7a56","f99d58","ffbd62","ffdb85","ffeab2"])
	_disc(154, 29, 18, "ffdb7d")
	_disc(154, 29, 16, "fff4a4")
	_cloud(35, 34, "ffc069")
	_cloud(139, 21, "ffcd76")
	_range(41, -8, 7, "db8552", 26)
	for x in [87, 118, 137, 150]:
		var h := 23 if x == 137 else dice.randi_range(10, 17)
		_r(x, 49 - h, 11, h, "994c47")
		_r(x, 49 - h, 4, h, "be5b46")
		_r(x - 2, 48 - h, 15, 3, "863e41")
		_r(x - 2, 48 - h, 15, 1, "ffce76")
		_r(x + 3, 53 - h, 3, 5, "6d3943")
		_r(x + 4, 54 - h, 1, 4, "ffa657")
	_r(110, 40, 45, 9, "994c47")
	_range(46, -4, 5, "bb5e3f", 21)
	_range(51, -4, 3, "f18d47", 23)
	_palm(14, 30)
	_palm(27, 18)
	_palm(174, 28)
	_palm(184, 17)
	_field(["e5b272","ecbd7f","cc9964","c88451","ac5f46","7c4241"], 54)
	for i in 19:
		var x := dice.randi_range(0, 174)
		var y := dice.randi_range(56, 119)
		for dx in 16:
			_r(x + dx, y + roundi(1.2 * cos(0.35 * dx)), 1, 1, "f5cb89")
	for x in [1, 12, 167, 182]:
		_r(x, 118, 10, 9, "813d3c")
		_r(x + 2, 116, 6, 6, "a94a37")
		_r(x + 3, 116, 4, 1, "e08b4b")


func _willow(x: int, y: int, ink: String, edge: String) -> void:
	for i in 32:
		var dx := roundi(3 * cos(i * 0.2))
		_r(x + dx, y - i, 3 + i / 10, 1, ink)
	for dx in range(-18, 21, 2):
		var top := y - 30 + dx * dx / 27
		var h := dice.randi_range(6, 16)
		_r(x + dx, top, 4, h, ink)
		_r(x + dx, top - 3, 4, 3, edge)
		_r(x + dx, top + h, 1, dice.randi_range(1, 5), edge)


func _marsh() -> void:
	_sky(["335377","477090","57959f","77b3ab","a1d5b9","c2edd3"])
	_disc(145, 28, 12, "b8ebca")
	_disc(145, 28, 10, "f1ffd7")
	_range(36, -5, 3, "51878e", 8)
	for x in range(0, 200, 15):
		_tree(x, 42, dice.randi_range(9, 20), "3e717d","55858b")
	_r(0, 41, 190, 17, "85c9bf")
	for i in 9:
		_r(146 - dice.randi_range(2, 10), 42 + i, dice.randi_range(4, 17), 1, "dcf5c4")
	for x in [1, 30, 84, 117, 179]:
		_willow(x, 45, "295967", "3e7877")
	_cloud(95, 43, "89c3b5")
	_willow(12, 55, "203952", "386960")
	_willow(177, 54, "203952", "386960")
	_field(["72ad9a","7db6a2","609d93","458783","335e69","273e54"])
	for i in 38:
		var x := dice.randi_range(0, 190)
		var y := dice.randi_range(48, 119)
		_r(x, y, dice.randi_range(3, 11), 1, "9acaba")
		_r(x + 2, y + 2, 3, 1, "8fc6ae")
	for x in [3, 21, 63, 124, 157, 176]:
		for y in [56, 126]:
			for j in 4:
				var h := dice.randi_range(4, 10)
				_r(x + j * 3, y - h, 1, h, "2f5853")
				_r(x + j * 3, y - h, 1, 3, "d89458")
			_r(x - 3, y, 17, 2, "44816d")
			_r(x + 5, y - 1, 3, 2, "ffabba")
			_r(x + 6, y - 2, 1, 2, "fff4ca")


func _stack(x: int, y: int, size: int) -> void:
	for i in 9:
		_disc(x + i, y - 2 - i * 2, 3 + i / 2, "644056")
	_r(x - size, y, size * 2, 53 - y, "412e46")
	_r(x + 1, y, size - 3, 53 - y, "803d47")
	for dy in [0, 3, 12, 21]:
		_r(x - size - 2, y + dy, 2 * size + 4, 3, "32263c")
		_r(x - size - 1, y + dy, 2 * size + 2, 1, "be6147")
	_r(x - size, y + 2, size * 2, 1, "ffb755")


func _forge() -> void:
	_sky(["49364c","884052","b54643","e0613f","fa9b45","ffce63"])
	_range(39, -16, 6, "903c43", 15)
	_range(44, -7, 3, "5f3246", 9)
	for x in range(0, 190, 14):
		_r(x, 41, 11, 8, "35273d")
		_r(x + 2, 43, 7, 6, "ff7340")
		_r(x + 4, 45, 3, 5, "ffd558")
	_stack(25, 16, 8)
	_stack(47, 28, 6)
	_stack(138, 24, 6)
	_stack(169, 14, 9)
	for x in [6, 32, 157, 182]:
		_disc(x, 49, 15, "31243b")
		_disc(x, 49, 13, "9c4848")
		_disc(x, 49, 10, "39273e")
		_disc(x, 49, 7, "f76935")
		_disc(x, 50, 5, "ffcd58")
		_r(x - 8, 43, 16, 2, "3b283d")
		for i in [-4, 0, 4]:
			_r(x + i, 41, 1, 10, "432438")
	_r(0, 50, 190, 5, "ad3e36")
	for i in 45:
		_r(dice.randi_range(0, 185), dice.randi_range(50, 54), 8, 1, "ffaf42")
	_field(["a17474","aa7973","93636a","784a57","61334a","342739"])
	for row in 5:
		for x in range(-11 + (row % 2) * 17, 190, 34):
			var y := 56 + row * 14
			_r(x, y, 1, 13, "926269")
			_r(x + 1, y, 33, 1, "906069")
			_r(x + 2, y + 1, 27, 1, "b28174")
			_r(x + 2, y + 3, 1, 1, "80505d")
	for i in 10:
		var x := i * 19
		_r(x, 125, 15, 5, "39263a")
		_r(x + 1, 126, 13, 2, "f8763c")
		_r(x + 2, 126, 7, 1, "ffda60")


func _aurora() -> void:
	_sky(["252451","393171","51428e","7364a1","aa82b9","f4b1bb"])
	for x in 190:
		var y := roundi(18 + 6 * sin(x / 18.0) + 3 * sin(x / 8.0))
		for j in 4:
			var ink: String = ["46539a","497db1","5ad3c8","a6f3ce"][j]
			var length := 5 + dice.randi_range(0, 6) if not j else 5 - j
			_r(x, y + j * 3 - length, 1, length + 1, ink)
	for i in 50:
		_r(dice.randi_range(0, 189), dice.randi_range(0, 37), 1, 1, "c7efff")
	_disc(150, 29, 14, "a184cc")
	_disc(150, 29, 12, "fff4c1")
	_disc(150, 29, 10, "35295a")
	for x in [70, 145, 173, 120]:
		var y := dice.randi_range(13, 28)
		_r(x - 2, y, 5, 1, "fbf9ff")
		_r(x, y - 2, 1, 5, "fbf9ff")
	_range(43, -11, 4, "b7bde0", 11)
	_range(46, -11, 3, "66578f", 12)
	_range(51, -6, 5, "4f477c", 9)
	for x in range(0, 190, 5):
		_tree(x, 56, dice.randi_range(9, 20), "373963","555c94")
	for x in [2, 12, 162, 171, 184]:
		_tree(x, 57, dice.randi_range(26, 43), "282854","91b1d4")
	_field(["a9bbdd","b6cde5","8fa1d1","8390c2","555d96","363359"])
	for x in [7, 33, 130, 166, 182]:
		_crystal(x, 131, dice.randi_range(8, 13), 4, ["44457b","86c9eb","7066b0","e1fffe"])
		_r(x - 4, 123, 7, 1, "e4faff")
