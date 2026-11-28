@tool
extends Node2D

const CargoRaft = preload("res://scripts/cargo_raft.gd")
const Site = preload("res://resources/raft_site.tres")
const Text = preload("res://scripts/localization.gd")
const RAFT_ART_RADIUS := 28.0
const VIEW_HEIGHT := 720.0
const CATCH_COLOR := Color("c4f3d1")
const RECOVERY_COLOR := Color("f7c775")

var _catch_marks := PackedVector2Array()
var _recovery_marks := PackedVector2Array()
var _launch_marks := PackedVector2Array()
var _current_marks := PackedVector2Array()
var _guide_range := Vector2.ZERO
var _show_launch_marks := false
var _show_guidance := false

@onready var _launch := $Launch
@onready var _receiver := $Receiver
@onready var _recovery := $Recovery
@onready var _crew_line := $CrewLine
@onready var _raft := $Raft
@onready var _status := $Status

func _ready() -> void:
	_raft.scale = Vector2.ONE * float(CargoRaft.RADIUS) / RAFT_ART_RADIUS
	Site.changed.connect(_build_reach)
	_build_reach()
	refresh_locale()

func refresh_locale() -> void:
	$Launch/Board/Caption.text = Text.t("Raft launch")
	$Receiver/Board/Caption.text = Text.t("Crew catch")
	$Recovery/Board/Caption.text = Text.t("Recovery pocket")

func _build_reach() -> void:
	_launch.position = Site.launch_bounds.get_center()
	$Launch/Pocket.scale = Site.launch_bounds.size / Vector2(144.0, 156.0)
	$Launch/Board.position.x = Site.launch_bounds.size.x * 0.5 + 12.0
	_receiver.position = Site.capture_bounds.get_center()
	$Receiver/Pocket.scale = Site.capture_bounds.size / Vector2(104.0, 44.0)
	$Receiver/CrewFloat.position.x = -Site.capture_bounds.size.x * 0.5 - 14.0
	$Receiver/Board.position.y = -Site.capture_bounds.size.y * 0.5 - 30.0
	$Recovery/Pocket.scale = Site.recovery_bounds.size / Vector2(104.0, 44.0)
	$Recovery/Board.position.x = Site.recovery_bounds.size.x * 0.5 + 12.0
	_crew_line.clear_points()
	var samples: PackedVector2Array = Site.release_samples()
	_launch_marks = PackedVector2Array()
	_catch_marks = _flow_arrows(Site.guide_path(samples[0]))
	_recovery_marks = _flow_arrows(Site.guide_path(samples[1]))
	_current_marks = PackedVector2Array()
	for index in range(1, 8):
		var point: Vector2 = Site.flow_start.lerp(Site.flow_end, float(index) / 8.0)
		var flow: Vector2 = Site.current_at(point)
		if flow.length_squared() > 25.0:
			_append_chevron(_current_marks, point, flow.normalized(), 13.0)
	# Mark either end of the alignment lane so both marks remain visible around the hull.
	var mark_offset: float = Site.launch_bounds.size.y * 0.43
	_append_chevron(_launch_marks, samples[0] - Vector2(0.0, mark_offset), Vector2.DOWN, 12.0)
	_append_chevron(_launch_marks, samples[0] + Vector2(0.0, mark_offset), Vector2.DOWN, 12.0)
	_guide_range = Vector2(Site.launch_bounds.position.y - 70.0, Site.flow_end.y)
	queue_redraw()

func sync_view(camera_y: float, route_enabled: bool, phase: int, raft_position: Vector2, raft_velocity: Vector2) -> void:
	visible = (camera_y < _guide_range.y and camera_y + VIEW_HEIGHT > _guide_range.x) \
		or (route_enabled and phase != CargoRaft.Phase.IDLE and _in_view(raft_position.y, camera_y, 70.0))
	if not visible:
		return
	position.y = -camera_y
	var idle := phase == CargoRaft.Phase.IDLE
	var secured := phase == CargoRaft.Phase.SECURED
	var recovering := phase == CargoRaft.Phase.RECOVERY
	_launch.visible = route_enabled and idle and _in_view(_launch.position.y, camera_y, Site.launch_bounds.size.y * 0.5 + 40.0)
	if _show_guidance != route_enabled or _show_launch_marks != _launch.visible:
		_show_guidance = route_enabled
		_show_launch_marks = _launch.visible
		queue_redraw()
	_receiver.visible = route_enabled and _in_view(_receiver.position.y, camera_y, Site.capture_bounds.size.y * 0.5 + 70.0)
	_raft.visible = route_enabled and not idle and _in_view(raft_position.y, camera_y, 50.0)
	_recovery.visible = recovering and _raft.visible
	if _recovery.visible:
		# A collision can stop the raft before it reaches the downstream pocket.
		var recovery_center: Vector2 = Site.recovery_bounds.get_center() if Site.recovery_bounds.has_point(raft_position) else raft_position
		_recovery.position = recovery_center
	_crew_line.visible = secured and _raft.visible
	_status.visible = (secured or recovering) and _raft.visible
	if not _raft.visible:
		return
	_raft.position = raft_position
	var drifting := phase == CargoRaft.Phase.DRIFTING
	$Raft/DriftWake.visible = drifting and raft_velocity.length_squared() > 4.0
	_raft.rotation = raft_velocity.angle() - PI * 0.5 if drifting else 0.0
	if _status.visible:
		_status.position = raft_position + Vector2(0.0, -24.0)
		$Status/Secured.visible = secured
		$Status/Recovery.visible = recovering
	if _crew_line.visible and (_crew_line.get_point_count() != 2 or _crew_line.get_point_position(1) != raft_position):
		var hook: Vector2 = _receiver.position + $Receiver/CrewFloat.position + Vector2(36.0, -8.0)
		_crew_line.points = PackedVector2Array([hook, raft_position])

func _in_view(world_y: float, camera_y: float, margin: float) -> bool:
	return world_y > camera_y - margin and world_y < camera_y + VIEW_HEIGHT + margin

func _flow_arrows(path: PackedVector2Array) -> PackedVector2Array:
	var strokes := PackedVector2Array()
	# Follow the simulated position, including its startup acceleration and slow edges.
	for index in range(1, path.size(), 2):
		if path[index].distance_squared_to(path[index - 1]) > 16.0:
			_append_chevron(strokes, path[index], path[index - 1].direction_to(path[index]), 10.0)
	return strokes

func _append_chevron(strokes: PackedVector2Array, point: Vector2, direction: Vector2, width: float) -> void:
	var side := direction.orthogonal() * width
	var back := point - direction * width * 0.65
	strokes.append(back + side)
	strokes.append(point)
	strokes.append(point)
	strokes.append(back - side)

func _draw() -> void:
	if not _show_guidance:
		if not _current_marks.is_empty():
			draw_multiline(_current_marks, Color(CATCH_COLOR, 0.48), 2.0, true)
		return
	if not _catch_marks.is_empty():
		draw_multiline(_catch_marks, Color(CATCH_COLOR, 0.73), 3.0, true)
	if not _recovery_marks.is_empty():
		draw_multiline(_recovery_marks, Color(RECOVERY_COLOR, 0.48), 2.0, true)
	if _show_launch_marks and not _launch_marks.is_empty():
		draw_multiline(_launch_marks, CATCH_COLOR, 3.0, true)
