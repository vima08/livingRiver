extends SceneTree

const Contracts = preload("res://scripts/river_contracts.gd")
const Encounter = preload("res://scripts/hippo_encounter.gd")
const Profile = preload("res://scripts/player_profile.gd")
const Settings = preload("res://scripts/game_settings.gd")
const Site = preload("res://resources/hippo_layout.tres")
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
	var profile := Profile.new(save_path)
	profile.load_profile()
	return profile


func snapshot() -> Dictionary:
	return {"profile": game.profile._data(), "bytes": FileAccess.get_file_as_bytes(save_path),
		"cargo": game.manifest.orders.duplicate(true), "support": game.run_support}


func unchanged_save(before: Dictionary) -> bool:
	return not before.bytes.is_empty() and before.bytes == FileAccess.get_file_as_bytes(save_path) \
		and before.profile == game.profile._data() and before.profile == read_profile()._data() \
		and not settings_bytes.is_empty() and settings_bytes == FileAccess.get_file_as_bytes(settings_path)


func unchanged_run(before: Dictionary) -> bool:
	return unchanged_save(before) and before.cargo == game.manifest.orders and before.support == game.run_support


func seed_luma() -> void:
	if game.profile.current_landing == "base":
		assert(game.profile.award_order(game.profile.begin_mission("base_full"), "luma_food"))


func launch(id: String) -> void:
	game.open_map()
	assert(game.select_contract(id))
	game.start_run()
	assert(game.state == "running" and game.select_gear(2))


func stage(phase: String) -> bool:
	# Stage the hull at the encounter. Production physics alone advances the animal.
	game.boat_pos = Site.crossing_position(0.58) if phase == "obstructed" else Site.pocket_center(game.travel_sign)
	game.velocity = Vector2.ZERO
	var steps: int = {"warning": 1, "moving": 140, "obstructed": 420, "clear": 360}[phase]
	for frame in steps:
		game.simulate(STEP, Vector2.ZERO, true, true)
	match phase:
		"warning": return game.hippo.phase == Encounter.Phase.WARNING and game.hippo.position == Site.start_position
		"moving": return game.hippo.phase == Encounter.Phase.CROSSING and game.hippo.position.distance_to(Site.start_position) > 20.0
		"obstructed":
			var held: Vector2 = game.hippo.position
			for frame in 60:
				game.simulate(STEP, Vector2.ZERO, true, true)
			return game.hippo.phase == Encounter.Phase.CROSSING and game.hippo.position == held \
				and held.distance_to(Site.start_position) > 20.0
		"clear": return game.hippo.phase == Encounter.Phase.CLEAR and game.hippo.position == Site.settle_position
	return false


