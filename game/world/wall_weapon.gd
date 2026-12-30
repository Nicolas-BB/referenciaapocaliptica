class_name WallWeapon
extends Node3D
## A gun on the wall, to buy with a tap on E (RF-22, K6-A): a dark board with the 3D gun on
## it (X13-A). The origin of the node is on the floor, against the wall, and the board faces
## +Z. Every PC shows it; the Gun of each player finds it by its group, for the text and the
## purchase, which the server decides (L15-A).

const GROUP := &"wall_weapons"

## The gun this wall sells, and the ammo of it.
@export var weapon: WeaponRules.Weapon = WeaponRules.Weapon.DAILY

## The gun on the board, for each one that a wall may sell (G52-Ok).
@onready var _models: Dictionary[int, Node3D] = {
	WeaponRules.Weapon.DAILY: $Daily,
	WeaponRules.Weapon.SPRINT: $Sprint,
	WeaponRules.Weapon.REVOLVER: $Revolver,
	WeaponRules.Weapon.SMG: $Smg,
	WeaponRules.Weapon.RIFLE: $Rifle,
	WeaponRules.Weapon.DOUBLE_BARREL: $DoubleBarrel,
	WeaponRules.Weapon.CROSSBOW: $Crossbow,
}


func _ready() -> void:
	for sold in _models:
		_models[sold].visible = sold == weapon
