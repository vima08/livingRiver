@tool
extends Node2D

signal geometry_changed

const ART_RADIUS := 125.0
const TANGENTIAL_SPEED := 64.0
const INWARD_SPEED := 12.0
const MAX_VELOCITY := 65.12

## World coordinates. RiverWorld projects this point onto the scrolling canvas.
@export var center := Vector2.ZERO:
	set(value):
		center = value
		geometry_changed.emit()
## Shared radius of the visible flow and physical influence, in world units.
@export_range(30.0, 250.0, 1.0, "suffix:wu") var radius := ART_RADIUS:
	set(value):
		radius = value
		_sync_art()
		geometry_changed.emit()
## The visible foam and tangential flow turn in the same direction.
@export var clockwise := true:
	set(value):
		clockwise = value
		_sync_art()

func _ready() -> void:
	_sync_art()

func _sync_art() -> void:
	if not is_node_ready():
		return
	var size_factor := radius / ART_RADIUS
	$Water.scale = Vector2(size_factor, size_factor if clockwise else -size_factor)

func world_center() -> Vector2:
	return center

func get_velocity(world_pos: Vector2) -> Vector2:
	var offset := world_pos - center
	var fraction := offset.length() / radius
	if fraction <= 0.14 or fraction >= 1.0:
		return Vector2.ZERO
	# A still core and eased outer edge avoid a singularity or abrupt speed changes.
	var strength := smoothstep(0.14, 0.56, fraction) * (1.0 - smoothstep(0.56, 1.0, fraction))
	var outward := offset.normalized()
	var tangent := Vector2(-outward.y, outward.x) * (1.0 if clockwise else -1.0)
	return (tangent * TANGENTIAL_SPEED - outward * INWARD_SPEED) * strength

func set_animation_time(time: float) -> void:
	$Water/OuterFlow.rotation = fposmod(time * 0.24, TAU)
	$Water/Spirals.rotation = fposmod(time * 0.38, TAU)
	$Water/InnerFlow.rotation = fposmod(time * 0.53, TAU)
