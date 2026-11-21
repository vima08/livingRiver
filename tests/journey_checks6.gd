extends "res://tests/journey_checks5.gd"

func origin_profile(origin: String, upgraded: bool) -> RefCounted:
	var result := super.origin_profile("luma" if origin == "neri" else origin, upgraded)
	if origin == "neri":
		result.award_order(result.begin_mission("luma_neri"), "neri_filters")
	return result

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("test_mode", true)
	root.add_child(game)
	game.set_physics_process(false)
	for id in ["base_light", "base_full", "luma_base"]:
		for branch in ["safe", "rapids"]:
			run_case(id, branch)
	for id in ["koya_luma", "luma_koya"]:
		run_case(id, "safe")
	run_case("base_full", "rapids", true)
	run_case("luma_base", "rapids", true)
	run_case("base_full", "safe", false, true)
	for upgraded in [false, true]:
		for id in ["luma_neri", "neri_luma"]:
			run_case(id, "safe", upgraded)
	FileAccess.open("res://doc/evidence/journey6-viability.json", FileAccess.WRITE).store_string(JSON.stringify(results, "\t"))
	game.free()
	print("JOURNEY_CHECKS6 failures=%d" % failures)
	quit(1 if failures else 0)
