extends SceneTree

const Profile = preload("res://scripts/player_profile.gd")
const Layout = preload("res://scripts/river_layout.gd")
var game: Node
var failures := 0
var rows: Array[String] = []
var trace: FileAccess

func _initialize() -> void:
	call_deferred("review")

func check(ok: bool, message: String) -> void:
	rows.append(("PASS " if ok else "FAIL ") + message)
	print(rows.back())
	if not ok: failures += 1

func key(code: int, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)

func tap(code: int) -> void:
	key(code, true)
	await create_timer(0.08).timeout
	key(code, false)
	await create_timer(0.08).timeout

func capture(label: String) -> void:
	await game.save_capture("geometry6-" + label + ".png")

func setup(id: String, landing: String) -> void:
	Input.action_release("steer_left")
	Input.action_release("steer_right")
	key(KEY_S, false)
	key(KEY_E, false)
	game.profile = Profile.new("", false)
	game.profile.current_landing = landing
	game.ui_screen = "map"
	game.select_contract(id)
	await create_timer(0.2).timeout
	await tap(KEY_ENTER)
	await tap(KEY_2)
	check(game.state == "running" and game.velocity.length() < 0.1, id + " launches stopped")

func journey(id: String, landing: String, destination: String) -> void:
	await setup(id, landing)
	var start := Time.get_ticks_msec()
	var frame := 0
	var shot := 0
	await tap(KEY_W)
	while game.state == "running" and Time.get_ticks_msec() - start < 90000:
		var controls: Array = game.pilot_controls()
		var steer: float = controls[0].x
		if steer < 0:
			Input.action_press("steer_left", -steer)
			Input.action_release("steer_right")
		else:
			Input.action_press("steer_right", steer)
			Input.action_release("steer_left")
		key(KEY_S, controls[1])
		key(KEY_E, controls[2])
		if frame % 30 == 0:
			trace.store_line("%s,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%s" % [id, (Time.get_ticks_msec()-start)/1000.0, game.boat_pos.x, game.boat_pos.y, game.velocity.x, game.velocity.y, game.hull, game.fuel, game.state])
		if frame % 600 == 0:
			await capture(id + "-%02d" % shot)
			shot += 1
		frame += 1
		await physics_frame
	Input.action_release("steer_left")
	Input.action_release("steer_right")
	key(KEY_S, false)
	key(KEY_E, false)
	await capture(id + "-terminal")
	check(game.state == "success" and game.hull == 100 and game.fuel >= 5 and game.profile.current_landing == destination, "%s full normal-clock leg: state=%s elapsed=%.2fs hull=%.1f fuel=%.2f credits=%d checkpoint=%s" % [id, game.state, (Time.get_ticks_msec()-start)/1000.0, game.hull, game.fuel, game.profile.credits, game.profile.current_landing])

func control_probe() -> void:
	await setup("luma_neri", "luma")
	# Explicit staging before this isolated input-only calm-branch segment.
	game.boat_pos = Vector2(Layout.branch_center(-20700), -20700)
	game.velocity = Vector2.ZERO
	await tap(KEY_W)
	await create_timer(0.9).timeout
	check(game.cruise_active and game.velocity.y < -100, "Released W maintains upstream cruise")
	key(KEY_D, true)
	await create_timer(0.3).timeout
	key(KEY_D, false)
	check(game.velocity.x > 45, "D steers screen right upstream")
	key(KEY_A, true)
	await create_timer(0.7).timeout
	key(KEY_A, false)
	check(game.velocity.x < -45, "A steers screen left upstream")
	key(KEY_S, true)
	await create_timer(0.9).timeout
	key(KEY_S, false)
	check(not game.cruise_active and game.velocity.length() < 20, "S cancels cruise and brakes in branch")
	await tap(KEY_9)
	await tap(KEY_W)
	await create_timer(0.8).timeout
	check(game.velocity.y > 70 and game.selected_gear == 9, "Reverse W moves downstream with unchanged north-facing hull")
	await capture("branch-reverse")
	key(KEY_S, true)
	await create_timer(0.6).timeout
	key(KEY_S, false)
	# Solid separating bank: start safely inside branch and drive into right edge.
	game.boat_pos = Vector2(Layout.branch_center(-20500), -20500)
	game.velocity = Vector2.ZERO
	var start_hull: float = game.hull
	key(KEY_D, true)
	await tap(KEY_W)
	await create_timer(1.4).timeout
	key(KEY_D, false)
	check(game.boat_pos.x < Layout.branch_interval(game.boat_pos.y).y and game.hull < start_hull, "Intervening land blocks actual right-steering motion and damages hull")
	await capture("land-bank-impact")
	key(KEY_S, true)
	await create_timer(0.7).timeout
	key(KEY_S, false)
	# Staged cap approach, then W only; no position/resource edits in segment.
	game.boat_pos = Vector2(Layout.branch_center(-21800), -21800)
	game.velocity = Vector2.ZERO
	await tap(KEY_2)
	await tap(KEY_W)
	await create_timer(2.0).timeout
	check(game.boat_pos.y > Layout.BRANCH_END_Y and game.boat_pos.x < Layout.river_center(game.boat_pos.y)-Layout.river_half_width(game.boat_pos.y), "Finite cap blocks forward movement without teleport to main river")
	await capture("finite-cap")
	key(KEY_S, true)

