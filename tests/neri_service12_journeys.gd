extends "res://tests/journey_checks5.gd"

const SAVE := "user://neri-service12-journey.json"
const REPORT := "res://doc/evidence/neri12-branch-journeys.json"

func sail(id: String, installed_before: bool, first_installation: bool) -> void:
	game.open_map()
	check(game.select_contract(id), id + " departs from the committed landing")
	check(game.neri_station_active() == installed_before and not game.neri_installation_acknowledged, id + " starts with saved service and no old radio message")
	game.start_run()
	game.select_gear(2)
	var old_credits: int = game.profile.credits
	for tick in range(18000):
		if game.state != "running":
			break
		var controls: Array = game.pilot_controls()
		game.simulate(1.0 / 60.0, controls[0], controls[1], controls[2])
	var installed_after := installed_before or id == "luma_neri"
	var reward := Contracts.reward(id)
	check(game.state == "success" and game.hull == 100.0 and game.fuel >= 5.0, id + " full journey with clean hull and fuel reserve")
	check(game.neri_station_active() == installed_after and game.neri_installation_acknowledged == first_installation, id + " service and first-installation radio")
	check(game.profile.current_landing == Contracts.job(id).destination and game.run_support == reward and game.profile.credits == old_credits + reward, id + " exact reward and saved landing")
	results.append({"contract": id, "seconds": snappedf(game.elapsed, 0.01), "fuel": snappedf(game.fuel, 0.01), "hull": game.hull,
		"support": game.run_support, "credits": game.profile.credits, "landing": game.profile.current_landing,
		"service_working": game.neri_station_active(), "radio_acknowledgment": game.neri_installation_acknowledged})

func run() -> void:
	var revisit := "--revisit" in OS.get_cmdline_user_args()
	game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("test_mode", true)
	root.add_child(game)
	game.set_physics_process(false)
	game.profile = Profile.new(SAVE)
	if revisit:
		game.profile.load_profile()
		check(game.profile.current_landing == "luma" and game.profile.credits == 220 and game.neri_station_active(), "fresh process reopens Luma with working Neri station")
		var earlier: Variant = JSON.parse_string(FileAccess.get_file_as_string(REPORT))
		if earlier is Array:
			results.assign(earlier)
		sail("luma_neri", true, false)
	else:
		check(game.profile.reset_profile(), "reset dedicated journey profile")
		check(game.profile.award_order(game.profile.begin_mission("base_full"), "luma_food"), "seed Luma through the ordinary intermediate delivery")
		sail("luma_neri", false, true)
		sail("neri_luma", true, false)
	DirAccess.make_dir_recursive_absolute("res://doc/evidence")
	FileAccess.open(REPORT, FileAccess.WRITE).store_string(JSON.stringify(results, "\t"))
	for row: Dictionary in results:
		print(JSON.stringify(row))
	game.free()
	print("NERI_SERVICE12_JOURNEYS failures=%d" % failures)
	quit(1 if failures else 0)
