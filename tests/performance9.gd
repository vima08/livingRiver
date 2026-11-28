extends "res://tests/performance8.gd"

# The same runner and trace are used in both projects. The baseline has no wildlife helper.
var trace_path := ""
var replay: Dictionary = {}
var wildlife: Object

func setup() -> void:
	var setup_start := Time.get_ticks_usec()
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--trace="):
			trace_path = argument.trim_prefix("--trace=")
	if not trace_path.is_empty():
		var parsed = JSON.parse_string(FileAccess.get_file_as_string(trace_path))
		if not parsed is Dictionary or parsed.get("frames", []).is_empty():
			push_error("Expected a recorded wildlife replay")
			quit(1)
			return
		replay = parsed
	super()
	if is_instance_valid(game) and not replay.is_empty():
		if not is_equal_approx(-region, float(replay.site_y)):
			push_error("Replay site differs from the requested region")
			quit(1)
			return
		wildlife = game.get("hippo")
		game.selected_gear = int(replay.gear)
		game.cruise_active = true
		stage_frame(0)
	setup_ms = float(Time.get_ticks_usec() - setup_start) / 1000.0

func stage_frame(index: int) -> void:
	if replay.is_empty():
		super(index)
		return
	var frame_index: int = replay.capture_index if finished else posmod(index - STARTUP_COUNT - 1, replay.frames.size())
	var frame: Dictionary = replay.frames[frame_index]
	game.elapsed = frame.elapsed
	game.boat_pos = Vector2(frame.x, frame.y)
	game.velocity = Vector2(frame.vx, frame.vy)
	game.camera_y = frame.camera_y
	game.fuel = frame.fuel
	game.engine_throttle = frame.throttle
	if wildlife != null:
		var animal: Dictionary = frame.wildlife
		wildlife.phase = int(animal.phase)
		wildlife.position = Vector2(animal.x, animal.y)
		wildlife.heading = Vector2(animal.heading_x, animal.heading_y)
		wildlife.elapsed = animal.elapsed
		wildlife._phase_time = animal.phase_time

func replay_metadata() -> Dictionary:
	if replay.is_empty():
		return {"mode": "sweep"}
	return {
		"mode": "replay",
		"replay_source": FileAccess.get_sha256(trace_path),
		"replay_frames": replay.frames.size(),
		"replay_moving_frames": replay.moving_frames,
		"replay_capture_frame": replay.capture_index + 1,
		"replay_hull": replay.hull,
		"replay_uses_wildlife": wildlife != null,
	}
