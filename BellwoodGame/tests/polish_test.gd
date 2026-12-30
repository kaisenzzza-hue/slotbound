extends SceneTree
## Exercise actual view formatting against the complete catalogs and real party models.
const View := preload("res://arena/view.gd")
const Rules := preload("res://arena/rules.gd")
const Team := preload("res://arena/company.gd")
const Gear := preload("res://ui/item_catalog.gd")
const Kit := preload("res://arena/equipment.gd")
var failures := 0
var levels := 0


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		if failures <= 12:
			push_error(message)


func _fit(text: String, width: int, rows: int) -> void:
	var lines := View.wrap_text(text, width)
	check(lines.size() <= rows, "%d lines / %d allowed / %s" % [lines.size(), rows, text])
	for line in lines:
		check(line.length() <= width, "Column overflow " + line)
	check(" ".join(lines) == " ".join(text.split(" ", false)), "Dropped text")


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-"):
		quit(2)
		return
	for column in 43:
		var role := Rules.class_of(column)
		var grade := Rules.grade_of(column)
		for form in 5:
			var data := Rules.profile(role, form, grade)
			check(data.name.length() <= 11 and data.skill.length() <= 15, "Name " + data.name)
			var effect := Rules.effect(role, form, grade)
			_fit(effect, 24, 4)
			_fit(effect, 21, 4)
	for mark in 31:
		for rank in range(1, 6):
			_fit(Rules.seal_info(mark, rank), 21, 5)
	for core in Team.Cores.CATALOG:
		check(core.name.length() <= 15, "Socket name " + core.name)
	var view := View.new()
	view.team = Team.new(100)
	for id in Gear.CATALOG.size():
		for rank in range(1, Kit.maximum(id) + 1):
			_fit(Kit.effect(id, rank), 39, 3)
			levels += 1
		var name_tag: String = Gear.CATALOG[id].name
		var caption := view._action_hint("stock%d" % id)
		check(caption.contains(name_tag) and caption.length() <= 62, "Item hint " + name_tag)
		check(caption.contains("%d MARK" % Kit.cost(id)), "Price")
	check(levels == 131, "All equipment levels")
	_placement(view)
	view.free()
	print("Polish / 215 forms, 155 seals, 48 cores, ", levels,
		" levels, pointer and keyboard hints / failures = ", failures)
	quit(1 if failures else 0)


func _placement(view: View) -> void:
	view.team._deploy(2, Vector2(363, 210))
	view.team._deploy(0, Vector2(287, 208))
	view.selected = 1
	var before := view.team.snapshot()
	view.pointer = view.team.units[1].pos
	check(view._placement_hint().begins_with("ABSORB OR PROMOTE / KEEP U02"), "Matching ally")
	view.pointer = view.team.units[2].pos
	check(view._placement_hint().begins_with("ABSORB / KEEP U03"), "Unrelated ally")
	view.pointer += Vector2(25, 0)
	check(view._placement_hint().begins_with("BLOCKED"), "Spacing")
	view.pointer = Vector2(389, 169)
	view.aiming = true
	check(view._placement_hint() == "MOVE HERE", "Keyboard destination")
	view.selected = -1
	view.offer = 5
	check(view._placement_hint() == "PLACE HERE", "Reserve")
	view._target("home", Rect2i(601, 56, 39, 37))
	check(view.hit(Vector2(620, 65)) == "home" and view.hit(Vector2(600, 65)) == "", "Bounds")
	check(view.team.snapshot() == before, "No preview side effects")
