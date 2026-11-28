@tool
extends Node2D

const Geometry = preload("res://resources/hippo_layout.tres")

@onready var _lane_boards := [$NorthLane, $SouthLane]
@onready var _pockets := [$NorthWait, $SouthWait]
@onready var _waymarks := [$NorthWaymark, $SouthWaymark]

func _ready() -> void:
	Geometry.changed.connect(_sync_geometry)
	_sync_geometry()

func _sync_geometry() -> void:
	# The signs sit over the lane and the brackets mark the waiting positions.
	for index in 2:
		var direction := 1.0 if index == 0 else -1.0
		_lane_boards[index].position = Vector2(Geometry.bypass_center_x,
			lerpf(Geometry.warning_y(direction), Geometry.pocket_center(direction).y, 0.42) - Geometry.center_y())
		_pockets[index].position = Geometry.pocket_center(direction) - Vector2(0.0, Geometry.center_y())
		_pockets[index].set_pocket_size(Vector2(Geometry.pocket_half_width, Geometry.pocket_half_length))
		_waymarks[index].position = Vector2(Geometry.bypass_center_x, -direction * Geometry.pocket_offset * 0.5)

func sync_view(camera_y: float, crossing_clear: bool) -> void:
	var screen_y: float = Geometry.center_y() - camera_y
	var margin: float = Geometry.warning_distance + 56.0
	visible = screen_y > -margin and screen_y < 720.0 + margin
	if not visible:
		return
	position.y = screen_y
	for index in 2:
		_lane_boards[index].visible = _marker_in_view(_lane_boards[index], screen_y)
		_waymarks[index].visible = _marker_in_view(_waymarks[index], screen_y)
		_pockets[index].visible = not crossing_clear and _marker_in_view(_pockets[index], screen_y)

func _marker_in_view(marker: Node2D, site_y: float) -> bool:
	var screen_y := site_y + marker.position.y
	return screen_y > -76.0 and screen_y < 796.0

func refresh_locale() -> void:
	for index in 2:
		_lane_boards[index].refresh_locale()
		_pockets[index].refresh_locale()
