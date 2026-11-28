@tool
extends Resource

const Layout = preload("res://scripts/river_layout.gd")
const Waterfall = Layout.DEFAULT_WATERFALL

@export var mooring_center := Vector2(510.0, -22800.0):
	set(value):
		mooring_center = value
		emit_changed()
@export var mooring_size := Vector2(144.0, 156.0):
	set(value):
		mooring_size = value
		emit_changed()
@export var survey_bounds := Rect2(380.0, -24490.0, 680.0, 1810.0):
	set(value):
		survey_bounds = value
		emit_changed()
@export_range(1.0, 25.0, 0.5, "suffix:wu/s") var launch_speed_limit := 12.0

func mooring_bounds() -> Rect2:
	return Rect2(mooring_center - mooring_size * 0.5, mooring_size)

func contains_hull(position: Vector2, half_axis: Vector2, radius: float) -> bool:
	var inner := mooring_bounds().grow(-radius)
	# The capsule is contained if both end circles fit the convex rectangle.
	var hull_min := position - half_axis.abs()
	var hull_max := position + half_axis.abs()
	return hull_min.x >= inner.position.x and hull_min.y >= inner.position.y \
		and hull_max.x <= inner.end.x and hull_max.y <= inner.end.y

func ramp_observation() -> Vector2:
	return Vector2(Waterfall.center.x, Waterfall.landing_y(-1.0) + 10.0)

func bypass_observation() -> Vector2:
	# Scan past the divider tip so the flight shows the exit and the rejoin.
	return _route_point(Waterfall.center.y - Waterfall.split_half_length - 140.0, true)

func ramp_line() -> PackedVector2Array:
	var points := PackedVector2Array([
		mooring_center,
		Vector2(Waterfall.center.x, Waterfall.entry_y(-1.0)),
		Waterfall.center,
		Vector2(Waterfall.center.x, Waterfall.landing_y(-1.0)),
	])
	var landing: float = Waterfall.landing_y(-1.0)
	for i in range(1, 13):
		points.append(_route_point(lerpf(landing, _rejoin_y(), float(i) / 12.0), false))
	return points

func bypass_line() -> PackedVector2Array:
	var points := PackedVector2Array([mooring_center])
	var end_y := _rejoin_y()
	for i in range(1, 25):
		var y := lerpf(mooring_center.y, end_y, float(i) / 24.0)
		var blend := 1.0 - smoothstep(Waterfall.center.y + Waterfall.split_half_length, mooring_center.y, y)
		points.append(Vector2(lerpf(mooring_center.x, _route_point(y, true).x, blend), y))
	return points

func _rejoin_y() -> float:
	return Waterfall.center.y - Waterfall.route_half_length()

func _route_point(y: float, bypass: bool) -> Vector2:
	var center := Layout.river_center(y)
	var right := center + Layout.river_half_width(y)
	return Vector2(Waterfall.route_x(y, center, right, bypass), y)
