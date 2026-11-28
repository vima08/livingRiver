extends SceneTree

const Contracts = preload("res://scripts/river_contracts.gd")
const Flight = preload("res://scripts/scout_flight.gd")
const Profile = preload("res://scripts/player_profile.gd")
const Settings = preload("res://scripts/game_settings.gd")
const Site = preload("res://resources/scout_site.tres")
const STEP := 1.0 / 60.0

var game: Node
var save_path: String
var settings_path: String
var settings_bytes: PackedByteArray
var checks := 0
var failures := 0


func _initialize() -> void:
	call_deferred("run")


func check(ok: bool, description: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + description)
	if not ok:
		failures += 1


func read_profile() -> RefCounted:
	var loaded := Profile.new(save_path)
	loaded.load_profile()
	return loaded


func snapshot() -> Dictionary:
	return {"profile": game.profile._data(), "bytes": FileAccess.get_file_as_bytes(save_path),
		"cargo": game.manifest.orders.duplicate(true), "support": game.run_support}


func unchanged_save(before: Dictionary) -> bool:
	return not before.bytes.is_empty() and before.bytes == FileAccess.get_file_as_bytes(save_path) \
		and before.profile == game.profile._data() and before.profile == read_profile()._data() \
		and not settings_bytes.is_empty() and settings_bytes == FileAccess.get_file_as_bytes(settings_path)


func unchanged_run(before: Dictionary) -> bool:
	return unchanged_save(before) and before.cargo == game.manifest.orders and before.support == game.run_support


func launch(id: String) -> void:
	game.open_map()
	assert(game.select_contract(id))
	game.start_run()
	assert(game.state == "running" and game.select_gear(2))


