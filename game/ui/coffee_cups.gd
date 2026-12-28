class_name CoffeeCups
extends Control
## The coffees she drank, by the health (H57-A): a little cup for each one, with 1 to 3 dots under
## it for the level. A coffee she never drank does not show.

## In the order of [enum CoffeeRules.Drink].
const ICONS: Array[Texture2D] = [
	preload("res://assets/ui/coffee/latte.svg"),
	preload("res://assets/ui/coffee/espresso.svg"),
	preload("res://assets/ui/coffee/cappuccino.svg"),
]
const ICON_SIZE := 34.0  # px
const GAP := 12.0  # px between two cups
const DOT_RADIUS := 3.0  # px
const DOT_GAP := 10.0  # px between the middles of two dots
const DOT_DROP := 7.0  # px from the cup to the middle of the dots

var levels := CoffeeRules.none():
	set(value):
		levels = value
		queue_redraw()


func _draw() -> void:
	var left := 0.0
	for drink in levels.size():
		var level := levels[drink]
		if level == 0:
			continue
		var color := CoffeeRules.COLORS[drink]
		var place := Rect2(left, 0.0, ICON_SIZE, ICON_SIZE)
		draw_texture_rect(ICONS[drink], place, false, color)
		var first := place.get_center().x - DOT_GAP * (level - 1) / 2.0
		for dot in level:
			var middle := Vector2(first + DOT_GAP * dot, ICON_SIZE + DOT_DROP)
			draw_circle(middle, DOT_RADIUS + 1.5, Color.BLACK)
			draw_circle(middle, DOT_RADIUS, color)
		left += ICON_SIZE + GAP
