extends Control
## Fixed 640 x 360 drawing surface. Pixel font columns store the top pixel in bit 0.

const INK := Color("#201a2a")
const DARK := Color("#322538")
const PANEL := Color("#46394e")
const RIM := Color("#756075")
const EDGE := Color("#a28785")
const PAPER := Color("#e6d8ad")
const LIGHT := Color("#fff5d6")
const WHITE := Color("#fffaf4")
const MUTED := Color("#c7b4c1")
const GOLD := Color("#ffcf69")
const MINT := Color("#aee3ae")
const BLUE := Color("#95d7f5")
const CORAL := Color("#ff9288")
const ACTIVE := Color("#4774a2")

const GLYPHS := {
	"A":[126,9,9,9,126], "B":[127,73,73,73,54], "C":[62,65,65,65,34],
	"D":[127,65,65,34,28], "E":[127,73,73,73,65], "F":[127,9,9,9,1],
	"G":[62,65,73,73,122], "H":[127,8,8,8,127], "I":[65,65,127,65,65],
	"J":[32,64,65,63,1], "K":[127,8,20,34,65], "L":[127,64,64,64,64],
	"M":[127,2,12,2,127], "N":[127,4,8,16,127], "O":[62,65,65,65,62],
	"P":[127,9,9,9,6], "Q":[62,65,81,33,94], "R":[127,9,25,41,70],
	"S":[38,73,73,73,50], "T":[1,1,127,1,1], "U":[63,64,64,64,63],
	"V":[31,32,64,32,31], "W":[127,32,24,32,127], "X":[99,20,8,20,99],
	"Y":[3,4,120,4,3], "Z":[97,81,73,69,67], "0":[62,81,73,69,62],
	"1":[0,66,127,64,0], "2":[98,81,73,73,70], "3":[34,65,73,73,54],
	"4":[24,20,18,127,16], "5":[39,69,69,69,57], "6":[62,73,73,73,50],
	"7":[1,113,9,5,3], "8":[54,73,73,73,54], "9":[38,73,73,73,62],
	"/":[64,48,8,6,1], "-":[8,8,8,8,8], ".":[0,96,96,0,0],
	":":[0,54,54,0,0], "+":[8,8,62,8,8], ">":[0,65,34,20,8],
	"?":[2,1,81,9,6],
	"<":[8,20,34,65,0], " ":[0,0,0,0,0], "%":[67,35,8,98,97]
}

func box(x: int, y: int, w: int, h: int, color: Color) -> void:
	draw_rect(Rect2(x, y, w, h), color)


func cut(x: int, y: int, w: int, h: int, color: Color, bevel := 3) -> void:
	box(x + bevel, y, w - 2 * bevel, h, color)
	box(x, y + bevel, bevel, h - 2 * bevel, color)
	box(x + w - bevel, y + bevel, bevel, h - 2 * bevel, color)


func panel(x: int, y: int, w: int, h: int, fill := PANEL, edge := RIM) -> void:
	cut(x, y + 2, w, h, INK, 5)
	cut(x, y, w, h - 1, edge, 5)
	cut(x + 3, y + 3, w - 6, h - 7, fill)
	box(x + 6, y + 3, w - 12, 1, INK)


func glyphs(s: String, x: int, y: int, color: Color, zoom: int, weight := 0) -> void:
	for i in s.length():
		var cols: Array = GLYPHS.get(s[i], GLYPHS[" "])
		for col in 5:
			var bits: int = cols[col]
			for row in 7:
				if bits & (1 << row):
					box(x + (i * 6 + col) * zoom, y + row * zoom,
						zoom + weight, zoom + weight, color)


func label(s: String, x: int, y: int, color := WHITE, zoom := 1) -> void:
	glyphs(s, x, y + zoom, INK, zoom)
	glyphs(s, x, y, color, zoom)


func center(s: String, x: int, y: int, color := WHITE, zoom := 1) -> void:
	label(s, x - floori((s.length() * 6 - 1) * zoom * 0.5), y, color, zoom)


func stamp(tex: Texture2D, x: int, y: int, factor := 2) -> void:
	var target := Rect2(Vector2(x, y), tex.get_size() * factor)
	draw_texture_rect(tex, target, false)


func cell(tex: Texture2D, index: int, x: int, y: int, factor := 1) -> void:
	# Both the single-row guide and the item atlas use 16 px tiles.
	var columns := tex.get_width() >> 4
	var row := floori(float(index) / columns)
	var source := Rect2((index % columns) * 16, row * 16, 16, 16)
	draw_texture_rect_region(tex, Rect2(x, y, 16 * factor, 16 * factor), source)


func star(x: int, y: int, color := GOLD) -> void:
	box(x + 3, y, 3, 8, color)
	box(x, y + 2, 9, 3, color)
	box(x + 1, y + 5, 2, 3, color)
	box(x + 6, y + 5, 2, 3, color)
	box(x + 4, y + 1, 1, 3, LIGHT)
