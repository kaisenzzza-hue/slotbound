extends "res://arena/field_fx.gd"
## Bellwood's native-pixel trim. The old road screens retain their own canvas style.
const NIGHT := Color("#1b1829")
const SLATE := Color("#302940")
const BRASS := Color("#d79758")
const IVORY := Color("#ffe9af")
const TEAL := Color("#21564f")
const FOAM := Color("#83edc7")
const WINE := Color("#6a3045")
const LILAC := Color("#d1c2df")
const PLATE := Color("#423950")
const STROKE := Color("#766583")
const SYMBOLS := {
	"heart": ["..###...###..", ".#+++###+++#.", "#+@@++#+++++#", "#+@+++++++++#",
		"#++++++++++-#", ".#++++++++-#.", "..#++++++-#..", "...#++++-#...", "....#++-#....",
		".....#-#.....", "......#......"],
	"coin": ["...#####...", "..#@@@++#..", ".#@+++++-#.", "#@+++-+++-#", "#@++#@-++-#",
		"#@+#@@@-+-#", "#+++#@-++-#", "#++++-+++-#", ".#++++++-#.", "..#-----#..", "...#####..."],
	"pack": ["..#########..", ".#@@++++++-#.", "#@+++++++++-#", "#----#@#----#",
		"#++++#@#+++-#", "#+########+-#", "#+#@@++++#+-#", "#+#+++++-#+-#",
		"#++######++-#", ".#---------#.", "..#########.."],
	"shield": [".....###.....", "..###@@@###..", "##@@@@+++++##", "#@++++#++++-#",
		"#@++++#++++-#", "#@++++#++++-#", ".#++#####++#.", ".#++++#+++-#.",
		"..#+++#++-#..", "...#++#--#...", "....#---#....", ".....###....."],
	"bell": [".....###.....", "....#@+-#....", "...#@@+++#...", "..#@@++++-#..",
		"..#@+++++-#..", "..#@+++++-#..", ".#@+++++++-#.", "#@@@@@@@@@++#",
		"#++++++++++-#", ".###########.", "....#++-#....", ".....###....."],
	"book": ["..##.....##..", ".#@@##.##@@#.", "##@@++#++@@##", "#+#+@+#+@+#+#",
		"#+#+++#+###+#", "#+#+++#+@+#+#", "#+#+++#+###+#", "#+####+####+#",
		"#+++++#++++-#", ".#####-#####.", ".....###....."],
	"gear": [".....###.....", "..###@++###..", ".#@++@+++++#.", ".#+++###++-#.",
		"#@++#...#+++#", "#+++#...#++-#", "#+++#...#++-#", ".#+++###++-#.",
		".#-+++++++-#.", "..###---###..", ".....###....."],
	"play": [".##........", ".#@##......", ".#@@+##....", ".#+++++##..", ".#+++++++#.",
		".#+++++--#.", ".#+++--##..", ".#+--##....", ".#-##......", ".##........"],
	"pause": ["#####.#####","#@@+#.#@@+#","#++-#.#++-#","#++-#.#++-#","#++-#.#++-#",
		"#++-#.#++-#","#++-#.#++-#","#++-#.#++-#","#---#.#---#","#####.#####"],
	"crown": ["......#......", "#....#@#....#", "#@..#@++#..@#", "#+##+++++##+#",
		".#+++#@#+++#.", ".#++++#+++-#.", ".#---------#.", ".#@@@@@@@@@#.", ".###########."],
	"shop": [".###########.", ".#@@++@@++@#.", "#@@++@@++@@+#", "#@@++@@++@@+#",
		".###########.", ".#+#.....#+#.", ".#+#..##.#+#.", ".###########.",
		".#@@++++++-#.", ".#--------+#.", ".###########."],
}


# One nearest-neighbor atlas per canvas. The old path submitted a rectangle for
# each lit font pixel, twice per label including its shadow.
var _letters: ImageTexture
var _cells: Dictionary[String, Rect2] = {}


func _build_font() -> void:
	var sheet := Image.create(GLYPHS.size() * 6, 8, false, Image.FORMAT_RGBA8)
	var x := 0
	for key in GLYPHS:
		if key == " ":
			continue
		_cells[key] = Rect2(x, 0, 5, 7)
		var columns: Array = GLYPHS[key]
		for column in 5:
			for row in 7:
				if columns[column] & (1 << row):
					sheet.set_pixel(x + column, row, Color.WHITE)
		x += 6
	_letters = ImageTexture.create_from_image(sheet)


