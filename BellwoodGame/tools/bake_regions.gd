extends SceneTree
## Write replaceable art to a separate QA folder. Never overwrites project resources.
const Source := preload("res://tools/paint_regions.gd")


func _initialize() -> void:
	if not OS.get_user_data_dir().contains("Bellwood-QA-"):
		push_error("Run in a disposable Bellwood-QA- copy")
		quit(2)
		return
	var art := Source.new()
	for i in Source.NAMES.size():
		var file: String = "user://" + Source.NAMES[i] + ".png"
		if art.paint(i).save_png(file) != OK:
			push_error("Could not write " + file)
			quit(1)
			return
	print("Six landscapes in ", OS.get_user_data_dir())
	quit()
