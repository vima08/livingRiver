extends SceneTree

const Profile = preload("res://scripts/player_profile.gd")
const Text = preload("res://scripts/localization.gd")
const Layout = preload("res://scripts/river_layout.gd")
const Routes = preload("res://scripts/river_routes.gd")
const Preview = preload("res://scripts/editor/river_preview.gd")
var game: Node
var failures := 0
var rows: Array[String] = []
var trace: FileAccess
const PROFILE_PATH := "res://.godot/final_geometry6_profile.json"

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
	await game.save_capture("final-geometry6-" + label + ".png")

func launch(id: String) -> void:
	Input.action_release("steer_left")
	Input.action_release("steer_right")
	key(KEY_S, false)
	key(KEY_E, false)
	game.open_map()
	check(game.select_contract(id), "Select local contract " + id)
	await create_timer(0.2).timeout
	await tap(KEY_ENTER)
	await tap(KEY_2)
	check(game.state == "running" and game.velocity.length() < 0.1, id + " launches at saved landing stopped")

func journey(id: String, destination: String) -> void:
	await launch(id)
	var boat: Node = game.get_node("RiverWorld/Boat")
	check(boat.get_node("Filters").visible == (destination == "neri") and boat.get_node("Food").visible == (destination == "luma"), id + " cargo depicted by type")
	var start := Time.get_ticks_msec()
	var frame := 0
	var approach := false
	await tap(KEY_W)
	while game.state == "running" and Time.get_ticks_msec() - start < 90000:
		var controls: Array = game.pilot_controls()
		var steer: float = controls[0].x
		Input.action_press("steer_left", maxf(0, -steer))
		Input.action_press("steer_right", maxf(0, steer))
		key(KEY_S, controls[1])
		key(KEY_E, controls[2])
		if frame % 30 == 0:
			trace.store_line("%s,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f,%.3f" % [id, (Time.get_ticks_msec()-start)/1000.0, game.boat_pos.x, game.boat_pos.y, game.hull, game.fuel, game.route_distance_remaining(), game.velocity.length()])
		if not approach and game.boat_pos.distance_to(game.landing_position(destination)) < 500:
			await capture(id + "-approach")
			approach = true
		await physics_frame
		frame += 1
	key(KEY_S, false)
	key(KEY_E, false)
	Input.action_release("steer_left")
	Input.action_release("steer_right")
	await capture(id + "-arrived")
	check(game.state == "success" and game.hull == 100 and game.fuel >= 5 and game.profile.current_landing == destination, "%s full leg %.2fs hull%.1f fuel%.2f credits%d landing%s" % [id,(Time.get_ticks_msec()-start)/1000.0,game.hull,game.fuel,game.profile.credits,game.profile.current_landing])
	if destination == "neri":
		var neri: Node = game.get_node("RiverWorld/NeriLanding")
		await process_frame
		check(neri.received and neri.get_node("Received").visible and not neri.get_node("Waiting").visible and not boat.get_node("Filters").visible, "Committed filters activate native Neri service and leave boat")
		for locale: String in ["en", "ru"]:
			Text.set_locale(locale)
			for size: Vector2i in [Vector2i(1280,720), Vector2i(960,540)]:
				root.size = size
				await create_timer(0.25).timeout
				await capture("neri-received-" + locale + "-" + str(size.x))
		root.size = Vector2i(1280,720)
		Text.set_locale("en")
	var reloaded := Profile.new(PROFILE_PATH, true)
	reloaded.load_profile()
	check(reloaded.current_landing == destination and reloaded.credits == game.profile.credits, "Disk reload preserves " + destination + " arrival without extra award")

func wrong_arm() -> void:
	await launch("luma_neri")
	# Explicit staged pre-junction start; after this all motion uses ordinary input.
	game.boat_pos = Vector2(Layout.river_center(-17400), -17400)
	game.velocity = Vector2.ZERO
	await tap(KEY_W)
	check(game.junction_notice() == "JUNCTION / LEFT: Neri | RIGHT: Koya", "Pre-decision junction cue names both destination arms")
	for locale: String in ["en", "ru"]:
		Text.set_locale(locale)
		await create_timer(0.2).timeout
		await capture("junction-" + locale)
	Text.set_locale("en")
	var started := Time.get_ticks_msec()
	while game.boat_pos.y > -19600 and Time.get_ticks_msec()-started < 20000:
		var target: float = Layout.river_center(game.boat_pos.y - 160)
		var steer: float = clampf((target-game.boat_pos.x)*0.025-game.velocity.x*0.004,-1,1)
		Input.action_press("steer_left", maxf(0,-steer))
		Input.action_press("steer_right", maxf(0,steer))
		await physics_frame
	Input.action_release("steer_left")
	Input.action_release("steer_right")
	key(KEY_S, true)
	await create_timer(0.7).timeout
	key(KEY_S, false)
	check(not Routes.on_branch(game.boat_pos) and game.junction_notice().begins_with("WRONG CHANNEL"), "Actual main-arm choice shows wrong-channel recovery hint")
	check(game.route_distance_remaining() > 6000 and game.profile.current_landing == "luma" and not game.can_deliver(), "Wrong-arm distance returns through junction; no checkpoint or arrival mutation")
	await tap(KEY_E)
	for locale: String in ["en", "ru"]:
		Text.set_locale(locale)
		for size: Vector2i in [Vector2i(1280,720),Vector2i(960,540)]:
			root.size = size
			await create_timer(0.2).timeout
			await capture("wrong-arm-"+locale+"-"+str(size.x))
	root.size = Vector2i(1280,720)
	Text.set_locale("en")
	await tap(KEY_R)
	check(game.ui_screen == "map" and game.profile.current_landing == "luma" and game.boat_pos == game.luma_pos, "R recovers at saved Luma after actual wrong-arm entry")

