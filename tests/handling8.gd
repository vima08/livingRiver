extends "res://tests/handling7.gd"

const Falls = Layout.DEFAULT_WATERFALL

var transition_count := 0
var transition_peak := 0.0
var transition_max_step := 0.0
var last_point := Vector2.ZERO
var in_transition := false
var clip_start := 0
var clip_times: Array[int] = []
var clip_frames: Array[Image] = []


func record_motion() -> void:
	var crossing: bool = game.crossing_active()
	if crossing and not in_transition:
		transition_count += 1
	if crossing:
		transition_peak = maxf(transition_peak, game.crossing_height())
		transition_max_step = maxf(transition_max_step, game.boat_pos.distance_to(last_point))
	last_point = game.boat_pos
	in_transition = crossing


func sample() -> void:
	var crossing: bool = game.crossing_active()
	if ticks % 3 == 0:
		trace.store_line("%s,%s,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%s,%s,%.3f,%s,%s" % [
			label, phase, (Time.get_ticks_msec() - started) / 1000.0, game.elapsed,
			game.boat_pos.x, game.boat_pos.y, game.velocity.x, game.velocity.y,
			game.fuel, game.hull, game.boat_angle(), game.cruise_active, crossing,
			game.crossing_height(), game._waterfall_reject_time > 0.0, game.state])
	ticks += 1


func capture(suffix: String) -> void:
	if graphical:
		await process_frame
		await game.save_capture("handling8-" + label + "-" + suffix + ".png")


func record_visual_frame() -> void:
	var now := Time.get_ticks_msec() - clip_start
	if not clip_times.is_empty() and now - clip_times.back() < 90:
		return
	var frame := root.get_texture().get_image()
	frame.resize(640, 360, Image.INTERPOLATE_BILINEAR)
	clip_times.append(now)
	clip_frames.append(frame)


func save_visual_recording() -> void:
	var directory := "res://tmp/handling8-clip"
	DirAccess.make_dir_recursive_absolute(directory)
	var timeline := FileAccess.open(directory.path_join("frames.txt"), FileAccess.WRITE)
	for index in range(clip_frames.size()):
		var path := "frame-%04d.jpg" % index
		clip_frames[index].save_jpg(directory.path_join(path), 0.90)
		timeline.store_line("file '%s'" % path)
		if index + 1 < clip_times.size():
			timeline.store_line("duration %.3f" % ((clip_times[index + 1] - clip_times[index]) / 1000.0))
	timeline.close()
	clip_frames.clear()


func prepare(id: String, name: String) -> void:
	label = name
	phase = "launch"
	started = Time.get_ticks_msec()
	ticks = 0
	transition_count = 0
	transition_peak = 0.0
	transition_max_step = 0.0
	in_transition = false
	steer(0.0)
	for code: int in held.keys():
		key(code, false)
	var profile := Profile.new("", false)
	match Contracts.job(id).origin:
		"luma":
			profile.award_order(profile.begin_mission("base_full"), "luma_food")
		"koya":
			profile.award_order(profile.begin_mission("base_light"), "koya_filters")
	game.profile = profile
	game.ui_screen = "map"
	check(game.select_contract(id), name + " selected from its origin")
	await steps(0.2)
	await tap(KEY_ENTER)
	await tap(KEY_2)
	check(game.state == "running" and not game.cruise_active and game.selected_gear == 2
		and game.engine.engine_id == "river_twin", name + " launches in River Twin gear 2")


func place(distance: float, offset_x: float = 0.0) -> void:
	game.boat_pos = Vector2(Falls.center.x + offset_x, Falls.entry_y(game.travel_sign) - game.travel_sign * distance)
	game.velocity = Vector2.ZERO
	game.camera_y = game.boat_pos.y - (520.0 if game.travel_sign < 0.0 else 200.0)
	last_point = game.boat_pos


func wait_crossing() -> void:
	for _tick in 360:
		if game.crossing_active():
			return
		await steps(0.015)