func glyphs(s: String, x: int, y: int, color: Color, zoom: int, weight := 0) -> void:
	if weight != 0:
		super(s, x, y, color, zoom, weight)
		return
	if not _letters:
		_build_font()
	var dest := Rect2(x, y, 5 * zoom, 7 * zoom)
	for letter in s:
		if _cells.has(letter):
			draw_texture_rect_region(_letters, dest, _cells[letter], color)
		dest.position.x += 6 * zoom


func _symbol(key: String, cx: int, cy: int, tone := GOLD, scale_by := 1) -> void:
	var rows: Array = SYMBOLS[key]
	var x0 := cx - (int(rows[0].length()) * scale_by >> 1)
	var y0 := cy - (rows.size() * scale_by >> 1)
	var colors := [NIGHT, tone.darkened(0.37), tone, tone.lightened(0.64)]
	for y in rows.size():
		var row: String = rows[y]
		for x in row.length():
			var index := "#-+@".find(row[x])
			if index >= 0:
				box(x0 + scale_by * x, y0 + scale_by * y, scale_by, scale_by, colors[index])


func _stud(x: int, y: int, color := GOLD) -> void:
	box(x - 2, y - 1, 5, 3, NIGHT)
	box(x - 1, y - 2, 3, 5, NIGHT)
	box(x - 1, y - 1, 3, 3, color.darkened(0.25))
	box(x - 1, y - 1, 2, 1, LIGHT)


func _diamond(x: int, y: int, ink := GOLD) -> void:
	for dy in range(-3, 4):
		box(x - 3 + absi(dy), y + dy, 7 - absi(dy) * 2, 1, ink if dy <= 0 else ink.darkened(0.3))
	box(x, y - 2, 1, 3, LIGHT)


func _filigree(cx: int, y: int, width: int, gap: int, tint := BRASS) -> void:
	if width - gap < 10:
		return
	for side in [-1, 1]:
		var x := cx + (gap if side > 0 else -width)
		box(x, y, width - gap, 1, tint.darkened(0.12))
		box(x, y + 1, width - gap, 1, Color(NIGHT, 0.6))
		_diamond(cx + gap * side, y, tint)


func panel(x: int, y: int, w: int, h: int, fill := PANEL, edge := RIM) -> void:
	var rim := STROKE if edge == RIM else edge
	var base := PLATE if fill == PANEL else fill
	var bevel := mini(5, mini(w, h) >> 2)
	cut(x, y + 2, w, h, NIGHT, bevel)
	cut(x, y, w, h, rim.darkened(0.38), bevel)
	cut(x, y, w, h - 2, rim, bevel)
	cut(x + 2, y + 2, w - 4, h - 5, base, maxi(1, bevel - 1))
	box(x + bevel + 1, y + 2, w - 2 * bevel - 2, 1, base.lightened(0.14))
	box(x + bevel, y + h - 4, w - 2 * bevel, 1, base.darkened(0.28))
	if w >= 380 and h >= 180 and edge in [PAPER, GOLD, EDGE]:
		for px in [x + 5, x + w - 6]:
			for py in [y + 5, y + h - 7]:
				_stud(px, py)


func _keycap(rect: Rect2i, fill: Color, edge: Color, down_state: bool) -> void:
	var x := rect.position.x
	var y := rect.position.y
	var w := rect.size.x
	var h := rect.size.y
	panel(x, y, w, h, fill, edge)
	if w < 16 or h < 14:
		return
	var face := PLATE if fill == PANEL else fill
	var shade := face.darkened(0.16) if not down_state else face
	box(x + 3, y + (h >> 1), w - 6, ((h - 1) >> 1) - 4, shade)
	box(x + 5, y + 3, w - 10, 1, face.lightened(0.20))
	box(x + 3, y + 5, 1, h - 11, face.lightened(0.12))
	box(x + w - 4, y + 5, 1, h - 11, face.darkened(0.2))
	if w >= 80 and edge in [GOLD, MINT, FOAM] and h >= 30:
		box(x + 6, y, 12, 1, LIGHT)
		box(x + w - 12, y, 5, 1, LIGHT)


func _corners(rect: Rect2i, color: Color, thick := 2) -> void:
	var length := mini(9, mini(rect.size.x, rect.size.y) >> 2)
	for i in 2:
		var x := rect.position.x if i == 0 else rect.end.x - length
		for j in 2:
			var y := rect.position.y if j == 0 else rect.end.y - length
			box(x, y + (length - thick) * j, length, thick, color)
			box(x + (length - thick) * i, y, thick, length, color)
