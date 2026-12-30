extends "res://ui/pixel_canvas.gd"
## Permanent map frame. Overlays and moving units share these pixel anchors.

const Field := preload("res://ui/field_layout.gd")
const FOREST := preload("res://art/crossing.png")


func _draw() -> void:
	box(0, 0, 640, 360, Color("#2b202e"))
	panel(182, 9, 450, 344, Color("#392d42"), Color("#56455c"))
	cut(192, 276, 427, 70, DARK)
	cut(208, 28, 401, 281, Color("#917057"), 9)
	cut(209, 24, 399, 277, PAPER, 7)
	box(214, 28, 389, 268, Color("#af9d7d"))
	box(215, 29, 386, 266, LIGHT)
	var origin := Field.FOREST.position
	stamp(FOREST, origin.x, origin.y)
	# The numbered paper tab is independent of the live resource rail.
	box(174, 0, 31, 35, Color("#ad926b"))
	box(178, 0, 23, 31, PAPER)
	cut(171, 29, 37, 8, Color("#c5ad80"), 2)
