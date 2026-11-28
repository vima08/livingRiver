@tool
extends Node2D

const Text = preload("res://scripts/localization.gd")
const POCKET_SIZE := Vector2(144, 156)

func set_pocket_size(pocket_size: Vector2) -> void:
	$Pocket.scale = pocket_size / POCKET_SIZE
	$Board.position.x = pocket_size.x * 0.5 + 12.0

func refresh_locale() -> void:
	$Board/Caption.text = Text.t("Scout mooring")
