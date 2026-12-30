extends RefCounted
## Shared pixel anchors for planning, combat and pointer targets.
## The map faces the gate. Incoming enemies enter at tile zero on the right.

const Formation := preload("res://game/formation.gd")
const FOREST := Rect2i(218, 32, 380, 260)
const ENTRY_X := 574
const TILE := 27
const NORTH_Y := 188
const ROW := 39
const COLUMNS := ["ENTRY", "CENTER", "GATE"]


static func tile_x(tile: float) -> int:
	return ENTRY_X - roundi(tile * TILE)


static func road_y(road: int) -> int:
	return NORTH_Y + ROW * road


static func slot(index: int) -> Rect2i:
	var col := index % 3
	if index >= Formation.FIELD_SIZE:
		return Rect2i(61 + 34 * col, 236, 33, 32)
	var x := tile_x(Formation.POST_TILES[col])
	var y := road_y(floori(index / 3.0))
	return Rect2i(x - 24, y - 19, 48, 38)


static func location(index: int) -> String:
	if index >= Formation.FIELD_SIZE:
		return Formation.location(index)
	return "%s / %s" % [Formation.ROADS[floori(index / 3.0)], COLUMNS[index % 3]]
