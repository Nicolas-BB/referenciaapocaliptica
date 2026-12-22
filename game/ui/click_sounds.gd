extends AudioStreamPlayer
## The click of every button and switch of the menus (X175-A). It is always loaded, so it knows
## each button that enters the game, the ones made by code included, and the click goes on
## when a button leaves the match and the scene loads again.


func _enter_tree() -> void:
	get_tree().node_added.connect(_on_node_added)


func _on_node_added(node: Node) -> void:
	var button := node as BaseButton
	if button and not button.pressed.is_connected(play):
		button.pressed.connect(play)
