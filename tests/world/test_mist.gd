extends GutTest
## Tests for where the low mist goes, in game/world/mist.gd (W86-A).


func test_every_stop_has_mist_out_of_the_way_of_the_bus() -> void:
	for stop in BusRoute.STOPS.size():
		var places := Mist.places(stop)
		assert_gt(places.size(), 15, "stop %d" % stop)
		for place in places:
			assert_gt(absf(place.x), BusRules.WIDTH / 2.0 + Mist.WIDTH.x / 2.0)
			assert_true(CornRules.clearing(stop).has_point(Vector2(place.x, place.z)))


func test_it_is_always_in_the_same_places() -> void:
	assert_eq(Mist.places(1), Mist.places(1))
	assert_ne(Mist.places(1), Mist.places(2))
