class_name WallWeapon
extends Node3D
## A gun on the wall, to buy with a tap on E (RF-22, K6-A): a dark board with the gun of boxes
## on it (X13-A). The origin of the node is on the floor, against the wall, and the board faces
## +Z. Every PC shows it; the Gun of each player finds it by its group, for the text and the
## purchase, which the server decides (L15-A).

const GROUP := &"wall_weapons"

## The gun this wall sells, and the ammo of it.
@export var weapon: WeaponRules.Weapon = WeaponRules.Weapon.DAILY

@onready var _daily: Node3D = $Daily
@onready var _sprint: Node3D = $Sprint


func _ready() -> void:
	_daily.visible = weapon == WeaponRules.Weapon.DAILY
	_sprint.visible = weapon == WeaponRules.Weapon.SPRINT
