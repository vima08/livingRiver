@tool
extends Node2D

const Site = preload("res://resources/scout_site.tres")
const Waterfall = preload("res://resources/waterfall_layout.tres")
const INK := Color("143e3b")
const CREAM := Color("f0ead0")
const MINT := Color("a1e7d9")
const GOLD := Color("ffcf85")
const ARROW_AREA := Rect2(286, 158, 708, 459)

var _boundary := PackedVector2Array()
var _home := Vector2.ZERO
var _ramp := Vector2.ZERO
var _bypass := Vector2.ZERO
var _ramp_seen := false
var _bypass_seen := false

func _ready() -> void:
	Site.changed.connect(_sync_geometry)
	Waterfall.changed.connect(_sync_geometry)
	_sync_geometry()

func _sync_geometry() -> void:
	var bounds := Site.survey_bounds
	var top_right := Vector2(bounds.end.x, bounds.position.y)
	var bottom_left := Vector2(bounds.position.x, bounds.end.y)
	_boundary.clear()
	_add_edge(bounds.position, top_right)
	_add_edge(top_right, bounds.end)
	_add_edge(bounds.end, bottom_left)
	_add_edge(bottom_left, bounds.position)
	_ramp = Site.ramp_observation()
	_bypass = Site.bypass_observation()
	queue_redraw()

func _add_edge(from: Vector2, to: Vector2) -> void:
	var length := from.distance_to(to)
	var direction := from.direction_to(to)
	var segments := maxi(1, roundi(length / 40.0))
	var spacing := length / segments
	for index in range(segments + 1):
		# The first and last dashes meet perpendicular dashes at each corner.
		var offset := index * spacing
		_boundary.append(from + direction * maxf(0.0, offset - 11.0))
		_boundary.append(from + direction * minf(length, offset + 11.0))

func sync_view(camera_y: float, home: Vector2, ramp_seen: bool, bypass_seen: bool) -> void:
	if position.y == -camera_y and _home == home and _ramp_seen == ramp_seen and _bypass_seen == bypass_seen:
		return
	position.y = -camera_y
	_home = home
	_ramp_seen = ramp_seen
	_bypass_seen = bypass_seen
	queue_redraw()

func _draw() -> void:
	if _boundary.is_empty():
		return
	draw_multiline(_boundary, Color(0.03, 0.17, 0.16, 0.66), 5.0, true)
	draw_multiline(_boundary, Color(0.71, 0.95, 0.89, 0.76), 2.0, true)
	_draw_observation(_ramp, _ramp_seen, GOLD, true)
	_draw_observation(_bypass, _bypass_seen, MINT, false)
	_draw_home()

func _draw_observation(at: Vector2, seen: bool, accent: Color, ramp: bool) -> void:
	if at.y + position.y < -30.0 or at.y + position.y > 750.0:
		return
	if seen:
		draw_circle(at, 16.0, INK)
		draw_arc(at, 15.0, 0.0, TAU, 20, accent, 2.0, true)
		draw_polyline(PackedVector2Array([at + Vector2(-7, 0), at + Vector2(-2, 5), at + Vector2(7, -5)]), accent, 3.0, true)
		return
	var kite := PackedVector2Array([at + Vector2(0, -20), at + Vector2(20, 0), at + Vector2(0, 20), at + Vector2(-20, 0), at + Vector2(0, -20)])
	draw_colored_polygon(kite.slice(0, 4), INK)
	draw_polyline(kite, accent, 2.0, true)
	var ramp_glyph := PackedVector2Array([Vector2(-6, 5), Vector2(0, -6), Vector2(6, 5)])
	var bypass_glyph := PackedVector2Array([Vector2(-7, 6), Vector2(4, 6), Vector2(7, 1), Vector2(1, -6)])
	draw_set_transform(at)
	draw_polyline(ramp_glyph if ramp else bypass_glyph, accent, 3.0, true)
	draw_set_transform(Vector2.ZERO)

func _draw_home() -> void:
	var screen_home := _home + position
	if ARROW_AREA.has_point(screen_home):
		# Open brackets leave the secured hull and cargo visible.
		var brackets := PackedVector2Array([
			_home + Vector2(-30, -22), _home + Vector2(-30, 22),
			_home + Vector2(30, -22), _home + Vector2(30, 22),
		])
		draw_multiline(brackets, INK, 5.0, true)
		draw_multiline(brackets, CREAM, 2.0, true)
		return
	var edge := screen_home.clamp(ARROW_AREA.position, ARROW_AREA.end)
	var direction := edge.direction_to(screen_home)
	draw_set_transform(edge - position, direction.angle() + PI * 0.5)
	draw_colored_polygon(PackedVector2Array([Vector2(0, -12), Vector2(13, 8), Vector2(0, 5), Vector2(-13, 8)]), INK)
	draw_polyline(PackedVector2Array([Vector2(-8, 2), Vector2(0, -10), Vector2(8, 2)]), CREAM, 2.0, true)
	draw_set_transform(Vector2.ZERO)
