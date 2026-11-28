extends SceneTree

const Site = preload("res://resources/scout_site.tres")
const Flight = preload("res://scripts/scout_flight.gd")
const Profile = preload("res://scripts/player_profile.gd")

var game: Node
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1

func launch(id := "luma_koya") -> void:
	var profile := Profile.new("", false)
	if id == "luma_koya":
		profile.award_order(profile.begin_mission("base_full"), "luma_food")
	elif id == "koya_luma":
		profile.award_order(profile.begin_mission("base_light"), "koya_filters")
	game.profile = profile
	game.ui_screen = "map"
	assert(game.select_contract(id))
	game.start_run()
	assert(game.select_gear(2))

func endpoint_checks() -> void:
	var edges: Rect2 = Site.survey_bounds
	for fps in [30, 60, 120]:
		for corner in [edges.position, edges.end, Vector2(edges.end.x, edges.position.y), Vector2(edges.position.x, edges.end.y)]:
			var flight := Flight.new(Site)
			assert(flight.launch(Site.mooring_center))
			var delta := 1.0 / float(fps)
			var stayed_in_bounds := true
			var furthest := 0.0
			for step in int(13 * fps):
				if not flight.active():
					break
				flight.advance(delta, flight.position.direction_to(corner))
				var p := flight.position
				stayed_in_bounds = stayed_in_bounds and p == p.clamp(edges.position, edges.end)
				furthest = maxf(furthest, p.distance_to(flight.home))
			check(stayed_in_bounds and furthest >= corner.distance_to(flight.home) - Flight.FLIGHT_SPEED * delta
				and flight.position == flight.home and flight.phase == Flight.Phase.SPENT
				and flight.automatic_return and flight.battery >= 0.25,
				"%d Hz reaches bound %s and returns at %.3f s reserve" % [fps, corner, flight.battery])

func guards_and_recovery() -> void:
	launch()
	check(not game.launch_scout(), "F outside the mooring cannot launch")
	game.boat_pos = Site.mooring_center + Vector2(70, 0)
	check(not game.launch_scout(), "Center inside but capsule outside is rejected")
	game.boat_pos = Site.mooring_center
	game.velocity = Vector2(0, -15)
	check(not game.launch_scout(), "Moving above the launch threshold is rejected")
	game.velocity = Vector2.ZERO
	game.cruise_active = true
	check(not game.launch_scout(), "Active cruise is rejected at the mooring")
	game.cruise_active = false
	check(game.launch_scout(), "Stopped full capsule in the mooring can launch")
	var moored: Vector2 = game.boat_pos
	var fuel: float = game.fuel
	var gear: int = game.selected_gear
	game.advance_scout(0.2, Vector2.UP)
	game.simulate(0.1, Vector2(1, -1), false, true)
	check(not game.select_gear(1) and game.selected_gear == gear and game.boat_pos == moored
		and game.fuel == fuel and not game.can_deliver(), "Flight grants exclusive input and zero moored fuel drain")
	game.state = "paused"
	var frame := [game.drone.position, game.drone.battery, game.camera_y, game.elapsed]
	game.open_settings()
	game.advance_scout(0.3, Vector2.RIGHT)
	check(frame == [game.drone.position, game.drone.battery, game.camera_y, game.elapsed], "Pause and Settings freeze the flight and camera")
	game.close_screen()
	game.resume_run()
	game.open_map()
	check(game.drone.phase == Flight.Phase.READY and game.boat_pos == game.luma_pos and game.profile.credits == 60
		and not game.drone.ramp_seen and not game.drone.bypass_seen, "Abandon flight restores the last committed landing")
	launch()
	game.boat_pos = Site.mooring_center
	game.camera_y = game.boat_pos.y - 520.0
	var mooring_camera: float = game.camera_y
	assert(game.launch_scout())
	for step in 12:
		game.advance_scout(1.0 / 60.0, Vector2.ZERO)
	check(game.camera_y == mooring_camera, "Hover at the mooring preserves camera framing")
	game.drone.recall()
	game.advance_scout(1.0 / 60.0, Vector2.ZERO)
	check(game.camera_y == mooring_camera and game.drone.phase == Flight.Phase.SPENT, "Immediate recall lands without a camera jump")
	game.fuel = 0.001
	game.simulate(1.0 / 60.0, Vector2.ZERO, true, false)
	check(game.state == "failure" and not game._scout_input_locked, "Fuel failure during handoff restores normal result input")
	launch("koya_luma")
	game.boat_pos = Site.mooring_center
	check(not game.launch_scout(), "Southbound route cannot launch this flight")

func complete_journey(mode: String) -> void:
	launch()
	var has_flown := false
	var reached_mooring := false
	var held_position := Vector2.ZERO
	var held_fuel := 0.0
	var secured := true
	var delta := 1.0 / 60.0
	for step in 18000:
		if game.state != "running":
			break
		if game.drone.active():
			var direction := Vector2.ZERO
			if not game.drone.ramp_seen:
				direction = game.drone.position.direction_to(Site.ramp_observation())
			elif not game.drone.bypass_seen:
				direction = game.drone.position.direction_to(Site.bypass_observation())
			elif mode == "manual":
				game.drone.recall()
			game.advance_scout(delta, direction)
			secured = secured and game.boat_pos == held_position and game.fuel == held_fuel
			continue
		var controls: Array = game.pilot_controls()
		var remaining: float = game.boat_pos.y - Site.mooring_center.y
		if mode != "skip" and not has_flown and remaining < 650.0:
			reached_mooring = true
			if game.can_launch_scout():
				has_flown = game.launch_scout()
				held_position = game.boat_pos
				held_fuel = game.fuel
				continue
			var speed: float = absf(game.velocity.y)
			if remaining <= speed * speed / 780.0 + 2.0:
				controls = [Vector2.ZERO, true, false]
			else:
				var steer: float = clampf((Site.mooring_center.x - game.boat_pos.x) * 0.02 - game.velocity.x * 0.006, -1.0, 1.0)
				controls = [Vector2(steer, -1), false, false]
		game.simulate(delta, controls[0], controls[1], controls[2])
	if mode != "skip":
		check(reached_mooring and has_flown and secured and game.drone.phase == Flight.Phase.SPENT
			and game.drone.ramp_seen and game.drone.bypass_seen and game.drone.battery > 0.0
			and game.drone.automatic_return == (mode == "auto") and not game.launch_scout(),
			mode + " flight reveals both routes, returns and uses one sortie")
	check(game.state == "success" and game.hull == 100.0 and game.fuel >= 5.0 and game.run_support == 100
		and game.profile.credits == 160 and game.profile.current_landing == "koya", mode + " complete Koya delivery")
	print("JOURNEY10 %s %.2f s / %.2f fuel / %.2f hull / %d support / %s / reserve %.3f"
		% [mode, game.elapsed, game.fuel, game.hull, game.run_support, game.profile.current_landing, game.drone.battery])

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("test_mode", true)
	root.add_child(game)
	game.set_physics_process(false)
	endpoint_checks()
	guards_and_recovery()
	for mode in ["skip", "manual", "auto"]:
		complete_journey(mode)
	game.free()
	print("SCOUT10_CHECKS failures=", failures)
	quit(0 if failures == 0 else 1)
