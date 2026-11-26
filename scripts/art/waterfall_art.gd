@tool
extends Node2D

const Layout = preload("res://scripts/river_layout.gd")
const Localization = preload("res://scripts/localization.gd")
const GEOMETRY = preload("res://resources/waterfall_layout.tres")
const SPILL_HALF_WIDTH := 50.0
const CHUTE_HALF_WIDTH := 72.0
const MARKER_HALF_WIDTH := 54.0

## Use the native arrangement when showing the asset outside the river.
@export var gallery_display := false

@onready var _west_foam: Node2D = $WestSpill/Foam
@onready var _east_foam: Node2D = $EastSpill/Foam
@onready var _slip_lines: Polygon2D = $Chute/SlipLines
@onready var _lower_ripples: Line2D = $Chute/LowerRipples

func _ready() -> void:
	if not gallery_display:
		GEOMETRY.changed.connect(_sync_geometry)
		_sync_geometry()
	refresh_locale()

func _sync_geometry() -> void:
	var center: Vector2 = GEOMETRY.center
	var river_left := Layout.main_interval(center.y).x
	var split_left: float = GEOMETRY.divider_interval(center.y).x
	var ramp_width: float = GEOMETRY.ramp_half_width
	_fit_spill($WestSpill, river_left - center.x, -ramp_width, false)
	_fit_spill($EastSpill, ramp_width, split_left - center.x, true)
	$Chute.scale = Vector2(ramp_width / CHUTE_HALF_WIDTH, GEOMETRY.gate_offset / 100.0)
	_fit_gate($DropLane, 1.0)
	_fit_gate($RampLane, -1.0)
	_position_signs($DropSign, $NorthBypassSign, -1.0)
	_position_signs($RampSign, $SouthBypassSign, 1.0)
	$BypassWaymark.position.x = _bypass_x(center.y) - center.x

func _fit_gate(gate: Node2D, direction: float) -> void:
	gate.position.y = GEOMETRY.entry_y(direction) - GEOMETRY.center.y
	var floats: Polygon2D = gate.get_node("GateFloats")
	floats.scale.x = GEOMETRY.entry_half_width / MARKER_HALF_WIDTH

func _fit_spill(spill: Node2D, left: float, right: float, mirror: bool) -> void:
	spill.visible = right > left
	spill.position.x = (left + right) * 0.5
	spill.scale.x = (right - left) * 0.5 / SPILL_HALF_WIDTH * (-1.0 if mirror else 1.0)

func _position_signs(shortcut: Node2D, bypass: Node2D, side: float) -> void:
	var y: float = GEOMETRY.center.y + side * (GEOMETRY.split_half_length - 70.0)
	var water := Layout.main_interval(y)
	shortcut.position = Vector2(maxf(water.x + 80.0, GEOMETRY.shortcut_x(y) - 105.0), y) - GEOMETRY.center
	bypass.position = Vector2(_bypass_x(y), y) - GEOMETRY.center

func _bypass_x(y: float) -> float:
	var base_right := Layout.river_center(y) + Layout.river_half_width(y)
	return GEOMETRY.bypass_x(y, base_right)

func refresh_locale() -> void:
	$DropSign/Caption.text = Localization.t("Drop")
	$RampSign/Caption.text = Localization.t("Ramp")
	$NorthBypassSign/Caption.text = Localization.t("Bypass")
	$SouthBypassSign/Caption.text = Localization.t("Bypass")

func set_animation_time(time: float) -> void:
	if not $Chute.visible:
		return
	_west_foam.position.y = sin(time * 5.0) * 2.0
	_east_foam.position.y = sin(time * 5.0 + 1.3) * 2.0
	_slip_lines.modulate.a = 0.78 + sin(time * 5.0 + 0.5) * 0.22
	_lower_ripples.position.y = sin(time * 3.0) * 4.0

func set_camera_y(camera_y: float) -> void:
	var screen_y: float = GEOMETRY.center.y - camera_y
	var margin: float = GEOMETRY.split_half_length + 50.0
	visible = screen_y > -margin and screen_y < 720.0 + margin
	if not visible:
		return
	position = Vector2(GEOMETRY.center.x, screen_y)
	var show_lip := screen_y > -140.0 and screen_y < 860.0
	for part in [$WestSpill, $EastSpill, $Chute, $BypassWaymark]:
		part.visible = show_lip
	for part in [$DropLane, $RampLane, $DropSign, $RampSign, $NorthBypassSign, $SouthBypassSign]:
		var part_y: float = screen_y + part.position.y
		part.visible = part_y > -72.0 and part_y < 792.0
