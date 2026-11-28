extends "res://tests/handling8.gd"

const Site = preload("res://resources/hippo_layout.tres")
const Hippo = preload("res://scripts/hippo_encounter.gd")

var closest := INF
var ground := INF
var warned_at := -1.0
var moving_at := -1.0
var clear_at := -1.0
var crossings := 0
var previous_phase := Hippo.Phase.IDLE

func sample() -> void:
	var animal_phase: int = game.hippo.phase
	if animal_phase != previous_phase:
		match animal_phase:
			Hippo.Phase.WARNING:
				warned_at = game.elapsed
			Hippo.Phase.CROSSING:
				moving_at = game.elapsed
				crossings += 1
			Hippo.Phase.CLEAR:
				clear_at = game.elapsed
		previous_phase = animal_phase
	if absf(game.boat_pos.y - Site.center_y()) <= Site.warning_distance + 45.0:
		var axis: Vector2 = Vector2.DOWN.rotated(game.boat_angle()) * game.BOAT_HALF_AXIS
		var foot := Geometry2D.get_closest_point_to_segment(game.hippo.position, game.boat_pos - axis, game.boat_pos + axis)
		closest = minf(closest, foot.distance_to(game.hippo.position) - Site.body_radius - game.BOAT_RADIUS)
		if ticks % 3 == 0:
			ground = minf(ground, terrain_gap(game.boat_pos, game.boat_angle()))
	if ticks % 3 == 0:
		trace.store_line("%s,%s,%.3f,%.3f,%.2f,%.2f,%.2f,%.2f,%.2f,%.2f,%d,%.2f,%.2f,%s,%s" % [
			label, phase, (Time.get_ticks_msec() - started) / 1000.0, game.elapsed,
			game.boat_pos.x, game.boat_pos.y, game.velocity.x, game.velocity.y,
			game.fuel, game.hull, animal_phase, game.hippo.position.x, game.hippo.position.y, game.cruise_active, game.state])
	ticks += 1

func capture(suffix: String) -> void:
	if graphical and not "--no-capture" in OS.get_cmdline_user_args():
		await game.save_capture("handling9-" + label + "-" + suffix + ".png")

func boot(id: String, name: String, upgraded: bool = false) -> void:
	label = name
	phase = "launch"
	started = Time.get_ticks_msec()
	ticks = 0
	closest = INF
	ground = INF
	warned_at = -1.0
	moving_at = -1.0
	clear_at = -1.0
	crossings = 0
	previous_phase = Hippo.Phase.IDLE
	steer(0.0)
	for code: int in held.keys():
		key(code, false)
	var profile := Profile.new("", false)
	if id == "luma_base":
		profile.award_order(profile.begin_mission("base_full"), "luma_food")
	if upgraded:
		profile.credits = 100
		profile.try_purchase("river_triple")
		profile.equip_engine("river_triple")
	game.profile = profile
	game.open_map()
	check(game.select_contract(id), name + " selected")
	await steps(0.15)
	await tap(KEY_ENTER)
	await tap(KEY_3 if upgraded else KEY_2)
	check(game.state == "running" and game.selected_gear == (3 if upgraded else 2), name + " launched")

func stage(x: float, distance: float) -> void:
	game.boat_pos = Vector2(x, Site.center_y() - game.travel_sign * distance)
	game.velocity = Vector2.ZERO
	game.camera_y = game.boat_pos.y - (520.0 if game.travel_sign < 0.0 else 200.0)

func approach(until: float, steer_x: float = INF) -> void:
	for _step in range(360):
		if (game.boat_pos.y - Site.center_y()) * game.travel_sign >= until:
			break
		if steer_x < INF:
			steer(clampf((steer_x - game.boat_pos.x) * 0.025 - game.velocity.x * 0.004, -1.0, 1.0))
		await steps(0.01)

