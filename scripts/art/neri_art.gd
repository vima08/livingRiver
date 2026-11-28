@tool
extends Node2D

const Text = preload("res://scripts/localization.gd")
@export var received := false:
	set(value):
		received = value
		_sync()

@onready var flow_glint: Polygon2D = $Received/FlowGlint

func _ready() -> void:
	_sync()
	if not Engine.is_editor_hint():
		refresh_locale()

func _sync() -> void:
	if not is_node_ready():
		return
	$Waiting.visible = not received
	$Received.visible = received

func set_received(value: bool) -> void:
	if received != value:
		received = value

func set_animation_time(time: float) -> void:
	if received:
		var fall := fposmod(time * 32.0, 10.0)
		flow_glint.position = Vector2(-maxf(fall - 4.0, 0.0) * 0.5, fall)

func refresh_locale() -> void:
	for label: Node in find_children("*", "Label", true, false):
		if label.has_meta("localization_key"):
			label.text = Text.t(str(label.get_meta("localization_key")))
