@tool
extends Node2D

const ART_RADIUS := 34.0
const BODY_TEXTURE_SIZE := 192
const BODY_TEXTURE_SCALE := 2.0

func _ready() -> void:
	if not Engine.is_editor_hint() and DisplayServer.get_name() != "headless":
		_cache_body()

func _cache_body() -> void:
	# Keep the authored polygons in the editor. In play, render the static body
	# once at double resolution and move a single sprite with the live ripples.
	var body: Node2D = $Body
	var source := SubViewport.new()
	source.name = "BodyTexture"
	source.size = Vector2i(BODY_TEXTURE_SIZE, BODY_TEXTURE_SIZE)
	source.transparent_bg = true
	source.disable_3d = true
	source.world_2d = World2D.new()
	add_child(source)
	var texture_origin := Node2D.new()
	texture_origin.position = Vector2(source.size) * 0.5
	texture_origin.scale = Vector2.ONE * BODY_TEXTURE_SCALE
	source.add_child(texture_origin)
	body.reparent(texture_origin, false)
	source.render_target_update_mode = SubViewport.UPDATE_ONCE

	var sprite := Sprite2D.new()
	sprite.name = "CachedBody"
	sprite.texture = source.get_texture()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sprite.scale = Vector2.ONE / BODY_TEXTURE_SCALE
	var material := CanvasItemMaterial.new()
	material.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	sprite.material = material
	add_child(sprite)

## Gameplay and preview use the shared site's body radius. Ripples sit outside it.
func set_pose(direction: Vector2, radius: float, time: float) -> void:
	rotation = direction.angle()
	scale = Vector2.ONE * radius / ART_RADIUS
	# The silhouette stays put while the surface water breathes and spreads.
	var ripple := sin(time * 4.0)
	$OuterRipple.scale = Vector2.ONE * (1.04 + ripple * 0.07)
	$OuterRipple.modulate.a = 0.73 - ripple * 0.18
	$BowRipple.position.x = sin(time * 5.6) * 1.5