func pass_reach(id: String, wait: bool) -> void:
	var name := ("upstream" if id.begins_with("base") else "downstream") + ("-wait" if wait else "-bypass")
	await boot(id, name)
	var heading: float = game.travel_sign
	var pocket: Vector2 = Site.pocket_center(heading)
	var entry_x := 660.0 if heading < 0.0 else 545.0
	stage(pocket.x if wait else entry_x, Site.warning_distance + 135.0)
	phase = "approach"
	await tap(KEY_W)
	await approach(-Site.warning_distance + 12.0, INF if wait else Site.bypass_center_x)
	await capture("warning")
	var cue_speed: float = absf(game.velocity.y)
	var pocket_arrival := -1.0
	if wait:
		var rate := 331.5 if game.manifest.full_load() else 390.0
		var stopping_distance := cue_speed * cue_speed / (2.0 * rate)
		await approach(-Site.pocket_offset - stopping_distance + 1.0)
		phase = "braking"
		await tap(KEY_S)
		for _step in range(150):
			if game.velocity.length() < 0.05:
				break
			await steps(0.01)
		pocket_arrival = game.elapsed
		check(absf(game.boat_pos.y - pocket.y) <= Site.pocket_half_length
			and absf(game.boat_pos.x - pocket.x) <= Site.pocket_half_width
			and game.velocity.length() < 0.05 and game.current_at(game.boat_pos) == Vector2.ZERO,
			"%s stops in its calm pocket, offset %.2f wu" % [label, game.boat_pos.y - pocket.y])
		phase = "waiting"
		await capture("pocket")
		var stop_position: Vector2 = game.boat_pos
		for _step in range(390):
			if game.hippo.phase == Hippo.Phase.CLEAR:
				break
			await steps(0.01)
		sample()
		check(clear_at >= pocket_arrival and clear_at - pocket_arrival < 6.0 and game.boat_pos == stop_position,
			"%s waits %.3f s at rest" % [label, clear_at - pocket_arrival])
		phase = "clear"
		await capture("clear")
		phase = "pass"
		await tap(KEY_W)
	else:
		phase = "pass"
		await approach(-75.0, Site.bypass_center_x)
		await capture("moving")
		check(game.hippo.phase == Hippo.Phase.CROSSING
			and absf(game.boat_pos.x - Site.bypass_center_x) <= Site.bypass_half_width,
			label + " passes left while the animal moves")
	await approach(440.0, INF if wait else Site.bypass_center_x)
	steer(0.0)
	check((game.boat_pos.y - Site.center_y()) * heading >= 440.0 and game.hull == 100.0 and game.cruise_active
		and closest > Site.boat_buffer and ground > 0.0 and crossings == 1,
		"%s leaves cruising, hull %.0f, min animal %.2f wu / terrain %.2f wu, warning %.3f s at %.1f wu/s"
		% [label, game.hull, closest, ground, moving_at - warned_at, cue_speed])
	await capture("exit")
	await tap(KEY_R)
	check(game.ui_screen == "map" and game.hippo.phase == Hippo.Phase.IDLE, label + " R clears the encounter")

func obstruction() -> void:
	await boot("base_full", "upstream-block-and-retreat")
	stage(Site.pocket_center_x, 0.0)
	phase = "blocking"
	await steps(4.4)
	var stop: Vector2 = game.hippo.position
	await steps(0.5)
	check(game.hippo.phase == Hippo.Phase.CROSSING and game.hippo.position == stop
		and game.hull == 100.0 and closest >= Site.boat_buffer,
		"Stopped heavy boat buffers and holds moving animal at %.2f wu without hull loss" % closest)
	await capture("held")
	phase = "pause"
	await tap(KEY_ESCAPE)
	var paused: float = game.hippo.elapsed
	game.open_settings()
	await steps(0.35)
	check(game.ui_screen == "settings" and game.hippo.elapsed == paused and game.hippo.position == stop,
		"Paused Settings freezes animal and encounter timer")
	await tap(KEY_ESCAPE)
	check(game.ui_screen.is_empty() and game.state == "paused" and game.hippo.elapsed == paused,
		"Back keeps the encounter paused")
	await tap(KEY_ESCAPE)
	check(game.state == "running" and not game.cruise_active, "Resume leaves cruise off")
	phase = "retreat"
	await tap(KEY_9)
	await tap(KEY_W)
	for _step in range(420):
		if absf(game.boat_pos.y - Site.center_y()) > Site.warning_distance + 18.0:
			break
		await steps(0.01)
	check(game.hippo.phase == Hippo.Phase.CLEAR and game.hull == 100.0,
		"Gear 9 reverses out and releases the crossing")
	phase = "reentry"
	await tap(KEY_S)
	await steps(0.3)
	await tap(KEY_2)
	await tap(KEY_W)
	await approach(105.0)
	check(game.hippo.phase == Hippo.Phase.CLEAR and crossings == 1 and game.hull == 100.0
		and (game.boat_pos.y - Site.center_y()) * game.travel_sign > 100.0,
		"Repeated entry through the direct line keeps one completed crossing")
	await capture("reentry")
	await tap(KEY_R)
	check(game.ui_screen == "map" and game.hippo.phase == Hippo.Phase.IDLE and game.profile.current_landing == "base",
		"R retains the departure checkpoint")

