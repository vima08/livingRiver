extends SceneTree

const Site = preload("res://resources/scout_site.tres")
const Layout = preload("res://scripts/river_layout.gd")
const Waterfall = Layout.DEFAULT_WATERFALL
const Profile = preload("res://scripts/player_profile.gd")
const Starter = preload("res://resources/engines/river_twin.tres")
const Upgraded = preload("res://resources/engines/river_triple.tres")
const BOAT_RADIUS := 18.0
const BOAT_HALF_AXIS := 17.0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var pocket: Rect2 = Site.mooring_bounds()
	var axis := Vector2.DOWN * BOAT_HALF_AXIS
	var launch_edge := pocket.end - axis - Vector2.ONE * BOAT_RADIUS
	check(Site.contains_hull(launch_edge, axis, BOAT_RADIUS)
		and not Site.contains_hull(launch_edge + Vector2.DOWN, axis, BOAT_RADIUS)
		and not Site.contains_hull(launch_edge + Vector2.RIGHT, axis, BOAT_RADIUS),
		"Full capsule fits exactly at launch edge and a protruding bow or side rejects launch")

	# The strip includes a 96 wu braking run south of the painted pocket.
	var approach := pocket.expand(pocket.end + Vector2.DOWN * 96.0)
	var bank_gap := INF
	var current := 0.0
	for y in range(int(approach.position.y), int(approach.end.y) + 1):
		var water := Layout.main_interval(y)
		bank_gap = minf(bank_gap, minf(approach.position.x - water.x, water.y - approach.end.x))
		for x: float in [approach.position.x, approach.get_center().x, approach.end.x]:
			current = maxf(current, Layout.current_at(Vector2(x, y)).length())
	var rock_gap := INF
	for rock: Dictionary in Layout.build().rocks:
		var nearest := Vector2(clampf(rock.pos.x, approach.position.x, approach.end.x),
			clampf(rock.pos.y, approach.position.y, approach.end.y))
		rock_gap = minf(rock_gap, nearest.distance_to(rock.pos) - rock.radius)
	check(bank_gap > 90.0 and is_zero_approx(current) and rock_gap > 200.0,
		"Pocket and braking run clear both banks and rocks, gaps %.2f / %.2f wu, current %.2f wu/s" % [bank_gap, rock_gap, current])
	check(pocket.position.y - (Waterfall.center.y + Waterfall.split_half_length) >= 60.0,
		"Full mooring ends at least 60 wu before the divider tip")

	var ramp: PackedVector2Array = Site.ramp_line()
	var bypass: PackedVector2Array = Site.bypass_line()
	var all_lines_clear := true
	for line: PackedVector2Array in [ramp, bypass]:
		for i in range(1, line.size()):
			var steps := ceili(line[i - 1].distance_to(line[i]))
			for step in range(steps + 1):
				var point := line[i - 1].lerp(line[i], float(step) / float(steps))
				for sample: Vector2 in [point - axis, point, point + axis]:
					all_lines_clear = all_lines_clear and Layout.resolve_bank(sample, BOAT_RADIUS).is_equal_approx(sample)
	check(all_lines_clear and ramp[1].y == Waterfall.entry_y(-1.0) and ramp[3].y == Waterfall.landing_y(-1.0)
		and ramp[-1].is_equal_approx(bypass[-1]) and ramp[-1].y < Waterfall.center.y - Waterfall.split_half_length,
		"Both lines clear the hull and rejoin past the divider, with correct ramp entry and landing")
	var ramp_observation: Vector2 = Site.ramp_observation()
	var bypass_observation: Vector2 = Site.bypass_observation()
	var bounds: Rect2 = Site.survey_bounds
	var surveyed_flight := (Site.mooring_center.distance_to(ramp_observation)
		+ ramp_observation.distance_to(bypass_observation) + bypass_observation.distance_to(Site.mooring_center))
	check((bounds.grow(-40.0).has_point(ramp_observation) and bounds.grow(-40.0).has_point(bypass_observation))
		and bypass_observation.x - ramp_observation.x > 130.0 and bounds.encloses(pocket)
		and bounds.position.x > 0.0 and bounds.end.x < 1280.0,
		"Both survey points and departure fit the fixed-width camera; shortest two-reveal round trip %.2f wu" % surveyed_flight)
	print("Observation points ramp=", ramp_observation, " bypass=", bypass_observation)
	braking_checks()
	if "--capture-approach" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		await capture_approach()
	print("SCOUT_SITE10 failures=", failures)
	quit(1 if failures else 0)

func braking_checks() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("test_mode", true)
	root.add_child(game)
	game.set_physics_process(false)
	game.contract_id = "base_full"
	for fps: int in [30, 60, 120]:
		for engine: Resource in [Starter, Upgraded]:
			game.reset_run()
			game.start_run()
			game.engine = engine
			var speed: float = engine.speed_for(2 if engine == Starter else 3)
			game.boat_pos = Site.mooring_center + Vector2.DOWN * 50.0
			game.velocity = Vector2.UP * speed
			for step in fps:
				game.simulate(1.0 / fps, Vector2.ZERO, true, false)
			var hull_axis := Vector2.DOWN.rotated(game.boat_angle()) * BOAT_HALF_AXIS
			check(game.velocity == Vector2.ZERO and game.hull == 100.0 and game.manifest.full_load()
				and Site.contains_hull(game.boat_pos, hull_axis, BOAT_RADIUS),
				"Heavy starter/upgrade braking at %d Hz from %.0f wu/s stops at y=%.2f inside the pocket" % [fps, speed, game.boat_pos.y])
	game.free()

func capture_approach() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("test_mode", true)
	root.add_child(game)
	game.profile = Profile.new("", false)
	game.profile.award_order(game.profile.begin_mission("base_full"), "luma_food")
	game.ui_screen = "map"
	assert(game.select_contract("luma_koya"))
	game.start_run()
	game.select_gear(2)
	for frame in 3:
		await process_frame
	game.boat_pos = Site.mooring_center + Vector2.DOWN * 145.0
	game.velocity = Vector2.UP * 155.0
	game.camera_y = game.boat_pos.y - 520.0
	await physics_frame
	push_key(KEY_W, true)
	for frame in 3:
		await physics_frame
	push_key(KEY_W, false)
	var target_y: float = Site.mooring_center.y + 50.0
	for frame in 120:
		if game.boat_pos.y <= target_y:
			break
		await physics_frame
	check(game.cruise_active and game.boat_pos.y <= target_y and game.velocity.y < -150.0,
		"Normal-clock physical W maintains starter cruise along the staged approach")
	push_key(KEY_S, true)
	for frame in 48:
		await physics_frame
	push_key(KEY_S, false)
	var hull_axis := Vector2.DOWN.rotated(game.boat_angle()) * BOAT_HALF_AXIS
	check(not game.cruise_active and game.velocity == Vector2.ZERO and game.hull == 100.0
		and Site.contains_hull(game.boat_pos, hull_axis, BOAT_RADIUS),
		"Normal-clock physical S stops the full hull in the pocket at %s after %.2fs" % [game.boat_pos, game.elapsed])
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	check(image.save_png("res://doc/evidence/scout10-staged-mooring.png") == OK,
		"Captured staged mooring at %dx%d" % [image.get_width(), image.get_height()])
	game.free()

func push_key(key: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.pressed = pressed
	Input.parse_input_event(event)

func check(condition: bool, message: String) -> void:
	print(("PASS " if condition else "FAIL ") + message)
	if not condition:
		failures += 1
