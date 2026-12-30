extends RefCounted
## Both the run checkpoint and the independent Lodge profile verify before rotation.
var path: String
var blocked := false


func _init(location: String) -> void:
	path = location


func _read(_location: String) -> Dictionary:
	return {}


func _commit(data: Dictionary) -> bool:
	# Check compatibility before touching either generation. Repeating a flush on
	# focus loss, scene exit or restart must not evict a distinct recovery point.
	var current := _read(path)
	if blocked:
		return false
	if current == data and not _read(path + ".prev").is_empty():
		return true
	if blocked:
		return false
	if not _write_next(data):
		return false
	if not current.is_empty() and not _move(path, path + ".prev"):
		return false
	return _move(path + ".tmp", path)


func _write_next(data: Dictionary) -> bool:
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if not file:
		return false
	file.store_var(data)
	file.flush()
	var ok := file.get_error() == OK
	file.close()
	return ok and not _read(path + ".tmp").is_empty()


func _move(source: String, destination: String) -> bool:
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(source),
		ProjectSettings.globalize_path(destination)) == OK