func drive_stage(id: String, test_pause: bool) -> void:
	await prepare(id, id + "-staged")
	var sign_y: float = game.travel_sign
	var origin: String = game.profile.current_landing
	var credits: int = game.profile.credits
	var heavy: bool = game.manifest.full_load()
	place(250.0, 32.0 if heavy else -28.0)
	phase = "initial_approach"
	await capture("approach")
	await tap(KEY_W)
	await wait_crossing()
	check(game.crossing_active() and heavy == (id == "base_full"), label + " enters off the painted center, heavy=%s" % heavy)
	if game.crossing_active():
		phase = "crossing"
		await steps(0.36)
		if test_pause:
			await tap(KEY_ESCAPE)
			var before: Vector2 = game.boat_pos
			var lift: float = game.crossing_height()
			var paused_elapsed: float = game.elapsed
			var paused_fuel: float = game.fuel
			phase = "pause"
			await capture("paused")
			await steps(0.35)
			check(game.state == "paused" and game.boat_pos == before and game.crossing_height() == lift
				and game.fuel == paused_fuel and game.elapsed == paused_elapsed and not game.cruise_active,
				label + " pause freezes ground position, lift, encounter clock and fuel")
			await tap(KEY_ESCAPE)
			check(game.state == "running" and game.crossing_active() and not game.cruise_active and game.engine_throttle == 0.0,
				label + " resumes the crossing with cruise and throttle off")
		else:
			await tap(KEY_S)
			check(game.crossing_active() and not game.cruise_active and game.engine_throttle == 0.0,
				label + " S stops cruise and throttle during the transition")
		phase = "settle"
		await capture("lift")
		while game.crossing_active():
			await steps(0.015)
		var at_exit: Vector2 = game.boat_pos
		var velocity_at_exit: Vector2 = game.velocity
		check(is_equal_approx(at_exit.y, Falls.landing_y(sign_y)) and game.crossing_height() == 0.0
			and sign_y * velocity_at_exit.y > 50.0 and sign_y * velocity_at_exit.y < 80.0
			and transition_peak > 23.0 and transition_max_step < 3.2 and terrain_gap(at_exit, game.boat_angle()) > 0.0
			and game.hull == 100.0 and game.profile.current_landing == origin and game.profile.credits == credits,
			"%s continuous exit %.1f wu lift, %.2f wu max physics step, speed %.1f, hull %.1f, checkpoint %s"
			% [label, transition_peak, transition_max_step, velocity_at_exit.y, game.hull, origin])
		phase = "post_landing"
		key(KEY_A, true)
		await tap(KEY_W)
		await steps(0.28)
		key(KEY_A, false)
		check(game.cruise_active and game.boat_pos.x < at_exit.x - 10.0 and transition_count == 1
			and game.hull == 100.0, label + " steers screen-left and cruises on fresh W after landing")
		await capture("landed")
	await tap(KEY_R)
	check(game.ui_screen == "map" and not game.crossing_active() and game.profile.current_landing == origin,
		label + " R recovers from post-landing")


func rejected_retry() -> void:
	await prepare("base_full", "slow-retry")
	place(8.0)
	phase = "slow"
	await tap(KEY_W)
	await steps(0.4)
	check(game._waterfall_reject_time > 0.0 and not game.cruise_active and not game.crossing_active()
		and (game.boat_pos.y - Falls.entry_y(-1.0)) > 0.0 and game.hull == 100.0,
		label + " low-speed approach stops safely in its original pool")
	await capture("rejected")
	phase = "backing"
	await tap(KEY_9)
	await tap(KEY_W)
	await steps(1.33)
	check(game.selected_gear == 9 and game.velocity.y > 85.0 and game.boat_pos.y > Falls.entry_y(-1.0) + 95.0
		and transition_count == 0 and game.hull == 100.0, label + " gear 9 backs away in the same pool")
	await capture("backing")
	await tap(KEY_S)
	await steps(0.4)
	await tap(KEY_2)
	phase = "retry"
	await tap(KEY_W)
	await wait_crossing()
	check(game.crossing_active() and transition_count <= 1 and game.hull == 100.0, label + " succeeds on retry with ordinary input")
	await capture("retry")
	await tap(KEY_R)
	check(game.ui_screen == "map" and not game.crossing_active() and game.profile.current_landing == "base"
		and game.profile.credits == 0 and game.boat_pos == game.base_pos,
		label + " R clears an active crossing and recovers with no reward")


func terrain_gap(position: Vector2, angle: float) -> float:
	var axis: Vector2 = Vector2.DOWN.rotated(angle) * game.BOAT_HALF_AXIS
	var gap := INF
	for distance in [-1.0, -0.5, 0.0, 0.5, 1.0]:
		var base: Vector2 = position + axis * distance
		for segment in range(48):
			var point: Vector2 = base + Vector2.from_angle(TAU * segment / 48) * game.BOAT_RADIUS
			var best := -INF
			for interval in Layout.water_intervals(point.y):
				best = maxf(best, minf(point.x - interval.x, interval.y - point.x))
			gap = minf(gap, best)
	for rock: Dictionary in game.rocks:
		if absf(rock.pos.y - position.y) <= 160.0:
			var closest := Geometry2D.get_closest_point_to_segment(rock.pos, position - axis, position + axis)
			gap = minf(gap, closest.distance_to(rock.pos) - rock.radius - game.BOAT_RADIUS)
	return gap


