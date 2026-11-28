@tool
extends Node2D

const Text = preload("res://scripts/localization.gd")
const POCKET_ART_SIZE := Vector2(38, 30)

@export_enum("Outside lane", "Waiting pocket", "Lane waymark") var kind: int = 0:
	set(value):
		kind = value
		if is_node_ready():
			_update_kind()

func _ready() -> void:
	_update_kind()

func _update_kind() -> void:
	$Lane.visible = kind == 0
	$Wait.visible = kind == 1
	$Waymark.visible = kind == 2

func set_pocket_size(half_size: Vector2) -> void:
	$Wait/Pocket.scale = half_size / POCKET_ART_SIZE
	var caption: Label = $Wait/Caption
	caption.position.x = -half_size.x - 6.0 - caption.size.x

func refresh_locale() -> void:
	$Lane/Caption.text = Text.t("Outside lane")
	$Wait/Caption.text = Text.t("Wait here")
