extends SceneTree

const Profile = preload("res://scripts/player_profile.gd")
const SAVE := "user://recovery7-profile.json"

var game: Node
var checks := 0
var failures := 0


func _initialize() -> void:
	call_deferred("run")


func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1


func read_profile() -> RefCounted:
	var profile := Profile.new(SAVE)
	profile.load_profile()
	return profile


func saved_bytes() -> PackedByteArray:
	return FileAccess.get_file_as_bytes(SAVE)


func start(id: String) -> void:
	game.open_map()
	check(game.select_contract(id), id + " is offered at the current landing")
	game.start_run()
	check(game.state == "running" and game.select_gear(2), id + " saves departure and selects starter gear 2")


func tick() -> void:
	var controls: Array = game.pilot_controls()
	game.simulate(1.0 / 60.0, controls[0], controls[1], controls[2])


func pilot_to(stop: String) -> bool:
	var crossed_reach := false
	var encounter_y: float = game.whirlpool.world_center().y
	for step in range(18000):
		if game.state != "running":
			break
		if game.nearby_stop() == stop and game.can_deliver():
			print("PILOT %s %.2fs %.2f fuel %.2f hull" % [stop, game.elapsed, game.fuel, game.hull])
			return crossed_reach
		tick()
		crossed_reach = crossed_reach or absf(game.boat_pos.y - encounter_y) < 10.0
	return false


func unload_until_notice(phrase: String) -> bool:
	for step in range(360):
		tick()
		if phrase in game.unload_notice:
			return true
	return false


func use_temp_blocker() -> bool:
	return DirAccess.make_dir_absolute(ProjectSettings.globalize_path(SAVE + ".tmp")) == OK


func clear_temp_blocker() -> bool:
	return DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + ".tmp")) == OK


func restart_inside_flow(landing: String) -> void:
	# Stage inside the active ring to exercise real drift and the physical R binding.
	var center: Vector2 = game.whirlpool.world_center()
	game.boat_pos = center + Vector2.LEFT * game.whirlpool.radius * 0.55
	game.velocity = Vector2.ZERO
	game.fuel = 41.0
	game.hull = 67.0
	game.pickup_taken = true
	var bytes := saved_bytes()
	var before: Dictionary = game.profile._data()
	var position: Vector2 = game.boat_pos
	var orders: Array = game.manifest.orders.duplicate(true)
	for step in range(30):
		game.simulate(1.0 / 60.0, Vector2.ZERO, true, true)
	check(game.boat_pos.distance_to(position) > 5.0 and game.nearby_stop().is_empty()
		and game.fuel < 41.0 and game.hull == 67.0 and game.pickup_taken and game.state == "running",
		"Stopped boat drifts in the ring without fuel or hull restoration")
	check(game.unload_progress == 0.0 and game.manifest.orders == orders
		and game.profile._data() == before and saved_bytes() == bytes and read_profile()._data() == before,
		"Holding E in the ring preserves cargo, receipt, support and checkpoint in memory and on disk")
	game.set_physics_process(true)
	await process_frame
	await process_frame
	var restart := InputEventKey.new()
	restart.physical_keycode = KEY_R
	restart.pressed = true
	Input.parse_input_event(restart)
	for step in range(4):
		await physics_frame
	restart = InputEventKey.new()
	restart.physical_keycode = KEY_R
	Input.parse_input_event(restart)
	game.set_physics_process(false)
	check(game.ui_screen == "map" and game.boat_pos == game.landing_position(landing) and game.mission_id == 0
		and game.fuel == 100.0 and game.hull == 100.0 and not game.cruise_active and not game.pickup_taken
		and game.run_support == 0 and game.profile._data() == before and saved_bytes() == bytes,
		"Physical R recovers the saved landing and resets run state without rewriting progression")


func run() -> void:
	print("PROFILE " + ProjectSettings.globalize_path(SAVE))
	if "--verify-reload" in OS.get_cmdline_user_args():
		var profile := read_profile()
		check(profile.current_landing == "base" and profile.credits == 60 and profile.receipt_orders.is_empty()
			and profile.receipt_terminal and not profile.commit_arrival(profile.receipt_mission),
			"Fresh process reloads the zero-reward Base arrival and rejects duplicate payout")
		quit(1 if failures else 0)
		return
	if FileAccess.file_exists(SAVE):
		check(false, "Pass a fresh isolated user directory for the focused run")
		quit(1)
		return
	game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("test_mode", true)
	root.add_child(game)
	game.set_physics_process(false)
	check(not game.profile._persistence and not game.settings._persistence, "Startup fixture disables default progression and settings writes")
	game.profile = read_profile()
	start("base_full")
	await restart_inside_flow("base")
	start("base_full")
	var bytes := saved_bytes()
	check(pilot_to("luma") and game.manifest.full_load() and saved_bytes() == bytes,
		"Base Full pilots past the encounter and reaches Luma with both cargoes and unchanged departure save")
	check(use_temp_blocker(), "Created isolated temporary-save blocker")
	check(unload_until_notice("Delivery not saved") and game.manifest.full_load() and game.run_support == 0
		and game.profile.current_landing == "base" and saved_bytes() == bytes,
		"Luma hold-to-deliver write failure retains both cargoes, original checkpoint and profile bytes")
	check(clear_temp_blocker(), "Removed isolated temporary-save blocker")
	check(unload_until_notice("+60 support saved") and game.completed_order("luma_food") and not game.manifest.has_cargo("Food")
		and game.manifest.has_cargo("Water filters") and game.profile.credits == 60 and game.run_support == 60
		and read_profile().current_landing == "luma" and read_profile().receipt_orders == ["luma_food"],
		"Luma hold-to-deliver retry commits the 60-support receipt before unloading food")
	check(not game.complete_order("luma") and game.profile.credits == 60, "Duplicate Luma callback cannot pay twice")
	start("luma_base")
	var abandoned_mission: int = game.mission_id
	await restart_inside_flow("luma")
	start("luma_base")
	check(not game.profile.commit_arrival(abandoned_mission), "Relaunch rejects a stale abandoned arrival callback")
	bytes = saved_bytes()
	check(pilot_to("base") and game.manifest.orders.is_empty() and saved_bytes() == bytes,
		"Empty return pilots past the encounter and reaches Base with unchanged departure save")
	check(use_temp_blocker(), "Created isolated temporary-save blocker")
	check(unload_until_notice("Delivery not saved") and game.state == "running" and game.profile.credits == 60
		and read_profile().current_landing == "luma" and saved_bytes() == bytes,
		"Base mooring write failure retains the Luma checkpoint and credits")
	check(clear_temp_blocker(), "Removed isolated temporary-save blocker")
	check(unload_until_notice("Moored at Base") and game.state == "success" and game.run_support == 0
		and game.profile.credits == 60 and read_profile().current_landing == "base"
		and read_profile().receipt_terminal and not game.complete_order("base"),
		"Base mooring retry saves the terminal checkpoint once with zero reward")
	game.free()
	print("RECOVERY7 CHECKS %d FAILURES %d" % [checks, failures])
	quit(1 if failures else 0)