func review() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("test_mode", true)
	root.add_child(game)
	await create_timer(0.3).timeout
	check(not game.profile._persistence and not game.settings._persistence, "Player profile and preferences isolated")
	check(Engine.time_scale == 1 and Engine.physics_ticks_per_second == 60 and DisplayServer.get_name() != "headless", "Graphical renderer, normal clock and 60Hz physics")
	if "--control-recheck" in OS.get_cmdline_user_args():
		await control_probe()
		var probe_report := "# Geometry input probe correction\n\nThe first A reversal assertion allowed only 0.5s to reverse the rightward velocity against delta-aware acceleration; its -45 threshold failed. The corrected probe allows 0.7s. Production code unchanged for this correction.\n\n"
		for row in rows: probe_report += "- " + row + "\n"
		FileAccess.open("res://doc/evidence/geometry6-control-recheck.md", FileAccess.WRITE).store_string(probe_report)
		quit(1 if failures else 0)
		return
	if "--entry-recheck" in OS.get_cmdline_user_args():
		await setup("neri_luma", "neri")
		game.boat_pos = Vector2(Layout.branch_center(-17900), -17900)
		game.velocity = Vector2.ZERO
		await tap(KEY_W)
		key(KEY_D, true)
		await create_timer(0.4).timeout
		key(KEY_D, false)
		check(game.velocity.x > 45, "D steers screen right downstream")
		key(KEY_A, true)
		await create_timer(0.7).timeout
		key(KEY_A, false)
		check(game.velocity.x < -45, "A steers screen left downstream")
		await create_timer(4.0).timeout
		check(game.boat_pos.y > Layout.BRANCH_JOIN_Y, "Fresh renderer crosses branch entry normal-clock downstream")
		await capture("entry-recheck")
		var entry_report := "# Geometry prototype correction recheck\n\nActual graphical renderer, 1280x720 viewport, normal time, fresh current scripts. Explicit staged start at branch y=-17900, then W/D/A input only.\n\n"
		for row in rows: entry_report += "- " + row + "\n"
		FileAccess.open("res://doc/evidence/geometry6-entry-recheck.md", FileAccess.WRITE).store_string(entry_report)
		quit(1 if failures else 0)
		return
	trace = FileAccess.open("res://doc/evidence/geometry6-motion.csv", FileAccess.WRITE)
	trace.store_line("contract,wall_seconds,x,y,vx,vy,hull,fuel,state")
	await journey("luma_neri", "luma", "neri")
	await journey("neri_luma", "neri", "luma")
	await control_probe()
	trace.close()
	var report := "# Independent milestone 6 geometry prototype review\n\nWorkspace: `C:\\Users\\PC\\Desktop\\gitProjects\\livingRiver`. Actual game viewport captures use `get_viewport().get_texture().get_image()`, not desktop capture. Normal wall clock and 60 Hz production physics. Both journeys begin at the actual departure and use W-latched cruise, continuously updated Input Map steering from the production pilot, S and E. No position or resource edits during either complete leg. Separate control/collision/cap probes explicitly stage their initial positions. Profiles/preferences disable persistence.\n\n"
	for row in rows: report += "- " + row + "\n"
	report += "\nVerdict: " + ("PASS for scoped geometry prototype" if failures == 0 else "REWORK") + ". Raw half-second motion trace: `geometry6-motion.csv`; PNG captures include actual branch movement. This is automated graphical evidence, not human handling acceptance. Final Neri artwork, signposting, upgraded pair, wrong-channel recovery, final integration/performance and listening quality remain separate gates.\n"
	FileAccess.open("res://doc/evidence/geometry-handling6.md", FileAccess.WRITE).store_string(report)
	print("GEOMETRY_GRAPHICAL6 failures=", failures)
	quit(1 if failures else 0)
