extends "res://scripts/main.gd"

var remaining_us := 0
var remaining_calls := 0

func route_distance_remaining() -> float:
	var start := Time.get_ticks_usec()
	var result: float = super.route_distance_remaining()
	remaining_us += Time.get_ticks_usec() - start
	remaining_calls += 1
	return result