func fast_approach(id: String) -> void:
	await boot(id, ("upstream" if id.begins_with("base") else "downstream") + "-fast-pocket", true)
	var heading: float = game.travel_sign
	var pocket: Vector2 = Site.pocket_center(heading)
	stage(pocket.x, Site.warning_distance + 162.0)
	phase = "fast-approach"
	await tap(KEY_W)
	await approach(-Site.warning_distance + 2.0)
	var cue_speed: float = absf(game.velocity.y)
	var stopping_distance := cue_speed * cue_speed / (2.0 * (331.5 if game.manifest.full_load() else 390.0))
	await approach(-Site.pocket_offset - stopping_distance + 1.0)
	phase = "fast-brake"
	await tap(KEY_S)
	await steps(0.75)
	check(cue_speed >= 188.0 and absf(game.boat_pos.y - pocket.y) <= Site.pocket_half_length
		and game.velocity.length() == 0.0 and game.hull == 100.0,
		"%s sees warning at %.2f wu/s and stops %.2f wu from pocket center" % [label, cue_speed, game.boat_pos.y - pocket.y])
	await capture("braked")
	await tap(KEY_R)
	check(game.ui_screen == "map" and game.hippo.phase == Hippo.Phase.IDLE,
		label + " R recovers while animal is crossing")

func reset_approach(warned: bool) -> void:
	await boot("base_full", "r-warning" if warned else "r-idle")
	stage(Site.pocket_center_x, Site.warning_distance + (-5.0 if warned else 30.0))
	phase = "before-reset"
	await steps(0.2)
	check(game.hippo.phase == (Hippo.Phase.WARNING if warned else Hippo.Phase.IDLE),
		label + " begins in expected phase")
	await tap(KEY_R)
	check(game.ui_screen == "map" and game.hippo.phase == Hippo.Phase.IDLE and game.hippo.elapsed == 0.0
		and game.profile.current_landing == "base" and game.profile.credits == 0 and game.boat_pos == game.base_pos,
		label + " R restores departure without changing support")

func fixed_prepare(id: String, upgraded: bool, save_path := "") -> void:
	var profile := Profile.new(save_path, not save_path.is_empty())
	if id == "luma_base":
		profile.award_order(profile.begin_mission("base_full"), "luma_food")
	if upgraded:
		profile.credits = 100
		profile.try_purchase("river_triple")
		profile.equip_engine("river_triple")
	game.profile = profile
	game.open_map()
	game.select_contract(id)
	game.start_run()
	game.select_gear(3 if upgraded else 2)

func fixed_advance(delta: float, seconds: float, braking: bool) -> void:
	for _step in ceili(seconds / delta):
		game.simulate(delta, Vector2.UP, braking, false)

