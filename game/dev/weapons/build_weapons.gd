extends SceneTree
## Makes the 3D guns that are drawn by code (X284-Ok), and saves them in assets/weapons/. Run it
## after a change in a drawing, and commit what it saves:
## godot --headless --path . -s res://game/dev/weapons/build_weapons.gd
## The shapes are our own: nothing is copied from another game or model. In each gun, the hand holds
## the grip near the origin. Everything is in millimetres, and the outlines are texts with
## "forward up" for each point. The arrow and the grenade, which fly, are here too.

const Builder := preload("res://game/dev/weapons/solid_builder.gd")
const FOLDER := "res://assets/weapons/"
const MATERIALS: Array[StringName] = [
	&"steel",
	&"nickel",
	&"wood",
	&"grip",
	&"yellow",
	&"brass",
	&"red",
	&"hole",
	&"olive",
	&"lens",
	&"white",
	&"green",
]
const BOTH: Array[float] = [-1.0, 1.0]  # the left side and the right one


func _initialize() -> void:
	var materials := {}
	for material in MATERIALS:
		materials[material] = load("%smaterials/%s.tres" % [FOLDER, material])
	var guns := {
		"revolver": _revolver(),
		"smg": _smg(),
		"rifle": _rifle(),
		"double_barrel": _double(),
		"sniper": _sniper(),
		"heavy": _heavy(),
		"crossbow": _crossbow(),
		"launcher": _launcher(),
		"arrow": _arrow(),
		"grenade": _grenade(),
		"heal_gun": _heal_gun(),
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


## Gavião: a long green rifle with a bolt on the right and a big scope.
func _sniper() -> Builder:
	var b := Builder.new()
	b.side(&"olive", "-90 20, -86 48, 336 48, 346 40, 338 24, 180 10, 60 0, -40 0", 42, 8, 3, 0, 1)
	var stock := "-20 46, -150 42, -190 47, -214 64, -300 64, -326 56, -326 -74, -296 -74, -226 -24"
	b.side(&"olive", stock + ", -120 4, -20 4", 38, 9, 3, 0, 1)
	b.side(&"grip", "-318 58, -340 52, -340 -72, -318 -78", 40, 5, 3)
	b.side(&"olive", "-50 8, -56 -20, -84 -88, -46 -96, -16 -28, -8 6", 34, 9, 4, 0, 2)
	for side in BOTH:
		for slot in 4:
			b.box(&"hole", Vector3(19.5 * side, 30, 150 + slot * 44), Vector3(5, 8, 28), 1.5)
		# The two legs, folded under the front.
		b.box(&"steel", Vector3(13 * side, 11, 250), Vector3(7, 7, 170), 1.5)
		b.box(&"grip", Vector3(13 * side, 11, 160), Vector3(10, 10, 22), 2)
	# The tube of the bolt, its window, the ball in the hand, and the barrel.
	var bore := Vector2(0, 58)
	b.turned(&"steel", bore, "-96 0, -96 13, -90 17, 130 17, 136 13, 136 0", 24)
	b.box(&"hole", Vector3(14.5, 60, 66), Vector3(6, 14, 62), 1)
	b.box(&"nickel", Vector3(14, 60, 58), Vector3(6, 10, 40), 1)
	b.box(&"steel", Vector3(28, 50, -42), Vector3(34, 8, 9), 2)
	b.turned(&"steel", Vector2(46, 45), "-55 0, -52 7, -42 10.5, -32 7, -29 0", 14)
	var barrel := "130 13, 240 11, 640 9, 640 14, 644 15, 700 15, 704 13, 704 6, 690 5"
	b.turned(&"steel", bore, barrel, 22)
	b.turned(&"hole", bore, "691 5.2, 691 0", 12)
	for cut in 3:
		b.box(&"hole", Vector3(0, 58, 654 + cut * 16), Vector3(30.6, 6, 7), 0.4)
	# The scope, with a glass at each end and two knobs.
	var tube := Vector2(0, 110)
	var shape := "-62 17, -74 18, -74 22, -28 22, -10 15, 128 15, 152 27, 234 29, 238 27, 238 25"
	b.turned(&"grip", tube, shape + ", 226 25", 28)
	b.turned(&"lens", tube, "-63 0, -63 17.4", 20)
	b.turned(&"lens", tube, "227 25.2, 227 0", 24)
	b.box(&"grip", Vector3(0, 130, 52), Vector3(18, 14, 18), 4)
	b.pin(&"grip", Vector2(52, 110), 9, 16, 21)
	b.box(&"steel", Vector3(0, 76, 52), Vector3(14, 6, 170))
	for mount: float in [-6.0, 108.0]:
		b.box(&"steel", Vector3(0, 86, mount), Vector3(15, 22, 18), 2)
		b.turned(
			&"steel",
			tube,
			"%f 15, %f 18.5, %f 18.5, %f 15" % [mount - 9, mount - 9, mount + 9, mount + 9],
			22
		)
	# The magazine, the trigger and its guard.
	b.side(&"steel", "62 6, 66 -40, 134 -34, 130 6", 26, 3, 2)
	b.strip(&"steel", "-16 -18, -4 -30, 26 -30, 42 -20, 46 6", 3.5, 12)
	b.strip(&"steel", "12 6, 14 -6, 8 -14, 12 -22", 5, 7)
	return b


## Britadeira: a heavy machine gun of steel, with a green box and its belt of bullets on the left.
func _heavy() -> Builder:
	var b := Builder.new()
	b.side(&"steel", "-130 14, -130 68, -112 80, 172 80, 190 68, 190 14, 120 4, -60 4", 54, 5, 3)
	b.side(&"steel", "-104 78, -90 98, 128 98, 156 78", 42, 5, 3)
	for groove in 4:
		b.box(&"hole", Vector3(0, 98, -54 + groove * 46), Vector3(26, 1.6, 28), 0.4)
	b.box(&"hole", Vector3(27, 50, 40), Vector3(2, 18, 80), 0.4)
	for spot: Vector2 in [Vector2(-104, 32), Vector2(-60, 20), Vector2(160, 24), Vector2(150, 60)]:
		b.pin(&"nickel", spot, 5, 56)
	b.box(&"steel", Vector3(36, 40, -20), Vector3(26, 9, 14), 2)
	b.strip(&"grip", "66 96, 74 132, 96 142, 170 142, 186 130, 188 80", 13, 18)
	# The barrel in its cage with holes, the gas tube under it and the cone at the end.
	var bore := Vector2(0, 52)
	b.turned(&"steel", bore, "188 25, 424 25, 430 21, 430 12, 566 11, 580 13", 24)
	b.turned(&"steel", bore, "580 13, 584 15, 640 21, 646 20, 646 14, 616 7", 22)
	b.turned(&"hole", bore, "617 7.4, 617 0", 12)
	for side in BOTH:
		for slot in 5:
			b.box(&"hole", Vector3(23 * side, 52, 222 + slot * 42), Vector3(6, 13, 27), 2)
	for slot in 5:
		b.box(&"hole", Vector3(0, 75, 222 + slot * 42), Vector3(13, 6, 27), 2)
	b.turned(&"steel", Vector2(0, 16), "180 10, 396 10, 402 6, 402 0", 14)
	b.box(&"steel", Vector3(0, 34, 410), Vector3(18, 46, 14), 2)
	b.side(&"steel", "446 60, 470 60, 464 106, 454 106", 5, 0.8)
	b.side(&"steel", "-86 94, -60 94, -66 114, -80 114", 20, 1)
	b.box(&"hole", Vector3(0, 110, -73), Vector3(6, 9, 28), 0.5)
	# The two legs, folded back.
	for side in BOTH:
		b.box(&"steel", Vector3(17 * side, 4, 312), Vector3(9, 9, 190), 2)
		b.box(&"grip", Vector3(17 * side, 4, 212), Vector3(14, 14, 24), 3)
	# The box, and the bullets that climb from it to the lid.
	b.side(&"olive", "16 0, 16 -108, 136 -108, 136 0", 96, 6, 2, -20)
	b.side(&"yellow", "15 -34, 15 -46, 137 -46, 137 -34", 96.6, 0.4, 1, -20)
	b.box(&"steel", Vector3(-20, 1, 76), Vector3(98, 7, 124), 2)
	for bullet in 8:
		var climb := bullet / 7.0
		var spot := Vector2(-27.0 - 32.0 * sin(PI * (0.25 + 0.75 * climb)), 4.0 + 70.0 * climb)
		b.turned(&"brass", spot, "34 0, 34 5.6, 82 5.6, 86 4, 92 4", 10)
		b.turned(&"nickel", spot, "92 4, 104 2.4, 110 0", 10)
	# The grip, the trigger and its guard, and the stock.
	b.side(&"grip", "-52 10, -58 -20, -86 -86, -46 -94, -18 -24, -10 10", 34, 9, 4, 0, 2)
	b.strip(&"steel", "-16 -14, -6 -32, 24 -32, 38 -20, 40 6", 4, 13)
	b.strip(&"steel", "12 6, 14 -6, 8 -14, 12 -23", 5, 8)
	var stock := "-126 70, -190 74, -330 70, -330 -66, -300 -66, -226 -8, -126 16"
	b.side(&"grip", stock, 42, 10, 3, 0, 1)
	b.box(&"steel", Vector3(0, 2, -332), Vector3(44, 130, 8), 3)
	return b


## Ferrão: a wooden crossbow with a steel bow, drawn. The arrow on it is another piece.
func _crossbow() -> Builder:
	var b := Builder.new()
	b.side(
		&"wood",
		"-92 16, -84 50, 60 54, 306 54, 316 46, 300 32, 130 22, 60 8, -30 4",
		38,
		8,
		3,
		0,
		1
	)
	var stock := "-10 6, -10 52, -180 50, -316 56, -316 -64, -290 -64, -200 -18, -120 4"
	b.side(&"wood", stock, 36, 11, 4, 0, 2)
	b.side(&"grip", "-306 52, -330 48, -330 -58, -306 -66", 38, 5, 3)
	b.side(&"wood", "-52 8, -54 -24, -84 -88, -48 -98, -18 -24, -12 8", 32, 9, 4, 0, 2)
	# The rail of the arrow, with its groove, and the nut that holds the string.
	b.box(&"steel", Vector3(0, 56, 130), Vector3(18, 7, 372), 1.5)
	b.box(&"hole", Vector3(0, 59.6, 160), Vector3(5, 1, 310), 0.2)
	b.side(&"steel", "8 54, 10 74, 34 78, 56 70, 60 54", 20, 3, 2)
	# The bow, the piece that holds it, and the string.
	b.box(&"steel", Vector3(0, 46, 306), Vector3(56, 34, 34), 5)
	for side in BOTH:
		var bow := "%d 304, %d 306, %d 278, %d 222, %d 180"
		var spots: Array = [10, 110, 200, 256, 272].map(func(x: int) -> int: return x * int(side))
		b.flat_strip(&"steel", bow % spots, 11, 35, 57)
		b.flat_strip(
			&"grip", "%d 62, %d 122, %d 183" % [2 * side, 137 * side, 271 * side], 3.5, 61, 65
		)
		b.turned(&"nickel", Vector2(271 * side, 63), "174 0, 174 6, 190 6, 190 0", 10)
		b.pin(&"nickel", Vector2(306, 46), 5, 4, 28 * side)
		b.pin(&"nickel", Vector2(20, 28), 4.5, 3, 19 * side)
	b.flat_strip(&"steel", "-24 316, -34 366, -18 388, 18 388, 34 366, 24 316", 7, 40, 48)
	# A small sight in a tube, the trigger and its guard.
	b.box(&"steel", Vector3(0, 80, 14), Vector3(12, 12, 40), 2)
	b.turned(&"grip", Vector2(0, 100), "-26 12, -34 12, -34 16, 64 16, 64 12, 56 12", 22)
	b.turned(&"lens", Vector2(0, 100), "-27 0, -27 12.4", 18)
	b.turned(&"lens", Vector2(0, 100), "57 12.4, 57 0", 18)
	b.strip(&"steel", "-16 -18, -4 -30, 26 -30, 42 -20, 46 6", 3.5, 12)
	b.strip(&"steel", "12 6, 14 -6, 8 -14, 12 -22", 5, 7)
	return b


## Rojão: a short grenade launcher, with the four grenades in a drum.
func _launcher() -> Builder:
	var b := Builder.new()
	# The frame around the drum, open at the sides.
	b.side(&"steel", "-70 8, -70 74, -46 108, 28 114, 36 104, 36 -8, 24 -18, -40 0", 46, 5, 3)
	b.side(&"steel", "20 100, 20 116, 176 116, 190 104, 176 100", 30, 4, 2)
	b.side(&"steel", "20 -20, 20 -8, 176 -8, 176 -20", 26, 3, 2)
	b.side(&"steel", "170 -20, 170 114, 190 106, 200 90, 200 -4, 190 -20", 46, 4, 2)
	var drum := PackedVector2Array()
	for step in 72:
		var angle := TAU * step / 72.0
		var dent := maxf(0.0, cos(angle * 4.0 + PI) - 0.45) * 13.0
		drum.append(Vector2(0.0, 46.0) + Vector2.from_angle(angle) * (54.0 - dent))
	b.front(&"olive", drum, 42, 160, 3, 2)
	for grenade in 4:
		var spot := Vector2(0.0, 46.0) + Vector2.from_angle(TAU * (grenade + 0.5) / 4.0) * 31.0
		b.turned(&"yellow", spot, "158 17, 163 16, 168 9, 169 0", 16)
		b.turned(&"brass", spot, "38 0, 38 18, 44 18", 16)
	# The barrel, short and wide, with the handle for the other hand.
	var bore := Vector2(0, 74)
	b.turned(&"steel", bore, "196 27, 372 27, 376 31, 404 31, 408 29, 408 23, 380 22", 28)
	b.turned(&"hole", bore, "381 22.4, 381 0", 18)
	b.front(&"olive", "-24 38, 24 38, 33 56, 31 92, -31 92, -33 56", 212, 346, 5, 3, 1)
	for side in BOTH:
		for slot in 3:
			b.box(&"hole", Vector3(31 * side, 72, 244 + slot * 36), Vector3(5, 10, 20), 2)
	b.side(&"olive", "256 44, 250 -30, 244 -66, 288 -66, 290 -30, 298 44", 34, 9, 3, 0, 2)
	# The two sights.
	for side in BOTH:
		b.side(&"steel", "-36 100, -8 104, -12 138, -30 138", 3.5, 0.6, 1, 11 * side)
	b.box(&"steel", Vector3(0, 116, -22), Vector3(22, 8, 8), 1)
	b.side(&"steel", "384 98, 400 98, 397 134, 389 134", 4, 0.6)
	# The grip, the trigger and its guard, and the stock on a tube.
	b.side(&"grip", "-52 14, -56 -20, -84 -88, -46 -96, -18 -26, -8 14", 34, 9, 4, 0, 2)
	b.strip(&"steel", "-16 -14, -6 -34, 20 -36, 34 -28, 36 -10", 4, 13)
	b.strip(&"steel", "10 4, 12 -8, 6 -16, 10 -25", 5, 8)
	b.turned(&"steel", Vector2(0, 56), "-262 0, -262 13, -66 13, -66 0", 16)
	b.side(&"grip", "-236 76, -276 78, -276 -58, -254 -58, -236 20", 40, 7, 3)
	return b


## The healing device of the Support: a white pistol with a green cross and a round, green mouth.
func _heal_gun() -> Builder:
	var b := Builder.new()
	b.side(
		&"white", "-52 16, -58 50, -40 78, 96 78, 118 66, 118 22, 100 10, -30 10", 50, 9, 4, 0, 2
	)
	b.side(&"grip", "-30 6, -30 14, 96 14, 96 6", 40, 3, 2)
	# The crosses, on both sides and on the back, for her to see.
	for side in BOTH:
		b.box(&"green", Vector3(25 * side, 45, 14), Vector3(3, 11, 34), 0.8)
		b.box(&"green", Vector3(25 * side, 45, 14), Vector3(3.2, 34, 11), 0.8)
	b.box(&"green", Vector3(0, 46, -56), Vector3(28, 9, 5), 1)
	b.box(&"green", Vector3(0, 46, -56.2), Vector3(9, 28, 5), 1)
	# The tank of green liquid on top, held by two rings.
	var tank := Vector2(0, 88)
	b.turned(&"green", tank, "-24 0, -24 10, -20 14, 62 14, 66 10, 66 0", 20)
	for ring in 2:
		var back := -10 + ring * 50
		b.turned(
			&"white", tank, "%d 13, %d 17, %d 17, %d 13" % [back, back, back + 9, back + 9], 20
		)
	# The mouth: three prongs around the glass where the beam leaves.
	var bore := Vector2(0, 45)
	b.turned(&"nickel", bore, "112 24, 134 24, 138 20, 138 12", 24)
	b.turned(&"green", bore, "134 0, 134 13, 172 13, 184 8, 188 0", 18)
	for prong in 3:
		var angle := TAU * prong / 3.0 + PI / 2.0
		var spot := bore + Vector2.from_angle(angle) * 23.0
		b.turned(&"white", spot, "120 0, 120 6, 186 5, 200 2, 200 0", 10)
	# The grip and the trigger with its guard.
	b.side(&"white", "-34 16, -40 -14, -62 -80, -22 -88, -4 -24, 6 16", 36, 9, 4, 0, 2)
	b.side(&"grip", "-44 -30, -60 -74, -26 -81, -12 -34", 38, 4, 2)
	b.strip(&"white", "-8 -16, 4 -30, 30 -32, 42 -20, 44 10", 4, 13)
	b.strip(&"green", "18 8, 20 -4, 14 -12, 18 -21", 5, 8)
	return b


## The arrow of the Ferrão, with its tip at the origin.
func _arrow() -> Builder:
	var b := Builder.new()
	b.turned(&"grip", Vector2.ZERO, "-280 0, -280 3.2, -30 3.2", 8)
	b.turned(&"nickel", Vector2.ZERO, "-34 3.2, -30 6, 0 0", 8)
	for side in BOTH:
		var fin := "-274 %f, -270 %f, -232 %f, -206 %f"
		b.side(&"red", fin % [2 * side, 15 * side, 15 * side, 2 * side], 1.6, 0.2)
		b.box(&"red", Vector3(8.5 * side, 0, -248), Vector3(13, 1.6, 44), 0.3)
	return b


## A grenade of the Rojão, bigger than a real one, to be seen in the air.
func _grenade() -> Builder:
	var b := Builder.new()
	b.turned(&"steel", Vector2.ZERO, "-60 0, -60 26, -4 26, -4 27, 4 27", 18)
	b.turned(&"yellow", Vector2.ZERO, "4 27, 24 25, 44 16, 54 6, 56 0", 18)
	return b
