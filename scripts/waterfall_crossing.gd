extends RefCounted

enum Entry { NONE, REJECTED, ACCEPTED }

const Geometry = preload("res://resources/waterfall_layout.tres")
const MAX_LATERAL_SPEED := 55.0
const LATERAL_DAMPING := 8.0
const SETTLE_DECELERATION := 85.0
const POWERED_LANDING_SPEED := 125.0
const COAST_LANDING_SPEED := 65.0

var active := false
var position := Vector2.ZERO
var velocity := Vector2.ZERO
var _entry := Vector2.ZERO
var _direction := 0.0
var _exit_y := 0.0

func reset() -> void:
	active = false

func approach(previous: Vector2, next: Vector2, motion: Vector2, heading: float, powered_forward: bool) -> Entry:
	if not Geometry.active_at(previous.y):
		return Entry.NONE
	var direction := signf(next.y - previous.y)
	if direction == 0.0:
		return Entry.NONE
	var gate: float = Geometry.entry_y(direction)
	if (previous.y - gate) * direction > 0.0 or (next.y - gate) * direction < 0.0:
		return Entry.NONE
	var fraction := (gate - previous.y) / (next.y - previous.y)
	var at_gate := previous.lerp(next, fraction)
	if not Geometry.is_shortcut(at_gate):
		return Entry.NONE

	var minimum: float = Geometry.min_upstream_speed if direction < 0.0 else Geometry.min_downstream_speed
	var aligned: bool = absf(at_gate.x - Geometry.shortcut_x(gate)) <= Geometry.entry_half_width
	if not powered_forward or direction != heading or not aligned or absf(motion.x) > MAX_LATERAL_SPEED \
			or absf(motion.y) < minimum or motion.length() > Geometry.max_entry_speed:
		position = at_gate - Vector2(0, direction * 0.75)
		velocity = Vector2.ZERO
		return Entry.REJECTED

	_entry = at_gate
	_direction = direction
	_exit_y = Geometry.landing_y(direction)
	position = at_gate
	velocity = motion
	active = true
	return Entry.ACCEPTED

func advance(delta: float, powered_forward: bool) -> void:
	# Dampen sideways carry without snapping the hull onto the painted center line.
	var sideways := velocity.x * exp(-LATERAL_DAMPING * delta)
	var along := absf(velocity.y)
	var landing_speed := POWERED_LANDING_SPEED if powered_forward else COAST_LANDING_SPEED
	var next_along := move_toward(along, minf(along, landing_speed), SETTLE_DECELERATION * delta)
	position.x += (velocity.x - sideways) / LATERAL_DAMPING
	position.y += _direction * (along + next_along) * 0.5 * delta
	velocity = Vector2(sideways, _direction * next_along)
	if (position.y - _exit_y) * _direction >= 0.0:
		position.y = _exit_y
		active = false

func height() -> float:
	if not active:
		return 0.0
	var progress := clampf((position.y - _entry.y) / (_exit_y - _entry.y), 0.0, 1.0)
	return Geometry.height * sin(PI * progress)
