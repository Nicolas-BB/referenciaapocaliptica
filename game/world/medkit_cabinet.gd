class_name MedkitCabinet
extends Node3D
## The first aid cabinet on a wall, where a player buys a medical kit (RF-74, W95-A). It knows
## nothing of the map: any map, or the bus, may have it, as many times as it wants. The origin of
## the node is on the floor, against the wall, and the cabinet faces +Z.
## It keeps no state and never runs out: the [Medkits] of each player finds it by its group.

const GROUP := &"medkit_cabinets"
