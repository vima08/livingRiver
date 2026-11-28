extends SceneTree

const SITE = preload("res://resources/hippo_layout.tres")
const ENCOUNTER = preload("res://scripts/hippo_encounter.gd")
const STEP := 1.0 / 60.0
const GEAR := 1
const CAPTURE_PROGRESS := 0.5

func _initialize() -> void:
	record.call_deferred()

func record() -> void:
	var trace_path := ""
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--trace="):
			trace_path = argument.trim_prefix("--trace=")
	if not trace_path.is_absolute_path():
		fail("Expected an absolute --trace destination")
		return
	var game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("test_mode", true)
	root.add_child(game)
	game.set_physics_process(false)
	game.start_run()
	game.select_gear(GEAR)
	game.boat_pos = Vector2(SITE.bypass_center_x, SITE.warning_y(-1.0) + 45.0)
	game.velocity = Vector2.ZERO
	var animal = game.hippo
	var frames: Array[Dictionary] = []
	var capture_index := -1
	var first_moving_frame := -1
	var moving_frames := 0
	var moving_screen_y := Vector2(INF, -INF)
	var left_reach := false
	for i in range(600):
		var previous: Vector2 = animal.position
		game.simulate(STEP, Vector2.UP, false, false)
		var moved: bool = not animal.position.is_equal_approx(previous)
		if moved:
			if first_moving_frame < 0:
				first_moving_frame = i
			moving_frames += 1
			var screen_y: float = animal.position.y - game.camera_y
			moving_screen_y.x = minf(moving_screen_y.x, screen_y)
			moving_screen_y.y = maxf(moving_screen_y.y, screen_y)
		if capture_index < 0 and animal.phase == ENCOUNTER.Phase.CROSSING and animal._phase_time >= SITE.crossing_seconds * CAPTURE_PROGRESS:
			capture_index = i
		frames.append({
			"x": game.boat_pos.x, "y": game.boat_pos.y, "vx": game.velocity.x, "vy": game.velocity.y,
			"camera_y": game.camera_y, "elapsed": game.elapsed, "fuel": game.fuel, "throttle": game.engine_throttle,
			"wildlife": {
				"phase": animal.phase, "x": animal.position.x, "y": animal.position.y,
				"heading_x": animal.heading.x, "heading_y": animal.heading.y, "elapsed": animal.elapsed,
				"phase_time": animal._phase_time, "moved": moved
			}
		})
		if game.boat_pos.y <= SITE.center_y() - SITE.warning_distance - 30.0:
			left_reach = true
			break
	if not left_reach or game.hull != 100.0 or animal.phase != ENCOUNTER.Phase.CLEAR or moving_frames == 0 or capture_index < 0:
		fail("Replay must complete the northbound bypass with full hull and a visible crossing")
		return
	if moving_screen_y.x < SITE.body_radius or moving_screen_y.y > 720.0 - SITE.body_radius:
		fail("Replay animal must fit in view for its entire crossing")
		return
	var file := FileAccess.open(trace_path, FileAccess.WRITE)
	if file == null:
		fail("Unable to save trace at " + trace_path)
		return
	file.store_string(JSON.stringify({
		"capture_index": capture_index, "first_moving_index": first_moving_frame, "moving_frames": moving_frames,
		"moving_screen_y": [moving_screen_y.x, moving_screen_y.y],
		"direction": "northbound", "step_seconds": STEP, "gear": GEAR, "hull": game.hull, "contract": game.contract_id,
		"site_y": SITE.center_y(), "frames": frames,
	}, "\t", true, true))
	file.close()
	print("PERFORMANCE9_TRACE frames=%d moving=%d capture=%d hull=%.0f" % [frames.size(), moving_frames, capture_index + 1, game.hull])
	game.queue_free()
	await process_frame
	quit()

func fail(message: String) -> void:
	push_error(message)
	quit(1)
