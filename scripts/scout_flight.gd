extends RefCounted

enum Phase { READY, FLIGHT, RETURNING, SPENT }

const BATTERY_SECONDS := 12.0
const FLIGHT_SPEED := 340.0
const RETURN_SPEED := 360.0
const RESERVE_MARGIN := 0.35
const OBSERVATION_RADIUS := 54.0

var phase := Phase.READY
var position := Vector2.ZERO
var home := Vector2.ZERO
var heading := Vector2.UP
var elapsed := 0.0
var battery := BATTERY_SECONDS
var ramp_seen := false
var bypass_seen := false
var automatic_return := false
var overlay_visible := true

var _site: Resource

func _init(site: Resource) -> void:
	_site = site

func reset() -> void:
	phase = Phase.READY
	position = Vector2.ZERO
	home = Vector2.ZERO
	heading = Vector2.UP
	elapsed = 0.0
	battery = BATTERY_SECONDS
	ramp_seen = false
	bypass_seen = false
	automatic_return = false
	overlay_visible = true

func active() -> bool:
	return phase == Phase.FLIGHT or phase == Phase.RETURNING

func launch(at: Vector2) -> bool:
	if phase != Phase.READY or not _site.survey_bounds.has_point(at):
		return false
	home = at
	position = at
	phase = Phase.FLIGHT
	return true

func recall() -> void:
	if phase == Phase.FLIGHT:
		phase = Phase.RETURNING

func advance(delta: float, direction: Vector2) -> void:
	if not active() or delta <= 0.0:
		return
	elapsed += delta
	battery = maxf(0.0, battery - delta)
	var previous := position
	if phase == Phase.FLIGHT:
		var bounds: Rect2 = _site.survey_bounds
		var proposed := (position + direction.limit_length() * FLIGHT_SPEED * delta).clamp(bounds.position, bounds.end)
		if battery <= proposed.distance_to(home) / RETURN_SPEED + RESERVE_MARGIN:
			automatic_return = true
			recall()
		else:
			position = proposed
			_scan(previous, position)
	if phase == Phase.RETURNING:
		position = position.move_toward(home, RETURN_SPEED * delta)
		if position.is_equal_approx(home) or battery <= 0.0:
			finish()
	if not position.is_equal_approx(previous):
		heading = previous.direction_to(position)

func finish() -> void:
	position = home
	phase = Phase.SPENT

func _scan(from: Vector2, to: Vector2) -> void:
	if not ramp_seen:
		var ramp: Vector2 = _site.ramp_observation()
		ramp_seen = ramp.distance_to(Geometry2D.get_closest_point_to_segment(ramp, from, to)) <= OBSERVATION_RADIUS
	if not bypass_seen:
		var bypass: Vector2 = _site.bypass_observation()
		bypass_seen = bypass.distance_to(Geometry2D.get_closest_point_to_segment(bypass, from, to)) <= OBSERVATION_RADIUS
