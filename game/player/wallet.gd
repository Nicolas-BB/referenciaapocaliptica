class_name Wallet
extends Node
## The money of a player (N18-A, F13-A). Like the Health node, this node belongs to the
## server, unlike the rest of the player: the server pays the shots (G10-A, N23-A), and its
## Synchronizer sends the value to every PC when it changes (L15-A).
## The PC that owns the player shows "R$ 1.250" above the health bar (H10-A) and, for a
## moment after a gain, "+50" next to it (H11-A). Only the owner sees it (H12-A).
## The owner also hears a cash register when she buys something, with no place in the map
## (X164-A).

const GAIN_TIME := 1.0  # s the "+50" stays on the screen (H11-A)

## Set by the server only.
var money := MoneyRules.START:
	set = _set_money

var _gain := 0  # the money gained while the "+50" shows; it adds up
var _gain_left := 0.0

@onready var _player: Player = get_parent()
@onready var _hud: CanvasLayer = $Hud
@onready var _amount: Label = $Hud/Row/Amount
@onready var _gain_label: Label = $Hud/Row/Gain
@onready var _purchase_sound: AudioStreamPlayer = $PurchaseSound


## Runs after the player set itself and its children to its owner: this node, and its
## Synchronizer, go back to the server, like the Health node (L13-A).
func _enter_tree() -> void:
	set_multiplayer_authority(1)


func _ready() -> void:
	var is_mine := _player.get_multiplayer_authority() == multiplayer.get_unique_id()
	_hud.visible = is_mine
	_gain_label.visible = false
	set_process(is_mine)
	_show_money()


## Server only: the pay for a shot that hit a zombie (G10-A, N23-A), a board or a power-up. The
## class of the player may raise it (N233-A).
func earn(amount: int) -> void:
	var earned := ClassRules.earned(_player.character, amount)
	money += earned
	_player.tally.earned += earned


## What this player pays for something that costs [param price], by her class (N255-A).
func cost(price: int) -> int:
	return ClassRules.cost(_player.character, price)


## True when she has the money for something that costs [param price].
func can_pay(price: int) -> bool:
	return money >= cost(price)


## Server only: pays for something that costs [param price], if there is enough money; true when
## it paid (G14-A).
func spend(price: int) -> bool:
	if price < 0 or not can_pay(price):
		return false
	money -= cost(price)
	return true


## Server only: [param amount] that she had paid comes back, as it was, with no bonus of her class
## (N315-A).
func give_back(amount: int) -> void:
	money += amount


## Owner: the cash register, on the tap of E that asks to buy with enough money, without
## waiting for the server, as the hit marks do (N120-A, L10-A).
func ring_up() -> void:
	_purchase_sound.play()


## Server only: the start of a new match, back to the money of the start (N25-A).
func reset() -> void:
	money = MoneyRules.START


func _process(delta: float) -> void:
	if _gain_left <= 0.0:
		return
	_gain_left -= delta
	if _gain_left <= 0.0:
		_gain = 0
		_gain_label.visible = false


## On every PC, when the server changes the value; on the PC of the owner, a gain shows
## "+50" for a moment.
func _set_money(value: int) -> void:
	if value == money:
		return
	if value > money and is_node_ready() and is_processing():  # only the owner shows it
		_gain += value - money
		_gain_left = GAIN_TIME
	money = value
	if is_node_ready():
		_show_money()


func _show_money() -> void:
	_amount.text = MoneyRules.format(money)
	_gain_label.text = "+%d" % _gain
	_gain_label.visible = _gain_left > 0.0
