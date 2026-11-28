extends "res://tests/performance9.gd"

# Same-process attribution only. Hidden layers suppress draw submissions while
# production world synchronization and animation scripts still run.
enum Presentation { ALL, NO_BODY, NONE }
const ORDER := [
	Presentation.ALL, Presentation.NO_BODY, Presentation.NONE,
	Presentation.NONE, Presentation.NO_BODY, Presentation.ALL,
]
var layers: Array[Node2D] = []
var body: CanvasItem
var phases: Array[Dictionary] = []

func setup() -> void:
	super()
	if not is_instance_valid(game):
		return
	var world := game.get_node("RiverWorld")
	body = world.get_node_or_null("Hippo/CachedBody")
	if body == null:
		body = world.get_node("Hippo/Body")
	for path in ["HippoMarkers", "Hippo"]:
		var art := world.get_node(path)
		var layer := Node2D.new()
		var index := art.get_index()
		world.add_child(layer)
		world.move_child(layer, index)
		art.reparent(layer)
		layers.append(layer)

func finish(warmup_and_settle_ms: float) -> void:
	if not phases.is_empty() and sample_positions != phases[0].positions:
		push_error("Layer probe must reuse the same path")
		quit(1)
		return
	phases.append({
		"presentation": Presentation.keys()[ORDER[phases.size()]],
		"timing": timing_summary(frame_intervals),
		"mean_draws": frame_draws.reduce(sum_values, 0.0) / frame_draws.size(),
		"warmup_and_settle_ms": warmup_and_settle_ms if phases.is_empty() else warmup_and_settle_ms - WARMUP_US / 1000.0,
		"intervals_ms": frame_intervals,
		"draws": frame_draws,
		"positions": sample_positions,
	})
	if phases.size() < ORDER.size():
		var next: Presentation = ORDER[phases.size()]
		body.visible = next == Presentation.ALL
		for layer in layers:
			layer.visible = next != Presentation.NONE
		finished = false
		sample_frame = 0
		frame_intervals = []
		frame_draws = []
		sample_positions = []
		warmup_start_us = Time.get_ticks_usec() - WARMUP_US
		return
	DirAccess.make_dir_recursive_absolute(output_dir)
	var file := FileAccess.open(output_dir.path_join("performance9-layer-" + label + ".json"), FileAccess.WRITE)
	if file == null:
		push_error("Unable to save layer probe")
		quit(1)
		return
	file.store_string(JSON.stringify({
		"label": label, "region": region, "width": root.size.x, "height": root.size.y,
		"audio_driver": AudioServer.get_driver_name(),
		"engine_audio_playing": game.audio.engine_player.playing,
		"music_audio_playing": game.audio.music_player.playing,
		"setup_ms": setup_ms,
		"startup_timing": timing_summary(startup_intervals), "startup_intervals_ms": startup_intervals,
		"phases": phases,
	}, "\t"))
	file.close()
	game.queue_free()
	await process_frame
	quit()
