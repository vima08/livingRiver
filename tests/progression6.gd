extends SceneTree

const Profile = preload("res://scripts/player_profile.gd")
const Contracts = preload("res://scripts/river_contracts.gd")
const Manifest = preload("res://scripts/relief_manifest.gd")
const SAVE := "res://tmp/progression6/profile.json"
const SETTINGS := "res://tmp/progression6/settings.cfg"
var failures := 0
var checks := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1

func fresh():
	var profile := Profile.new(SAVE)
	profile.load_profile()
	return profile

func write(data: Dictionary) -> void:
	var file := FileAccess.open(SAVE, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()

func block() -> void:
	DirAccess.make_dir_absolute(ProjectSettings.globalize_path(SAVE + ".tmp"))

func unblock() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + ".tmp"))

func clean() -> void:
	unblock()
	for suffix in ["", ".tmp", ".bak"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE + suffix))

func at_luma():
	var profile = fresh()
	check(profile.reset_profile(), "Reset isolated progression")
	var mission: int = profile.begin_mission("base_full")
	check(profile.award_order(mission, "luma_food"), "Original Base Full commits Luma food")
	return profile

func stages(stage: String) -> void:
	var profile = fresh()
	if stage == "seed":
		clean()
		profile = at_luma()
		check(profile.award_order(profile.begin_mission("luma_neri"), "neri_filters"), "Process A commits Neri before exit")
	elif stage == "return":
		check(profile.current_landing == "neri" and profile.credits == 160 and profile.receipt_orders == ["neri_filters"], "Process B recovers Neri and exact support")
		check(not profile.award_order(profile.receipt_mission, "neri_filters"), "Process B rejects duplicate Neri callback")
		check(profile.award_order(profile.begin_mission("neri_luma"), "luma_food"), "Process B commits food return before exit")
	elif stage == "verify":
		check(profile.current_landing == "luma" and profile.credits == 220 and profile.receipt_orders == ["luma_food"], "Process C recovers Luma and exact return support")
		check(not profile.award_order(profile.receipt_mission, "luma_food"), "Process C rejects duplicate food callback")
		clean()
	else:
		check(false, "Unknown stage")
	quit(1 if failures else 0)

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://tmp/progression6"))
	if not OS.get_cmdline_user_args().is_empty():
		stages(OS.get_cmdline_user_args()[0])
		return
	clean()
	var preferences := FileAccess.open(SETTINGS, FileAccess.WRITE)
	preferences.store_string("[preferences]\nlanguage=\"ru\"\nmaster_volume=0.37\n")
	preferences.close()
	var sentinel := FileAccess.get_file_as_bytes(SETTINGS)
	for version in [1, 2]:
		var old := {"version": version, "credits": 237, "owned": ["river_twin", "river_triple"], "equipped": "river_triple", "last_rewarded_mission": 8, "next_mission_id": 9}
		if version == 2:
			old.receipt_mission = 8
			old.receipt_orders = ["luma_food"]
		write(old)
		block()
		var migrated = fresh()
		check(migrated.credits == 237 and migrated.equipped == "river_triple" and migrated.current_landing == "base" and migrated.mutation_blocked, "v%d migration failure preserves existing progress" % version)
		check(migrated.begin_mission() == 0 and JSON.parse_string(FileAccess.get_file_as_string(SAVE)).version == version, "v%d migration cannot overwrite original until safe" % version)
		unblock()
		check(migrated.save_profile() and fresh()._data() == migrated._data() and not migrated.award_delivery(8), "v%d migration retry preserves progress and seals old payouts" % version)
	var profile = at_luma()
	check(Contracts.JOBS.size() == 7 and Contracts.reward("luma_neri") == 100 and Contracts.reward("neri_luma") == 60 and Contracts.direction("luma_neri") == -1.0 and Contracts.direction("neri_luma") == 1.0, "New authoritative jobs have intended rewards and headings")
	var old_progress: Dictionary = profile._data()
	var v3_progress := old_progress.duplicate()
	v3_progress.version = 3
	v3_progress.erase("neri_water_station_active")
	write(v3_progress)
	check(fresh()._data() == old_progress, "Migration preserves the valid v3 receipt and checkpoint")
	check(profile.begin_mission("neri_luma") == 0, "Remote departure cannot allocate a mission")
	var manifest := Manifest.new()
	check(manifest.configure_contract("luma_neri") and manifest.valid_data() and manifest.has_cargo("Water filters") and not manifest.has_cargo("Food") and not manifest.full_load(), "Neri filters use cargo type and light handling")
	var before: Dictionary = profile._data()
	block()
	check(profile.begin_mission("luma_neri") == 0 and profile._data() == before and fresh()._data() == before, "Failed Neri launch retains mission counter and checkpoint")
	unblock()
	var mission: int = profile.begin_mission("luma_neri")
	check(mission > 0 and fresh().current_landing == "luma", "Unfinished tributary launch/reload recovers Luma")
	check(not profile.award_order(mission, "koya_filters") and not profile.award_order(mission, "luma_food") and not profile.commit_arrival(mission), "Wrong cargo or empty arrival cannot move branch checkpoint")
	before = profile._data()
	block()
	check(not profile.award_order(mission, "neri_filters") and profile._data() == before and fresh()._data() == before and manifest.has_cargo("Water filters"), "Failed Neri save retains reward/receipt/checkpoint and pending cargo")
	unblock()
	check(profile.award_order(mission, "neri_filters") and manifest.mark_completed("neri_filters") and not manifest.has_cargo("Water filters"), "Retry commits Neri reward before cargo completion")
	profile = fresh()
	check(profile.current_landing == "neri" and profile.credits == 160 and profile.receipt_terminal and profile.has_receipt(mission, "neri_filters") and not profile.award_order(mission, "neri_filters"), "Neri reload recovers exact receipt/checkpoint and deduplicates")
	var stale := mission
	mission = profile.begin_mission("neri_luma")
	manifest.configure_contract("neri_luma")
	check(manifest.has_cargo("Food") and not manifest.has_cargo("Water filters") and manifest.valid_data(), "Neri cooperative food return uses authoritative food cargo")
	check(fresh().current_landing == "neri" and not profile.award_order(stale, "neri_filters"), "Abandoned return recovers Neri and rejects stale branch callback")
	before = profile._data()
	block()
	check(not profile.award_order(mission, "luma_food") and profile._data() == before and fresh()._data() == before and manifest.has_cargo("Food"), "Failed return save retains Neri checkpoint and food")
	unblock()
	check(profile.award_order(mission, "luma_food") and fresh().current_landing == "luma" and fresh().credits == 220 and not profile.award_order(mission, "luma_food"), "Food retry atomically commits Luma once")
	for cycle in range(30):
		mission = profile.begin_mission("luma_neri")
		check(profile.award_order(mission, "neri_filters"), "Branch loop %d filters" % cycle)
		mission = profile.begin_mission("neri_luma")
		check(profile.award_order(mission, "luma_food"), "Branch loop %d food" % cycle)
		profile = fresh()
		check(profile.current_landing == "luma" and profile.credits == 220 + (cycle + 1) * 160 and profile.receipt_orders == ["luma_food"] and FileAccess.get_file_as_string(SAVE).length() < 500, "Branch loop %d retains bounded latest receipt" % cycle)
	var valid: Dictionary = profile._data()
	var invalids: Array[Dictionary] = []
	for field in ["current_landing", "receipt_contract", "receipt_orders", "receipt_terminal", "version", "extra"]:
		var bad := valid.duplicate(true)
		match field:
			"current_landing": bad[field] = "neri"
			"receipt_contract": bad[field] = "luma_neri"
			"receipt_orders": bad[field] = ["neri_filters"]
			"receipt_terminal": bad[field] = false
			"version": bad[field] = 99
			"extra": bad.reward = 999999
		invalids.append(bad)
	var legacy := {"version": 2, "credits": 100, "owned": ["river_twin"], "equipped": "river_twin", "last_rewarded_mission": 1, "next_mission_id": 2, "receipt_mission": 1, "receipt_orders": ["neri_filters"]}
	invalids.append(legacy)
	var sealed := valid.duplicate(true)
	sealed.current_landing = "base"
	sealed.receipt_contract = ""
	sealed.receipt_orders = ["neri_filters"]
	invalids.append(sealed)
	for bad in invalids:
		write(bad)
		var original := FileAccess.get_file_as_bytes(SAVE)
		var protected = fresh()
		check(protected.mutation_blocked and protected.begin_mission() == 0 and not protected.award_order(1, "neri_filters") and not protected.save_profile() and FileAccess.get_file_as_bytes(SAVE) == original, "Invalid/future/legacy-new-ID original remains protected")
	profile = fresh()
	check(profile.reset_profile() and fresh().current_landing == "base" and fresh().credits == 0 and fresh().owned == ["river_twin"] and FileAccess.get_file_as_bytes(SETTINGS) == sentinel, "Explicit reset returns to Base/starter and preserves separate settings")
	clean()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SETTINGS))
	print("PROGRESSION6 CHECKS %d FAILURES %d" % [checks, failures])
	quit(1 if failures else 0)
