extends "res://tests/performance8.gd"

const Layout = preload("res://scripts/river_layout.gd")
const PHYSICS_STEP := 1.0 / 60.0
const APPROACH_DISTANCE := 320.0
const EXIT_DISTANCE := 165.0

class TimedWaterfallArt extends "res://scripts/art/waterfall_art.gd":
	var animate_foam := true

	func set_animation_time(time: float) -> void:
		if animate_foam:
			super(time)

var direction := 0.0
var visual_mode := ""
var trace: Array[Dictionary] = []
var peak_index := 0
var peak_height := 0.0
var first_active_tick := 0
var active_ticks := 0
var trace_setup_ms := 0.0

func setup() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument == "--direction=north":
			direction = -1.0
		elif argument == "--direction=south":
			direction = 1.0
		elif argument.begins_with("--visual="):
			visual_mode = argument.trim_prefix("--visual=")
	if direction == 0.0 or visual_mode not in ["crossing", "ground"]:
		push_error("Expected --direction=north/south and --visual=crossing/ground")
		quit(1)
		return
	super()
	if not is_instance_valid(game):
		return
	var setup_start := Time.get_ticks_usec()
	if not record_trace():
		push_error("Production simulation did not record a clean crossing")
		quit(1)
		return
	stage_frame(0)
	trace_setup_ms = float(Time.get_ticks_usec() - setup_start) / 1000.0

func configure_game_before_ready() -> void:
	var art: Node2D = game.get_node("RiverWorld/Waterfall")
	art.set_script(TimedWaterfallArt)
	art.animate_foam = visual_mode == "crossing"

func record_trace() -> bool:
	var site = Layout.DEFAULT_WATERFALL
	if not is_equal_approx(region, -site.center.y):
		return false
	var start_y: float = site.center.y - direction * APPROACH_DISTANCE
	game.boat_pos = Vector2(site.shortcut_x(start_y), start_y)
	game.travel_sign = direction
	game.contract_id = "luma_koya" if direction < 0.0 else "koya_luma"
	game.manifest.configure_contract(game.contract_id)
	game.velocity = Vector2.ZERO
	game.elapsed = 0.0
	game.cruise_active = true
	for tick in range(300):
		game.simulate(PHYSICS_STEP, Vector2.UP, false, false)
		var helper = game.waterfall_crossing
		var height: float = game.crossing_height()
		var active: bool = game.crossing_active()
		if active:
			if active_ticks == 0:
				first_active_tick = trace.size() + 1
			active_ticks += 1
		if height > peak_height:
			peak_height = height
			peak_index = trace.size()
		trace.append({
			"position": game.boat_pos, "velocity": game.velocity, "camera_y": game.camera_y,
			"fuel": game.fuel, "throttle": game.engine_throttle, "active": active,
			"entry": helper._entry, "direction": helper._direction, "exit_y": helper._exit_y,
		})
		if not active and (game.boat_pos.y - site.center.y) * direction >= EXIT_DISTANCE:
			return active_ticks > 0 and peak_height > 0.0 and game.hull == 100.0
	return false

func stage_frame(index: int) -> void:
	if trace.is_empty():
		super(index)
		return
	var offset := peak_index if finished else posmod(index - STARTUP_COUNT - 1, trace.size())
	var sample := trace[offset]
	game.elapsed = float(index) * PHYSICS_STEP
	game.boat_pos = sample.position
	game.velocity = sample.velocity
	game.camera_y = sample.camera_y
	game.fuel = sample.fuel
	game.engine_throttle = sample.throttle
	var helper = game.waterfall_crossing
	helper.position = sample.position
	helper.active = sample.active and visual_mode == "crossing"
	helper._entry = sample.entry
	helper._direction = sample.direction
	helper._exit_y = sample.exit_y

func replay_metadata() -> Dictionary:
	return {
		"replay_visual_mode": visual_mode,
		"replay_animates_foam": visual_mode == "crossing",
		"replay_step_ms": PHYSICS_STEP * 1000.0,
		"replay_trace_ticks": trace.size(),
		"replay_first_active_tick": first_active_tick,
		"replay_active_trace_ticks": active_ticks,
		"replay_capture_tick": peak_index + 1,
		"replay_peak_height_world_units": peak_height,
		"replay_trace_setup_ms": trace_setup_ms,
	}
