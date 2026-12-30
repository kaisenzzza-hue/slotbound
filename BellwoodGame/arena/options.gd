extends "res://arena/audio_panel.gd"
## Shared by the title and both campaigns. Audio retains its existing preferences file.


func _settings_panel() -> void:
	panel(81, 28, 478, 303, PLUM, PAPER)
	cut(91, 38, 458, 43, DARK)
	label("SETTINGS", 111, 50, LIGHT, 2)
	label("SHARED BY BOTH CAMPAIGNS", 378, 54, GOLD)
	_button("audio", Rect2i(104, 90, 432, 34), "AUDIO  /  MUSIC  EFFECTS  AMBIENCE  >", JADE, MINT)
	_option(0, "dim", "BATTLEFIELD", "DARKEN THE BACKGROUND", "DIM" if dim_field else "BRIGHT")
	_option(1, "motion", "ANIMATION", "REDUCE MOTION AND FLASHES", "REDUCED" if reduced else "FULL")
	_option(2, "labels", "UNIT NUMBERS", "IDENTIFY ALLIES", "ON" if unit_labels else "OFF")
	_button("back", Rect2i(105, 279, 120, 34), "< BACK")
	label("UNSAVED" if motion_unsaved else "AUTO SAVED", 243, 292, CORAL if motion_unsaved else MINT)
	_button("display_reset", Rect2i(338, 279, 198, 34), "DISPLAY DEFAULTS")


func _option(index: int, key: String, caption: String, hint: String, value: String) -> void:
	var y := 130 + 47 * index
	cut(105, y, 430, 43, DARK)
	label(caption, 119, y + 9, LIGHT)
	label(hint, 119, y + 25, MUTED)
	_button(key, Rect2i(381, y + 5, 148, 33), value, PANEL, BLUE)


func _change_display(key: String) -> void:
	match key:
		"motion": reduced = not reduced
		"dim": dim_field = not dim_field
		"labels": unit_labels = not unit_labels
		"display_reset":
			reduced = false
			dim_field = false
			unit_labels = false
		_: return
	sound.cue("tap")
	_save_display()
