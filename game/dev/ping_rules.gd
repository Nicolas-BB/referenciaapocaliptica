extends RefCounted
## Pure rules of the ping mode (PES-45): the number of a new ping, the one under the crosshair,
## and the text of the file that keeps them (W38-A).
## A ping is a Dictionary: {"id", "text", "piece", "position", "camera", "photo"}.

const AIM_RADIUS := 0.12  # m: how close to a ping the crosshair has to pass
const LABEL_LENGTH := 40  # letters of the text shown over the ping


## One more than the highest number, so a number never goes to two pings.
static func next_id(pings: Array[Dictionary]) -> int:
	var highest := 0
	for ping in pings:
		highest = maxi(highest, ping.id)
	return highest + 1


## The index of the nearest ping on the line from [param from] along [param direction], up to
## [param limit] m away, or -1 when there is none.
static func aimed(
	from: Vector3, direction: Vector3, spots: PackedVector3Array, limit: float
) -> int:
	var best := -1
	var best_distance := limit
	for index in spots.size():
		var ahead := (spots[index] - from).dot(direction)
		if ahead < 0.0 or ahead > best_distance:
			continue
		if spots[index].distance_to(from + direction * ahead) <= AIM_RADIUS:
			best = index
			best_distance = ahead
	return best


## What shows over the ping: the number and the start of the text.
static func label(id: int, text: String) -> String:
	if text.is_empty():
		return str(id)
	var start := text
	if text.length() > LABEL_LENGTH:
		start = text.left(LABEL_LENGTH).strip_edges() + "…"
	return "%d · %s" % [id, start]


static func to_text(pings: Array[Dictionary]) -> String:
	var saved: Array[Dictionary] = []
	for ping in pings:
		var copy := ping.duplicate()
		copy.position = _to_list(ping.position)
		copy.camera = _to_list(ping.camera)
		saved.append(copy)
	return JSON.stringify(saved, "\t", false) + "\n"


## The pings in the text of the file, or null when it is not a list of pings.
static func from_text(text: String) -> Variant:
	var json := JSON.new()
	if json.parse(text) != OK or not (json.data is Array):
		return null
	var pings: Array[Dictionary] = []
	for saved: Variant in json.data:
		if not _is_ping(saved):
			return null
		var ping := (saved as Dictionary).duplicate()
		ping.id = int(ping.id)  # JSON only has numbers with decimals
		ping.position = _to_vector(ping.position)
		ping.camera = _to_vector(ping.camera)
		pings.append(ping)
	return pings


static func _is_ping(saved: Variant) -> bool:
	if not (saved is Dictionary) or not (saved as Dictionary).get("id") is float:
		return false
	for key: String in ["text", "piece", "photo"]:
		if not (saved as Dictionary).get(key) is String:
			return false
	for key: String in ["position", "camera"]:
		var list: Variant = (saved as Dictionary).get(key)
		if not (list is Array) or (list as Array).size() != 3:
			return false
		for number: Variant in list:
			if not number is float:
				return false
	return true


## With 2 decimals: 1 cm is enough to find the place.
static func _to_list(place: Vector3) -> Array[float]:
	return [snappedf(place.x, 0.01), snappedf(place.y, 0.01), snappedf(place.z, 0.01)]


static func _to_vector(list: Array) -> Vector3:
	return Vector3(list[0], list[1], list[2])
