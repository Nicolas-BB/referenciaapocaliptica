extends SceneTree
## Makes the 3D guns that are drawn by code (X284-Ok), and saves them in assets/weapons/. Run it
## after a change in a drawing, and commit what it saves:
## godot --headless --path . -s res://game/dev/weapons/build_weapons.gd
## The shapes are our own, after looking at photos of real guns of each kind: nothing is copied
## from another game or model. In each gun, the hand holds the grip near the origin. Everything is
## in millimetres, and the outlines are texts with "forward up" for each point.

const Builder := preload("res://game/dev/weapons/solid_builder.gd")
const FOLDER := "res://assets/weapons/"
const MATERIALS: Array[StringName] = [
	&"steel", &"nickel", &"wood", &"grip", &"yellow", &"brass", &"red", &"hole"
]
const BOTH: Array[float] = [-1.0, 1.0]  # the left side and the right one


func _initialize() -> void:
	var materials := {}
	for material in MATERIALS:
		materials[material] = load("%smaterials/%s.tres" % [FOLDER, material])
	var guns := {
		"revolver": _revolver(), "smg": _smg(), "rifle": _rifle(), "double_barrel": _double()
	}
	for gun: String in guns:
		var builder: Builder = guns[gun]
		var triangles := builder.triangles()
		var mesh := builder.build(materials)
		var path := "%s%s.res" % [FOLDER, gun]
		var error := ResourceSaver.save(mesh, path, ResourceSaver.FLAG_COMPRESS)
		print("%s: %d triangles, %s, %s" % [gun, triangles, mesh.get_aabb(), error_string(error)])
	quit()


## Trovão: a big nickel revolver with a dark wood grip.
func _revolver() -> Builder:
	var b := Builder.new()
	var frame := "-14 4, -26 22, -26 36, -14 52, -4 66, 92 66, 92 12, 80 2, 30 2, 12 -4, 0 -4"
	b.side(&"nickel", frame, 20, 3, 2)
	# The cylinder, with its flutes, and the brass of the bullets behind it.
	var drum := PackedVector2Array()
	for step in 72:
		var angle := TAU * step / 72.0
		var dent := maxf(0.0, cos(angle * 6.0) - 0.35) * 5.5
		drum.append(Vector2(0.0, 38.0) + Vector2.from_angle(angle) * (22.5 - dent))
	b.front(&"nickel", drum, 34, 76, 1)
	b.turned(&"nickel", Vector2(0, 38), "24 0, 24 22, 34 22.5", 36)
	for bullet in 6:
		var spot := Vector2(0.0, 38.0) + Vector2.from_angle(TAU * (bullet + 0.5) / 6.0) * 14.5
		b.turned(&"brass", spot, "21.5 0, 21.5 5.5, 26 5.5", 10)
	# The barrel, the weight under it and the rib on top, with its slots.
	var bore := Vector2(0, 50)
	b.turned(&"nickel", bore, "90 12.5, 232 11.8, 234.5 10, 234.5 6, 225 5.6", 24)
	b.turned(&"hole", bore, "226 5.8, 226 0", 12)
	b.side(&"nickel", "90 18, 216 18, 228 26, 232 42, 90 44", 16, 5, 3)
	b.box(&"nickel", Vector3(0, 67.5, 160), Vector3(8, 4, 142), 0.8)
	for post in 5:
		b.box(&"nickel", Vector3(0, 62.5, 96 + post * 31), Vector3(8, 8, 14), 0.5)
	b.side(&"steel", "196 69, 226 69, 222 79.5, 216 79.5", 3.5, 0.4)
	b.side(&"red", "200 71.5, 212.5 79, 215.5 79, 203.5 70.5", 3.8, 0.2)
	for side in BOTH:
		b.box(&"steel", Vector3(5 * side, 71.5, 2), Vector3(5.5, 11, 10), 0.6)
	b.box(&"steel", Vector3(0, 67.5, 5), Vector3(16, 5, 22), 0.8)
	# The hammer, the trigger and its guard.
	b.side(&"steel", "-6 44, -18 52, -24 66, -40 73, -40 77, -22 77, -12 70, -2 64", 8)
	b.strip(&"nickel", "12 0, 10 -20, 22 -30, 50 -30, 62 -18, 66 6", 3.5, 10)
	b.strip(&"steel", "40 6, 38 -8, 30 -16, 32 -22", 5, 6)
	# The latch and the screws, and the grip.
	b.box(&"steel", Vector3(-11.5, 36, 10), Vector3(4, 11, 15))
	b.pin(&"steel", Vector2(82, 12), 3.2, 21.5)
	b.pin(&"steel", Vector2(4, 10), 3, 21.5)
	var grip := "-10 34, -42 34, -34 -10, -66 -82, -12 -92, -4 -36, 20 -12, 8 8"
	b.side(&"wood", grip, 34, 9, 4, 0, 2)
	for side in BOTH:
		b.pin(&"brass", Vector2(-15, 2), 5.5, 3, 16.5 * side)
		b.pin(&"steel", Vector2(-28, -44), 3, 2, 16.5 * side)
	return b


