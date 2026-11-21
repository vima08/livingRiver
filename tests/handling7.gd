extends SceneTree

const Profile = preload("res://scripts/player_profile.gd")
const Contracts = preload("res://scripts/river_contracts.gd")
const Layout = preload("res://scripts/river_layout.gd")

var game: Node
var trace: FileAccess
var failures := 0
var rows: Array[String] = []
var held := {}
var graphical: bool
var center: Vector2
var radius: float
var label := ""
var phase := ""
var started := 0
var ticks := 0


func _initialize() -> void:
	call_deferred("review")


func check(ok: bool, message: String) -> void:
	rows.append(("PASS " if ok else "FAIL ") + message)
	print(rows.back())
	if not ok:
		failures += 1


func key(code: int, down: bool) -> void:
	if held.get(code, false) == down:
		return
	held[code] = down
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)


func tap(code: int) -> void:
	key(code, true)
	await create_timer(0.07).timeout
	key(code, false)
	await create_timer(0.07).timeout


func capture(suffix: String) -> void:
	if graphical:
		await process_frame
		await game.save_capture("handling7-" + label + "-" + suffix + ".png")


func steer(value: float) -> void:
	if value < -0.001:
		Input.action_release("steer_right")
		Input.action_press("steer_left", -value)
	elif value > 0.001:
		Input.action_release("steer_left")
		Input.action_press("steer_right", value)
	else:
		Input.action_release("steer_left")
		Input.action_release("steer_right")


func sample() -> void:
	if ticks % 6 == 0:
		var position: Vector2 = game.boat_pos
		var velocity: Vector2 = game.velocity
		var current: Vector2 = game.current_at(position)
		trace.store_line("%s,%s,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%s,%s,%s" % [
			label, phase, (Time.get_ticks_msec() - started) / 1000.0, game.elapsed,
			position.x, position.y, velocity.x, velocity.y, current.x, current.y,
			game.fuel, game.hull, game.selected_gear, game.cruise_active, game.state])
	ticks += 1


func steps(seconds: float) -> void:
	for _i in range(ceili(seconds * Engine.physics_ticks_per_second)):
		sample()
		await physics_frame


func setup(id: String, gear: int) -> void:
	steer(0.0)
	for code: int in held.keys():
		key(code, false)
	var profile := Profile.new("", false)
	if Contracts.job(id).origin == "luma":
		profile.award_order(profile.begin_mission("base_full"), "luma_food")
	game.profile = profile
	game.ui_screen = "map"
	check(game.select_contract(id), id + " selected from its local origin")
	await steps(0.2)
	await tap(KEY_ENTER)
	await tap(KEY_0 + gear)
	check(game.state == "running" and not game.cruise_active and game.velocity.length() < 0.1
		and game.engine.engine_id == "river_twin" and game.selected_gear == gear, id + " launches stopped with River Twin and gear %d" % gear)


func capsule_gap(position: Vector2, angle: float) -> float:
	var axis: Vector2 = Vector2.DOWN.rotated(angle) * game.BOAT_HALF_AXIS
	var closest := Geometry2D.get_closest_point_to_segment(center, position - axis, position + axis)
	return closest.distance_to(center) - radius - game.BOAT_RADIUS


func terrain_gap(position: Vector2, angle: float) -> float:
	var axis: Vector2 = Vector2.DOWN.rotated(angle) * game.BOAT_HALF_AXIS
	var gap := INF
	for axle_fraction in [-1.0, -0.5, 0.0, 0.5, 1.0]:
		var base: Vector2 = position + axis * axle_fraction
		for step in range(32):
			var point: Vector2 = base + Vector2.from_angle(TAU * step / 32) * game.BOAT_RADIUS
			var bank := Layout.river_half_width(point.y) - absf(point.x - Layout.river_center(point.y))
			gap = minf(gap, bank)
	for rock: Dictionary in game.rocks:
		if absf(rock.pos.y - position.y) > 160.0:
			continue
		var nearest := Geometry2D.get_closest_point_to_segment(rock.pos, position - axis, position + axis)
		gap = minf(gap, nearest.distance_to(rock.pos) - rock.radius - game.BOAT_RADIUS)
	return gap


