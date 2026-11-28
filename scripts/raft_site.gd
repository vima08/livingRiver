@tool
extends Resource

@export_group("Launch")
@export var launch_bounds := Rect2(472.0, -15330.0, 156.0, 106.0):
	set(value):
		launch_bounds = value
		emit_changed()
@export_range(1.0, 25.0, 0.5, "suffix:wu/s") var launch_speed_limit := 12.0
@export_range(50.0, 80.0, 1.0, "suffix:wu") var release_offset := 59.0:
	set(value):
		release_offset = value
		emit_changed()

@export_group("Receiving")
@export var capture_bounds := Rect2(405.0, -14725.0, 98.0, 42.0):
	set(value):
		capture_bounds = value
		emit_changed()
@export var recovery_bounds := Rect2(503.0, -14725.0, 129.0, 42.0):
	set(value):
		recovery_bounds = value
		emit_changed()
@export_range(8.0, 30.0, 0.5, "suffix:s") var drift_limit := 21.0

@export_group("Current")
## Current starts below the boat's launch positions and fades before the dock.
@export var flow_start := Vector2(547.0, -15257.0):
	set(value):
		flow_start = value
		emit_changed()
@export var flow_end := Vector2(490.0, -14663.0):
	set(value):
		flow_end = value
		emit_changed()
@export_range(30.0, 150.0, 1.0, "suffix:wu") var flow_core_half_width := 91.0:
	set(value):
		flow_core_half_width = value
		emit_changed()
@export_range(15.0, 60.0, 1.0, "suffix:wu/s") var flow_speed := 38.0:
	set(value):
		flow_speed = value
		emit_changed()

func contains_hull(position: Vector2, half_axis: Vector2, radius: float) -> bool:
	var inner := launch_bounds.grow(-radius)
	var extent := half_axis.abs()
	return inner.has_point(position - extent) and inner.has_point(position + extent)

func release_point(boat_position: Vector2) -> Vector2:
	return boat_position + Vector2.DOWN * release_offset

func release_samples() -> PackedVector2Array:
	var middle_y := launch_bounds.get_center().y
	return PackedVector2Array([
		Vector2(launch_bounds.position.x + launch_bounds.size.x * 0.24, middle_y),
		Vector2(launch_bounds.position.x + launch_bounds.size.x * 0.74, middle_y),
	])

func settling_y() -> float:
	return capture_bounds.get_center().y

func current_at(position: Vector2) -> Vector2:
	if position.y <= flow_start.y or position.y >= flow_end.y:
		return Vector2.ZERO
	var progress := inverse_lerp(flow_start.y, flow_end.y, position.y)
	var center_x := lerpf(flow_start.x, flow_end.x, progress)
	var across := 1.0 - smoothstep(flow_core_half_width, flow_core_half_width + 35.0, absf(position.x - center_x))
	var along := smoothstep(0.0, 44.0, position.y - flow_start.y) * smoothstep(0.0, 42.0, flow_end.y - position.y)
	return flow_start.direction_to(flow_end) * (flow_speed * across * along)

func guide_path(boat_position: Vector2) -> PackedVector2Array:
	var position := release_point(boat_position)
	var points := PackedVector2Array([position])
	# Integrate the sampled flow for static navigation marks in the editor and game.
	const GUIDE_STEP := 1.0 / 30.0
	for index in range(ceili(drift_limit / GUIDE_STEP)):
		var next := position + current_at(position) * GUIDE_STEP
		if next.y >= settling_y():
			var fraction := inverse_lerp(position.y, next.y, settling_y())
			points.append(position.lerp(next, fraction))
			break
		position = next
		if (index + 1) % 30 == 0:
			points.append(position)
	return points
