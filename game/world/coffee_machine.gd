class_name CoffeeMachine
extends Node3D
## The coffee machine (RF-70, N238-A), where a player upgrades herself. It knows nothing of the
## map: any map, or the bus, may have it, as many times as it wants. The origin of the node is on
## the floor, against the wall, and the machine faces +Z.
## It keeps no state: anybody uses it at any time, and what each one drank stays in her [Coffees],
## which finds the machine by its group. On each PC, the button its player looks at shines.

const GROUP := &"coffee_machines"
const GLOW := 0.35  # the light of a button
const LIT_GLOW := 1.0  # and of the one she looks at; more than this hides the icon
const LIT_SCALE := 1.15

var _materials: Array[StandardMaterial3D] = []  # in the order of CoffeeRules.Drink

@onready var _buttons: Array[Node] = $Buttons.get_children()  # in the same order


func _ready() -> void:
	for drink in _buttons.size():
		var color := CoffeeRules.COLORS[drink]
		var material := StandardMaterial3D.new()
		material.albedo_color = color * 0.35
		material.emission_enabled = true
		material.emission = color
		_materials.append(material)
		(_buttons[drink].get_node("Plate") as MeshInstance3D).material_override = material
		(_buttons[drink].get_node("Icon") as Sprite3D).texture = CoffeeCups.ICONS[drink]
		(_buttons[drink].get_node("Name") as Label3D).text = CoffeeRules.NAMES[drink]
	light(-1)


## Where the buttons are, in the order of [enum CoffeeRules.Drink].
func button_positions() -> Array[Vector3]:
	var positions: Array[Vector3] = []
	for button: Node3D in _buttons:
		positions.append(button.global_position)
	return positions


## Only on this PC: the button of [param drink] shines, or none with -1.
func light(drink: int) -> void:
	for index in _buttons.size():
		var lit := index == drink
		_materials[index].emission_energy_multiplier = LIT_GLOW if lit else GLOW
		(_buttons[index] as Node3D).scale = Vector3.ONE * (LIT_SCALE if lit else 1.0)
