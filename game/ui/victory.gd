class_name Victory
extends ColorRect
## The screen of who escaped in the bus (RF-36, E24-A): the wave, how long the match took and the
## numbers of each player. After [constant TIME] s, the server starts a new match. The [GameOver]
## opens and closes it, on every PC.

const TIME := 25.0  # s: enough to read it all, and to take a picture
const FADE_TIME := 1.2  # s for it to show up, after the dark of the tunnel
const NAME_COLOR := Color(1.0, 0.78, 0.2)

var _left := 0.0  # s to the new match
var _shown := 0.0  # s since it opened

@onready var _content: Control = $Content
@onready var _title: Label = $Content/Title
@onready var _match: Label = $Content/Match
@onready var _table: GridContainer = $Content/Table
@onready var _countdown: Label = $Content/Countdown
@onready var _music: AudioStreamPlayer = $Music


func _ready() -> void:
	close()


## [param lines] has the texts of one player each, in the order of [constant Tally.TITLES].
func open(reached: int, seconds: float, lines: Array) -> void:
	_title.text = "VOCÊ ESCAPOU" if lines.size() <= 1 else "VOCÊS ESCAPARAM"
	_match.text = "Onda %d · %s de partida" % [reached, Tally.duration(seconds)]
	for cell in _table.get_children():
		cell.queue_free()
	_table.columns = Tally.TITLES.size()
	for column in Tally.TITLES.size():
		_add(Tally.TITLES[column], column, &"HintLabel")
	for line: PackedStringArray in lines:
		for column in line.size():
			_add(line[column], column)
	_left = TIME
	_shown = 0.0
	show()
	set_process(true)
	_process(0.0)
	_music.play()


func close() -> void:
	hide()
	set_process(false)
	_music.stop()


func _process(delta: float) -> void:
	_left -= delta
	_shown += delta
	_content.modulate.a = clampf(_shown / FADE_TIME, 0.0, 1.0)
	_countdown.text = "Nova partida em %d" % maxi(1, ceili(_left))


func _add(text: String, column: int, look := &"") -> void:
	var cell := Label.new()
	cell.text = text
	cell.theme_type_variation = look
	cell.custom_minimum_size.x = 260.0 if column == 0 else 130.0
	if column > 0:
		cell.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	elif look.is_empty():
		cell.add_theme_color_override(&"font_color", NAME_COLOR)
	_table.add_child(cell)