func full_leg(id: String, bypass: bool) -> Dictionary:
	var name := id + ("-bypass" if bypass else "-shortcut")
	await prepare(id, name)
	var origin_credits: int = game.profile.credits
	var origin: String = game.profile.current_landing
	var destination: String = Contracts.job(id).destination
	var reward := 100 if id == "luma_koya" else 60
	game.pilot_waterfall_bypass = bypass
	var entry_time := -1.0
	var entry_fuel := 0.0
	var transit_time := -1.0
	var transit_fuel := -1.0
	var clearance := INF
	var mask := 0
	phase = "transit"
	while game.state == "running" and game.elapsed < 190.0:
		sample()
		var controls: Array = game.pilot_controls()
		steer(controls[0].x)
		key(KEY_S, controls[1])
		key(KEY_W, not controls[1] and not game.cruise_active)
		key(KEY_E, controls[2])
		var along: float = (game.boat_pos.y - Falls.center.y) * game.travel_sign
		if along >= -Falls.route_half_length() and transit_time < 0.0:
			if entry_time < 0.0:
				entry_time = game.elapsed
				entry_fuel = game.fuel
				phase = "encounter"
			clearance = minf(clearance, terrain_gap(game.boat_pos, game.boat_angle()))
			if along >= Falls.route_half_length():
				transit_time = game.elapsed - entry_time
				transit_fuel = entry_fuel - game.fuel
				phase = "transit"
				check(game.profile.current_landing == origin and game.profile.credits == origin_credits,
					name + " encounter preserves checkpoint and credits")
			elif along >= -285.0 and not (mask & 1):
				mask |= 1
				await capture("approach")
			elif along >= 0.0 and not (mask & 2):
				mask |= 2
				await capture("center")
			elif along >= 170.0 and not (mask & 4):
				mask |= 4
				await capture("exit")
		await physics_frame
	sample()
	await capture("arrived")
	var wall := (Time.get_ticks_msec() - started) / 1000.0
	check(game.state == "success" and game.hull == 100.0 and game.fuel >= 5.0 and transit_time > 0.0
		and clearance > 0.0 and transition_count == (0 if bypass else 1)
		and game.profile.current_landing == destination and game.profile.credits - origin_credits == reward
		and absf(wall - game.elapsed) < 5.0,
		"%s complete %.2fs simulation / %.2fs wall, reach %.2fs and %.2f fuel, min clearance %.1f wu, transitions %d, peak %.1f wu, max step %.2f wu, hull %.1f, fuel %.2f, %s +%d"
		% [name, game.elapsed, wall, transit_time, transit_fuel, clearance, transition_count, transition_peak,
			transition_max_step, game.hull, game.fuel, game.profile.current_landing, game.profile.credits - origin_credits])
	return {"seconds": transit_time, "fuel": transit_fuel}


func review() -> void:
	graphical = DisplayServer.get_name() != "headless"
	game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("test_mode", true)
	root.add_child(game)
	await create_timer(0.25).timeout
	DirAccess.make_dir_recursive_absolute("res://doc/evidence")
	var arguments := OS.get_cmdline_user_args()
	var mode := "full" if "--full-only" in arguments else "staged"
	trace = FileAccess.open("res://doc/evidence/handling8-" + mode + ".csv", FileAccess.WRITE)
	trace.store_line("scenario,phase,wall_seconds,simulation_seconds,x,y,vx,vy,fuel,hull,hull_angle,cruise,transition,lift,rejected,state")
	physics_frame.connect(record_motion)
	check(graphical and Engine.time_scale == 1.0 and Engine.physics_ticks_per_second == 60
		and not game.profile._persistence and not game.settings._persistence,
		"Normal clock, production 60 Hz, isolated profile and settings, renderer " + DisplayServer.get_name())
	if mode == "full":
		for id in ["luma_koya", "koya_luma"]:
			var shortcut := await full_leg(id, false)
			var bypass := await full_leg(id, true)
			check(bypass.seconds > shortcut.seconds,
				"%s bypass minus shortcut over matched reach %.2fs and %.2f fuel" % [
					id, bypass.seconds - shortcut.seconds, bypass.fuel - shortcut.fuel])
	else:
		var recording := graphical and "--record" in arguments
		if recording:
			clip_start = Time.get_ticks_msec()
			RenderingServer.frame_post_draw.connect(record_visual_frame)
		await drive_stage("base_full", true)
		await drive_stage("koya_luma", false)
		await rejected_retry()
		if recording:
			RenderingServer.frame_post_draw.disconnect(record_visual_frame)
			save_visual_recording()
	steer(0.0)
	for code: int in held.keys():
		key(code, false)
	trace.close()
	physics_frame.disconnect(record_motion)
	await process_frame
	game.free()
	print("HANDLING8 failures=", failures)
	quit(1 if failures else 0)
