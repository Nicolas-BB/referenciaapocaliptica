extends GutTest
## Confirms that GUT is installed and running.
## Remove once the first real rule in game/core/ has its own tests.


func test_gut_runs() -> void:
	assert_true(true, "GUT should run the test suite")
