extends SceneTree

# Run this identical fixture in the accepted and candidate projects.
const SAMPLE_COUNT := 600
const WARMUP_US := 10000000
const STARTUP_COUNT := 31
const SWEEP_SPAN := 800.0

var game: Node
var region := 0.0
var label := ""
var output_dir := ""
var setup_ms := 0.0
var warmup_start_us := 0
var previous_frame_us := 0
var warmup_frame := 0
var sample_frame := 0
var frame_draws: Array[float] = []
var sample_positions: Array[Array] = []
var frame_intervals: Array[float] = []
var startup_intervals: Array[float] = []
var finished := false

func _initialize() -> void:
	setup.call_deferred()

func setup() -> void:
	var setup_start := Time.get_ticks_usec()
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--region="):
			region = argument.trim_prefix("--region=").to_float()
		elif argument.begins_with("--label="):
			label = argument.trim_prefix("--label=")
		elif argument.begins_with("--out="):
			output_dir = argument.trim_prefix("--out=")
	if region <= 0.0 or not label.is_valid_filename() or not output_dir.is_absolute_path():
		push_error("Expected --region, --label and an absolute --out directory")
		quit(1)
		return
	if DisplayServer.get_name() == "headless" or root.size != Vector2i(1280, 720):
		push_error("Benchmark requires a graphical 1280 by 720 viewport, got %s / %s" % [DisplayServer.get_name(), root.size])
		quit(1)
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("test_mode", true)
	configure_game_before_ready()
	root.add_child(game)
	game.set_physics_process(false)
	game.settings.set_locale("en")
	load("res://scripts/localization.gd").set_locale("en")
	game.ui_screen = ""
	game.state = "running"
	game.travel_sign = -1.0
	game.selected_gear = 2
	game.engine_throttle = 1.0
	game.show_fps = true
	stage_frame(0)
	setup_ms = float(Time.get_ticks_usec() - setup_start) / 1000.0

func configure_game_before_ready() -> void:
	pass

func stage_frame(index: int) -> void:
	game.elapsed = float(index) / 60.0
	var progress := clampf(float(index - STARTUP_COUNT) / SAMPLE_COUNT, 0.0, 1.0)
	game.boat_pos.y = -region + SWEEP_SPAN * (0.5 - progress)
	# Frozen main-channel centerline guarantees identical paths in both builds.
	var y: float = game.boat_pos.y
	game.boat_pos.x = 640.0 + sin(-y / 2300.0) * 115.0 + sin(-y / 780.0) * 28.0
	game.velocity = Vector2(0, -155)
	game.camera_y = game.boat_pos.y - 520.0

func _process(_delta: float) -> bool:
	if finished or not is_instance_valid(game):
		return false
	var now := Time.get_ticks_usec()
	if warmup_start_us == 0:
		warmup_start_us = now
	if now - warmup_start_us < WARMUP_US:
		if warmup_frame > 0 and warmup_frame <= STARTUP_COUNT:
			startup_intervals.append(float(now - previous_frame_us) / 1000.0)
		warmup_frame += 1
		stage_frame(posmod(warmup_frame - 1, SAMPLE_COUNT + STARTUP_COUNT))
		previous_frame_us = now
		return false
	if sample_frame == 0:
		stage_frame(1)
		previous_frame_us = now
		sample_frame = 1
		return false
	if sample_frame > STARTUP_COUNT:
		frame_intervals.append(float(now - previous_frame_us) / 1000.0)
		frame_draws.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		sample_positions.append([game.boat_pos.x, game.boat_pos.y, game.camera_y])
	stage_frame(sample_frame + 1)
	sample_frame += 1
	previous_frame_us = now
	if frame_intervals.size() == SAMPLE_COUNT:
		finished = true
		finish.call_deferred(float(now - warmup_start_us) / 1000.0 - float(frame_intervals.reduce(sum_values, 0.0)))
	return false

func sum_values(total: float, value: float) -> float:
	return total + value

func timing_summary(intervals: Array[float]) -> Dictionary:
	var sorted := intervals.duplicate()
	sorted.sort()
	var tails: Array[Dictionary] = []
	for i in intervals.size():
		if intervals[i] > 33.333:
			tails.append({"sample": i + 1, "interval_ms": intervals[i]})
	return {
		"samples": intervals.size(),
		"mean_ms": intervals.reduce(sum_values, 0.0) / intervals.size(),
		"p95_ms": sorted[ceili(intervals.size() * 0.95) - 1],
		"max_ms": sorted.back(),
		"over_33_333_ms": tails.size(),
		"tails": tails,
	}

func finish(warmup_and_settle_ms: float) -> void:
	var report := {
		"label": label, "region": region, "width": root.size.x, "height": root.size.y,
		"locale": "en", "direction": "northbound" if game.travel_sign < 0 else "southbound",
		"display": DisplayServer.get_name(),
		"adapter": RenderingServer.get_video_adapter_name(), "graphics_api": RenderingServer.get_video_adapter_api_version(),
		"audio_driver": AudioServer.get_driver_name(),
		"audio_mix": [game.settings.master, game.settings.music, game.settings.effects],
		"engine_audio_playing": game.audio.engine_player.playing,
		"music_audio_playing": game.audio.music_player.playing,
		"setup_ms": setup_ms, "startup_frame_timing": timing_summary(startup_intervals),
		"warmup_frames": warmup_frame, "warmup_and_settle_ms": warmup_and_settle_ms,
		"steady_frame_timing": timing_summary(frame_intervals),
		"mean_draw_calls": frame_draws.reduce(sum_values, 0.0) / frame_draws.size(),
	}
	report.merge(replay_metadata())
	var exit_code := 0
	if report.mean_draw_calls <= 0 or not report.engine_audio_playing or not report.music_audio_playing:
		push_error("The graphical benchmark must record draw calls and retain ordinary audio playback")
		exit_code = 1
	print("PERFORMANCE8 " + JSON.stringify(report))
	report["startup_intervals_ms"] = startup_intervals
	report["steady_intervals_ms"] = frame_intervals
	report["steady_draw_calls"] = frame_draws
	report["steady_boat_x_y_camera_y"] = sample_positions
	DirAccess.make_dir_recursive_absolute(output_dir)
	var file := FileAccess.open(output_dir.path_join("performance8-" + label + ".json"), FileAccess.WRITE)
	if file == null:
		push_error("Could not save performance evidence")
		quit(1)
		return
	file.store_string(JSON.stringify(report, "\t"))
	file.close()
	stage_frame(STARTUP_COUNT + SAMPLE_COUNT / 2)
	for i in 3:
		await process_frame
	var capture := root.get_texture().get_image()
	if capture == null or capture.save_png(output_dir.path_join("performance8-" + label + ".png")) != OK:
		push_error("Could not save matched midpoint capture")
		exit_code = 1
	game.queue_free()
	await process_frame
	quit(exit_code)

func replay_metadata() -> Dictionary:
	return {}
