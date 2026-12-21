class_name KeyPrompt
extends HBoxContainer
## A line in the middle of the bottom of the screen that asks for a key (H28-A): the key in a red
## square, the text beside it. A line with no key ("Munição cheia") shows only the text.
## The rules give the line as [code][key, text][/code], with an empty key when there is none.


## Shows [param prompt], a [code][key, text][/code] pair from the rules of the game.
func show_prompt(prompt: PackedStringArray) -> void:
	($Key/KeyText as Label).text = prompt[0]
	($Key as Control).visible = not prompt[0].is_empty()
	($Text as Label).text = prompt[1]
