extends SceneTree

const River = preload("res://scripts/river_layout.gd")
const Encounter = preload("res://resources/hippo_layout.tres")
const Game = preload("res://scripts/main.gd")
const Twin = preload("res://resources/engines/river_twin.tres")
const Triple = preload("res://resources/engines/river_triple.tres")
const REACH_BUFFER := 120.0

var rocks: Array[Dictionary] = River.build().rocks
var failures := 0

func _initialize() -> void:
	var lane := Vector3(INF, INF, INF)
	var pockets := Vector3(INF, INF, INF)
	var approaches := Vector3(INF, INF, INF)
	var direct := Vector3(INF, INF, INF)
	var animal := Vector2(INF, INF)
	var path_top := INF
	var path_bottom := -INF
	var local_current := 0.0
	var width: Vector2 = Encounter.bypass_interval()
	var settled: Vector2 = Encounter.settle_position
	for step in 341:
		var point: Vector2 = Encounter.crossing_position(step / 340.0)
		animal = animal.min(static_clearance(point, Vector2.ZERO, Encounter.body_radius))
		path_top = minf(path_top, point.y)
		path_bottom = maxf(path_bottom, point.y)
	for direction in [-1.0, 1.0]:
		var warning: float = Encounter.warning_y(direction)
		var pocket: Vector2 = Encounter.pocket_center(direction)
		var lane_entry := Vector2(Encounter.bypass_center_x, pocket.y)
		for step in 121:
			var progress := step / 120.0
			var point := Vector2(Encounter.pocket_center_x, warning).lerp(lane_entry, progress)
			approaches = approaches.min(boat_clearance(point, settled))
		for dy in range(-int(Encounter.pocket_half_length), int(Encounter.pocket_half_length) + 1, 2):
			for dx in range(-int(Encounter.pocket_half_width), int(Encounter.pocket_half_width) + 1, 2):
				var point := pocket + Vector2(dx, dy)
				pockets = pockets.min(boat_clearance(point, Vector2(point.x, clampf(point.y, path_top, path_bottom))))
				local_current = maxf(local_current, River.current_at(point).length())
	for dy in range(-int(Encounter.warning_distance + REACH_BUFFER), int(Encounter.warning_distance + REACH_BUFFER) + 1, 2):
		var y: float = Encounter.center_y() + dy
		for x in [width.x, Encounter.bypass_center_x, width.y]:
			var point := Vector2(x, y)
			lane = lane.min(boat_clearance(point, Vector2(settled.x, clampf(y, path_top, path_bottom))))
			local_current = maxf(local_current, River.current_at(point).length())
		if absf(dy) <= Encounter.warning_distance:
			direct = direct.min(boat_clearance(Vector2(Encounter.pocket_center_x, y), settled))
	check(animal.x > 45.0 and animal.y > 95.0, "Hippo path clears bank and rocks by %.2f / %.2f wu" % [animal.x, animal.y])
	check(lane.x > 7.0 and lane.y > 10.0 and lane.z > 25.0,
		"Full bypass capsule clears bank, rock and buffered animal envelope by %.2f / %.2f / %.2f wu" % [lane.x, lane.y, lane.z])
	check(pockets.x > 170.0 and pockets.y > 8.0 and pockets.z > 12.0 and local_current == 0.0,
		"Both waiting pockets clear bank, rock and buffered path by %.2f / %.2f / %.2f wu; current %.2f wu/s" % [pockets.x, pockets.y, pockets.z, local_current])
	check(approaches.x > 22.0 and approaches.y > 30.0 and approaches.z > 25.0,
		"Both bypass connections clear bank, rock and settled buffer by %.2f / %.2f / %.2f wu" % [approaches.x, approaches.y, approaches.z])
	check(direct.x > 220.0 and direct.y > 45.0 and direct.z > 50.0,
		"Direct line after settling clears bank, rock and animal buffer by %.2f / %.2f / %.2f wu" % [direct.x, direct.y, direct.z])
	check_braking(path_top, path_bottom)
	print("GEOMETRY9 failures=", failures)
	quit(1 if failures else 0)

func boat_clearance(point: Vector2, animal: Vector2) -> Vector3:
	var gap := Vector3(INF, INF, INF)
	# North/south and reverse share the same capsule line at an equivalent tilt.
	for angle in [-0.22, 0.0, 0.22]:
		var axis := Vector2.DOWN.rotated(angle) * Game.BOAT_HALF_AXIS
		var terrain := static_clearance(point, axis, Game.BOAT_RADIUS)
		var nearest := Geometry2D.get_closest_point_to_segment(animal, point - axis, point + axis)
		var animal_gap: float = nearest.distance_to(animal) - Game.BOAT_RADIUS - Encounter.body_radius - Encounter.boat_buffer
		gap = gap.min(Vector3(terrain.x, terrain.y, animal_gap))
	return gap

func static_clearance(point: Vector2, axis: Vector2, radius: float) -> Vector2:
	var bank_gap := INF
	var rock_gap := INF
	for sample in [point - axis, point, point + axis]:
		for dy in range(-int(radius), int(radius) + 1, 2):
			var interval := River.main_interval(sample.y + dy)
			var support := sqrt(radius * radius - dy * dy)
			bank_gap = minf(bank_gap, minf(sample.x - interval.x, interval.y - sample.x) - support)
	for rock in rocks:
		if absf(rock.pos.y - point.y) > 320.0:
			continue
		var nearest := point
		if axis != Vector2.ZERO:
			nearest = Geometry2D.get_closest_point_to_segment(rock.pos, point - axis, point + axis)
		rock_gap = minf(rock_gap, nearest.distance_to(rock.pos) - radius - rock.radius)
	return Vector2(bank_gap, rock_gap)

func check_braking(path_top: float, path_bottom: float) -> void:
	for direction in [-1.0, 1.0]:
		var warning: float = Encounter.warning_y(direction)
		var near_edge := path_bottom if direction < 0 else path_top
		var hull_reach := Game.BOAT_HALF_AXIS + Game.BOAT_RADIUS
		var animal_reach: float = Encounter.body_radius + Encounter.boat_buffer
		var lead: float = absf(near_edge - warning) - hull_reach - animal_reach
		var target: float = absf(Encounter.pocket_center(direction).y - warning)
		for engine in [Twin, Triple]:
			var speed: float = engine.speed_for(engine.gear_count())
			var approach := Vector2(205.0, speed * direction)
			var brake_time := approach.length() / (390.0 * 0.85)
			var stop_distance := speed * brake_time * 0.5
			var cue_time := lead / speed
			var brake_window := (target - stop_distance) / speed
			check(cue_time > 1.45 and brake_window > 0.8 and lead > target + Encounter.pocket_half_length,
				"%s %s cue %.2f s to first buffered overlap; heavy diagonal stop %.2f wu; %.2f s to start braking for pocket center"
				% [engine.engine_id, "upstream" if direction < 0 else "downstream", cue_time, stop_distance, brake_window])

func check(success: bool, label: String) -> void:
	print(("PASS " if success else "FAIL ") + label)
	if not success:
		failures += 1