func preview() -> void:
	var settings_time := FileAccess.get_modified_time("user://settings.cfg")
	var profile_time := FileAccess.get_modified_time("user://profile.json")
	var view: Node = load("res://scenes/river_world.tscn").instantiate()
	game.visible = false
	root.add_child(view)
	check(view.find_children("*", "AudioStreamPlayer", true, false).is_empty() and view.find_children("*", "AudioStreamPlayer2D", true, false).is_empty(), "Standalone preview owns no audio players")
	for region: int in [5,6]:
		view.preview_region = region
		view._update_preview()
		await create_timer(0.3).timeout
		check(view.game is Preview and Layout.is_water(view.game.boat_pos), "Standalone region%d uses data-only preview with boat in water" % region)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://doc/evidence/final-geometry6-preview-%d.png" % region)
		if region == 6:
			view.set_process(false)
			view.get_node("NeriLanding").set_received(true)
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://doc/evidence/final-geometry6-preview-neri-received.png")
	check(FileAccess.get_modified_time("user://settings.cfg") == settings_time and FileAccess.get_modified_time("user://profile.json") == profile_time, "Standalone previews leave player settings and progression untouched")
	view.queue_free()

func review() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("test_mode", true)
	root.add_child(game)
	await create_timer(0.3).timeout
	if "--art-only" in OS.get_cmdline_user_args():
		game.profile = Profile.new("", false)
		game.profile.award_order(game.profile.begin_mission("base_full"), "luma_food")
		game.open_map()
		game.select_contract("luma_neri")
		game.start_run()
		game.set_physics_process(false)
		game.boat_pos = game.neri_pos
		game.camera_y = game.boat_pos.y - 520.0
		game.hud.hide()
		for phase: String in ["waiting", "received"]:
			if phase == "received": game.complete_order("neri")
			for locale: String in ["en", "ru"]:
				Text.set_locale(locale)
				for size: Vector2i in [Vector2i(1280,720),Vector2i(960,540)]:
					root.size = size
					await create_timer(0.2).timeout
					await capture("native-"+phase+"-"+locale+"-"+str(size.x))
			check(game.get_node("RiverWorld/NeriLanding").received == (phase == "received"), "Staged clear native dock " + phase + " follows matching commit")
		root.size = Vector2i(1280,720)
		Text.set_locale("en")
		await preview()
		quit(1 if failures else 0)
		return
	if "--preview-only" in OS.get_cmdline_user_args():
		await preview()
		quit(1 if failures else 0)
		return
	DirAccess.remove_absolute(PROFILE_PATH)
	DirAccess.remove_absolute(PROFILE_PATH + ".bak")
	game.profile = Profile.new(PROFILE_PATH,true)
	var initial_mission: int = game.profile.begin_mission("base_full")
	check(game.profile.award_order(initial_mission,"luma_food"), "Isolated persistent profile initialized at Luma by committed original food arrival (+60 setup support)")
	check(Engine.time_scale == 1 and Engine.physics_ticks_per_second == 60 and DisplayServer.get_name() != "headless", "Normal-clock graphical 60Hz with ordinary audio service")
	trace = FileAccess.open("res://doc/evidence/final-geometry6-motion.csv", FileAccess.WRITE)
	trace.store_line("contract,wall_seconds,x,y,hull,fuel,remaining,speed")
	await journey("luma_neri","neri")
	await journey("neri_luma","luma")
	check(game.profile.credits == 220, "Single persistent sequential loop earns exactly160 additional support (60 setup +160 loop)")
	trace.close()
	await wrong_arm()
	await preview()
	var report := "# Final independent geometry and Neri graphical review\n\nWorkspace: `C:\\Users\\PC\\Desktop\\gitProjects\\livingRiver`. Godot4.7.2 NVIDIA MX150 Compatibility. Viewport-texture PNGs, normal wall-clock 60Hz physics. Single isolated persistent `.godot/final_geometry6_profile.json`, test-mode preferences isolated. Complete Luma–Neri–Luma pair uses physical W/S/E and continuously updated Input Map steering from production pilot, with no position/resource edits after launch. Separate wrong-arm case explicitly stages one pre-junction start. Ordinary audio service enabled; heard quality not assessed.\n\n"
	for row in rows: report += "- "+row+"\n"
	report += "\nVerdict: "+("PASS for scoped final graphical geometry/art and continuous technical loop" if failures == 0 else "REWORK")+". Human comfort/listening and matched performance review remain separate gates. Captures are actual1280x720/960x540 renderer images, not desktop screenshots.\n"
	FileAccess.open("res://doc/evidence/final-geometry6.md",FileAccess.WRITE).store_string(report)
	print("FINAL_GEOMETRY6 failures=",failures)
	quit(1 if failures else 0)