## Marimbondo: a small black submachine gun, with yellow stripes, and the magazine in the grip.
func _smg() -> Builder:
	var b := Builder.new()
	var body := "-110 20, -110 62, -100 72, 132 72, 140 64, 140 26, 60 14, -60 14"
	b.side(&"steel", body, 40, 4, 2)
	b.side(&"steel", "-104 70, -92 80, 118 80, 132 70", 30, 4, 2)
	# The stripes, the pressed ribs and the window where the shells leave, on the right.
	for stripe in 3:
		var start := -92.0 + stripe * 20.0
		var band := [start, start + 9.0, start + 21.0, start + 12.0]
		b.side(&"yellow", "%f 22, %f 22, %f 60, %f 60" % band, 41.2, 0.3)
	for side in BOTH:
		for rib in 2:
			b.box(&"steel", Vector3(19.5 * side, 30 + rib * 10, 80), Vector3(4, 4, 90), 1.2)
	b.box(&"hole", Vector3(19.5, 58, 32), Vector3(2, 14, 46), 0.4)
	b.box(&"nickel", Vector3(19, 58, 26), Vector3(4, 10, 30), 0.6)
	# The knob on top, and the sights.
	b.box(&"hole", Vector3(0, 80.2, 50), Vector3(6, 1, 90), 0.2)
	b.box(&"steel", Vector3(0, 86, 72), Vector3(7, 14, 7))
	b.pin(&"steel", Vector2(72, 93.5), 5.5, 20)
	for side in BOTH:
		b.side(&"steel", "106 78, 126 78, 123 98, 112 98", 3, 0.6, 1, 8.5 * side)
		b.side(&"steel", "-98 74, -74 74, -80 98, -92 98", 3, 0.6, 1, 8.5 * side)
	b.box(&"steel", Vector3(0, 86, 116), Vector3(2.5, 18, 4), 0.4)
	b.box(&"steel", Vector3(0, 80, -86), Vector3(17, 10, 6), 0.6)
	# The barrel, and the ribbed piece for the other hand.
	var guard := "-17 28, 17 28, 21 44, 17 66, -17 66, -21 44"
	b.front(&"grip", guard, 138, 212, 3, 2, 1)
	for rib in 6:
		var start := 144 + rib * 11
		b.front(
			&"grip", "-18 27, 18 27, 22.5 44, 18 67, -18 67, -22.5 44", start, start + 5, 1, 1, 1
		)
	var barrel := "205 0, 205 14, 226 14, 228 12, 228 8, 284 8, 286 7.2, 286 4.8, 276 4.6"
	b.turned(&"steel", Vector2(0, 48), barrel)
	b.turned(&"hole", Vector2(0, 48), "277 4.8, 277 0", 12)
	# The grip, with the magazine through it, the trigger and its guard.
	b.side(&"grip", "-30 18, -36 -10, -30 -30, -34 -78, 12 -78, 14 -10, 18 18", 32, 8, 3, 0, 1)
	for line in 7:
		b.box(&"grip", Vector3(0, -18 - line * 8, -10), Vector3(33.2, 3, 32), 0.8)
	b.side(&"steel", "-26 -70, -30 -158, 4 -160, 7 -70", 21, 2)
	b.side(&"yellow", "-31.5 -150, -32 -163, 5.5 -165, 5 -152", 25, 2)
	b.strip(&"steel", "12 -30, 30 -34, 58 -30, 66 -14, 66 18", 3.5, 12)
	b.strip(&"steel", "34 16, 36 2, 30 -10, 34 -20", 5, 7)
	# The folded stock behind.
	b.box(&"steel", Vector3(0, 44, -114), Vector3(34, 44, 10), 2)
	for side in BOTH:
		b.strip(&"steel", "-112 40, -150 36, -152 -20, -148 -50", 7, 6, 12 * side)
	b.box(&"grip", Vector3(0, -14, -153), Vector3(32, 86, 10), 3)
	return b


