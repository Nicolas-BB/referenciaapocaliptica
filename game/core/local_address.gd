class_name LocalAddress
extends RefCounted
## Picks the addresses that other PCs on the local network can use to join (O4-Ok).


## True for IPv4 addresses of a local network: 10.x.x.x, 172.16.x.x to 172.31.x.x
## and 192.168.x.x. The PC itself (127.x.x.x), IPv6 and the rest are left out.
static func is_local_ipv4(address: String) -> bool:
	if not address.is_valid_ip_address() or address.contains(":"):
		return false
	var parts := address.split(".")
	var first := parts[0].to_int()
	var second := parts[1].to_int()
	return (
		first == 10
		or (first == 172 and second >= 16 and second <= 31)
		or (first == 192 and second == 168)
	)


## The local network IPv4 addresses in [param addresses], in order and without repeats.
static func local_ipv4s(addresses: PackedStringArray) -> PackedStringArray:
	var result := PackedStringArray()
	for address in addresses:
		if is_local_ipv4(address) and not result.has(address):
			result.append(address)
	return result


## The addresses shown on screen: every local network one, or a note when there is none.
## Used by the host's corner text and by the dedicated server (O4-Ok, A1-Ok).
static func shown(addresses: PackedStringArray) -> String:
	var local := local_ipv4s(addresses)
	return ", ".join(local) if not local.is_empty() else "nenhum IP de rede local"
