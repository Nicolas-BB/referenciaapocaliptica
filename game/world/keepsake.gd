class_name Keepsake
extends Node3D
## One of the things of Fabiano (N306-A), built by code (X308-A): a badge, a mug or a wristwatch, a
## little bigger than the real ones, to be found in the dark. The origin is under it, on the floor.
## Only the looks: who has it is up to the [KeepsakeBox].

enum Kind { BADGE, MUG, WATCH }

const PAPER := Color(0.92, 0.91, 0.86)
const BLUE := Color(0.12, 0.3, 0.6)
const SKIN := Color(0.75, 0.55, 0.42)
const DARK := Color(0.07, 0.07, 0.08)
const CLAY := Color(0.72, 0.16, 0.1)
const COFFEE := Color(0.14, 0.07, 0.04)
const STEEL := Color(0.75, 0.76, 0.8)
const LEATHER := Color(0.3, 0.17, 0.09)

@export var kind := Kind.BADGE


func _ready() -> void:
	var boxes := BlockArt.new()
	var rods := BlockArt.new()
	match kind:
		Kind.BADGE:
			_add_badge(boxes)
		Kind.MUG:
			_add_mug(boxes, rods)
		Kind.WATCH:
			_add_watch(boxes, rods)
	boxes.grainy = false
	rods.grainy = false
	boxes.build()
	rods.build(BlockArt.rod())
	add_child(boxes)
	add_child(rods)


## Standing, leaning back a little, with its strap around it on the floor.
func _add_badge(boxes: BlockArt) -> void:
	var lean := Basis(Vector3.RIGHT, -0.35)
	var middle := Vector3(0, 0.14, 0)
	boxes.add(middle, Vector3(0.19, 0.27, 0.012), PAPER, lean)
	boxes.add(middle + lean * Vector3(0, 0.1, 0.004), Vector3(0.19, 0.07, 0.012), BLUE, lean)
	boxes.add(middle + lean * Vector3(0, 0.005, 0.005), Vector3(0.08, 0.09, 0.012), SKIN, lean)
	boxes.add(middle + lean * Vector3(0, 0.04, 0.007), Vector3(0.08, 0.025, 0.012), DARK, lean)
	for line in 2:
		var place := middle + lean * Vector3(0, -0.07 - line * 0.03, 0.005)
		boxes.add(place, Vector3(0.13 - line * 0.04, 0.012, 0.012), DARK, lean)
	for side: float in [-1.0, 1.0]:
		var turn := Basis(Vector3.UP, side * 0.5)
		boxes.add(Vector3(side * 0.09, 0.008, -0.17), Vector3(0.02, 0.006, 0.26), BLUE, turn)
	boxes.add(Vector3(0, 0.008, -0.29), Vector3(0.1, 0.006, 0.02), BLUE)


func _add_mug(boxes: BlockArt, rods: BlockArt) -> void:
	rods.add(Vector3(0, 0.1, 0), Vector3(0.17, 0.2, 0.17), CLAY)
	rods.add(Vector3(0, 0.196, 0), Vector3(0.145, 0.012, 0.145), COFFEE)
	rods.add(Vector3(0, 0.1, 0), Vector3(0.174, 0.05, 0.174), PAPER)
	boxes.add(Vector3(0.115, 0.15, 0), Vector3(0.07, 0.022, 0.026), CLAY)
	boxes.add(Vector3(0.115, 0.055, 0), Vector3(0.07, 0.022, 0.026), CLAY)
	boxes.add(Vector3(0.145, 0.102, 0), Vector3(0.022, 0.115, 0.026), CLAY)


## Lying on its strap, open, with the hands at ten past ten.
func _add_watch(boxes: BlockArt, rods: BlockArt) -> void:
	var lean := Basis(Vector3.RIGHT, 1.0)
	var middle := Vector3(0, 0.11, 0)
	rods.add(middle, Vector3(0.17, 0.035, 0.17), STEEL, lean)
	rods.add(middle + lean.y * 0.013, Vector3(0.14, 0.014, 0.14), PAPER, lean)
	boxes.add(middle + lean.x * 0.09, Vector3(0.02, 0.018, 0.022), STEEL, lean)
	for hand: Vector2 in [Vector2(1.05, 0.055), Vector2(-1.05, 0.04)]:
		var turn := lean * Basis(Vector3.UP, -hand.x)
		var place := middle + lean.y * 0.021 - turn.z * hand.y / 2.0
		boxes.add(place, Vector3(0.012, 0.006, hand.y), DARK, turn)
	for side: float in [-1.0, 1.0]:
		var place := middle + lean.z * side * 0.13
		boxes.add(place, Vector3(0.085, 0.014, 0.12), LEATHER, lean)
