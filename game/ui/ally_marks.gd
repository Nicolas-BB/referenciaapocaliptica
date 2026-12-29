class_name AllyMarks
extends Control
## What the Support sees over her colleagues, on her own screen only (H68-A): a bar with the health
## of each one who is hurt, at any distance and through the walls (H66-A, H67-A), the four corners
## around the one her skill heals (H65-A) and how much it healed (H69-A).
## The [Healer] fills in the values, and this node only draws them.

const CORNER_COLOR := Color(0.45, 1.0, 0.6)
const BACK_COLOR := Color(0.0, 0.0, 0.0, 0.7)
const HALF_SIZE := 0.45  # m, from the chest to a corner
const HELD_SHARE := 0.75  # of the size, with the beam on
const HALF_PIXELS := Vector2(16.0, 140.0)  # px, the least and the most, far and near
const CORNER_SHARE := 0.4  # of the half, the length of each line
const CORNER_WIDTH := 3.0  # px
const CLOSE_TIME := 0.12  # s for the corners to close on her
const BAR_WIDTH := 0.8  # m
const BAR_PIXELS := Vector2(40.0, 120.0)  # px, the least and the most
const BAR_HEIGHT := 6.0  # px
const BAR_DROP := 0.19  # m from the middle of the name to the bar
const GAIN_GAP := 8.0  # px from the bar to the number
const NAME_HEIGHT := 0.24  # m, of the name over her head
const NAME_PIXELS := 18.0  # px, the least, to read it from far away

## The colleague with the corners: the one the key would heal, or the one the beam is on.
var marked: Player
## True with the beam on: the corners close.
var held := false
## The colleague with the number, or null.
var healed: Player
var gain := 0
var gain_alpha := 0.0

var _close := 0.0  # 0 with the corners open, 1 with them closed

@onready var _player: Player = owner.get_parent()
@onready var _camera: Camera3D = _player.get_node("Camera3D")


func _process(delta: float) -> void:
	_close = move_toward(_close, 1.0 if held else 0.0, delta / CLOSE_TIME)
	queue_redraw()


func _draw() -> void:
	for other: Player in get_tree().get_nodes_in_group(Player.GROUP):
		if other != _player and other.health.is_standing():
			_draw_health(other)
	if is_instance_valid(marked):
		_draw_corners(Healer.chest_of(marked))


## Under the name. Full, it hides, unless the beam is healing her or just did.
func _draw_health(other: Player) -> void:
	var with_gain := other == healed and gain_alpha > 0.0
	var place := other.tag_position() + Vector3.DOWN * BAR_DROP
	if (other.health.is_full() and not with_gain) or _camera.is_position_behind(place):
		return
	var tag := _camera.unproject_position(other.tag_position())
	var name_height := _pixels(place, NAME_HEIGHT)
	if name_height < NAME_PIXELS:
		name_height = NAME_PIXELS
		_draw_name(other, tag)
	var middle := _camera.unproject_position(place)
	middle.y = maxf(middle.y, tag.y + name_height / 2.0 + BAR_HEIGHT)
	var width := clampf(_pixels(place, BAR_WIDTH), BAR_PIXELS.x, BAR_PIXELS.y)
	var bar := Rect2(middle - Vector2(width, BAR_HEIGHT) / 2.0, Vector2(width, BAR_HEIGHT))
	var share := clampf(float(other.health.health) / other.health.full(), 0.0, 1.0)
	draw_rect(bar.grow(2.0), BACK_COLOR)
	draw_rect(Rect2(bar.position, Vector2(width * share, BAR_HEIGHT)), HealRules.life_color(share))
	if with_gain and gain > 0:
		_draw_gain(Vector2(bar.end.x + GAIN_GAP, middle.y))


## Far away, the name over her head is too small to read: this one goes over it.
func _draw_name(other: Player, middle: Vector2) -> void:
	var font := get_theme_font("font", "HudGain")
	var width := font.get_string_size(
		other.player_name, HORIZONTAL_ALIGNMENT_LEFT, -1, int(NAME_PIXELS)
	)
	var left := middle - Vector2(width.x / 2.0, 0.0)
	_draw_text(other.player_name, left, int(NAME_PIXELS), PlayerRules.SLOT_COLORS[other.slot])


func _draw_gain(left: Vector2) -> void:
	var font_size := get_theme_font_size("font_size", "HudGain")
	_draw_text("+%d" % gain, left, font_size, Color(CORNER_COLOR, gain_alpha))


## With a black outline. [param left] is the middle of its left side.
func _draw_text(text: String, left: Vector2, font_size: int, color: Color) -> void:
	var font := get_theme_font("font", "HudGain")
	var base := left + Vector2(0.0, (font.get_ascent(font_size) - font.get_descent(font_size)) / 2)
	var black := Color(0.0, 0.0, 0.0, color.a)
	draw_string_outline(font, base, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 8, black)
	draw_string(font, base, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


func _draw_corners(chest: Vector3) -> void:
	if _camera.is_position_behind(chest):
		return
	var middle := _camera.unproject_position(chest)
	var half := clampf(_pixels(chest, HALF_SIZE), HALF_PIXELS.x, HALF_PIXELS.y)
	half *= lerpf(1.0, HELD_SHARE, _close)
	var line := half * CORNER_SHARE
	for side: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var corner := middle + side * half
		var points := PackedVector2Array(
			[corner - Vector2(side.x * line, 0.0), corner, corner - Vector2(0.0, side.y * line)]
		)
		draw_polyline(points, BACK_COLOR, CORNER_WIDTH + 3.0)
		draw_polyline(points, CORNER_COLOR, CORNER_WIDTH)


## How many pixels [param meters] take on the screen, at [param place].
func _pixels(place: Vector3, meters: float) -> float:
	var aside := place + _camera.global_basis.x * meters
	return _camera.unproject_position(place).distance_to(_camera.unproject_position(aside))