## Sertão: a long battle rifle of steel and wood.
func _rifle() -> Builder:
	var b := Builder.new()
	var receiver := "-85 26, -85 58, -70 72, 120 72, 134 66, 134 12, 40 12, 26 4, -50 4"
	b.side(&"steel", receiver, 36, 4, 2)
	b.side(&"steel", "-74 70, -64 82, 108 82, 122 70", 26, 5, 3)
	b.box(&"hole", Vector3(17.5, 58, 56), Vector3(2, 16, 66), 0.4)
	b.box(&"nickel", Vector3(17.2, 58, 46), Vector3(4, 12, 46), 0.8)
	b.box(&"steel", Vector3(26, 58, 87), Vector3(28, 8, 10), 2)
	for spot: Vector2 in [Vector2(118, 24), Vector2(-40, 16), Vector2(-62, 40)]:
		b.pin(&"steel", spot, 4.2, 38.5)
	# The wood around the barrel, in two pieces, with slots for the heat.
	b.front(&"wood", "-18 22, 18 22, 23 36, 21 56, -21 56, -23 36", 132, 350, 4, 3, 2)
	b.front(&"wood", "-19 58, 19 58, 16 78, -16 78", 132, 330, 3, 2, 2)
	for side in BOTH:
		for slot in 4:
			b.box(&"hole", Vector3(19 * side, 47.5, 176 + slot * 42), Vector3(7, 6, 26), 1.5)
	b.box(&"steel", Vector3(0, 47, 354), Vector3(40, 50, 10), 4)
	var bore := Vector2(0, 50)
	b.turned(
		&"steel", bore, "350 9.5, 500 8.2, 500 11.5, 503 12.5, 548 12.5, 551 11, 551 5.5, 540 5"
	)
	b.turned(&"hole", bore, "541 5.2, 541 0", 12)
	for cut in 3:
		b.box(&"hole", Vector3(0, 50, 511 + cut * 13), Vector3(25.6, 5, 6), 0.4)
	b.turned(&"steel", Vector2(0, 70), "326 0, 326 7.2, 424 7.2, 428 5.5, 428 0", 14)
	# The front sight on its tower, and the one behind, on the lid.
	b.side(&"steel", "402 46, 440 46, 434 84, 414 84", 14, 2)
	for side in BOTH:
		b.side(&"steel", "414 80, 434 80, 431 103, 420 103", 2.8, 0.6, 1, 7 * side)
		b.side(&"steel", "-60 78, -34 78, -40 101, -52 101", 3.5, 0.6, 1, 8.5 * side)
	b.box(&"steel", Vector3(0, 90, 425), Vector3(2.4, 18, 3), 0.3)
	b.box(&"steel", Vector3(0, 85, -46), Vector3(18, 10, 6), 0.6)
	# The magazine, a little bent forward.
	b.side(&"steel", "50 14, 54 -40, 68 -98, 116 -86, 106 -36, 106 14", 25, 3, 2)
	for rib in 2:
		var start := 70 + rib * 18
		b.strip(&"steel", "%d 6, %d -40, %d -80" % [start, start + 4, start + 14], 5, 28)
	b.box(&"steel", Vector3(0, 2, 42), Vector3(12, 20, 6))
	# The grip, the trigger and its guard, and the stock.
	b.side(&"wood", "-52 8, -54 -24, -84 -88, -48 -98, -18 -24, -12 8", 32, 9, 4, 0, 2)
	b.strip(&"steel", "-16 -18, -4 -30, 22 -30, 36 -20, 38 8", 3.5, 12)
	b.strip(&"steel", "10 6, 12 -6, 6 -14, 10 -22", 5, 7)
	var stock := "-76 18, -78 66, -180 58, -326 54, -326 -74, -200 -26, -120 12"
	b.side(&"wood", stock, 36, 11, 4, 0, 2)
	b.side(&"grip", "-298 53, -322 48, -322 -66, -298 -60", 38, 5, 3)
	return b


## Coice: a short shotgun with two barrels side by side.
func _double() -> Builder:
	var b := Builder.new()
	for side in BOTH:
		var barrel := Vector2(12.5 * side, 52)
		b.turned(&"steel", barrel, "60 14.5, 140 12.8, 352 11.8, 354 10.8, 354 9.2, 338 9", 24)
		b.turned(&"hole", barrel, "339 9.2, 339 0", 14)
		b.pin(&"brass", Vector2(30, 26), 4, 2, 20.5 * side)
		b.pin(&"steel", Vector2(52, 22), 5.5, 2, 20.5 * side)
		# A hammer on each side.
		var hammer := "-4 30, -14 46, -12 62, -28 74, -24 80, -6 74, 4 60, 8 36"
		b.side(&"steel", hammer, 7, 1.5, 1, 20.5 * side, 1)
	b.box(&"steel", Vector3(0, 62, 210), Vector3(7, 4, 290))
	b.box(&"steel", Vector3(0, 44, 210), Vector3(10, 8, 284))
	b.turned(&"brass", Vector2(0, 66.5), "340 0, 340 2.2, 346 2.2, 346 0", 10)
	# The body, brighter than the barrels, with the lever that opens it.
	var body := "-36 24, -36 46, -16 62, 10 68, 62 68, 62 40, 74 34, 74 18, 60 12, -20 12"
	b.side(&"nickel", body, 40, 4, 3)
	b.strip(&"steel", "6 69, -10 69, -30 62, -44 56", 5, 10)
	# The wood under the barrels, and the short grip.
	b.side(&"wood", "72 12, 72 52, 252 52, 240 28, 160 18", 44, 10, 4, 0, 2)
	var grip := "-24 10, -26 56, -84 40, -124 -10, -156 -70, -114 -88, -88 -40, -56 0"
	b.side(&"wood", grip, 34, 12, 4, 0, 2)
	b.box(&"steel", Vector3(0, 9, 10), Vector3(18, 8, 80), 2)
	b.strip(&"steel", "-26 8, -24 -14, -10 -26, 20 -26, 36 -14, 42 8", 3.5, 11)
	for trigger in 2:
		var start := trigger * 18
		b.strip(
			&"steel", "%d 8, %d -4, %d -12, %d -19" % [start + 2, start + 2, start - 4, start], 4, 6
		)
	return b
