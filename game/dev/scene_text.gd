extends RefCounted
## The text of a scene file (.tscn), changed piece by piece (PES-42, W35-A). Only the lines of
## the pieces that changed are written again, so the rest of the file stays as it was.
## A piece is named by its path from the root of the scene, like "Solid/Desk1".

const BASIS_STEP := 0.0001  # four digits are enough for a turn
const ORIGIN_STEP := 0.001  # 1 mm

## Each section: {"head": the line in brackets, "body": the lines below it}.
var _sections: Array[Dictionary] = []


func _init(text: String) -> void:
	var lines := text.split("\n")
	for line in lines:
		if line.begins_with("["):
			_sections.append({"head": line, "body": PackedStringArray()})
		elif not _sections.is_empty():
			var body: PackedStringArray = _sections[-1].body
			body.append(line)
			_sections[-1].body = body


func to_text() -> String:
	var lines := PackedStringArray()
	for section in _sections:
		lines.append(section.head)
		lines.append_array(section.body)
	return "\n".join(lines)


func has_node(path: String) -> bool:
	return _find(path) != -1


func set_transform(path: String, value: Transform3D) -> void:
	var index := _find(path)
	if index != -1:
		_write_transform(_sections[index], value)


## Takes the piece out, with everything inside it.
func remove(path: String) -> void:
	for index in range(_sections.size() - 1, -1, -1):
		var head: String = _sections[index].head
		var own := _path_of(head)
		if head.begins_with("[editable "):
			own = _attribute(head, "path")
		if own == path or own.begins_with(path + "/"):
			_sections.remove_at(index)


## A copy of the piece next to it, named [param new_name], with everything inside it.
func copy(path: String, new_name: String, value: Transform3D) -> void:
	var parent := path.get_base_dir()
	var new_path := new_name if parent.is_empty() else parent + "/" + new_name
	var copies: Array[Dictionary] = []
	var editables: Array[Dictionary] = []
	for section in _sections:
		var head: String = section.head
		if head.begins_with("[editable ") and _attribute(head, "path") == path:
			editables.append({"head": '[editable path="%s"]' % new_path, "body": section.body})
		var own := _path_of(head)
		if own == path:
			head = head.replace('name="%s"' % path.get_file(), 'name="%s"' % new_name)
			var twin := {"head": head, "body": section.body}
			_write_transform(twin, value)
			copies.append(twin)
		elif own.begins_with(path + "/"):
			var old_parent := _attribute(head, "parent")
			var new_parent := new_path + old_parent.trim_prefix(path)
			head = head.replace('parent="%s"' % old_parent, 'parent="%s"' % new_parent)
			copies.append({"head": head, "body": section.body})
	_insert(_end_of(parent), copies)
	_sections.append_array(editables)


## A new piece inside [param parent] ("" is the root), made from the scene [param scene_path].
func add_instance(parent: String, new_name: String, scene_path: String, value: Transform3D) -> void:
	var id := _scene_id(scene_path)
	var shown_parent := "." if parent.is_empty() else parent
	var head := (
		'[node name="%s" parent="%s" instance=ExtResource("%s")]' % [new_name, shown_parent, id]
	)
	var section := {"head": head, "body": PackedStringArray([""])}
	_write_transform(section, value)
	_insert(_end_of(parent), [section])


## A transform the way Godot writes it in the file, without digits nobody needs.
static func transform_text(value: Transform3D) -> String:
	var numbers := PackedStringArray()
	for row in 3:
		for axis: Vector3 in [value.basis.x, value.basis.y, value.basis.z]:
			numbers.append(_number(axis[row], BASIS_STEP))
	for row in 3:
		numbers.append(_number(value.origin[row], ORIGIN_STEP))
	return "Transform3D(%s)" % ", ".join(numbers)


static func _number(value: float, step: float) -> String:
	var rounded := snappedf(value, step)
	return "0" if is_zero_approx(rounded) else String.num(rounded, 4).trim_suffix(".0")


func _write_transform(section: Dictionary, value: Transform3D) -> void:
	var line := "transform = " + transform_text(value)
	var body: PackedStringArray = section.body.duplicate()
	for index in body.size():
		if body[index].begins_with("transform = "):
			body[index] = line
			section.body = body
			return
	body.insert(0, line)
	section.body = body


func _find(path: String) -> int:
	for index in _sections.size():
		if _sections[index].head.begins_with("[node ") and _path_of(_sections[index].head) == path:
			return index
	return -1


## The place in the file right after the last piece inside [param parent].
func _end_of(parent: String) -> int:
	var end := _sections.size()
	for index in _sections.size():
		var head: String = _sections[index].head
		if not head.begins_with("[node "):
			continue
		var own := _path_of(head)
		if parent.is_empty() or own == parent or own.begins_with(parent + "/"):
			end = index + 1
	return end


func _insert(at: int, sections: Array[Dictionary]) -> void:
	for offset in sections.size():
		_sections.insert(at + offset, sections[offset])


## The id of the scene in the file, written at the top when the file does not use it yet.
func _scene_id(scene_path: String) -> String:
	var last := 0
	var highest := 0
	for index in _sections.size():
		var head: String = _sections[index].head
		if head.begins_with("[ext_resource "):
			if _attribute(head, "path") == scene_path:
				return _attribute(head, "id")
			last = index
			highest = maxi(highest, _attribute(head, "id").get_slice("_", 0).to_int())
	var id := "%d_%s" % [highest + 1, scene_path.get_file().get_basename()]
	var head := '[ext_resource type="PackedScene" path="%s" id="%s"]' % [scene_path, id]
	var body := PackedStringArray()
	if last > 0:  # the blank line goes after the last resource of the list
		body = _sections[last].body
		_sections[last].body = PackedStringArray()
	_sections.insert(last + 1, {"head": head, "body": body})
	_count_resource()
	return id


func _count_resource() -> void:
	var head: String = _sections[0].head
	var steps := _attribute_number(head, "load_steps")
	if steps > 0:
		_sections[0].head = head.replace("load_steps=%d" % steps, "load_steps=%d" % (steps + 1))


## "Solid/Desk1" for a piece, "" for the root of the scene, "?" for what is not a piece.
static func _path_of(head: String) -> String:
	if not head.begins_with("[node "):
		return "?"
	var parent := _attribute(head, "parent")
	if parent.is_empty():
		return ""
	var own := _attribute(head, "name")
	return own if parent == "." else parent + "/" + own


static func _attribute(head: String, key: String) -> String:
	var start := head.find(' %s="' % key)
	if start == -1:
		return ""
	start += key.length() + 3
	return head.substr(start, head.find('"', start) - start)


static func _attribute_number(head: String, key: String) -> int:
	var start := head.find(" %s=" % key)
	if start == -1:
		return 0
	return head.substr(start + key.length() + 2).get_slice(" ", 0).to_int()