func field_review() -> void:
	var peak := 0.0
	var edge_step := 0.0
	var finite := true
	var outside := true
	var still_core := true
	var max_adjacent := 0.0
	for degrees in range(0, 360, 3):
		var axis := Vector2.from_angle(deg_to_rad(degrees))
		var previous := Vector2.ZERO
		for step in range(129):
			var fraction := step / 120.0
			var point := center + axis * fraction * radius
			var flow: Vector2 = game.current_at(point)
			var local: Vector2 = flow - Layout.current_at(point)
			peak = maxf(peak, flow.length())
			finite = finite and flow.is_finite()
			max_adjacent = maxf(max_adjacent, local.distance_to(previous))
			previous = local
			if step == 119:
				edge_step = maxf(edge_step, local.length())
			if step >= 120:
				outside = outside and local.length() < 0.002
			if step <= 16:
				still_core = still_core and local == Vector2.ZERO
	check(finite and peak < 66.0 and outside and still_core and edge_step < 0.10 and max_adjacent < 2.1,
		"Polar sampling gives finite flow, %.3f wu/s peak, %.3f at last inside edge sample and %.3f largest adjacent change" % [peak, edge_step, max_adjacent])
	var bank_gap := INF
	var rock_gap := INF
	for degrees in range(360):
		var point := center + Vector2.from_angle(deg_to_rad(degrees)) * radius
		bank_gap = minf(bank_gap, Layout.river_half_width(point.y) - absf(point.x - Layout.river_center(point.y)))
	for rock: Dictionary in game.rocks:
		rock_gap = minf(rock_gap, center.distance_to(rock.pos) - rock.radius - radius)
	check(bank_gap > 0.0 and rock_gap > 25.0,
		"Entire influence in open water, %.1f wu minimum bank clearance and %.1f wu rock clearance" % [bank_gap, rock_gap])
	print("SITE center=", center, " radius=", radius, " banks at center y=", Layout.water_intervals(center.y))


func journey(id: String, destination: String, reward: int) -> void:
	label = id
	phase = "launch"
	started = Time.get_ticks_msec()
	ticks = 0
	await setup(id, 2)
	var starting_credits: int = game.profile.credits
	var flow_gap := INF
	var bank_gap := INF
	var crossing_fuel := -1.0
	var crossing_seconds := -1.0
	var crossing_hull := 100.0
	var saw_crossing := false
	var crossing_finished := false
	var photo_index := 0
	var sign_y: float = game.travel_sign
	phase = "transit"
	while game.state == "running" and game.elapsed < 260:
		sample()
		var controls: Array = game.pilot_controls()
		steer(controls[0].x)
		key(KEY_S, controls[1])
		key(KEY_W, not controls[1] and not game.cruise_active)
		key(KEY_E, controls[2])
		var along: float = (game.boat_pos.y - center.y) * sign_y
		if along > -radius - 100.0 and along < radius + 100.0:
			if not saw_crossing:
				saw_crossing = true
				crossing_fuel = game.fuel
				crossing_seconds = game.elapsed
				crossing_hull = game.hull
			phase = "bypass"
			flow_gap = minf(flow_gap, capsule_gap(game.boat_pos, game.boat_angle()))
			bank_gap = minf(bank_gap, terrain_gap(game.boat_pos, game.boat_angle()))
			if photo_index == 0 or (photo_index == 1 and along > -25.0) or (photo_index == 2 and along > radius - 30.0):
				await capture("bypass-%d" % photo_index)
				photo_index += 1
		elif saw_crossing and not crossing_finished and along >= radius + 100.0:
			crossing_finished = true
			check(flow_gap > 10.0 and bank_gap > 10.0 and game.hull == crossing_hull,
				"%s bypassed whole capsule with %.1f wu flow clearance and %.1f wu terrain clearance, %.2fs/%.2f fuel" %
				[id, flow_gap, bank_gap, game.elapsed - crossing_seconds, crossing_fuel - game.fuel])
			phase = "transit"
		await physics_frame
	sample()
	await capture("arrived")
	check(crossing_finished and game.state == "success" and game.hull == 100.0 and game.fuel >= 5.0
		and game.profile.current_landing == destination and game.profile.credits - starting_credits == reward,
		"%s full leg: %.2fs simulated, %.2fs wall, %.2f fuel, %.1f hull, %d earned, checkpoint %s, state %s" %
		[id, game.elapsed, (Time.get_ticks_msec() - started) / 1000.0, game.fuel, game.hull,
		game.profile.credits - starting_credits, game.profile.current_landing, game.state])


