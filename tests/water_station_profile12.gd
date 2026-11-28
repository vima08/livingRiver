extends SceneTree

const Profile = preload("res://scripts/player_profile.gd")
const SAVE := "res://tmp/water-station-profile12/profile.json"
const SETTINGS := "res://tmp/water-station-profile12/settings.cfg"
const STATION := "neri_water_station_active"

var checks := 0
var failures := 0

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAVE.get_base_dir()))
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		clean()
		check_migrations()
		check_protection()
		check_delivery()
	elif args.size() == 1 and args[0] == "verify-reload":
		check_reload_and_reset()
	else:
		check(false, "Unknown test stage")
	print("WATER STATION PROFILE12 CHECKS %d FAILURES %d" % [checks, failures])
	quit(1 if failures else 0)

func check(ok: bool, label: String) -> void:
	checks += 1
	print(("PASS " if ok else "FAIL ") + label)
	if not ok:
		failures += 1

func fresh() -> RiverProfile:
	var profile := Profile.new(SAVE)
	profile.load_profile()
	return profile

func write(data: Dictionary) -> void:
	var file := FileAccess.open(SAVE, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()

func block_write(enabled: bool) -> void:
	var target := ProjectSettings.globalize_path(SAVE + ".tmp")
	if enabled:
		check(DirAccess.make_dir_absolute(target) == OK, "Obstruct the temporary save with a real directory")
	else:
		check(DirAccess.remove_absolute(target) == OK, "Remove the temporary-save obstruction")

func clean() -> void:
	for path in [SAVE, SAVE + ".tmp", SAVE + ".bak", SETTINGS]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func legacy(version: int) -> Dictionary:
	var data := {"version": version, "credits": 237, "owned": ["river_twin", "river_triple"],
		"equipped": "river_triple", "last_rewarded_mission": 8, "next_mission_id": 9}
	if version >= 2:
		data.merge({"receipt_mission": 8, "receipt_orders": ["luma_food"]})
	return data

func latest_filters_v3() -> Dictionary:
	var data := legacy(3)
	data.receipt_orders = ["neri_filters"]
	data.merge({"current_landing": "neri", "receipt_contract": "luma_neri", "receipt_terminal": true})
	return data

func check_migrations() -> void:
	for version in [1, 2]:
		write(legacy(version))
		var migrated := fresh()
		check(not migrated.mutation_blocked and not migrated.neri_water_station_active
			and migrated.credits == 237 and migrated.owned == ["river_twin", "river_triple"]
			and migrated.equipped == "river_triple" and migrated.current_landing == "base"
			and migrated.receipt_orders == (["luma_food"] if version == 2 else [])
			and JSON.parse_string(FileAccess.get_file_as_string(SAVE)).version == 4,
			"v%d migrates directly to v4 with legacy receipts and the station waiting" % version)
	var older := latest_filters_v3()
	write(older)
	var original := FileAccess.get_file_as_bytes(SAVE)
	block_write(true)
	var migrated := fresh()
	check(migrated.mutation_blocked and migrated.neri_water_station_active
		and migrated.begin_mission("neri_luma") == 0 and FileAccess.get_file_as_bytes(SAVE) == original,
		"Blocked v3 migration recovers receipt evidence and preserves exact original bytes")
	block_write(false)
	var expected := older.duplicate()
	expected.version = 4
	expected[STATION] = true
	check(migrated.save_profile() and fresh()._data() == expected and not migrated.mutation_blocked,
		"Migration retry preserves all v3 progress and records the active station")
	older.current_landing = "luma"
	older.receipt_contract = "neri_luma"
	older.receipt_orders = ["luma_food"]
	write(older)
	expected = older.duplicate()
	expected.version = 4
	expected[STATION] = false
	check(fresh()._data() == expected, "v3 food-return receipt supplies no station evidence")
	older.current_landing = "neri"
	older.receipt_orders = []
	older.receipt_terminal = false
	older.last_rewarded_mission = 7
	write(older)
	check(fresh().current_landing == "neri" and not fresh().neri_water_station_active,
		"v3 Neri checkpoint alone supplies no station evidence")

func check_protection() -> void:
	var bogus_v3 := latest_filters_v3()
	bogus_v3.receipt_contract = "neri_luma"
	var premature_v4 := latest_filters_v3()
	premature_v4.version = 4
	premature_v4[STATION] = false
	var future := latest_filters_v3()
	future.version = 5
	future[STATION] = true
	var missing := latest_filters_v3()
	missing.version = 4
	var invalid := [bogus_v3, premature_v4, future, missing]
	for value in [0, 1, "true", null, [], {}]:
		var data := missing.duplicate()
		data[STATION] = value
		invalid.append(data)
	for data in invalid:
		write(data)
		var original := FileAccess.get_file_as_bytes(SAVE)
		var protected := fresh()
		check(protected.mutation_blocked and not protected.neri_water_station_active
			and protected.begin_mission() == 0 and not protected.save_profile()
			and FileAccess.get_file_as_bytes(SAVE) == original,
			"Malformed or future profile stays protected: version %s, station %s" % [data.version, data.get(STATION)])

func check_delivery() -> void:
	var profile := fresh()
	check(profile.reset_profile() and not fresh().neri_water_station_active,
		"Explicit reset can replace protected progression and restores the waiting station")
	check(profile.award_order(profile.begin_mission("base_full"), "luma_food"), "Prepare Luma through a committed delivery")
	var mission := profile.begin_mission("luma_neri")
	var original := FileAccess.get_file_as_bytes(SAVE)
	var previous := profile._data()
	check(mission > 0 and fresh().current_landing == "luma" and not fresh().neri_water_station_active,
		"Reload before confirmation retains Luma and the waiting station")
	block_write(true)
	check(not profile.award_order(mission, "neri_filters") and profile._data() == previous
		and FileAccess.get_file_as_bytes(SAVE) == original,
		"Failed delivery restores reward, receipt, checkpoint and station in memory and preserves exact disk bytes")
	block_write(false)
	check(profile.award_order(mission, "neri_filters") and profile.neri_water_station_active
		and profile.credits == 160 and profile.current_landing == "neri" and profile.receipt_orders == ["neri_filters"]
		and fresh()._data() == profile._data(), "Retry atomically commits the installation and ordinary delivery progression")
	original = FileAccess.get_file_as_bytes(SAVE)
	check(not profile.award_order(mission, "neri_filters") and FileAccess.get_file_as_bytes(SAVE) == original,
		"Repeated delivery confirmation leaves exact committed bytes intact")
	check(profile.award_order(profile.begin_mission("neri_luma"), "luma_food") and fresh().neri_water_station_active
		and profile.credits == 220 and profile.receipt_orders == ["luma_food"],
		"Food return retains the station after replacing the filter receipt")

func check_reload_and_reset() -> void:
	var profile := fresh()
	check(profile.neri_water_station_active and profile.current_landing == "luma" and profile.credits == 220
		and profile.receipt_orders == ["luma_food"], "Fresh process recovers the station after the food return")
	var mission := profile.begin_mission("luma_neri")
	check(fresh().neri_water_station_active and profile.award_order(mission, "neri_filters")
		and profile.credits == 320 and not profile.award_order(mission, "neri_filters"),
		"Repeat order preserves the installation and pays exactly 100 support once")
	var prefs := FileAccess.open(SETTINGS, FileAccess.WRITE)
	prefs.store_string("[preferences]\nlanguage=\"ru\"\nmaster_volume=0.37\n")
	prefs.close()
	var settings_bytes := FileAccess.get_file_as_bytes(SETTINGS)
	var original := FileAccess.get_file_as_bytes(SAVE)
	block_write(true)
	check(not profile.reset_profile() and profile.neri_water_station_active and profile.credits == 320
		and FileAccess.get_file_as_bytes(SAVE) == original, "Failed reset preserves the installed station and exact committed bytes")
	block_write(false)
	check(profile.reset_profile() and not fresh().neri_water_station_active and fresh().current_landing == "base"
		and fresh().credits == 0 and FileAccess.get_file_as_bytes(SETTINGS) == settings_bytes,
		"Successful reset restores the waiting station and preserves separate preferences")
	clean()
