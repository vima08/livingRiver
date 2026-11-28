@tool
extends Resource

@export_group("Animal path")
## The crossing follows a quadratic curve from the first position to the settled position.
@export var start_position := Vector2(955.0, -2500.0):
	set(value):
		start_position = value
		emit_changed()
@export var bend_position := Vector2(760.0, -2550.0):
	set(value):
		bend_position = value
		emit_changed()
@export var settle_position := Vector2(615.0, -2500.0):
	set(value):
		settle_position = value
		emit_changed()
@export_range(20.0, 45.0, 1.0, "suffix:wu") var body_radius := 34.0:
	set(value):
		body_radius = value
		emit_changed()
@export_range(5.0, 24.0, 1.0, "suffix:wu") var boat_buffer := 12.0

@export_group("Navigation")
## The bypass interval describes safe boat-center positions on both headings.
@export var bypass_center_x := 492.0:
	set(value):
		bypass_center_x = value
		emit_changed()
@export_range(15.0, 45.0, 1.0, "suffix:wu") var bypass_half_width := 25.0:
	set(value):
		bypass_half_width = value
		emit_changed()
@export var pocket_center_x := 737.0:
	set(value):
		pocket_center_x = value
		emit_changed()
@export_range(90.0, 220.0, 1.0, "suffix:wu") var pocket_offset := 150.0:
	set(value):
		pocket_offset = value
		emit_changed()
@export_range(20.0, 55.0, 1.0, "suffix:wu") var pocket_half_width := 38.0:
	set(value):
		pocket_half_width = value
		emit_changed()
@export_range(15.0, 45.0, 1.0, "suffix:wu") var pocket_half_length := 30.0:
	set(value):
		pocket_half_length = value
		emit_changed()
@export_range(250.0, 500.0, 1.0, "suffix:wu") var warning_distance := 390.0:
	set(value):
		warning_distance = value
		emit_changed()

@export_group("Timing")
@export_range(0.75, 2.5, 0.05, "suffix:s") var warning_seconds := 1.6
@export_range(2.5, 4.25, 0.05, "suffix:s") var crossing_seconds := 3.4

func center_y() -> float:
	return (start_position.y + settle_position.y) * 0.5

func crossing_position(progress: float) -> Vector2:
	var first := start_position.lerp(bend_position, progress)
	var second := bend_position.lerp(settle_position, progress)
	return first.lerp(second, progress)

func crossing_direction(progress: float) -> Vector2:
	return (bend_position - start_position).lerp(settle_position - bend_position, progress).normalized()

func bypass_interval() -> Vector2:
	return Vector2(bypass_center_x - bypass_half_width, bypass_center_x + bypass_half_width)

func pocket_center(direction: float) -> Vector2:
	return Vector2(pocket_center_x, center_y() - direction * pocket_offset)

func warning_y(direction: float) -> float:
	return center_y() - direction * warning_distance