func press(physical_code: int, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = physical_code
	event.pressed = pressed
	Input.parse_input_event(event)


func key_for_frames(physical_code: int, frames: int, notice := "") -> bool:
	for frame in 3:
		await process_frame
	game.set_physics_process(true)
	press(physical_code, true)
	for frame in frames:
		await physics_frame
		if not notice.is_empty() and notice in game.unload_notice:
			break
	press(physical_code, false)
	game.set_physics_process(false)
	return notice.is_empty() or notice in game.unload_notice


func hippo_reset() -> bool:
	return game.hippo.phase == Encounter.Phase.IDLE and game.hippo.position == Site.start_position \
		and game.hippo.heading == Site.crossing_direction(0.0) and game.hippo.elapsed == 0.0


func recovered(landing: String, before: Dictionary) -> bool:
	return game.ui_screen == "map" and game.state == "ready" and game.mission_id == 0 \
		and game.boat_pos == game.landing_position(landing) and game.velocity == Vector2.ZERO \
		and game.fuel == 100.0 and game.hull == 100.0 and game.run_support == 0 \
		and not game.pickup_taken and not game.cruise_active and hippo_reset() and unchanged_save(before)


func check_recovery(id: String) -> void:
	var origin: String = Contracts.job(id).origin
	for phase in ["warning", "moving", "obstructed", "clear"]:
		launch(id)
		var before := snapshot()
		check(stage(phase) and unchanged_run(before), "%s %s leaves live cargo and disk bytes unchanged" % [id, phase])
		game.fuel = 51.0
		game.hull = 87.0
		game.pickup_taken = true
		await key_for_frames(KEY_R, 4)
		check(recovered(origin, before), "%s physical R from %s resets animal and returns to %s with identical disk bytes" % [id, phase, origin])


func check_failure(id: String) -> void:
	launch(id)
	var before := snapshot()
	var origin: String = Contracts.job(id).origin
	check(stage("moving"), id + " real simulation stages fuel failure during hippo motion")
	game.fuel = 0.001
	game.simulate(STEP, Vector2.ZERO, true, true)
	check(game.state == "failure" and "Fuel exhausted" in game.failure_reason and hippo_reset() and unchanged_run(before),
		id + " fuel failure clears wildlife without changing the cargo, credit, receipt, checkpoint or settings")
	await key_for_frames(KEY_R, 4)
	check(recovered(origin, before), "Physical R after fuel failure restores saved %s without writes" % origin)


func check_menu() -> void:
	launch("luma_base")
	var before := snapshot()
	check(stage("moving"), "Real simulation stages pause during hippo motion")
	await key_for_frames(KEY_ESCAPE, 4)
	var animal: Vector2 = game.hippo.position
	var time: float = game.hippo.elapsed
	game.open_settings()
	for frame in 60:
		game.simulate(STEP, Vector2.ZERO, true, true)
	check(game.ui_screen == "settings" and game.state == "paused" and game.hippo.position == animal \
		and game.hippo.elapsed == time and unchanged_run(before), "Paused Settings freezes encounter and preserves cargo and exact bytes")
	game.close_screen()
	check(game.ui_screen.is_empty() and game.state == "paused", "Back from Settings preserves pause")
	game.resume_run()
	game.simulate(STEP, Vector2.ZERO, true, true)
	check(game.state == "running" and game.hippo.phase == Encounter.Phase.CROSSING and game.hippo.position != animal \
		and game.hippo.elapsed > time and unchanged_run(before), "Resume continues the same crossing with exact bytes")
	await key_for_frames(KEY_ESCAPE, 4)
	check(game.state == "paused", "Physical Escape permits the pause menu End run action")
	game.return_to_menu()
	check(game.ui_screen == "menu" and hippo_reset() and unchanged_save(before), "End run in pause menu abandons encounter without writes")
	game.profile = read_profile()
	game.play_from_menu()
	check(recovered("luma", before), "Play after disk reload recovers saved Luma with animal reset")


func run_to_dock(id: String, wait: bool, stop_before_commit: bool) -> bool:
	launch(id)
	game.pilot_hippo_wait = wait
	var destination: String = Contracts.job(id).destination
	for frame in 18000:
		if game.state != "running" or (stop_before_commit and game.can_deliver() and game.nearby_stop() == destination):
			break
		var controls: Array = game.pilot_controls()
		game.simulate(STEP, controls[0], controls[1], controls[2])
	return game.can_deliver() and game.nearby_stop() == destination if stop_before_commit else game.state == "success"


func check_retry(id: String) -> void:
	var job := Contracts.job(id)
	var empty: bool = job.orders.is_empty()
	var reward := 0 if empty else 100
	check(run_to_dock(id, empty, true) and game.hippo.phase == Encounter.Phase.CLEAR,
		id + " real pilot reaches destination after wildlife crossing")
	var before := snapshot()
	var blocker := ProjectSettings.globalize_path(save_path + ".tmp")
	check(DirAccess.make_dir_absolute(blocker) == OK, id + " blocks writing to isolated temporary save")
	check(await key_for_frames(KEY_E, 240, "Delivery not saved") and unchanged_run(before) and game.state == "running",
		id + " physical E failed save preserves cargo, support, checkpoint, receipt and exact original bytes")
	check(DirAccess.remove_absolute(blocker) == OK, id + " restores isolated save path")
	var message := "Location saved" if empty else "+100 support saved"
	var retried := await key_for_frames(KEY_E, 240, message)
	var disk := read_profile()
	var mission: int = game.mission_id
	check(retried and game.state == "success" and game.manifest.completed_count() == game.manifest.total_count() \
		and disk._data() == game.profile._data() and disk.credits == before.profile.credits + reward \
		and disk.receipt_orders == job.orders and disk.receipt_terminal and disk.receipt_mission == mission \
		and disk.current_landing == job.destination and before.bytes != FileAccess.get_file_as_bytes(save_path),
		id + " physical E retry commits exact receipt, checkpoint and reward before cargo removal")
	var committed := snapshot()
	var duplicate: bool = disk.commit_arrival(mission) if empty else disk.award_order(mission, "koya_filters")
	check(not duplicate and not game.complete_order(job.destination) and unchanged_save(committed), id + " duplicate arrival leaves committed bytes intact")


func check_trip(id: String, wait: bool) -> void:
	var original_credit: int = game.profile.credits
	var arrived := run_to_dock(id, wait, false)
	var disk := read_profile()
	var job := Contracts.job(id)
	var affected := id.begins_with("base_") or id == "luma_base"
	var expected_phase := Encounter.Phase.CLEAR if affected else Encounter.Phase.IDLE
	print("TRIP %s %s %.2fs fuel=%.2f hull=%.2f support=%d saved=%s" % [id, "wait" if wait else "outside",
		game.elapsed, game.fuel, game.hull, game.run_support, disk.current_landing])
	check(arrived and game.hull == 100.0 and game.fuel >= 5.0 and disk.current_landing == job.destination \
		and disk.credits - original_credit == Contracts.reward(id) and disk.receipt_orders == job.orders \
		and disk.receipt_terminal and disk._data() == game.profile._data() and game.hippo.phase == expected_phase,
		id + " complete trip reloads exact reward, cargo receipt and checkpoint")


func run() -> void:
	var directory := "res://tmp/recovery9/%d" % OS.get_process_id()
	assert(DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory)) == OK)
	save_path = directory.path_join("profile.json")
	settings_path = directory.path_join("settings.cfg")
	assert(not FileAccess.file_exists(save_path))
	game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("test_mode", true)
	root.add_child(game)
	game.set_physics_process(false)
	check(not game.profile._persistence and not game.settings._persistence, "Default progression and settings are disabled in fixture")
	game.profile = read_profile()
	game.settings = Settings.new(settings_path)
	assert(game.settings.set_locale("en") and game.settings.set_volume("master", 0.37))
	settings_bytes = FileAccess.get_file_as_bytes(settings_path)
	await check_recovery("base_full")
	await check_failure("base_full")
	seed_luma()
	await check_recovery("luma_base")
	await check_failure("luma_base")
	await check_menu()
	await check_retry("luma_base")
	await check_retry("base_full")
	for id in ["koya_luma", "luma_koya", "koya_luma", "luma_neri", "neri_luma", "luma_base", "base_light", "koya_luma", "luma_base", "base_full"]:
		check_trip(id, id == "base_full" or id == "luma_base")
	game.free()
	print("RECOVERY9 CHECKS %d FAILURES %d" % [checks, failures])
	quit(1 if failures else 0)