func staged(id: String) -> void:
	label = id + "-entry"
	phase = "launch"
	started = Time.get_ticks_msec()
	ticks = 0
	await setup(id, 1)
	var sign_y: float = game.travel_sign
	var origin: String = game.profile.current_landing
	var credits: int = game.profile.credits
	var heavy: bool = game.manifest.full_load()
	check(heavy == (id == "base_full"), label + (" carries the heaviest existing load" if heavy else " carries the contract's empty load"))
	# Stage once in calm water. Physics and physical keyboard input drive everything afterward.
	game.boat_pos = center + Vector2(-radius * 0.26, -sign_y * (radius + 115.0))
	game.velocity = Vector2.ZERO
	game.camera_y = game.boat_pos.y - (520.0 if sign_y < 0 else 200.0)
	phase = "approach"
	await capture("approach")
	await tap(KEY_W)
	var first_velocity := Vector2.ZERO
	while game.boat_pos.distance_to(center) > radius * 0.58 and game.elapsed < 7.0:
		if game.boat_pos.distance_to(center) < radius * 0.65 and first_velocity == Vector2.ZERO:
			first_velocity = game.velocity
		await steps(0.015)
	var field: Vector2 = game.current_at(game.boat_pos)
	check(game.boat_pos.distance_to(center) < radius * 0.59 and field.length() > 45.0 and game.cruise_active,
		"%s runs into the outer flow after W release, world velocity %s, current %s" % [label, first_velocity, field])
	await capture("powered")
	phase = "stop"
	key(KEY_S, true)
	await steps(0.4)
	key(KEY_S, false)
	var drift_start: Vector2 = game.boat_pos
	var drift_fuel: float = game.fuel
	await steps(0.45)
	check(not game.cruise_active and game.engine_throttle == 0.0 and game.boat_pos.distance_to(drift_start) > 8.0 and game.fuel < drift_fuel,
		"%s S stops the engine and leaves finite drift %s over .45s" % [label, game.boat_pos - drift_start])
	await capture("drift")
	await tap(KEY_ESCAPE)
	var paused_position: Vector2 = game.boat_pos
	var paused_fuel: float = game.fuel
	phase = "pause"
	await steps(0.35)
	check(game.state == "paused" and game.boat_pos == paused_position and game.fuel == paused_fuel,
		label + " pause holds both position and fuel inside the field")
	await tap(KEY_ESCAPE)
	await steps(0.25)
	check(game.state == "running" and not game.cruise_active and game.boat_pos.distance_to(paused_position) > 2.0,
		label + " resumes drift while cruise remains off")
	phase = "steer_out"
	key(KEY_A, true)
	await tap(KEY_W)
	var escape_deadline: float = game.elapsed + 4.0
	var peak_speed := 0.0
	var min_bank_gap := INF
	while capsule_gap(game.boat_pos, game.boat_angle()) < 15.0 and game.elapsed < escape_deadline:
		peak_speed = maxf(peak_speed, game.velocity.length())
		min_bank_gap = minf(min_bank_gap, terrain_gap(game.boat_pos, game.boat_angle()))
		await steps(0.015)
	key(KEY_A, false)
	key(KEY_S, true)
	check(capsule_gap(game.boat_pos, game.boat_angle()) >= 15.0 and game.boat_pos.x < center.x and game.hull == 100.0 and peak_speed < 295.0 and min_bank_gap > 20.0
		and game.fuel < drift_fuel and game.profile.current_landing == origin and game.profile.credits == credits
		and game.run_support == 0 and game.travel_sign == sign_y and game.selected_gear == 1,
		"%s A and fresh W escape with %.1f hull, %.1f maximum speed, %.1f terrain clearance, unchanged progression" %
		[label, game.hull, peak_speed, min_bank_gap])
	await capture("escape")
	await steps(0.9)
	key(KEY_S, false)
	await tap(KEY_9)
	phase = "reverse"
	await tap(KEY_W)
	await steps(0.6)
	check(game.selected_gear == 9 and game.velocity.y * sign_y < -50.0 and game.hull == 100.0
		and absf(game.boat_angle() - (PI if sign_y > 0 else 0.0)) < 0.22,
		"%s reverse preserves shared trip orientation, gear %d, angle %.3f, ground velocity %s" % [label, game.selected_gear, game.boat_angle(), game.velocity])
	await capture("reverse")
	await tap(KEY_R)
	check(game.ui_screen == "map" and game.profile.current_landing == origin and game.profile.credits == credits
		and game.boat_pos == game.landing_position(origin) and not game.cruise_active,
		label + " R abandons and recovers at the saved origin")
	await capture("recovered")


