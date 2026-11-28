extends RefCounted

enum Phase { IDLE, WARNING, CROSSING, CLEAR }

var phase := Phase.IDLE
var position := Vector2.ZERO
var heading := Vector2.LEFT
var elapsed := 0.0

var _layout: Resource
var _phase_time := 0.0

func _init(layout: Resource) -> void:
	_layout = layout
	reset()

func reset() -> void:
	phase = Phase.IDLE
	position = _layout.crossing_position(0.0)
	heading = _layout.crossing_direction(0.0)
	elapsed = 0.0
	_phase_time = 0.0

func advance(delta: float, boat: Vector2, hull_axis: Vector2, hull_radius: float) -> void:
	if phase == Phase.IDLE:
		if absf(boat.y - _layout.center_y()) <= _layout.warning_distance:
			phase = Phase.WARNING
		return
	elapsed += delta
	if phase == Phase.WARNING:
		_phase_time += delta
		if _phase_time >= _layout.warning_seconds:
			phase = Phase.CROSSING
			_phase_time = 0.0
		return
	if phase != Phase.CROSSING:
		return

	var next_time := minf(_phase_time + delta, _layout.crossing_seconds)
	var progress: float = next_time / _layout.crossing_seconds
	var next: Vector2 = _layout.crossing_position(progress)
	var clearance: float = _layout.body_radius + _layout.boat_buffer + hull_radius
	# Both shapes are swept segments for this step. Hold the animal at the last
	# safe point while a boat occupies the path, leaving the outside lane open.
	if _segment_distance(position, next, boat - hull_axis, boat + hull_axis) <= clearance:
		return
	position = next
	heading = _layout.crossing_direction(progress)
	_phase_time = next_time
	if _phase_time >= _layout.crossing_seconds:
		phase = Phase.CLEAR

func blocks_boat(from: Vector2, to: Vector2, hull_axis: Vector2, hull_radius: float) -> bool:
	var radius: float = _layout.body_radius + hull_radius
	if absf(to.y - position.y) > radius + hull_axis.length() + from.distance_to(to):
		return false
	var old_gap := position.distance_to(Geometry2D.get_closest_point_to_segment(position, from - hull_axis, from + hull_axis))
	var next_gap := position.distance_to(Geometry2D.get_closest_point_to_segment(position, to - hull_axis, to + hull_axis))
	# Let a close boat move away immediately. For an approach, check the
	# swept center and both capsule endpoints as well as the final hull.
	if old_gap <= radius and next_gap > old_gap:
		return false
	if next_gap <= radius:
		return true
	for offset in [-hull_axis, Vector2.ZERO, hull_axis]:
		var nearest := Geometry2D.get_closest_point_to_segment(position, from + offset, to + offset)
		if position.distance_squared_to(nearest) <= radius * radius:
			return true
	return false

func _segment_distance(a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> float:
	if Geometry2D.segment_intersects_segment(a, b, c, d) != null:
		return 0.0
	return minf(
		minf(a.distance_to(Geometry2D.get_closest_point_to_segment(a, c, d)), b.distance_to(Geometry2D.get_closest_point_to_segment(b, c, d))),
		minf(c.distance_to(Geometry2D.get_closest_point_to_segment(c, a, b)), d.distance_to(Geometry2D.get_closest_point_to_segment(d, a, b)))
	)
