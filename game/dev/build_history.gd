extends RefCounted
## What was done in the build mode, to undo and redo it (PES-42, K17-A). Each step has the text
## of the map before and after it, and the nodes it changed. A piece taken out of the map
## stays here, alive, so that undoing puts the same piece back.

## Each step: {"before", "after", "changes": see [method change]}.
var _done: Array[Dictionary] = []
var _undone: Array[Dictionary] = []


## One node that changed. [param kind] is "move", "add" or "remove", and [param from] is its
## transform before the change. Called with the node on the map.
static func change(node: Node3D, kind: String, from: Transform3D) -> Dictionary:
	return {
		"node": node,
		"kind": kind,
		"from": from,
		"to": node.transform,
		"parent": node.get_parent(),
		"index": node.get_index(),
	}


func record(before: String, after: String, changes: Array[Dictionary]) -> void:
	_done.append({"before": before, "after": after, "changes": changes})
	_free_removed(_undone)
	_undone.clear()


func can_undo() -> bool:
	return not _done.is_empty()


func can_redo() -> bool:
	return not _undone.is_empty()


## Undoes the last step and returns the text of the map before it.
func undo() -> String:
	var step: Dictionary = _done.pop_back()
	var changes: Array = step.changes
	if not changes.is_empty() and changes[0].kind == "remove":
		_put_in(changes)
	else:
		for item: Dictionary in changes:
			if item.kind == "move":
				(item.node as Node3D).transform = item.from
			else:
				(item.parent as Node).remove_child(item.node)
	_undone.append(step)
	return step.before


## Does the last undone step again and returns the text of the map after it.
func redo() -> String:
	var step: Dictionary = _undone.pop_back()
	var changes: Array = step.changes
	if not changes.is_empty() and changes[0].kind == "add":
		_put_in(changes)
	else:
		for item: Dictionary in changes:
			if item.kind == "move":
				(item.node as Node3D).transform = item.to
			else:
				(item.parent as Node).remove_child(item.node)
	_done.append(step)
	return step.after


## Frees the pieces that are out of the map. Only when the match closes.
func free_removed() -> void:
	_free_removed(_done)
	_free_removed(_undone)


## In the order of the map, so each node finds its own place again.
static func _put_in(changes: Array) -> void:
	for item: Dictionary in changes:
		(item.parent as Node).add_child(item.node)
		(item.parent as Node).move_child(item.node, item.index)


static func _free_removed(steps: Array[Dictionary]) -> void:
	for step in steps:
		for item: Dictionary in step.changes:
			if is_instance_valid(item.node) and (item.node as Node).get_parent() == null:
				(item.node as Node).free()
