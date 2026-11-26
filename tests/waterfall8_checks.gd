extends SceneTree

const Layout = preload("res://scripts/river_layout.gd")
const Falls = Layout.DEFAULT_WATERFALL
const Profile = preload("res://scripts/player_profile.gd")

var game: Node
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, description: String) -> void:
	print(("PASS " if condition else "FAIL ") + description)
	if not condition:
		failures += 1

func launch(id: String, gear: int = 2) -> void:
	var profile := Profile.new("", false)
	if id == "luma_koya":
		profile.award_order(profile.begin_mission("base_full"), "luma_food")
	elif id == "koya_luma":
		profile.award_order(profile.begin_mission("base_light"), "koya_filters")
	game.profile = profile
	game.ui_screen = "map"
	assert(game.select_contract(id))
	game.start_run()
	assert(game.select_gear(gear))

func stage(sign_y: float, x: float, speed: float, safety: float = 0.5) -> void:
	game.travel_sign = sign_y
	game.boat_pos = Vector2(x, Falls.entry_y(sign_y) - sign_y * safety)
	game.velocity = Vector2(0, speed * sign_y)

func crossing_checks() -> void:
	for fps in [30, 60, 120]:
		for direction in [-1.0, 1.0]:
			launch("base_full")
			stage(direction, Falls.center.x + 32.0, 130.0)
			game.simulate(1.0 / fps, Vector2(0, -1), false, true)
			check(game.crossing_active(), "Heavy staged entry %d Hz heading %.0f" % [fps, direction])
			var peak := 0.0
			var steps := 0
			while game.crossing_active() and steps < fps * 5:
				game.simulate(1.0 / fps, Vector2.ZERO, true, true)
				peak = maxf(peak, game.crossing_height())
				steps += 1
			check(not game.crossing_active() and game.boat_pos.is_finite() and game.velocity.is_finite()
				and is_equal_approx(game.boat_pos.y, Falls.landing_y(direction)) and peak > Falls.height * 0.97
				and game.hull == 100.0 and game.run_support == 0 and game.profile.current_landing == "base"
				and game.manifest.full_load(), "Unpowered settle, finite landing and retained cargo %d Hz heading %.0f" % [fps, direction])

	for test in [
		{"label": "Slow", "speed": 30.0, "x": 0.0, "gear": 2, "heading": -1.0},
		{"label": "Fast", "speed": 220.0, "x": 0.0, "gear": 2, "heading": -1.0},
		{"label": "Off-center", "speed": 130.0, "x": 80.0, "gear": 2, "heading": -1.0},
		{"label": "Reversing", "speed": 100.0, "x": 0.0, "gear": 9, "heading": 1.0},
	]:
		launch("base_full", test.gear)
		stage(-1.0, Falls.center.x + float(test.x), float(test.speed), 0.1)
		game.travel_sign = test.heading
		game.cruise_active = true
		game.simulate(1.0 / 60.0, Vector2(0, -1), false, false)
		check(not game.crossing_active() and game.boat_pos.y > Falls.entry_y(-1.0) and game.hull == 100.0
			and game.velocity == Vector2.ZERO and not game.cruise_active, test.label + " approach stops on its own side")
		var recovery_gear := 1 if test.gear == 9 else 9
		check(game.waterfall_notice().contains("%d + W" % recovery_gear) and game.select_gear(recovery_gear),
			test.label + " approach names a gear that moves away from the lip")
		for step in 30:
			game.simulate(1.0 / 60.0, Vector2(0, -1), false, false)
		check(game.boat_pos.y > Falls.entry_y(-1.0) + 10.0 and not game.crossing_active(),
			test.label + " recovery input leaves room to retry")

	launch("base_full")
	stage(-1.0, Falls.center.x, 130.0)
	game.simulate(1.0 / 60.0, Vector2(0, -1), false, false)
	assert(game.crossing_active())
	var position: Vector2 = game.boat_pos
	var fuel: float = game.fuel
	var height: float = game.crossing_height()
	game.state = "paused"
	for step in 60:
		game.simulate(1.0 / 60.0, Vector2.ZERO, true, true)
	check(game.boat_pos == position and game.fuel == fuel and game.crossing_height() == height, "Pause freezes the crossing")
	game.open_map()
	check(not game.crossing_active() and game.boat_pos == game.base_pos and game.ui_screen == "map", "Recovery clears the crossing despite paused state")

func loaded_bypasses() -> void:
	for direction in [-1.0, 1.0]:
		launch("base_full")
		game.travel_sign = direction
		game.pilot_waterfall_bypass = true
		var approach_y: float = Falls.center.y - direction * 1080.0
		game.boat_pos = Vector2(Layout.river_center(approach_y), approach_y)
		var entered_shortcut := false
		for step in 1800:
			var controls: Array = game.pilot_controls()
			game.simulate(1.0 / 60.0, controls[0], controls[1], controls[2])
			entered_shortcut = entered_shortcut or game.crossing_active()
			if (game.boat_pos.y - Falls.center.y) * direction >= 960.0:
				break
		check((game.boat_pos.y - Falls.center.y) * direction >= 960.0 and not entered_shortcut
			and game.hull == 100.0 and game.manifest.full_load(), "Heavy staged bypass heading %.0f clears both pools" % direction)

func journey(id: String, bypass: bool) -> float:
	launch(id)
	game.pilot_waterfall_bypass = bypass
	var started := 0.0
	var finished := 0.0
	var start_fuel := 0.0
	var transit_fuel := 0.0
	var crossing_frames := 0
	var origin_credits: int = game.profile.credits
	for step in 18000:
		if game.state != "running":
			break
		var controls: Array = game.pilot_controls()
		game.simulate(1.0 / 60.0, controls[0], controls[1], controls[2])
		var progress: float = (game.boat_pos.y - Falls.center.y) * game.travel_sign
		if started == 0.0 and progress > -960.0:
			started = game.elapsed
			start_fuel = game.fuel
		if finished == 0.0 and progress > 960.0:
			finished = game.elapsed
			transit_fuel = start_fuel - game.fuel
		if game.crossing_active():
			crossing_frames += 1
	var duration := finished - started
	var upstream := id == "luma_koya"
	var lane := "bypass" if bypass else "shortcut"
	print("%s %s total %.2fs, site %.2fs/%.2f fuel, fuel %.2f, hull %.2f, crossing frames %d, location %s" %
		[id, lane, game.elapsed, duration, transit_fuel, game.fuel, game.hull, crossing_frames, game.profile.current_landing])
	check(game.state == "success" and game.hull == 100.0 and game.fuel >= 5.0 and duration > 0.0
		and (crossing_frames == 0 if bypass else crossing_frames > 0)
		and game.profile.current_landing == ("koya" if upstream else "luma")
		and game.profile.credits - origin_credits == (100 if upstream else 60), id + " " + lane + " full journey")
	return duration

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("test_mode", true)
	root.add_child(game)
	game.set_physics_process(false)
	crossing_checks()
	loaded_bypasses()
	for id in ["luma_koya", "koya_luma"]:
		var shortcut := journey(id, false)
		var bypass := journey(id, true)
		check(bypass > shortcut + 0.5, id + " clean shortcut saves time")
	game.free()
	print("WATERFALL8_CHECKS failures=", failures)
	quit(0 if failures == 0 else 1)
