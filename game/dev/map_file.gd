extends RefCounted
## The furniture file on the disk, for the build mode (PES-42, W35-A): reads it, and writes the
## changes back after keeping a copy of the old one. It only works running from the project,
## never in the exported game.

const SceneText := preload("res://game/dev/scene_text.gd")
const PATH := "res://game/world/office_furniture.tscn"
const BACKUPS := "user://map_backups"  # %APPDATA%\Godot\app_userdata\Referência Apocalíptica
const MAX_BACKUPS := 30
const CHECK_PATH := "user://map_check.tscn"

## The map as it is in the game now, saved or not.
var text := ""

var _saved := ""  # what is on the disk, as far as this game knows


func _init() -> void:
	text = FileAccess.get_file_as_string(PATH)
	_saved = text


func has_changes() -> bool:
	return text != _saved


## Writes the map on the disk. Returns the message to show.
func save() -> String:
	if not has_changes():
		return "Nada para salvar: o mapa está igual ao arquivo."
	if FileAccess.get_file_as_string(PATH) != _saved:
		return "Não salvei: o arquivo do mapa mudou fora do jogo. Feche e abra o jogo de novo."
	if not _opens(text):
		return "Não salvei: o arquivo novo ficou com erro. O mapa anterior continua intacto."
	if not _back_up():
		return "Não salvei: não consegui guardar a cópia do mapa anterior."
	if not _write(PATH, text):
		return "Não consegui gravar o arquivo do mapa."
	_saved = text
	# The game keeps the scenes it already opened: this one has to be read again, so the next
	# match, after going back to the menu, starts with the new map.
	ResourceLoader.load(PATH, "PackedScene", ResourceLoader.CACHE_MODE_REPLACE)
	return "Mapa salvo. Vale a partir da próxima partida."


## True when Godot can open [param content] as a scene.
func _opens(content: String) -> bool:
	if not _write(CHECK_PATH, content):
		return false
	var scene := (
		ResourceLoader.load(CHECK_PATH, "PackedScene", ResourceLoader.CACHE_MODE_IGNORE)
		as PackedScene
	)
	DirAccess.remove_absolute(CHECK_PATH)
	return scene != null and scene.can_instantiate()


func _back_up() -> bool:
	DirAccess.make_dir_recursive_absolute(BACKUPS)
	var moment := Time.get_datetime_string_from_system().replace(":", "-")
	if not _write("%s/office_furniture_%s.tscn" % [BACKUPS, moment], _saved):
		return false
	var files := DirAccess.get_files_at(BACKUPS)  # in order: the oldest first
	for index in files.size() - MAX_BACKUPS:
		DirAccess.remove_absolute(BACKUPS + "/" + files[index])
	return true


static func _write(path: String, content: String) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	return file != null and file.store_string(content)