func press(key: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.pressed = pressed
	Input.parse_input_event(event)


func key_for_frames(key: Key, frames: int, notice := "") -> bool:
	for frame in 3:
		await process_frame
	game.set_physics_process(true)
	press(key, true)
	for frame in frames:
		await physics_frame
		if not notice.is_empty() and notice in game.unload_notice:
			break
	press(key, false)
	game.set_physics_process(false)
	return notice.is_empty() or notice in game.unload_notice


func release_at_landing() -> void:
	game.set_physics_process(true)
	for frame in 3:
		await physics_frame
	game.set_physics_process(false)


func press_button(label: String) -> void:
	for frame in 3:
		await process_frame
	for entry in game.front_end.canvas.find_children("*", "Button", true, false):
		var button := entry as Button
		if button.text == label:
			button.pressed.emit()
			return
	check(false, "Expected front-end button: " + label)


func advance_to_reveals() -> bool:
	for frame in 480:
		if game.drone.ramp_seen and game.drone.bypass_seen:
			return true
		if game.drone.phase != Flight.Phase.FLIGHT:
			break
		var target: Vector2 = Site.bypass_observation() if game.drone.ramp_seen else Site.ramp_observation()
		game.advance_scout(STEP, game.drone.position.direction_to(target))
	return false


func finish_return() -> void:
	for frame in 780:
		if not game.drone.active():
			break
		game.advance_scout(STEP, Vector2.ZERO)


func drone_reset() -> bool:
	return game.drone.phase == Flight.Phase.READY and game.drone.position == Vector2.ZERO \
		and game.drone.home == Vector2.ZERO and game.drone.battery == Flight.BATTERY_SECONDS \
		and game.drone.elapsed == 0.0 and not game.drone.ramp_seen and not game.drone.bypass_seen \
		and not game.drone.automatic_return and game.drone.overlay_visible and not game._scout_input_locked


func recovered(landing: String, screen: String, before: Dictionary) -> bool:
	return game.ui_screen == screen and game.state == "ready" and game.mission_id == 0 \
		and game.boat_pos == game.landing_position(landing) and game.velocity == Vector2.ZERO \
		and game.fuel == 100.0 and game.hull == 100.0 and game.run_support == 0 \
		and Contracts.job(game.contract_id).origin == landing and game.manifest.contract_id == game.contract_id \
		and game.manifest.valid_data() and game.manifest.completed_count() == 0 \
		and not game.cruise_active and drone_reset() and unchanged_save(before)


func stage_at_mooring() -> void:
	game.boat_pos = Site.mooring_center + Vector2(9, 11)
	game.velocity = Vector2.ZERO
	game.camera_y = game.boat_pos.y - 520.0


func check_recovery() -> void:
	for phase in ["launch", "survey", "recall", "landed"]:
		launch("luma_koya")
		stage_at_mooring()
		var before := snapshot()
		var moored: Vector2 = game.boat_pos
		var fuel: float = game.fuel
		await key_for_frames(KEY_F, 4)
		check(game.drone.phase == Flight.Phase.FLIGHT and game.drone.home == moored and unchanged_run(before),
			phase + " physical F launch leaves the cargo, support, saved landing and exact profile bytes unchanged")
		if phase != "launch":
			check(advance_to_reveals() and unchanged_run(before), phase + " both reveals leave the cargo, support and saves unchanged")
		if phase in ["recall", "landed"]:
			await key_for_frames(KEY_F, 4)
			check(game.drone.phase == Flight.Phase.RETURNING and not game.drone.automatic_return and unchanged_run(before),
				phase + " physical F recall leaves the cargo, support and saves unchanged")
		if phase == "landed":
			finish_return()
			check(game.drone.phase == Flight.Phase.SPENT and unchanged_run(before), "Landing leaves exact bytes and live cargo unchanged")
		check(game.boat_pos == moored and game.fuel == fuel and not game.cruise_active,
			phase + " preserves the actual moored position, stopped cruise and fuel through landing")
		if phase == "landed":
			await release_at_landing()
			await key_for_frames(KEY_F, 4)
			check(not game.drone.overlay_visible and unchanged_run(before), "Physical F hides the reachable survey without a write")
			await key_for_frames(KEY_F, 4)
			check(game.drone.overlay_visible and unchanged_run(before), "Physical F restores the reachable survey without a write")
		await key_for_frames(KEY_R, 4)
		check(recovered("luma", "map", before), phase + " physical R restores saved Luma and resets local scout state without writes")


func check_menu() -> void:
	for phase in ["launch", "survey", "recall", "landed"]:
		launch("luma_koya")
		stage_at_mooring()
		var before := snapshot()
		await key_for_frames(KEY_F, 4)
		if phase != "launch":
			check(advance_to_reveals(), phase + " menu fixture surveys both lines")
		if phase in ["recall", "landed"]:
			await key_for_frames(KEY_F, 4)
		if phase == "landed":
			finish_return()
		await key_for_frames(KEY_ESCAPE, 4)
		var frame := [game.drone.position, game.drone.battery, game.camera_y, game.elapsed, game.boat_pos, game.fuel]
		await press_button("Settings")
		await key_for_frames(KEY_W, 12)
		check(game.ui_screen == "settings" and game.state == "paused" and unchanged_run(before)
			and frame == [game.drone.position, game.drone.battery, game.camera_y, game.elapsed, game.boat_pos, game.fuel],
			phase + " physical Escape and Settings preserve cargo, actors, camera, timer, battery, fuel and exact bytes")
		await press_button("Back")
		check(game.ui_screen.is_empty() and game.state == "paused", "Back from Settings remains paused")
		await press_button("End run and return to menu")
		check(recovered("luma", "menu", before), phase + " End run to menu abandons local scouting without writes")
		game.profile = read_profile()
		await press_button("Play")
		check(recovered("luma", "map", before), phase + " Play after disk reload opens saved Luma with a fresh scout state")


func check_interruption() -> void:
	launch("luma_koya")
	stage_at_mooring()
	var before := snapshot()
	var moored: Vector2 = game.boat_pos
	var fuel: float = game.fuel
	await key_for_frames(KEY_F, 4)
	check(advance_to_reveals(), "Interrupted-return fixture leaves the marked mooring and observes both lines")
	# Inject reserve loss to reach the fallback a healthy flight normally avoids.
	game.drone.battery = 0.001
	game.advance_scout(STEP, Vector2.UP)
	check(game.drone.phase == Flight.Phase.SPENT and game.drone.position == moored and game.boat_pos == moored
		and game.fuel == fuel and not game.cruise_active and unchanged_run(before),
		"Interrupted flight restores the actual moored boat, fuel and controls without a save or reward")
	await key_for_frames(KEY_R, 4)
	check(recovered("luma", "map", before), "Physical R after interruption returns to saved Luma")


func route_to_mooring() -> bool:
	for frame in 18000:
		if game.state != "running":
			break
		if game.can_launch_scout():
			return true
		var remaining: float = game.boat_pos.y - Site.mooring_center.y
		var controls: Array = game.pilot_controls()
		if remaining < 650.0:
			var speed: float = absf(game.velocity.y)
			if remaining <= speed * speed / 780.0 + 2.0:
				controls = [Vector2.ZERO, true, false]
			else:
				var steer := clampf((Site.mooring_center.x - game.boat_pos.x) * 0.02 - game.velocity.x * 0.006, -1.0, 1.0)
				controls = [Vector2(steer, -1), false, false]
		game.simulate(STEP, controls[0], controls[1], controls[2])
	return false


func route_to_koya() -> bool:
	for frame in 18000:
		if game.can_deliver() and game.nearby_stop() == "koya":
			return true
		if game.state != "running":
			break
		var controls: Array = game.pilot_controls()
		game.simulate(STEP, controls[0], controls[1], controls[2])
	return false


func check_koya_retry() -> void:
	launch("luma_koya")
	var before := snapshot()
	check(route_to_mooring() and unchanged_run(before), "Fixed-step approach reaches the scouting mooring from Luma with intact cargo and disk bytes")
	await key_for_frames(KEY_F, 4)
	check(advance_to_reveals() and unchanged_run(before), "Physical launch and the two reveals preserve the in-flight save and cargo")
	finish_return()
	check(game.drone.phase == Flight.Phase.SPENT and game.drone.automatic_return and unchanged_run(before),
		"Automatic return reaches the boat without changing the in-flight save or cargo")
	await release_at_landing()
	check(route_to_koya() and unchanged_run(before) and game.hull == 100.0 and game.fuel >= 5.0,
		"Fixed-step continuation reaches Koya with full hull and no delivery yet")
	var blocker := ProjectSettings.globalize_path(save_path + ".tmp")
	check(DirAccess.make_dir_absolute(blocker) == OK, "Block only the isolated temporary profile write")
	check(await key_for_frames(KEY_E, 240, "Delivery not saved") and game.state == "running" and unchanged_run(before),
		"Physical E failed save retains pending filters, exact bytes, support, receipt and saved Luma")
	check(DirAccess.remove_absolute(blocker) == OK, "Restore the isolated profile write path")
	var retry := await key_for_frames(KEY_E, 240, "+100 support saved")
	var disk := read_profile()
	var mission: int = game.mission_id
	check(retry and game.state == "success" and game.manifest.completed_order("koya_filters")
		and not game.manifest.has_cargo("Water filters") and game.run_support == 100
		and disk._data() == game.profile._data() and disk.credits == before.profile.credits + 100
		and disk.receipt_orders == ["koya_filters"] and disk.receipt_terminal and disk.receipt_mission == mission
		and disk.current_landing == "koya" and before.bytes != FileAccess.get_file_as_bytes(save_path),
		"Physical E retry commits filters, 100 support and the Koya checkpoint exactly once")
	var committed := snapshot()
	check(not disk.award_order(mission, "koya_filters") and not game.complete_order("koya") and unchanged_save(committed),
		"A duplicate Koya callback leaves the committed bytes intact")
	print("Koya retry elapsed=%.2f fuel=%.2f hull=%.2f support=%d saved=%s" %
		[game.elapsed, game.fuel, game.hull, game.run_support, disk.current_landing])
	game.return_to_menu()
	game.profile = read_profile()
	game.play_from_menu()
	check(recovered("koya", "map", committed), "Reload after the delivery recovers saved Koya and clears the sortie")


func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() == 2 and args[0] == "--verify-profile":
		save_path = args[1]
		var disk := read_profile()
		check(disk.current_landing == "koya" and disk.credits == 160 and disk.receipt_contract == "luma_koya"
			and disk.receipt_terminal and disk.receipt_orders == ["koya_filters"],
			"Fresh process reload preserves Koya, exact support and the terminal filter receipt")
		quit(1 if failures else 0)
		return
	var directory := "res://tmp/recovery10/%d" % OS.get_process_id()
	assert(DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory)) == OK)
	save_path = directory.path_join("profile.json")
	print("PROFILE10 ", save_path)
	print("ENGINE_USER_DATA10 ", OS.get_user_data_dir())
	settings_path = directory.path_join("settings.cfg")
	assert(not FileAccess.file_exists(save_path))
	game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("test_mode", true)
	root.add_child(game)
	game.set_physics_process(false)
	check(not game.profile._persistence and not game.settings._persistence, "Default profile and preferences disabled")
	game.profile = read_profile()
	game.settings = Settings.new(settings_path)
	assert(game.settings.set_locale("en") and game.settings.set_volume("master", 0.37))
	settings_bytes = FileAccess.get_file_as_bytes(settings_path)
	assert(game.profile.award_order(game.profile.begin_mission("base_full"), "luma_food"))
	await check_recovery()
	await check_menu()
	await check_interruption()
	await check_koya_retry()
	game.free()
	print("RECOVERY10 CHECKS %d FAILURES %d" % [checks, failures])
	quit(1 if failures else 0)
