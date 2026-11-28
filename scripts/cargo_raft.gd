extends RefCounted

const Layout = preload("res://scripts/river_layout.gd")
const Site = preload("res://scripts/raft_site.gd")
const DEFAULT_SITE = preload("res://resources/raft_site.tres")
const RADIUS := 17.0
const BANK_SWEEP_STEP := RADIUS * 0.5

enum Phase { IDLE, DRIFTING, SECURED, RECOVERY }

var phase := Phase.IDLE
var position := Vector2.ZERO
var velocity := Vector2.ZERO
var elapsed := 0.0
var site: Site

func _init(layout: Site = DEFAULT_SITE) -> void:
	site = layout

func reset() -> void:
	phase = Phase.IDLE
	position = Vector2.ZERO
	velocity = Vector2.ZERO
	elapsed = 0.0

func launch(boat_position: Vector2, half_axis: Vector2, boat_radius: float, rocks: Array) -> bool:
	if phase != Phase.IDLE or not site.contains_hull(boat_position, half_axis, boat_radius):
		return false
	var spawn := site.release_point(boat_position)
	if _sweeps_boat(spawn, spawn, boat_position, boat_position, half_axis, boat_radius):
		return false
	if not _clears_reach(spawn, spawn, rocks):
		return false
	position = spawn
	velocity = site.current_at(spawn)
	phase = Phase.DRIFTING
	return true

## Return true if the skipper's hull needs to stop at its previous position.
func advance(delta: float, previous_boat: Vector2, boat_position: Vector2, half_axis: Vector2, boat_radius: float, rocks: Array) -> bool:
	if phase == Phase.IDLE:
		return false
	if phase != Phase.DRIFTING:
		return _sweeps_boat(position, position, previous_boat, boat_position, half_axis, boat_radius)
	elapsed += delta
	velocity = site.current_at(position)
	var next := position + velocity * delta
	var reaches_crew := next.y >= site.settling_y()
	if reaches_crew and next.y > position.y:
		var fraction := inverse_lerp(position.y, next.y, site.settling_y())
		next = position.lerp(next, fraction)
	if _sweeps_boat(position, next, previous_boat, boat_position, half_axis, boat_radius):
		_settle(Phase.RECOVERY)
		return _sweeps_boat(position, position, previous_boat, boat_position, half_axis, boat_radius)
	if not _clears_reach(position, next, rocks):
		_settle(Phase.RECOVERY)
		return false
	position = next
	if reaches_crew:
		_settle(Phase.SECURED if site.capture_bounds.has_point(position) else Phase.RECOVERY)
	elif elapsed >= site.drift_limit:
		_settle(Phase.RECOVERY)
	return false

func _settle(result: Phase) -> void:
	phase = result
	velocity = Vector2.ZERO

func _sweeps_boat(from: Vector2, to: Vector2, previous_boat: Vector2, boat_position: Vector2, axis: Vector2, boat_radius: float) -> bool:
	# Relative motion reduces both moving hulls to a segment against a capsule.
	var relative_start := from - previous_boat
	var relative_end := to - boat_position
	var clearance := RADIUS + boat_radius
	if relative_start.is_equal_approx(relative_end):
		return relative_start.distance_to(Geometry2D.get_closest_point_to_segment(relative_start, -axis, axis)) < clearance
	var closest := Geometry2D.get_closest_points_between_segments(relative_start, relative_end, -axis, axis)
	if closest[0].distance_squared_to(closest[1]) >= clearance * clearance:
		return false
	# If hull rotation creates an initial overlap, allow a move that clears it.
	var start_depth := relative_start.distance_squared_to(Geometry2D.get_closest_point_to_segment(relative_start, -axis, axis))
	var end_depth := relative_end.distance_squared_to(Geometry2D.get_closest_point_to_segment(relative_end, -axis, axis))
	return start_depth >= clearance * clearance or end_depth <= start_depth

func _clears_reach(from: Vector2, to: Vector2, rocks: Array) -> bool:
	for rock: Dictionary in rocks:
		var separation: float = rock.radius + RADIUS
		if rock.pos.y < minf(from.y, to.y) - separation or rock.pos.y > maxf(from.y, to.y) + separation:
			continue
		var nearest := Geometry2D.get_closest_point_to_segment(rock.pos, from, to)
		if nearest.distance_to(rock.pos) < separation:
			return false
	var steps := maxi(1, ceili(from.distance_to(to) / BANK_SWEEP_STEP))
	for index in range(steps + 1):
		var sample := from.lerp(to, float(index) / steps)
		if not Layout.is_water(sample) or not Layout.resolve_bank(sample, RADIUS).is_equal_approx(sample):
			return false
	return true
