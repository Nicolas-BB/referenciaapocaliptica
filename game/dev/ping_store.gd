extends RefCounted
## The pings on the disk (W39-A): pings.json and one picture for each ping, in the user folder of
## the game, out of the project, because the repository is public. On Windows it is
## %APPDATA%\Godot\app_userdata\Referência Apocalíptica\pings.

const PingRules := preload("res://game/dev/ping_rules.gd")
const FOLDER := "user://pings"
const FILE := FOLDER + "/pings.json"

var pings: Array[Dictionary] = []


## Reads the file again: the solved pings may have left it. Returns the problem, or "".
func read() -> String:
	pings = []
	if not FileAccess.file_exists(FILE):
		return ""
	var found: Variant = PingRules.from_text(FileAccess.get_file_as_string(FILE))
	if found == null:
		return "O arquivo dos pings está com erro e não foi aberto: %s" % _path(FILE)
	pings = found
	return ""


## Keeps a new ping with its picture. Returns the problem, or "".
func add(ping: Dictionary, photo: Image) -> String:
	DirAccess.make_dir_recursive_absolute(FOLDER)
	ping.photo = "ping_%03d.png" % ping.id
	if photo.save_png(FOLDER.path_join(ping.photo)) != OK:
		return "Não deu para salvar a foto do ping em %s" % _path(FOLDER)
	pings.append(ping)
	return _write()


func change_text(index: int, text: String) -> String:
	pings[index].text = text
	return _write()


func remove(index: int) -> String:
	var photo: String = pings[index].photo
	pings.remove_at(index)
	var problem := _write()
	if problem.is_empty():
		DirAccess.remove_absolute(FOLDER.path_join(photo.get_file()))
	return problem


func _write() -> String:
	var file := FileAccess.open(FILE, FileAccess.WRITE)
	if file == null or not file.store_string(PingRules.to_text(pings)):
		return "Não deu para salvar os pings em %s" % _path(FILE)
	return ""


static func _path(path: String) -> String:
	return ProjectSettings.globalize_path(path)
