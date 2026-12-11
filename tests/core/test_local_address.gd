extends GutTest
## Tests for the local network address filter in game/core/local_address.gd (O4-Ok).


func test_accepts_the_three_local_network_ranges() -> void:
	assert_true(LocalAddress.is_local_ipv4("192.168.0.12"))
	assert_true(LocalAddress.is_local_ipv4("10.0.5.20"))
	assert_true(LocalAddress.is_local_ipv4("172.16.0.1"))
	assert_true(LocalAddress.is_local_ipv4("172.31.255.254"))


func test_rejects_addresses_outside_the_local_network() -> void:
	assert_false(LocalAddress.is_local_ipv4("127.0.0.1"), "the PC itself")
	assert_false(LocalAddress.is_local_ipv4("172.32.0.1"), "just past 172.31")
	assert_false(LocalAddress.is_local_ipv4("8.8.8.8"), "internet")
	assert_false(LocalAddress.is_local_ipv4("169.254.10.10"), "no network configured")


func test_rejects_ipv6_and_text() -> void:
	assert_false(LocalAddress.is_local_ipv4("fe80::1"))
	assert_false(LocalAddress.is_local_ipv4("notebook"))
	assert_false(LocalAddress.is_local_ipv4(""))


func test_keeps_only_local_addresses_in_order_without_repeats() -> void:
	var all := PackedStringArray(
		["127.0.0.1", "192.168.0.12", "fe80::1", "10.0.0.7", "192.168.0.12"]
	)
	assert_eq(LocalAddress.local_ipv4s(all), PackedStringArray(["192.168.0.12", "10.0.0.7"]))


func test_shows_every_local_address() -> void:
	var all := PackedStringArray(["127.0.0.1", "192.168.0.12", "10.0.0.7"])
	assert_eq(LocalAddress.shown(all), "192.168.0.12, 10.0.0.7")


func test_shows_a_note_without_a_local_address() -> void:
	var none := PackedStringArray(["127.0.0.1", "fe80::1"])
	assert_eq(LocalAddress.shown(none), "nenhum IP de rede local")
