@tool
extends Resource

const DIVIDER_OFFSET := 100.0
const DIVIDER_BOW := 168.0
const DIVIDER_HALF_WIDTH := 56.0
const EAST_EXTENSION := 290.0
const APPROACH_LENGTH := 400.0
const PILOT_LOOKAHEAD := 55.0

@export_group("River step")
## Shared by the active river, the route measurements, and the native preview.
@export var center := Vector2(510.0, -23500.0):
	set(value):
		center = value
		emit_changed()
@export_range(430.0, 650.0, 1.0, "suffix:wu") var split_half_length := 560.0:
	set(value):
		split_half_length = value
		emit_changed()
@export_range(62.0, 96.0, 1.0, "suffix:wu") var ramp_half_width := 72.0:
	set(value):
		ramp_half_width = value
		emit_changed()

@export_group("Crossing")
@export_range(85.0, 150.0, 1.0, "suffix:wu") var gate_offset := 100.0:
	set(value):
		gate_offset = value
		emit_changed()
@export_range(40.0, 76.0, 1.0, "suffix:wu") var entry_half_width := 52.0:
	set(value):
		entry_half_width = value
		emit_changed()
@export_range(12.0, 40.0, 1.0, "suffix:wu") var height := 24.0
@export_range(50.0, 100.0, 1.0, "suffix:wu/s") var min_upstream_speed := 75.0
@export_range(50.0, 90.0, 1.0, "suffix:wu/s") var min_downstream_speed := 65.0
@export_range(100.0, 200.0, 1.0, "suffix:wu/s") var max_entry_speed := 175.0

func entry_y(direction: float) -> float:
	return center.y - direction * gate_offset

func landing_y(direction: float) -> float:
	return center.y + direction * gate_offset

func active_at(y: float) -> bool:
	# Include capsule support near the tips, before the center reaches the land.
	return absf(y - center.y) < split_half_length + 60.0

func pilot_active_at(y: float) -> bool:
	return absf(y - center.y) < split_half_length + APPROACH_LENGTH + PILOT_LOOKAHEAD

func route_half_length() -> float:
	return split_half_length + APPROACH_LENGTH

func shortcut_x(_y: float) -> float:
	return center.x

func is_shortcut(point: Vector2) -> bool:
	return point.x < _divider_center(point.y)

func divider_interval(y: float) -> Vector2:
	var shape := _shape_at(y)
	if shape <= 0.0:
		return Vector2.ZERO
	var x := center.x + DIVIDER_OFFSET + DIVIDER_BOW * shape
	return Vector2(x - DIVIDER_HALF_WIDTH * shape, x + DIVIDER_HALF_WIDTH * shape)

func bank_extension(y: float) -> float:
	return EAST_EXTENSION * _shape_at(y)

func bypass_drive_factor(point: Vector2) -> float:
	var divider := divider_interval(point.y)
	if divider == Vector2.ZERO:
		return 1.0
	var lateral := smoothstep(divider.y, divider.y + 42.0, point.x)
	return 1.0 - 0.28 * _shape_at(point.y) * lateral

func bypass_x(y: float, base_right: float) -> float:
	var shape := _shape_at(y)
	var divider_edge := center.x + DIVIDER_OFFSET + (DIVIDER_BOW + DIVIDER_HALF_WIDTH) * shape
	return (divider_edge + base_right + EAST_EXTENSION * shape) * 0.5

func route_x(y: float, base_center: float, base_right: float, bypass: bool) -> float:
	var blend := 1.0 - smoothstep(split_half_length, route_half_length(), absf(y - center.y))
	var lane := bypass_x(y, base_right) if bypass else shortcut_x(y)
	return lerpf(base_center, lane, blend)

func pilot_x(y: float, direction: float, bypass: bool, base_right: float) -> float:
	var look_ahead := y + direction * PILOT_LOOKAHEAD
	# Hold a straight target on the crossing. Track the curved bypass ahead of the bow.
	if not bypass:
		return shortcut_x(look_ahead)
	return route_x(look_ahead, center.x, base_right, true)

func _divider_center(y: float) -> float:
	return center.x + DIVIDER_OFFSET + DIVIDER_BOW * _shape_at(y)

func _shape_at(y: float) -> float:
	var offset := absf(y - center.y)
	if offset >= split_half_length:
		return 0.0
	var arch := cos(offset / split_half_length * PI * 0.5)
	return arch * arch