func fixed_contact(hz: int) -> void:
	var delta := 1.0 / hz
	for id in ["base_full", "luma_base"]:
		fixed_prepare(id, true)
		stage(Site.pocket_center_x, Site.warning_distance + 160.0)
		var moved := false
		var passed_while_crossing := false
		var min_hull_gap := INF
		var full_speed := false
		for _step in 8 * hz:
			game.simulate(delta, Vector2.UP, false, false)
			var animal_phase: int = game.hippo.phase
			moved = moved or animal_phase == Hippo.Phase.CROSSING
			if animal_phase == Hippo.Phase.CROSSING and (game.boat_pos.y - Site.center_y()) * game.travel_sign > 60.0:
				passed_while_crossing = true
			if absf(game.boat_pos.y - Site.warning_y(game.travel_sign)) < 8.0:
				full_speed = full_speed or absf(game.velocity.y) > 188.0
			var axis: Vector2 = Vector2.DOWN.rotated(game.boat_angle()) * game.BOAT_HALF_AXIS
			var foot := Geometry2D.get_closest_point_to_segment(game.hippo.position, game.boat_pos - axis, game.boat_pos + axis)
			min_hull_gap = minf(min_hull_gap, foot.distance_to(game.hippo.position) - Site.body_radius - game.BOAT_RADIUS)
			if (game.boat_pos.y - Site.center_y()) * game.travel_sign > 465.0:
				break
		check(moved and full_speed and game.hull == 100.0 and min_hull_gap >= 0,
			"%s at %d Hz, maximum-speed direct approach while moving=%s, min animal gap %.2f wu, hull %.0f" %
			[id, hz, passed_while_crossing, min_hull_gap, game.hull])
		fixed_prepare(id, true)
		stage(Site.start_position.x, 100.0)
		game.velocity = Vector2(0.0, game.travel_sign * 190.0)
		game.cruise_active = true
		var blocked := false
		for _step in hz:
			game.simulate(delta, Vector2.UP, false, false)
			if not game.cruise_active and game.velocity == Vector2.ZERO:
				blocked = true
				break
		var stop: Vector2 = game.boat_pos
		fixed_advance(delta, 0.35, true)
		check(blocked and game.boat_pos == stop and game.hull == 100.0
			and stop.distance_to(Site.start_position) >= Site.body_radius + game.BOAT_HALF_AXIS + game.BOAT_RADIUS,
			"%s at %d Hz, poorly aligned 190 wu/s contact cancels cruise at %.2f wu with full hull"
			% [id, hz, stop.distance_to(Site.start_position)])
		game.select_gear(9)
		fixed_advance(delta, 1.1, false)
		check((game.boat_pos.y - stop.y) * game.travel_sign < -55.0 and game.hull == 100.0,
			"%s at %d Hz reverses out after contact" % [id, hz])
		fixed_prepare(id, true)
		stage(Site.pocket_center_x, 0.0)
		fixed_advance(delta, 4.4, true)
		var held_position: Vector2 = game.hippo.position
		fixed_advance(delta, 0.8, true)
		var waits: bool = game.hippo.phase == Hippo.Phase.CROSSING and game.hippo.position == held_position
		game.select_gear(9)
		fixed_advance(delta, 4.2, false)
		check(waits and game.hippo.phase == Hippo.Phase.CLEAR and game.hull == 100.0,
			"%s at %d Hz holds for a stopped hull and releases after reverse" % [id, hz])

func probe_marker_center() -> void:
	for id in ["base_full", "luma_base"]:
		fixed_prepare(id, true)
		stage(Site.pocket_center_x, Site.warning_distance + 162.0)
		var delta := 1.0 / 60.0
		var pocket: Vector2 = Site.pocket_center(game.travel_sign)
		while (game.boat_pos.y - pocket.y) * game.travel_sign < 0.0:
			game.simulate(delta, Vector2.UP, false, false)
		fixed_advance(delta, 6.0, true)
		print("CENTER BRAKE %s at top gear: pocket overrun %.2f wu, clear=%s, hull %.0f" %
			[id, (game.boat_pos.y - pocket.y) * game.travel_sign, game.hippo.phase == Hippo.Phase.CLEAR, game.hull])

func save_visual_recording() -> void:
	var directory := "res://tmp/handling9-clip"
	DirAccess.make_dir_recursive_absolute(directory)
	var timeline := FileAccess.open(directory.path_join("frames.txt"), FileAccess.WRITE)
	for index in range(clip_frames.size()):
		var path := "frame-%04d.jpg" % index
		clip_frames[index].save_jpg(directory.path_join(path), 0.89)
		timeline.store_line("file '%s'" % path)
		if index + 1 < clip_times.size():
			timeline.store_line("duration %.3f" % ((clip_times[index + 1] - clip_times[index]) / 1000.0))
	timeline.close()
	clip_frames.clear()

