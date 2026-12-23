extends GutTest
## Tests for the limp body of a dead zombie in game/core/limp_body.gd.

const P := LimpBody.Point
const STEP := 1.0 / 60.0
const GRAVITY := 18.0


## A body standing on the floor, with its front to +Z and its left to +X.
func _standing() -> PackedVector3Array:
	var at := PackedVector3Array()
	at.resize(P.size())
	at[P.HIPS] = Vector3(0, 0.95, 0)
	at[P.NECK] = Vector3(0, 1.45, 0)
	at[P.HEAD] = Vector3(0, 1.75, 0.02)
	at[P.LEFT_SHOULDER] = Vector3(0.18, 1.4, 0)
	at[P.LEFT_ELBOW] = Vector3(0.22, 1.15, -0.02)
	at[P.LEFT_HAND] = Vector3(0.24, 0.92, 0.05)
	at[P.RIGHT_SHOULDER] = Vector3(-0.18, 1.4, 0)
	at[P.RIGHT_ELBOW] = Vector3(-0.22, 1.15, -0.02)
	at[P.RIGHT_HAND] = Vector3(-0.24, 0.92, 0.05)
	at[P.LEFT_HIP] = Vector3(0.08, 0.88, 0)
	at[P.LEFT_KNEE] = Vector3(0.1, 0.5, 0.04)
	at[P.LEFT_FOOT] = Vector3(0.1, 0.12, 0)
	at[P.RIGHT_HIP] = Vector3(-0.08, 0.88, 0)
	at[P.RIGHT_KNEE] = Vector3(-0.1, 0.5, 0.04)
	at[P.RIGHT_FOOT] = Vector3(-0.1, 0.12, 0)
	return at


## A flat floor at 0.
func _floor(_from: Vector3, to: Vector3, radius: float) -> Vector3:
	return Vector3(to.x, maxf(to.y, radius), to.z)


func _fall(shove: Vector3) -> LimpBody:
	var body := LimpBody.new(_standing(), Vector3.ZERO, STEP)
	body.push([P.NECK, P.HEAD] as Array[LimpBody.Point], shove, STEP)
	for tick in 150:
		body.step(STEP, GRAVITY, _floor)
	return body


func test_it_ends_lying_on_the_floor() -> void:
	for shove: Vector3 in [Vector3.BACK * 3, Vector3.FORWARD * 3, Vector3.RIGHT * 3]:
		var body := _fall(shove)
		for index in body.points.size():
			assert_between(body.points[index].y, 0.0, 0.5, "point %d" % index)


func test_the_parts_keep_their_lengths() -> void:
	var start := _standing()
	var body := _fall(Vector3(2, 0, 3))
	for stick in LimpBody.STICKS:
		var length := start[stick.x].distance_to(start[stick.y])
		var now := body.points[stick.x].distance_to(body.points[stick.y])
		assert_almost_eq(now, length, 0.03, str(stick))


func test_it_falls_the_way_it_was_pushed() -> void:
	assert_gt(_fall(Vector3.BACK * 5).points[P.HEAD].z, 0.2)
	assert_lt(_fall(Vector3.FORWARD * 5).points[P.HEAD].z, -0.2)


func test_it_stops_moving() -> void:
	var body := _fall(Vector3.BACK * 3)
	var moving := 0
	for tick in 60:
		if body.step(STEP, GRAVITY, _floor):
			moving += 1
	assert_lt(moving, 30)


func test_the_bus_takes_it_along() -> void:
	var body := _fall(Vector3.BACK * 3)
	var before := body.points.duplicate()
	body.carry(Transform3D(Basis(), Vector3(0, 0, -5)))
	for index in before.size():
		assert_almost_eq(body.points[index].z, before[index].z - 5.0, 0.001)


func test_its_front() -> void:
	assert_gt(LimpBody.new(_standing(), Vector3.ZERO, STEP).front().z, 0.9)
