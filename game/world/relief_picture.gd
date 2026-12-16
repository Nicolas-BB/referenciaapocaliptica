class_name ReliefPicture
extends MeshInstance3D
## A picture on a wall with real thickness, as the letters of the logo. The mesh is a QuadMesh
## with the picture, standing in front of the wall; this script follows the edge of the picture
## and builds the sides, from the front back to the wall. The sides also cast the shadow.

const COLUMNS := 330  # how finely the edge is followed, on the width of the picture
const EDGE := 0.5  # the alpha where the picture ends

## The sides already built, by picture, size and depth: the same logo shows up more than once.
static var _built: Dictionary[String, ArrayMesh] = {}

## m: from the wall to the front, the same distance this node has from the wall.
@export var depth := 0.03
@export var side_material: Material


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return  # nothing to see
	var quad := mesh as QuadMesh
	var picture := (quad.material as StandardMaterial3D).albedo_texture
	var key := "%s %s %s" % [picture.resource_path, quad.size, depth]
	if not _built.has(key):
		_built[key] = _build(picture.get_image(), quad.size)
	var sides := MeshInstance3D.new()
	sides.mesh = _built[key]
	sides.material_override = side_material
	add_child(sides)


## The sides of the picture, from the front (z = 0) back to the wall.
func _build(picture: Image, size: Vector2) -> ArrayMesh:
	var image: Image = picture.duplicate()
	image.clear_mipmaps()
	image.resize(COLUMNS, roundi(COLUMNS * size.y / size.x), Image.INTERPOLATE_LANCZOS)
	var to_meters := Vector2(size.x, -size.y) / Vector2(image.get_size())
	var middle := Vector2(image.get_size()) / 2.0
	var back := Vector3(0.0, 0.0, -depth)
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for piece in ReliefRules.outline(image, EDGE):
		var start := (piece[0] - middle) * to_meters
		var end := (piece[1] - middle) * to_meters
		var out := (start - end).orthogonal().normalized()  # away from the picture
		var from := Vector3(start.x, start.y, 0.0)
		var to := Vector3(end.x, end.y, 0.0)
		tool.set_normal(Vector3(out.x, out.y, 0.0))
		for corner: Vector3 in [from + back, to, from, from + back, to + back, to]:
			tool.add_vertex(corner)
	return tool.commit()
