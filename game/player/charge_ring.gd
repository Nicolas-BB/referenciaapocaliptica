class_name ChargeRing
extends Control
## The charge of the Deploy, on the PC of the owner: a thin ring around the crosshair that closes
## until the scream starts (H43-A).

const RADIUS := 18.0  # px: outside the crosshair and the "x" of a hit
const WIDTH := 2.0  # px, as thin as the crosshair
const COLOR := Color(1.0, 0.55, 0.15)  # orange, as the waves of the scream (X207-A)
const POINTS := 48

## From 0, nothing, to 1, the whole ring.
var progress := 0.0:
	set(value):
		progress = value
		queue_redraw()


func _draw() -> void:
	if progress <= 0.0:
		return
	var start := -PI / 2.0  # the top
	draw_arc(Vector2.ZERO, RADIUS, start, start + TAU * progress, POINTS, COLOR, WIDTH, true)
