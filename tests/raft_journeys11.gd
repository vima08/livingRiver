extends "res://tests/journey_checks5.gd"

const Raft = preload("res://scripts/cargo_raft.gd")
const Step := 1.0 / 60.0

func steer_to(x: float) -> float:
	return clampf((x - game.boat_pos.x) * 0.024 - game.velocity.x * 0.007, -1.0, 1.0)

func approach(point: Vector2) -> void:
	var distance: float = point.y - game.boat_pos.y
	var throttle := clampf(distance / 86.0, 0.0, 1.0)
	game.simulate(Step, Vector2(steer_to(point.x), -throttle), distance < 2.0, false)

func run_raft(miss: bool) -> void:
	var label := "recover" if miss else "catch"
	game.profile = origin_profile("koya", false)
	game.ui_screen = "map"
	check(game.select_contract("koya_luma"), label + " departure at Koya")
	game.start_run()
	game.select_gear(2)
	var launch: Vector2 = Raft.DEFAULT_SITE.release_samples()[int(miss)]
	var stage := "approach"
	var outcome := Raft.Phase.IDLE
	var support_at_launch: int = game.profile.credits
	var drift_seconds := 0.0
	for tick in range(12000):
		if game.state != "running":
			break
		match stage:
			"approach":
				if game.boat_pos.y < -16000.0:
					var controls: Array = game.pilot_controls()
					game.simulate(Step, controls[0], controls[1], false)
				else:
					approach(launch)
					if game.launch_raft():
						stage = "drift"
			"drift":
				game.simulate(Step, Vector2.ZERO, true, false)
				if game.raft.phase != Raft.Phase.DRIFTING:
					outcome = game.raft.phase
					drift_seconds = game.raft.elapsed
					check(game.profile.current_landing == "koya" and game.profile.credits == support_at_launch and not game.boat_has_food(), label + " drift reserves cargo without committing")
					stage = "outside"
			"outside":
				var lane := 650.0 if miss else 590.0
				game.simulate(Step, Vector2(steer_to(lane), -1), false, false)
				if game.boat_pos.y >= (-14770.0 if miss else -14638.0):
					stage = "recover" if miss else "dock"
			"recover":
				if game.can_recover_raft():
					game.simulate(Step, Vector2.ZERO, true, true)
					if game.boat_has_food():
						stage = "dock"
				else:
					approach(Vector2(595.0, -14648.0))
			"dock":
				var controls: Array = game.pilot_controls()
				game.simulate(Step, controls[0], controls[1], controls[2])
	var report := {"mode": label, "state": game.state, "seconds": game.elapsed, "hull": game.hull,
		"fuel": game.fuel, "credits": game.profile.credits, "support": game.run_support,
		"landing": game.profile.current_landing, "drift_seconds": drift_seconds, "phase": outcome,
		"food_pending": game.manifest.has_cargo("Food"), "stage": stage, "position": str(game.boat_pos)}
	results.append(report)
	print(JSON.stringify(report))
	check(outcome == (Raft.Phase.RECOVERY if miss else Raft.Phase.SECURED), label + " selected release gives intended outcome")
	check(game.state == "success" and game.hull == 100.0 and game.fuel >= 5.0, label + " full clean leg with fuel reserve")
	check(game.profile.current_landing == "luma" and game.run_support == 60 and game.profile.credits == support_at_launch + 60 and not game.manifest.has_cargo("Food"), label + " exactly one food order committed")

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	game.set_meta("test_mode", true)
	root.add_child(game)
	game.set_physics_process(false)
	run_case("koya_luma", "safe")
	run_raft(false)
	run_raft(true)
	DirAccess.make_dir_recursive_absolute("res://doc/evidence")
	FileAccess.open("res://doc/evidence/raft11-journeys.json", FileAccess.WRITE).store_string(JSON.stringify(results, "\t"))
	game.free()
	print("RAFT_JOURNEYS11 failures=%d" % failures)
	quit(1 if failures else 0)