func fixed_legs() -> void:
	var reports: Array[Dictionary] = []
	var directory := "res://tmp/handling9/%d" % OS.get_process_id()
	DirAccess.make_dir_recursive_absolute(directory)
	for id in ["base_full", "luma_base"]:
		for wait in [true, false]:
			var choice := "wait" if wait else "bypass"
			var path := directory.path_join(id + "-" + choice + ".json")
			fixed_prepare(id, false, path)
			game.pilot_hippo_wait = wait
			var pocket: Vector2 = Site.pocket_center(game.travel_sign)
			var pocket_stop := false
			var actual_bypass := false
			var prior: Vector2 = game.boat_pos
			var step := 1.0 / 60.0
			for _frame in 14400:
				if game.state != "running":
					break
				var controls: Array = game.pilot_controls()
				prior = game.boat_pos
				game.simulate(step, controls[0], controls[1], controls[2])
				pocket_stop = pocket_stop or (game.boat_pos.distance_to(pocket) < 20.0 and game.velocity.length() < 0.5 and game.hippo.phase == Hippo.Phase.CROSSING)
				if (prior.y - Site.center_y()) * (game.boat_pos.y - Site.center_y()) <= 0.0:
					actual_bypass = actual_bypass or absf(game.boat_pos.x - Site.bypass_center_x) <= Site.bypass_half_width
			var reloaded := Profile.new(path)
			reloaded.load_profile()
			var report := {"leg": id, "choice": choice, "seconds": snappedf(game.elapsed, 0.01), "fuel": snappedf(game.fuel, 0.01),
				"hull": snappedf(game.hull, 0.01), "support": game.run_support, "landing": reloaded.current_landing,
				"state": game.state, "waited": pocket_stop, "used_bypass": actual_bypass}
			reports.append(report)
			print(JSON.stringify(report))
			check(game.state == "success" and game.hull == 100.0 and game.fuel >= 5.0 and pocket_stop == wait and actual_bypass != wait
				and game.run_support == Contracts.reward(id) and reloaded.current_landing == Contracts.job(id).destination,
				"%s %s complete fixed-step journey and fresh reload" % [id, choice])
	var file := FileAccess.open("res://doc/evidence/handling9-journeys.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(reports, "\t"))
	file.close()

func review() -> void:
	graphical = DisplayServer.get_name() != "headless"
	game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("test_mode", true)
	root.add_child(game)
	var arguments := OS.get_cmdline_user_args()
	if "--fixed" in arguments or "--edges-only" in arguments:
		game.set_physics_process(false)
		for hz in [30, 60, 120]:
			fixed_contact(hz)
		probe_marker_center()
		if "--fixed" in arguments:
			fixed_legs()
		game.free()
		print("HANDLING9-FIXED failures=", failures)
		quit(1 if failures else 0)
		return
	await create_timer(0.25).timeout
	var trace_path := "res://doc/evidence/handling9-graphical.csv" if graphical else "res://tmp/handling9-dry-run.csv"
	trace = FileAccess.open(trace_path, FileAccess.WRITE)
	trace.store_line("scenario,step,wall_seconds,simulation_seconds,x,y,vx,vy,fuel,hull,animal_phase,animal_x,animal_y,cruise,state")
	check(Engine.time_scale == 1.0 and Engine.physics_ticks_per_second == 60
		and not game.profile._persistence and not game.settings._persistence,
		"Production 60 Hz and isolated writes, display " + DisplayServer.get_name())
	var start_wall := Time.get_ticks_msec()
	var recording := graphical and "--record" in arguments
	if recording:
		clip_start = start_wall
		RenderingServer.frame_post_draw.connect(record_visual_frame)
	for id in ["base_full", "luma_base"]:
		await pass_reach(id, true)
		await pass_reach(id, false)
	await obstruction()
	for id in ["base_full", "luma_base"]:
		await fast_approach(id)
	await reset_approach(false)
	await reset_approach(true)
	if recording:
		RenderingServer.frame_post_draw.disconnect(record_visual_frame)
		save_visual_recording()
	print("HANDLING9 failures=", failures, " wall_seconds=", (Time.get_ticks_msec() - start_wall) / 1000.0)
	trace.close()
	game.free()
	quit(1 if failures else 0)
