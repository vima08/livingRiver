extends SceneTree

const Profile = preload("res://scripts/player_profile.gd")
const Raft = preload("res://scripts/cargo_raft.gd")

var game: Node
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, label: String) -> void:
	print("PASS " if condition else "FAIL ", Engine.physics_ticks_per_second, " Hz ", label)
	if not condition:
		failures += 1

func ticks(count: int) -> void:
	for index in range(count):
		await physics_frame

func key(code: int, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)

func tap(code: int) -> void:
	key(code, true)
	await ticks(4)
	key(code, false)
	await ticks(4)

func prepare(phase: int = Raft.Phase.IDLE) -> void:
	game.open_map()
	game.select_contract("koya_luma")
	game.start_run()
	var sample: Vector2 = Raft.DEFAULT_SITE.release_samples()[int(phase == Raft.Phase.RECOVERY)]
	game.boat_pos = sample
	game.camera_y = sample.y - 200.0
	if phase != Raft.Phase.IDLE:
		game.launch_raft()
	if phase in [Raft.Phase.SECURED, Raft.Phase.RECOVERY]:
		var step := 1.0 / Engine.physics_ticks_per_second
		for index in range(ceili(22.0 / step)):
			if game.raft.phase != Raft.Phase.DRIFTING:
				break
			game.simulate(step, Vector2.ZERO, true, false)
	await ticks(8)

func review_rate(rate: int) -> void:
	Engine.physics_ticks_per_second = rate
	await prepare()
	var sample: Vector2 = game.boat_pos
	game.boat_pos = sample + Vector2(0.0, -25.0)
	await tap(KEY_G)
	check(game.raft.phase == Raft.Phase.IDLE, "rejects a partial hull outside the pocket")
	game.boat_pos = sample
	game.velocity = Vector2(0.0, 55.0)
	await tap(KEY_G)
	check(game.raft.phase == Raft.Phase.IDLE, "rejects moving launch")
	await prepare()
	key(KEY_E, true)
	await tap(KEY_G)
	key(KEY_E, false)
	await ticks(4)
	check(game.raft.phase == Raft.Phase.IDLE and game.boat_has_food(), "G cannot release while E is held")
	await tap(KEY_G)
	var first_position: Vector2 = game.raft.position
	var first_elapsed: float = game.raft.elapsed
	await tap(KEY_G)
	check(game.raft.phase == Raft.Phase.DRIFTING and game.raft.position.y > first_position.y and game.raft.elapsed > first_elapsed,
		"repeated G cannot spawn another raft")
	await tap(KEY_ESCAPE)
	var paused_position: Vector2 = game.raft.position
	var paused_elapsed: float = game.raft.elapsed
	game.open_settings()
	await ticks(8)
	check(game.state == "paused" and game.ui_screen == "settings" and game.raft.position == paused_position and game.raft.elapsed == paused_elapsed,
		"Settings freezes actual drift, timer and pause state")
	game.close_screen()
	await ticks(8)
	check(game.raft.elapsed == paused_elapsed, "closing Settings keeps drift paused")
	await tap(KEY_ESCAPE)
	check(game.state == "running" and game.raft.elapsed > paused_elapsed and not game.cruise_active,
		"resume continues drift with cruise stopped")
	for phase in [Raft.Phase.IDLE, Raft.Phase.DRIFTING, Raft.Phase.SECURED, Raft.Phase.RECOVERY]:
		await prepare(phase)
		check(game.raft.phase == phase, "reset witness starts in phase %d" % phase)
		await tap(KEY_R)
		check(game.ui_screen == "map" and game.raft.phase == Raft.Phase.IDLE and game.profile.current_landing == "koya",
			"R from phase %d returns to Koya with no local raft" % phase)
		await prepare(phase)
		await tap(KEY_ESCAPE)
		game.return_to_menu()
		check(game.ui_screen == "menu" and game.raft.phase == Raft.Phase.IDLE and game.profile.current_landing == "koya",
			"End run from phase %d clears local raft and retains Koya" % phase)

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("test_mode", true)
	root.add_child(game)
	game.profile = Profile.new("", false)
	game.profile.award_order(game.profile.begin_mission("base_light"), "koya_filters")
	for rate in [30, 60, 120]:
		await review_rate(rate)
	print("RAFT_CONTROLS11 failures=%d" % failures)
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)