func sampling_review() -> void:
	var results := {}
	game.set_physics_process(false)
	for rate in [30, 60, 120]:
		game.profile = Profile.new("", false)
		game.ui_screen = "map"
		game.select_contract("base_full")
		game.start_run()
		game.boat_pos = center + Vector2(-30, 220)
		var min_radial := INF
		var peak := 0.0
		var min_gap := INF
		var max_delta := 0.0
		for step in range(3 * rate + 1):
			var demand := Vector2(-0.65 if step >= 2 * rate else 0.0, -1)
			var before: Vector2 = game.velocity
			game.simulate(1.0 / rate, demand, false, false)
			max_delta = maxf(max_delta, before.distance_to(game.velocity))
			peak = maxf(peak, game.velocity.length())
			min_radial = minf(min_radial, game.boat_pos.distance_to(center))
			min_gap = minf(min_gap, terrain_gap(game.boat_pos, game.boat_angle()))
		check(game.velocity.is_finite() and peak < 280.0 and max_delta <= 208.01 / rate and min_gap > 20.0 and min_radial < radius * 0.8
			and game.boat_pos.x < center.x - radius and game.hull == 100.0,
			"%d Hz simulated heavy entry and steered exit, max step %.2f wu/s, min radial %.1f, terrain gap %.1f, end %s" %
			[rate, max_delta, min_radial, min_gap, game.boat_pos])
		results[rate] = game.boat_pos
	check(results[30].distance_to(results[120]) < 10.0 and results[60].distance_to(results[120]) < 5.0,
		"30/60/120 Hz endpoints converge within 10 wu")
	game.set_physics_process(true)


func review() -> void:
	graphical = DisplayServer.get_name() != "headless"
	game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("test_mode", true)
	root.add_child(game)
	await create_timer(0.25).timeout
	DirAccess.make_dir_recursive_absolute("res://doc/evidence")
	var name := "handling7-graphical" if graphical else "handling7-headless"
	trace = FileAccess.open("res://doc/evidence/" + name + ".csv", FileAccess.WRITE)
	trace.store_line("scenario,phase,wall_seconds,simulation_seconds,x,y,vx,vy,current_x,current_y,fuel,hull,gear,cruise,state")
	center = game.whirlpool.world_center()
	radius = game.whirlpool.radius
	check(Engine.time_scale == 1.0 and Engine.physics_ticks_per_second == 60
		and not game.profile._persistence and not game.settings._persistence,
		"Normal clock, production 60 Hz, isolated profile and settings, renderer " + DisplayServer.get_name())
	field_review()
	sampling_review()
	if "--math-only" not in OS.get_cmdline_user_args():
		if "--full-only" not in OS.get_cmdline_user_args():
			await staged("base_full")
			await staged("luma_base")
		if "--staged-only" not in OS.get_cmdline_user_args():
			await journey("base_full", "koya", 160)
			await journey("luma_base", "base", 0)
	trace.close()
	var report := "# Milestone 7 handling review\n\n"
	if graphical:
		report += "Godot 4.7.2 Compatibility renderer, %d × %d game viewport, production 60 Hz, normal wall clock, isolated profile and settings.\n\n" % [root.size.x, root.size.y]
	else:
		report += "Headless fixture. This run supplies simulation evidence only.\n\n"
	report += "The two staged scenarios place a stopped boat in calm water once. All subsequent encounter movements use physical keyboard events. Base Full carries food and filters, the heaviest authorized cargo. The southbound Luma–Base contract is empty. The complete legs depart from their actual landings and use the production pilot through Input Map actions, with no position or resource edits after departure.\n\n"
	for row in rows:
		report += "- " + row + "\n"
	report += "\n**%s** for the measured handling cases. The CSV records motion at six physics ticks per sample. Human handling and listening were outside this scripted review.\n" % ("PASS" if failures == 0 else "REWORK")
	FileAccess.open("res://doc/evidence/" + name + ".md", FileAccess.WRITE).store_string(report)
	print("HANDLING7 failures=", failures)
	quit(1 if failures else 0)







