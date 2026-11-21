extends SceneTree

# Independent staged-dock persistence checks; this does not establish navigation.
const Profile = preload("res://scripts/player_profile.gd")
const SAVE := "res://tmp/persistence-critic6/scene-profile.json"
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1

func fresh():
	var p = Profile.new(SAVE)
	p.load_profile()
	return p

func blocker(enabled: bool) -> void:
	var target := ProjectSettings.globalize_path(SAVE + ".tmp")
	if enabled:
		DirAccess.make_dir_absolute(target)
	else:
		DirAccess.remove_absolute(target)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tmp/persistence-critic6"))
	blocker(false)
	for suffix in ["", ".tmp", ".bak"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + suffix))
	var p = fresh()
	check(p.award_order(p.begin_mission("base_full"), "luma_food"), "Prepare Luma through an original committed order")
	var scene = load("res://scenes/main.tscn").instantiate()
	scene.set_meta("test_mode", true)
	root.add_child(scene)
	await process_frame
	scene.set_physics_process(false)
	check(not scene.profile._persistence and not scene.settings._persistence, "Scene initialization isolates user progression and settings")
	scene.profile = p
	scene.open_map()
	check(scene.select_contract("luma_neri"), "Local map permits Neri contract")
	scene.start_run()
	check(scene.state == "running" and scene.manifest.has_cargo("Water filters"), "Branch launch carries filters")
	await process_frame
	scene.get_node("RiverWorld")._sync_scenes()
	var receiver = scene.get_node("RiverWorld/NeriLanding")
	var boat = scene.get_node("RiverWorld/Boat")
	check(not receiver.received and receiver.get_node("Waiting").visible and not receiver.get_node("Received").visible and boat.filters_loaded and boat.get_node("Filters").visible and not boat.food_loaded, "Native Neri waiting state and filter cargo follow actual new manifest")
	var mission: int = scene.mission_id
	var before: Dictionary = p._data()
	scene.boat_pos = scene.dock_pos
	scene.velocity = Vector2.ZERO
	check(not scene.complete_order("koya") and p._data() == before and scene.manifest.has_cargo("Water filters"), "Actual wrong-arm dock retains cargo and checkpoint")
	scene.boat_pos = scene.neri_pos
	blocker(true)
	check(not scene.complete_order("neri") and p._data() == before and fresh()._data() == before and not scene.completed_order("neri_filters") and scene.state == "running" and scene.run_support == 0, "Actual failed Neri write retains pending cargo and all progression")
	await process_frame
	scene.get_node("RiverWorld")._sync_scenes()
	check(not receiver.received and receiver.get_node("Waiting").visible and not receiver.get_node("Received").visible and boat.filters_loaded and boat.get_node("Filters").visible, "Failed disk write leaves native filters aboard and Neri service waiting")
	blocker(false)
	check(scene.complete_order("neri") and p.current_landing == "neri" and p.credits == 160 and scene.completed_order("neri_filters") and not scene.manifest.has_cargo("Water filters") and scene.run_support == 100 and scene.state == "success", "Actual retry commits Neri before unloading and terminal state")
	await process_frame
	scene.get_node("RiverWorld")._sync_scenes()
	check(receiver.received and not receiver.get_node("Waiting").visible and receiver.get_node("Received").visible and not boat.filters_loaded and not boat.get_node("Filters").visible and fresh().current_landing == "neri", "Native receiver changes and filters disappear only after persisted arrival")
	check(fresh()._data() == p._data() and not scene.complete_order("neri") and not p.award_order(mission, "neri_filters"), "Persisted Neri receipt deduplicates scene and profile callbacks")
	var reloaded = load("res://scenes/main.tscn").instantiate()
	reloaded.set_meta("test_mode", true)
	root.add_child(reloaded)
	reloaded.set_physics_process(false)
	reloaded.profile = fresh()
	reloaded.open_map()
	await process_frame
	reloaded.get_node("RiverWorld")._sync_scenes()
	check(reloaded.ui_screen == "map" and reloaded.boat_pos == reloaded.neri_pos and reloaded.profile.credits == 160 and not reloaded.get_node("RiverWorld/NeriLanding").received and reloaded.get_node("RiverWorld/NeriLanding/Waiting").visible and not reloaded.get_node("RiverWorld/NeriLanding/Received").visible, "Fresh native scene recovers Neri checkpoint without persisting run-only receiving service")
	reloaded.queue_free()
	await process_frame
	scene.open_map()
	check(scene.boat_pos == scene.neri_pos and scene.select_contract("neri_luma"), "Recovery map starts at Neri and offers food return")
	scene.start_run()
	check(scene.travel_sign == 1.0 and scene.manifest.has_cargo("Food"), "Return uses southbound heading and food cargo")
	await process_frame
	scene.get_node("RiverWorld")._sync_scenes()
	check(boat.food_loaded and boat.get_node("Food").visible and not boat.filters_loaded and not receiver.received, "Native return shows food by type and resets previous run receiving state")
	scene.boat_pos = scene.luma_pos
	scene.velocity = Vector2.ZERO
	before = p._data()
	blocker(true)
	check(not scene.complete_order("luma") and p._data() == before and fresh()._data() == before and scene.manifest.has_cargo("Food") and scene.state == "running", "Actual failed food save keeps Neri recovery and food")
	blocker(false)
	scene.open_map()
	check(scene.boat_pos == scene.neri_pos and scene.mission_id == 0 and p.credits == 160, "Abandon failed food arrival recovers Neri without payout")
	check(scene.select_contract("neri_luma"), "Food return can relaunch after abandonment")
	scene.start_run()
	check(not p.award_order(mission, "neri_filters"), "Superseded branch callback cannot mutate return")
	scene.boat_pos = scene.luma_pos
	scene.velocity = Vector2.ZERO
	check(scene.complete_order("luma") and p.credits == 220 and fresh().current_landing == "luma" and scene.run_support == 60 and not scene.manifest.has_cargo("Food"), "Actual food completion persists exact Luma reward and unloads")
	check(not scene.complete_order("luma") and p.credits == 220, "Repeated food callback cannot pay again")
	scene.return_to_menu()
	scene.play_from_menu()
	check(scene.ui_screen == "map" and scene.boat_pos == scene.luma_pos and scene.mission_id == 0, "Menu and Play restore committed Luma map without new mission")
	scene.select_contract("luma_base")
	scene.start_run()
	scene.boat_pos = scene.base_pos
	scene.velocity = Vector2.ZERO
	check(scene.complete_order("base") and p.credits == 220 and fresh().current_landing == "base" and not scene.complete_order("base"), "Existing empty Base arrival stays zero and deduplicated")
	scene.queue_free()
	await process_frame
	for suffix in ["", ".tmp", ".bak"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + suffix))
	print("PERSISTENCE CRITIC6 CHECKS %d FAILURES %d" % [checks, failures])
	quit(1 if failures else 0)
