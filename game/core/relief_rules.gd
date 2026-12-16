class_name ReliefRules
extends RefCounted
## Pure rules of a picture with thickness, with tests: where its edge goes ("marching squares":
## each square of four pixels says which piece of the edge crosses it).


## The edge of the picture, as pieces of line [from, to] in pixels. Walking from one to the other
## on the screen (y down), the picture stays on the right. Between two pixels, the edge is where
## the alpha would be [param edge] (0 to 1), so it is smooth.
static func outline(image: Image, edge: float) -> Array[PackedVector2Array]:
	var pieces: Array[PackedVector2Array] = []
	var alphas := _alphas(image)
	var width := image.get_width()
	var limit := edge * 255.0
	for y in image.get_height() - 1:
		var row := y * width
		for x in width - 1:
			var a := alphas[row + x]
			var b := alphas[row + x + 1]
			var c := alphas[row + width + x + 1]
			var d := alphas[row + width + x]
			if mini(mini(a, b), mini(c, d)) >= limit or maxi(maxi(a, b), maxi(c, d)) < limit:
				continue  # all inside or all outside
			_cross(Vector2(x + 0.5, y + 0.5), [a, b, c, d], limit, pieces)
	return pieces


## The alpha of each pixel, 0 to 255.
static func _alphas(image: Image) -> PackedByteArray:
	var copy: Image = image.duplicate()
	copy.convert(Image.FORMAT_RGBA8)
	var data := copy.get_data()
	var alphas := PackedByteArray()
	alphas.resize(copy.get_width() * copy.get_height())
	for i in alphas.size():
		alphas[i] = data[i * 4 + 3]
	return alphas


## Goes around the square, clockwise on the screen: the picture begins at some sides and ends at
## others, and each piece of the edge goes from an end back to its beginning.
static func _cross(
	place: Vector2, alphas: Array[int], limit: float, pieces: Array[PackedVector2Array]
) -> void:
	var corners: Array[Vector2] = [Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN]
	var begins: Array[Vector2] = []
	var ends: Array[Vector2] = []
	for i in 4:
		var next := (i + 1) % 4
		if (alphas[i] >= limit) == (alphas[next] >= limit):
			continue
		var share := (limit - alphas[i]) / float(alphas[next] - alphas[i])
		var point := place + corners[i].lerp(corners[next], share)
		if alphas[next] >= limit:
			begins.append(point)
		else:
			ends.append(point)
	if alphas[0] >= limit:  # the walk started inside: the first end belongs to the last beginning
		ends.append(ends.pop_front())
	for i in begins.size():
		pieces.append(PackedVector2Array([ends[i], begins[i]]))
