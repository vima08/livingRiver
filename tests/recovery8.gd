extends SceneTree

const Contracts = preload("res://scripts/river_contracts.gd")
const Falls = preload("res://resources/waterfall_layout.tres")
const Profile = preload("res://scripts/player_profile.gd")
const STEP := 1.0 / 60.0

var game: Node
var save_path: String
var before: Dictionary
var original_bytes: PackedByteArray
var cargo: Array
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
	var profile := Profile.new(save_path)
	profile.load_profile()
	return profile


func snapshot() -> void:
	before = game.profile._data()
	original_bytes = FileAccess.get_file_as_bytes(save_path)
	cargo = game.manifest.orders.duplicate(true)


func unchanged_save() -> bool:
	return not original_bytes.is_empty() and before == game.profile._data() and before == read_profile()._data() \
		and original_bytes == FileAccess.get_file_as_bytes(save_path)


func unchanged_run() -> bool:
	return game.state == "running" and unchanged_save() and game.manifest.orders == cargo and game.run_support == 0 \
		and not game.reward_received and game.unload_progress == 0.0


func launch(id: String) -> void:
	game.open_map()
	assert(game.select_contract(id))
	game.start_run()
	assert(game.state == "running" and game.select_gear(2))
	snapshot()


func key(physical_code: int, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = physical_code
	event.pressed = pressed
	Input.parse_input_event(event)


func let_input_through() -> void:
	await process_frame
	await process_frame
	await process_frame
	game.set_physics_process(true)


func recover_with_r(phase: String, origin: String) -> void:
	game.fuel = 41.0
	game.hull = 67.0
	game.pickup_taken = true
	await let_input_through()
	key(KEY_R, true)
	for frame in range(4):
		await physics_frame
	key(KEY_R, false)
	game.set_physics_process(false)
	check(game.ui_screen == "map" and game.state == "ready" and game.boat_pos == game.landing_position(origin) \
		and game.fuel == 100.0 and game.hull == 100.0 and not game.pickup_taken and not game.cruise_active \
		and game.mission_id == 0 and game.run_support == 0 and not game.crossing_active() \
		and game.crossing_height() == 0.0 and game._waterfall_reject_time == 0.0 and unchanged_save(),
		"Physical R during %s restores %s, clears traversal and preserves exact save bytes" % [phase, origin])


func stage_entry(speed: float) -> void:
	var direction: float = game.travel_sign
	var gate: float = Falls.entry_y(direction)
	game.boat_pos = Vector2(Falls.shortcut_x(gate), gate - direction * 0.25)
	game.velocity = Vector2(0.0, direction * speed)
	game.simulate(STEP, Vector2.UP, false, true)


func check_recovery(id: String) -> void:
	var job := Contracts.job(id)
	var origin: String = job.origin
	launch(id)
	var direction: float = game.travel_sign
	var gate: float = Falls.entry_y(direction)
	game.boat_pos = Vector2(Falls.shortcut_x(gate), gate - direction * 160.0)
	game.velocity = Vector2(0.0, direction * 130.0)
	game.simulate(STEP, Vector2.UP, false, true)
	check(not game.crossing_active() and game._waterfall_reject_time == 0.0 and unchanged_run(),
		id + " uncommitted approach keeps cargo and saved progress")
	await recover_with_r("initial " + id + " approach", origin)

	launch(id)
	stage_entry(20.0)
	check(not game.crossing_active() and game._waterfall_reject_time > 0.0 and unchanged_run(),
		id + " rejected entry retains cargo, credits, receipt and checkpoint")
	await recover_with_r("rejected " + id + " approach", origin)

	launch(id)
	stage_entry(130.0)
	check(game.crossing_active() and unchanged_run(), id + " valid entry leaves cargo and save untouched")
	for frame in range(20):
		game.simulate(STEP, Vector2.ZERO, true, true)
	check(game.crossing_active() and game.crossing_height() > 0.0 and unchanged_run(),
		id + " holding E airborne keeps cargo, support and checkpoint unchanged")
	# Temporarily satisfy ordinary dock location and speed checks to test the height guard directly.
	var position: Vector2 = game.boat_pos
	var velocity: Vector2 = game.velocity
	game.boat_pos = game.landing_position(job.destination)
	game.velocity = Vector2.ZERO
	check(not game.can_deliver() and not game.complete_order(job.destination) and unchanged_run(),
		id + " active crossing blocks unloading even under matching dock and speed conditions")
	game.boat_pos = position
	game.velocity = velocity
	await recover_with_r("airborne " + id + " crossing", origin)

	launch(id)
	stage_entry(130.0)
	for frame in range(240):
		if not game.crossing_active():
			break
		game.simulate(STEP, Vector2.ZERO, true, true)
	check(not game.crossing_active() and is_equal_approx(game.boat_pos.y, Falls.landing_y(game.travel_sign)) \
		and game.crossing_height() == 0.0 and unchanged_run(), id + " completed crossing keeps cargo and saved progress")
	await recover_with_r("completed " + id + " crossing", origin)


func pilot_to_dock(destination: String) -> bool:
	var crossed := false
	for frame in range(18000):
		if game.state != "running":
			break
		if game.can_deliver() and game.nearby_stop() == destination:
			return crossed
		var controls: Array = game.pilot_controls()
		game.simulate(STEP, controls[0], controls[1], false)
		crossed = crossed or game.crossing_active()
	return false


func hold_e_until(message: String) -> bool:
	await let_input_through()
	key(KEY_E, true)
	var found := false
	for frame in range(300):
		await physics_frame
		if message in game.unload_notice:
			found = true
			break
	key(KEY_E, false)
	game.set_physics_process(false)
	return found


func check_commit_after_crossing(id: String, abandoned_mission: int) -> void:
	var job := Contracts.job(id)
	var reward := Contracts.reward(id)
	var order_id: String = job.orders[0]
	var destination: String = job.destination
	launch(id)
	game.pilot_waterfall_bypass = false
	check(not game.profile.award_order(abandoned_mission, order_id) and unchanged_run(),
		id + " new departure rejects stale reward from abandoned crossing")
	var reached_dock := pilot_to_dock(destination)
	check(reached_dock and game.hull == 100.0 and game.fuel >= 5.0 and unchanged_run(),
		id + " real shortcut pilot reaches dock with intact hull, pending cargo and unchanged save (%.2f fuel)" % game.fuel)
	if not reached_dock:
		return
	var blocker := ProjectSettings.globalize_path(save_path + ".tmp")
	check(DirAccess.make_dir_absolute(blocker) == OK, "Block isolated temporary save write")
	check(await hold_e_until("Delivery not saved") and unchanged_run(),
		id + " physical E failed-write retains cargo, credits, receipt and checkpoint after crossing")
	check(DirAccess.remove_absolute(blocker) == OK, "Unblock isolated temporary save write")
	var held := await hold_e_until("+%d support saved" % reward)
	var reloaded := read_profile()
	var mission: int = game.mission_id
	check(held and game.state == "success" and game.completed_order(order_id) and game.run_support == reward \
		and game.profile.credits == before.credits + reward and reloaded._data() == game.profile._data() \
		and reloaded.current_landing == destination and reloaded.receipt_mission == mission \
		and reloaded.receipt_orders == [order_id] and reloaded.receipt_terminal,
		id + " physical E retry commits exact support, receipt and checkpoint before unloading")
	check(not game.complete_order(destination) and not reloaded.award_order(mission, order_id) \
		and read_profile().credits == before.credits + reward, id + " duplicate arrival cannot earn support again")


func run() -> void:
	save_path = "res://tmp/recovery8/%d/profile.json" % OS.get_process_id()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(save_path.get_base_dir()))
	assert(not FileAccess.file_exists(save_path))
	game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("test_mode", true)
	root.add_child(game)
	game.set_physics_process(false)
	check(not game.profile._persistence and not game.settings._persistence,
		"Default player progression and settings writes are disabled")
	game.profile = read_profile()
	launch("base_full")
	stage_entry(130.0)
	check(game.crossing_active() and game.manifest.full_load() and unchanged_run(),
		"Crossing while skipping Luma preserves the heaviest load and Base checkpoint")
	await recover_with_r("airborne heavy Base Full crossing", "base")

	launch("base_full")
	game.boat_pos = game.luma_pos
	game.velocity = Vector2.ZERO
	var delivered := await hold_e_until("+60 support saved")
	check(delivered and game.manifest.has_cargo("Water filters") and not game.manifest.full_load() \
		and read_profile().receipt_orders == ["luma_food"] and read_profile().current_landing == "luma",
		"Base Full physical E at Luma saves food delivery and lightens the existing manifest")
	snapshot()
	stage_entry(130.0)
	game.simulate(STEP, Vector2.ZERO, true, true)
	check(game.crossing_active() and game.crossing_height() > 0.0 and unchanged_save() \
		and game.manifest.orders == cargo and game.run_support == 60,
		"Crossing after the first stop preserves receipt, pending filters and saved Luma")
	await recover_with_r("airborne after committed Luma food", "luma")

	for id in ["luma_koya", "koya_luma"]:
		await check_recovery(id)
		var abandoned: int = game.profile.receipt_mission
		await check_commit_after_crossing(id, abandoned)
	var reloaded := read_profile()
	game.profile = reloaded
	game.return_to_menu()
	game.play_from_menu()
	check(game.ui_screen == "map" and game.boat_pos == game.luma_pos and game.mission_id == 0 \
		and reloaded.credits == 220 and reloaded.receipt_orders == ["luma_food"] \
		and reloaded._data().get("version") == Profile.PROFILE_VERSION, "Reloaded profile opens the last delivered landing with exact rewards")
	game.free()
	print("RECOVERY8 CHECKS %d FAILURES %d" % [checks, failures])
	quit(1 if failures else 0)
